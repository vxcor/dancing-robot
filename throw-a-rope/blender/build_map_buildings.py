# Build the base house (BaseHouse) and the training station (TrainingStation) in
# Blender and export them as Luau data for Roblox.
#
# Run inside Blender with the MCP tool, e.g.:
#   exec(open(r"<repo>/throw-a-rope/blender/build_map_buildings.py", encoding="utf-8").read())
#
# Coordinates are written in Roblox space (Y up, studs) and every prototype
# sits on its ground: BaseHouse at the center of its walls' bottom face,
# TrainingStation at the center of its platform's bottom face. The Studio side
# (ReplicatedStorage.BuildingData) anchors these origins to the old models.
#
# Output: blender/models/map_buildings_blocks.lua

import bpy
import bmesh
import os

try:
    _HERE = os.path.dirname(os.path.abspath(__file__))
except NameError:  # exec() from the Blender MCP has no __file__
    _HERE = r"C:/Users/Sliman/Desktop/claude/Project 1/.claude/worktrees/beautiful-yalow-465a91/throw-a-rope/blender"
OUT_PATH = os.path.join(_HERE, "models", "map_buildings_blocks.lua")
COL_NAME = "MapBuildings"

PALETTE = {
    1: (255, 240, 220),   # cream wall
    2: (220, 170, 110),   # wood frame
    3: (235, 90, 90),     # roof red
    4: (250, 120, 110),   # roof light
    5: (245, 200, 160),   # trim
    6: (90, 160, 255),    # door blue
    7: (170, 220, 255),   # window glass
    8: (160, 160, 240),   # lavender platform
    9: (255, 120, 200),   # flower pink
    10: (255, 250, 240),  # flower white
    11: (120, 110, 130),  # chimney grey
    12: (255, 215, 80),   # gold
    13: (240, 140, 120),  # coral pillar
    14: (163, 162, 165),  # label grey
    15: (170, 110, 80),   # planter brown
}

RECORDS = {}  # proto -> list of (name, p, s, ci), Roblox space


def ensure_collection():
    col = bpy.data.collections.get(COL_NAME)
    if col is None:
        col = bpy.data.collections.new(COL_NAME)
        bpy.context.scene.collection.children.link(col)
    for o in list(col.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    return col


COL = ensure_collection()


def add(proto, name, p, s, ci):
    """p, s in Roblox space. Blender location = (x, -z, y), scale = (sx, sz, sy)."""
    px, py, pz = p
    sx, sy, sz = s
    mesh = bpy.data.meshes.new(proto + "_" + name + "_mesh")
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(proto + "_" + name, mesh)
    obj.location = (px, -pz, py)
    obj.scale = (sx, sz, sy)
    COL.objects.link(obj)
    RECORDS.setdefault(proto, []).append((name, p, s, ci))


# ---------------------------------------------------------------- BaseHouse
H = "BaseHouse"
add(H, "Walls", (0, 4, 0), (14, 8, 12), 1)
add(H, "Skirt", (0, 0.32, 0), (14.3, 0.62, 12.3), 5)
add(H, "TrimBand", (0, 6.2, 0), (14.4, 0.4, 12.4), 5)
for sx in (-1, 1):
    for sz in (-1, 1):
        add(H, "Post_%d_%d" % (sx, sz), (7.0 * sx, 4.2, 6.0 * sz), (1.0, 8.4, 1.0), 2)

# windows: two per face (not on the door face); frame embeds 0.1 into the wall
WIN_U = (-4, 4)
for u in WIN_U:
    for sign in (1, -1):
        # X faces (+X is the door face; its windows sit beside the door)
        add(H, "WinFrameX_%d_%d" % (sign, u), (7.15 * sign, 4.9, u), (0.5, 3.0, 2.8), 2)
        add(H, "WinPaneX_%d_%d" % (sign, u), (7.2 * sign, 4.9, u), (0.3, 2.6, 2.4), 7)
        # Z faces
        add(H, "WinFrameZ_%d_%d" % (sign, u), (u, 4.9, 6.15 * sign), (2.8, 3.0, 0.5), 2)
        add(H, "WinPaneZ_%d_%d" % (sign, u), (u, 4.9, 6.2 * sign), (2.4, 2.6, 0.3), 7)

# flower planters under the two +X windows
for u in WIN_U:
    add(H, "Planter_%d" % u, (7.5, 3.0, u), (1.0, 0.6, 3.0), 15)
    add(H, "FlowerA_%d" % u, (7.5, 3.6, u - 0.8), (0.6, 0.6, 0.6), 9)
    add(H, "FlowerB_%d" % u, (7.5, 3.6, u + 0.8), (0.6, 0.6, 0.6), 10)

# door: frame, leaf, two panels, transom, doorstep
add(H, "DoorFrame", (7.2, 3.1, 0), (0.5, 6.2, 4.2), 2)
add(H, "DoorLeaf", (7.2, 2.6, 0), (0.4, 5.2, 3.0), 6)
add(H, "DoorPanelA", (7.45, 1.8, -0.8), (0.3, 2.0, 1.2), 6)
add(H, "DoorPanelB", (7.45, 1.8, 0.8), (0.3, 2.0, 1.2), 6)
add(H, "Transom", (7.45, 5.6, 0), (0.3, 0.8, 2.8), 7)
add(H, "DoorStep", (8.5, 0.3, 0), (3.0, 0.6, 4.0), 8)

# roof: stepped rows, ridge, chimney with cap
add(H, "Roof1", (0, 8.55, 0), (16, 1.3, 14), 3)
add(H, "Roof2", (0, 9.7, 0), (13, 1.2, 11), 4)
add(H, "Roof3", (0, 10.8, 0), (10, 1.2, 8), 3)
add(H, "Ridge", (0, 11.75, 0), (6, 0.9, 5), 4)
add(H, "Chimney", (4.0, 10.9, -3.0), (1.6, 3.8, 1.6), 11)
add(H, "ChimneyCap", (4.0, 12.95, -3.0), (2.0, 0.5, 2.0), 11)

# ---------------------------------------------------------- TrainingStation
T = "TrainingStation"
add(T, "Platform", (0, 0.4, 0), (9, 0.8, 7), 8)
add(T, "TrimFront", (0, 0.85, 3.3), (9.0, 0.14, 0.4), 12)
add(T, "TrimBack", (0, 0.85, -3.3), (9.0, 0.14, 0.4), 12)
for sx in (-1, 1):
    for sz in (-1, 1):
        add(T, "Pillar_%d_%d" % (sx, sz), (4.0 * sx, 3.4, 3.0 * sz), (1.0, 6.0, 1.0), 13)
add(T, "Crossbar", (0, 6.4, 0), (9, 0.8, 7), 12)
add(T, "WeightA", (-2.5, 1.75, 0), (2, 2, 2), 12)
add(T, "WeightB", (2.5, 1.75, 0), (2, 2, 2), 12)
add(T, "StationLabel", (0, 9.9, 0), (1, 1, 1), 14)


# ----------------------------------------------------------------- export
def fmt(v):
    return "%g" % (round(v, 3) + 0.0)


def export_lua():
    lines = [
        "-- MapBuildingData: base house and training station built in Blender.",
        "-- Origins: BaseHouse at the bottom center of its walls, TrainingStation at the bottom",
        "-- center of its platform. Positions and sizes in studs, Roblox Y-up.",
        "-- Generated by blender/build_map_buildings.py; change the script, not this file.",
        "return {",
        "\tColors = {",
    ]
    for k in sorted(PALETTE):
        r, g, b = PALETTE[k]
        lines.append("\t\t[%d] = {%d, %d, %d}," % (k, r, g, b))
    lines.append("\t},")
    lines.append("\tProps = {")
    for proto in ["BaseHouse", "TrainingStation"]:
        lines.append("\t\t%s = {" % proto)
        for name, p, s, ci in RECORDS[proto]:
            lines.append('\t\t\t{ n = "%s", p = {%s, %s, %s}, s = {%s, %s, %s}, c = %d },' % (
                name, fmt(p[0]), fmt(p[1]), fmt(p[2]), fmt(s[0]), fmt(s[1]), fmt(s[2]), ci))
        lines.append("\t\t},")
    lines.append("\t},")
    lines.append("}")
    return "\n".join(lines) + "\n"


text = export_lua()
with open(OUT_PATH, "w", encoding="utf-8", newline="\n") as f:
    f.write(text)

result = {"parts": {k: len(v) for k, v in RECORDS.items()}, "path": OUT_PATH}
