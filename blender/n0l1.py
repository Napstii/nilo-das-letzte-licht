"""N0L1 (sitzt auf Nilos Ruecken, rund um den Aufziehschluessel) und seine Aufsaetze.
Gebaut in Nilos Koerpermassen: Blick -y, Ruecken +y. Aufruf: blender -b --python n0l1.py -- n0l1 kugeln"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from acting import e_io, e_out, e_in, e_over, e_lin
S, C, PI, TAU = math.sin, math.cos, math.pi, math.tau
Z = Vector((0, .28, .50))                                                 # Mitte des Gehaeuses
NECK = [Vector(p) for p in ((.115, .285, .640), (.245, .300, .745), (.345, .215, .845), (.370, .110, .950))]
HALT = Vector((0, .285, .325))                                            # hier rasten die Aufsaetze ein
def mats():
    return dict(weiss=mat("r_weiss", (.78, .72, .58), 0, .34), rot=mat("r_orange", (.80, .22, .04), 0, .36), gummi=mat("r_gummi", (.035, .035, .04), 0, .75), stahl=mat("n_steel", (.55, .54, .52), 1, .38), messing=mat("n_brass", (.83, .53, .22), 1, .28),
                auge=mat("r_auge", (.10, .85, .80), 0, .2, 2.0), lampe=mat("r_bereit", (.10, .85, .80), 0, .3, 1.5), schwarz=mat("n_eye", (.02, .012, .01), 0, .08, 0, 1.))
def quer(o, c=Z):
    """Drehkoerper mit Achse +y aufstellen"""
    o.data.transform(Matrix.Translation(c) @ Euler((-PI / 2, 0, 0)).to_matrix().to_4x4()); return o
def schrift(t, gr, c, m):
    cu = bpy.data.curves.new("schrift", "FONT"); cu.body = t; cu.size = gr; cu.extrude = .0022; cu.align_x = "CENTER"; cu.align_y = "CENTER"; cu.resolution_u = 3; cu.font = bpy.data.fonts.load(os.path.join(lc.ROOT, "assets", "fonts", "Londrina.ttf"))
    q = bpy.data.objects.new("schrift", cu); bpy.context.scene.collection.objects.link(q); bpy.context.view_layer.update(); me = bpy.data.meshes.new_from_object(q.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(q)
    o = bpy.data.objects.new("schrift", me); bpy.context.scene.collection.objects.link(o); me.materials.clear(); me.materials.append(m); me.transform(Matrix.Translation(c) @ Euler((PI / 2, 0, PI)).to_matrix().to_4x4()); return o
def bogen(pts, n):
    """Catmull-Rom durch die Halsgelenke -> [(Punkt, Kurvenwert)]"""
    P = [pts[0] * 2 - pts[1]] + pts + [pts[-1] * 2 - pts[-2]]; o = []
    for i in range(n + 1):
        u = i / n * (len(pts) - 1); k = min(int(u), len(pts) - 2); t = u - k; a, b, c, d = P[k:k + 4]; o.append((.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3), u))
    return o

def baue():
    m = mats(); P = []
    def add(o, w): weight(o, w); P.append(o); return o
    def scr(p, d, r, w): [add(x, w) for x in screw("scr", p, d, r, m["stahl"], m["schwarz"])]
    # --- Gehaeuse: runde Blechdose mit Loch in der Mitte, dadurch passt der Schluessel
    add(quer(lathe("dose", [(.098, -.052), (.150, -.054), (.176, -.050), (.188, -.040), (.190, -.022), (.186, -.014), (.186, .026), (.190, .034), (.188, .046), (.176, .056), (.150, .060), (.104, .060), (.096, .052), (.096, -.046), (.098, -.052)], m["weiss"], 52)), "root")
    add(quer(lathe("gurt", [(.187, -.012), (.198, -.008), (.201, .006), (.198, .020), (.187, .024)], m["rot"], 52)), "root")
    add(quer(torus("loch", (0, 0, .058), .102, .009, m["gummi"], 40, 10)), "root"); add(quer(torus("falz", (0, 0, .059), .170, .005, m["stahl"], 48, 8)), "root")
    for k in range(7): a = math.radians(28 + k * 14); add(quer(sphere("sprech", (C(a) * -.137, S(a) * -.137, .058), (.0065, .0065, .006), m["schwarz"], 10, 6)), "root")          # Lautsprecher
    for a in (62, 118, 205, 335): a = math.radians(a); scr(Z + Vector((C(a) * .176, .056, S(a) * .176)), (0, 1, 0), .012, "root")
    # Bereitschaftslampe in Messingfassung, oben rechts
    a = math.radians(152); q = Z + Vector((C(a) * .137, .058, S(a) * .137)); add(quer(torus("fassung", (0, 0, 0), .026, .007, m["messing"], 24, 8), q), "root"); add(sphere("lampe", q, (.023, .016, .023), m["lampe"], 20, 12), "root")
    # Typenschild
    c = Z + Vector((0, .066, -.150)); add(box("schild", c, (.205, .014, .070), m["gummi"], .010, 3), "root"); add(box("rahmen", c + Vector((0, -.004, 0)), (.218, .010, .082), m["messing"], .010, 3), "root"); add(schrift("N0L1", .074, c + Vector((0, .0075, .001)), m["weiss"]), "root")
    # Halterung fuer Aufsaetze
    add(box("halter", HALT, (.090, .060, .040), m["stahl"], .010, 2), "halter")
    for sx in (-1, 1): add(box("schiene", HALT + Vector((sx * .036, 0, -.022)), (.014, .070, .026), m["rot"], .004, 1), "halter")
    # --- Hals: Schwanenhals aus Metallringen
    kurve = bogen(NECK, 44); add(quer(lathe("sockel", [(0, -.03), (.040, -.03), (.043, .0), (.034, .018), (0, .018)], m["gummi"], 24), Vector((0, 0, 0))), "root"); P[-1].data.transform(Matrix.Translation(NECK[0]) @ (NECK[1] - NECK[0]).to_track_quat("Z", "Y").to_matrix().to_4x4() @ Euler((PI / 2, 0, 0)).to_matrix().to_4x4())
    def halsgewicht(u):                                                   # weiche Gelenke
        o = {}; k = min(int(u), 2); t = u - k
        if t > .65 and k < 2: x = (t - .65) / .35 * .5; o = {f"h{k + 1}": 1 - x, f"h{k + 2}": x}
        elif t < .35 and k > 0: x = .5 + t / .35 * .5; o = {f"h{k}": 1 - x, f"h{k + 1}": x}
        else: o = {f"h{k + 1}": 1.}
        return o
    seg = 12; pts = [p for p, _ in kurve]; hals = tube("hals", pts, [.0205 + .0035 * (1 if i % 2 else -1) for i in range(len(pts))], m["stahl"], seg)
    def wn(co): j = min(range(len(pts)), key=lambda i: (pts[i] - co).length_squared); return halsgewicht(kurve[j][1])
    add(hals, wn)
    # --- Auge: kleine Kamera in einer Blechdose, mit Lid und Fuehler
    E = NECK[3]; vor = Matrix.Translation(E) @ Euler((PI / 2, 0, 0)).to_matrix().to_4x4()                      # lathe-Achse z -> -y
    def auge(o): o.data.transform(vor); return o
    add(auge(lathe("kopf", [(0, -.082), (.030, -.082), (.050, -.074), (.066, -.052), (.072, -.020), (.074, .020), (.080, .028), (.080, .046), (.070, .050), (.062, .044), (.060, .020)], m["weiss"], 36)), "auge"); add(auge(torus("ring", (0, 0, .037), .080, .0065, m["rot"], 36, 8)), "auge")
    add(auge(sphere("linse", (0, 0, .024), (.060, .060, .046), m["auge"], 32, 20)), "auge"); add(auge(torus("iris", (0, 0, .054), .036, .0045, m["schwarz"], 28, 8)), "pupille"); add(auge(sphere("pupille", (0, 0, .056), (.019, .019, .016), m["schwarz"], 20, 12)), "pupille"); add(sphere("glanz", E + Vector((.022, -.066, .026)), (.009, .004, .011), mat("n_white", (1, 1, 1), 0, .2, 1.5), 10, 8), "auge")
    for sx in (-1, 1): scr(E + Vector((sx * .080, -.006, 0)), (sx, 0, 0), .016, "auge")
    v, f = [], []; nu, nv = 20, 10                                                                          # Lid: halbe Kugelschale um die Querachse
    for i in range(nu + 1):
        for j in range(nv + 1): t = PI * i / nu; w = -PI * .52 + PI * 1.04 * j / nv; v.append(E + Vector((C(t) * .0785, -S(t) * C(w) * .0785, S(t) * S(w) * .0785)) + Vector((0, -.004, 0)))
    for i in range(nu):
        for j in range(nv): f.append([i * (nv + 1) + j, i * (nv + 1) + j + 1, (i + 1) * (nv + 1) + j + 1, (i + 1) * (nv + 1) + j])
    lid = obj("lid", v, f, m["weiss"]); weld(lid); mod(lid, "SOLIDIFY", thickness=.006, offset=1.); add(lid, "lid")
    an = E + Vector((-.020, .040, .066)); add(tube("fuehler", [an + Vector((0, 0, -.01)), an + Vector((-.004, .012, .04)), an + Vector((.004, .030, .085)), an + Vector((.012, .040, .120))], [.0055, .0045, .0035, .003], m["stahl"], 8), "fuehler"); add(sphere("perle", an + Vector((.013, .041, .126)), .0135, m["rot"], 16, 10), "fuehler")
    # --- Greifer: umfassen den Rumpf, sonst laeuft er darauf
    bones = {"root": (Z, Z + Vector((0, 0, .1)), None), "halter": (HALT, HALT + Vector((0, 0, .05)), "root")}
    for i in range(3): bones[f"h{i + 1}"] = (NECK[i], NECK[i + 1], "root" if i == 0 else f"h{i}")
    bones["auge"] = (E, E + Vector((0, 0, .07)), "h3"); bones["pupille"] = (E, E + Vector((0, 0, .03)), "auge"); bones["lid"] = (E + Vector((0, -.004, 0)), E + Vector((0, -.004, .05)), "auge"); bones["fuehler"] = (an, an + Vector((0, .02, .08)), "auge")
    for sx, n in ((1, ".L"), (-1, ".R")):
        a, b, c = Vector((sx * .166, .262, .432)), Vector((sx * .246, .035, .424)), Vector((sx * .155, -.180, .418)); bones["g1" + n] = (a, b, "root"); bones["g2" + n] = (b, c, "g1" + n)
        add(sphere("gelenk", a, .034, m["stahl"], 18, 12), "g1" + n); scr(a + Vector((sx * .010, .028, 0)), (sx * .3, 1, 0), .017, "g1" + n)
        k1 = [a, Vector((sx * .222, .160, .428)), b]; k2 = [b, Vector((sx * .236, -.065, .421)), Vector((sx * .205, -.130, .419)), c]
        add(tube("arm", k1, [.020, .024, .020], m["rot"], 14), "g1" + n); add(sphere("ellbogen", b, .028, m["stahl"], 16, 10), "g2" + n); add(tube("kralle", k2, [.019, .021, .019, .011], m["weiss"], 14), "g2" + n)
        add(sphere("tatze", c + Vector((sx * .006, .004, 0)), (.024, .020, .024), m["gummi"], 16, 10), "g2" + n)
    o = join(P, "N0L1"); bake_ao(o, rays=30, dist=.22); wear(o); arm = rig("N0L1Rig", bones); bind(o, arm); return arm, o

# ================================================================ Bewegung
REST = [(b - a).normalized() for a, b in zip(NECK, NECK[1:])]; LEN = [(b - a).length for a, b in zip(NECK, NECK[1:])]
SCHULTER = dict(rl=(0, 0, 0), rr=(0, 0, 0), e=tuple(NECK[3]), d=(0, -1, 0), roll=0., lid=.12, f=0., p=1., ga=(0, 0, 0), gb=(0, 0, 0), ga2=(0, 0, 0), gb2=(0, 0, 0), h=(0, 0, 0))
def hals_ik(ziel):
    """FABRIK mit drei Gliedern, dazu ein leichter Zug zur Ruheform, damit der Hals nie knickt"""
    p = [v.copy() for v in NECK]; t = Vector(ziel); w = t - NECK[0]; L = sum(LEN) * .985
    if w.length > L: t = NECK[0] + w.normalized() * L
    for _ in range(24):
        p[3] = t.copy()
        for i in (2, 1, 0): p[i] = p[i + 1] + (p[i] - p[i + 1]).normalized() * LEN[i]
        p[0] = NECK[0].copy()
        for i in range(3): p[i + 1] = p[i] + (p[i + 1] - p[i]).normalized() * LEN[i]
    return p
def pose(q):
    q = {**SCHULTER, **q}; o = {"root": {"l": q["rl"], "r": q["rr"]}, "halter": {"r": q["h"]}}; p = hals_ik(q["e"]); W = Quaternion()
    for i in range(3): N = REST[i].rotation_difference((p[i + 1] - p[i]).normalized()); r = (W.inverted() @ N).to_euler("XYZ"); o[f"h{i + 1}"] = tuple(math.degrees(x) for x in r); W = N
    d = Vector(q["d"]).normalized(); y = -d; x = y.cross(Vector((0, 0, 1))).normalized(); M = Matrix((x, y, x.cross(y))).transposed()
    G = M.to_quaternion() @ Quaternion((0, 1, 0), math.radians(q["roll"])); o["auge"] = tuple(math.degrees(x) for x in (W.inverted() @ G).to_euler("XYZ")); o["lid"] = (-150 * (1 - q["lid"]), 0, 0); o["fuehler"] = (q["f"], q["f"] * .3, 0); o["pupille"] = {"s": (q["p"], 1, q["p"])}
    for n, u, v, s in ((".L", "ga", "gb", 1), (".R", "ga2", "gb2", -1)): a, b = q[u], q[v]; o["g1" + n] = (a[0], a[1] * s, a[2] * s); o["g2" + n] = (b[0], b[1] * s, b[2] * s)
    return o
def beide(a=(0, 0, 0), b=(0, 0, 0)): return dict(ga=a, ga2=a, gb=b, gb2=b)
def mix(a, b, k):
    o = {}
    for n in SCHULTER: u, v = a.get(n, SCHULTER[n]), b.get(n, SCHULTER[n]); o[n] = tuple(x + (y - x) * k for x, y in zip(u, v)) if isinstance(u, (tuple, list, Vector)) else u + (v - u) * k
    return o
def spiel(arm, name, dur, ks, blinks=(), wippe=1., over=None):
    """ks: [(sekunde, werte, easing)]; Fuehler und Auge laufen dem Koerper leicht nach"""
    def at(t):
        if t <= ks[0][0]: return mix(ks[0][1], ks[0][1], 0)
        for A, B in zip(ks, ks[1:]):
            if t <= B[0]: return mix(A[1], B[1], (B[2] if len(B) > 2 else e_io)((t - A[0]) / max(B[0] - A[0], 1e-6)))
        return mix(ks[-1][1], ks[-1][1], 0)
    def f(u):
        t = u * dur; q = at(t); v = at(min(t + .04, dur)); w = at(max(t - .04, 0)); q["f"] += max(-50, min(50, sum((Vector(v["e"]) - Vector(w["e"]))) * -90 + sum(v["rl"][i] - w["rl"][i] for i in (1, 2)) * -120))
        k = TAU * u; q["e"] = (q["e"][0] + wippe * .004 * S(k), q["e"][1] + wippe * .003 * S(k * 2 + 1), q["e"][2] + wippe * .006 * S(k * 2))
        for b in blinks: q["lid"] = max(q["lid"], 1 - abs(t - b) / .08)
        if over: over(t, q)
        return pose(q)
    action(arm, name, dur, f)
TAU = math.tau
def anims(arm):
    R = NECK[3]; vorn = (.355, -.02, .905); an_nilo = (-.60, -.80, -.03)                                        # Auge neben Nilos Gesicht, halb zur Kamera
    # Kaputt: liegt auf dem Ruecken, Auge im Sand, Greifer haengen
    liegt = dict(rl=(0, -.28, -.345), rr=(-62, 14, 0), e=(.36, .40, .50), d=(.35, .55, -.75), roll=30, lid=1., f=25, ga=(6, 0, 34), gb=(22, 0, 26), ga2=(26, 0, 12), gb2=(30, 0, -18), h=(0, 0, 0))
    spiel(arm, "kaputt-loop", 1.0, [(0, liegt), (1.0, liegt)], wippe=0.)
    j = lambda k: {**liegt, "rl": (0, -.28, -.345 + .022 * k), "rr": (-62 + 5 * k, 14 - 6 * k, 0), "ga": (6 - 24 * k, 0, 34), "e": (.36, .40 - .03 * k, .50 + .04 * k)}
    spiel(arm, "zucken", .9, [(0, liegt), (.07, j(1.), e_out), (.20, liegt, e_in), (.30, j(.5), e_out), (.44, liegt), (.9, liegt)], wippe=0.)
    # Aufwachen: erst das Auge, dann der Rest
    M62 = Euler((math.radians(62), 0, 0)).to_matrix(); OFF = Z + Vector(liegt["rl"])                       # Ziele hier in Weltlage, er liegt ja gekippt
    au = lambda e, d, **k: {**liegt, "rr": (-62, 0, 0), "roll": 0, "e": tuple(Z + M62 @ (Vector(e) - OFF)), "d": tuple(M62 @ Vector(d)), **k}
    a1 = au((.24, .10, .46), (.1, -.7, -.5), lid=.75, f=10); a2 = au((.20, .06, .66), (.75, -.7, .0), lid=.35, f=-10); a3 = au((.18, .06, .66), (-.8, -.7, .05), lid=.30, f=10); a4 = au((.16, .02, .72), (0, -1, .22), lid=0., p=1.4, f=-30)
    spiel(arm, "wach", 3.0, [(0, liegt), (.45, a1), (.60, {**a1, "lid": 1.}, e_in), (.72, a1, e_out), (1.10, a2), (1.45, a2), (1.70, a3), (2.05, a3), (2.35, a4, e_over), (3.0, a4)], blinks=(1.28, 1.88))
    # Auf den Greifern laufen wie ein Krebs
    steht = dict(rl=(0, -.28, -.21), rr=(-8, 0, 0), e=(.20, .06, .86), d=(-.12, -1, -.05), lid=.0, p=1.25, ga=(66, 0, 34), gb=(26, 0, -42), ga2=(66, 0, 34), gb2=(26, 0, -42))
    def lauf(t, q):
        a = TAU * t / .40; k = S(a); q["rl"] = (q["rl"][0] + .016 * k, q["rl"][1], q["rl"][2] + .022 * abs(C(a))); q["rr"] = (q["rr"][0], 9 * k, 5 * k); q["ga"] = (66 - 26 * k, 0, 34 - 8 * k); q["ga2"] = (66 + 26 * k, 0, 34 + 8 * k); q["gb"] = (26 + 14 * max(k, 0), 0, -42); q["gb2"] = (26 + 14 * max(-k, 0), 0, -42); q["e"] = (q["e"][0] - .012 * k, q["e"][1], q["e"][2] - .012 * abs(C(a)))
    spiel(arm, "krabbel-loop", .40, [(0, steht), (.40, steht)], wippe=0., over=lauf)
    spiel(arm, "steh-loop", 2.0, [(0, steht), (2.0, steht)], blinks=(.9,))
    duck = {**steht, "rl": (0, -.24, -.30), "rr": (-18, 0, 0), "ga": (40, 0, 58), "ga2": (40, 0, 58), "gb": (40, 0, -70), "gb2": (40, 0, -70), "e": (.22, .16, .74), "lid": .35, "f": 20}; flug = dict(rr=(-14, 0, 0), e=(.30, .40, .76), d=(0, -1, .1), lid=0., p=1.5, f=30, **beide((-14, 0, 62), (0, 0, 28)))
    spiel(arm, "sprung", .75, [(0, steht), (.30, duck, e_out), (.40, duck), (.50, {**flug, "rl": (0, -.12, -.10)}, e_out), (.75, flug)], wippe=0.)
    # Festklammern
    auf = {**flug, "rr": (0, 0, 0)}
    spiel(arm, "klammern", 1.5, [(0, auf), (.10, {**auf, **beide((0, 0, -6), (0, 0, -8)), "rl": (0, -.012, 0), "e": (.36, .30, .86)}, e_in), (.18, {**beide((0, 0, 5), (0, 0, 4)), "rl": (0, .006, 0), "e": (.40, .18, .92), "lid": .8}, e_out), (.34, {"e": (.37, .16, .93), "lid": 1.}), (.62, {"e": (.37, .16, .93), "lid": 1.}), (.80, {"e": (.37, .06, .99), "lid": 0., "p": 1.3, "f": -20}, e_over), (1.15, {"e": (.37, .06, .99), "d": (.6, -1, 0), "lid": .1}), (1.5, {})], wippe=.3)
    # Alltag auf der Schulter
    spiel(arm, "huck-loop", 6.0, [(0, {}), (1.2, {}), (1.6, {"d": (.45, -1, .02), "e": (.375, .10, .955)}), (2.8, {"d": (.45, -1, .02), "e": (.375, .10, .955)}), (3.2, {"d": (-.05, -1, .06)}), (4.6, {"d": (-.05, -1, .06), "e": (.368, .09, .96)}), (6.0, {})], blinks=(1.35, 3.0, 5.2))
    spiel(arm, "umschau", 3.0, [(0, {}), (.35, {"e": (.38, .20, 1.00), "d": (1., .4, .05), "lid": .05}, e_over), (1.1, {"e": (.38, .20, 1.00), "d": (1., .7, .0), "lid": .05}), (1.5, {"e": (.36, .24, 1.02), "d": (-.2, 1., .05), "lid": .3}), (2.3, {"e": (.36, .24, 1.02), "d": (-.35, 1., .1), "lid": .3}), (3.0, {})], blinks=(.2, 1.3, 2.6))
    red = lambda x, z, l, r=0.: {"e": (vorn[0] + x, vorn[1], vorn[2] + z), "d": an_nilo, "lid": l, "roll": r}
    spiel(arm, "vor", .7, [(0, {}), (.32, {"e": (.42, -.06, 1.0), "d": (-.2, -1, 0), "lid": .0}, e_in), (.7, red(0, 0, .10), e_over)])
    spiel(arm, "rede-loop", 2.4, [(0, red(0, 0, .10)), (.30, red(-.01, .022, .05, 5)), (.55, red(.005, -.010, .22, -2)), (.95, red(-.012, .014, .08, -7)), (1.30, red(.004, -.012, .18, 0)), (1.70, red(-.006, .024, .0, 6)), (2.05, red(.004, -.004, .25, 2)), (2.4, red(0, 0, .10))], blinks=(.45, 1.95))
    spiel(arm, "hoer-loop", 3.0, [(0, red(0, 0, .28, -8)), (1.5, red(.004, -.008, .34, -10)), (3.0, red(0, 0, .28, -8))], blinks=(1.1, 2.5))
    spiel(arm, "zurueck", .7, [(0, red(0, 0, .10)), (.35, {"e": (.42, -.06, 1.0), "d": (0, -1, 0), "lid": .5}), (.7, {}, e_over)])
    spiel(arm, "freu", 1.3, [(0, {}), (.14, {"e": (.37, .14, .88), "lid": .5}), (.32, {"e": (.36, .08, 1.06), "lid": 0., "p": 1.35, "f": -30}, e_out), (.50, {"e": (.40, .10, .94), "lid": .45, "roll": 14}), (.68, {"e": (.35, .08, 1.05), "lid": .0, "roll": -12}), (.90, {"e": (.38, .10, .95), "lid": .4, "roll": 6}), (1.3, {})], wippe=.3)
    spiel(arm, "druck", .55, [(0, {}), (.07, {"rl": (0, .010, .016), "e": (.39, .16, .86), "lid": .85, "h": (-12, 0, 0), "f": 40}, e_out), (.24, {"rl": (0, -.004, -.004), "e": (.36, .08, 1.0), "lid": .0, "p": 1.3, "h": (5, 0, 0)}, e_over), (.55, {})], wippe=0.)
    spiel(arm, "nein", .7, [(0, {}), (.12, {"d": (.6, -1, 0), "lid": .55}), (.28, {"d": (-.6, -1, 0), "lid": .55}), (.44, {"d": (.5, -1, 0), "lid": .55}), (.7, {})], wippe=0.)
    spiel(arm, "angst-loop", .5, [(0, {"e": (.35, .24, .82), "lid": .55, "f": 30, "d": (-.1, -1, -.25)}), (.25, {"e": (.355, .25, .81), "lid": .6, "f": 24, "d": (-.1, -1, -.25)}), (.5, {"e": (.35, .24, .82), "lid": .55, "f": 30, "d": (-.1, -1, -.25)})], wippe=1.5)
    # Holt sich einen Aufsatz: Auge taucht hinter dem Ruecken weg, Ruck, wieder da
    spiel(arm, "einrasten", 1.7, [(0, {}), (.30, {"e": (.30, .52, .60), "d": (-.7, -.2, -.8), "lid": .1}), (.62, {"e": (.28, .54, .54), "d": (-.8, -.3, -.6), "lid": .3}), (.70, {"e": (.28, .54, .54), "d": (-.8, -.3, -.6), "lid": 1., "rl": (0, .0, .014), "h": (-10, 0, 0)}, e_out), (.84, {"e": (.28, .54, .55), "d": (-.8, -.3, -.6), "lid": .2, "h": (0, 0, 0)}, e_over), (1.10, {"e": (.28, .54, .55), "d": (-.8, -.3, -.6), "lid": .1}), (1.7, {}, e_over)], wippe=.3)
    set_pose(arm, pose({}))

# ================================================================ Aufsaetze (Ursprung = Halterung)
def kugeln():
    """Kugelspucker: ein kleiner Kaugummiautomat ueber der rechten Schulter. Kugeln und Lauf sind eigene Teile: acht Stueck sieht man schwinden, der Lauf ruckt beim Schuss"""
    m = mats(); H = lambda *p: Vector(p) - HALT; G = H(-.205, .345, .835); L = H(-.335, .10, .775); R_ = .112
    P = [box("block", (0, .004, -.012), (.070, .052, .040), m["messing"], .010, 2), box("riegel", (0, .036, -.012), (.034, .014, .020), m["rot"], .004, 2)]
    P.append(tube("rohr", [p for p, _ in bogen([H(-.02, .30, .312), H(-.150, .335, .318), H(-.232, .345, .400), H(-.246, .345, .520), H(-.225, .345, .640), H(-.205, .345, .715)], 30)], .017, m["stahl"], 14))
    for p in (H(-.240, .345, .44), H(-.232, .345, .62)): P.append(torus("schelle", p, .0185, .0065, m["messing"], 18, 8))
    # Fuss des Automaten mit Muenzschlitz und Drehgriff nach hinten, oben ein Deckel
    P += [lathe("fuss", [(0, -.128), (.040, -.128), (.052, -.120), (.066, -.100), (.074, -.082), (.080, -.074), (.080, -.062), (.070, -.056), (0, -.056)], m["rot"], 36), torus("rand", (0, 0, -.070), .0805, .0055, m["messing"], 36, 8), lathe("deckel", [(0, .152), (.012, .150), (.017, .140), (.012, .130), (.030, .124), (.056, .110), (.074, .088), (.076, .080), (.070, .076), (0, .076)], m["rot"], 36), torus("rand2", (0, 0, .081), .0755, .0045, m["messing"], 36, 8)]
    for o in P[-4:]: o.data.transform(Matrix.Translation(G))
    q = G + Vector((0, .066, -.096)); P.append(box("platte", q, (.052, .012, .040), m["messing"], .005, 2)); g = lathe("griff", [(0, .020), (.015, .019), (.017, .012), (.017, .0), (0, .0)], m["stahl"], 18); P.append(quer(g, q + Vector((0, .004, 0)))); P.append(box("steg", q + Vector((0, .025, 0)), (.040, .010, .010), m["stahl"], .003, 1))
    for i in range(3): a = i * TAU / 3 + .5; P.append(tube("buegel", [G + Vector((C(a) * r, S(a) * r, z)) for r, z in ((.078, -.066), (.108, -.040), (.119, .0), (.110, .040), (.076, .078))], .0042, m["messing"], 8))
    # Zufuehrung zum Lauf
    P.append(tube("schlauch", [p for p, _ in bogen([G + Vector((-.030, -.020, -.095)), G + Vector((-.095, -.030, -.100)), L + Vector((-.004, .165, -.010)), L + Vector((0, .115, 0))], 18)], .021, m["gummi"], 14)); P.append(box("lager", L + Vector((0, .080, -.034)), (.040, .060, .030), m["stahl"], .008, 2)); P.append(tube("strebe", [L + Vector((.006, .080, -.040)), G + Vector((-.050, -.050, -.104))], .009, m["stahl"], 10))
    o = join(P, "automat"); bake_ao(o, rays=30, dist=.2); wear(o); o.name = "automat"
    # Lauf: Blechtroete, Ursprung hinten, zeigt nach vorn (-y)
    Q = [lathe("rohr", [(0, -.03), (.030, -.03), (.036, -.02), (.036, .05), (.031, .06), (.028, .16), (.031, .20), (.044, .245), (.060, .268), (.064, .270), (.060, .262), (.040, .232), (.026, .19), (0, .15)], m["weiss"], 30), torus("r1", (0, 0, .060), .0335, .0060, m["messing"], 26, 8), torus("r2", (0, 0, .270), .0625, .0050, m["rot"], 32, 8), lathe("streif", [(.0292, .095), (.0312, .098), (.0312, .135), (.0290, .138)], m["rot"], 28)]
    for x in Q: x.data.transform(Euler((PI / 2, 0, 0)).to_matrix().to_4x4())
    lauf = join(Q, "lauf"); bake_ao(lauf, rays=24, dist=.12); wear(lauf); lauf.name = "lauf"; lauf.location = L + Vector((0, .08, 0)); glas = sphere("glas", (0, 0, 0), (R_, R_, R_ * .92), mat("r_glas", (.75, .92, .95), 0, .05), 36, 22); glas.name = "glas"; glas.location = G + Vector((0, 0, .006)); out = [o, lauf, glas]
    F = [mat("l_himbeer", (.66, .10, .14), 0, .25), mat("z_gelb", (.90, .60, .10), 0, .2), mat("z_minze", (.36, .70, .55), 0, .1), mat("r_weiss", (.78, .72, .58), 0, .34), mat("r_orange", (.80, .22, .04), 0, .36)]
    orte = [(.0, .058, -.034), (-.052, -.028, -.036), (.052, -.030, -.034), (.0, -.006, -.010), (-.050, .034, .012), (.052, .030, .014), (.004, -.056, .022), (.0, .016, .052)]
    for i, p in enumerate(orte): k = sphere("kugel%d" % i, (0, 0, 0), (.036, .036, .036), F[(i * 2 + 1) % 5], 18, 12); k.name = "kugel%d" % i; k.location = G + Vector(p); out.append(k)
    return out

def scheibe():
    """Zielscheibe aus Zuckerguss auf einem Waffelbein, kippt nach hinten weg"""
    k = mat("b_keks", (.98, .60, .27), 0, .8); r = mat("l_himbeer", (.66, .10, .14), 0, .25); w = mat("g_sahne", (.92, .86, .75), 0, .5); b = mat("b_waffel", (.80, .50, .22), 0, .8); br = mats()["messing"]
    P = [lathe("fuss", [(0, .10), (.10, .10), (.20, .07), (.26, .0), (0, .0)], w, 30), box("bein", (0, 0, .38), (.10, .07, .62), b, .02, 2), tube("achse", [(-.11, 0, .70), (.11, 0, .70)], .030, br, 14)]; o = join(P, "gestell"); bake_ao(o, ground=0., dist=.3); wear(o); o.name = "gestell"
    Q = [lathe("keks", [(0, -.05), (.44, -.05), (.48, -.03), (.48, .03), (.44, .05), (0, .05)], k, 44)] + [lathe("ring", [(0, z), (q - .02, z), (q, z - .008), (q, .04), (0, .04)], f, 40) for q, z, f in ((.42, .066, w), (.31, .078, r), (.20, .090, w), (.10, .104, r))]
    for i in range(16): a = i * TAU / 16; Q.append(sphere("zacke", (C(a) * .475, S(a) * .475, 0), (.055, .055, .042), k, 10, 8))
    for x in Q: x.data.transform(Matrix.Translation((0, 0, .50)) @ Euler((PI / 2, 0, 0)).to_matrix().to_4x4())
    s_ = join(Q, "scheibe"); bake_ao(s_, dist=.2); wear(s_); s_.name = "scheibe"; s_.location = (0, -.02, .70); return [o, s_]

def kaugummi():
    """Faeden zwischen den Kiefern des Beissers (in seinem Mass, Kiefer 34 Grad offen)"""
    g = mat("r_kaugummi", (.95, .30, .46), 0, .22); P = []
    for x, d in ((-.21, .036), (-.05, .050), (.13, .042), (.27, .030)):
        y = -.34 + abs(x) * .75; P.append(tube("faden", [(x, y, .42 + .56 * t) for t in [i / 12 for i in range(13)]], [d * (.34 + 1.05 * abs(i / 6 - 1) ** 1.7) for i in range(13)], g, 12))
        for z in (.425, .975): P.append(sphere("klecks", (x, y + .01, z), (d * 2.1, d * 1.5, d * 1.15), g, 16, 10))
    o = join(P, "kaugummi"); o.name = "kaugummi"; return o

def krater():
    """aufgeworfener Zucker, in dem er liegt: er ist mit Schwung gekommen"""
    z = mat("g_sahne", (.92, .86, .75), 0, .5); k = mat("b_keks", (.98, .60, .27), 0, .8); import random; r = random.Random(3); P = [lathe("wall", [(.34, .012), (.44, .030), (.56, .105), (.68, .120), (.80, .070), (.98, .016), (1.10, -.04), (1.30, -.22)], z, 56)]
    for v in P[0].data.vertices: a = math.atan2(v.co.y, v.co.x); f = .55 + .30 * S(a * 3 + 1) + .22 * S(a * 7) ; f *= .30 if abs(a - PI / 2) < .9 else .85; v.co.z = v.co.z * f if v.co.z > 0 else v.co.z; v.co.x *= 1 + .08 * S(a * 5); v.co.y *= 1.10 + .06 * S(a * 4 + 2)
    for i in range(16): a = r.uniform(0, TAU); d = r.uniform(.62, 1.35); q = r.uniform(.03, .075); P.append(sphere("krume", (C(a) * d, S(a) * d * 1.1, q * .4), (q, q * r.uniform(.7, 1.), q * .8), z if i % 3 else k, 8, 6, Euler((r.random(), r.random(), a))))
    o = join(P, "krater"); bake_ao(o, ground=0., dist=.4); wear(o); o.name = "krater"; return o
def bildchen(name, t):
    """freigestelltes Bild nach build/, tools/aufsatzbild.py macht daraus das Symbol"""
    b = next(n for n in bpy.data.materials["r_glas"].node_tree.nodes if n.type == "BSDF_PRINCIPLED"); b.inputs["Alpha"].default_value = .16
    e = bpy.data.objects.new("dreh", None); bpy.context.scene.collection.objects.link(e); e.location = (-.27, -.12, .48)
    for o in t: o.parent = e; o.matrix_parent_inverse = Matrix.Translation(e.location).inverted()
    e.rotation_euler = (0, math.radians(-6), math.radians(-6)); bpy.context.scene.render.film_transparent = True; bpy.context.scene.view_settings.exposure = .1
    preview(os.path.join(lc.ROOT, "build", f"aufsatz_{name}_roh.png"), (-.27, -1.9, 1.045), (-.27, 0, .68), (512, 512), 105, 64, 5.)

if __name__ == "__main__":
    for n in [a for a in sys.argv[sys.argv.index("--") + 1:] if not a.startswith("-")]:
        reset()
        if n == "n0l1": arm, o = baue(); anims(arm); export("n0l1", [arm, o], True)
        elif n == "kugeln": t = kugeln(); export("aufsatz_kugeln", t); bildchen("kugeln", t)
        elif n == "scheibe": export("zielscheibe", scheibe())
        elif n == "kaugummi": export("kaugummi", [kaugummi()])
        elif n == "krater": export("krater", [krater()])
