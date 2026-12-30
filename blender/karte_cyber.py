"""Stellt die Spielmodelle als Miniaturen auf den Computerausdruck der Bin-Bin-Insel.
blender -b --python karte_cyber.py -- papier.png level.json ziel.png [breite] [samples]"""
import json, os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from memories import *
import cyber_common as cc
A = sys.argv[sys.argv.index("--") + 1:]; WID = int(A[3]) if len(A) > 3 else 960; SMP = int(A[4]) if len(A) > 4 else 16; HX, HY = 176, 136
def hgt(X, Y):                                                       # Endlospapier: zwei Falze quer, sonst glatt
    h = .3 + .3 * noise.noise(V((X * .015, Y * .02, 5))); g = min(abs(Y - HY / 3), abs(Y + HY / 3)); return max(.05, h + 1.1 * math.exp(-g / 5.) + max(0, abs(X) / HX - .92) * max(0, abs(Y) / HY - .86) * 160)
def B(x, z, up=0.): X, Y = x - 6, -(z + 4); return V((X, Y, hgt(X, Y) + up))
S, C = math.sin, math.cos; reset(); PROP.update({"schirm": (.10, .62, .74), "fassade_a": (.13, .15, .26), "fassade_b": (.17, .11, .28), "fassade_c": (.10, .19, .28), "fassade_d": (.22, .13, .22), "fassade_e": (.10, .20, .18), "led": (.22, .85, .52), "lampe_warm": (1., .72, .34), "m_iron": (.06, .07, .08)})
q_ = open(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "tools", "materials.py")).read().split("\n"); PROP.update({"y_" + k: v for k, v in eval(next(l for l in q_ if l.startswith("YC = ")).split(" = ", 1)[1]).items()}); PROP.update({"y_alu": (.60, .64, .70), "y_dunkel": (.14, .155, .19), "y_kupfer": (.80, .34, .13), "y_goldkontakt": (.98, .68, .22)})
nx, ny = 176, 136; v = [(-HX + 2 * HX * i / nx, -HY + 2 * HY * j / ny) for j in range(ny + 1) for i in range(nx + 1)]; w = nx + 1
pap = obj("papier", [(x, y, hgt(x, y)) for x, y in v], [[j * w + i, j * w + i + 1, (j + 1) * w + i + 1, (j + 1) * w + i] for j in range(ny) for i in range(nx)], None, True); uv = pap.data.uv_layers.new(name="u")
for l in pap.data.loops: c = pap.data.vertices[l.vertex_index].co; uv.data[l.index].uv = ((c.x + HX) / (2 * HX), (c.y + HY) / (2 * HY))
pm = mat("papier_m", (1, 1, 1), 0, .88); pap.data.materials.clear(); pap.data.materials.append(pm); nt = pm.node_tree; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"); im = nt.nodes.new("ShaderNodeTexImage"); im.image = bpy.data.images.load(os.path.abspath(A[0])); nt.links.new(im.outputs[0], b.inputs["Base Color"]); nt.links.new(im.outputs[1], b.inputs["Alpha"]); b.inputs["Specular IOR Level"].default_value = .2
cache = {}
def soften():
    for m in bpy.data.materials:                                      # Fassaden und Bildschirme kommen aus Spielshadern, hier einfache Farben
        k = m.name.split(".")[0]
        if not m.node_tree or m.get("ok"): continue
        q = next((n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
        if q is None: continue
        if k in PROP and k[:2] in ("sc", "fa", "le", "la"): m["ok"] = 1; [m.node_tree.links.remove(l) for l in list(q.inputs["Base Color"].links)]; q.inputs["Base Color"].default_value = (*PROP[k], 1); q.inputs["Roughness"].default_value = .5; q.inputs["Emission Color"].default_value = (*PROP[k], 1); q.inputs["Emission Strength"].default_value = 1.4 if k in ("schirm", "led", "lampe_warm") else 0
        elif k.startswith("neon"): m["ok"] = 1; q.inputs["Emission Strength"].default_value = min(q.inputs["Emission Strength"].default_value, 2.2) or 2.
        elif k in PROP and k.startswith("y_"): m["ok"] = 1; [m.node_tree.links.remove(l) for l in list(q.inputs["Base Color"].links)]; q.inputs["Base Color"].default_value = (*PROP[k], 1); q.inputs["Roughness"].default_value = .35
        elif k == "glitch_fest": m["ok"] = 1; [m.node_tree.links.remove(l) for l in list(q.inputs["Base Color"].links)]; q.inputs["Base Color"].default_value = (.72, .80, .95, 1); q.inputs["Emission Strength"].default_value = 0.; q.inputs["Roughness"].default_value = .5
        elif k == "y_glas": m["ok"] = 1; q.inputs["Alpha"].default_value = .25
def mini(name, loc, yaw=0., sc_=1., tilt=0.):
    if name not in cache:
        old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(MODELS, name + ".glb")); new = [o for o in bpy.data.objects if o not in old]; fixm(new); soften(); bpy.context.view_layer.update()
        cache[name] = [(o.data, o.matrix_world.copy()) for o in new if o.type == "MESH" and "colonly" not in o.name and not o.name.startswith("Icosphere")]; [bpy.data.objects.remove(o) for o in new]
    M = Matrix.Translation(loc) @ Matrix.Rotation(math.radians(yaw), 4, "Z") @ Matrix.Rotation(math.radians(tilt), 4, "X") @ (sc_ if isinstance(sc_, Matrix) else Matrix.Scale(sc_, 4))
    for d, m in cache[name]: o = bpy.data.objects.new(name, d); bpy.context.scene.collection.objects.link(o); o.matrix_world = M @ m
SC = {"boat": 2.4, "anleger": 1.2, "kran": 1.0, "container0": 1.2, "container1": 1.2, "container2": 1.2, "gabelstapler": 2.2, "karteiregal": 1.0, "rack0": 1.35, "rack1": 1.35, "rack2": 1.35, "chip0": 1.2, "chip1": 1.2, "chip2": 1.2, "elko_klein0": 1.7, "elko_klein1": 1.7, "elko_klein2": 1.7,
      "led_baum0": 1.6, "led_baum1": 1.6, "led_baum2": 1.6, "led_baum3": 1.6, "quarz": 2.2, "transistor": 2.0, "spule": 2.0, "widerstand0": 1.6, "widerstand1": 1.6, "smd0": 1.8, "smd1": 1.8, "smd2": 1.8, "stiftleiste": 1.4, "grosse_lampe": 1.7, "akku": 1.7, "luefter0": 1.25, "luefter1": 1.25, "luefter2": 1.25, "heizrohr": 1.2, "kabeltrommel": 1.8,
      "windsack": 1.8, "riesenmaus": 1.35, "taste": 1.3, "taste_dunkel": 1.3, "taste_mittel": 1.3, "haus_chip": .92, "haus_elko0": .92, "haus_elko1": .92, "haus_ram0": .92, "haus_spielhalle": 1.0, "haus_stecker": .92, "laden_1": 1.0, "laden_2": 1.0, "auto0": 1.4, "auto1": 1.4, "auto2": 1.4, "glasfaser0": 1.8, "glasfaser1": 1.8, "glasfaser2": 1.8}
hoch = lambda k, h: Matrix.Diagonal((k, k, h, 1))                    # Hochhaeuser gestaucht, sonst verdecken sie die Strassen dahinter
TURM = {"haus_turm0": hoch(.92, .50), "haus_turm1": hoch(.92, .50), "haus_turm2": hoch(.92, .50), "lifthaus": hoch(.95, .50), "haus_serverturm": hoch(1.0, .55)}
FEST = {"Rotor": ("rotor_gross", 1.05, 5.), "Rotor2": ("rotor_gross", 1.05, 7.), "Laden": ("musikladen", 1.3, 0.), "Tresor": ("tresor", 1.8, 0.)}
for e in json.load(open(A[1])):
    x, y, z = e["p"]; f = e["f"][:-4]; n = e["n"]
    if y < -50: continue
    up = max(0., y - max(cc.hoehe(x, z), 0)) * .8 if f.startswith(("container", "chip", "rack")) else 0
    if f in TURM: mini(f, B(x, z), e["r"], TURM[f])
    elif f in SC and up < (3 if f[0] == "c" and f[1] == "o" else 14): mini(f, B(x, z, up), e["r"], SC[f] * e["k"])
    elif n in FEST: q = FEST[n]; mini(q[0], B(x, z, q[2]), e["r"], q[1])
    elif n.startswith("Laterne"): mini("lantern", B(x, z), 0, 2.0)
    elif n == "Floss": mini("floss", B(x, z, .3), 0, 1.5)
    elif n.startswith("Automat"): pass
    elif n == "Tastatur":
        for j, zeile in enumerate(("QWERTZUIOP", "ASDFGHJKL", "YXCVBNM")):
            for i, c_ in enumerate(zeile): p = B(x - 26 + i * 5.4 + j * 2.2, z - 6 + j * 5.6); mini("taste", p, 0, 1.5); mini("buchst_" + c_, p + V((0, 0, .9)), 0, 1.6)
for x, z in ((-49, 4), (-28, -30), (-64, 14), (-24, 20), (-58, -46), (92, 40), (26, -40)): mini("glitchwuerfel", B(x, z, .6), x * 7, 1.6)
print("TEILE", len(cache))
import karte_spiel; karte_spiel.fertig(B, HX, HY, ((-110, 100), (110, 100), (-110, -120), (110, -120)), A[2], "cyber", WID, SMP)
