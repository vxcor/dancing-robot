"""Throw A Rope - lasso rope model, stud style (blocky segments, no curved meshes).

Run headless:
  "C:/Program Files (x86)/Blender Foundation/Blender 5.3/blender.exe" -b -P build_rope.py

Units: 1 Blender unit = 1 Roblox stud. Loop radius ~3 studs (a 6-stud lasso next to a
5-stud character). Each rope segment is a square-section block, twisted 25 deg per
segment so the rope reads as braided without any round meshes.
"""
import bpy
import math
import os
from mathutils import Vector, Quaternion

HERE = os.path.dirname(os.path.abspath(__file__))
OUT_BLEND = os.path.join(HERE, "rope_lasso.blend")
OUT_FBX = os.path.join(HERE, "rope_lasso.fbx")
OUT_PNG = os.path.join(HERE, "rope_lasso_preview.png")

RADIUS = 3.0          # loop radius (studs)
SQUASH = 0.42         # Y squash: the loop lies flatter than a perfect circle
LOOP_SEGS = 48        # segments in the loop
TAIL_SEGS = 14        # segments in the tail
THICK = 0.36          # rope thickness (studs)
TWIST_DEG = 25.0      # twist per segment
ROPE_RGB = (0.85, 0.60, 0.36)

bpy.ops.wm.read_factory_settings(use_empty=True)


def loop_point(a):
    # angle 0 is the knot / junction point
    return Vector((RADIUS * math.cos(a), RADIUS * math.sin(a) * SQUASH, 0.0))


points = []
for i in range(LOOP_SEGS + 1):
    a = -2.0 * math.pi * i / LOOP_SEGS
    points.append(loop_point(a))

# tail leaves the junction, curls slightly down and out, like the reference sheet
start = points[-1]
tail_dir = Vector((1.0, -0.35, 0.0)).normalized()
tail = []
p = start
for k in range(TAIL_SEGS):
    step = 0.9 - 0.035 * k
    bend = Vector((0.0, 0.0, -0.09 * k))
    p = p + tail_dir * step + bend * 0.12
    tail.append(p.copy())
    tail_dir = (tail_dir + Vector((0.0, -0.05, 0.0))).normalized()
points = points + tail

seg_objs = []
for i in range(len(points) - 1):
    A, B = points[i], points[i + 1]
    d = (B - A)
    length = d.length + 0.04  # embed both ends into the neighbours
    d.normalize()
    mid = (A + B) * 0.5

    base = Quaternion(Vector((1, 0, 0)), 0.0).rotation_difference(d)
    twist = Quaternion(d, math.radians(TWIST_DEG * i))
    q = twist @ base

    bpy.ops.mesh.primitive_cube_add(size=1.0, location=mid)
    obj = bpy.context.active_object
    obj.name = f"RopeSeg_{i:03d}"
    obj.rotation_mode = 'QUATERNION'
    obj.rotation_quaternion = q
    obj.scale = (length, THICK, THICK)
    seg_objs.append(obj)

# junction knot: three stacked blocks wrapped over the start of the tail
knot_center = points[LOOP_SEGS] + Vector((0.5, 0.0, 0.0))
for j, (rot, size) in enumerate([((0, 0, 0), (1.2, THICK * 1.5, THICK * 1.5)),
                                 ((0, 0, 60), (1.0, THICK * 1.4, THICK * 1.4)),
                                 ((0, 0, -60), (1.0, THICK * 1.4, THICK * 1.4))]):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=knot_center + Vector((0, 0, 0.12 * j)))
    k = bpy.context.active_object
    k.name = f"RopeKnot_{j}"
    k.rotation_euler = tuple(math.radians(r) for r in rot)
    k.scale = size
    seg_objs.append(k)

# join into one rope object
bpy.ops.object.select_all(action='DESELECT')
for o in seg_objs:
    o.select_set(True)
bpy.context.view_layer.objects.active = seg_objs[0]
bpy.ops.object.join()
rope = bpy.context.active_object
rope.name = "Rope_Lasso"
bpy.ops.object.shade_flat()

# plastic-style material: flat colour, no texture (stud look comes from the blocks)
mat = bpy.data.materials.new("Rope_Plastic")
mat.use_nodes = True
bsdf = mat.node_tree.nodes.get("Principled BSDF")
bsdf.inputs["Base Color"].default_value = (*ROPE_RGB, 1.0)
bsdf.inputs["Roughness"].default_value = 0.55
rope.data.materials.append(mat)

# preview camera + light for a quick render check
bpy.ops.object.camera_add(location=(0, -17, 11))
cam = bpy.context.active_object
cam.rotation_euler = (Vector((0, 0, 0)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
bpy.context.scene.camera = cam
bpy.ops.object.light_add(type='SUN', location=(6, -6, 12))
bpy.context.active_object.data.energy = 3.0

scene = bpy.context.scene
scene.render.engine = 'BLENDER_EEVEE'
scene.render.resolution_x = 1280
scene.render.resolution_y = 720
scene.render.filepath = OUT_PNG
bpy.ops.render.render(write_still=True)

bpy.ops.object.select_all(action='DESELECT')
rope.select_set(True)
bpy.context.view_layer.objects.active = rope
bpy.ops.export_scene.fbx(filepath=OUT_FBX, use_selection=True, apply_unit_scale=True,
                         apply_scale_options='FBX_SCALE_UNITS', bake_space_transform=False)
bpy.ops.wm.save_as_mainfile(filepath=OUT_BLEND)
print("ROPE OK: segments =", len(seg_objs))
