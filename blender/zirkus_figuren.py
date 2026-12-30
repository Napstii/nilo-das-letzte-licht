"""Bewohner, Gegner, Boss und Aufsatz von Zirkus Absurdio.  blender -b --python zirkus_figuren.py -- volk4 ... kegler boxkiste beckenaffe ballonhund kasimir hand kostuem
Blick nach vorn = -y. Jede Figur ist ein anderes Spielzeug: Nussknacker, Stehauf, Gliederpuppe, Aufziehclown, Stoffpuppe"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zirkus import *
from acting import e_in, e_out, e_over
T_ = lambda t: t * math.tau
FELL = lambda: mat("w_weiss", CC["weiss"], 0, .95)
def W(n): return mat("w_" + n, CC[n], 0, .95)                                          # Wollfilz
def auge_flaeche(c, r): cx, cy, cz = c; return lambda x, z: cy - r[1] * math.sqrt(max(0., 1 - ((x - cx) / r[0]) ** 2 - ((z - cz) / r[2]) ** 2))
class Figur:
    def __init__(s): s.P = []
    def add(s, o, w): weight(o, w); s.P.append(o); return o
    def fertig(s, name, bones, anims, extra=()):
        o = join(s.P, name); bake_ao(o, ground=0., dist=.5); wear(o); a = rig(name + "Rig", bones); bind(o, a); ex = []
        for n, teile, b in extra: q = join(teile, n); bake_ao(q, [o], dist=.2); wear(q); q.name = n; weight(q, b); bind(q, a); ex.append(q)
        for n, d, fn in anims: action(a, n, d, fn)
        set_pose(a, {}); export(name, [a, o] + ex, True)
def gelenk(f, pts, r, m, w, seg=16): return f.add(tube("g", pts, r, m, seg), w)
def leute(st=1., bein=True, mund="s", armruhe=0., rock=0., hub=.055):
    """gleiche Bewegungen fuer alle, aber jeder auf seine Art: st = wie beweglich, rock = Stehauf (Neigung statt Schritte), mund: s = Lippe skaliert, k = Kiefer geht hinunter (hub = wie weit, er darf nirgends hineinrutschen), v = Schublade faehrt nach vorn heraus, d = Klappe kippt nach vorn"""
    bl = lambda t, t0: 1 - .92 * max(0, 1 - abs(t - t0) / .03); ey = lambda k: {"eye.L": {"s": (1, 1, k)}, "eye.R": {"s": (1, 1, k)}}
    M = (lambda w, h: {"mouth": {"s": (w, 1, h)}}) if mund == "s" else {"k": lambda w, h: {"mouth": {"l": (0, 0, -hub * max(0, h - 1))}}, "v": lambda w, h: {"mouth": {"l": (0, -hub * max(0, h - 1), 0)}}, "d": lambda w, h: {"mouth": {"r": (hub * max(0, h - 1), 0, 0)}}}[mund]; q = st; R = lambda t, k: {"root": {"r": (rock * .4 * k * C(T_(t)), rock * k * S(T_(t)), 0)}} if rock else {}
    def z(*d):
        o = {}
        for x in d: o.update(x)
        return o
    return [("idle-loop", 2.4, lambda t: z({"body": {"s": (1 + .012 * S(T_(t)) * q, 1, 1 - .016 * S(T_(t)) * q), "r": (0, 2.2 * S(T_(t)) * q, 0)}, "head": {"r": (0, -3 * S(T_(t) - .5) * q, 6 * S(T_(t)))}, "arm.L": {"r": (0, armruhe + 5 * S(T_(t)), 0)}, "arm.R": {"r": (0, -armruhe + 5 * S(T_(t) + .6), 0)}}, ey(bl(t, .4) * bl(t, .85)), R(t, 4))),
        ("talk-loop", 1.2, lambda t: z({"body": {"r": (4 * S(T_(t)) * q, 3 * S(T_(t)) * q, 0), "l": (0, 0, .02 * abs(S(T_(t) * 2)))}, "head": {"r": (6 * S(T_(t) * 2) * q, 5 * S(T_(t)) * q, 7 * S(T_(t) + 1))}, "arm.L": {"r": (-20, armruhe - 35 + 20 * S(T_(t) * 2), 0)}, "arm.R": {"r": (-14, -armruhe + 26 + 18 * S(T_(t) + 1), 0)}, "brow": {"l": (0, 0, .02 * S(T_(t)))}}, M(1 - .3 * abs(S(T_(t) * 3)), 1 + 1.8 * abs(S(T_(t) * 3))), ey(bl(t, .7)), R(t, 5))),
        ("wave-loop", .9, lambda t: z({"arm.L": {"r": (0, -100 + 24 * S(T_(t) * 2), 0)}, "arm.R": {"r": (0, 10, 0)}, "body": {"r": (0, -5 * q, 0), "l": (0, 0, .05 * abs(S(T_(t))))}, "head": {"r": (0, 6 * S(T_(t)), 0)}}, M(1.3, 1.6), R(t, 7))),
        ("jubel-loop", .7, lambda t: z({"root": {"l": (0, 0, (.34 if not rock else .16) * abs(S(PI * t))), "r": (0, rock * 12 * S(T_(t)), 0)}, "body": {"s": (1 + .07 * C(T_(t)) * q, 1, 1 - .09 * C(T_(t)) * q)}, "arm.L": {"r": (0, -122 + 16 * S(T_(t) * 2), 0)}, "arm.R": {"r": (0, 122 - 16 * S(T_(t) * 2), 0)}, "leg.L": {"r": (0, -14 * S(PI * t), 0)}, "leg.R": {"r": (0, 14 * S(PI * t), 0)}, "head": {"r": (-10, 6 * S(T_(t)), 0)}}, M(1.4, 2.4))),
        ("sorge-loop", 1.8, lambda t: z({"body": {"r": (8 * q, 0, 4 * S(T_(t)))}, "head": {"r": (10, 0, 14 * S(T_(t)))}, "arm.L": {"r": (-58, -20, 34)}, "arm.R": {"r": (-58, 20, -34)}, "brow": {"l": (0, 0, .026)}}, M(.6, 1.4), ey(bl(t, .5)), R(t, 4))),
        ("walk-loop", .62, lambda t: z({"root": {"l": (0, 0, .05 * abs(S(T_(t)))), "r": (0, (8 + rock * 8) * S(T_(t)), 0)}, "leg.L": {"r": (34 * S(T_(t)), 0, 0)}, "leg.R": {"r": (-34 * S(T_(t)), 0, 0)}, "arm.L": {"r": (-26 * S(T_(t)), armruhe, 0)}, "arm.R": {"r": (26 * S(T_(t)), -armruhe, 0)}, "head": {"r": (0, -6 * S(T_(t)), 0)}}))]
def knochen(body=(.45, 1.15), kopf=1.20, arm=(.36, 1.10), hand=.62, bein=(.17, .50), auge=(.14, -.3, 1.6), mund=(-.3, 1.4), braue=1.75):
    B_ = {"root": ((0, 0, 0), (0, 0, .15), None), "body": ((0, 0, body[0]), (0, 0, body[1]), "root"), "head": ((0, 0, kopf), (0, 0, kopf + .3), "body"), "brow": ((0, auge[1], braue), (0, auge[1], braue + .1), "head"), "mouth": ((0, mund[0], mund[1]), (0, mund[0], mund[1] + .08), "head")}
    for s, n in ((1, ".L"), (-1, ".R")): B_.update({"arm" + n: ((s * arm[0], 0, arm[1]), (s * (arm[0] + .06), 0, hand), "body"), "leg" + n: ((s * bein[0], 0, bein[1]), (s * bein[0], 0, .1), "root"), "eye" + n: ((s * auge[0], auge[1], auge[2]), (s * auge[0], auge[1], auge[2] + .08), "head")})
    return B_
def augen(f, F, x, z, r=(.05, .02, .065), m=None, glanz=True):
    for s, n in ((1, "eye.L"), (-1, "eye.R")): f.add(sphere("ey", (s * x, F(s * x, z) - .004, z), r, m or K("schwarz"), 18, 12), n); glanz and f.add(sphere("eh", (s * x + r[0] * .3, F(s * x, z) - r[1] - .002, z + r[2] * .4), (r[0] * .28, .006, r[2] * .24), K("weiss"), 8, 6), n)
def handschuh(f, c, w, s=1, m=None, k=1.):
    m = m or K("weiss"); c = Vector(c); f.add(sphere("ha", c, (.095 * k, .085 * k, .11 * k), m, 18, 12), w); f.add(torus("st", c + Vector((0, 0, .10 * k)), .062 * k, .028 * k, m, 18, 8), w)
    for i in range(3): f.add(sphere("fi", c + Vector((0, (i - 1) * .055 * k, -.085 * k)), (.034 * k, .033 * k, .062 * k), m, 10, 8), w)
    f.add(sphere("da", c + Vector((-s * .03 * k, -.085 * k, .0)), (.032 * k, .05 * k, .034 * k), m, 10, 8), w)

def volk4():
    """Direktor Firlefanz: Nussknacker mit Zylinder, Kiefer zum Klappen"""
    f = Figur(); A = f.add; haut = mat("c_haut", (.74, .45, .26), 0, .5); R_, S_, G_, W_ = K("rot"), K("schwarz"), GOLD(), K("weiss")
    for s, n in ((1, ".L"), (-1, ".R")):
        A(lathe("be", [(0, .30), (.105, .30), (.11, .62), (0, .62)], W_, 20, (s * .15, 0, 0)), "leg" + n); A(lathe("st", [(0, .0), (.13, .0), (.125, .10), (.12, .34), (.135, .36), (.13, .40), (0, .40)], S_, 20, (s * .15, 0, 0)), "leg" + n); A(sphere("sc", (s * .15, -.09, .055), (.115, .20, .09), S_, 18, 12), "leg" + n)
        A(torus("sg", (s * .15, 0, .37), .128, .016, G_, 22, 6), "leg" + n); A(tube("sn", [(s * .265, 0, .40), (s * .262, 0, .62)], .014, G_, 6), "leg" + n)
        A(sphere("ep", (s * .37, 0, 1.17), (.15, .14, .065), G_, 22, 12), "arm" + n); [A(tube("fr", [(s * .37 + C(a) * .13, S(a) * .12, 1.15), (s * .37 + C(a) * .145, S(a) * .135, 1.06)], .014, G_, 5), "arm" + n) for a in np.linspace(0, math.tau, 14, False)]
        A(tube("ar", [(s * .37, 0, 1.12), (s * .42, 0, .90), (s * .42, -.02, .72)], [.095, .088, .08], R_, 16), "arm" + n); A(torus("mg", (s * .42, -.02, .70), .082, .020, G_, 20, 8), "arm" + n); handschuh(f, (s * .42, -.02, .58), "arm" + n, s)
    A(lathe("ro", [(0, .56), (.33, .56), (.34, .60), (.29, .80), (.30, 1.0), (.33, 1.12), (.28, 1.20), (.16, 1.24), (0, 1.24)], R_, 40), "body"); A(lathe("gu", [(.300, .78), (.315, .79), (.315, .87), (.302, .88)], S_, 40), "body"); A(box("gs", (0, -.315, .83), (.12, .03, .11), G_, .02), "body")
    for z in (.66, .95, 1.05): [A(sphere("kn", (s * .10, -.31 - .02 * (z > 1), z), .024, G_, 10, 8), "body") for s in (-1, 1)]; A(tube("ko", [(-.10, -.325, z), (0, -.345, z - .015), (.10, -.325, z)], .010, G_, 6), "body")
    for s in (-1, 1): sch = box("sw", (s * .13, .30, .50), (.20, .05, .42), R_, .02); A(sch, "body")                     # Frackschoesse
    KC = (0, 0, 1.56); r_ = (.27, .25, .30); A(lathe("kf", [(0, 1.24), (.20, 1.25), (.262, 1.34), (.275, 1.52), (.265, 1.74), (.24, 1.82), (0, 1.83)], haut, 36), "head"); F = lambda x, z: -math.sqrt(max(.001, .272 ** 2 - x * x))
    A(box("mu", (0, -.245, 1.395), (.235, .06, .10), S_, .01), "head"); A(box("zo", (0, -.262, 1.435), (.21, .045, .036), W_, .006), "head"); A(box("zu", (0, -.272, 1.385), (.20, .045, .034), W_, .006), "mouth"); A(box("ki", (0, -.262, 1.335), (.25, .075, .085), haut, .02), "mouth")
    A(tube("ba", [(0, -.29, 1.33), (0, -.32, 1.22), (0, -.31, 1.08), (0, -.33, 1.02)], [.12, .115, .075, .015], FELL(), 16), "mouth")
    for s in (-1, 1): A(tube("sb", [(0, -.30, 1.47), (s * .09, -.30, 1.465), (s * .19, -.25, 1.48), (s * .25, -.20, 1.55), (s * .235, -.20, 1.60)], [.036, .042, .032, .018, .006], S_, 10), "head"); A(sphere("bk", (s * .16, F(.16, 1.5) + .01, 1.51), (.05, .02, .04), K("pink"), 14, 8), "head"); A(tube("ha", [(s * .24, .02, 1.75), (s * .29, .02, 1.62), (s * .27, .03, 1.50)], [.03, .07, .03], FELL(), 10), "head"); A(tube("br", [(s * .05, F(.05, 0) - .015, 1.72), (s * .11, F(.11, 0) - .015, 1.75), (s * .18, F(.18, 0) - .005, 1.73)], [.012, .024, .010], S_, 8), "brow")
    A(sphere("na", (0, -.31, 1.53), (.042, .055, .055), haut, 16, 10), "head"); augen(f, F, .105, 1.62, (.045, .018, .055))
    A(lathe("zy", [(.27, 1.79), (.41, 1.785), (.425, 1.80), (.40, 1.82), (.25, 1.825), (.24, 1.86), (.235, 2.05), (.26, 2.26), (.25, 2.29), (0, 2.30)], S_, 40), "head"); A(lathe("zb", [(.242, 1.835), (.252, 1.84), (.248, 1.92), (.238, 1.925)], R_, 40), "head"); A(tube("fe", [(.24, -.05, 1.87), (.34, -.02, 2.08), (.36, 0, 2.30), (.30, 0, 2.42)], [.02, .05, .045, .008], W("gelb"), 10), "head")
    A(box("he", (0, .34, 1.32), (.10, .20, .05), haut, .02), "mouth")                                                             # Hebel am Ruecken
    f.fertig("volk4", knochen((.55, 1.2), 1.25, (.37, 1.14), .58, (.15, .60), (.105, -.25, 1.62), (-.26, 1.36), 1.72), leute(.45, mund="k"))
def volk5():
    """Bruno, der starke Mann: ein Stehaufmaennchen"""
    f = Figur(); A = f.add; haut = mat("c_haut", (.74, .45, .26), 0, .5); R_ = .52
    ku = lathe("bd", [(0, 0), (.20, .02), (.38, .12), (.50, .32), (.52, .55), (.47, .80), (.36, 1.02), (.22, 1.14), (0, 1.16)], K("rot"), 48); A(ku, "body")
    for z0, z1 in ((.16, .26), (.40, .50), (.64, .74)): pr = [(0, 0), (.20, .02), (.38, .12), (.50, .32), (.52, .55), (.47, .80), (.36, 1.02), (.22, 1.14)]; A(lathe("ri", [(np.interp(z, [p[1] for p in pr], [p[0] for p in pr]) + .007, z) for z in np.linspace(z0, z1, 6)], K("weiss"), 48), "body")
    A(torus("gu", (0, 0, .86), .448, .040, K("schwarz"), 44, 10), "body"); A(sphere("gs", (0, -.46, .86), (.11, .05, .09), GOLD(), 20, 12), "body"); A(lathe("br", [(.40, .955), (.365, 1.025), (.23, 1.15), (0, 1.17)], haut, 40), "body")
    for s, n in ((1, ".L"), (-1, ".R")):
        A(tube("tr", [(s * .20, -.36, .92), (s * .19, -.29, 1.07), (s * .17, .0, 1.18), (s * .19, .30, 1.05)], .035, K("rot"), 10), "body"); A(sphere("sc", (s * .42, 0, 1.03), (.15, .15, .15), haut, 20, 14), "arm" + n); A(tube("oa", [(s * .44, 0, 1.02), (s * .55, 0, .90), (s * .60, -.02, .80)], [.11, .135, .09], haut, 16), "arm" + n); A(tube("ua", [(s * .60, -.02, .82), (s * .64, -.05, .68), (s * .63, -.08, .54)], [.085, .115, .075], haut, 16), "arm" + n); A(lathe("ab", [(.075, 0), (.10, .01), (.10, .10), (.08, .11)], K("schwarz"), 20, (s * .632, -.075, .535)), "arm" + n); A(sphere("fa", (s * .63, -.09, .45), (.11, .11, .105), haut, 18, 12), "arm" + n)
    A(tube("ha", [(-.63, -.42, .45), (-.63, .24, .45)], .034, EM("iron"), 10), "arm.R"); [A(sphere("hk", (-.63, y, .45), .155, K("schwarz"), 22, 14), "arm.R") for y in (-.50, .32)]
    c, r = (0, 0, 1.44), (.30, .28, .32); A(sphere("kf", c, r, haut, 40, 26), "head"); F = auge_flaeche(c, r)
    for s in (-1, 1): A(sphere("oh", (s * .30, .0, 1.42), (.05, .06, .08), haut, 14, 10), "head"); A(tube("sb", [(0, F(0, 1.36) - .05, 1.37), (s * .11, F(.11, 1.35) - .04, 1.35), (s * .22, F(.22, 1.38) - .03, 1.37), (s * .27, -.17, 1.46), (s * .22, -.20, 1.50)], [.042, .050, .036, .022, .010], K("schwarz"), 12), "head"); A(sphere("bk", (s * .19, F(.19, 1.40) + .004, 1.42), (.055, .02, .04), K("pink"), 14, 8), "head"); A(tube("br", [(s * .05, F(.05, 1.60) - .008, 1.60), (s * .12, F(.12, 1.62) - .012, 1.625), (s * .19, F(.19, 1.59) - .004, 1.595)], [.016, .026, .012], K("schwarz"), 8), "brow")
    A(sphere("na", (0, F(0, 1.44) - .02, 1.445), (.052, .055, .048), haut, 16, 10), "head"); A(tube("mu", [(.02 * i, F(.02 * i, 1.27) - .004, 1.265 + .0012 * i * i) for i in range(-4, 5)], .016, K("schwarz"), 8), "mouth"); augen(f, F, .115, 1.52)
    A(tube("lo", [(0, -.14, 1.735), (.02, -.21, 1.765), (.05, -.18, 1.80), (.03, -.12, 1.79)], [.03, .035, .025, .008], K("schwarz"), 10), "head"); [A(tube("hr", [(s * .02, -.10, 1.755), (s * .15, -.02, 1.735), (s * .26, .04, 1.62)], [.03, .045, .02], K("schwarz"), 10), "head") for s in (-1, 1)]
    f.fertig("volk5", knochen((.12, 1.0), 1.16, (.42, 1.05), .5, (.1, .1), (.115, -.26, 1.52), (-.27, 1.27), 1.60), leute(.8, rock=1.))
def volk6():
    """Mimi, die Seiltaenzerin: gedrechselte Gliederpuppe mit Tuellrock und Schirm"""
    f = Figur(); A = f.add; H_ = mat("c_haut", (.74, .45, .26), 0, .5); P_, G_ = K("pink"), GOLD()
    for s, n in ((1, ".L"), (-1, ".R")):
        A(tube("ob", [(s * .085, 0, .74), (s * .095, 0, .56), (s * .09, 0, .42)], [.062, .066, .040], H_, 16), "leg" + n); A(sphere("kn", (s * .09, 0, .40), .044, G_, 14, 10), "leg" + n); A(tube("ub", [(s * .09, 0, .38), (s * .09, .015, .24), (s * .09, 0, .10)], [.036, .050, .030], H_, 16), "leg" + n); A(sphere("fu", (s * .09, -.05, .055), (.052, .12, .055), P_, 16, 10), "leg" + n); [A(torus("bd", (s * .09, 0, z), .042, .010, P_, 16, 6), "leg" + n) for z in (.13, .19)]
        A(sphere("sc", (s * .185, 0, 1.10), .058, G_, 16, 10), "arm" + n); A(tube("oa", [(s * .19, 0, 1.09), (s * .27, 0, .98), (s * .30, 0, .87)], [.040, .044, .028], H_, 14), "arm" + n); A(sphere("el", (s * .305, 0, .855), .034, G_, 12, 8), "arm" + n); A(tube("ua", [(s * .31, 0, .84), (s * .33, -.04, .74), (s * .33, -.09, .64)], [.028, .034, .024], H_, 14), "arm" + n); A(sphere("ha", (s * .33, -.105, .605), (.036, .045, .05), H_, 14, 10), "arm" + n)
    A(lathe("hs", [(0, .615), (.07, .62), (.135, .655), (.158, .70), (.155, .775), (0, .78)], K("weiss"), 32), "body")      # Hoeschen: schliesst zu den Beinen, auch wenn sie sich reckt
    A(lathe("mi", [(0, .72), (.13, .72), (.155, .78), (.115, .88), (.135, .98), (.165, 1.06), (.13, 1.14), (.05, 1.17), (0, 1.17)], P_, 32), "body"); A(lathe("de", [(.137, 1.05), (.150, 1.09), (.10, 1.16), (.05, 1.175), (0, 1.175)], H_, 28), "body")
    for k, (r1, z1, m) in enumerate(((.44, .80, "pink"), (.40, .84, "weiss"), (.34, .875, "pink"))):
        v, fa = [], []; n = 96
        for i in range(n): a = math.tau * i / n; q = S(a * 12 + k) ; v += [(C(a) * .115, S(a) * .115, .865), (C(a) * r1 * .6, S(a) * r1 * .6, z1 + .055 + .018 * q), (C(a) * r1, S(a) * r1, z1 + .045 * q)]
        for i in range(n): j = (i + 1) % n; fa += [[i * 3 + d, i * 3 + d + 1, j * 3 + d + 1, j * 3 + d] for d in (0, 1)]
        t = obj("tu", v, fa, W(m)); mod(t, "SOLIDIFY", thickness=.012); A(t, "body")
    A(tube("ha", [(0, 0, 1.15), (0, 0, 1.24)], .038, H_, 14), "body"); A(torus("hb", (0, 0, 1.185), .042, .012, G_, 18, 6), "body"); c, r = (0, 0, 1.44), (.22, .21, .235); A(sphere("kf", c, r, H_, 36, 24), "head"); F = auge_flaeche(c, r); HM = K("orange")
    hk = sphere("hr", (0, .025, 1.475), (.236, .222, .232), HM, 36, 24); bm_del = [p.index for p in hk.data.polygons if p.center.y < -.10 and p.center.z < 1.60]; me = hk.data; import bmesh; b_ = bmesh.new(); b_.from_mesh(me); b_.faces.ensure_lookup_table(); bmesh.ops.delete(b_, geom=[b_.faces[i] for i in bm_del], context="FACES"); b_.to_mesh(me); b_.free(); mod(hk, "SOLIDIFY", thickness=.02); A(hk, "head")
    for i in range(3): A(torus("du", (0, .05, 1.70 + i * .045), .095 - .028 * i, .040, HM, 24, 10), "head")
    A(torus("kr", (0, .03, 1.665), .125, .014, G_, 28, 6), "head"); A(sphere("st", (0, -.095, 1.68), .024, K("tuerkis"), 12, 8), "head"); A(tube("mu", [(.014 * i, F(.014 * i, 1.345) - .003, 1.335 + .0014 * i * i) for i in range(-4, 5)], .013, K("rot"), 8), "mouth"); A(sphere("na", (0, F(0, 1.41) - .012, 1.41), (.020, .022, .020), H_, 12, 8), "head"); augen(f, F, .085, 1.46, (.036, .014, .050))
    for s in (-1, 1): A(sphere("bk", (s * .135, F(.135, 1.385) + .002, 1.385), (.038, .012, .028), P_, 12, 8), "head"); A(tube("br", [(s * .05, F(.05, 1.555) - .006, 1.555), (s * .09, F(.09, 1.57) - .007, 1.57), (s * .135, F(.135, 1.55) - .004, 1.55)], .009, HM, 6), "brow"); [A(tube("wi", [(s * (.085 + .022), F(.107, 1.49) - .012, 1.48 + .012 * q), (s * (.125 + .006 * q), F(.125, 1.49) - .018, 1.485 + .022 * q)], [.006, .002], K("schwarz"), 5), "eye" + (".L" if s > 0 else ".R")) for q in range(3)]
    # Schirm: nach aussen geneigt, damit er nie vor dem Gesicht oder im Rock haengt
    SO = Vector((-.33, -.11, .60)); Q = Euler((math.radians(7), math.radians(-47), 0)).to_matrix().to_4x4(); X = Matrix.Translation(SO) @ Q
    sm = [tube("sg", [(0, 0, -.13), (0, 0, 1.03)], .012, G_, 8), sphere("sk", (0, 0, 1.045), .022, G_, 10, 8), sphere("sf", (0, 0, -.14), .024, P_, 10, 8)] + [tube("sp", [(0, 0, .74), (C(a) * .33, S(a) * .33, .835)], .005, G_, 5) for a in [math.tau * i / 10 for i in range(10)]]
    sm.append(streif([(.42, .78), (.32, .885), (.17, .965), (0, 1.0)], 10, [F_("pink"), F_("creme")], 4, lambda a, r, z, u: (r, z - .028 * abs(S(a * 5)) * r / .42), dick=.012))
    for q in sm: q.data.transform(X); A(q, "arm.R")
    f.fertig("volk6", knochen((.74, 1.1), 1.22, (.185, 1.10), .62, (.09, .74), (.085, -.2, 1.46), (-.2, 1.335), 1.555), leute(1.1))
def volk7():
    """Tilli, der Clown: Bohnensack mit Bommeln, riesige Schuhe"""
    f = Figur(); A = f.add; G_, R_, B_ = F_("gelb"), K("rot"), F_("blau"); H_ = K("creme")
    for s, n in ((1, ".L"), (-1, ".R")): A(tube("be", [(s * .15, 0, .44), (s * .19, 0, .24), (s * .19, 0, .12)], [.13, .125, .10], F_("tuerkis"), 18), "leg" + n); sh = sphere("sh", (s * .21, -.14, .075), (.155, .32, .12), R_, 26, 16); [setattr(v.co, "z", max(v.co.z, 0.)) for v in sh.data.vertices]; A(sh, "leg" + n); A(sphere("sk", (s * .21, -.36, .10), (.125, .11, .105), K("gelb"), 18, 12), "leg" + n); A(torus("ro", (s * .19, 0, .17), .105, .035, W("weiss"), 20, 8), "leg" + n)
    bd = streif([(.05, .32), (.30, .36), (.415, .55), (.395, .80), (.27, 1.02), (.12, 1.10), (0, 1.11)], 8, [G_, F_("creme"), B_, F_("creme")], 5, dick=.02); A(bd, "body"); [A(sphere("bo", (0, -.43 + .11 * i * i * .35, .56 + .19 * i), .07, W(c), 18, 12), "body") for i, c in enumerate(("rot", "tuerkis", "rot"))]
    v, fa = [], []; n = 110
    for i in range(n): a = math.tau * i / n; q = S(a * 13); v += [(C(a) * .13, S(a) * .13, 1.09), (C(a) * .25, S(a) * .25, 1.115 + .03 * q), (C(a) * .34, S(a) * .34, 1.10 + .055 * q)]
    for i in range(n): j = (i + 1) % n; fa += [[i * 3 + d, i * 3 + d + 1, j * 3 + d + 1, j * 3 + d] for d in (0, 1)]
    kr = obj("kr", v, fa, W("weiss")); mod(kr, "SOLIDIFY", thickness=.016); A(kr, "body")
    for s, n in ((1, ".L"), (-1, ".R")): A(tube("ar", [(s * .27, 0, .98), (s * .42, 0, .84), (s * .49, -.03, .68)], [.10, .115, .10], F_("tuerkis" if s > 0 else "rot"), 18), "arm" + n); A(torus("mr", (s * .495, -.035, .66), .095, .032, W("weiss"), 20, 8), "arm" + n); handschuh(f, (s * .50, -.04, .53), "arm" + n, s, None, 1.1)
    c, r = (0, 0, 1.42), (.32, .29, .30); A(sphere("kf", c, r, H_, 40, 26), "head"); F = auge_flaeche(c, r)
    for s in (-1, 1): [A(sphere("hb", (s * (.31 + dx), .03, 1.46 + dz), q, W("orange"), 18, 12), "head") for dx, dz, q in ((0, 0, .15), (.08, .10, .11), (.06, -.10, .11), (-.03, .13, .10))]; A(sphere("af", (s * .12, F(.12, 1.51) + .006, 1.515), (.075, .02, .115), K("tuerkis"), 20, 12), "head"); A(sphere("bk", (s * .20, F(.20, 1.35) + .004, 1.35), (.05, .018, .05), K("rot"), 14, 8), "head"); A(tube("br", [(s * .07, F(.07, 1.64) - .004, 1.645), (s * .12, F(.12, 1.67) - .008, 1.67), (s * .17, F(.17, 1.64) - .002, 1.64)], .014, K("schwarz"), 8), "brow")
    A(sphere("mw", (0, F(0, 1.31) + .010, 1.31), (.15, .03, .075), K("weiss"), 24, 12), "head"); A(tube("mu", [(.024 * i, F(.024 * i, 1.295) - .022, 1.275 + .0020 * i * i) for i in range(-5, 6)], .019, K("rot"), 8), "mouth"); A(sphere("na", (0, F(0, 1.41) - .055, 1.41), .082, K("rot"), 24, 16), "head"); augen(f, lambda x, z: F(x, z) - .014, .12, 1.505, (.036, .016, .052))
    hu = [lathe("hu", [(.05, 1.70), (.15, 1.70), (.155, 1.71), (.105, 1.725), (.095, 1.85), (0, 1.86)], K("violett"), 26), lathe("hb", [(.106, 1.73), (.110, 1.735), (.106, 1.775), (.10, 1.78)], K("gelb"), 26), tube("bl", [(.06, -.06, 1.84), (.07, -.08, 2.0)], .010, K("gruen"), 6)] + [sphere("bt", (.07 + C(a) * .045, -.08 + S(a) * .02, 2.02 + S(a) * .045), .030, K("weiss"), 10, 8) for a in np.linspace(0, math.tau, 6, False)] + [sphere("bm", (.07, -.10, 2.02), .024, K("gelb"), 10, 8)]
    for q in hu: q.data.transform(Matrix.Translation((.08, 0, .0)) @ Matrix.Translation((0, 0, 1.7)) @ Matrix.Rotation(.22, 4, "Y") @ Matrix.Translation((0, 0, -1.7))); A(q, "head")
    f.fertig("volk7", knochen((.40, 1.0), 1.12, (.27, .99), .55, (.17, .44), (.12, -.27, 1.505), (-.29, 1.28), 1.645), leute(1.25))
def volk8():
    """Frau Flicken: Stoffpuppe mit Knopfaugen und Wollhaar"""
    f = Figur(); A = f.add; H_, KL = F_("creme"), F_("violett"); ST = mat("t_thread", (.9, .84, .7), 0, .9)
    for s, n in ((1, ".L"), (-1, ".R")):
        for k in range(5): z0, z1 = .56 - .10 * k, .46 - .10 * k; A(tube("st", [(s * .13, 0, z0), (s * .13, 0, z1)], [.072 - .003 * k, .069 - .003 * k], W("rot" if k % 2 == 0 else "weiss"), 16, False), "leg" + n)
        A(sphere("sh", (s * .13, -.05, .06), (.085, .16, .08), K("schwarz"), 18, 12), "leg" + n); A(tube("ar", [(s * .23, 0, 1.03), (s * .36, 0, .88), (s * .42, -.03, .72)], [.075, .085, .07], KL, 16), "arm" + n); A(sphere("ha", (s * .44, -.04, .62), (.075, .065, .095), H_, 16, 12), "arm" + n)
    A(streif([(.41, .36), (.36, .50), (.26, .72), (.20, .88), (.24, 1.0), (.15, 1.12), (0, 1.13)], 1, [KL], 5, lambda a, r, z, u: (r * (1 + .035 * S(a * 11) * (r > .25)), z), dick=.02), "body"); A(lathe("un", [(0, .52), (.32, .50), (.38, .40)], W("weiss"), 40), "body")
    sc = streif([(.418, .37), (.375, .49), (.285, .70), (.232, .84)], 1, [F_("weiss")], 5, lambda a, r, z, u: (r * (1 + .035 * S(a * 11) * (r > .25)), z), a0=PI * 1.5 - .75, a1=PI * 1.5 + .75, dick=.014); A(sc, "body"); A(torus("bd", (0, 0, .865), .215, .026, F_("weiss"), 32, 8), "body"); A(box("ta", (.10, -.36, .60), (.15, .03, .13), F_("gelb"), .015, 2, Euler((-.28, 0, .25))), "body"); A(box("fl", (-.13, -.345, .57), (.11, .02, .11), F_("tuerkis"), .01, 1, Euler((-.28, .1, -.3))), "body")
    A(torus("kg", (0, 0, 1.09), .14, .045, W("weiss"), 28, 10), "body"); c, r = (0, 0, 1.40), (.29, .255, .285); A(sphere("kf", c, r, H_, 40, 26), "head"); F = auge_flaeche(c, r); HM = W("rot")
    for i in range(26): a = math.radians(-20 + i * 220 / 25); q = [Vector((0, .02, 1.70)), Vector((C(a) * .20, S(a) * .19 + .02, 1.64)), Vector((C(a) * .295, S(a) * .27 + .02, 1.48)), Vector((C(a) * .30, S(a) * .28 + .02, 1.34 if S(a) > .1 else 1.44))]; A(tube("hr", q, [.03, .036, .036, .022], HM, 8), "head")
    for i in range(7): x = -.18 + i * .06; A(tube("po", [(x * .4, -.07, 1.695), (x, F(x, 1.60) - .012, 1.61), (x * 1.08, F(x * 1.08, 1.555) - .014, 1.555 + .3 * x * x)], [.028, .030, .014], HM, 8), "head")
    for s in (-1, 1): [A(torus("zo", (s * (.36 + .02 * k), .03, 1.36 - .085 * k), .035, .035, HM, 16, 8), "head") for k in range(4)]; A(torus("zs", (s * .435, .03, 1.03), .030, .018, K("gelb"), 14, 6), "head"); A(sphere("bk", (s * .17, F(.17, 1.335) + .004, 1.335), (.045, .012, .040), W("pink"), 14, 8), "head"); A(tube("br", [(s * .06, F(.06, 1.515) - .003, 1.515), (s * .11, F(.11, 1.53) - .004, 1.53), (s * .16, F(.16, 1.51) - .001, 1.51)], .008, K("schwarz"), 6), "brow")
    for s, n, c_ in ((1, "eye.L", "blau"), (-1, "eye.R", "schwarz")):
        x, z = s * .105, 1.435; y = F(x, z); k = lathe("kn", [(0, 0), (.050, 0), (.054, .008), (.048, .018), (.036, .012), (0, .012)], K(c_), 24); k.data.transform(Matrix.Translation((x, y + .004, z)) @ Euler((PI / 2, 0, s * .35)).to_matrix().to_4x4()); A(k, n); [A(tube("fd", [(x - .014, y - .014, z + q * .014), (x + .014, y - .014, z - q * .014)], .005, ST, 5), n) for q in (-1, 1)]
    A(tube("mu", [(.018 * i, F(.018 * i, 1.28) - .002, 1.262 + .0016 * i * i) for i in range(-5, 6)], .010, K("rot"), 6), "mouth"); [A(tube("ms", [(.036 * i, F(.036 * i, 1.28) - .008, 1.250 + .0064 * i * i), (.036 * i, F(.036 * i, 1.28) - .008, 1.278 + .0064 * i * i)], .005, K("schwarz"), 5), "mouth") for i in (-2, -1, 0, 1, 2)]; A(sphere("na", (0, F(0, 1.365) - .008, 1.365), (.026, .018, .022), K("rot"), 12, 8), "head")
    A(torus("ab", (.435, -.038, .69), .068, .014, K("schwarz"), 20, 6), "arm.L"); A(sphere("nk", (.50, -.05, .70), (.055, .055, .055), W("rot"), 16, 10), "arm.L"); [A(tube("na", [(.52, -.05 + d * .02, .72), (.575, -.05 + d * .045, .77)], .004, EM("tin"), 5), "arm.L") for d in (-1, 0, 1)]
    f.fertig("volk8", knochen((.62, 1.05), 1.12, (.23, 1.03), .62, (.13, .56), (.105, -.24, 1.435), (-.25, 1.265), 1.515), leute(1.15))

# ================================================================ Gegner
def kegler():
    """Kegel mit Schuhen: rennt los und wirft sich auf den Bauch"""
    f = Figur(); A = f.add; pr = [(0, .16), (.18, .16), (.215, .19), (.30, .40), (.33, .60), (.28, .84), (.185, 1.02), (.165, 1.10), (.20, 1.22), (.215, 1.32), (.18, 1.44), (.09, 1.51), (0, 1.52)]; rz = lambda z: np.interp(z, [p[1] for p in pr], [p[0] for p in pr])
    A(lathe("k", pr, K("creme"), 40), "body"); [A(lathe("r", [(rz(z) + .008, z) for z in np.linspace(a, b, 4)], K("rot"), 40), "body") for a, b in ((.93, .985), (1.02, 1.075))]; Fy = lambda x, z: -math.sqrt(max(.001, rz(z) ** 2 - x * x))
    for s, n in ((1, ".L"), (-1, ".R")):
        A(tube("be", [(s * .11, 0, .22), (s * .13, 0, .08)], .040, K("rot"), 10), "leg" + n); sh = sphere("sh", (s * .14, -.07, .05), (.10, .18, .085), K("blau"), 20, 12); [setattr(v.co, "z", max(v.co.z, 0.)) for v in sh.data.vertices]; A(sh, "leg" + n)
        A(sphere("ew", (s * .092, Fy(s * .092, 1.28) + .012, 1.28), (.072, .045, .085), K("weiss"), 20, 14), "body"); A(sphere("ey", (s * .080, Fy(s * .08, 1.28) - .030, 1.27), (.032, .016, .042), K("schwarz"), 14, 10), "auge"); br = box("br", (s * .095, Fy(s * .095, 1.38) - .022, 1.375), (.15, .04, .035), K("schwarz"), .012, 2); br.data.transform(Matrix.Translation((s * .095, 0, 1.375)) @ Matrix.Rotation(s * -.38, 4, "Y") @ Matrix.Translation((-s * .095, 0, -1.375))); A(br, "braue")
    A(tube("mu", [(.022 * i, Fy(.022 * i, 1.155) - .012, 1.150 - .0013 * i * i) for i in range(-4, 5)], .014, K("schwarz"), 8), "body")
    B_ = {"root": ((0, 0, 0), (0, 0, .15), None), "body": ((0, 0, .18), (0, 0, .9), "root"), "auge": ((0, -.2, 1.27), (0, -.2, 1.37), "body"), "braue": ((0, -.2, 1.375), (0, -.2, 1.45), "body")}; [B_.update({"leg" + n: ((s * .11, 0, .22), (s * .13, 0, .05), "root")}) for s, n in ((1, ".L"), (-1, ".R"))]
    w = lambda t, n, k: {"root": {"l": (0, 0, .05 * abs(S(T_(t))))}, "body": {"r": (n, k * S(T_(t)), 0)}, "leg.L": {"r": (40 * S(T_(t)), 0, 0)}, "leg.R": {"r": (-40 * S(T_(t)), 0, 0)}}
    lie = lambda t: {"root": {"l": (0, .12, .16)}, "body": {"r": (86, 0, 0), "l": (0, 0, .06)}, "leg.L": {"r": (70 + 20 * S(T_(t)), 0, 0)}, "leg.R": {"r": (70 - 20 * S(T_(t)), 0, 0)}, "braue": {"l": (0, 0, .02)}}
    f.fertig("kegler", B_, [("idle-loop", 2., lambda t: {"body": {"r": (0, 5 * S(T_(t)), 0)}, "auge": {"l": (.03 * S(T_(t)), 0, 0)}}), ("walk-loop", .7, lambda t: w(t, 2, 11)), ("chase-loop", .34, lambda t: w(t, 14, 8)), ("alert", .5, lambda t: {"root": {"l": (0, 0, .34 * S(PI * t))}, "body": {"r": (-14 * S(PI * t), 0, 0), "s": (1 - .1 * S(PI * t), 1 - .1 * S(PI * t), 1 + .14 * S(PI * t))}, "braue": {"l": (0, 0, .05 * S(PI * t))}}),
        ("sprung", .4, lambda t: blend({"body": {"r": (-18, 0, 0)}}, lie(t), ease(max(0, t * 1.6 - .5)))), ("rutsch-loop", .3, lie), ("dizzy-loop", 1.0, lambda t: {"body": {"r": (13 * S(T_(t)), 15 * C(T_(t)), 0)}, "auge": {"l": (.025 * C(T_(t) * 2), 0, .025 * S(T_(t) * 2))}, "braue": {"l": (0, 0, .03)}}), ("squash", .4, lambda t: {"body": {"r": (-88 * ease(t * 2.2), 0, 30 * t), "l": (0, .1 * t, .12 * S(PI * min(1, t * 2)))}, "leg.L": {"r": (-60 * ease(t * 2), 0, 0)}, "leg.R": {"r": (-80 * ease(t * 2), 0, 0)}})])
def boxkiste():
    """Kiste mit Boxhandschuh: Deckel auf, Faust raus"""
    f = Figur(); A = f.add; b = 1.0
    A(box("ki", (0, 0, .56), (b, b, .92), K("blau"), .04, 2), "body"); [A(box("ek", (s * .47, q * .47, .56), (.13, .13, .98), K("gelb"), .03, 2), "body") for s in (-1, 1) for q in (-1, 1)]; [A(box("le", (0, q * .49, z), (.9, .07, .11), K("gelb"), .02), "body") for q in (-1, 1) for z in (.14, .97)]; [A(box("le", (q * .49, 0, z), (.07, .9, .11), K("gelb"), .02), "body") for q in (-1, 1) for z in (.14, .97)]
    for k in range(1, 4): q = stern(.24, .10, 0, .02, K("rot")); q.data.transform(Matrix.Rotation(k * PI / 2, 4, "Z") @ Matrix.Translation((0, -.505, .56)) @ Matrix.Rotation(PI / 2, 4, "X")); A(q, "body")
    for s in (-1, 1): A(sphere("ew", (s * .19, -.49, .64), (.13, .06, .15), K("weiss"), 20, 14), "body"); A(sphere("ey", (s * .165, -.545, .63), (.05, .022, .065), K("schwarz"), 14, 10), "auge"); br = box("br", (s * .19, -.55, .80), (.28, .06, .06), K("schwarz"), .02, 2); br.data.transform(Matrix.Translation((s * .19, 0, .80)) @ Matrix.Rotation(-s * .32, 4, "Y") @ Matrix.Translation((-s * .19, 0, -.80))); A(br, "braue")
    A(box("mu", (0, -.50, .36), (.42, .05, .11), K("schwarz"), .03, 2), "body"); [A(box("za", (x, -.52, .385), (.075, .04, .06), K("weiss"), .01), "body") for x in (-.13, 0, .13)]; [A(torus("ra", (s * .42, q * .30, .085), .06, .035, EM("iron"), 16, 8, Euler((0, PI / 2, 0))), "root") for s in (-1, 1) for q in (-1, 1)]
    A(box("de", (0, 0, 1.055), (1.06, 1.06, .09), K("rot"), .03, 2), "lid"); A(sphere("dk", (0, 0, 1.12), (.09, .09, .06), GOLD(), 16, 10), "lid")
    # Feder und Handschuh liegen in Ruhe zusammengedrueckt in der Kiste und fahren nach vorn oben heraus
    n = 120; fe = tube("fe", [(C(q * .42) * .15, S(q * .42) * .15, .30 + .42 * q / n) for q in range(n + 1)], .022, EM("tin"), 6); weight(fe, lambda c: {"f1": 1 - min(1, max(0, (c.z - .30) / .42)), "faust": min(1, max(0, (c.z - .30) / .42))}); f.P.append(fe)
    H_ = K("rot"); A(lathe("mn", [(0, .66), (.17, .66), (.19, .69), (.19, .78), (.16, .80)], K("weiss"), 26), "faust"); A(sphere("h1", (0, .0, .90), (.24, .22, .20), H_, 30, 20), "faust"); A(sphere("h2", (0, -.10, .92), (.22, .15, .15), H_, 24, 16), "faust"); A(sphere("h3", (.20, -.04, .82), (.09, .10, .13), H_, 18, 12), "faust")
    B_ = {"root": ((0, 0, 0), (0, 0, .15), None), "body": ((0, 0, .1), (0, 0, .6), "root"), "lid": ((0, .53, 1.03), (0, -.4, 1.03), "body"), "f1": ((0, 0, .30), (0, 0, .5), "body"), "faust": ((0, 0, .72), (0, 0, .95), "f1"), "auge": ((0, -.55, .63), (0, -.55, .73), "body"), "braue": ((0, -.55, .8), (0, -.55, .9), "body")}
    def aus(k, zit=0.): return {"lid": {"r": (min(1, k * 4) * 118, 0, 0)}, "f1": {"l": (0, 0, .45 * min(1, k * 2)), "r": (84 * min(1, k * 1.5) + zit, 0, zit)}, "faust": {"l": (0, 0, 2.55 * k), "s": (1 + .55 * k,) * 3}, "body": {"r": (-7 * k, 0, 0)}, "braue": {"l": (0, 0, -.03 * k)}}
    def hieb(t): k = 0 if t < .30 else e_over(min(1, (t - .30) / .14)) if t < .62 else 1 - ease((t - .62) / .38); p = aus(max(0, k)); d = S(PI * min(1, t / .30)) if t < .30 else 0; p["body"] = {"s": (1 + .10 * d, 1 + .10 * d, 1 - .20 * d), "r": (-9 * max(0, k), 0, 0)}; return p
    def lose(t): return {"lid": {"r": (112 + 6 * S(T_(t)), 0, 0)}, "f1": {"l": (0, 0, .42), "r": (52, 24 * S(T_(t)), 0)}, "faust": {"l": (0, 0, .95 + .10 * S(T_(t) * 2)), "r": (30, 20 * S(T_(t) + 1), 0)}, "braue": {"l": (0, 0, .04)}, "auge": {"l": (.04 * C(T_(t) * 2), 0, .03 * S(T_(t) * 2))}}
    f.fertig("boxkiste", B_, [("idle-loop", 2.2, lambda t: {"lid": {"r": (9 * max(0, S(T_(t))), 0, 0)}, "auge": {"l": (.05 * S(T_(t)), 0, 0)}}), ("walk-loop", .5, lambda t: {"root": {"l": (0, 0, .10 * abs(S(PI * t * 2)))}, "body": {"r": (0, 4 * S(T_(t)), 0)}, "lid": {"r": (14 * abs(S(PI * t * 2)), 0, 0)}}), ("chase-loop", .36, lambda t: {"root": {"l": (0, 0, .14 * abs(S(PI * t * 2)))}, "body": {"r": (5, 6 * S(T_(t)), 0)}, "lid": {"r": (24 * abs(S(PI * t * 2)), 0, 0)}}), ("alert", .5, lambda t: {"root": {"l": (0, 0, .30 * S(PI * t))}, "lid": {"r": (50 * S(PI * t), 0, 0)}, "braue": {"l": (0, 0, .06 * S(PI * t))}}), ("hieb", .85, hieb), ("lose-loop", 1.1, lose), ("dizzy-loop", 1.1, lose), ("squash", .4, lambda t: {"body": {"s": (1 + .35 * ease(t * 4), 1 + .35 * ease(t * 4), 1 - .7 * ease(t * 4))}, "lid": {"r": (40 * S(PI * t), 0, 0)}, "faust": {"l": (0, 0, -.2)}})])
def beckenaffe():
    """Aufziehaffe mit Becken: jeder Schlag schickt eine Schallwelle ueber den Boden"""
    f = Figur(); A = f.add; FE, HE = W("orange") if False else mat("m_stoff", (.33, .17, .08), 0, .95), F_("creme"); FE = mat("w_braun", (.17, .075, .035), 0, .95); G_ = GOLD()
    A(sphere("bd", (0, 0, .50), (.29, .25, .31), K("rot"), 36, 24), "body"); [A(sphere("kn", (0, -.262 + .02 * abs(i), .52 + .13 * i), .028, G_, 12, 8), "body") for i in (-1, 0, 1)]; A(torus("kr", (0, 0, .77), .15, .035, G_, 28, 8), "body")
    for s, n in ((1, ".L"), (-1, ".R")):
        A(tube("be", [(s * .15, -.02, .32), (s * .19, -.10, .20), (s * .19, -.10, .09)], [.095, .085, .065], F_("blau"), 16), "leg" + n); A(sphere("fu", (s * .19, -.17, .05), (.085, .15, .06), FE, 18, 12), "leg" + n); A(tube("ar", [(s * .25, -.02, .68), (s * .38, -.13, .63), (s * .40, -.32, .66)], [.08, .075, .055], FE, 14), "arm" + n)
        be = lathe("cy", [(0, .05), (.05, .05), (.07, .025), (.24, .0), (.25, -.006), (.24, -.012), (0, .02)], MESS(), 36); be.data.transform(Matrix.Translation((s * .36, -.42, .66)) @ Euler((0, s * PI / 2, 0)).to_matrix().to_4x4()); A(be, "arm" + n); A(sphere("ha", (s * .41, -.40, .66), (.06, .07, .07), FE, 14, 10), "arm" + n)
    c, r = (0, -.01, 1.03), (.26, .24, .25); A(sphere("kf", c, r, FE, 36, 24), "head"); F = auge_flaeche(c, r); A(sphere("ge", (0, -.13, 1.06), (.195, .14, .165), HE, 28, 18), "head"); A(sphere("sn", (0, -.21, .935), (.155, .12, .105), HE, 26, 16), "head")
    for s in (-1, 1): A(sphere("oh", (s * .27, .0, 1.05), (.055, .085, .095), FE, 18, 12), "head"); A(sphere("oi", (s * .295, -.02, 1.05), (.03, .055, .062), HE, 14, 10), "head"); A(sphere("ew", (s * .08, -.265, 1.10), (.058, .032, .066), K("weiss"), 18, 12), "head"); A(sphere("ey", (s * .076, -.294, 1.10), (.022, .012, .030), K("schwarz"), 12, 8), "auge"); A(tube("br", [(s * .02, -.275, 1.185), (s * .08, -.272, 1.195), (s * .14, -.235, 1.19)], .018, FE, 8), "braue"); A(sphere("nl", (s * .025, -.325, .965), (.012, .01, .010), K("schwarz"), 8, 6), "head")
    A(box("mu", (0, -.315, .895), (.17, .03, .035), K("weiss"), .012, 2), "head"); A(box("ki", (0, -.29, .865), (.18, .08, .04), HE, .018, 2), "kiefer")
    A(lathe("fz", [(.11, 1.25), (.135, 1.255), (.115, 1.40), (0, 1.41)], K("rot"), 26), "head"); A(lathe("fb", [(.130, 1.275), (.136, 1.28), (.132, 1.31), (.126, 1.31)], G_, 26), "head"); A(tube("qu", [(0, 0, 1.41), (.08, -.03, 1.43), (.14, -.03, 1.34)], [.012, .012, .03], W("gelb"), 8), "head")
    A(tube("ax", [(0, .24, .50), (0, .42, .50)], .022, EM("tin"), 8), "key"); [A(torus("kw", (s * .075, .43, .50), .06, .018, EM("tin"), 20, 8, Euler((PI / 2, 0, 0))), "key") for s in (-1, 1)]
    B_ = {"root": ((0, 0, 0), (0, 0, .15), None), "body": ((0, 0, .24), (0, 0, .7), "root"), "head": ((0, 0, .80), (0, 0, 1.2), "body"), "kiefer": ((0, -.2, .87), (0, -.3, .87), "head"), "auge": ((0, -.29, 1.10), (0, -.29, 1.2), "head"), "braue": ((0, -.27, 1.19), (0, -.27, 1.27), "head"), "key": ((0, .24, .5), (0, .45, .5), "body")}; [B_.update({"arm" + n: ((s * .25, -.02, .68), (s * .40, -.3, .66), "body"), "leg" + n: ((s * .15, 0, .30), (s * .19, -.1, .08), "root")}) for s, n in ((1, ".L"), (-1, ".R"))]
    arm = lambda a, u=0.: {"arm.L": {"r": (u, 0, a)}, "arm.R": {"r": (u, 0, -a)}}; auf = 26; zu = -52
    def w(t, n): return {"root": {"l": (0, 0, .05 * abs(S(T_(t))))}, "body": {"r": (n, 9 * S(T_(t)), 0)}, "head": {"r": (0, -7 * S(T_(t)), 0)}, "leg.L": {"r": (34 * S(T_(t)), 0, 0)}, "leg.R": {"r": (-34 * S(T_(t)), 0, 0)}, "key": (0, 360 * t, 0), **arm(6 + 6 * S(T_(t)))}
    def kl(t): k = ease(t / .45) if t < .45 else 1 - e_in(min(1, (t - .45) / .10)); a = 6 + (auf - 6) * k if t < .45 else zu + (auf - zu) * k; a = a if t < .56 else zu + (6 - zu) * ease((t - .62) / .38); h = S(PI * min(1, max(0, t - .1) / .45)); return {"root": {"l": (0, 0, .16 * h)}, "body": {"r": (-12 * k, 0, 0), "s": (1 + .08 * (.5 < t < .66), 1, 1 - .10 * (.5 < t < .66))}, "head": {"r": (-14 * k, 0, 0)}, "kiefer": {"l": (0, 0, -.05 * (t > .45) * (1 - t) * 2)}, "braue": {"l": (0, 0, .03 * k)}, "key": (0, 720 * t, 0), **arm(a, -18 * k)}
    f.fertig("beckenaffe", B_, [("idle-loop", 1.8, lambda t: {"head": {"r": (0, 5 * S(T_(t)), 9 * S(T_(t) + 1))}, "body": {"s": (1, 1, 1 + .015 * S(T_(t)))}, "key": (0, 180 * t, 0), **arm(4 * S(T_(t)))}), ("walk-loop", .7, lambda t: w(t, 0)), ("chase-loop", .4, lambda t: w(t, 8)), ("alert", .5, lambda t: {"root": {"l": (0, 0, .26 * S(PI * t))}, "head": {"r": (-14 * S(PI * t), 0, 0)}, "braue": {"l": (0, 0, .04 * S(PI * t))}, "kiefer": {"l": (0, 0, -.05 * S(PI * t))}, **arm(auf * S(PI * t))}), ("klatsch", .8, kl), ("dizzy-loop", 1.1, lambda t: {"body": {"r": (8 * S(T_(t)), 10 * C(T_(t)), 0)}, "head": {"r": (12 * C(T_(t)), 14 * S(T_(t)), 0)}, "auge": {"l": (.02 * C(T_(t) * 2), 0, .02 * S(T_(t) * 2))}, "kiefer": {"l": (0, 0, -.03)}, **arm(26, 40)}), ("squash", .4, lambda t: {"body": {"s": (1 + .3 * ease(t * 5), 1 + .3 * ease(t * 5), 1 - .6 * ease(t * 5))}, "head": {"l": (0, 0, -.28 * ease(t * 5)), "s": (1 + .2 * ease(t * 5), 1, 1 - .4 * ease(t * 5))}, **arm(30, 60 * ease(t * 4))})])
def ballonhund():
    """Ballontier: federt hoch, wenn man draufspringt, und saust pfeifend davon, wenn man es trifft"""
    f = Figur(); A = f.add; m = mat("p_pink", CC["pink"], 0, .1); Q = lambda a, b, r, w, k=1.: A(tube("b", [Vector(a).lerp(Vector(b), i / 8) for i in range(9)], [r * max(.12, (1 - abs(i / 4 - 1) ** 3.2)) ** .5 * k for i in range(9)], m, 20), w); KN = lambda p, w, r=.035: A(sphere("k", p, r, m, 12, 8), w)
    Q((0, .36, .62), (0, -.30, .62), .21, "body"); KN((0, -.31, .62), "body"); KN((0, .37, .62), "body")
    for s, n in ((1, ".L"), (-1, ".R")): Q((s * .04, -.32, .60), (s * .15, -.36, .06), .115, "vorn" + n); Q((s * .04, .38, .60), (s * .15, .42, .06), .115, "hint" + n); Q((s * .03, -.42, 1.02), (s * .13, -.32, 1.34), .095, "ohr" + n)
    Q((0, -.33, .62), (0, -.42, 1.02), .13, "head"); Q((0, -.42, 1.02), (0, -.86, .96), .135, "head"); A(sphere("na", (0, -.865, .965), .055, K("schwarz"), 16, 10), "head"); Q((0, .39, .64), (0, .55, 1.02), .085, "tail"); A(sphere("tz", (0, .56, 1.05), .055, m, 14, 10), "tail")
    for s in (-1, 1): A(sphere("ey", (s * .075, -.60, 1.115), (.030, .035, .042), K("schwarz"), 14, 10), "head"); A(sphere("eg", (s * .085, -.622, 1.135), .010, K("weiss"), 8, 6), "head")
    B_ = {"root": ((0, 0, 0), (0, 0, .15), None), "body": ((0, 0, .45), (0, 0, .7), "root"), "head": ((0, -.32, .62), (0, -.42, 1.0), "body"), "tail": ((0, .38, .64), (0, .55, 1.0), "body")}
    for s, n in ((1, ".L"), (-1, ".R")): B_.update({"vorn" + n: ((s * .04, -.32, .60), (s * .15, -.36, .1), "body"), "hint" + n: ((s * .04, .38, .60), (s * .15, .42, .1), "body"), "ohr" + n: ((s * .03, -.42, 1.02), (s * .13, -.32, 1.3), "head")})
    def g(t, k, h, nd=0): a = S(T_(t)); return {"root": {"l": (0, 0, h * abs(S(PI * t * 2)))}, "body": {"r": (nd + 5 * S(T_(t) * 2), 0, 3 * a), "s": (1 + .05 * C(T_(t) * 2), 1, 1 - .06 * C(T_(t) * 2))}, "vorn.L": {"r": (k * a, 0, 0)}, "vorn.R": {"r": (-k * a, 0, 0)}, "hint.L": {"r": (-k * a, 0, 0)}, "hint.R": {"r": (k * a, 0, 0)}, "head": {"r": (6 * S(T_(t) * 2 + 1), 0, 0)}, "ohr.L": {"r": (14 * S(T_(t) * 2), 8 * a, 0)}, "ohr.R": {"r": (14 * S(T_(t) * 2), 8 * a, 0)}, "tail": {"r": (0, 24 * S(T_(t) * 2), 0)}}
    f.fertig("ballonhund", B_, [("idle-loop", 1.6, lambda t: {"body": {"s": (1 + .03 * S(T_(t)), 1, 1 - .03 * S(T_(t)))}, "tail": {"r": (0, 26 * S(T_(t) * 3), 0)}, "head": {"r": (5 * S(T_(t)), 0, 12 * S(T_(t)))}, "ohr.L": {"r": (8 * S(T_(t)), 0, 0)}, "ohr.R": {"r": (8 * S(T_(t) + .8), 0, 0)}}), ("walk-loop", .7, lambda t: g(t, 26, .06)), ("chase-loop", .4, lambda t: g(t, 42, .20, 6)), ("alert", .5, lambda t: {"root": {"l": (0, 0, .28 * S(PI * t))}, "head": {"r": (-22 * S(PI * t), 0, 0)}, "ohr.L": {"s": (1, 1, 1 + .4 * S(PI * t))}, "ohr.R": {"s": (1, 1, 1 + .4 * S(PI * t))}}), ("dizzy-loop", .5, lambda t: g(t, 60, .05, 20 * S(T_(t)))), ("feder", .45, lambda t: {"body": {"s": (1 + .5 * (1 - t) * C(t * 14), 1 + .3 * (1 - t) * C(t * 14), 1 - .55 * (1 - t) * C(t * 14))}, "head": {"r": (24 * (1 - t) * C(t * 14), 0, 0)}}), ("squash", .4, lambda t: {"body": {"s": (1 + .45 * S(PI * t), 1 + .45 * S(PI * t), 1 + .45 * S(PI * t))}, "ohr.L": {"s": (1.3, 1.3, 1.5)}, "ohr.R": {"s": (1.3, 1.3, 1.5)}})])

# ================================================================ Kasimir, der Springteufel
def kasimir(nur_kiste=False):
    f = Figur(); A = f.add; b = 1.12
    A(box("ki", (0, 0, .56), (b, b, 1.02), K("violett"), .03, 2), "box"); [A(box("ek", (s * .52, q * .52, .56), (.14, .14, 1.10), GOLD(), .03, 2), "box") for s in (-1, 1) for q in (-1, 1)]; [A(box("le", (0, q * .545, z), (1.0, .07, .10), GOLD(), .02), "box") for q in (-1, 1) for z in (.08, 1.03)]; [A(box("le", (q * .545, 0, z), (.07, 1.0, .10), GOLD(), .02), "box") for q in (-1, 1) for z in (.08, 1.03)]
    for k in range(4):                                                                # Rauten wie auf einem Harlekinkostuem, in der Mitte ein Fragezeichen
        m = Matrix.Rotation(k * PI / 2, 4, "Z") @ Matrix.Translation((0, -.565, .56)) @ Matrix.Rotation(PI / 2, 4, "X")
        for x, z, c in ((-.24, .22, "rot"), (.24, .22, "gelb"), (-.24, -.22, "gelb"), (.24, -.22, "rot")): q = flach([(x + u, z + w) for u, w in karo(.20)], 0, .014, K(c)); q.data.transform(m); A(q, "box")
        q = schrift("?", .52, K("weiss"), .02, .0, "Sancreek"); q.data.transform(m @ Matrix.Rotation(-PI / 2, 4, "X")); A(q, "box")
    [A(sphere("fu", (s * .46, q * .46, .03), (.10, .10, .07), K("schwarz"), 14, 8), "box") for s in (-1, 1) for q in (-1, 1)]
    A(box("de", (0, 0, 1.125), (b + .04, b + .04, .09), K("rot"), .03, 2), "lid"); q = stern(.40, .17, 1.17, .02, K("gelb")); A(q, "lid"); A(torus("ri", (0, -.60, 1.12), .07, .018, GOLD(), 18, 6), "lid")
    ku = [lathe("n", [(0, 0), (.13, 0), (.13, .08), (.07, .12), (0, .12)], GOLD(), 20), tube("a", [(0, 0, .1), (0, 0, .26), (.0, -.30, .26), (0, -.30, .46)], .045, EM("tin"), 10), sphere("g", (0, -.30, .50), (.085, .085, .11), K("rot"), 18, 12)]; [k.data.transform(Matrix.Translation((.56, 0, .60)) @ Matrix.Rotation(PI / 2, 4, "Y")) for k in ku]
    if nur_kiste: o = join(f.P, "kiste"); bake_ao(o, ground=0., dist=.5); wear(o); ku = join(ku, "kurbel"); bake_ao(ku); wear(ku); ku.data.transform(Matrix.Translation((-.56, 0, -.60))); ku.location = (.56, 0, .60); export("kasimir_kiste", [o, ku]); return
    [A(k, "kurbel") for k in ku]
    # Faltenbalg: zusammengeschoben in der Kiste, zieht sich lang
    z0, z1 = .20, 1.02; n = 72; pr = [(.30 + .075 * abs(((i / 6) % 1) * 2 - 1) * 1.0, z0 + (z1 - z0) * i / n) for i in range(n + 1)]
    ba = lathe("ba", pr, F_("gelb"), 30); weight(ba, lambda c: (lambda u: {("f1", "f2", "f3", "rumpf")[min(3, int(u))]: 1 - (u - int(u)) if u < 3 else 1., **({("f1", "f2", "f3", "rumpf")[int(u) + 1]: u - int(u)} if u < 3 else {})})(min(3., max(0., (c.z - z0) / (z1 - z0) * 3)))); f.P.append(ba)
    for i in range(6): z = z0 + (z1 - z0) * (i + .5) / 6; u = (z - z0) / (z1 - z0) * 3; w = ("f1", "f2", "f3", "rumpf")[min(3, round(u))]; A(torus("br", (0, 0, z), .305, .022, F_("rot"), 30, 6), w)
    RZ = 1.02; A(lathe("ru", [(0, RZ - .02), (.32, RZ), (.36, RZ + .08), (.30, RZ + .26), (.18, RZ + .38), (0, RZ + .40)], F_("rot"), 36), "rumpf"); [A(sphere("kn", (0, -.35 + .035 * i, RZ + .10 + .12 * i), .045, GOLD(), 16, 10), "rumpf") for i in range(2)]
    v, fa = [], []; n = 120
    for i in range(n): a = math.tau * i / n; q = S(a * 11); v += [(C(a) * .16, S(a) * .16, RZ + .36), (C(a) * .32, S(a) * .32, RZ + .36 + .035 * q), (C(a) * .45, S(a) * .45, RZ + .33 + .065 * q)]
    for i in range(n): j = (i + 1) % n; fa += [[i * 3 + d, i * 3 + d + 1, j * 3 + d + 1, j * 3 + d] for d in (0, 1)]
    kr = obj("kr", v, fa, W("weiss")); mod(kr, "SOLIDIFY", thickness=.02); A(kr, "rumpf")
    for s, n_ in ((1, ".L"), (-1, ".R")):
        A(sphere("sc", (s * .32, 0, RZ + .22), (.13, .13, .13), F_("rot"), 18, 12), "arm" + n_); ap = [(s * .32, 0, RZ + .22), (s * .52, -.02, RZ + .10), (s * .66, -.06, RZ - .02)]; A(tube("oa", ap, [.10, .095, .085], F_("violett" if s > 0 else "gelb"), 16), "arm" + n_); A(sphere("el", ap[-1], .095, F_("rot"), 16, 10), "unter" + n_); up = [ap[-1], (s * .72, -.22, RZ - .02), (s * .74, -.42, RZ + .04)]; A(tube("ua", up, [.085, .08, .07], F_("gelb" if s > 0 else "violett"), 16), "unter" + n_); A(torus("mr", (s * .74, -.42, RZ + .04), .085, .035, W("weiss"), 20, 8, Euler((PI / 2 - .3, 0, 0))), "hand" + n_)
        hc = Vector((s * .745, -.56, RZ + .09)); A(sphere("ha", hc, (.12, .13, .12), K("weiss"), 22, 14), "hand" + n_); [A(tube("fi", [hc + Vector(((i - 1) * .075, -.06, .02)), hc + Vector(((i - 1) * .10, -.17, .05)), hc + Vector(((i - 1) * .105, -.25, .03))], [.045, .045, .036], K("weiss"), 10), "hand" + n_) for i in range(3)]; A(tube("da", [hc + Vector((-s * .08, 0, .02)), hc + Vector((-s * .17, -.05, .06)), hc + Vector((-s * .20, -.11, .08))], [.045, .042, .034], K("weiss"), 10), "hand" + n_)
    KZ = RZ + .72; c, r = (0, -.01, KZ), (.39, .35, .37); A(sphere("kf", c, r, K("creme"), 48, 32), "head"); F = auge_flaeche(c, r)
    for s, n_ in ((1, ".L"), (-1, ".R")):
        A(sphere("ew", (s * .145, F(.145, KZ + .09) + .018, KZ + .09), (.105, .05, .13), K("weiss"), 26, 18), "head"); A(sphere("ey", (s * .125, F(.125, KZ + .08) - .030, KZ + .075), (.042, .018, .055), K("schwarz"), 16, 10), "auge"); A(tube("br", [(s * .04, F(.04, KZ + .22) - .012, KZ + .205), (s * .14, F(.14, KZ + .26) - .016, KZ + .265), (s * .26, F(.26, KZ + .25) - .010, KZ + .285)], [.020, .036, .012], K("schwarz"), 10), "braue"); A(sphere("bk", (s * .24, F(.24, KZ - .09) + .006, KZ - .09), (.065, .02, .055), K("rot"), 16, 10), "head")
        rt = stern(.06, .024, 0, .01, K("tuerkis")); rt.data.transform(Matrix.Translation((s * .145, F(.145, KZ - .06) - .012, KZ - .05)) @ Matrix.Rotation(PI / 2, 4, "X")); A(rt, "head")
    # Mund: breites Grinsen, Unterkiefer klappt
    A(sphere("mi", (0, F(0, KZ - .19) + .035, KZ - .185), (.20, .06, .085), K("schwarz"), 28, 14), "head"); A(tube("ol", [(.033 * i, F(.033 * i, KZ - .15) - .006, KZ - .155 + .0014 * i * i) for i in range(-7, 8)], .022, K("rot"), 8), "head"); [A(box("za", (x, F(x, KZ - .175) - .004, KZ - .178), (.062, .03, .05), K("weiss"), .012, 2), "head") for x in (-.105, -.035, .035, .105)]
    A(tube("ul", [(.031 * i, F(.031 * i, KZ - .23) - .010, KZ - .250 + .0021 * i * i) for i in range(-7, 8)], .026, K("rot"), 8), "kiefer"); A(sphere("kn", (0, F(0, KZ - .30) - .0, KZ - .295), (.10, .06, .055), K("creme"), 20, 12), "kiefer")
    # Narrenkappe mit drei Zipfeln und Schellen
    kp = sphere("kp", (0, .02, KZ + .10), (.415, .385, .36), F_("violett"), 48, 32); import bmesh; b_ = bmesh.new(); b_.from_mesh(kp.data); bmesh.ops.delete(b_, geom=[p for p in b_.faces if p.calc_center_median().z < KZ + .245 - .55 * max(0, p.calc_center_median().y)], context="FACES"); b_.to_mesh(kp.data); b_.free(); mod(kp, "SOLIDIFY", thickness=.02); A(kp, "head")
    for w, pts, cl in (("zipf.L", [(.18, 0, KZ + .36), (.40, 0, KZ + .60), (.66, 0, KZ + .56), (.78, 0, KZ + .34)], "rot"), ("zipf.R", [(-.18, 0, KZ + .36), (-.40, 0, KZ + .60), (-.66, 0, KZ + .56), (-.78, 0, KZ + .34)], "gelb"), ("zipf.M", [(0, .06, KZ + .40), (0, .10, KZ + .74), (.0, -.02, KZ + .98), (0, -.24, KZ + 1.02)], "tuerkis")):
        cv = [Vector(p) for p in pts]; P_ = []
        for i in range(17): u = i / 16; P_.append((1 - u) ** 3 * cv[0] + 3 * u * (1 - u) ** 2 * cv[1] + 3 * u * u * (1 - u) * cv[2] + u ** 3 * cv[3])
        A(tube("zi", P_, [.19 * (1 - .82 * i / 16) for i in range(17)], F_(cl), 18), w); A(sphere("sl", cv[3], .082, GOLD(), 20, 14), w); A(torus("sr", cv[3], .083, .012, GOLD(), 20, 6), w)
    A(torus("kr", (0, -.005, KZ + .225), .405, .045, W("gelb"), 44, 10, Euler((-.10, 0, 0))), "head")
    bn = tube('bn', [(0, F(0, KZ - .02) + .04 - i * .02, KZ - .02) for i in range(7)], .05, mat('p_rot', CC['rot'], 0, .1), 14); y0, y1 = F(0, KZ - .02) + .04, F(0, KZ - .02) - .08; weight(bn, lambda c: {'nase': min(1, max(0, (y0 - c.y) / (y0 - y1))), 'head': 1 - min(1, max(0, (y0 - c.y) / (y0 - y1)))}); f.P.append(bn)
    na = [sphere("na", (0, F(0, KZ - .02) - .075, KZ - .02), .125, K("rot"), 32, 22)]
    B_ = {"root": ((0, 0, 0), (0, 0, .15), None), "box": ((0, 0, .05), (0, 0, .5), "root"), "lid": ((0, .58, 1.08), (0, -.5, 1.08), "box"), "kurbel": ((.56, 0, .60), (.80, 0, .60), "box"), "f1": ((0, 0, z0), (0, 0, z0 + .2), "box"), "f2": ((0, 0, z0 + (z1 - z0) / 3), (0, 0, z0 + (z1 - z0) / 3 + .2), "f1"), "f3": ((0, 0, z0 + (z1 - z0) * 2 / 3), (0, 0, z0 + (z1 - z0) * 2 / 3 + .2), "f2"), "rumpf": ((0, 0, z1), (0, 0, z1 + .3), "f3"), "head": ((0, 0, RZ + .40), (0, 0, KZ + .2), "rumpf"), "kiefer": ((0, -.15, KZ - .22), (0, -.35, KZ - .24), "head"), "nase": ((0, -.34, KZ - .02), (0, -.5, KZ - .02), "head"), "auge": ((0, -.38, KZ + .08), (0, -.38, KZ + .2), "head"), "braue": ((0, -.36, KZ + .24), (0, -.36, KZ + .34), "head"), "zipf.L": ((.2, 0, KZ + .38), (.6, 0, KZ + .5), "head"), "zipf.R": ((-.2, 0, KZ + .38), (-.6, 0, KZ + .5), "head"), "zipf.M": ((0, .05, KZ + .42), (0, .05, KZ + .8), "head")}
    for s, n_ in ((1, ".L"), (-1, ".R")): B_.update({"arm" + n_: ((s * .32, 0, RZ + .22), (s * .66, -.06, RZ - .02), "rumpf"), "unter" + n_: ((s * .66, -.06, RZ - .02), (s * .74, -.42, RZ + .04), "arm" + n_), "hand" + n_: ((s * .74, -.42, RZ + .04), (s * .745, -.6, RZ + .1), "unter" + n_)})
    # --- Haltungen. h = wie weit er aus der Kiste ragt (0 = drin)
    DR = -1.02                                                                        # so tief sitzt er, wenn der Deckel zu ist
    def raus(h, nei=(0, 0, 0), deckel=None):
        q = min(1, h); d = (DR + .34) * (1 - q); s = .30 + .70 * q                     # klein zusammengefaltet, waechst beim Herausspringen
        p = {"lid": {"r": (118 * min(1, h * 5) if deckel is None else deckel, 0, 0)}, "f1": {"l": (0, 0, -.06 * (1 - q)), "r": tuple(x / 4 for x in nei)}, "rumpf": {"l": (0, 0, .30 * h if h > 0 else 0), "r": tuple(x / 4 for x in nei), "s": (1, 1, 1)}}
        for k in ("f2", "f3"): p[k] = {"l": (0, 0, .30 * h - .20 * (1 - q)), "r": tuple(x / 4 for x in nei)}
        if q < 1: p["rumpf"]["l"] = (0, 0, .30 * h + d * .72); p["rumpf"]["s"] = (.62 + .38 * q,) * 3; p["head"] = {"r": (0, 0, 0), "s": (.72 + .28 * q,) * 3}
        return p
    def mit(p, **k):
        o = dict(p)
        for n_, v_ in k.items():
            n_ = n_.replace("_L", ".L").replace("_R", ".R").replace("_M", ".M"); v_ = {"r": v_} if isinstance(v_, tuple) else v_
            if n_ in o and isinstance(o[n_], dict): z_ = dict(o[n_]); z_["r"] = tuple(a + b for a, b in zip(z_.get("r", (0, 0, 0)), v_.get("r", (0, 0, 0)))); z_["l"] = tuple(a + b for a, b in zip(z_.get("l", (0, 0, 0)), v_.get("l", (0, 0, 0)))); z_["s"] = v_.get("s", z_.get("s", (1, 1, 1))); o[n_] = z_
            else: o[n_] = v_
        return o
    def zipf(t, k=8, sp=1): return dict(zipf_L=(0, k * S(T_(t) * sp), 0), zipf_R=(0, k * S(T_(t) * sp + .4), 0), zipf_M=(k * S(T_(t) * sp + .8), 0, 0))
    zu = raus(0)
    def arm_zu(p): return mit(p, arm_L=(0, 62, 0), arm_R=(0, -62, 0), unter_L=(-60, 0, 0), unter_R=(-60, 0, 0))
    ZU = lambda t=0: arm_zu(raus(0)); steh = lambda t, a=6: mit(raus(1, (0, a * S(T_(t)), 0)), **zipf(t - .1))
    def spring(t):                                                                     # Deckel fliegt auf, er schiesst heraus und wippt nach
        k = 0 if t < .18 else e_over(min(1, (t - .18) / .26)); w = max(0, 1 - max(0, t - .44) / .56) * S(max(0, t - .44) * 26) * .10; p = raus(max(0, k + w), (0, 9 * w * 10 * .4, 0)); a = 1 - min(1, max(0, (t - .22) / .2)); d = S(PI * min(1, t / .18)) if t < .18 else 0; q = S(PI * min(1, max(0, (t - .2) / .8)))
        return mit(p, box={"s": (1 + .06 * d, 1 + .06 * d, 1 - .10 * d)}, arm_L=(0, 62 * a - 70 * q, 0), arm_R=(0, -62 * a + 70 * q, 0), unter_L=(-60 * a, 0, 0), unter_R=(-60 * a, 0, 0), kiefer={"l": (0, 0, -.09 * q)}, kurbel=(720 * t, 0, 0), **zipf(t, 26 * (1 - t), 4))
    def duck(t): k = 1 - ease(min(1, t * 1.7)); p = raus(k); a = 1 - k; z_ = S(PI * min(1, max(0, t - .5) * 3)); return mit(p, box={"s": (1 + .07 * z_, 1 + .07 * z_, 1 - .09 * z_)}, arm_L=(0, -80 * S(PI * min(1, t * 1.5)) + 62 * a, 0), arm_R=(0, 80 * S(PI * min(1, t * 1.5)) - 62 * a, 0), unter_L=(-60 * a, 0, 0), unter_R=(-60 * a, 0, 0))
    def lach(t): h = abs(S(T_(t) * 2)); return mit(raus(1 + .06 * h, (-14, 4 * S(T_(t)), 0)), head=(-10 + 8 * h, 0, 0), kiefer={"l": (0, 0, -.03 - .08 * h)}, arm_L=(-30, 10, 0), arm_R=(-30, -10, 0), unter_L=(-40 + 10 * h, 0, 40), unter_R=(-40 + 10 * h, 0, -40), braue={"l": (0, 0, .03)}, **zipf(t, 16, 2))
    def jong(t): a, b2 = S(T_(t)), S(T_(t) + PI); return mit(raus(1, (0, 4 * S(T_(t)), 0)), arm_L=(-22 + 12 * a, 16, 0), arm_R=(-22 + 12 * b2, -16, 0), unter_L=(-24 - 28 * a, 0, 0), unter_R=(-24 - 28 * b2, 0, 0), head=(-20, 0, 8 * a), auge={"l": (.02 * a, 0, .035)}, kiefer={"l": (0, 0, -.02)}, **zipf(t, 9, 2))
    def wurf(t): k = ease(min(1, t / .45)) if t < .45 else 1 - ease(min(1, (t - .45) / .15)); q = S(PI * min(1, max(0, (t - .45) / .55))); return mit(raus(1 + .05 * q, (-16 * k + 24 * q, 0, 12 * k - 10 * q)), arm_R=(-60 * k + 40 * q, -30 * k, 0), unter_R=(-95 * k + 20 * q, 0, 0), arm_L=(-20 * k, 0, 0), kiefer={"l": (0, 0, -.07 * q)}, braue={"l": (0, 0, -.02 * k)}, **zipf(t, 14, 2))
    def hau(t):                                                                        # beide Haende hoch, dann auf den Boden
        k = ease(min(1, t / .5)) if t < .5 else 1 - e_in(min(1, (t - .5) / .12)); u = 0 if t < .56 else 1 - ease(max(0, (t - .74) / .26)); return mit(raus(1 + .22 * k - .25 * u, (-16 * k + 74 * u, 0, 0)), arm_L=(-130 * k - 20 * u, 0, 0), arm_R=(-130 * k - 20 * u, 0, 0), unter_L=(-24 * k + 30 * u, 0, 0), unter_R=(-24 * k + 30 * u, 0, 0), head=(12 * k - 40 * u, 0, 0), kiefer={"l": (0, 0, -.09 * max(k, u))}, braue={"l": (0, 0, -.02)}, **zipf(t, 20 * u + 6, 3))
    def fest(t): return mit(raus(1.02, (66, 7 * S(T_(t)), 0)), arm_L=(-34 + 6 * S(T_(t) * 2), 0, 0), arm_R=(-34 - 6 * S(T_(t) * 2), 0, 0), unter_L=(26, 0, 0), unter_R=(26, 0, 0), head=(-44, 0, 10 * S(T_(t))), braue={"l": (0, 0, .035)}, kiefer={"l": (0, 0, -.04)}, nase={"s": (1.12 + .08 * S(T_(t) * 2),) * 3}, **zipf(t, 12, 2))
    def zieh(t): k = ease(min(1, t * 1.15)); z_ = 2 * S(t * 90) * k; return mit(raus(1.0 + .55 * k, (72 + z_, z_, 0)), arm_L=(30 * k, -20 * k, 0), arm_R=(30 * k, 20 * k, 0), unter_L=(-20, 0, 0), unter_R=(-20, 0, 0), head=(-40 + 10 * k, 0, 0), nase={"l": (0, -.42 * k, 0), "s": (1.1, 1 + .5 * k, 1.1)}, kiefer={"l": (0, 0, -.10 * k)}, auge={"l": (0, 0, -.02)}, braue={"l": (0, 0, .05 * k)}, **zipf(t, 6, 6))
    def schnalz(t): e = math.exp(-t * 3.2); w = C(t * 24) * e; return mit(raus(1 - .25 * w, (-50 * w, 26 * S(t * 19) * e, 0)), arm_L=(0, -60 * e, 0), arm_R=(0, 60 * e, 0), head=(-20 * w, 20 * S(t * 22) * e, 0), nase={"s": (1 + .4 * e,) * 3}, kiefer={"l": (0, 0, -.08 * e)}, auge={"l": (.03 * S(t * 30) * e, 0, .03 * C(t * 30) * e)}, braue={"l": (0, 0, .05 * e)}, **zipf(t, 40 * e, 5))
    def haeng(t): return mit(raus(1.05, (104 + 3 * S(T_(t)), 5 * S(T_(t)), 0)), arm_L=(-60 + 6 * S(T_(t)), 0, 0), arm_R=(-60 - 6 * S(T_(t)), 0, 0), unter_L=(20, 0, 0), unter_R=(20, 0, 0), head=(-20, 14 * S(T_(t)), 0), auge={"l": (.02 * C(T_(t) * 2), 0, .02 * S(T_(t) * 2))}, kiefer={"l": (0, 0, -.05)}, braue={"l": (0, 0, .03)}, **zipf(t, 12))
    def huepf(t): h = S(PI * min(1, max(0, (t - .22) / .5))); d = S(PI * min(1, t / .22)) if t < .22 else S(PI * min(1, max(0, (t - .72) / .28))); p = ZU(); return mit(p, root={"l": (0, 0, .75 * h)}, box={"s": (1 + .10 * d, 1 + .10 * d, 1 - .16 * d), "r": (-14 * S(T_(min(1, max(0, (t - .22) / .5)))), 0, 0)}, lid=(14 * h, 0, 0), kurbel=(360 * t, 0, 0))
    def rued(t): p = ZU(); return mit(p, box={"r": (3 * S(T_(t) * 3), 4 * S(T_(t) * 2), 0), "s": (1, 1, 1 + .02 * S(T_(t) * 4))}, lid=(7 * abs(S(T_(t) * 2)), 0, 0), kurbel=(40 * S(T_(t)), 0, 0))
    def kurb(t): p = ZU(); return mit(p, box={"r": (2 * S(T_(t) * 5), 2 * S(T_(t) * 4), 0)}, lid=(5 * abs(S(T_(t) * 5)), 0, 0), kurbel=(1080 * t, 0, 0))
    def traur(t): return mit(raus(.82, (24, 0, 5 * S(T_(t)))), head=(26, 0, 6 * S(T_(t))), arm_L=(-20, 14, 0), arm_R=(-20, -14, 0), unter_L=(-20, 0, 30), unter_R=(-20, 0, -30), braue={"l": (0, 0, .035)}, auge={"l": (0, 0, -.04)}, zipf_L=(0, 26 + 2 * S(T_(t)), 0), zipf_R=(0, -26 + 2 * S(T_(t)), 0), zipf_M=(20, 0, 0))
    def froh(t): h = abs(S(PI * t * 2)); return mit(raus(1 + .14 * h, (0, 12 * S(T_(t)), 0)), arm_L=(-20, -84 + 20 * S(T_(t) * 2), 0), arm_R=(-20, 84 - 20 * S(T_(t) * 2), 0), kiefer={"l": (0, 0, -.06 - .03 * h)}, head=(-6, 8 * S(T_(t)), 0), braue={"l": (0, 0, .03)}, **zipf(t, 22, 2))
    def rede(t): return mit(raus(1, (6 * S(T_(t)), 5 * S(T_(t)), 0)), arm_L=(-24, -14 + 14 * S(T_(t) * 2), 0), arm_R=(-24, 14 + 14 * S(T_(t) + 1), 0), unter_L=(-26 + 14 * S(T_(t) * 2), 0, 0), unter_R=(-26 + 14 * S(T_(t) + 1), 0, 0), head=(5 * S(T_(t) * 2), 0, 8 * S(T_(t))), kiefer={"l": (0, 0, -.06 * abs(S(T_(t) * 3)))}, **zipf(t, 9, 2))
    f.fertig("kasimir", B_, [("zu-loop", 2., lambda t: ZU()), ("ruettel-loop", .9, rued), ("kurbel-loop", .8, kurb), ("huepf", .75, huepf), ("spring", .95, spring), ("duck", .5, duck), ("idle-loop", 1.8, lambda t: mit(steh(t), head=(0, -4 * S(T_(t)), 8 * S(T_(t))), auge={"l": (.02 * S(T_(t)), 0, 0)}, arm_L=(-10, 6 * S(T_(t)), 0), arm_R=(-10, 6 * S(T_(t) + .6), 0))), ("lach-loop", .9, lach), ("jong-loop", .8, jong), ("wurf", .55, wurf), ("hau", .95, hau), ("fest-loop", 1.2, fest), ("zieh", 1.0, zieh), ("schnalz", 1.2, schnalz), ("haeng-loop", 1.6, haeng), ("traurig-loop", 2.6, traur), ("froh-loop", .8, froh), ("rede-loop", 1.2, rede)], [("nase", na, "nase")])

# ================================================================ Aufsatz: Klatschhand
def klebehand(k=1., m=None):
    """offene Hand aus Kaugummi, zeigt nach vorn (-y), Handgelenk im Ursprung"""
    m = m or mat("p_pink", CC["pink"], 0, .12); P = [sphere("ba", (0, -.10, 0), (.085, .10, .036), m, 24, 14), tube("hg", [(0, .03, 0), (0, -.05, 0)], [.022, .042], m, 14)]
    for i in range(4): a = (i - 1.5) * .27; d = Vector((S(a), -C(a), 0)); q = Vector((0, -.10, 0)) + d * .075; L = .125 - .016 * abs(i - 1.4); P.append(tube("fi", [q, q + d * L * .6 + Vector((0, 0, .008)), q + d * L], [.026, .025, .029], m, 12))
    P.append(tube("da", [(-.055, -.055, 0), (-.115, -.095, .006), (-.150, -.135, .008)], [.026, .025, .029], m, 12))
    for o in P: o.data.transform(Matrix.Scale(k, 4))
    return P
def hand():
    import n0l1 as nl; reset(); m = nl.mats(); H = lambda *p: Vector(p) - nl.HALT; quer = nl.quer
    T = H(-.215, .345, .60); L = H(-.325, .10, .775)                                     # Trommel mit der Schnur, Rohr auf der Schulter
    P = [box("block", (0, .004, -.012), (.070, .052, .040), m["messing"], .010, 2), box("riegel", (0, .036, -.012), (.034, .014, .020), m["rot"], .004, 2), tube("rohr", [p for p, _ in nl.bogen([H(-.02, .30, .312), H(-.150, .335, .318), H(-.215, .345, .370), H(-.215, .345, .47)], 24)], .017, m["stahl"], 14)]
    # Angelrolle: zwei Scheiben, dazwischen die aufgewickelte Kaugummischnur, aussen eine Kurbel
    kg = mat("p_pink", CC["pink"], 0, .12); ro = []
    for s in (-1, 1): ro.append(lathe("sc", [(0, s * .062 - .008), (.118, s * .062 - .008), (.124, s * .062), (.118, s * .062 + .008), (0, s * .062 + .008)], m["rot"], 40)); ro.append(torus("sr", (0, 0, s * .062), .121, .008, m["messing"], 40, 8))
    ro.append(tube("sn", [(C(i * .5) * (.088 + .010 * S(i * .11)), S(i * .5) * (.088 + .010 * S(i * .11)), -.050 + .100 * (abs(((i / 90) % 2) - 1))) for i in range(180)], .0115, kg, 7)); ro += [lathe("ko", [(0, .068), (.030, .070), (.030, .090), (0, .092)], m["messing"], 20)]
    for o in ro: o.data.transform(Matrix.Translation(T) @ Euler((0, PI / 2, 0)).to_matrix().to_4x4())
    P += ro + [tube("ks", [T + Vector((.09, 0, 0)), T + Vector((.125, 0, 0)), T + Vector((.125, .0, .085))], .009, m["stahl"], 8), sphere("kk", T + Vector((.135, 0, .095)), (.026, .019, .019), m["gummi"], 14, 10)]
    for s in (-1, 1): P.append(tube("bu", [T + Vector((s * .080, 0, 0)), T + Vector((s * .080, 0, -.115)), T + Vector((0, 0, -.140))], .010, m["messing"], 8))
    P += [tube("st", [T + Vector((0, 0, .08)), H(-.27, .30, .72), L + Vector((0, .13, .0))], .012, kg, 10), box("lager", L + Vector((0, .080, -.040)), (.040, .060, .030), m["stahl"], .008, 2), tube("strebe", [L + Vector((.006, .080, -.046)), T + Vector((0, .0, .115)), T + Vector((0, .02, .10))], .009, m["stahl"], 10)]
    o = join(P, "automat"); bake_ao(o, rays=30, dist=.2); wear(o); o.name = "automat"
    Q = [lathe("ro", [(0, -.05), (.040, -.05), (.047, -.04), (.047, .02), (.040, .03), (.038, .15), (.046, .18), (.058, .20), (.060, .205), (.054, .20), (.034, .165), (.030, .10), (0, .10)], m["weiss"], 30), torus("r1", (0, 0, -.01), .046, .0065, m["messing"], 26, 8), torus("r2", (0, 0, .203), .057, .0055, m["rot"], 30, 8), lathe("sf", [(.0395, .06), (.0415, .063), (.0408, .115), (.0385, .118)], m["rot"], 28)]
    for x in Q: x.data.transform(Euler((PI / 2, 0, 0)).to_matrix().to_4x4())
    lauf = join(Q, "lauf"); bake_ao(lauf, rays=24, dist=.12); wear(lauf); lauf.name = "lauf"; lauf.location = L + Vector((0, .08, 0)); ha = join(klebehand(.92, kg), "hand"); ha.data.transform(Euler((-.10, .30, 0)).to_matrix().to_4x4()); bake_ao(ha, rays=20, dist=.1); wear(ha); ha.name = "hand"; ha.location = L + Vector((0, .08 - .205, 0)); t = [o, lauf, ha]
    export("aufsatz_hand", t); gl = mat("r_glas", (.75, .92, .95), 0, .05); nl.bildchen("hand", t); reset(); q = join(klebehand(2.0), "klatschhand"); bake_ao(q, rays=20, dist=.2); wear(q); export("klatschhand", [q])
def kostuem():
    """Clownshut mit Bommeln (die Bommeln sind eigene Teile und wackeln) und Halskrause samt Rauten fuer die Bemalung"""
    tl = Matrix.Translation((0, 0, 1.16)) @ Euler((math.radians(-7), math.radians(8), 0)).to_matrix().to_4x4() @ Matrix.Translation((0, 0, -1.16)); H = .62; Z0 = 1.135; ax = lambda u: Vector((.07 * u ** 2.2, .05 * u * u, Z0 + H * u)); rr = lambda u: .205 * (1 - u) ** .86 + .012
    v, fa, mi = [], [], []; n, m = 72, 22
    for j in range(m + 1): u = j / m; c = ax(u); v += [(c.x + C(math.tau * i / n) * rr(u), c.y + S(math.tau * i / n) * rr(u), c.z) for i in range(n)]
    for j in range(m):
        for i in range(n): fa.append([j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i]); mi.append(int(((i / n * 6 + j / m * 1.6) % 6)) % 3)
    k = obj("tu", v, fa, F_("rot")); [k.data.materials.append(F_(c)) for c in ("gelb", "tuerkis")]; [setattr(p, "material_index", q) for p, q in zip(k.data.polygons, mi)]; mod(k, "SOLIDIFY", thickness=.012); P = [k]
    # Ruesche am Rand
    v, fa = [], []; n = 120
    for i in range(n): a = math.tau * i / n; q = S(a * 15); v += [(C(a) * .19, S(a) * .19, Z0 + .012), (C(a) * .255, S(a) * .255, Z0 - .004 + .016 * q), (C(a) * .305, S(a) * .305, Z0 - .028 + .030 * q)]
    for i in range(n): j = (i + 1) % n; fa += [[i * 3 + d, i * 3 + d + 1, j * 3 + d + 1, j * 3 + d] for d in (0, 1)]
    r_ = obj("ru", v, fa, W("weiss")); mod(r_, "SOLIDIFY", thickness=.010); P += [r_, torus("ba", (0, 0, Z0 + .014), .205, .018, W("gelb"), 44, 8)]; [p.data.transform(tl) for p in P]; o = join(P, "hut"); bake_ao(o, dist=.15); wear(o); o.name = "hut"; T = [o]
    import random as rd
    def bommel(i, p, r, c):
        g = [sphere("b", (0, 0, 0), (r * .86,) * 3, W(c), 16, 10)]; q = rd.Random(i)
        for j in range(110): y = 1 - 2 * (j + .5) / 110; a = j * 2.39996; w = math.sqrt(1 - y * y); d = Vector((C(a) * w, S(a) * w, y)); s_ = tube("f", [d * r * .70, d * r * q.uniform(.98, 1.12)], [r * .15, r * .055], W(c), 5); g.append(s_)
        b = join(g, "bommel%d" % i); bake_ao(b, rays=12, dist=.05); wear(b); b.name = "bommel%d" % i; b.location = tl @ Vector(p); T.append(b)
    bommel(0, ax(1.0) + Vector((.012, .0, .03)), .078, "gelb")
    for i, (u, c) in enumerate(((.17, "blau"), (.43, "pink"), (.68, "gruen"))): q = ax(u); bommel(i + 1, q + Vector((0, -rr(u) - .022, .0)), .050 - .006 * i, c)
    export("clownshut", T); reset()
    # Krause um den Hals
    v, fa = [], []; n = 156
    for i in range(n): a = math.tau * i / n; q = S(a * 13); v += [(C(a) * .150, S(a) * .150, .668), (C(a) * .215, S(a) * .215, .672 + .020 * q), (C(a) * .285, S(a) * .285, .650 + .042 * q)]
    for i in range(n): j = (i + 1) % n; fa += [[i * 3 + d, i * 3 + d + 1, j * 3 + d + 1, j * 3 + d] for d in (0, 1)]
    r_ = obj("kr", v, fa, W("weiss")); mod(r_, "SOLIDIFY", thickness=.012); rand = tube("rd", [(C(a) * .287, S(a) * .287, .650 + .042 * S(a * 13)) for a in np.linspace(0, math.tau, 157)], .0085, W("rot"), 6); P = [r_, rand]
    R = lambda z: np.interp(z, [.32, .345, .43, .52, .60, .648, .67], [.228, .222, .208, .192, .174, .160, .150])
    for i in range(3): z = .575 - .085 * i; P.append(sphere("kn", (0, -R(z) - .014, z), .030, W(("rot", "blau", "rot")[i]), 16, 10))
    for i in range(10):                                                                   # Rautenkranz unten am Rock
        a = math.tau * (i + .5) / 10; q = flach([(x, y) for x, y in karo(.048)], 0, .006, K(("gelb", "tuerkis")[i % 2])); q.data.transform(Matrix.Translation((C(a) * R(.40), S(a) * R(.40), .40)) @ Matrix.Rotation(a + PI / 2, 4, "Z") @ Matrix.Rotation(PI / 2 - .16, 4, "X")); P.append(q)
    done("clownkrause", P, dist=.10)

if __name__ == "__main__":
    for n in [a for a in sys.argv[sys.argv.index("--") + 1:] if not a.startswith("-")]:
        reset(); kasimir(True) if n == "kiste" else globals()[n]()
