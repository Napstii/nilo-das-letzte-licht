"""Messingfassung der Minimap, wie der Deckelrand einer alten Taschenuhr: Wulst, Raendelung, Schrauben und oben die Oese von Nilos Laterne.
blender -b --python blender/minirahmen.py  -> assets/textures/minirahmen.png (Innenradius = 0.40 der Bildbreite)"""
import bpy, math, os, random
from mathutils import Vector
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); random.seed(4)
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
def stoff(n, c, metall, rau, flecken=.0):
    m = bpy.data.materials.new(n); m.use_nodes = True; nt = m.node_tree; b = next(q for q in nt.nodes if q.type == "BSDF_PRINCIPLED"); b.inputs["Metallic"].default_value = metall
    t = nt.nodes.new("ShaderNodeTexNoise"); t.inputs["Scale"].default_value = 7; t.inputs["Detail"].default_value = 8; r = nt.nodes.new("ShaderNodeValToRGB"); r.color_ramp.elements[0].position = .38; r.color_ramp.elements[1].position = .66; r.color_ramp.elements[0].color = (*[v * (1 - flecken) for v in c], 1); r.color_ramp.elements[1].color = (*c, 1)
    q = nt.nodes.new("ShaderNodeMapRange"); q.inputs["To Min"].default_value = rau + .18; q.inputs["To Max"].default_value = rau; nt.links.new(t.outputs[0], r.inputs[0]); nt.links.new(r.outputs[0], b.inputs["Base Color"]); nt.links.new(t.outputs[0], q.inputs["Value"]); nt.links.new(q.outputs[0], b.inputs["Roughness"]); return m
MESSING, DUNKEL, STAHL = stoff("messing", (.78, .47, .15), 1, .24, .45), stoff("dunkel", (.10, .055, .035), .6, .5, .3), stoff("stahl", (.62, .58, .52), 1, .3, .3)
def ring(profil, m, wellen=0, tiefe=0.0, n=720):
    v, f = [], []
    for i in range(n):
        a = i / n * math.tau; k = tiefe * (abs(math.sin(a * wellen / 2)) ** .7) if wellen else 0
        for r, z, w in profil: v.append(((r - k * w) * math.cos(a), (r - k * w) * math.sin(a), z))
    p = len(profil)
    for i in range(n):
        for j in range(p - 1): a, b = i * p + j, ((i + 1) % n) * p + j; f.append((a, b, b + 1, a + 1))
    me = bpy.data.meshes.new("r"); me.from_pydata(v, [], f); me.update(); o = bpy.data.objects.new("r", me); sc.collection.objects.link(o); me.materials.append(m); [setattr(q, "use_smooth", True) for q in me.polygons]; return o
def bogen(r, br, h, n=12, z0=0): return [(r + br * math.cos(t), z0 + h * math.sin(t), 0) for t in [math.pi * i / n for i in range(n + 1)]]
ring([(r, z, 0) for r, z, _ in bogen(.832, .032, .05)], MESSING)                                  # innerer Wulst am Glas
ring([(.862, .012, 0), (.905, .006, 0)], DUNKEL)                                                  # dunkle Rille
ring([(.968, 0, 1), (.965, .05, 1), (.950, .068, .5), (.915, .070, 0), (.898, .055, 0), (.895, 0, 0)], MESSING, 96, .016)   # geraendelter Aussenring
for i in range(4):
    a = math.radians(45 + 90 * i); x, y = .883 * math.cos(a), .883 * math.sin(a); bpy.ops.mesh.primitive_uv_sphere_add(segments=40, ring_count=20, radius=.034, location=(x, y, .045)); o = bpy.context.object; o.scale.z = .55; o.data.materials.append(STAHL); bpy.ops.object.shade_smooth()
    s = bpy.data.objects.new("s", bpy.data.meshes.new("s")); bpy.ops.mesh.primitive_cube_add(size=1, location=(x, y, .066), rotation=(0, 0, random.uniform(0, 3))); q = bpy.context.object; q.scale = (.060, .0085, .02); q.data.materials.append(DUNKEL)
sc.camera = bpy.data.objects.new("c", bpy.data.cameras.new("c")); sc.collection.objects.link(sc.camera); sc.camera.location = (0, 0, 5); sc.camera.data.type = "ORTHO"; sc.camera.data.ortho_scale = 2.0
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.30, .33, .42, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .7
for ort, e, g, c in (((-2.2, 2.6, 3), 160, 1.2, (1, .93, .80)), ((2.6, -1.2, 2), 40, 2.0, (.75, .84, 1)), ((0, 3, .8), 50, 1.0, (1, .9, .75))):
    l = bpy.data.objects.new("l", bpy.data.lights.new("l", "AREA")); l.data.energy = e; l.data.size = g; l.data.color = c; l.location = ort; l.rotation_euler = (-Vector(ort)).to_track_quat("-Z", "Y").to_euler(); sc.collection.objects.link(l)
sc.render.engine = "CYCLES"; sc.cycles.samples = 96; sc.cycles.use_denoising = False; sc.render.film_transparent = True; sc.render.resolution_x = sc.render.resolution_y = 512; sc.view_settings.view_transform = "Standard"; sc.render.image_settings.color_mode = "RGBA"; sc.render.filepath = os.path.join(ROOT, "assets", "textures", "minirahmen.png"); bpy.ops.render.render(write_still=True)
