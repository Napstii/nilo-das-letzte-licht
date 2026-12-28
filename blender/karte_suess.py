"""Stellt die Spielmodelle als Miniaturen auf die Karte vom Suessen Paradies.
blender -b --python karte_suess.py -- papier.png level.json ziel.png [breite] [samples]"""
import json, os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from memories import *
import numpy as np
import suess_common as sc
A = sys.argv[sys.argv.index("--") + 1:]; WID = int(A[3]) if len(A) > 3 else 960; SMP = int(A[4]) if len(A) > 4 else 16; HX, HY = 176, 136
def hgt(X, Y):
    h = .3 + .4 * noise.noise(V((X * .02, Y * .025, 5))) + .10 * noise.noise(V((X * .07, Y * .07, 8)))
    for c in (-HX / 3, HX / 3): h += .7 * math.exp(-abs(X - c) / 4.)
    return max(.05, h + .6 * math.exp(-abs(Y) / 4.) + max(0, abs(X) / HX - .88) * max(0, abs(Y) / HY - .80) * 190)
def B(x, z, up=0.): X, Y = x, -(z + 12); return V((X, Y, hgt(X, Y) + up))
reset(); PROP.update({"m_iron": (.06, .07, .08), "m_cloth": (.80, .74, .60), "w_watte1": (.93, .52, .64), "w_watte2": (.86, .76, .92), "w_wolke": (.95, .92, .88)})
nx, ny = 176, 136; v = [(-HX + 2 * HX * i / nx, -HY + 2 * HY * j / ny) for j in range(ny + 1) for i in range(nx + 1)]; w = nx + 1
pap = obj("papier", [(x, y, hgt(x, y)) for x, y in v], [[j * w + i, j * w + i + 1, (j + 1) * w + i + 1, (j + 1) * w + i] for j in range(ny) for i in range(nx)], None, True); uv = pap.data.uv_layers.new(name="u")
for l in pap.data.loops: c = pap.data.vertices[l.vertex_index].co; uv.data[l.index].uv = ((c.x + HX) / (2 * HX), (c.y + HY) / (2 * HY))
pm = mat("papier_m", (1, 1, 1), 0, .88); pap.data.materials.clear(); pap.data.materials.append(pm); nt = pm.node_tree; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"); im = nt.nodes.new("ShaderNodeTexImage"); im.image = bpy.data.images.load(os.path.abspath(A[0])); nt.links.new(im.outputs[0], b.inputs["Base Color"]); nt.links.new(im.outputs[1], b.inputs["Alpha"]); b.inputs["Specular IOR Level"].default_value = .2
q_ = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "suess.py")).read().split("\n"); COL, TEIG = [eval(next(l for l in q_ if l.startswith(k + " = ")).split(" = ", 1)[1]) for k in ("COL", "TEIG")]
PROP.update({"z_" + k: v for k, v in COL.items()}); PROP.update({"b_" + k: v for k, v in TEIG.items()})
cache = {}
def soften():
    for m in bpy.data.materials:                                      # Watte und Gelee kommen aus Spielshadern, hier einfache Farben
        k = m.name.split(".")[0]
        if m.node_tree and not m.get("ok") and k[:2] in ("w_", "e_", "z_", "b_", "s_"):
            m["ok"] = 1; q = next((n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
            if q and k in PROP: [m.node_tree.links.remove(l) for l in list(q.inputs["Base Color"].links)]; q.inputs["Base Color"].default_value = (*PROP[k], 1); q.inputs["Roughness"].default_value = {"z": .25, "w": 1.}.get(k[0], .8)
def mini(name, loc, yaw=0., sc_=1., tilt=0.):
    if name not in cache:
        old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(MODELS, name + ".glb")); new = [o for o in bpy.data.objects if o not in old]; fixm(new); soften(); bpy.context.view_layer.update()
        cache[name] = [(o.data, o.matrix_world.copy()) for o in new if o.type == "MESH" and "-colonly" not in o.name and "-convcolonly" not in o.name and not o.name.startswith("Icosphere")]; [bpy.data.objects.remove(o) for o in new]
    M = Matrix.Translation(loc) @ Matrix.Rotation(math.radians(yaw), 4, "Z") @ Matrix.Rotation(math.radians(tilt), 4, "X") @ Matrix.Scale(sc_, 4)
    for d, m in cache[name]: o = bpy.data.objects.new(name, d); bpy.context.scene.collection.objects.link(o); o.matrix_world = M @ m
def at(f, x, z): return float(f(np.array([[x]]), np.array([[z]]))[0, 0])
SC = {"haus0": 1.35, "haus1": 1.35, "haus2": 1.35, "brunnen": 1.7, "cupcake": 1.7, "stange_gross": 1.5, "boat": 2.6, "steg": 1.5, "kandis": 1.6, "zucker": 1.5, "wolke": 1.0, "waffelwand": 1.4, "brauseflasche": 2.0, "tisch": 2.0, "zaun": 1.7}
lamps = set()
for e in json.load(open(A[1])):
    x, y, z = e["p"]; f = e["f"][:-4]; n = e["n"]
    if f in SC and not (abs(x) < 34 and -112 < z < -44): mini(f, B(x, z, 13 if f == "wolke" else 0), e["r"], SC[f] * e["k"])
    elif f == "schokowuerfel": gx = float(sc.height([[x]], [[z]])[0, 0]); mini(f, B(x, z, max(0, (y - gx) * .5)), e["r"], 1.25 * e["k"])
    elif f == "waffelsteg" and -14 < z < 0 or f == "waffelsteg" and z < -60: mini(f, B(x, z, .2 if z > -40 else (y - 3.7) * .8), e["r"], 1.0)
    elif n.startswith("Gelee"): mini("gelee%d" % (len(lamps) % 3), B(x, z), 0, 2.2) if not (abs(x) < 34 and -112 < z < -44) else None
    elif n == "Laden": mini("kaufladen", B(x, z), 0, 1.9)
    elif n.startswith("Kanone"): mini("knallkanone", B(x, z), 200, 2.4)
    elif n.startswith("Laterne") and (round(x), round(z)) not in lamps:
        lamps.add((round(x), round(z)))
        if not (abs(x) < 34 and -112 < z < -44): mini("lantern", B(x, z), 0, 2.0)
for i, y in enumerate((0, 7.0, 14.0, 21.5)): mini("torte%d" % i, B(0, -78, y * .92), 0, .92)
for i in range(6): a = i * PI / 3; mini("kerze", B(0, -78) + V((4.2 * C(a), 4.2 * S(a), 29.0 * .92)), 0, 1.4)
r = random.Random(7); da = []
def wald(ms, n, cx, cz, rad, s0, s1, ab):
    k = 0; t = 0
    while k < n and t < n * 40:
        t += 1; a = r.random() * PI * 2; q = rad * math.sqrt(r.random()); x, z = cx + q * C(a), cz + q * S(a)
        if at(sc.coast, x, z) > -4 or at(sc.river, x, z) < 4 or max(float(m[0][0]) for m in sc.masks(np.array([[x]]), np.array([[z]]))) > .15 or any((x - u) ** 2 + (z - w_) ** 2 < ab * ab for u, w_ in da): continue
        if abs(x) < 38 and -114 < z < -42 or 10 < z < 78 and abs(x) < 27 or any((x - e_[0]) ** 2 + (z - e_[1]) ** 2 < 25 for e_ in lamps): continue
        da.append((x, z)); k += 1; m = r.choice(ms); fl = m[:4] in ("luts", "kuge", "stan"); mini(m, B(x, z), r.uniform(-28, 28) if fl else r.uniform(0, 360), r.uniform(s0, s1), -32 if fl else 0)
wald(["watte0", "watte1"], 34, -78, 38, 38, 1.2, 1.7, 7.5); wald(["watte0", "watte1"], 12, 0, -14, 80, 1.0, 1.4, 9); wald(["lutscher0", "lutscher1", "lutscher2", "lutscher3"], 22, 0, 30, 85, 1.4, 1.9, 9); wald(["lutscher1", "lutscher2", "kugelstiel0", "kugelstiel1", "stange_gruen"], 26, 40, -30, 80, 1.6, 2.2, 8); wald(["marsh0", "bonbon", "drop0", "drop1", "drop2", "drop3"], 16, 74, 40, 40, 1.6, 2.4, 7)
import karte_spiel; karte_spiel.fertig(B, HX, HY, ((-110, 100), (110, 100), (-110, -120), (110, -120)), A[2], "suess", WID, SMP)
