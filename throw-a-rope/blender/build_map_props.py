# Build the biome props (BlobTree, Cactus, SnowPine, Rock) in Blender and export
# them as Luau data for Roblox. Run inside Blender (Scripting tab or the MCP
# execute_blender_code tool). Units are studs. Blender is Z-up; the export maps
# Blender (x, y, z) -> Roblox (x, z, -y) so the props stand upright in Studio.
#
# Output: blender/models/map_props_blocks.lua
# Studio side: ReplicatedStorage.MapPropData (ModuleScript) holds the same file;
# the one-time rebuild that replaces the old Studio props is described in
# throw-a-rope/README.md.

import bpy
import bmesh
import os

OUT_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "models", "map_props_blocks.lua")

COL_NAME = "MapProps"

PALETTE = {
    1: (170, 110, 80),    # trunk brown
    2: (100, 190, 80),    # leaf green
    3: (130, 210, 100),   # leaf light
    4: (80, 160, 70),     # leaf dark
    5: (120, 200, 110),   # cactus green
    6: (245, 250, 255),   # snow white
    7: (190, 230, 255),   # snow blue
    8: (240, 140, 120),   # rock coral
    9: (240, 156, 140),   # rock light
    10: (210, 110, 95),   # rock dark
    11: (255, 120, 200),  # flower pink
}

# (prototype, part name, center (x, y, z), size (x, y, z), palette index)
# Blender Z is up; every prototype sits on z = 0 at its ground center.
PARTS = [
    ("BlobTree", "Trunk", (0, 0, 2.6), (2, 2, 5.2), 1),
    ("BlobTree", "CanopyA", (0, 0, 7.2), (7, 7, 5), 2),
    ("BlobTree", "CanopyB", (1.5, -1, 8.0), (5, 5, 4), 3),
    ("BlobTree", "CanopyC", (-1.5, 1.5, 9.5), (4, 3.5, 3.5), 2),
    ("BlobTree", "LeafTop", (1.0, -2.5, 10.5), (1, 1, 1), 3),
    ("BlobTree", "LeafSide", (-3.8, -1.5, 6.0), (1, 1, 1), 4),

    ("Cactus", "Trunk", (0, 0, 4), (2, 2, 8), 5),
    ("Cactus", "ArmL", (-1.7, 0, 3.0), (2.6, 1.2, 1.2), 5),
    ("Cactus", "ArmLUp", (-3.1, 0, 4.5), (1.2, 1.2, 3.0), 5),
    ("Cactus", "ArmR", (1.7, 0, 2.5), (2.6, 1.2, 1.2), 5),
    ("Cactus", "ArmRUp", (3.1, 0, 4.0), (1.2, 1.2, 2.6), 5),
    ("Cactus", "Flower", (0, 0, 8.3), (1, 1, 0.6), 11),

    ("SnowPine", "Trunk", (0, 0, 2.1), (1.6, 1.6, 4.2), 1),
    ("SnowPine", "Tier1", (0, 0, 4.8), (7, 7, 2), 6),
    ("SnowPine", "Tier2", (0, 0, 6.75), (5.5, 5.5, 2), 7),
    ("SnowPine", "Tier3", (0, 0, 8.75), (4, 4, 2), 6),
    ("SnowPine", "Tier4", (0, 0, 10.75), (2.5, 2.5, 2), 7),

    ("Rock", "Base", (0, 0, 1.25), (5, 4, 2.5), 8),
    ("Rock", "Top", (0.3, 0.2, 3.45), (3.5, 3, 2), 9),
    ("Rock", "Side", (2.5, -0.5, 0.75), (2, 2, 1.5), 10),
    ("Rock", "Pebble", (-2.6, 1.6, 0.5), (1, 1, 1), 10),
]


def ensure_collection():
    col = bpy.data.collections.get(COL_NAME)
    if col is None:
        col = bpy.data.collections.new(COL_NAME)
        bpy.context.scene.collection.children.link(col)
    for o in list(col.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    return col


def add_box(col, proto, name, center, size):
    mesh = bpy.data.meshes.new(proto + "_" + name + "_mesh")
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(proto + "_" + name, mesh)
    obj.location = center
    obj.scale = size
    col.objects.link(obj)
    return obj


def fmt(v):
    return "%g" % (round(v, 3) + 0.0)


def export_lua(records):
    lines = [
        "-- MapPropData: biome props (BlobTree, Cactus, SnowPine, Rock) built in Blender.",
        "-- Origin at each prop's ground center; positions and sizes in studs, Roblox Y-up.",
        "-- Generated from the Blender scene collection MapProps; change the Blender source, not this file.",
        "return {",
        "\tColors = {",
    ]
    for k in sorted(PALETTE):
        r, g, b = PALETTE[k]
        lines.append("\t\t[%d] = {%d, %d, %d}," % (k, r, g, b))
    lines.append("\t},")
    lines.append("\tProps = {")
    for proto in ["BlobTree", "Cactus", "SnowPine", "Rock"]:
        lines.append("\t\t%s = {" % proto)
        for name, c, s, ci in records[proto]:
            px, py, pz = c[0], c[2], -c[1]
            sx, sy, sz = s[0], s[2], s[1]
            lines.append('\t\t\t{ n = "%s", p = {%s, %s, %s}, s = {%s, %s, %s}, c = %d },' % (
                name, fmt(px), fmt(py), fmt(pz), fmt(sx), fmt(sy), fmt(sz), ci))
        lines.append("\t\t},")
    lines.append("\t},")
    lines.append("}")
    return "\n".join(lines) + "\n"


def main():
    col = ensure_collection()
    records = {}
    for proto, name, center, size, ci in PARTS:
        add_box(col, proto, name, center, size)
        records.setdefault(proto, []).append((name, center, size, ci))
    text = export_lua(records)
    with open(OUT_PATH, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    return {"parts": {k: len(v) for k, v in records.items()}, "path": OUT_PATH}


result = main()
