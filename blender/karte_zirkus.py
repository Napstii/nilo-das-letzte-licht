"""Stellt die Spielmodelle als Miniaturen auf die Karte vom Zirkus Absurdio.
blender -b --python karte_zirkus.py -- papier.png level.json ziel.png [breite] [samples]"""
import json, os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from memories import *
import numpy as np
import zirkus_common as sc
A = sys.argv[sys.argv.index("--") + 1:]; WID = int(A[3]) if len(A) > 3 else 960; SMP = int(A[4]) if len(A) > 4 else 16; HX, HY = 176, 136
def hgt(X, Y):
    h = .3 + .4 * noise.noise(V((X * .02, Y * .025, 5))) + .10 * noise.noise(V((X * .07, Y * .07, 8)))
    for c in (-HX / 3, HX / 3): h += .7 * math.exp(-abs(X - c) / 4.)
    return max(.05, h + .6 * math.exp(-abs(Y) / 4.) + max(0, abs(X) / HX - .88) * max(0, abs(Y) / HY - .80) * 190)
def B(x, z, up=0.): X, Y = x, -(z + 12); return V((X, Y, hgt(X, Y) + up))
S, C = math.sin, math.cos; reset(); PROP.update({"m_iron": (.06, .07, .08), "m_cloth": (.80, .74, .60), "w_watte1": (.93, .52, .64), "w_watte2": (.86, .76, .92), "w_wolke": (.95, .92, .88)})
nx, ny = 176, 136; v = [(-HX + 2 * HX * i / nx, -HY + 2 * HY * j / ny) for j in range(ny + 1) for i in range(nx + 1)]; w = nx + 1
pap = obj("papier", [(x, y, hgt(x, y)) for x, y in v], [[j * w + i, j * w + i + 1, (j + 1) * w + i + 1, (j + 1) * w + i] for j in range(ny) for i in range(nx)], None, True); uv = pap.data.uv_layers.new(name="u")
for l in pap.data.loops: c = pap.data.vertices[l.vertex_index].co; uv.data[l.index].uv = ((c.x + HX) / (2 * HX), (c.y + HY) / (2 * HY))
pm = mat("papier_m", (1, 1, 1), 0, .88); pap.data.materials.clear(); pap.data.materials.append(pm); nt = pm.node_tree; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"); im = nt.nodes.new("ShaderNodeTexImage"); im.image = bpy.data.images.load(os.path.abspath(A[0])); nt.links.new(im.outputs[0], b.inputs["Base Color"]); nt.links.new(im.outputs[1], b.inputs["Alpha"]); b.inputs["Specular IOR Level"].default_value = .2
q_ = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "zirkus.py")).read().split("\n"); CC = eval(next(l for l in q_ if l.startswith("CC = ")).split(" = ", 1)[1])
for k_, c_ in CC.items(): PROP.update({"c_" + k_: c_, "f_" + k_: tuple(min(1., v_ * 1.12) for v_ in c_), "lampe_" + k_: (1., .72, .34)})
PROP.update({"lampe_warm": (1., .72, .34), "c_spiegel": (.55, .72, .78), "p_rot": CC["rot"], "p_gelb": CC["gelb"], "p_blau": (.08, .24, .56), "p_wood": (.70, .46, .25), "s_fenster": (.9, .66, .3)})
cache = {}
def soften():
    for m in bpy.data.materials:                                      # Lack und Zeltstoff kommen aus Spielshadern, hier einfache Farben
        k = m.name.split(".")[0]
        if m.node_tree and not m.get("ok") and k[:2] in ("w_", "c_", "f_", "la", "s_", "p_"):
            m["ok"] = 1; q = next((n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
            if q and k in PROP: [m.node_tree.links.remove(l) for l in list(q.inputs["Base Color"].links)]; q.inputs["Base Color"].default_value = (*PROP[k], 1); q.inputs["Roughness"].default_value = {"c": .35, "w": 1., "l": .3}.get(k[0], .9)
def mini(name, loc, yaw=0., sc_=1., tilt=0.):
    if name not in cache:
        old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(MODELS, name + ".glb")); new = [o for o in bpy.data.objects if o not in old]; fixm(new); soften(); bpy.context.view_layer.update()
        cache[name] = [(o.data, o.matrix_world.copy()) for o in new if o.type == "MESH" and "-colonly" not in o.name and "-convcolonly" not in o.name and not o.name.startswith("Icosphere")]; [bpy.data.objects.remove(o) for o in new]
    M = Matrix.Translation(loc) @ Matrix.Rotation(math.radians(yaw), 4, "Z") @ Matrix.Rotation(math.radians(tilt), 4, "X") @ Matrix.Scale(sc_, 4)
    for d, m in cache[name]: o = bpy.data.objects.new(name, d); bpy.context.scene.collection.objects.link(o); o.matrix_world = M @ m
def at(f, x, z): return float(f(np.array([[x]]), np.array([[z]]))[0, 0])
SC = {"boat": 2.6, "steg": 1.5, "bude0": 1.7, "bude1": 1.7, "eingang": 1.25, "kasse": 1.8, "ballons0": 2.2, "ballons1": 2.2, "ballons2": 2.2, "wagen0": 1.7, "wagen1": 1.7, "wagen2": 1.7, "kartenhaus": 1.8, "karte_rot": 1.7, "karte_schwarz": 1.7, "karte_kreuz": 1.7, "kegelbahn": 1.3, "spiegelbuehne": 1.25, "popcorn0": 2.4, "windrad1": 2.2, "seilmast": 1.3, "scheibe": 1.4, "podest0": 1.4, "podest1": 1.4, "podest2": 1.4, "podest3": 1.4}
lamps = set()
def frei(x, z): return math.hypot(x, z + 18) > 34
for e in json.load(open(A[1])):
    x, y, z = e["p"]; f = e["f"][:-4]; n = e["n"]
    if f in SC and (frei(x, z) or f == "eingang"): mini(f, B(x, z) + V((0, 0, 1.0 if f == "kegelbahn" else 0)), e["r"], SC[f] * e["k"])
    elif f == "laterne_mast" and frei(x, z) and all(math.hypot(x - u, z - w_) > 9 for u, w_ in lamps): lamps.add((x, z)); mini(f, B(x, z), e["r"], 1.5)
    elif n.startswith("Laterne") and frei(x, z): lamps.add((x, z)); mini("lantern", B(x, z), 0, 2.0)
    elif n.startswith("Tuer"): i_ = int(n[4:] or 1) - 1; mini("tuerrahmen", B(x, z), e["r"], 1.5); mini("tuer%d" % (i_ % 3), B(x, z), e["r"], 1.5)
    elif n.startswith("Taktkarte"): mini(("karte_rot", "karte_schwarz", "karte_karo", "karte_kreuz")[int(n[9:] or 1) % 4], B(x, z), e["r"], 1.5)
    elif n.startswith("Galgen"): mini("galgenring", B(x, z), e["r"], 2.0)
    elif n == "Sprungtrommel" or n.startswith("Klang"): mini("trommel1", B(x, z), 0, 1.6)
    elif n.startswith("Ziehkiste"): mini("ziehkiste", B(x, z), 0, 1.5)
    elif n == "Laden": mini("kostuemwagen", B(x, z), e["r"], 1.7)
    elif n == "Orgel": mini("orgel", B(x, z), e["r"], 1.6)
    elif n == "Lukas": mini("lukas", B(x, z), e["r"], 1.4)
    elif n == "Karussell": mini("karussell", B(x, z), 0, 1.45); [mini("pferd", B(x, z) + V((5.5 * C(i * PI / 3), 5.5 * S(i * PI / 3), 2.5)), math.degrees(i * PI / 3) + 90, 1.4) for i in range(6)]
    elif n == "Riesenrad":
        o_ = B(x, z + 5); k_ = 1.12; mini("radgestell", o_, e["r"], k_); mini("radkranz", o_ + V((0, 0, 14.6 * k_)), e["r"], k_)
        for i in range(8): w_ = PI * 2 * i / 8 - PI / 2; mini("gondel", o_ + V((C(w_) * 12 * k_, 0, (14.6 + S(w_) * 12 - 2.55) * k_)), 0, k_)
    elif n == "Farbenrad":
        mini("farbkranz", B(x, z), 0, 1.35); mini("farbsaeule", B(x, z) + V((0, 0, 1.6)), 0, 1.35); mini("farbwuerfel0", B(x, z) + V((0, 0, 7.4)), 0, 1.35)
        for i in range(6): mini("farbfeld%d" % i, B(x, z) + V((0, 0, 1.6)), i * 60, 1.35)
    elif n == "Drehturm":
        mini("turmfuss", B(x, z), 0, 1.7); [mini("turmsaeule", B(x, z) + V((0, 0, 1.0 + i * 3.3)), 0, 1.6) for i in range(5)]; mini("turmkrone", B(x, z) + V((0, 0, 17.4)), 0, 1.6)
        for h_, y_, m_ in ((3.0, 0, 0), (6.5, 70, 1), (10.0, 150, 2), (13.5, 215, 0)): mini("turmarm%d" % m_, B(x, z) + V((0, 0, h_)), y_, 1.6); mini("turmarm%d" % m_, B(x, z) + V((0, 0, h_)), y_ + 180, 1.6)
    elif n == "Schaukel": o_ = B(x, z); mini("schaukelgestell", o_, e["r"], 1.3); mini("schaukelboot", o_ + V((0, 0, 7.2 * 1.3)), e["r"], 1.3)
mini("zelt", B(0, -18), 0, .92)
for x, z, y_, c_ in ((-4.6, -3.4, 40, "rot"), (4.8, -3.0, -35, "blau"), (-4.2, 3.6, 130, "gelb"), (4.4, 3.8, -140, "violett")): mini("spiegel_" + c_, B(79 + x, 13 + z) + V((0, 0, .3)), y_, 2.0)
r = random.Random(7); da = [(e_["p"][0], e_["p"][2]) for e_ in json.load(open(A[1])) if e_["f"][:-4] in SC or e_["n"] in ("Laden", "Orgel", "Lukas", "Karussell", "Riesenrad", "Schaukel", "Farbenrad", "Drehturm")] + list(lamps) + [(-19, 20), (-9, 20), (9, 20), (19, 20)]      # die Beschriftung unter dem Zelt frei halten
def streu(ms, n, cx, cz, rad, s0, s1, ab):
    k = 0; t = 0
    while k < n and t < n * 60:
        t += 1; a = r.random() * PI * 2; q = rad * math.sqrt(r.random()); x, z = cx + q * C(a), cz + q * S(a)
        if at(sc.coast, x, z) > -4 or at(sc.kanal, x, z) < 4 or max(float(m[0][0]) for m in sc.masks(np.array([[x]]), np.array([[z]]))) > .15 or not frei(x, z) or any((x - u) ** 2 + (z - w_) ** 2 < ab * ab for u, w_ in da): continue
        da.append((x, z)); k += 1; mini(r.choice(ms), B(x, z), r.uniform(0, 360), r.uniform(s0, s1))
streu(["ballons0", "ballons1", "ballons2"], 16, 0, -14, 118, 1.8, 2.4, 11); streu(["windrad0", "windrad1", "windrad2"], 16, 0, -10, 118, 1.8, 2.4, 9); streu(["popcorn0", "popcorn1"], 8, 0, -10, 118, 1.8, 2.4, 10)
import karte_spiel; karte_spiel.fertig(B, HX, HY, ((-110, 100), (110, 100), (-110, -120), (110, -120)), A[2], "zirkus", WID, SMP)
