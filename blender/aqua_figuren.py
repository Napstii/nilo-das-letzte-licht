"""Bewohner vom Aquarialand.  blender -b --python aqua_figuren.py -- gluck tonkrug turbo quack perla sardinen kraken schnecke pferdchen garnele
Vorn = -y. Badewannen- und Aufziehspielzeug aus Blech, Gummi und Hartplastik"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zirkus_figuren import *
from aqua_stoff import *
from traum_teile import fein
from traum_figuren import glubsch
from aqua_kies import schneide, torloch
SW = lambda: A_("schwarz"); WE = lambda: A_("weiss")
def verlauf(o, a, b, k):
    """Uebergang zwischen zwei Knochen: k(ort) = Anteil von b"""
    ga = o.vertex_groups.get(a) or o.vertex_groups.new(name=a); gb = o.vertex_groups.new(name=b); [(ga.add([v.index], 1 - k(v.co), "REPLACE"), gb.add([v.index], k(v.co), "REPLACE")) for v in o.data.vertices]
def auge(f, c, r, w="head", iris="himmel", lid=None, zu=.30, blick=(0, 0), n=None, lw=None, dr=.62):
    """glaenzendes Plastikauge: weisse Kugel, farbige Iris, Pupille, Glanzpunkt, wahlweise Lid"""
    c = Vector(c); s = 1 if c.x > 0 else -1; e = n or ("eye.L" if s > 0 else "eye.R"); f.add(sphere("ew", c, (r, r * dr, r * 1.06), WE(), 26, 18), e); y = -r * dr * math.sqrt(max(.1, 1 - (blick[0] / r) ** 2 - (blick[1] / r / 1.06) ** 2)); p = c + Vector((blick[0], y + r * .10, blick[1]))
    f.add(sphere("ir", p, (r * .52, r * .15, r * .56), A_(iris), 20, 12), e); f.add(sphere("pu", p + Vector((0, -r * .055, 0)), (r * .31, r * .12, r * .34), SW(), 16, 10), e); f.add(sphere("gl", p + Vector((r * .17, -r * .145, r * .20)), (r * .11, r * .04, r * .12), WE(), 8, 6), e)
    if lid:
        l = sphere("li", c, (r * 1.06, r * dr * 1.10, r * 1.13), lid, 24, 16); import bmesh; b = bmesh.new(); b.from_mesh(l.data); sch = c.z + r * 1.13 * (1 - 2 * zu); bmesh.ops.bisect_plane(b, geom=b.verts[:] + b.edges[:] + b.faces[:], plane_co=(c.x, c.y, sch), plane_no=(0, .25, 1), clear_inner=True); b.to_mesh(l.data); b.free(); mod(l, "SOLIDIFY", thickness=r * .06); f.add(l, lw or w)
def schluessel(c, k, m=None, d=(0, 1, 0)):
    """Aufziehschluessel auf dem Ruecken"""
    X = T(*c) @ Vector(d).to_track_quat("Z", "Y").to_matrix().to_4x4() @ Matrix.Scale(k, 4); m = m or ME(); ps = [lathe("ss", [(0, 0), (.05, 0), (.05, .03), (.028, .04), (.028, .20), (.045, .22), (0, .24)], m, 16)]
    for s in (-1, 1): ps.append(torus("sg", (s * .115, 0, .30), .075, .026, m, 22, 8, Euler((PI / 2, 0, 0))))
    return [M(o, X) for o in ps]
def flosse(P, m, d=.03): o = obj("fl", P, [tuple(range(len(P)))], m, False); mod(o, "SOLIDIFY", thickness=d, offset=0); mod(o, "BEVEL", width=d * .3, segments=2); return o
def gluck():
    """Herr Gluck, Aufziehtaucher: Kupferhelm mit Bullauge, im Helm steht das Wasser bis zur Nase"""
    f = Figur(); A = f.add; AN = Q_("orange"); ST = Q_("braun"); KU = A_("kupfer"); MS = ME(); GL = A_("glas_klar")
    ru = lathe("ru", [(0, .36), (.20, .36), (.31, .42), (.35, .56), (.345, .74), (.315, .92), (.27, 1.02), (0, 1.04)], AN, 36); [setattr(v.co, "y", v.co.y * .86) for v in ru.data.vertices]; A(ru, "body"); [A(torus("fa", (0, 0, z), r, .016, AN, 36, 6), "body") for z, r in ((.50, .335), (.84, .325))]
    A(rb((0, -.27, .60), (.28, .10, .22), A_("grau"), .035), "body"); A(tube("rk", [(-.15, -.24, .80), (-.24, -.16, .96), (-.22, .0, 1.03)], .022, ST, 8), "body"); A(tube("rk", [(.15, -.24, .80), (.24, -.16, .96), (.22, .0, 1.03)], .022, ST, 8), "body"); A(M(schrift("7 kg", .085, WE(), .004, 0, "Londrina"), T(0, -.325, .71)), "body")
    g = lathe("gu", [(.325, .445), (.352, .45), (.356, .50), (.352, .53), (.33, .535)], ST, 36); [setattr(v.co, "y", v.co.y * .88) for v in g.data.vertices]; A(g, "body"); A(rb((0, -.315, .44), (.11, .04, .10), MS, .012), "body")
    # Helm: unten Platte mit Schrauben, Kugel, vier Fenster
    A(lathe("pl", [(.18, 1.00), (.36, 1.01), (.38, 1.05), (.30, 1.10), (.24, 1.16), (.20, 1.16)], KU, 40), "body"); [A(M(lathe("sc", [(0, 0), (.026, 0), (.026, .018), (0, .026)], MS, 6), T(C(a) * .33, S(a) * .33, 1.07)), "body") for a in np.arange(8) * math.tau / 8 + .2]
    c, R = (0, 0, 1.46), .385; he = sphere("he", c, (R, R, R * 1.03), KU, 44, 32); k = lathe("kk", [(0, -.5), (.25, -.5), (.25, .1), (0, .1)], KU, 40); M(k, T(0, -.30, 1.47) @ Rx(PI / 2)); mod(he, "SOLIDIFY", thickness=.03, offset=-1); apply(he); mod(he, "BOOLEAN", object=k, operation="DIFFERENCE", solver="EXACT"); apply(he); bpy.data.objects.remove(k); A(he, "head")
    A(lathe("hr", [(.20, 1.13), (.245, 1.14), (.25, 1.18), (.21, 1.20)], MS, 36), "head"); X = T(0, -.295, 1.47) @ Rx(PI / 2); A(M(torus("fr", (0, 0, 0), .265, .042, MS, 40, 10), X), "head"); [A(M(lathe("fs", [(0, 0), (.024, 0), (.022, .02), (0, .026)], KU, 6), T(C(a) * .265, -.335, 1.47 + S(a) * .265) @ Rx(PI / 2)), "head") for a in np.arange(6) * math.tau / 6 + .5]
    for s in (-1, 1): Y_ = T(s * .355, 0, 1.52) @ Ry(s * PI / 2); A(M(torus("sf", (0, 0, 0), .115, .026, MS, 26, 8), Y_), "head"); A(M(lathe("sg", [(0, .02), (.10, .0), (0, .03)], A_("glas_tuerkis"), 20), Y_), "head"); [A(tube("gi", [(s * .378, d, 1.43), (s * .385, d, 1.61)], .008, MS, 5), "head") for d in (-.035, .035)]
    A(lathe("ve", [(.05, 1.83), (.07, 1.86), (.07, 1.92), (.045, 1.94), (0, 1.94)], MS, 18), "head"); A(tube("vs", [(0, 0, 1.93), (0, .02, 2.0), (0, .12, 2.06)], .035, MS, 10), "head")
    P, q = fein([(0, .12, 2.06), (0, .34, 2.02), (-.10, .46, 1.72), (-.16, .44, 1.30), (-.10, .40, .98), (.0, .33, .86)], [.042] * 6, 5); sl = A(tube("sl", P, q, Q_("rot"), 12), "body"); verlauf(sl, "body", "head", lambda c: min(1, max(0, (c.z - 1.0) / .9)))
    # Gesicht im Helm, Wasser bis unter die Augen, oben Wellenrand
    KF = A_("creme"); kf = (0, -.02, 1.47); kr = (.25, .24, .27); A(sphere("kf", kf, kr, KF, 32, 22), "face"); F = auge_flaeche(kf, kr)
    for s in (-1, 1): auge(f, (s * .092, F(.092, 1.535) + .020, 1.535), .072, "face", "blau", KF, .24, (-s * .006, 0)); A(tube("br", [(s * .035, F(.035, 1.635) - .012, 1.625), (s * .10, F(.10, 1.65) - .012, 1.650), (s * .165, F(.165, 1.63) - .004, 1.625)], [.016, .020, .008], A_("braun"), 8), "brow")
    A(sphere("na", (0, F(0, 1.46) - .025, 1.455), (.048, .050, .042), A_("rosa"), 18, 12), "face"); A(tube("mu", [(-.06, F(.06, 1.365) - .010, 1.368), (0, F(0, 1.36) - .010, 1.352), (.06, F(.06, 1.365) - .010, 1.368)], .017, A_("rot"), 8), "mouth"); A(tube("sb", [(s_ * .0 + x, F(abs(x), 1.405) - .020, 1.405 - abs(x) * .18) for s_ in (1,) for x in np.linspace(-.12, .12, 9)], [.010, .020, .026, .022, .016, .022, .026, .020, .010], A_("braun"), 8), "face")
    w = lathe("wa", [(0, 1.20), (.20, 1.20), (.31, 1.28), (.348, 1.38), (.350, 1.425), (0, 1.425)], A_("glas_tuerkis"), 40); [setattr(v.co, "y", max(v.co.y, -.285)) for v in w.data.vertices]; A(w, "wasser"); A(torus("wr", (0, 0, 1.425), .338, .010, A_("glas_klar"), 36, 6), "wasser"); A(M(lathe("gl", [(0, .05), (.14, .035), (.25, .0)], GL, 36), X), "head")
    for s, n in ((1, ".L"), (-1, ".R")):
        P, q = fein([(s * .29, 0, .94), (s * .43, -.01, .82), (s * .46, -.06, .64)], [.095, .088, .080], 5); A(tube("ar", P, q, AN, 16), "arm" + n); A(torus("mn", (s * .46, -.065, .63), .078, .022, ST, 20, 7), "arm" + n); handschuh(f, (s * .465, -.085, .53), "arm" + n, s, Q_("grau"), 1.05)
        P, q = fein([(s * .155, 0, .44), (s * .165, 0, .30), (s * .165, 0, .14)], [.115, .110, .105], 4); A(tube("be", P, q, AN, 16), "leg" + n); A(rb((s * .165, -.05, 0), (.21, .33, .12), A_("grau"), .045), "leg" + n); A(torus("bk", (s * .165, 0, .15), .105, .022, ST, 20, 7), "leg" + n); A(rb((s * .165, -.06, .115), (.215, .05, .03), MS, .008), "leg" + n)
    [A(o, "key") for o in schluessel((.0, .29, .72), 1.15)]
    B_ = knochen((.40, 1.02), 1.14, (.30, .93), .55, (.16, .42), (.092, -.25, 1.535), (-.26, 1.36), 1.64); B_["face"] = ((0, 0, 1.35), (0, 0, 1.65), "head"); B_["wasser"] = ((0, 0, 1.425), (0, 0, 1.55), "head"); B_["key"] = ((0, .29, .72), (0, .45, .72), "body")
    for k_ in ("eye.L", "eye.R", "brow", "mouth"): B_[k_] = (B_[k_][0], B_[k_][1], "face")
    B_ = dict(sorted(B_.items(), key=lambda q: q[0] in ("eye.L", "eye.R", "brow", "mouth")))      # erst das Gesicht, dann was daran haengt
    L_ = []
    for n, d, fn in leute(.7):          # das Wasser schwappt jeder Bewegung nach, der Schluessel dreht sich
        L_.append((n, d, (lambda fn, n: lambda t: {**fn(t), "wasser": {"r": ((7 if n != "idle-loop" else 3) * S(T_(t) + .8), (6 if n != "idle-loop" else 2) * C(T_(t)), 0)}, "key": {"r": (0, 360 * t, 0)}})(fn, n)))
    L_ += [("kippen", 3.0, lambda t: keys(t, [(0, {}), (.16, {"arm.L": {"r": (0, -128, 0)}, "arm.R": {"r": (0, 128, 0)}, "head": {"r": (0, 0, 0)}, "wasser": {"s": (1, 1, 1)}}), (.30, {"arm.L": {"r": (0, -132, 0)}, "arm.R": {"r": (0, 132, 0)}, "body": {"r": (24, 0, 0)}, "head": {"r": (62, 0, 0)}, "wasser": {"r": (-58, 0, 0), "s": (1, 1, .9)}}), (.62, {"arm.L": {"r": (0, -132, 0)}, "arm.R": {"r": (0, 132, 0)}, "body": {"r": (26, 0, 0)}, "head": {"r": (70, 0, 0)}, "wasser": {"r": (-60, 0, 0), "s": (.7, .7, .05)}}), (.80, {"arm.L": {"r": (0, -60, 0)}, "arm.R": {"r": (0, 60, 0)}, "head": {"r": (-10, 0, 0)}, "wasser": {"s": (.9, .9, .05)}}), (1, {"wasser": {"s": (1, 1, 1)}})])),
        ("schwimm-loop", 1.1, lambda t: {"root": {"r": (68, 0, 0), "l": (0, 0, .35)}, "head": {"r": (-52, 0, 0)}, "leg.L": {"r": (28 * S(T_(t)), 0, 0)}, "leg.R": {"r": (-28 * S(T_(t)), 0, 0)}, "arm.L": {"r": (0, -70 - 45 * S(T_(t)), 0)}, "arm.R": {"r": (0, 70 + 45 * S(T_(t)), 0)}, "key": {"r": (0, 720 * t, 0)}, "wasser": {"r": (40, 0, 0)}})]
    f.fertig("volk26", B_, L_)
def schere(f, p, k, w, m, auf="schere", d=-1, zahn=True):
    """Krebsschere: fester Teil + beweglicher Finger (Knochen auf + .L/.R)"""
    p = Vector(p); s = 1 if p.x > 0 else -1; n = ".L" if s > 0 else ".R"
    a = sphere("sh", p, (.13 * k, .15 * k, .11 * k), m, 24, 16); f.add(a, w); P, q = fein([p + Vector((s * .05 * k, -.06 * k, .02 * k)), p + Vector((s * .11 * k, -.20 * k, .03 * k)), p + Vector((s * .03 * k, -.36 * k, .05 * k))], [.095 * k, .070 * k, .012 * k], 5); f.add(tube("sf", P, q, m, 14), w)
    P, q = fein([p + Vector((-s * .05 * k, -.08 * k, .02 * k)), p + Vector((-s * .11 * k, -.19 * k, .04 * k)), p + Vector((-s * .01 * k, -.33 * k, .05 * k))], [.065 * k, .050 * k, .010 * k], 5); f.add(tube("sb", P, q, m, 12), auf + n)
    if zahn: [f.add(sphere("za", p + Vector((s * (.045 - .01 * i) * k, -(.15 + .06 * i) * k, .045 * k)), .016 * k, A_("creme"), 8, 6), w) for i in range(3)]
def tonkrug():
    """Frau Tonkrug-Schmidt: Einsiedlerkrebs im Blumentopf, Stielaugen, Lesebrille, Buergermeisterkette"""
    f = Figur(); A = f.add; KR = A_("koralle"); HE = A_("creme"); TO = A_("ton")
    to = lathe("to", [(0, 0), (.30, 0), (.33, .03), (.44, .50), (.53, .51), (.56, .55), (.56, .66), (.53, .69), (.44, .69), (.42, .60), (.30, .12), (0, .10)], TO, 48); M(to, T(0, .16, .52) @ Rx(1.12) @ T(0, 0, -.30)); A(to, "body"); b = torus("bl", (0, 0, 0), .475, .016, WE(), 44, 6); M(b, T(0, .16, .52) @ Rx(1.12) @ T(0, 0, .22)); [setattr(v, "co", v.co * 1) for v in b.data.vertices]; b.data.transform(T(0, .16, .52) @ Rx(1.12) @ T(0, 0, .08) @ Matrix.Diagonal((.90, .90, 1, 1)) @ (T(0, .16, .52) @ Rx(1.12) @ T(0, 0, .22)).inverted()); A(b, "body")
    for i, a in enumerate((-.9, -.3, .4, 1.0)): A(M(flosse([(0, 0, 0), (.04, 0, .09), (.0, 0, .30), (-.04, 0, .09)], Q_("gras" if i % 2 else "gruen"), .012), T(.10 * (i - 1.5), .52, .90) @ Ry(a)), "blume")
    A(tube("bs", [(0, .52, .88), (.02, .56, 1.10), (0, .54, 1.28)], .016, Q_("gruen"), 6), "blume"); [A(sphere("bb", (C(a) * .075, .53, 1.30 + S(a) * .075), (.048, .022, .048), Q_("gelb"), 12, 8), "blume") for a in np.arange(6) * math.tau / 6]; A(sphere("bm", (0, .515, 1.30), (.045, .03, .045), Q_("orange"), 12, 8), "blume")
    A(sphere("br", (0, -.06, .48), (.32, .28, .25), KR, 32, 22), "body"); A(sphere("bu", (0, -.15, .41), (.24, .22, .19), HE, 26, 18), "body"); kf = (0, -.20, .74); kr = (.225, .19, .185); A(sphere("kf", kf, kr, KR, 30, 20), "head"); F = auge_flaeche(kf, kr)
    for s in (-1, 1):
        A(tube("st", [(s * .08, -.20, .86), (s * .115, -.215, 1.0), (s * .12, -.235, 1.10)], [.036, .030, .034], KR, 10), "head"); auge(f, (s * .12, -.25, 1.16), .092, "head", "gruen", KR, .36, (-s * .010, -.012), dr=.8)
        A(M(torus("bz", (0, 0, 0), .080, .010, ME(), 24, 6), T(s * .092, F(.092, .79) - .050, .775) @ Rx(PI / 2)), "brille"); A(tube("an", [(s * .05, F(.05, .84), .87), (s * .22, -.50, 1.05), (s * .42, -.58, 1.02)], [.012, .009, .004], A_("orange"), 6), "head"); A(tube("bw", [(s * .06, -.335, 1.275), (s * .125, -.345, 1.300), (s * .19, -.315, 1.275)], [.010, .016, .008], A_("braun"), 7), "brow")
        A(tube("wi", [(s * .16, F(.16, .70), .70), (s * .195, -.34, .66)], .02, A_("rosa"), 7), "head")
    A(tube("bb", [(-.014, F(0, .78) - .05, .785), (.014, F(0, .78) - .05, .785)], .009, ME(), 6), "brille"); A(tube("mu", [(-.065, F(.065, .675) - .012, .685), (0, F(0, .67) - .012, .668), (.065, F(.065, .675) - .012, .685)], .018, A_("rot"), 8), "mouth")
    [A(sphere("pk", (.27 * S(a), -.10 - .27 * C(a) * .9, .60 - .11 * C(a)), .028, ME(), 10, 8), "body") for a in np.linspace(-1.2, 1.2, 13)]; A(lathe("me", [(0, 0), (.065, 0), (.07, .012), (0, .02)], ME(), 20), "body"); M(f.P[-1], T(0, -.385, .455) @ Rx(PI / 2 - .25)); weight(f.P[-1], "body")
    for s, n in ((1, ".L"), (-1, ".R")):
        P, q = fein([(s * .24, -.14, .52), (s * .40, -.20, .56), (s * .44, -.30, .48)], [.060, .055, .060], 4); A(tube("ar", P, q, KR, 12), "arm" + n); schere(f, (s * .45, -.34, .47), 1.0 if s > 0 else 1.25, "arm" + n, KR)
        for i, (y, a) in enumerate(((-.20, -.25), (-.02, .05), (.14, .30))): P, q = fein([(s * .22, y, .36), (s * .40, y + a * .25, .40), (s * .50, y + a * .5, .18), (s * .55, y + a * .62, .0)], [.045, .042, .030, .010], 4); A(tube("be", P, q, KR if i % 2 else A_("orange"), 9), "leg" + n)
    B_ = knochen((.30, .70), .66, (.24, .52), .46, (.24, .34), (.12, -.27, 1.16), (-.38, .675), 1.29); B_["brille"] = ((0, -.40, .775), (0, -.40, .87), "head"); B_["blume"] = ((0, .52, .86), (0, .52, 1.2), "body")
    for s, n in ((1, ".L"), (-1, ".R")): B_["schere" + n] = ((s * .43, -.38, .48), (s * .43, -.52, .49), "arm" + n)
    def L2(fn, n):
        z = {"talk-loop": 22, "wave-loop": 30, "jubel-loop": 30, "sorge-loop": 6, "walk-loop": 6}.get(n, 8)
        def g(t):
            d = dict(fn(t)); k = z * max(0, S(T_(t) * (3 if n != "idle-loop" else 1))); d["schere.L"] = {"r": (0, 0, k)}; d["schere.R"] = {"r": (0, 0, -k)}; d["blume"] = {"r": (6 * S(T_(t)), 5 * C(T_(t)), 0)}
            for q, w in (("arm.L", -1), ("arm.R", 1)):
                if q in d: x, y_, zz = d[q].get("r", (0, 0, 0)); d[q] = {"r": (x * .8 - 6 * (n == "talk-loop"), y_ * .45, zz * .5)}
            return d
        return g
    f.fertig("volk27", B_, [(n, d, L2(fn, n)) for n, d, fn in leute(.8)])
def gitarre(A):
    """Surfgitarre: der Korpus ist ein kleines Surfbrett. Haengt Turbo vor dem Bauch"""
    X = T(-.10, -.415, .70) @ Ry(-.42); H_ = A_("creme"); TU = A_("tuerkis"); n = 34; top = []; mi = []
    def um(k): return [(.37 * C(a) * k + (.02 if C(a) > 0 else 0), .185 * S(a) * k * (1 - .22 * C(a)) * (1 - .10 * math.exp(-((C(a) - .25) / .25) ** 2))) for a in np.linspace(0, math.tau, n, endpoint=False)]
    def korpus(k, m, y0, d): U = um(k); o = obj("gk", [(x, y0, z) for x, z in U] + [(x, y0 + d, z) for x, z in U], [tuple(range(n))[::-1], tuple(range(n, 2 * n))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)], m, False); mod(o, "BEVEL", width=.018, segments=4, limit_method="ANGLE", angle_limit=.9); bpy_sm(o); return o
    def bpy_sm(o): [setattr(p, "use_smooth", True) for p in o.data.polygons]
    teile = [korpus(1., TU, 0, .075), korpus(.80, H_, -.012, .02)]
    teile += [rb((-.02, -.016, -.030), (.60, .012, .060), A_("rot"), .004)]                                                                                # Streifen laengs wie auf einem Brett
    teile += [rb((.52, .030, -.030), (.52, .034, .060), A_("braun"), .010), rb((.52, .006, -.026), (.50, .016, .052), A_("schwarz"), .004)]                     # Hals und Griffbrett
    teile += [rb((.295 + .062 * i * (1 - .018 * i), -.004, -.026), (.006, .008, .052), ME(), .002) for i in range(8)]                                          # Buende
    k_ = rb((.855, .026, -.058), (.19, .034, .110), TU, .014); teile += [k_]                                                                               # Kopfplatte
    for i in range(3):
        for s in (-1, 1): teile += [M(lathe("wi", [(0, 0), (.011, 0), (.011, .05), (0, .05)], ME(), 12), T(.800 + .055 * i, .022, s * .058) @ (Matrix() if s > 0 else Rx(PI))), sphere("wk", (.800 + .055 * i, .022, s * .122), (.014, .010, .020), A_("creme"), 12, 8)]
    for i in range(6): z = -.020 + .008 * i; teile += [tube("st", [(-.20, -.030, z * 1.25), (.27, -.016, z), (.77, -.012, z * .9), (.800 + .055 * (i % 3), .004, .040 * (1 if i > 2 else -1))], .0022, A_("silber"), 5)]
    teile += [rb((x, -.022, -.038), (.040, .022, .076), A_("schwarz"), .006) for x in (.06, .17)] + [rb((-.215, -.024, -.046), (.05, .026, .092), ME(), .006)]
    teile += [M(lathe("kn", [(0, 0), (.022, 0), (.020, .020), (0, .022)], A_("gelb"), 16), T(-.06 - .075 * i, -.010, -.100 + .012 * i) @ Rx(PI / 2)) for i in range(3)]
    teile += [tube("tr", [(-.20, -.045, .035), (-.14, -.075, .060), (-.02, -.080, .075)], .006, A_("silber"), 7), sphere("tk", (-.01, -.080, .076), .012, A_("creme"), 10, 7)]
    [A(M(o, X), "body") for o in teile]
    P, q = fein([X @ Vector((-.33, .03, .05)), Vector((-.36, -.22, .86)), Vector((-.22, .10, 1.12)), Vector((.10, .22, 1.16)), Vector((.30, -.02, 1.08)), X @ Vector((.60, .05, .0))], [.020] * 6, 6); A(tube("gu", P, q, A_("rot"), 8), "body")                      # Gurt
def turbo(band=False):
    """Turbo: Aufzieh-Schildkroete mit Rennhelm, Startnummer und Schal. band: mit Surfgitarre, nur fuers Konzert"""
    f = Figur(); A = f.add; HA = Q_("gras"); PA = A_("rot"); ST = A_("weiss"); GE = A_("gelb")
    pz = sphere("pz", (0, .06, .72), (.42, .33, .46), PA, 40, 28); [setattr(v.co, "y", v.co.y if v.co.y > -.02 else -.02 + (v.co.y + .02) * .35) for v in pz.data.vertices]; A(pz, "body"); bu = sphere("bu", (0, -.10, .70), (.33, .16, .38), A_("creme"), 30, 20); A(bu, "body"); [A(tube("bl", [(x, -.10 - .16 * math.sqrt(max(0, 1 - (x / .33) ** 2 - ((z - .70) / .38) ** 2)) - .003, z) for x in np.linspace(-.30, .30, 11) if (x / .33) ** 2 + ((z - .70) / .38) ** 2 < .97], .008, A_("braun"), 5), "body") for z in (.52, .68, .86)]
    A(torus("ra", (0, 0, 0), .40, .048, ST, 44, 10), "body"); M(f.P[-1], T(0, .0, .72) @ Matrix.Diagonal((1, 1, 1.10, 1)) @ Rx(PI / 2)); weight(f.P[-1], "body"); Xk = T(0, .385, .74) @ Rx(-PI / 2)
    A(M(lathe("nk", [(0, 0), (.20, 0), (.19, .018), (0, .03)], ST, 30), Xk), "body"); A(M(schrift("1", .32, A_("schwarz"), .012, 0, "Bungee"), T(0, .422, .745) @ Rz(PI)), "body")
    for s in (-1, 1): A(M(flosse([(-.05, 0, -.42), (.05, 0, -.42), (.03, 0, .42), (-.03, 0, .42)], GE, .016), T(s * .14, .0, .72)), "body") if False else None
    kf = (0, -.10, 1.34); kr = (.215, .225, .205); A(tube("ha", [(0, 0, 1.04), (0, -.05, 1.24)], [.12, .11], HA, 16), "head"); A(sphere("kf", kf, kr, HA, 32, 22), "head"); A(sphere("sz", (0, -.27, 1.27), (.15, .13, .105), HA, 26, 18), "head"); F = auge_flaeche(kf, kr)
    for s in (-1, 1): auge(f, (s * .092, F(.092, 1.395) + .020, 1.395), .080, "head", "orange", HA, .34, (-s * .008, 0)); A(sphere("nl", (s * .035, -.392, 1.315), (.011, .008, .010), SW(), 8, 6), "head"); A(tube("br", [(s * .03, F(.03, 1.47) - .030, 1.470), (s * .10, F(.10, 1.48) - .035, 1.490), (s * .17, F(.17, 1.47) - .015, 1.470)], [.012, .018, .008], A_("braun"), 7), "brow")
    A(tube("mu", [(-.085, -.365, 1.245), (-.02, -.398, 1.222), (.09, -.365, 1.262)], .014, A_("rot"), 8), "mouth")
    hm = sphere("hm", (0, -.06, 1.395), (.262, .272, .245), GE, 48, 34); mod(hm, "SOLIDIFY", thickness=.026, offset=-1); apply(hm); bx = box("bx", (0, 0, 1.08), (1, 1, .34), GE, 0); schneide(hm, bx, torloch(0, 1.0, .37, .535, .30, -.36)); A(hm, "head")
    A(torus("bb", (0, -.02, 1.50), .238, .020, SW(), 36, 8, Euler((.20, 0, 0))), "head"); [A(M(torus("bg", (0, 0, 0), .062, .016, SW(), 22, 7), T(s * .075, -.248, 1.560) @ Rx(PI / 2 - .25)), "head") for s in (-1, 1)]; [A(M(lathe("gl", [(0, .012), (.058, 0), (0, .02)], A_("glas_orange"), 18), T(s * .075, -.250, 1.560) @ Rx(PI / 2 - .25)), "head") for s in (-1, 1)]
    A(M(tube("hs", [(0, -.262 * C(a), .226 * S(a)) for a in np.linspace(.75, 2.3, 12)], .020, PA, 8), T(0, -.07, 1.405)), "head")
    A(torus("sc", (0, -.02, 1.09), .135, .050, Q_("blau"), 28, 10, Euler((.12, 0, 0))), "body"); P, q = fein([(.05, .14, 1.10), (.14, .34, 1.02), (.10, .50, .86), (.18, .62, .74)], [.05, .055, .06, .035], 5); sc = tube("se", P, q, Q_("blau"), 10); A(sc, "schal")
    for s, n in ((1, ".L"), (-1, ".R")):
        ar = sphere("ar", (0, 0, 0), (.25, .046, .125), HA, 26, 16); [setattr(v, "co", Vector((v.co.x + .22, v.co.y + .10 * max(0, v.co.x) ** 1.5 * 2, v.co.z * (1.25 - .9 * (v.co.x + .25)) - .9 * max(0, v.co.x + .1) ** 2))) for v in ar.data.vertices]; M(ar, T(s * .34, -.05, .93) @ (Matrix() if s > 0 else Rz(PI) @ Matrix.Diagonal((1, -1, 1, 1))) @ Ry(.42)); A(ar, "arm" + n); be = sphere("be", (s * .18, -.02, .22), (.125, .12, .17), HA, 20, 14); A(be, "leg" + n); fu = sphere("fu", (s * .19, -.10, .06), (.13, .21, .075), HA, 22, 14); [setattr(v.co, "z", max(0, v.co.z)) for v in fu.data.vertices]; A(fu, "leg" + n); [A(sphere("kr", (s * .19 + d * .06, -.30 + abs(d) * .02, .035), (.022, .025, .022), A_("creme"), 8, 6), "leg" + n) for d in (-1, 0, 1)]
    [A(o, "key") for o in schluessel((.0, .40, .46), 1.0)]
    B_ = knochen((.36, 1.0), 1.12, (.32, .93), .66, (.18, .34), (.092, -.28, 1.395), (-.37, 1.245), 1.48); B_["key"] = ((0, .38, .46), (0, .55, .46), "body"); B_["schal"] = ((.05, .12, 1.10), (.10, .50, .86), "body")
    L_ = [(n, d, (lambda fn: lambda t: {**fn(t), "key": {"r": (0, 360 * t, 0)}, "schal": {"r": (6 * S(T_(t)), 0, 5 * C(T_(t)))}})(fn)) for n, d, fn in leute(.9)]
    L_ += [("schwimm-loop", .8, lambda t: {"root": {"r": (80, 0, 0), "l": (0, 0, .4)}, "body": {"r": (4 * S(T_(t)), 0, 0)}, "head": {"r": (-66, 0, 0)}, "arm.L": {"r": (0, -34 - 46 * S(T_(t)), 30 * C(T_(t)))}, "arm.R": {"r": (0, 34 + 46 * S(T_(t)), -30 * C(T_(t)))}, "leg.L": {"r": (40 + 26 * S(T_(t)), 0, 0)}, "leg.R": {"r": (40 - 26 * S(T_(t)), 0, 0)}, "key": {"r": (0, 1080 * t, 0)}, "schal": {"r": (-30 + 9 * S(T_(t) * 2), 0, 9 * C(T_(t) * 2))}}),
        ("aufziehen-loop", .5, lambda t: {"body": {"r": (6, 0, 0), "s": (1 + .03 * S(T_(t)), 1, 1 - .03 * S(T_(t)))}, "head": {"r": (-4, 0, 6 * S(T_(t)))}, "key": {"r": (0, -720 * t, 0)}, "arm.L": {"r": (0, -14, 0)}, "arm.R": {"r": (0, 14, 0)}})]
    if band:
        gitarre(A); sch = lambda t: S(math.tau * 4 * t)            # vier Schlaege je Runde
        L_ = [("gitarre-loop", 1.905, lambda t: {"root": {"l": (0, 0, .025 * abs(S(math.tau * t * 2)))}, "body": {"r": (-5 + 3 * S(T_(t) * 2), 0, 5 * S(T_(t))), "s": (1 + .02 * S(T_(t) * 4), 1, 1 - .02 * S(T_(t) * 4))}, "head": {"r": (-4 + 9 * S(T_(t) * 4), 0, 8 * S(T_(t)))}, "arm.L": {"r": (6 * S(T_(t) * 2), 4 * S(T_(t)), -52)}, "arm.R": {"r": (18 * sch(t), -22, 62)}, "leg.L": {"r": (0, 0, 0)}, "leg.R": {"r": (-16 * max(0, S(T_(t) * 4)), 0, 0)}, "key": {"r": (0, 720 * t, 0)}, "schal": {"r": (8 * S(T_(t) * 2), 0, 6 * C(T_(t)))}, "mouth": {"s": (1.15, 1, 1.1)}}),
              ("solo-loop", 1.905, lambda t: {"root": {"l": (0, 0, .07 * abs(S(math.tau * t * 2)))}, "body": {"r": (-20 + 4 * S(T_(t) * 2), 0, 12 * S(T_(t)))}, "head": {"r": (-22 + 8 * S(T_(t) * 4), 0, 10 * S(T_(t)))}, "arm.L": {"r": (10 * S(T_(t) * 4), 6 * S(T_(t) * 2), -48 + 8 * S(T_(t) * 2))}, "arm.R": {"r": (26 * S(math.tau * 8 * t), -22, 62)}, "leg.L": {"r": (14, 0, 0)}, "leg.R": {"r": (-10, 0, 0)}, "key": {"r": (0, 1440 * t, 0)}, "schal": {"r": (-20 + 10 * S(T_(t) * 2), 0, 6 * C(T_(t)))}, "mouth": {"s": (1.2, 1, 1.7)}})]
        return f.fertig("turbo_band", B_, L_)
    f.fertig("volk28", B_, L_)
def turbo_band(): turbo(True)
def quack():
    """Bademeister Quack: Gummiente mit Kappe, Sonnenbrille und Trillerpfeife"""
    f = Figur(); A = f.add; GE = Q_("gelb"); OR = Q_("orange")
    v, fc = [], []; n, m = 30, 40            # Entenkoerper: rund, hinten hochgezogener Buerzel
    k = sphere("ko", (0, .05, .42), (.46, .58, .42), GE, 44, 30)
    for q in k.data.vertices:
        c = q.co; t = max(0, c.y - .25); c.z += t * t * 1.5; c.x *= 1 - t * .9; c.z = max(c.z, .03 + .02 * (abs(c.x) > 0))
    A(k, "body"); A(tube("gn", [(0, y, z) for y, z in ((-.50, .30), (-.535, .46), (-.49, .62))], .007, OR, 5), "body"); kf = (0, -.20, 1.06); kr = (.305, .30, .29); A(sphere("kf", kf, kr, GE, 36, 26), "head"); F = auge_flaeche(kf, kr); A(torus("hl", (0, -.16, .79), .245, .030, GE, 32, 8, Euler((-.25, 0, 0))), "body")
    for z0, w, s_, b in ((1.00, .165, 1, "head"), (.965, .145, -1, "mouth")):      # Schnabel oben und unten
        o = sphere("sn", (0, -.50, z0), (w, .17, .042), OR, 28, 14); [setattr(q.co, "z", q.co.z + (.35 * max(0, -.50 - q.co.y) if s_ > 0 else -.05 * max(0, -.5 - q.co.y)) + .35 * abs(q.co.x) ** 2 * s_ * -1.5) for q in o.data.vertices]; A(o, b)
    # Sonnenbrille, Augen schauen darueber hinweg
    for s in (-1, 1): auge(f, (s * .110, F(.110, 1.135) + .020, 1.135), .076, "head", "blau", GE, .30, (-s * .006, 0)); g = sphere("sb", (s * .118, F(.118, 1.065) - .050, 1.058), (.098, .022, .058), SW(), 22, 14); A(g, "brille"); A(tube("bu", [(s * .205, F(.20, 1.07) - .035, 1.07), (s * .275, F(.25, 1.07) - .030, 1.075), (s * .318, -.26, 1.085), (s * .318, -.12, 1.085)], .011, SW(), 7), "brille"); A(tube("br", [(s * .05, F(.05, 1.24) - .018, 1.235), (s * .11, F(.11, 1.245) - .018, 1.250), (s * .175, F(.175, 1.235) - .010, 1.230)], [.010, .016, .007], A_("braun"), 7), "brow")
    A(tube("bs", [(-.03, F(0, 1.07) - .068, 1.072), (.03, F(0, 1.07) - .068, 1.072)], .009, SW(), 6), "brille")
    A(lathe("ka", [(.262, 1.215), (.285, 1.235), (.295, 1.29), (.25, 1.36), (.12, 1.395), (0, 1.40)], WE(), 36, (0, -.18, 0)), "head"); sch = sphere("ks", (0, -.44, 1.235), (.20, .17, .018), A_("blau"), 26, 10); [setattr(q.co, "z", q.co.z - .5 * q.co.x ** 2) for q in sch.data.vertices]; A(sch, "head"); A(torus("kb", (0, -.18, 1.235), .284, .018, A_("blau"), 36, 7), "head"); A(rb((0, -.462, 1.265), (.12, .012, .09), A_("rot"), .005), "head"); A(rb((0, -.470, 1.295), (.07, .008, .022), WE(), 0), "head"); A(rb((0, -.470, 1.271), (.022, .008, .07), WE(), 0), "head")
    A(tube("bd", [(-.22, -.22, .78), (-.16, -.44, .68), (0, -.56, .58), (.16, -.44, .68), (.22, -.22, .78)], .012, A_("rot"), 6), "body"); X = T(0, -.585, .535); [A(M(o, X), "pfeife") for o in (M(lathe("pf", [(0, -.03), (.045, -.03), (.05, -.02), (.05, .02), (.045, .03), (0, .03)], ME(), 20), Ry(PI / 2)), rb((0, -.060, .010), (.045, .10, .034), ME(), .008), sphere("pk", (0, -.01, .052), (.012, .016, .010), SW(), 8, 6))]
    for s, n_ in ((1, ".L"), (-1, ".R")): w = sphere("fl", (s * .455, .07, .47), (.085, .33, .20), GE, 26, 18); [setattr(q.co, "z", q.co.z + .55 * max(0, q.co.y - .1) ** 1.3) for q in w.data.vertices]; A(w, "arm" + n_); [A(tube("fe", [(s * (.53 - .01 * i), .05 + .06 * i, .36 + .07 * i), (s * (.525 - .03 * i), .28, .40 + .09 * i)], .009, OR, 5), "arm" + n_) for i in range(3)]
    A(lathe("ve", [(0, 0), (.06, 0), (.065, .012), (.03, .022), (0, .022)], OR, 18), "body")
    B_ = {"root": ((0, 0, 0), (0, 0, .15), None), "body": ((0, 0, .1), (0, 0, .75), "root"), "head": ((0, -.17, .80), (0, -.17, 1.1), "body"), "brow": ((0, -.5, 1.24), (0, -.5, 1.34), "head"), "mouth": ((0, -.38, .97), (0, -.38, 1.05), "head"), "brille": ((0, -.45, 1.07), (0, -.45, 1.17), "head"), "pfeife": ((0, -.56, .58), (0, -.56, .48), "body")}
    for s, n_ in ((1, ".L"), (-1, ".R")): B_.update({"arm" + n_: ((s * .42, -.16, .52), (s * .46, .22, .52), "body"), "leg" + n_: ((s * .2, 0, .1), (s * .2, 0, 0), "root"), "eye" + n_: ((s * .11, -.47, 1.135), (s * .11, -.47, 1.215), "head")})
    def um(fn, n):
        def g(t):
            d = dict(fn(t)); u = T_(t); d.pop("leg.L", 0); d.pop("leg.R", 0); w = {"idle-loop": 6, "talk-loop": 24, "wave-loop": 34, "jubel-loop": 42, "sorge-loop": 8, "walk-loop": 14}[n]; z_ = 1 if n in ("idle-loop", "sorge-loop") else 2
            d["arm.L"] = {"r": (0, -abs(w * S(u * z_)) - (40 if n == "wave-loop" else 0), 0)}; d["arm.R"] = {"r": (0, abs(w * S(u * z_)) if n != "wave-loop" else 4, 0)}; d["mouth"] = {"r": ((14 * abs(S(u * 3)) if n in ("talk-loop", "jubel-loop") else 0), 0, 0)}; d["pfeife"] = {"r": (8 * S(u), 0, 5 * C(u))}; return d
        return g
    f.fertig("volk29", B_, [(n, d, um(fn, n)) for n, d, fn in leute(.8, rock=.6)] + [("pfiff", 1.0, lambda t: keys(t, [(0, {}), (.25, {"body": {"s": (1.05, 1.05, 1.06), "r": (-8, 0, 0)}, "head": {"r": (-10, 0, 0)}, "arm.L": {"r": (0, -60, 0)}}), (.45, {"body": {"s": (.96, .96, .96), "r": (9, 0, 0)}, "head": {"r": (12, 0, 0)}, "arm.L": {"r": (0, -75, 0)}, "mouth": {"r": (10, 0, 0)}}), (.8, {"body": {"r": (8, 0, 0)}, "head": {"r": (10, 0, 0)}, "arm.L": {"r": (0, -70, 0)}, "mouth": {"r": (8, 0, 0)}}), (1, {})])), ("paddel-loop", 1.2, lambda t: {"root": {"r": (3 * S(T_(t)), 5 * C(T_(t)), 0), "l": (0, 0, .03 * S(T_(t) * 2))}, "head": {"r": (-4, 0, 6 * S(T_(t)))}})])
def perla():
    """Perla: Muschel mit Lippenstift, Perlenkette und Augenaufschlag. Die Schalen sind der Mund"""
    f = Figur(); A = f.add; SC = A_("rosa"); IN = Q_("creme"); LI = Q_("rot")
    def schale(s):
        N, J = 72, 12; v, fc = [], []
        for q in (0, 1):
            for j in range(J + 1):
                for i in range(N + 1):
                    a = (i / N - .5) * 2; r = j / J; rip = C(a * 6 * PI); rr = r * (1 + .05 * rip * r * r); x = .62 * S(a * 1.45) * rr; y = .30 - .86 * (.5 + .5 * C(a * 1.8)) * rr; h = .40 * (1 - r ** 2.3) * S(min(1, r * 3) * PI / 2) * (1 - .5 * abs(a) ** 2.4) + .03 * rip * r
                    v.append((x * (1 - .05 * q), y * (1 - .03 * q) + .01 * q, s * (h - .055 * q + .008)))
        K_ = N + 1; M_ = (J + 1) * K_
        for j in range(J):
            for i in range(N): a = j * K_ + i; t = [(a, a + K_, a + K_ + 1, a + 1), (M_ + a, M_ + a + 1, M_ + a + K_ + 1, M_ + a + K_)]; fc += t if s > 0 else [x[::-1] for x in t]
        fc += [((J * K_ + i, M_ + J * K_ + i, M_ + J * K_ + i + 1, J * K_ + i + 1) if s > 0 else (J * K_ + i, J * K_ + i + 1, M_ + J * K_ + i + 1, M_ + J * K_ + i)) for i in range(N)]
        rand = [Vector(v[J * K_ + i]) + Vector((0, -.005, .012 * s)) for i in range(4, N - 3)]; return obj("sc", v, fc, SC), rand
    up, ru = schale(1); M(up, T(0, 0, .86) @ Rx(-.42) ); A(up, "oben"); lo, rl = schale(-1); M(lo, T(0, 0, .80) @ Rx(.10)); A(lo, "body")
    for R_, X, w in ((ru, T(0, 0, .86) @ Rx(-.42), "oben"), (rl, T(0, 0, .80) @ Rx(.10), "body")): A(M(tube("li", [p for p in R_], .038, LI, 10), X), w)
    A(sphere("zu", (0, -.03, .83), (.475, .37, .165), Q_("koralle"), 34, 18), "body"); A(sphere("zs", (0, -.30, .92), (.20, .16, .07), Q_("rot"), 22, 10), "mouth")
    DZ = -.135                                                              # Augen sitzen auf der oberen Schale, mit einer Fassung
    for s in (-1, 1):
        A(lathe("fa", [(0, -.16), (.11, -.16), (.13, -.08), (.125, -.02), (.10, 0)], SC, 26, (s * .18, -.185, 1.44 + DZ)), "oben"); auge(f, (s * .18, -.20, 1.44 + DZ), .135, "oben", "lila", A_("lila"), .42, (-s * .010, -.016), dr=.75)
        for i in range(4): a = .35 + i * .38; p = Vector((s * (.18 + .14 * C(a)), -.245, 1.475 + DZ + .11 * S(a))); A(tube("wi", [p, p + Vector((s * C(a) * .07, -.05, .06 * S(a) + .03))], [.012, .004], SW(), 6), "oben")
        A(tube("br", [(s * .08, -.235, 1.630 + DZ), (s * .19, -.25, 1.665 + DZ), (s * .30, -.20, 1.63 + DZ)], [.010, .018, .008], A_("braun"), 7), "brow"); A(sphere("bk", (s * .36, -.34, 1.16), (.075, .03, .055), Q_("pink"), 16, 10), "oben")
    A(tube("sf", [(0, .05, .0), (0, .02, .18), (0, .0, .40)], [.30, .17, .15], Q_("koralle"), 24), "body"); fu = lathe("fu", [(0, 0), (.40, 0), (.42, .05), (.34, .12), (.16, .20), (0, .2)], Q_("koralle"), 30); A(fu, "root")
    for i in range(18): a = PI * -.10 + PI * 1.20 * i / 17; A(sphere("pk", (.215 * C(a), .01 - .235 * S(a), .44 - .12 * S(a)), .037, A_("perle"), 14, 10), "body")
    A(sphere("hp", (.33, -.02, 1.56 + DZ * 1.9), .085, A_("perle"), 18, 12), "oben"); [A(M(flosse([(0, 0, 0), (.07, 0, .10), (0, 0, .34), (-.07, 0, .10)], Q_(c), .02), T(.37, .02, 1.56 + DZ * 1.9) @ Ry(a)), "oben") for a, c in ((.3, "tuerkis"), (.75, "mint"), (1.2, "tuerkis"))]
    for s, n in ((1, ".L"), (-1, ".R")):
        P, q = fein([(s * .46, -.05, .66), (s * .62, -.10, .58), (s * .66, -.22, .68)], [.050, .045, .045], 4); A(tube("ar", P, q, Q_("koralle"), 12), "arm" + n); n0 = len(f.P); handschuh(f, (0, 0, 0), "arm" + n, s, WE(), .78); [M(o, T(s * .665, -.27, .745) @ Rz(s * -.35) @ Rx(2.5)) for o in f.P[n0:]]
    B_ = {"root": ((0, 0, 0), (0, 0, .15), None), "body": ((0, 0, .30), (0, 0, .75), "root"), "head": ((0, .1, .85), (0, .1, 1.0), "body"), "oben": ((0, .26, .86), (0, .26, 1.2), "head"), "brow": ((0, -.24, 1.515), (0, -.24, 1.6), "oben"), "mouth": ((0, -.12, .84), (0, -.12, .94), "body")}
    for s, n in ((1, ".L"), (-1, ".R")): B_.update({"arm" + n: ((s * .44, -.04, .68), (s * .64, -.2, .7), "body"), "leg" + n: ((s * .2, 0, .1), (s * .2, 0, 0), "root"), "eye" + n: ((s * .18, -.28, 1.305), (s * .18, -.28, 1.4), "oben")})
    def um(fn, n):
        def g(t):
            d = dict(fn(t)); u = T_(t); d.pop("mouth", 0); d["oben"] = {"r": ({"talk-loop": -13 * abs(S(u * 3)), "jubel-loop": -16 * abs(S(u)), "idle-loop": -2 * S(u) - 1}.get(n, -5), 0, 0)}
            for q in ("arm.L", "arm.R"):
                if q in d: x, y_, zz = d[q].get("r", (0, 0, 0)); d[q] = {"r": (x * .5, y_ * .6, zz)}
            return d
        return g
    f.fertig("volk30", B_, [(n, d, um(fn, n)) for n, d, fn in leute(.8)])
def sardinen():
    """Die Oelsardinen: drei Blechfische stehen dicht an dicht und reden durcheinander"""
    f = Figur(); A = f.add
    for i, (x, y, k, fa) in enumerate(((-.27, .05, .95, "blau"), (.0, -.10, 1.10, "tuerkis"), (.28, .06, 1.0, "blau"))):
        w = ("arm.R", "body", "arm.L")[i]; H = 1.65 * k; n, m = 24, 18; v = []
        pr = lambda t: .26 * k * (S(PI * min(1, .06 + .94 * t) ** .72) ** .8) * (1 if t < .93 else .9) + .012
        for j in range(n + 1): t = j / n; r = pr(1 - t) if t > .06 else pr(1 - .06) * (.6 + t * 6.6); v += [(x + C(a) * r * .62, y + S(a) * r, .28 * k + H * t) for a in np.linspace(0, math.tau, m + 1)[:-1]]
        o = obj("ko", v, [tuple(range(m))[::-1], tuple(range(n * m, (n + 1) * m))] + [(j * m + q, j * m + (q + 1) % m, (j + 1) * m + (q + 1) % m, (j + 1) * m + q) for j in range(n) for q in range(m)], A_(fa)); o.data.materials.append(A_("silber")); [setattr(p_, "material_index", 1) for p_ in o.data.polygons if p_.center.y - y < -.02 * k]; A(o, w)
        RQ = lambda d: pr(d / 1.65)
        sw = flosse([(0, 0, .34 * k), (0, -.20 * k, .05), (0, -.34 * k, 0), (0, -.20 * k, .0), (0, .16 * k, .0), (0, .28 * k, .0), (0, .18 * k, .08)], A_(fa), .035); M(sw, T(x, y, 0) @ Rz(PI / 2)); A(sw, w); zk = .28 * k + H
        for s in (-1, 1): auge(f, (x + s * .135 * k, y - .10 * k, zk - .40 * k), .085 * k, w, "gelb", A_(fa), .25, (0, 0), n="eye.L" if i == 1 else ("brow" if i == 0 else "eye.R"), dr=.7)
        mw = ("mouth", "head", "leg.L")[i]; A(M(torus("mu", (0, 0, 0), .055 * k, .018 * k, A_("rot"), 18, 7), T(x, y - RQ(.60) - .004, zk - .60 * k) @ Rx(PI / 2 + .08)), mw); A(M(lathe("mi", [(0, .006), (.05 * k, 0), (0, .01)], SW(), 14), T(x, y - RQ(.60) + .004, zk - .60 * k) @ Rx(PI / 2 + .08)), mw)
        A(torus("ki", (x, y, zk - .62 * k), .215 * k, .012, A_(fa), 22, 6), w); f.P[-1].data.transform(T(x, y, 0) @ Matrix.Diagonal((.66, 1, 1, 1)) @ T(-x, -y, 0))
        for s in (-1, 1): A(M(flosse([(0, 0, 0), (s * .22 * k, -.03, -.06 * k), (s * .20 * k, 0, -.18 * k), (s * .04 * k, 0, -.14 * k)], A_("silber"), .022), T(x + s * .12 * k, y - .06, zk - .78 * k)), w)
        if i == 1: A(M(flosse([(-.035, 0, 0), (.035, 0, 0), (.055, 0, -.22), (0, 0, -.30), (-.055, 0, -.22)], A_("rot"), .02), T(x, y - .275 * k, zk - .82 * k) @ Rx(-.05)), w); A(sphere("kn", (x, y - .275 * k, zk - .815 * k), (.036, .024, .03), A_("rot"), 12, 8), w)
        if i == 2: A(lathe("hu", [(.17, zk - .10), (.18, zk - .08), (.11, zk - .06), (.11, zk + .10), (.10, zk + .12), (0, zk + .12)], SW(), 24, (x, y, 0)), w); A(torus("hb", (x, y, zk - .045), .112, .010, A_("rot"), 22, 6), w)
        if i == 0: [A(M(torus("bz", (0, 0, 0), .075, .009, ME(), 20, 6), T(x + s * .10, y - .165, zk - .385) @ Rz(s * .75) @ Rx(PI / 2)), w) for s in (-1, 1)]
    B_ = {"root": ((0, 0, 0), (0, 0, .15), None), "body": ((0, -.1, .05), (0, -.1, .9), "root"), "arm.R": ((-.27, .05, .05), (-.27, .05, .9), "root"), "arm.L": ((.28, .06, .05), (.28, .06, .9), "root"), "head": ((0, -.38, 1.463), (0, -.38, 1.56), "body"), "mouth": ((-.27, -.20, 1.264), (-.27, -.20, 1.36), "arm.R"), "leg.L": ((.28, -.20, 1.33), (.28, -.20, 1.43), "arm.L"), "brow": ((-.27, -.06, 1.47), (-.27, -.06, 1.57), "arm.R"), "eye.L": ((0, -.25, 1.65), (0, -.25, 1.75), "body"), "eye.R": ((.28, -.05, 1.53), (.28, -.05, 1.63), "arm.L"), "leg.R": ((0, 0, 0), (0, 0, .1), "root")}
    def w_(a, z, mm, hoch=0.):
        def g(t):
            d = {}
            for i, b in enumerate(("arm.R", "body", "arm.L")): u = T_(t) * (1 if z == 1 else 2) + i * 2.1; d[b] = {"r": (a * .5 * C(u), a * S(u), 0), "l": (0, 0, hoch * abs(S(u / 2 if False else u)))}
            for i, b in enumerate(("mouth", "head", "leg.L")): o = mm * abs(S(T_(t) * 3 + i * 1.3)); d[b] = {"s": (1 + .25 * o, 1, 1 + 1.1 * o)}
            b = 1 - .92 * max(0, 1 - abs(t - .6) / .05); d["eye.L"] = {"s": (1, 1, b)}; d["eye.R"] = {"s": (1, 1, 1 - .92 * max(0, 1 - abs(t - .3) / .05))}; d["brow"] = {"s": (1, 1, 1 - .92 * max(0, 1 - abs(t - .8) / .05))}; return d
        return g
    f.fertig("volk31", B_, [("idle-loop", 2.4, w_(2.5, 1, 0)), ("talk-loop", 1.2, w_(7, 1, 1)), ("wave-loop", .9, w_(13, 1, .6)), ("jubel-loop", .7, w_(9, 1, 1, .22)), ("sorge-loop", 1.8, w_(4, 1, .25)), ("walk-loop", .62, w_(10, 1, 0, .08))])
def krake_(name, farbe, deko, k=1.):
    """kleine Gummikrake: grosser Kopf, acht Arme, Saugnaepfe"""
    f = Figur(); A = f.add; G = Q_(farbe); H = Q_("creme"); kf = (0, 0, .60); kr = (.33, .31, .34); o = sphere("kf", kf, kr, G, 36, 26); [setattr(v.co, "z", v.co.z if v.co.z > .5 else .5 + (v.co.z - .5) * .7) for v in o.data.vertices]; A(o, "head"); F = auge_flaeche(kf, kr)
    for s in (-1, 1): auge(f, (s * .12, F(.12, .62) + .022, .62), .098, "head", "braun", G, .24, (-s * .010, 0)); A(tube("br", [(s * .06, F(.06, .76) - .012, .755), (s * .13, F(.13, .775) - .012, .775), (s * .20, F(.20, .76) - .004, .75)], [.010, .016, .007], A_("braun"), 7), "brow"); A(sphere("bk", (s * .225, F(.225, .52) + .004, .515), (.045, .018, .032), Q_("pink"), 14, 8), "head")
    A(sphere("mu", (0, F(0, .50) - .004, .495), (.040, .018, .022), A_("rot"), 16, 10), "mouth")
    for i in range(8):
        a = math.tau * (i + .5) / 8 - PI / 2; d = Vector((C(a), S(a), 0)); n = "b%d" % i; P, q = fein([d * .18 + Vector((0, 0, .40)), d * .36 + Vector((0, 0, .22)), d * .52 + Vector((0, 0, .06)), d * .68 + Vector((0, 0, .05)), d * .74 + Vector((0, 0, .14))], [.095, .075, .058, .042, .022], 5); A(tube("ar", P, q, G, 12), n)
        for j in range(4): p = d * (.50 + .065 * j) + Vector((0, 0, .025 + .012 * j)); A(torus("sn", p, .020 - .002 * j, .007, H, 10, 5), n)
    deko(f, A); B_ = {"root": ((0, 0, 0), (0, 0, .15), None), "body": ((0, 0, .25), (0, 0, .4), "root"), "head": ((0, 0, .40), (0, 0, .8), "body"), "brow": ((0, -.3, .77), (0, -.3, .87), "head"), "mouth": ((0, -.3, .495), (0, -.3, .56), "head"), "eye.L": ((.12, -.3, .62), (.12, -.3, .7), "head"), "eye.R": ((-.12, -.3, .62), (-.12, -.3, .7), "head")}
    for i in range(8): a = math.tau * (i + .5) / 8 - PI / 2; B_["b%d" % i] = ((C(a) * .20, S(a) * .20, .36), (C(a) * .6, S(a) * .6, .08), "body")
    def ar(t, k_, ph, hoch=0., z=1):
        d = {}
        for i in range(8): a = math.tau * (i + .5) / 8 - PI / 2; u = T_(t) * z + i * ph; w = -hoch + k_ * S(u); d["b%d" % i] = {"r": (-S(a) * w * -1, -C(a) * w * 1, 0)}
        return d
    bl = lambda t: {"eye.L": {"s": (1, 1, 1 - .92 * max(0, 1 - abs(t - .5) / .04))}, "eye.R": {"s": (1, 1, 1 - .92 * max(0, 1 - abs(t - .5) / .04))}}
    f.fertig(name, B_, [("idle-loop", 2.2, lambda t: {**ar(t, 5, 1.3), "head": {"r": (0, 0, 7 * S(T_(t))), "s": (1 + .02 * S(T_(t)), 1, 1 - .02 * S(T_(t)))}, **bl(t)}), ("talk-loop", 1.0, lambda t: {**ar(t, 12, 1.3, 6), "head": {"r": (6 * S(T_(t) * 2), 6 * S(T_(t)), 0)}, "mouth": {"s": (1.1, 1, 1 + 1.6 * abs(S(T_(t) * 3)))}, **bl(t)}), ("wave-loop", .9, lambda t: {**ar(t, 6, 1.3), "b0": {"r": (0, 0, 0)}, "b6": {"r": (-30, 95 + 22 * S(T_(t) * 2), 0)}, "head": {"r": (0, 8 * S(T_(t)), 0)}, "mouth": {"s": (1.4, 1, 1.8)}}), ("jubel-loop", .7, lambda t: {**ar(t, 16, .8, 52), "root": {"l": (0, 0, .36 * abs(S(PI * t)))}, "mouth": {"s": (1.5, 1, 2.4)}, "head": {"s": (1 + .05 * C(T_(t)), 1, 1 - .07 * C(T_(t)))}}),
        ("trommel-loop", .952, lambda t: {**ar(t, 3, 1.3), **{"b%d" % i: {"r": (S(math.tau * (i + .5) / 8 - PI / 2) * (w_ := 48 + 30 * S(T_(t) * 2 + ph)), -C(math.tau * (i + .5) / 8 - PI / 2) * w_, 0)} for i, ph in ((0, 0), (7, PI))}, "head": {"r": (7 * S(T_(t) * 2), 0, 9 * S(T_(t)))}, "body": {"l": (0, 0, .03 * abs(S(T_(t) * 2)))}, "mouth": {"s": (1.2, 1, 1.9)}}), ("sorge-loop", 1.6, lambda t: {**ar(t, 4, .9, 8), "head": {"r": (12, 0, 12 * S(T_(t)))}, "brow": {"l": (0, 0, .03)}}), ("walk-loop", .7, lambda t: {**ar(t, 16, 1.57), "root": {"l": (0, 0, .04 * abs(S(T_(t))))}}), ("schwimm-loop", 1.0, lambda t: {**ar(t, 0, 0, 0), **{"b%d" % i: {"r": (S(math.tau * (i + .5) / 8 - PI / 2) * -(26 + 34 * S(T_(t))), C(math.tau * (i + .5) / 8 - PI / 2) * (26 + 34 * S(T_(t))), 0)} for i in range(8)}, "root": {"l": (0, 0, .12 * S(T_(t) - 1))}, "head": {"s": (1 - .05 * S(T_(t)), 1 - .05 * S(T_(t)), 1 + .09 * S(T_(t)))}})]); reset()
def kraken():
    def pips(f, A): A(lathe("mu", [(.20, .86), (.215, .90), (.20, .97), (.12, 1.03), (0, 1.05)], WE(), 30), "head"); A(torus("mb", (0, 0, .875), .212, .026, A_("blau"), 30, 7), "head"); [A(tube("bd", [(.0, .22, .87), (s * .06, .30, .80), (s * .09, .32, .70)], [.02, .018, .008], A_("blau"), 6), "head") for s in (-1, 1)]; A(sphere("bo", (0, 0, 1.06), .035, A_("rot"), 12, 8), "head")      # Matrosenmuetze
    def paps(f, A): [A(M(torus("br", (0, 0, 0), .115, .014, A_("rot"), 26, 7), T(s * .122, -.335, .62) @ Rx(PI / 2)), "head") for s in (-1, 1)]; A(tube("bs", [(-.02, -.345, .63), (.02, -.345, .63)], .011, A_("rot"), 6), "head"); A(tube("lo", [(0, 0, .92), (.02, -.03, 1.0), (.08, -.02, 1.02)], [.03, .02, .006], Q_("gras"), 7), "head")
    def pups(f, A): [A(o, "head") for s in (-1, 1) for o in (M(flosse([(0, 0, 0), (.17, 0, .10), (.19, 0, 0), (.17, 0, -.10)], Q_("gelb"), .035), T(.10, -.05, .935) @ (Rz(0) if s > 0 else Rz(PI))),)]; A(sphere("sk", (.10, -.05, .935), .04, Q_("gelb"), 12, 8), "head")
    def pops(f, A): A(torus("sr", (0, 0, .33), .40, .075, WE(), 34, 11), "body"); [A(tube("ss", [(C(a + t) * .40, S(a + t) * .40, .33) for t in np.linspace(-.26, .26, 6)], .080, A_("rot"), 11, False), "body") for a in np.arange(4) * PI / 2]
    def peps(f, A): A(M(torus("ta", (0, 0, 0), .115, .020, SW(), 24, 8), T(-.122, -.332, .62) @ Rx(PI / 2)), "head"); A(M(torus("ta", (0, 0, 0), .115, .020, SW(), 24, 8), T(.122, -.332, .62) @ Rx(PI / 2)), "head"); A(torus("tb", (0, 0, .64), .325, .018, SW(), 34, 6), "head"); A(tube("sc", [(.33, -.02, .56), (.38, -.10, .70), (.37, -.06, 1.05)], .024, A_("orange"), 9), "head")      # Schnorchel
    for n, c, d in (("krake0", "orange", pips), ("krake1", "tuerkis", paps), ("krake2", "rosa", pups), ("krake3", "gras", pops), ("krake4", "lila", peps)): krake_(n, c, d)
def schnecke():
    """Posthornschnecke: Gehaeuse wie ein altes Horn, Briefträgermuetze"""
    f = Figur(); A = f.add; HA = Q_("creme"); GE = A_("orange")
    P, q = fein([(0, .62, .05), (0, .35, .10), (0, .0, .12), (0, -.22, .22), (0, -.32, .48), (0, -.30, .78)], [.05, .17, .22, .20, .155, .17], 5); ko = tube("ko", P, q, HA, 22); [setattr(v.co, "z", max(0., v.co.z)) for v in ko.data.vertices]; A(ko, "body"); so = sphere("so", (0, .12, .03), (.27, .62, .06), Q_("koralle"), 28, 10); [setattr(v.co, "z", max(0., v.co.z)) for v in so.data.vertices]; A(so, "body")
    sp = []; r_ = []
    for i in range(70): a = i * .20; d = .46 * math.exp(-a * .105); sp.append((.10 * (1 - math.exp(-a * .2)) * .6, .22 + C(a + 2.4) * d, .62 + S(a + 2.4) * d)); r_.append(.225 * math.exp(-a * .105))
    A(tube("ge", sp, r_, GE, 22), "haus"); [A(tube("gs", [Vector(sp[i]) + Vector((s * r_[i] * .96, 0, 0)) for i in range(0, 62, 2)], [max(.006, r_[i] * .10) for i in range(0, 62, 2)], A_("braun"), 6), "haus") for s in (-1, 1)]
    kf = (0, -.34, .86); kr = (.20, .19, .17); A(sphere("kf", kf, kr, HA, 28, 20), "head"); F = auge_flaeche(kf, kr); A(tube("mu", [(-.07, F(.07, .81) - .010, .812), (0, F(0, .80) - .012, .795), (.07, F(.07, .81) - .010, .812)], .015, A_("rot"), 8), "mouth")
    for s in (-1, 1): A(tube("st", [(s * .08, -.33, .98), (s * .12, -.37, 1.14), (s * .13, -.38, 1.22)], [.034, .027, .032], HA, 10), "head"); auge(f, (s * .13, -.395, 1.29), .085, "head", "braun", HA, .34, (-s * .008, 0), dr=.85); A(tube("fu", [(s * .09, F(.09, .78), .775), (s * .16, -.58, .70)], [.02, .012], HA, 7), "head"); A(tube("br", [(s * .07, -.47, 1.395), (s * .13, -.475, 1.415), (s * .19, -.44, 1.395)], [.009, .014, .006], A_("braun"), 7), "brow")
    A(lathe("mz", [(.15, .99), (.165, 1.0), (.16, 1.06), (.17, 1.10), (.10, 1.13), (0, 1.135)], A_("blau"), 28, (0, -.31, 0)), "head"); sc = sphere("ms", (0, -.47, 1.005), (.12, .10, .012), SW(), 20, 8); A(sc, "head"); A(M(schrift("POST", .065, A_("gelb"), .006, 0, "Londrina"), T(0, -.482, 1.055)), "head")
    ta = rb((.27, .02, .22), (.12, .38, .28), A_("blau"), .03); A(ta, "body"); A(tube("tg", [(.24, .0, .48), (.0, -.20, .60), (-.24, -.1, .40)], .018, A_("blau"), 7), "body"); A(rb((.335, .02, .36), (.012, .30, .10), A_("himmel"), .004), "body"); [A(M(rb((0, 0, 0), (.02, .22, .15), WE(), .004), T(.27 + .02 * i, .02 + .03 * i, .40 + .02 * i) @ Rx(.12 * i - .1)), "body") for i in (0, 1)]
    for s, n in ((1, ".L"), (-1, ".R")): P, q = fein([(s * .17, -.22, .44), (s * .28, -.30, .40), (s * .30, -.42, .46)], [.045, .038, .05], 4); A(tube("ar", P, q, HA, 10), "arm" + n)
    B_ = knochen((.20, .60), .70, (.17, .44), .40, (.1, .1), (.13, -.46, 1.29), (-.52, .80), 1.41); B_["haus"] = ((0, .22, .2), (0, .22, .7), "body")
    f.fertig("volk32", B_, [(n, d, (lambda fn: lambda t: {**fn(t), "haus": {"r": (3 * S(T_(t) + 1), 4 * S(T_(t)), 0)}})(fn)) for n, d, fn in leute(.55, hub=.04)])
def pferdchen():
    """Seepferdchen Kurt: Gummi, Ringelschwanz, Krawatte"""
    f = Figur(); A = f.add; G = Q_("gelb"); H = Q_("creme"); O_ = Q_("orange")
    P, q = fein([(0, .0, 1.10), (0, -.06, .86), (0, -.02, .60), (0, .10, .38), (0, .08, .18), (0, -.08, .08), (0, -.19, .16), (0, -.14, .27), (0, -.05, .23)], [.115, .175, .18, .125, .085, .060, .045, .032, .018], 6); A(tube("ko", P, q, G, 20), "body")
    for i in range(7): z = .50 + i * .085; k = np.interp(z, (.38, .60, .86, 1.10), (.125, .18, .175, .115)); y = np.interp(z, (.38, .60, .86, 1.10), (.10, -.02, -.06, .0)); A(torus("ri", (0, y, z), k * .985, .016, O_, 28, 6), "body")
    kf = (0, -.06, 1.34); kr = (.175, .20, .175); A(sphere("kf", kf, kr, G, 28, 20), "head"); A(tube("hl", [(0, 0, 1.08), (0, -.01, 1.24)], [.115, .12], G, 16), "head"); A(tube("sn", [(0, -.20, 1.30), (0, -.38, 1.25), (0, -.45, 1.235), (0, -.47, 1.23)], [.085, .060, .075, .060], G, 16), "head"); F = auge_flaeche(kf, kr); A(M(torus("mu", (0, 0, 0), .034, .014, A_("rot"), 16, 7), T(0, -.475, 1.23) @ Rx(PI / 2 - .2)), "mouth")
    for s in (-1, 1): auge(f, (s * .105, F(.105, 1.385) + .030, 1.385), .080, "head", "blau", G, .30, (-s * .006, 0), dr=.75); A(tube("br", [(s * .05, -.235, 1.475), (s * .11, -.24, 1.495), (s * .17, -.195, 1.475)], [.008, .014, .006], A_("braun"), 7), "brow")
    for i in range(6): a = -.5 + i * .42; A(M(flosse([(-.035, 0, 0), (.035, 0, 0), (.0, 0, .12)], O_, .03), T(0, -.06 + .17 * S(a), 1.34 + .165 * C(a)) @ Rx(-a) @ Rz(PI / 2)), "head")
    rf = flosse([(0, .14, .92), (0, .34, .96), (0, .40, .78), (0, .34, .60), (0, .15, .58)], O_, .025); A(rf, "flosse"); A(M(flosse([(-.032, 0, 0), (.032, 0, 0), (.055, 0, -.24), (0, 0, -.32), (-.055, 0, -.24)], A_("blau"), .02), T(0, -.235, 1.02) @ Rx(.16)), "body"); A(sphere("kn", (0, -.215, 1.03), (.04, .028, .034), A_("blau"), 12, 8), "body"); A(torus("kg", (0, -.005, 1.05), .135, .020, WE(), 26, 7), "body")
    for s, n in ((1, ".L"), (-1, ".R")): A(M(flosse([(0, 0, .05), (s * .16, 0, .10), (s * .26, -.02, .0), (s * .22, -.02, -.13), (s * .06, 0, -.10)], O_, .035), T(s * .14, -.08, .90)), "arm" + n)
    B_ = knochen((.35, 1.0), 1.12, (.14, .92), .80, (.1, .1), (.105, -.25, 1.385), (-.47, 1.23), 1.49); B_["flosse"] = ((0, .15, .76), (0, .40, .76), "body")
    f.fertig("volk33", B_, [(n, d, (lambda fn: lambda t: {**fn(t), "flosse": {"r": (0, 0, 16 * S(T_(t) * 3))}, "root": {**fn(t).get("root", {}), "l": (0, 0, .07 + .05 * S(T_(t)))}})(fn)) for n, d, fn in leute(.9)])
def garnele():
    """Putzerkrebs Fritz: rot-weisse Garnele mit Schuerze, Eimer und Buerste"""
    f = Figur(); A = f.add; R_ = A_("rot"); W_ = WE()
    P, q = fein([(0, -.02, 1.02), (0, .02, .80), (0, .08, .58), (0, .22, .38), (0, .40, .32), (0, .56, .38)], [.15, .19, .18, .15, .11, .06], 6)
    for i in range(0, len(P) - 3, 3): A(tube("se", P[i:i + 5], q[i:i + 5], R_ if (i // 3) % 2 else W_, 20), "body")
    [A(M(flosse([(0, 0, 0), (-.06, 0, .22), (.0, 0, .30), (.06, 0, .22)], R_, .03), T(0, .55, .38) @ Ry(a) @ Rx(-.5)), "schwanz") for a in (-.9, -.3, .3, .9)]
    kf = (0, -.07, 1.22); kr = (.20, .21, .20); A(sphere("kf", kf, kr, R_, 30, 20), "head"); A(tube("st", [(0, .10, 1.36), (0, -.05, 1.43), (0, -.24, 1.43), (0, -.40, 1.50)], [.05, .05, .03, .008], W_, 9), "head"); F = auge_flaeche(kf, kr)
    for s in (-1, 1): auge(f, (s * .11, F(.11, 1.27) + .012, 1.27), .083, "head", "gras", R_, .28, (-s * .008, 0), dr=.8); A(tube("an", fein([(s * .07, -.24, 1.33), (s * .22, -.44, 1.66), (s * .50, -.30, 1.86), (s * .80, .05, 1.72)], [.014, .011, .008, .004], 6)[0], [.011] * 19, W_, 6), "antenne") if False else None; Pa, qa = fein([(s * .07, -.24, 1.33), (s * .22, -.42, 1.64), (s * .48, -.28, 1.82), (s * .74, .04, 1.70)], [.014, .011, .008, .004], 6); A(tube("an", Pa, qa, W_, 6), "antenne"); A(tube("br", [(s * .05, F(.05, 1.375) - .015, 1.375), (s * .11, F(.11, 1.39) - .020, 1.390), (s * .17, F(.17, 1.37) - .010, 1.365)], [.009, .014, .006], A_("braun"), 7), "brow"); A(tube("sb", [(s * .03, F(.03, 1.13) - .01, 1.135), (s * .12, -.33, 1.10), (s * .17, -.35, 1.03)], [.016, .012, .005], W_, 7), "head")
    A(tube("mu", [(-.055, F(.055, 1.10) - .010, 1.105), (0, F(0, 1.09) - .012, 1.090), (.055, F(.055, 1.10) - .010, 1.105)], .015, A_("rosa"), 8), "mouth")
    sz = netzgitter(14, 8, lambda u, v: ((u - .5) * (.34 + .10 * v), np.interp(.94 - .44 * v, (.50, .58, .80, .94), (-.10, -.11, -.18, -.16)) - .022 + .10 * (abs(u - .5) * 2) ** 2, .94 - .44 * v), A_("himmel")); mod(sz, "SOLIDIFY", thickness=.015); A(sz, "body"); A(rb((0, -.165, .60), (.18, .02, .13), A_("blau"), .006), "body")
    for s, n in ((1, ".L"), (-1, ".R")):
        P, q = fein([(s * .15, -.03, .92), (s * .32, -.08, .80), (s * .36, -.24, .74)], [.045, .038, .045], 4); A(tube("ar", P, q, R_ if s > 0 else W_, 10), "arm" + n); A(sphere("hd", (s * .36, -.27, .74), (.06, .07, .06), W_, 14, 10), "arm" + n)
        for i, (y, z) in enumerate(((.0, .62), (.10, .52), (.20, .42))): P, q = fein([(s * .12, y, z), (s * .30, y - .03, z - .12), (s * .34, y - .02, .02)], [.032, .028, .012], 4); A(tube("be", P, q, W_ if i % 2 else R_, 8), "leg" + n)
    A(tube("bs", [(-.36, -.27, .58), (-.36, -.27, 1.18)], .018, D("natur"), 8), "arm.R"); A(rb((-.36, -.27, 1.16), (.10, .22, .06), A_("blau"), .015), "arm.R"); [A(tube("bo", [(-.36 + x, -.27 + y, 1.21), (-.36 + x * 1.2, -.27 + y * 1.15, 1.30)], .010, A_("gelb"), 4), "arm.R") for x in (-.03, .03) for y in np.linspace(-.09, .09, 6)]
    A(lathe("ei", [(0, .42), (.10, .42), (.135, .62), (.14, .64), (.12, .64), (.11, .58), (0, .58)], A_("gelb"), 22, (.36, -.30, 0)), "arm.L"); A(tube("eg", [(.24, -.30, .62), (.30, -.30, .72), (.36, -.30, .755), (.42, -.30, .72), (.48, -.30, .62)], .009, A_("alu"), 6), "arm.L"); [A(sphere("sh", (.36 + C(a) * .06, -.30 + S(a) * .06, .625), .042, W_, 10, 7), "arm.L") for a in np.arange(5) * 1.26]
    B_ = knochen((.45, 1.0), 1.06, (.14, .92), .74, (.14, .55), (.11, -.25, 1.27), (-.26, 1.10), 1.385); B_["antenne"] = ((0, -.20, 1.34), (0, -.30, 1.5), "head"); B_["schwanz"] = ((0, .48, .36), (0, .66, .44), "body")
    f.fertig("volk34", B_, [(n, d, (lambda fn: lambda t: {**fn(t), "antenne": {"r": (6 * S(T_(t) * 2), 0, 5 * C(T_(t)))}, "schwanz": {"r": (10 * S(T_(t) * 2), 0, 0)}})(fn)) for n, d, fn in leute(.8)])
if __name__ == "__main__": haupt(globals())
