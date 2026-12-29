"""Miras Seekarte fuers Ladebild: kleine Inseln mit den Spielmodellen auf dem gemalten Papier, dazu das Ruderboot einzeln.
blender -b --python karte_see.py -- papier.png ziel.png boot.png [breite] [samples] [zirkus]"""
import json, os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from memories import *
A = sys.argv[sys.argv.index("--") + 1:]; WID = int(A[3]) if len(A) > 3 else 960; SMP = int(A[4]) if len(A) > 4 else 16; HX, HY = 100, 52
def hgt(X, Y):
    h = .3 + .4 * noise.noise(V((X * .02, Y * .025, 9))) + .10 * noise.noise(V((X * .07, Y * .07, 3))); h += .6 * math.exp(-abs(X) / 3.) + .5 * math.exp(-abs(Y) / 3.)
    return max(.05, h + max(0, abs(X) / HX - .88) * max(0, abs(Y) / HY - .78) * 170)
def B(x, y, up=0.): return V((x, -y, hgt(x, -y) + up))            # y zaehlt wie auf dem Papier nach unten
reset(); PROP.update({"m_iron": (.06, .07, .08), "m_cloth": (.80, .74, .60), "m_plaster": (.84, .79, .68), "m_rock": (.34, .30, .25), "m_bark": (.17, .10, .06), "m_window": (.04, .06, .08), "w_watte1": (.93, .52, .64), "w_watte2": (.86, .76, .92), "w_wolke": (.95, .92, .88)})
nx, ny = 200, 104; v = [(-HX + 2 * HX * i / nx, -HY + 2 * HY * j / ny) for j in range(ny + 1) for i in range(nx + 1)]; w = nx + 1
pap = obj("papier", [(x, y, hgt(x, y)) for x, y in v], [[j * w + i, j * w + i + 1, (j + 1) * w + i + 1, (j + 1) * w + i] for j in range(ny) for i in range(nx)], None, True); uv = pap.data.uv_layers.new(name="u")
for l in pap.data.loops: c = pap.data.vertices[l.vertex_index].co; uv.data[l.index].uv = ((c.x + HX) / (2 * HX), (c.y + HY) / (2 * HY))
pm = mat("papier_m", (1, 1, 1), 0, .88); pap.data.materials.clear(); pap.data.materials.append(pm); nt = pm.node_tree; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"); im = nt.nodes.new("ShaderNodeTexImage"); im.image = bpy.data.images.load(os.path.abspath(A[0])); nt.links.new(im.outputs[0], b.inputs["Base Color"]); nt.links.new(im.outputs[1], b.inputs["Alpha"]); b.inputs["Specular IOR Level"].default_value = .2
def leaf():                                                          # Laub wie im Shader: Blattkarte, unten kuehl, oben sonnig
    m = next((m for m in bpy.data.materials if m.name.startswith("m_leaf") and not m.get("lf")), None)
    if not m: return
    m["lf"] = 1; nt = m.node_tree; N = nt.nodes.new; K = nt.links.new; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"); [nt.links.remove(l) for q in ("Base Color", "Alpha") for l in list(b.inputs[q].links)]
    im = N("ShaderNodeTexImage"); im.image = bpy.data.images.load(os.path.join(TEX, "leaf.png"), check_existing=True); vc = N("ShaderNodeVertexColor"); sp = N("ShaderNodeSeparateColor"); K(vc.outputs[0], sp.inputs[0]); a, c, d = (N("ShaderNodeMix") for _ in range(3))
    for q in (a, c, d): q.data_type = "RGBA"
    a.inputs[6].default_value = (.55, .85, .30, 1); a.inputs[7].default_value = (1.7, 1.55, .55, 1); a.clamp_factor = False; K(sp.outputs[1], a.inputs[0]); c.blend_type = d.blend_type = "MULTIPLY"; c.inputs[0].default_value = 1; d.inputs[0].default_value = .7; K(im.outputs[0], c.inputs[6]); K(a.outputs[2], c.inputs[7]); K(c.outputs[2], d.inputs[6]); K(sp.outputs[0], d.inputs[7]); K(d.outputs[2], b.inputs["Base Color"])
    ct = N("ShaderNodeMath"); ct.operation = "GREATER_THAN"; ct.inputs[1].default_value = .45; K(im.outputs[1], ct.inputs[0]); K(ct.outputs[0], b.inputs["Alpha"]); b.inputs["Roughness"].default_value = .7
q_ = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "suess.py")).read().split("\n"); COL, TEIG = [eval(next(l for l in q_ if l.startswith(k + " = ")).split(" = ", 1)[1]) for k in ("COL", "TEIG")]
PROP.update({"z_" + k: v for k, v in COL.items()}); PROP.update({"b_" + k: v for k, v in TEIG.items()})
cache = {}
def soften():
    for m in bpy.data.materials:                                      # Watte und Gelee kommen aus Spielshadern, hier einfache Farben
        k = m.name.split(".")[0]
        if m.node_tree and not m.get("ok") and k[:2] in ("w_", "e_", "z_", "b_", "s_", "c_", "f_", "la", "p_"):
            m["ok"] = 1; q = next((n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
            if q and k in PROP: [m.node_tree.links.remove(l) for l in list(q.inputs["Base Color"].links)]; q.inputs["Base Color"].default_value = (*PROP[k], 1); q.inputs["Roughness"].default_value = {"z": .25, "w": 1.}.get(k[0], .8)
def mini(name, loc, yaw=0., sc_=1., tilt=0.):
    if name not in cache:
        old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(MODELS, name + ".glb")); new = [o for o in bpy.data.objects if o not in old]; fixm(new); soften(); bpy.context.view_layer.update()
        cache[name] = [(o.data, o.matrix_world.copy()) for o in new if o.type == "MESH" and "-colonly" not in o.name and "-convcolonly" not in o.name and not o.name.startswith("Icosphere")]; [bpy.data.objects.remove(o) for o in new]
    M = Matrix.Translation(loc) @ Matrix.Rotation(math.radians(yaw), 4, "Z") @ Matrix.Rotation(math.radians(tilt), 4, "X") @ Matrix.Scale(sc_, 4)
    for d, m in cache[name]: o = bpy.data.objects.new(name, d); bpy.context.scene.collection.objects.link(o); o.matrix_world = M @ m

def insel(cx, cy, rx, ry, q, gras, sand, klippe, hoch=2.4):
    n = 90; R = lambda a: 1 + .09 * math.sin(3 * a + q) + .06 * math.sin(5 * a + q * 2.3); v = [B(cx, cy, hoch + .5)]; f = []; pr = ((.45, hoch + .45), (.82, hoch + .15), (.94, hoch), (1., hoch * .55), (1.02, -.2))
    for k in range(n):
        a = PI * 2 * k / n
        for s, h in pr: p = B(cx + rx * R(a) * s * C(a), cy + ry * R(a) * s * S(a)); v.append(V((p.x, p.y, p.z + h + .25 * noise.noise(V((C(a) * 4, S(a) * 4, s * 3 + q))))))
    m = len(pr)
    for k in range(n): j = (k + 1) % n; f.append([0, 1 + j * m, 1 + k * m]); [f.append([1 + k * m + i, 1 + j * m + i, 1 + j * m + i + 1, 1 + k * m + i + 1]) for i in range(m - 1)]
    o = obj("insel", [tuple(p) for p in v], f, mat("gras%d" % q, gras, 0, .95)); o.data.materials.append(mat("sand%d" % q, sand, 0, .95)); o.data.materials.append(mat("klippe%d" % q, klippe, 0, .9))
    for p in o.data.polygons: p.material_index = 0 if p.index % m < 2 else (1 if p.index % m == 2 else 2)
    import bmesh; bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free()
S, C = math.sin, math.cos; r = random.Random(3); h1 = 2.6
insel(-62, 15, 17, 11.5, 1.0, (.20, .33, .09), (.66, .50, .26), (.34, .25, .17)); insel(58, -10, 24, 17, 2.4, (.34, .47, .17), (.80, .60, .34), (.20, .10, .055))
mini("tower", B(-64, 10, h1), 14, .62)
for x, y, k in ((-73, 14, 0), (-70, 20, 2), (-55, 12, 1), (-52, 18, 0), (-60, 22, 2)): mini("tree%d" % k, B(x, y, h1 - .1), r.uniform(0, 360), .95)
for _ in range(6): leaf()
mini("lantern", B(-49.5, 21.5, h1 - .3), 0, 1.7); mini("steg", B(-43.5, 21.0, .6), 90, .8)
for i, y in enumerate((0, 7.0, 14.0, 21.5)): mini("torte%d" % i, B(60, -15, h1 + y * .42), 0, .40)
for i in range(6): a = i * PI / 3; mini("kerze", B(60, -15, h1 + 12.3) + V((1.8 * C(a), 1.8 * S(a), 0)), 0, .62)
for x, y, m, s, q in ((41, -10, "watte0", .9, 0), (44, -15, "watte1", 1., 40), (45, -6, "watte0", .8, 80), (40, -4.5, "watte1", .75, 0), (50, 1, "haus0", .72, 10), (57, 2.5, "haus1", .72, -8), (64, 1, "haus2", .72, 14), (71, -2, "gelee0", 1.6, 0), (75, -6, "gelee1", 1.3, 0), (76, -12, "gelee2", 1.5, 0), (46, .5, "cupcake", .9, 0)): mini(m, B(x, y, h1), q, s)
for x, y, m in ((48, -20, "lutscher0"), (52, -4, "lutscher1"), (70, -20, "lutscher2"), (74, -17, "lutscher0"), (68, -4, "lutscher2")): mini(m, B(x, y, h1), r.uniform(-20, 20), .85, -28)
mini("lantern", B(41, 3.0, h1 - .4), 0, 1.7)
if "zirkus" in A:
    q_ = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "zirkus.py")).read().split("\n"); CC = eval(next(l for l in q_ if l.startswith("CC = ")).split(" = ", 1)[1])
    for k_, c_ in CC.items(): PROP.update({"c_" + k_: c_, "f_" + k_: tuple(min(1., v_ * 1.12) for v_ in c_), "lampe_" + k_: (1., .72, .34)})
    PROP.update({"lampe_warm": (1., .72, .34), "p_wood": (.70, .46, .25)}); cx, cy = -10, -29
    insel(cx, cy, 17, 11, 3.1, (.24, .32, .11), (.72, .54, .30), (.42, .10, .07)); mini("zelt", B(cx + 1, cy + 1, h1), 0, .235); o_ = B(cx - 11, cy + 1.5, h1); mini("radgestell", o_, 0, .30); mini("radkranz", o_ + V((0, 0, 4.4)), 0, .30)
    for i in range(8): w_ = PI * 2 * i / 8 - PI / 2; mini("gondel", o_ + V((C(w_) * 3.6, 0, 4.4 + S(w_) * 3.6 - .75)), 0, .30)
    mini("eingang", B(cx + 1, cy + 8.6, h1 - .2), 0, .36); mini("karussell", B(cx + 11.5, cy + 3, h1), 0, .52); mini("kartenhaus", B(cx - 10, cy - 6, h1), 20, .55); mini("wagen0", B(cx + 9.5, cy - 6.5, h1), 30, .55); mini("ballons0", B(cx + 7, cy + 7, h1 - .1), 0, .9); mini("ballons1", B(cx - 6, cy + 7, h1 - .1), 0, .9)
if len(A) > 2:
    import karte_spiel; karte_spiel.fertig(lambda x, z: B(x, z), HX, HY, ((-80, 40), (80, 40), (-80, -40), (80, -40)), A[1], "see", WID, SMP)
    for o in list(bpy.data.objects):                                 # dasselbe Licht, dieselbe Kamera, nur das Boot
        if o.type == "MESH" and not o.is_shadow_catcher: o.hide_render = True
    s = bpy.context.scene; s.render.resolution_x, s.render.resolution_y = 300, 260; c = s.camera; el = math.radians(62); c.data.type = "ORTHO"; c.data.ortho_scale = 15; m = V((0, 0, 1.6)); c.location = m + V((0, -C(el), S(el))) * 200
    old = set(bpy.data.objects); mini("boat", V((0, 0, -.45)), -68, 2.5); t = [o for o in bpy.data.objects if o.is_shadow_catcher][0]; t.location.z += 1.0; s.render.filepath = os.path.abspath(A[2]); bpy.ops.render.render(write_still=True)
