# Build the plaza pieces (floor, curbs, throw pad, teleports, four towers) in
# Blender and export them as Luau data for Roblox.
#
# Run inside Blender with the MCP tool, e.g.:
#   exec(open(r"<repo>/throw-a-rope/blender/build_plaza.py", encoding="utf-8").read())
#
# Coordinates are in Roblox space (Y up, studs). ThrowPad, Teleports and Tower are
# relative to the pivot the old Studio models used (ThrowPad pivot (0, 3.5, -100),
# Teleports pivot (0, 3.2, 60), Tower pivot at its tower center with Y 8.8), so the
# Studio side can place them at the old pivots. PlazaFloor is absolute (origin 0,0,0).
#
# Output: blender/models/plaza_blocks.lua

import bpy
import bmesh
import os

try:
    _HERE = os.path.dirname(os.path.abspath(__file__))
except NameError:  # exec() from the Blender MCP has no __file__
    _HERE = r"C:/Users/Sliman/Desktop/claude/Project 1/.claude/worktrees/beautiful-yalow-465a91/throw-a-rope/blender"
OUT_PATH = os.path.join(_HERE, "models", "plaza_blocks.lua")
COL_NAME = "MapPlaza"

PALETTE = {
    1: (255, 240, 220),   # cream curb / tower body
    2: (255, 120, 180),   # pink roof / throw pad
    3: (255, 215, 80),    # gold
    4: (163, 162, 165),   # label grey
    5: (90, 160, 255),    # home pad blue
    6: (170, 220, 255),   # window glass
    7: (160, 160, 240),   # lavender stone
    8: (255, 250, 240),   # pale rim
    9: (240, 200, 180),   # sill / trim
    10: (150, 230, 90),   # grass fill under the terrace
}

RECORDS = {}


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


# ------------------------------------------------------------ PlazaFloor
F = "PlazaFloor"
add(F, "StonePlaza", (0, 0.1, 0), (200, 0.6, 200), 7)
add(F, "Medallion", (0, 0.45, 0), (10, 0.2, 10), 3)
for sx in (-1, 1):
    for sz in (-1, 1):
        add(F, "MedalTile_%d_%d" % (sx, sz), (8.0 * sx, 0.45, 8.0 * sz), (2, 0.2, 2), 2)
# curbs: north is split so the throw pad (x -20..20) keeps its opening
add(F, "BorderN_A", (-60.5, 0.6, -99), (79, 0.8, 2), 1)
add(F, "BorderN_B", (60.5, 0.6, -99), (79, 0.8, 2), 1)
add(F, "BorderS", (0, 0.6, 99), (200, 0.8, 2), 1)
add(F, "BorderW", (-99, 0.6, 0), (2, 0.8, 196), 1)
add(F, "BorderE", (99, 0.6, 0), (2, 0.8, 196), 1)

# ------------------------------------------------------------- ThrowPad
T = "ThrowPad"
add(T, "Tier1", (0, -3.25, 0), (40, 1.6, 30), 2)
add(T, "Tier2", (0, -2.45, 0), (26, 1.6, 18), 2)
add(T, "Tier3", (0, -1.65, 0), (14, 1.6, 10), 2)
add(T, "TrimN", (0, -2.35, -14.7), (40, 0.3, 0.6), 3)
add(T, "TrimS", (0, -2.35, 14.7), (40, 0.3, 0.6), 3)
add(T, "TrimW", (-19.7, -2.35, 0), (0.6, 0.3, 30), 3)
add(T, "TrimE", (19.7, -2.35, 0), (0.6, 0.3, 30), 3)
add(T, "ThrowMark", (0, -0.85, 0), (6, 0.2, 6), 3)
add(T, "ThrowLabel", (0, 3.55, 0), (1, 1, 1), 4)

# ----------------------------------------------------------- Teleports
TP = "Teleports"
for cx, name, ci in ((-45, "Home", 5), (45, "Hub", 3)):
    add(TP, name + "Pad", (cx, -2.85, 0), (12, 0.8, 12), ci)
    add(TP, name + "RimN", (cx, -2.35, -5.5), (12, 0.3, 1), 8)
    add(TP, name + "RimS", (cx, -2.35, 5.5), (12, 0.3, 1), 8)
    add(TP, name + "RimW", (cx - 5.5, -2.35, 0), (1, 0.3, 10), 8)
    add(TP, name + "RimE", (cx + 5.5, -2.35, 0), (1, 0.3, 10), 8)
    add(TP, name + "Label", (cx, 2.75, 0), (1, 1, 1), 4)

# ------------------------------------------------------------ Terrace
# Raised terrace under the throw pad, north edge of the plaza. Absolute coordinates.
# The pad sits on top of it: ThrowPad pivot moves to Y 6.05 in Studio (terrace top 2.0).
# Footprint stops at z -115.05 (track start) and x +-20.1 (plaza border gap is +-21).
# FillN sits on the grass strip north of the plaza edge (z -100), the base sits on the
# plaza top (0.4) and the treads below form the front approach.
T2 = "Terrace"
add(T2, "Fill", (0, 0.1, -107.525), (40.2, 0.6, 15.05), 10)
add(T2, "Base", (0, 1.2, -100), (40.2, 1.6, 30.1), 7)
# stepped approach on the front: four 2.5-deep treads, 0.4 rise each, from the
# plaza top (0.4) up to the terrace top (2.0)
add(T2, "Tread4", (0, 1.2, -83.7), (40.2, 1.6, 2.5), 8)
add(T2, "Tread3", (0, 1.0, -81.2), (40.2, 1.2, 2.5), 8)
add(T2, "Tread2", (0, 0.8, -78.7), (40.2, 0.8, 2.5), 8)
add(T2, "Tread1", (0, 0.6, -76.2), (40.2, 0.4, 2.5), 8)

# -------------------------------------------------------------- Tower
W = "Tower"
add(W, "Plinth", (0, -8.2, 0), (12, 1.2, 12), 7)
add(W, "Body", (0, -2.8, 0), (10, 12, 10), 1)
for sx in (-1, 1):
    for sz in (-1, 1):
        add(W, "CornerPost_%d_%d" % (sx, sz), (5.2 * sx, -2.9, 5.2 * sz), (1, 11.6, 1), 2)
for sign in (-1, 1):
    add(W, "WinX_%d" % sign, (5.15 * sign, -2.8, 0), (0.4, 2.6, 2.0), 6)
    add(W, "SillX_%d" % sign, (5.3 * sign, -4.2, 0), (0.6, 0.3, 2.4), 9)
    add(W, "WinZ_%d" % sign, (0, -2.8, 5.15 * sign), (2.0, 2.6, 0.4), 6)
    add(W, "SillZ_%d" % sign, (0, -4.2, 5.3 * sign), (2.4, 0.3, 0.6), 9)
add(W, "Roof1", (0, 3.75, 0), (12, 1.3, 12), 2)
add(W, "Roof2", (0, 4.95, 0), (9, 1.3, 9), 2)
add(W, "Roof3", (0, 6.15, 0), (6, 1.3, 6), 2)
add(W, "Finial", (0, 7.7, 0), (1, 2.1, 1), 3)


# ------------------------------------------------------------- export
def fmt(v):
    return "%g" % (round(v, 3) + 0.0)


def export_lua():
    lines = [
        "-- PlazaData: plaza floor, curbs, throw pad, teleports and towers built in Blender.",
        "-- ThrowPad is relative to pivot (0,6.05,-100) (on top of Terrace), Teleports to (0,3.2,60),",
        "-- Tower to its tower center with Y 8.8. PlazaFloor and Terrace are absolute.",
        "-- Positions and sizes in studs, Roblox Y-up. Generated by blender/build_plaza.py.",
        "return {",
        "\tColors = {",
    ]
    for k in sorted(PALETTE):
        r, g, b = PALETTE[k]
        lines.append("\t\t[%d] = {%d, %d, %d}," % (k, r, g, b))
    lines.append("\t},")
    lines.append("\tProps = {")
    for proto in ["PlazaFloor", "Terrace", "ThrowPad", "Teleports", "Tower"]:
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
