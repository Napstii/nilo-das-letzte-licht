"""Tuch ueber Kopirrs Automaten: echtes Stofftuch, faellt in Blender ueber den Kasten.  blender -b --python cyber_fest.py -- tuch"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cyber_teile import *
def tuch():
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, -.05, 1.75)); k = bpy.context.object; k.scale = (2.3, 1.95, 3.5); bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, 3.72)); k2 = bpy.context.object; k2.scale = (1.9, .4, .7)
    bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, 0)); b = bpy.context.object
    for q in (k, k2, b): q.modifiers.new("c", "COLLISION"); q.collision.thickness_outer = .03; q.collision.cloth_friction = 18
    n = 62; g = 4.1; bpy.ops.mesh.primitive_grid_add(x_subdivisions=n, y_subdivisions=n, size=2 * g, location=(.05, -.05, 4.25), rotation=(0, 0, .13)); t = bpy.context.object
    m = t.modifiers.new("cl", "CLOTH"); s = m.settings; s.quality = 7; s.mass = .35; s.tension_stiffness = s.compression_stiffness = 18; s.shear_stiffness = 8; s.bending_stiffness = 1.2; s.air_damping = 1.4; m.collision_settings.distance_min = .02; m.collision_settings.use_self_collision = True; m.collision_settings.self_distance_min = .025; m.point_cache.frame_end = 90
    sc = bpy.context.scene; sc.frame_end = 90
    for f in range(1, 91): sc.frame_set(f)
    dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(t.evaluated_get(dg)); me.transform(t.matrix_world); print('HOEHE', max(v.co.z for v in me.vertices)); [bpy.data.objects.remove(q) for q in (k, k2, b, t)]
    o = bpy.data.objects.new("tuch", me); sc.collection.objects.link(o); bpy.context.view_layer.objects.active = o; o.select_set(True)
    for v in me.vertices: v.co.z = max(v.co.z, .015)
    me.materials.clear(); me.materials.append(mat("w_violett", (.17, .02, .30), 0, .75)); [setattr(p, "use_smooth", True) for p in me.polygons]
    mo = o.modifiers.new("d", "SOLIDIFY"); mo.thickness = .02; mo = o.modifiers.new("s", "SUBSURF"); mo.levels = 0; mo.render_levels = 0
    aus("tuch_automat", [o], [], False)
if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
