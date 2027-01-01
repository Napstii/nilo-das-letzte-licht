"""Nilos Bewegungen am Fernrohr und beim Warten, eine je Bemalung, samt Jonglierbaellen und Spielgeraet.
Baelle und Geraet bekommen eigene kleine Skelette, deren Bahnen aus Nilos Haenden gerechnet werden: So liegt nichts daneben."""
import math, bpy
from mathutils import Vector, Matrix
from lib import *
from acting import *
PI = math.pi
def hand(arm, n):
    """Mitte der Handflaeche in der aktuellen Pose (Modellkoordinaten)"""
    b = arm.pose.bones["hand" + n]; return (b.head + (b.tail - b.head) * .85).copy()
def pose(arm, p): set_pose(arm, p); bpy.context.view_layer.update()
def eyes(k, w=1.): return {"eye.L": {"s": (w, 1, k)}, "eye.R": {"s": (w, 1, k)}}
def zeig(arm, name):
    """legt die fertige Bewegung wieder auf, damit frame_set sie auch wirklich abspielt"""
    a = bpy.data.actions[name]; arm.animation_data.action = a
    if hasattr(arm.animation_data, "action_slot") and a.slots: arm.animation_data.action_slot = a.slots[0]
def look(x, z=0): return {"eye.L": {"l": (x, 0, z)}, "eye.R": {"l": (x, 0, z)}}
def both(k, x, z, w=1.): return {"eye.L": {"s": (w, 1, k), "l": (x, 0, z)}, "eye.R": {"s": (w, 1, k), "l": (x, 0, z)}}
def ha(l=None, r=None): return {**({"@HL": {"l": l}} if l else {}), **({"@HR": {"l": r}} if r else {}), "@hk": (1 if l else 0, 1 if r else 0, 0)}
def bew(arm, N, sit):
    durchs(arm, N); schoko(arm, N); clown(arm, N); pixel(arm, sit); rodeln(arm, sit); flicken(arm, N); schuppen(arm, N)
# ---------------------------------------------------------------- Auge ans Glas: vorbeugen, ein Auge zu, beide Haende an der Griffstange
def durchs(arm, N):
    HL, HR = Vector((.23, -.150, .515)), Vector((-.10, -.262, .515))
    for _ in range(7):
        p = _durchs(arm, N, HL, HR)
        HL += Vector((.157, -.248, .467)) - hand(arm, ".L"); HR += Vector((-.153, -.248, .467)) - hand(arm, ".R")
    _durchs(arm, N, HL, HR, True); messe("NILO", arm, (-.098, -.2601, .945), (-.3583, -.9334, -.0191))
def _durchs(arm, N, HL, HR, fertig=False):
    ran = lambda h=0, z=0, k=.10: {"body": {"l": (0, -.02, -.030), "r": (5, 0, 0)}, "spine": (10, 0, 4), "head": (-31 + h, 4 + z, 17), "eye.L": {"s": (1.05, 1, k)}, "eye.R": {"s": (1, 1, 1)}, "mouth": {"s": (.75, 1, 1.1)}, **ha(tuple(HL), tuple(HR)), "@L": (-.03, .095, 0), "@R": (.035, .095, 0)}
    weg = {"body": {"l": (0, .03, -.01)}, "spine": (4, 0, 0), "head": (-16, 0, 10), **ha((.20, -.18, .50), (-.08, -.24, .50))}
    if fertig: act(arm, "durchs", 6.0, [(0, weg), (.55, ran()), (1.9, ran(-.8, 1.0)), (3.3, ran(.6, -1.0, .13)), (4.6, ran(-.5, .6)), (6.0, ran())], N, hold=0)
    p = ran(); q = {b: ({"r": v} if isinstance(v, tuple) else v) for b, v in {**N, **p}.items()}; L, R = q.pop("@L")["r"], q.pop("@R")["r"]; HL, HR = q.pop("@HL")["l"], q.pop("@HR")["l"]; q.pop("@hk"); pose(arm, legs(hands(q, HL, HR, 1, 1), L, R))
def messe(wer, arm, auge, normal):
    b = arm.pose.bones["head"]; M_ = b.matrix @ b.bone.matrix_local.inverted(); e = M_ @ Vector(auge); n = (M_.to_3x3() @ Vector(normal)).normalized()
    print("AUGE", wer, "ort", [round(x, 3) for x in e], "blick", [round(x, 3) for x in n], "soll [0,-.955,.296]", "haende", [round(x, 3) for x in hand(arm, ".L")], [round(x, 3) for x in hand(arm, ".R")])
# ---------------------------------------------------------------- Schokolade: probiert vom eigenen Bauch, wird weich, erschrickt
def schoko(arm, N):
    r = (-.235, -.13, .46); mm = {"mouth": {"s": (1.45, 1, 1.5)}}; ooh = {"mouth": {"s": (.7, 1, 2.2)}}
    wisch = lambda x, z, h=0: {"spine": (9, 0, 2), "head": (25 + h, 0, 6), **both(1, .004, -.014), **ha((x, -.235, z), r)}
    leck = lambda k, z=0: {"spine": (3, 0, 4), "head": (11 + 4 * k, 5, 12), "mouth": {"s": (.8, 1, 1.8 + .9 * k)}, **both(.75 - .5 * k, .008, -.010), **ha((.062, -.262 + .01 * k, .735 + .012 * k), r)}
    reib = lambda a: {"spine": (-3, 0, 3 * C(a)), "head": (-9, 5 * S(a), 0), **eyes(.12, 1.15), **mm, **ha((.21, -.16, .47), (.030 + .045 * C(a), -.250, .47 + .035 * S(a))), "body": {"l": (.008 * S(a), 0, -.008)}}
    weich = lambda k, w=0: {"body": {"l": (w * .4, 0, -.020 - .105 * k), "r": (4 * k, 3 * w * 40, 0)}, "spine": {"r": (4 + 7 * k, 60 * w, 0), "s": (1 + .10 * k, 1 + .10 * k, 1 - .20 * k)}, "head": (2 + 12 * k, 16 * k + 80 * w, 0), "arm.L": (5, 20 - 22 * k, 0), "arm.R": (5, -20 + 22 * k, 0), "fore.L": (-22 + 18 * k, 0, 0), "fore.R": (-22 + 18 * k, 0, 0), "mouth": {"s": (1.1 - .3 * k, 1, 1 + .4 * k)}, **both(1 - .45 * k, 0, -.012 * k), "@hk": (0, 0, 0), "@L": (-.01 * k, .095, 0), "@R": (.02 * k, .095, 0)}
    ks = [(0, {}), (.9, {"head": (4, 0, -16), **look(-.012, 0)}), (1.5, {"head": (22, 0, 4), "spine": (7, 0, 0), **both(1.1, 0, -.014)}), (2.0, wisch(-.03, .46)), (2.35, wisch(.075, .43, 2)), (2.6, wisch(.085, .46, -3)), (3.0, leck(0)), (3.25, leck(1)), (3.5, leck(.2)), (3.75, leck(1)), (4.05, leck(.1))]
    ks += [(4.45 + .22 * i, reib(i * PI / 2)) for i in range(9)] + [(6.7, weich(0)), (7.9, weich(.45, .02)), (9.0, weich(.8, -.02)), (10.0, weich(1.)), (10.5, weich(1.05, .008))]
    ks += [(10.72, {"body": {"l": (0, 0, .03)}, "spine": {"r": (-4, 0, 0), "s": (.95, .95, 1.09)}, "head": (-10, 0, 0), "arm.L": (-20, -62, 0), "arm.R": (-20, 62, 0), **eyes(1.3, 1.1), **ooh, "@L": (0, .115, 14), "@R": (0, .115, 14)}, e_out), (11.0, {"spine": {"r": (4, 0, 0), "s": (1.03, 1.03, .97)}, "head": (6, 0, 0), "body": {"l": (0, 0, -.03)}, **eyes(1.2)})]
    ks += [(11.25 + .11 * i, {"spine": (6, 0, 9 * (-1) ** i), "head": (4, 0, -20 * (-1) ** i), "body": {"l": (0, 0, -.025)}, **eyes(.12, 1.1), "arm.L": (0, 0, 0), "arm.R": (0, 0, 0)}) for i in range(6)] + [(12.3, {"head": (18, 0, 0), "spine": (6, 0, 0), **both(1.1, 0, -.012), **ha((.13, -.225, .44), (-.13, -.225, .44))}), (12.75, {"head": (17, 0, 0), "spine": (6, 0, 0), **both(1, 0, -.012), **mm, **ha((.13, -.235, .50), (-.13, -.235, .50))}), (13.6, {})]
    act(arm, "warte_schoko-loop", 13.6, ks, N, blinks=(.6, 1.2, 12.6), hold=.6)
# ---------------------------------------------------------------- Zirkus: drei Baelle, einer landet auf dem Kopf
SCHLAG = .34; RUNDEN = 4; JONG = SCHLAG * 6 * RUNDEN; HALT = .36; KOPF = 14
def clown(arm, N):
    zwei = SCHLAG * 2
    def hd_(t, s, throw):
        """Ort der Hand s: throw = Zeit seit dem letzten Wurf dieser Hand"""
        frei = zwei - HALT; A, B = Vector((s * .105, -.232, .575)), Vector((s * .215, -.165, .545)); tief = Vector((s * .175, -.205, .455))
        if throw < frei: k = e_io(throw / frei); p = A.lerp(B, k); p.z += .035 * S(PI * k) * (1 if k < .5 else .4); return p
        k = (throw - frei) / HALT; return B * (1 - k) ** 2 + tief * 2 * k * (1 - k) + A * k * k + Vector((0, 0, -.03 * S(PI * k)))
    def f(u):
        t = u * JONG; tl, tr = t % zwei, (t - SCHLAG) % zwei; a = tw_(t / (SCHLAG * 6)); w = S(a); bein = max(0, S(PI * (t - SCHLAG * 6.2) / (SCHLAG * 5.6))) if SCHLAG * 6.2 < t < SCHLAG * 11.8 else 0; bein = min(1, bein * 1.6)
        tk = t - (KOPF * SCHLAG + FLUG * .5); bums = max(0, 1 - tk / .30) if tk >= 0 else 0; vor = max(0, 1 - abs(tk + .25) / .25) if tk < 0 else 0; froh = 1 if 0 < tk < 1.6 else 0
        p = {**N, "body": {"l": (.014 * w - .02 * bein, 0, -.016 + .010 * S(2 * tw_(t / zwei)) - .035 * bums), "r": (0, 1.6 * w - 5 * bein, 0)}, "hips": (0, -2 * w, 3 * w), "spine": (1, 2 * w + 3 * bein, -3 * w), "head": (-13 - 5 * vor + 13 * bums, 3 * S(a + .6), 5 * S(tw_(t / zwei))), **both(1.12 - .9 * bums * (bums > .35), .010 * S(tw_(t / zwei)), .012), "mouth": {"s": (1.1 + .5 * bein + .5 * froh, 1, 1.2 + .5 * bein + .6 * froh)}}
        q = {b: dict(zip("rls", full(v))) for b, v in p.items()}; q = hands(q, tuple(hd_(t, 1, tl)), tuple(hd_(t, -1, tr)), 1, 1)
        for i in (2.9, 5.6): q["eye.L"]["s"], q["eye.R"]["s"] = [(1, 1, q[e]["s"][2] * (1 - .92 * max(0, 1 - abs(t - i) / .075))) for e in ("eye.L", "eye.R")]
        return legs(q, FOOT, (.06 * bein, .095 + .13 * bein, 24 * bein))
    action(arm, "warte_clown-loop", JONG, f)
    # Wurf k (0, 1, 2 ...) kommt aus der linken Hand, wenn k gerade ist, und landet nach drei Schlaegen in der anderen
    ruhe = Vector((0, 0, .062)); halb = lambda t: (pose(arm, f((t % JONG) / JONG)), hand(arm, ".L") + ruhe, hand(arm, ".R") + ruhe)[1:]; n = round(JONG / SCHLAG)
    def ball(i, t):
        t %= JONG
        for k in range(i - 3, n + 3, 3):
            ab = k * SCHLAG; an = ab + FLUG
            if ab <= t < ab + 3 * SCHLAG:
                s = 0 if k % 2 == 0 else 1; A, B = halb(ab)[s], halb(an)[1 - s]
                if t >= an: return halb(t)[1 - s], 0.
                x = (t - ab) / FLUG
                if k == KOPF:                                                                                      # hoch, auf den Kopf, weiter
                    O = Vector((.0, -.03, 1.425)); y = x * 2; P, Q, h, z = (A, O, .22, y) if y < 1 else (O, B, .16, y - 1); q = P.lerp(Q, z); q.z += 4 * h * z * (1 - z); q.y -= .16 * S(PI * z) * (1 if y < 1 else .6); return q, x
                q = A.lerp(B, x); q.z += 4 * .60 * x * (1 - x); q.y -= .10 * S(PI * x); return q, x
        raise ValueError(t)
    m = round(JONG * 30); bahn = [[ball(i, JONG * f_ / m) for i in range(3)] for f_ in range(m + 1)]; EXTRA.append(lambda: baelle(lambda i, t: bahn[round(t / JONG * m)][i]))
FLUG = SCHLAG * 3 - HALT
def tw_(x): return x * math.tau
def baelle(ort):
    F = [("c_rot", "c_weiss"), ("c_tuerkis", "c_gelb"), ("c_gelb", "c_rot")]; P = []
    for i, (a, b) in enumerate(F):
        o = sphere("ball", (0, 0, 0), .054, mat(a), 24, 16); o.data.materials.append(mat(b))
        for p in o.data.polygons: c = sum((o.data.vertices[v].co for v in p.vertices), Vector()) / len(p.vertices); p.material_index = int((math.atan2(c.y, c.x) + PI) / (PI / 3)) % 2
        o.data.transform(Matrix.Translation((.4 * i, 0, 0))); weight(o, "b%d" % i); P.append(o)
        for k in range(3): n = torus("naht", (0, 0, 0), .0545, .0016, mat("c_weiss"), 28, 6, Euler((PI / 2, 0, k * PI / 3))); n.data.transform(Matrix.Translation((.4 * i, 0, 0))); weight(n, "b%d" % i); P.append(n)
        for s in (-1, 1): n = lathe("knopf", [(0, 0), (.012, 0), (.010, .003), (0, .004)], mat(b), 14); n.data.transform(Matrix.Translation((0, 0, s * .0535)) @ (Matrix.Rotation(PI, 4, "X") if s < 0 else Matrix())); n.data.transform(Matrix.Translation((.4 * i, 0, 0))); weight(n, "b%d" % i); P.append(n)
    o = join(P, "Baelle"); bake_ao(o, rays=12, dist=.05); wear(o); r = rig("BallRig", {"b%d" % i: ((.4 * i, 0, 0), (.4 * i, 0, .05), None) for i in range(3)}); bind(o, r)
    def f(u):
        p = {}
        for i in range(3): q, x = ort(i, u * JONG); p["b%d" % i] = {"l": (q.x - .4 * i, q.y, q.z), "r": (x * 360, 20 * i, x * 120)}
        return p
    action(r, "lauf-loop", JONG, f); return "jonglierbaelle", [r, o]
EXTRA = []
def ausgeben():
    """nach Nilo: jedes Ding fuer sich, sonst haengt der Export ihm alle fremden Bewegungen an"""
    for bau in EXTRA:
        for a in list(bpy.data.actions): bpy.data.actions.remove(a)
        n, t = bau(); export(n, t, True)
# ---------------------------------------------------------------- Rodeln: sitzt auf dem Kissen und haelt sich am Griff fest; in der Luft reisst er die Arme hoch
def rodeln(arm, sit):
    b = {**sit, "thigh.L": (-80, -20, 0), "thigh.R": (-80, 20, 0), "shin.L": (20, 0, 0), "shin.R": (20, 0, 0), "foot.L": (-16, 0, 8), "foot.R": (-16, 0, -8)}
    zu = lambda k: {**b, "spine": (10 + 2 * S(k), 0, 0), "head": (-10 - 2.5 * S(k - .7), 0, 0), **eyes(.9 + .1 * S(k), 1.05), "mouth": {"s": (1.35, 1, 1.35)}, "@HL": {"l": (.105, -.285, .395 + .006 * S(k))}, "@HR": {"l": (-.105, -.285, .395 + .006 * S(k))}, "@hk": (1, 1, 0)}
    act(arm, "rodel-loop", .8, [(0, zu(0)), (.2, zu(PI / 2)), (.4, zu(PI)), (.6, zu(1.5 * PI)), (.8, zu(0))], hold=0); zeig(arm, "rodel-loop"); bpy.context.scene.frame_set(3); bpy.context.view_layer.update(); print("RODELHAND", [round(v, 3) for v in hand(arm, ".L")]); arm.animation_data.action = None
    ho = lambda k: {**b, "thigh.L": (-70, -24, 0), "thigh.R": (-70, 24, 0), "spine": (-8, 0, 5 * S(k)), "head": (-16, 0, -5 * S(k)), "arm.L": (-150 + 10 * S(k), -34, 0), "arm.R": (-150 - 10 * S(k), 34, 0), "fore.L": (-14, 0, 0), "fore.R": (-14, 0, 0), "eye.L": {"s": (1.15, 1, .35)}, "eye.R": {"s": (1.15, 1, .35)}, "mouth": {"s": (1.5, 1, 1.9)}}
    act(arm, "rodel_hoch-loop", .5, [(0, ho(0)), (.125, ho(PI / 2)), (.25, ho(PI)), (.375, ho(1.5 * PI)), (.5, ho(0))], hold=0)
# ---------------------------------------------------------------- Flickendecke: schuettelt ein kleines Kissen auf, legt den Kopf drauf und nickt im Stehen ein
NICK = 12.6
def flicken(arm, N):
    def k_(z=0., y=0., w=.150, x=0., schraeg=0., **o): return {"spine": (2, 0, 0), "head": (6, 0, 0), **ha((w + x, -.262 + y, .50 + z + schraeg), (-w + x, -.262 + y, .50 + z - schraeg)), **o}
    an = lambda i: k_(.10 if i % 2 == 0 else -.03, -.03, .135 if i % 2 == 0 else .165, spine=(-3 if i % 2 == 0 else 8, 0, 0), head=(2 if i % 2 == 0 else 14, 0, 0), **eyes(.5 if i % 2 else 1.05), body={"l": (0, 0, .004 if i % 2 == 0 else -.03)}, mouth={"s": (1.2, 1, .8)})
    def ein(k, w=0.): return k_(.165 - .03 * k, .035, .145, .03, .035, spine=(3 + 9 * k, 0, 4 + 60 * w), head=(12 + 14 * k, 19 + 5 * k, 10 + 50 * w), body={"l": (w * .3, 0, -.012 - .05 * k), "r": (3 * k, 2 * w * 40, 0)}, mouth={"s": (.9, 1, .9 + .5 * k)}, **eyes(.10, 1.15))
    weit = k_(.02, -.02, .155, spine=(-5, 0, 0), head=(-10, 0, 0), body={"l": (0, 0, .03)}, mouth={"s": (.7, 1, 2.2)}, **{**eyes(1.3, 1.1), "@L": (0, .115, 14), "@R": (0, .115, 14)})
    ks = [(0, k_()), (.8, k_(head=(20, 0, 0), spine=(5, 0, 0), **both(1.05, 0, -.013))), (1.5, k_(head=(20, 0, 3), spine=(5, 0, 0), **both(1.05, 0, -.013)))]
    ks += [(1.85 + .24 * i, an(i)) for i in range(7)] + [(3.75, k_(head=(8, 0, 0), mouth={"s": (1.5, 1, 1.3)}, **eyes(.35, 1.15))), (4.5, ein(0)), (5.6, ein(.35, .012)), (6.9, ein(.55, -.014)), (8.2, ein(.85, .012)), (9.1, ein(1., -.006)), (9.45, ein(1.25)), (9.62, weit, e_out), (9.95, k_(.0, 0, .15, spine=(2, 0, 0), head=(0, 0, 0), **eyes(1.2)))]
    ks += [(10.45, k_(head=(-2, 0, 34), spine=(2, 0, 8), **both(1.1, .012, 0))), (10.95, k_(head=(-2, 0, 34), spine=(2, 0, 8), **both(1.1, .012, 0))), (11.4, k_(head=(-2, 0, -32), spine=(2, 0, -8), **both(1.1, -.012, 0))), (11.9, k_(head=(-2, 0, -32), spine=(2, 0, -8), **both(1.1, -.012, 0))), (NICK, k_())]
    act(arm, "warte_flicken-loop", NICK, ks, N, blinks=(.5, 3.9, 10.7, 12.2), hold=.4); zeig(arm, "warte_flicken-loop"); n = round(NICK * 30); B = []
    for f in range(n + 1): bpy.context.scene.frame_set(f); bpy.context.view_layer.update(); B.append((hand(arm, ".L"), hand(arm, ".R")))
    arm.animation_data.action = None; EXTRA.append(lambda: kuschel(B, n))
def kuschel(B, n):
    import traum_stoff as ts
    P = ts.kissen((0, 0, -.055), .285, .205, .110, mat("d_rosa_punkt"), mat("d_gold_satin"), 3, .8, 16)
    V = [v.co.copy() for v in P[0].data.vertices]; ts.uv_fest(P[0], lambda i: (V[i].x * 3.4 + .1, V[i].y * 3.4 + .1))      # kleines Kissen, kleines Muster
    for s in (-1, 1):
        for t in (-1, 1): P.append(sphere("zb", (s * .134, t * .096, 0), .013, mat("d_gold_satin"), 10, 8))
    for o in P: o.data.transform(Matrix.Rotation(PI / 2, 4, "X")); weight(o, "g")
    o = join(P, "Kuschelkissen"); bake_ao(o, rays=16, dist=.08); wear(o); r = rig("KissenRig", {"g": ((0, 0, 0), (0, 0, .05), None)}); bind(o, r)
    def f(u):
        L, R = B[min(n, round(u * n))]; m = (L + R) * .5 + Vector((0, .012, .012)); x = (L - R); w = x.length; x.normalize(); y = Vector((0, 1, .12)); y = (y - x * y.dot(x)).normalized(); z = x.cross(y); M_ = Matrix((x, y, z)).transposed(); q = max(.88, min(1.1, w / .30)); return {"g": {"l": tuple(m), "r": tuple(math.degrees(a) for a in M_.to_euler("XYZ")), "s": (q, 1 / q, 1 / q)}}
    action(r, "lauf-loop", NICK, f); return "kuschelkissen", [r, o]
# ---------------------------------------------------------------- Fischschuppen: pustet eine Seifenblase, laesst sie auf der Hand landen und tippt sie an
BLASE = 11.6; ROHR = Vector((0, -.035, .115))
def schuppen(arm, N):
    unten = (-.20, -.17, .50); mund = (-.070, -.345, .745); pust = {"mouth": {"s": (.42, 1, 1.9)}}; ooh = {"mouth": {"s": (.75, 1, 2.0)}}; froh = {"mouth": {"s": (1.45, 1, 1.4)}}
    bl = lambda k: {"spine": (5 + 5 * k, 0, 2), "head": (-2 + 7 * k, 0, -3), **both(1 - .45 * k, -.004, -.006), **pust, **ha(None, mund), "body": {"l": (0, 0, -.006 - .014 * k), "s": (1, 1, 1)}}
    hk = (.20, -.265, .560)
    ks = [(0, ha(None, unten)), (.7, {"head": (14, 0, 12), **look(-.010, -.010), **ha(None, (-.15, -.24, .56))}), (1.25, {"spine": (-5, 0, 0), "head": (-10, 0, 0), **eyes(1.1, 1.05), **ooh, **ha(None, mund)}), (1.6, bl(.2)), (2.4, bl(.7)), (3.2, bl(1.)), (3.45, {"spine": (-2, 0, 0), "head": (-6, 0, 4), **both(1.15, .004, .010), **froh, **ha(None, (-.10, -.30, .66))})]
    ks += [(4.2, {"spine": (-5, 0, 3), "head": (-20, 0, 12), **both(1.15, .010, .014), **froh, **ha(None, (-.17, -.20, .52))}), (5.0, {"spine": (-5, 0, 5), "head": (-18, 0, 20), **both(1.1, .012, .012), **froh, **ha(hk, (-.18, -.19, .50))}), (6.0, {"spine": (2, 0, 7), "head": (-4, 0, 24), **both(1.05, .012, 0), **ooh, **ha(hk, (-.18, -.19, .50))}), (6.6, {"spine": (6, 0, 9), "head": (10, 0, 24), **both(1.1, .010, -.010), **ooh, **ha(hk, (-.18, -.19, .50))})]
    ks += [(7.6, {"spine": (8, 0, 10), "head": (12, 6, 25), **both(1.1, .010, -.010), **froh, **ha(hk, (-.16, -.21, .52))}), (8.3, {"spine": (8, 0, 12), "head": (12, 0, 25), **both(.8, .010, -.010), "mouth": {"s": (.8, 1, .8)}, **ha(hk, (.02, -.31, .58))}), (8.62, {"spine": (8, 0, 13), "head": (12, 0, 25), **both(.9, .010, -.010), "mouth": {"s": (.8, 1, .8)}, **ha(hk, (.070, -.315, .590))}, e_in)]
    ks += [(8.74, {"spine": {"r": (-7, 0, 2), "s": (.97, .97, 1.05)}, "head": (-12, 0, 14), "body": {"l": (0, 0, .03)}, **eyes(1.3, 1.1), **ooh, "@L": (0, .115, 12), "@R": (0, .115, 12), **ha((.24, -.20, .66), (-.16, -.24, .66))}, e_out), (9.1, {"spine": (2, 0, 4), "head": (2, 0, 22), **eyes(.10, 1.15), **ha((.22, -.20, .56), (-.18, -.19, .50))}), (9.35, {"spine": (2, 0, 4), "head": (6, 0, 24), **both(1.15, .010, -.008), "mouth": {"s": (.8, 1, 1.3)}, **ha((.22, -.20, .54), (-.18, -.19, .50))})]
    ks += [(10.0, {"spine": (-2, 0, 0), "head": (-4, 9, 0), **froh, **eyes(.35, 1.15), **ha((.22, -.17, .52), unten)}), (10.6, {"spine": (-2, 0, 0), "head": (-4, -7, 0), **froh, **eyes(.5, 1.1), **ha(None, unten)}), (BLASE, ha(None, unten))]
    act(arm, "warte_schuppen-loop", BLASE, ks, N, blinks=(.4, 5.6, 10.9), hold=.35); zeig(arm, "warte_schuppen-loop"); n = round(BLASE * 30); B = []
    for f in range(n + 1): bpy.context.scene.frame_set(f); bpy.context.view_layer.update(); b = arm.pose.bones["hand.R"]; B.append((hand(arm, ".L"), hand(arm, ".R")))
    arm.animation_data.action = None; EXTRA.append(lambda: pusterohr(B, n))
def pusterohr(B, n):
    """Stab mit Ring, dazu die Blase. Sie waechst vor dem Ring, steigt, sinkt auf die linke Hand und platzt"""
    P = [tube("st", [(0, 0, -.085), (0, -.002, -.02), (0, -.010, .050), (0, -.022, .085)], .0085, mat("a_koralle"), 12), sphere("kn", (0, 0, -.090), (.014, .014, .012), mat("a_gelb"), 12, 8), torus("ri", (0, -.035, .115), .034, .0055, mat("a_gelb"), 28, 8, Euler((math.radians(74), 0, 0)))]
    for i in range(3): P.append(torus("rl", (0, 0, -.06 + .022 * i), .0095, .0028, mat("a_gelb"), 14, 6))
    for o in P: weight(o, "g")
    bu = sphere("blase", (0, 0, 0), .1, mat("a_seifenblase"), 36, 24); weight(bu, "b"); P.append(bu)
    o = join(P, "Pusterohr"); r = rig("BlaseRig", {"g": ((0, 0, 0), (0, 0, .05), None), "b": ((0, 0, 0), (0, 0, .05), None)}); bind(o, r)
    def f(u):
        t = u * BLASE; L, R = B[min(n, round(u * n))]; z = smooth_(.55, 1.2, t) * (1 - smooth_(3.5, 4.3, t)); kipp = -18 * z - 30 * (1 - z); g = {"l": tuple(R + Vector((0, -.006, .01))), "r": (kipp * -1 if False else kipp * .3, 0, 0)}
        ring = R + Vector((0, -.006, .01)) + ROHR; auf = B[round(3.4 / BLASE * n)][1] + Vector((0, -.006, .01)) + ROHR
        if t < 1.55 or t > 8.66: return {"g": g, "b": {"l": (0, 0, .5), "s": (.001, .001, .001)}}
        k = smooth_(1.55, 3.3, t); s = .14 + .90 * k; w = .05 * S(t * 7.0) * (1 if t > 3.4 else .5)
        if t < 3.4: q = ring + Vector((0, -.1 * s, 0))
        else:
            A = auf + Vector((0, -.1 * s, 0)); O = Vector((.10, -.42, 1.32)); H = lambda: L + Vector((0, -.020, .135))
            a, b = smooth_(3.4, 4.7, t), smooth_(4.7, 6.5, t); q = A.lerp(O, a) if b <= 0 else O.lerp(H(), b); q += Vector((.025 * S(t * 2.1), 0, .012 * S(t * 2.7))) * (a * (1 - b) + .25 * b)
        e = smooth_(8.50, 8.66, t); return {"g": g, "b": {"l": tuple(q), "s": (s * (1 + w - .1 * e), s * (1 + w * .5), s * (1 - w))}}
    action(r, "lauf-loop", BLASE, f); return "pusterohr", [r, o]
def smooth_(a, b, x): k = max(0., min(1., (x - a) / (b - a))); return k * k * (3 - 2 * k)
# ---------------------------------------------------------------- Pixel: sitzt am Boden und spielt auf einem kleinen Geraet
SPIEL = 9.0
def pixel(arm, sit):
    def k_(x, z, d=0, **o):                                                                     # x = in die Kurve legen, z = Geraet heben
        return {**sit, "thigh.L": (-86, -30, 0), "thigh.R": (-86, 30, 0), "spine": (6 - d, 9 * x, -6 * x), "head": (15 - d * 1.5, 8 * x, -4 * x), **both(1.05, .004 * x, -.013), "mouth": {"s": (.8, 1, .9)}, "@HL": {"l": (.100 + .02 * x, -.222, .545 + z + .030 * x)}, "@HR": {"l": (-.100 + .02 * x, -.222, .545 + z - .030 * x)}, "@hk": (1, 1, 0), **o}
    ju = {"mouth": {"s": (1.55, 1, 1.9)}, "eye.L": {"s": (1.15, 1, .14)}, "eye.R": {"s": (1.15, 1, .14)}}; oh = {"mouth": {"s": (.7, 1, 2.1)}, **both(1.3, 0, -.013)}
    ks = [(0, k_(0, 0)), (.7, k_(.15, .004)), (1.3, k_(1, .01)), (1.75, k_(.85, .015)), (2.2, k_(-.9, .005)), (2.8, k_(-1.15, .012)), (3.2, k_(.3, 0)), (3.55, k_(0, -.01, -4)), (3.72, k_(0, .035, 6, **oh)), (4.0, k_(0, 0, 0, **oh)), (4.5, k_(-.2, 0, -5)), (5.0, k_(1.2, .01, -5)), (5.4, k_(-1.2, .01, -5)), (5.8, k_(.6, 0, -6)), (6.2, k_(0, .01, -6))]
    hoch = lambda z, s: k_(s, z, 16, **ju)
    ks += [(6.5, hoch(.205, 0), e_over), (6.75, hoch(.16, .3)), (7.0, hoch(.21, -.3)), (7.25, hoch(.16, .3)), (7.5, hoch(.205, 0)), (8.2, k_(0, .02, 3, mouth={"s": (1.4, 1, 1.3)})), (9.0, k_(0, 0))]
    fuss = lambda t, p: {**p, "foot.L": {"r": (p["foot.L"]["r"][0] + 8 * S(tw_(t / 1.5)), 0, 10)}, "foot.R": {"r": (p["foot.R"]["r"][0] - 8 * S(tw_(t / 1.5)), 0, -14)}}
    act(arm, "warte_pixel-loop", SPIEL, ks, blinks=(1.0, 3.0, 4.7, 8.4), hold=.4, over=fuss); zeig(arm, "warte_pixel-loop")
    n = round(SPIEL * 30); B = []
    for f in range(n + 1): bpy.context.scene.frame_set(f); bpy.context.view_layer.update(); L, R = hand(arm, ".L"), hand(arm, ".R"); h = arm.pose.bones["head"]; B.append((L, R, (h.matrix @ h.bone.matrix_local.inverted()) @ Vector((0, -.26, .93))))
    arm.animation_data.action = None; EXTRA.append(lambda: geraet(B, n))
def geraet(B, n):
    w, tk, pk, dk, sw = mat("y_weiss"), mat("y_tuerkis"), mat("y_pink"), mat("y_dunkel"), mat("t_black", (.03, .03, .04), 0, .5); P = []
    k = box("gh", (0, 0, 0), (.196, .030, .118), w, .012, 3); P.append(k); P.append(box("gr", (0, .0165, 0), (.170, .006, .092), tk, .004, 2))
    P.append(box("rahm", (0, -.0135, .006), (.104, .006, .084), dk, .003, 2)); sch = obj("bild", [(-.046, -.0172, -.030), (.046, -.0172, -.030), (.046, -.0172, .042), (-.046, -.0172, .042)], [[0, 1, 2, 3]], mat("handspiel"))
    uv = sch.data.uv_layers.new(name="UVMap")
    for l, c in zip(uv.data, ((0, 1), (1, 1), (1, 0), (0, 0))): l.uv = c
    P.append(sch); P += [box("k1", (-.075, -.0165, .012), (.030, .007, .010), sw, .002, 1), box("k2", (-.075, -.0165, .012), (.010, .007, .030), sw, .002, 1)]
    for x, z, m in ((.067, .002, pk), (.084, .020, tk)): c = lathe("kn", [(0, 0), (.0085, 0), (.0085, .004), (.006, .006), (0, .0065)], m, 16); c.data.transform(Matrix.Translation((x, -.0145, z)) @ Matrix.Rotation(PI / 2, 4, "X")); P.append(c)
    for i in range(4): P.append(box("ls", (.066 + .007 * i, -.0152, -.036), (.0032, .002, .020), dk, .0008, 1, Euler((0, .35, 0))))
    for s in (-1, 1): P.append(box("st", (-.012 + s * .0, -.0155, -.046) if s < 0 else (.012, -.0155, -.046), (.014, .003, .005), dk, .001, 1)); P.append(box("sh", (s * .070, 0, .060), (.040, .022, .008), pk, .003, 2))
    P.append(tube("an", [(.082, .006, .058), (.082, .006, .098)], .0022, mat("n_steel"), 8)); P.append(sphere("ak", (.082, .006, .100), .0052, pk, 10, 8))
    for x, z in ((-.088, -.050), (.088, -.050), (-.088, .046)): P.append(lathe("sr", [(0, 0), (.0035, 0), (.003, .001), (0, .0012)], mat("n_steel"), 10)); P[-1].data.transform(Matrix.Translation((x, -.0150, z)) @ Matrix.Rotation(PI / 2, 4, "X"))
    for o in P: weight(o, "g")
    o = join(P, "Spielgeraet"); bake_ao(o, rays=20, dist=.05); wear(o); r = rig("GeraetRig", {"g": ((0, 0, 0), (0, 0, .05), None)}); bind(o, r)
    def f(u):
        L, R, kopf = B[min(n, round(u * n))]; m = (L + R) * .5 + Vector((0, -.012, .020)); x = (L - R).normalized(); y = (m - kopf); y = (y - x * y.dot(x)).normalized(); z = x.cross(y); M_ = Matrix((x, y, z)).transposed(); return {"g": {"l": tuple(m), "r": tuple(math.degrees(a) for a in M_.to_euler("XYZ"))}}
    action(r, "lauf-loop", SPIEL, f); return "spielgeraet", [r, o]
