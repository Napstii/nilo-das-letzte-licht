"""Gemeinsames der Miniaturkarten vom Schlummerland und von Aquarialand: gewoelbtes Blatt mit dem gemalten Bild, Spielmodelle als Miniaturen."""
import json, os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from memories import *
import glob, re
S, C = math.sin, math.cos; cache = {}
def farbtafel():
    """Hauptfarbe jedes Spielmaterials aus assets/materials lesen (dort stehen Shaderwerte, die Blender nicht kennt)"""
    o = {}
    for f in glob.glob(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "materials", "*.tres")):
        t = open(f).read(); q = re.search(r"(?:albedo_color|shader_parameter/(?:paint|a|col|tint|farbe)) = Color\(([^)]*)\)", t)
        if q: v = [min(1., float(x)) for x in q.group(1).split(",")]; o[os.path.basename(f)[:-5]] = tuple(v[:3]) + ((max(.35, v[3]),) if "transparency = 1" in t else ())
    return o
TAB = farbtafel(); LEUCHT = ("d_fenster", "d_leucht", "lampe_gelb", "lampe_warm", "a_sternlicht", "a_roehre", "a_perle")
def blatt(HX, HY, hgt, bild, nx, ny, hoch=None, tiefe=1., rau=.88, glanz=.2, lack=0.):
    v = [(-HX + 2 * HX * i / nx, -HY + 2 * HY * j / ny) for j in range(ny + 1) for i in range(nx + 1)]; w = nx + 1
    p = obj("papier", [(x, y, hgt(x, y)) for x, y in v], [[j * w + i, j * w + i + 1, (j + 1) * w + i + 1, (j + 1) * w + i] for j in range(ny) for i in range(nx)], None, True); uv = p.data.uv_layers.new(name="u")
    for l in p.data.loops: c = p.data.vertices[l.vertex_index].co; uv.data[l.index].uv = ((c.x + HX) / (2 * HX), (c.y + HY) / (2 * HY))
    m = mat("papier_m", (1, 1, 1), 0, rau); p.data.materials.clear(); p.data.materials.append(m); nt = m.node_tree; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"); im = nt.nodes.new("ShaderNodeTexImage"); im.image = bpy.data.images.load(os.path.abspath(bild)); nt.links.new(im.outputs[0], b.inputs["Base Color"]); nt.links.new(im.outputs[1], b.inputs["Alpha"]); b.inputs["Specular IOR Level"].default_value = glanz; b.inputs["Coat Weight"].default_value = lack; b.inputs["Coat Roughness"].default_value = .12
    if hoch: h = nt.nodes.new("ShaderNodeTexImage"); h.image = bpy.data.images.load(os.path.abspath(hoch)); h.image.colorspace_settings.name = "Non-Color"; bu = nt.nodes.new("ShaderNodeBump"); bu.inputs["Strength"].default_value = 1.; bu.inputs["Distance"].default_value = tiefe; nt.links.new(h.outputs[0], bu.inputs["Height"]); nt.links.new(bu.outputs[0], b.inputs["Normal"])
    return p
def faerben(tab, leuchtet=()):
    """Stoffe, deren Farbe im Spiel aus Shadern oder Materialdateien kommt, bekommen hier einfache Farben"""
    for m in bpy.data.materials:
        k = m.name.split(".")[0]
        if not m.node_tree or m.get("ok") or k not in tab: continue
        q = next((n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
        if q is None: continue
        f = tab[k]; m["ok"] = 1; [m.node_tree.links.remove(l) for l in list(q.inputs["Base Color"].links)]; q.inputs["Base Color"].default_value = (*f[:3], 1); q.inputs["Alpha"].default_value = f[3] if len(f) > 3 else 1.; q.inputs["Roughness"].default_value = .55; q.inputs["Emission Strength"].default_value = 0.
        if k in leuchtet: q.inputs["Emission Color"].default_value = (*f[:3], 1); q.inputs["Emission Strength"].default_value = 1.8
def mini(name, loc, yaw=0., sc_=1., ohne=()):
    if name not in cache:
        old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(MODELS, name + ".glb")); new = [o for o in bpy.data.objects if o not in old]; fixm(new); faerben(TAB, LEUCHT); bpy.context.view_layer.update()
        dg = bpy.context.evaluated_depsgraph_get(); cache[name] = [((bpy.data.meshes.new_from_object(o.evaluated_get(dg), depsgraph=dg) if any(m.type == "ARMATURE" for m in o.modifiers) else o.data), o.matrix_world.copy()) for o in new if o.type == "MESH" and "colonly" not in o.name and not o.name.startswith(("Icosphere", *ohne))]; [bpy.data.objects.remove(o) for o in new]
    M = Matrix.Translation(loc) @ Matrix.Rotation(math.radians(yaw), 4, "Z") @ (sc_ if isinstance(sc_, Matrix) else Matrix.Scale(sc_, 4))
    for d, m in cache[name]: o = bpy.data.objects.new(name, d); bpy.context.scene.collection.objects.link(o); o.matrix_world = M @ m
def flach(k, h): return Matrix.Diagonal((k, k, h, 1))                  # gestaucht, sonst verdeckt Hohes alles dahinter
