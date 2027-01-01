"""Filterwerk hinter der Nordwand vom Aquarialand.  blender -b --python aqua_filter.py -- tor halle maschinen schwamm langrohr rohrpost"""
import os, sys, bmesh; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aqua_stoff import *
from aqua import platte_
from aqua_burg import schneide, BU, stueck
from aqua_wald import B_, rahmen, verschmolzen, kugelschlauch, sieb
import aqua_wege as wg
from zirkus import schrift
from cyber_figuren import rb
from cyber_teile import q_
J = Rx(PI / 2)                                                                  # Achse nach vorn (-y), zum Becken hin
ST = "messing rahmen rot gelb weiss nacht grau tuerkis kupfer".split()
NE = lambda n: mat("neon_" + n, (1, .6, .2), 0, .2, 2.)
def stoffe(): reset(); return [A_(n) for n in ST]
def mutter(c, r, m, d=.16): return M(lathe("mu", [(0, 0), (r, 0), (r, d), (r * .8, d * 1.3), (0, d * 1.3)], m, 6), T(*c) @ J)
def tor():
    """Grosses Rad und Klappe davor. Ursprung = Mitte vom Loch, y = 0 ist die Scheibe"""
    MS, RA, RO, GE, WE, NA, GR, TU, KU = stoffe(); ps = [M(lathe("rg", [(10.3, -.1), (10.3, .45), (10.0, .9), (8.7, 1.0), (7.2, .96), (6.9, .7), (6.9, -4.9), (7.6, -4.9), (7.6, -5.3), (6.6, -5.3)], RA, 84), J), M(torus("rn", (0, 0, 1.0), 9.75, .13, MS, 84, 10), J), M(torus("ri", (0, 0, .78), 7.02, .12, MS, 84, 10), J)]
    for i in range(24): a = math.tau * (i + .5) / 24; ps.append(mutter((C(a) * 9.35, -.92, S(a) * 9.35), .26, MS))
    for i in range(6):                                                          # Rollen, auf denen der Radkranz laeuft
        a = math.tau * (i + .25) / 6; c = (C(a) * 8.72, -1.0, S(a) * 8.72); ps += [M(lathe("ro", [(0, 0), (.20, 0), (.20, .22), (.44, .22), (.44, .34), (.36, .44), (.36, .78), (.44, .88), (.44, 1.0), (.15, 1.0), (.15, 1.16), (0, 1.16)], MS, 26), T(*c) @ J)]
    for s in (-1, 1): ps.append(rb((s * 9.2, -.55, -9.0), (2.6, 1.5, 3.2), RA, .25))                                          # Fuesse
    for x in (-3.6, 3.6): ps.append(rb((x, -.72, 8.9), (.5, .4, 2.6), RA, .06))
    ps += [rb((0, -.9, 10.9), (11.6, .5, 2.3), A_("nacht"), .16), rb((0, -1.1, 11.08), (11.2, .18, 1.94), WE, .08), M(schrift("FILTERWERK", 2.5, RO, .05, .012), T(0, -1.22, 12.05))] + [mutter((x, -1.2, 12.05), .13, MS, .08) for x in (-5.3, 5.3)]
    fertig("torrahmen", ps, True, (), 2.0, 14, None)
    # Radkranz mit acht Schaufeln; dreht sich im Uhrzeigersinn, von vorn gesehen
    MS, RA, RO, GE, WE, NA, GR, TU, KU = stoffe(); ps = [M(lathe("kr", [(7.55, .0), (8.15, .0), (8.22, .10), (8.22, .62), (8.15, .72), (7.55, .72), (7.48, .62), (7.48, .10), (7.55, .0)], RO, 84), T(0, -1.35, 0) @ J), M(torus("kn", (0, 0, .74), 7.85, .07, WE, 84, 8), T(0, -1.35, 0) @ J)]
    for i in range(8):
        a = math.tau * i / 8; K = Matrix.Rotation(-a, 4, "Y"); q = []; ro = 1.05; n = 16
        v = [(ro * f * C(b), y, ro * f * S(b)) for y in (-2.0, -4.2) for f in (1., .84) for b in np.linspace(0, PI, n + 1)]; k = n + 1; f = []
        for j in range(n): f += [(j, j + 1, 2 * k + j + 1, 2 * k + j), (k + j, 3 * k + j, 3 * k + j + 1, k + j + 1), (j, k + j, k + j + 1, j + 1), (2 * k + j, 2 * k + j + 1, 3 * k + j + 1, 3 * k + j)]
        f += [(0, 2 * k, 3 * k, k), (n, k + n, 3 * k + n, 2 * k + n)]; o = obj("sc", v, f, GE); mod(o, "BEVEL", width=.035, segments=2, limit_method="ANGLE"); aussen_(o); q.append(o)
        bo = M(lathe("bo", [(0, 0), (1.03, 0), (1.03, .12), (0, .12)], GE, 2 * n, arc=PI), T(0, -2.0, 0) @ J); q.append(bo); q += [rb((0, -1.95, .55), (.5, .9, .5), RO, .1), M(torus("sr", (0, 0, 0), 1.0, .06, RO, 24, 7), T(0, -4.18, 0) @ J) if False else rb((0, -3.1, .90), (1.0, 1.9, .22), RO, .07)]
        ps += [M(o, K @ T(9.15, 0, 0) @ Matrix.Rotation(PI, 4, "Y")) for o in q]                                      # offene Seite zeigt gegen die Laufrichtung
    for i in range(8):                                                          # weisse Pfeile auf dem Kranz
        a = math.tau * (i + .5) / 8; K = Matrix.Rotation(-a, 4, "Y") @ T(7.85, -2.13, 0); ps.append(M(obj("pf", [(-.20, 0, .45), (.20, 0, .45), (.20, 0, -.1), (.42, 0, -.1), (0, 0, -.62), (-.42, 0, -.1), (-.20, 0, -.1)], [(0, 6, 5, 4, 3, 2, 1)], WE, False), K))
    fertig("torrad", ps, False, (), .8, 14, None)
    # Klappe: acht Blaetter, jedes haengt am Rand; Ursprung am Scharnier, Spitze zeigt zur Mitte (-z)
    MS, RA, RO, GE, WE, NA, GR, TU, KU = stoffe(); h = PI / 8 - .006; R = 6.82; q = [(S(h * s) * r - 0, C(h * s) * r - R) for r, s in ((.10, -1), (R, -1), (R * 1.0, -.5), (R, 0), (R, .5), (R, 1), (.10, 1))]
    v = [(x, y, z) for y in (-.10, .10) for x, z in q]; n = len(q); o = obj("bl", v, [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(i, n + i, n + (i + 1) % n, (i + 1) % n) for i in range(n)], A_("kupfer")); mod(o, "BEVEL", width=.04, segments=2); aussen_(o); ps = [o]
    for s in (-1, 1):
        for y in (-.16,): ps.append(tube("ri", [(s * S(h) * .80 * .9, y, .9 - R), (s * S(h) * R * .80, y, -.5)], [.05, .10], MS, 8))
    ps += [rb((0, -.14, -1.1), (3.6, .12, .30), MS, .05), rb((0, -.14, -3.4), (1.6, .12, .26), MS, .05), M(lathe("sh", [(0, -1.9), (.20, -1.9), (.20, 1.9), (0, 1.9)], MS, 16), Matrix.Rotation(PI / 2, 4, "Y"))] + [mutter((x, -.10, z), .10, MS, .07) for x, z in ((-1.9, -.5), (0, -.5), (1.9, -.5), (0, -2.3), (0, -4.4))]
    fertig("torblatt", ps, True, (), .8, 14, None)
def aussen_(o):
    bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free()
LO = [(-10, 11, 6.95, "s"), (-10, 12, 4.7, "n"), (-93, 5, 2.5, "w")]                # Loecher: laengs, Hoehe, Radius, Wand
def halle():
    """Filterhalle: Kasten aus dunklem Kunststoff mit Rippen, Laufsteg-Streifen und Rohren. Spielkoordinaten"""
    NA = A_("kessel"); RA = A_("rahmen"); TU = A_("tuerkis"); WE = A_("weiss"); KU = A_("kupfer"); MS = A_("messing"); GR = A_("grau")
    X0, X1, Z0, Z1, H = -60., 40., -134., -84.2, 30.; W = []
    wa = {"s": platte_("ws", X0 - 1, X1 + 1, -1, H + 1, Z1, Z1 + .8, NA), "n": platte_("wn", X0 - 1, X1 + 1, -1, H + 1, Z0 - 1.2, Z0, NA), "w": platte_("ww", X0 - 1.2, X0, -1, H + 1, Z0, Z1, NA), "o": platte_("wo", X1, X1 + 1.2, -1, H + 1, Z0, Z1, NA)}
    for l, y, r, w in LO:
        k = lathe("k", [(0, -4), (r, -4), (r, 4), (0, 4)], NA, 48); M(k, (T(l, -(Z1 + .4) if w == "s" else -(Z0 - .6), y) @ J) if w in "sn" else (T(X0 - .6, -l, y) @ Ry(PI / 2))); schneide(wa[w], k)
    bd = platte_("bd", X0 - 1, X1 + 1, -1.2, 0, Z0 - 1, Z1 + .8, GR); de = platte_("de", X0 - 1, X1 + 1, H, H + 1.2, Z0 - 1, Z1 + .8, RA); W = list(wa.values()) + [bd, de]; kol = []
    for o in W: q = o.copy(); q.data = o.data.copy(); bpy.context.scene.collection.objects.link(q); q.name = o.name + "-colonly"; kol.append(q)
    ps = W; frei = lambda w, l, y, r: all(w != b or math.hypot(l - a, y - h) > q + r for a, h, q, b in LO)
    for y0, y1, m, d in ((0, 3.0, TU, .16), (3.0, 3.3, WE, .20), (9.6, 10.3, RA, .34), (19.6, 20.3, RA, .34), (29.2, 30, RA, .5)):                # Sockel, Linie, Gurte rundum
        for w in "snwo":
            a, b = (X0, X1) if w in "sn" else (Z0, Z1); n = int((b - a) / 2)
            for i in range(n):
                l0 = a + (b - a) * i / n; l1 = a + (b - a) * (i + 1) / n
                if not frei(w, (l0 + l1) / 2, (y0 + y1) / 2, 1.9 if m is RA else 1.1): continue
                ps.append(platte_("g", *((l0, l1) if w in "sn" else ((X0, X0 + d) if w == "w" else (X1 - d, X1))), y0, y1, *(((Z1 - d, Z1) if w == "s" else (Z0, Z0 + d)) if w in "sn" else (l0, l1)), m))
    for w in "snwo":                                                            # Rippen
        a, b = (X0, X1) if w in "sn" else (Z0, Z1); n = 10 if w in "sn" else 5
        for i in range(n + 1):
            l = a + (b - a) * i / n; g = [0, 30]
            for p, h, q, b_ in LO:
                if b_ == w and abs(p - l) < q + 1: g = [h + q + 1.2, 30]
            ps.append(platte_("r", *((l - .35, l + .35) if w in "sn" else ((X0, X0 + .6) if w == "w" else (X1 - .6, X1))), *g, *(((Z1 - .6, Z1) if w == "s" else (Z0, Z0 + .6)) if w in "sn" else (l - .35, l + .35)), RA, .08, 2))
    for i in range(1, 10): x = X0 + 10 * i; ps.append(platte_("tr", x - .3, x + .3, 29.0, 30, Z0, Z1, RA))
    for l, y, r, w in LO[1:]:                                                    # Kranz um die beiden anderen Durchgaenge
        K = (T(l, -Z0, y) @ J) if w == "n" else (T(X0, -l, y) @ Ry(PI / 2)); ps.append(M(lathe("kr", [(r + 1.0, 0), (r + 1.0, .5), (r + .8, .7), (r + .1, .7), (r, .55), (r, -1.3)], RA, 60), K)); ps.append(M(torus("km", (0, 0, .66), r + .45, .10, MS, 60, 8), K)); ps += [M(lathe("mu", [(0, .7), (.18, .7), (.18, .84), (0, .86)], MS, 6), K @ T(C(a) * (r + .55), S(a) * (r + .55), 0)) for a in np.arange(12) * math.tau / 12 + .13]
    L = [([(-59.2, 16, -86), (-59.2, 16, -98), (-59.2, 16, -132.9), (-40, 16, -133.1), (-24, 16, -133.1), (-24, 22, -133.1), (-24, 29.5, -133.1)], .42, KU), ([(-59.0, 14.6, -86), (-59.0, 14.6, -132.7), (-44, 14.6, -132.9), (-44, .2, -132.9)], .34, GR), ([(39.2, 24, -86), (39.2, 24, -132), (39.2, 12.5, -132.8), (39.2, .2, -132.8)], .46, KU),
         ([(4, 13, -133.1), (20, 13, -133.1), (20, 5, -133.1), (20, .2, -133.1)], .36, MS), ([(38, 21, -85), (12, 21, -85), (12, 29.6, -85)], .40, GR), ([(-58, 24, -85), (-28, 24, -85), (-28, 12, -85), (-28, .2, -85)], .44, KU)]
    for P, r, m in L:
        q = [B_(P[0])]
        for a, b, c in zip(P, P[1:], P[2:]): A, B, C_ = B_(a), B_(b), B_(c); u = (A - B).normalized(); w = (C_ - B).normalized(); g = r * 2.4; q += [B + u * g * (1 - t) ** 2 + w * g * t ** 2 for t in np.linspace(0, 1, 7)]
        q.append(B_(P[-1])); ps.append(tube("rl", q, r, m, 16)); s = 0.
        for a, b in zip(q, q[1:]):
            l = (b - a).length; d = (b - a).normalized()
            if l < 4: continue
            for t in np.arange(1.5, l - 1, 5.0): ps.append(M(lathe("fl", [(r, 0), (r * 1.5, 0), (r * 1.5, .12), (r * 1.06, .14), (r * 1.5, .16), (r * 1.5, .28), (r, .28)], m, 18), Matrix.Translation(a + d * t) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4()))
    fertig("filterhalle", ps, False, kol, 3.0, 12, None)
def maschinen():
    """Pumpe, Filterpatrone im Glas, Manometer und Handrad"""
    MS, RA, RO, GE, WE, NA, GR, TU, KU = stoffe(); ps = [rb((0, 0, 0), (7.6, 4.2, .7), RA, .15)]                                                                # Pumpe: Motor links, Schnecke rechts
    K = T(-1.6, 0, 3.1) @ Ry(PI / 2); ps.append(M(lathe("mo", [(0, -2.0), (1.35, -2.0), (1.5, -1.85), (1.5, 1.7), (1.3, 1.9), (.5, 1.95), (.5, 2.5), (0, 2.5)], TU, 44), K)); ps += [M(rb((C(a) * 1.60, S(a) * 1.60, -1.55), (.34, .10, 3.0), TU, .03), K @ T(0, 0, 0) @ T(C(a) * 1.6, S(a) * 1.6, 0) @ Rz(a) @ T(-C(a) * 1.6, -S(a) * 1.6, 0)) for a in np.arange(24) * math.tau / 24]
    ps += [M(lathe("ha", [(1.0, -2.55), (1.45, -2.45), (1.5, -1.9)], RA, 40), K)] + [M(torus("gi", (0, 0, -2.52), r, .05, MS, 36, 7), K) for r in (.3, .62, .94)] + [M(tube("gs", [(C(a) * .1, S(a) * .1, -2.52), (C(a) * 1.05, S(a) * 1.05, -2.52)], .045, MS, 6), K) for a in np.arange(6) * PI / 3] + [rb((-1.6, s * .9, .7), (2.8, .5, 1.6), RA, .1) for s in (-1, 1)]
    sp = [(2.35 + .0, C(a) * (1.25 + .75 * a / math.tau), 3.1 + S(a) * (1.25 + .75 * a / math.tau)) for a in np.linspace(0, math.tau, 40)]; ps += [tube("sn", sp, [.75 + .55 * i / 39 for i in range(40)], RO, 20), M(lathe("sm", [(0, -.9), (1.35, -.9), (1.5, -.5), (1.5, .6), (1.1, .95), (.95, 1.9), (1.25, 1.95), (1.25, 2.25), (0, 2.25)], RO, 40), T(2.35, 0, 3.1) @ Ry(PI / 2)), tube("st", [(2.35, 2.0, 3.1), (2.35, 2.0, 7.4)], [1.3, 1.25], RO, 24), lathe("sf", [(1.25, 0), (1.7, 0), (1.7, .22), (1.3, .24), (1.7, .26), (1.7, .5), (1.25, .5)], RA, 30, (2.35, 2.0, 7.2)), rb((2.35, 0, .6), (1.6, 2.6, 1.4), RA, .12)]
    ps += [mutter((x, -1.9, .72), .01, MS) for x in ()] + [lathe("bo", [(0, 0), (.2, 0), (.2, .16), (0, .2)], MS, 6, (sx * 3.4, sy * 1.7, .7)) for sx in (-1, 1) for sy in (-1, 1)] + [rb((-1.6, -1.62, 3.9), (1.7, .12, .9), MS, .05), M(schrift("PUMPE", 1.5, NA, .03, .006), T(-1.6, -1.70, 4.35))]
    fertig("pumpe", ps, True, (), 1.6, 14, 0)
    MS, RA, RO, GE, WE, NA, GR, TU, KU = stoffe(); ps = [lathe("fu", [(0, 0), (3.1, 0), (3.1, .5), (2.8, .9), (2.8, 1.5), (0, 1.5)], RA, 56), lathe("de", [(0, 14), (2.8, 14), (2.8, 14.6), (2.5, 15.1), (1.2, 15.6), (.9, 15.7), (.9, 17.0), (0, 17)], RA, 56), lathe("gl", [(2.7, 1.4), (2.7, 14.1)], A_("glas_klar"), 56)]                # Patrone im Glas
    n = 44; v = [((2.05 if i % 2 else 1.66) * C(math.tau * i / (2 * n)), (2.05 if i % 2 else 1.66) * S(math.tau * i / (2 * n)), z) for z in (1.6, 13.9) for i in range(2 * n)]; fa = obj("fa", v, [(i, (i + 1) % (2 * n), 2 * n + (i + 1) % (2 * n), 2 * n + i) for i in range(2 * n)], A_("creme"), False); ps += [fa] + [lathe("kp", [(0, z), (2.2, z), (2.2, z + .3), (0, z + .3)], A_("orange"), 44) for z in (1.5, 7.6, 13.7)] + [torus("sp", (0, 0, z), 2.78, .14, MS, 56, 9) for z in (1.6, 13.9)]
    ps += [tube("zu", [(C(a) * 2.95, S(a) * 2.95, 1.2), (C(a) * 2.95, S(a) * 2.95, 14.3)], .11, MS, 10) for a in np.arange(6) * PI / 3]
    fertig("patrone", ps, False, [lathe("patrone-colonly", [(0, 0), (3.1, 0), (3.1, 17), (0, 17)], RA, 14)], 1.6, 14, 0)
    for nm, gross in (("manometer", 1.),):                                      # Rueckseite y = 0 an der Wand
        MS, RA, RO, GE, WE, NA, GR, TU, KU = stoffe(); ps = [M(lathe("ge", [(0, 0), (.95, 0), (1.02, .10), (1.02, .42), (.96, .50), (.86, .50), (.84, .36), (0, .36)], MS, 48), J), M(lathe("bl", [(0, .37), (.84, .37)], WE, 48), J), tube("an", [(0, -.2, -1.0), (0, -.2, -1.9)], .14, MS, 12)]; ps += [rb((C(a) * .68, -.385, S(a) * .68 - .06), (.05 if i % 3 else .07, .02, .14 if i % 3 else .2), A_("rot") if i > 7 else NA, .0) for i, a in enumerate(np.linspace(1.25 * PI, -.25 * PI, 11))]; a_ = stueck(ps, "gehaeuse", .5)
        ze = stueck([M(rb((0, 0, -.15), (.07, .03, .78), A_("rot"), .012), T(0, 0, 0)), M(lathe("na", [(0, 0), (.10, 0), (.10, .05), (0, .07)], NA, 16), J)], "zeiger", .2); ze.location = (0, -.42, 0); export(nm, [a_, ze])
    MS, RA, RO, GE, WE, NA, GR, TU, KU = stoffe(); ps = [M(torus("hr", (0, 0, .9), .95, .12, RO, 44, 12), J), M(lathe("na", [(0, .0), (.30, 0), (.30, .2), (.16, .3), (.16, .75), (.32, .8), (.32, 1.0), (0, 1.05)], MS, 24), J)] + [tube("sp", [(C(a) * .25, -.9, S(a) * .25), (C(a) * .9, -.9, S(a) * .9)], [.09, .07], RO, 9) for a in np.arange(5) * math.tau / 5 + .3]; fertig("handrad", ps, False, (), .5, 14, None)
def schwamm():
    """Filterschwamm mit Gaengen (filter2). Spielkoordinaten; die Wege stehen in aqua_wege"""
    O = B_(wg.SCHWAMM_O); AU = A_("schwamm_blau"); IN = A_("schwamm"); b = box("bl", tuple(O), (26, 20, 18), AU, 1.1, 3); mod(b, "REMESH", mode="VOXEL", voxel_size=.42); mod(b, "SMOOTH", factor=.5, iterations=4); displace(b, .22, 1.3, 5); b.data.materials.clear(); b.data.materials.append(AU)
    k = kugelschlauch(wg.SCHWAMM, 1.78, schritt=1.0)
    for w in wg.SCHWAMM_T: k += kugelschlauch(w, 1.66, schritt=1.0)
    k += [sphere("ka", B_(wg.SCHWAMM[-1]), (2.7, 2.7, 2.3), IN, 20, 12)]; I = verschmolzen(k, .26, IN, .6); displace(I, .20, 1.1, 8); schneide(b, I); mod(b, "DECIMATE", ratio=.42)
    bm = bmesh.new(); bm.from_mesh(b.data); [setattr(f, "smooth", True) for f in bm.faces]; bm.to_mesh(b.data); bm.free(); ps = [b]; r = random.Random(4); N = {}
    for idx, n, m, g0, g1 in ((0, 520, A_("nacht"), .10, .38), (1, 620, A_("schwarz"), .06, .26)):                                 # Poren: flache dunkle Mulden mit hellem Rand
        v, f = N.setdefault(m.name, ([], []))
        for p, nn in sieb(b, idx, n, 11 + idx):
            g = r.uniform(g0, g1) * r.uniform(.6, 1); t = nn.orthogonal().normalized(); u = nn.cross(t); k0 = len(v); e = r.uniform(.6, 1); v += [p + nn * .012 + (t * C(a) + u * S(a) * e) * g for a in np.arange(10) * math.tau / 10]; f.append(tuple(range(k0, k0 + 10)))
        ps.append(obj("po", v, f, m, False))
    ps += [platte_("ta", -54.6, -25.4, .0, 1.1, -121.6, -98.4, A_("rahmen"), .3, 3), platte_("tb", -53.9, -26.1, 1.1, 1.9, -120.9, -99.1, A_("messing"), .12, 2)]
    for x in (-50, -40, -30): ps.append(platte_("bu", x - .35, x + .35, 1.0, 20.9, -120.9, -120.3, A_("rahmen"), .1, 2)); ps.append(platte_("bo", x - .35, x + .35, 20.3, 20.9, -120.9, -99.1, A_("rahmen"), .1, 2))
    ps += [platte_("bv", x - .35, x + .35, 1.0, 20.9, -99.7, -99.1, A_("rahmen"), .1, 2) for x in (-50, -40)]
    fertig("filterschwamm", ps, True, (), 1.5, 14, None)
def langrohr():
    """Das lange Rohr (filter3): innen hohl, Stahl und Glas im Wechsel"""
    P = [B_(p) for p in wg.fein(wg.ROHR, 1.0)]; n = len(P); R = 3.0; m = 28; ps = []; kv, kf = [], []; je = 9; AL = A_("alu"); GL = A_("glas_tuerkis"); RA = A_("rahmen"); RO = A_("rot"); W = np.linspace(0, math.tau, m, endpoint=False)
    K = [[P[i] + (s * C(a) + u * S(a)) for a in W] for i in range(n) for d, s, u in [rahmen(P, i)]]
    def ring(i, r): return [P[i] + (q - P[i]) * r for q in K[i]]
    for s0 in range(0, n - 1, je):
        s1 = min(s0 + je, n - 1); glas = (s0 // je) % 3 == 1; v = []; f = []
        for i in range(s0, s1 + 1): v += ring(i, R) + ring(i, R + .18)
        for j in range(s1 - s0):
            for i in range(m): a = j * 2 * m; i1 = (i + 1) % m; b = a + 2 * m; f += [(a + i, b + i, b + i1, a + i1), (a + m + i, a + m + i1, b + m + i1, b + m + i)]
        ps.append(obj("st", v, f, GL if glas else AL))
        for i in ((s0, s1) if s1 == n - 1 else (s0,)): d, s, u = rahmen(P, i); ps.append(M(lathe("fl", [(R - .06, -.16), (R + .55, -.16), (R + .62, -.08), (R + .62, .08), (R + .55, .16), (R - .06, .16), (R - .06, -.16)], RA, 44), Matrix.Translation(P[i]) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4())); ps += [M(lathe("b", [(0, .16), (.13, .16), (.13, .27), (0, .29)], A_("messing"), 6), Matrix.Translation(P[i]) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4() @ T(C(a) * (R + .36), S(a) * (R + .36), 0)) for a in np.arange(12) * math.tau / 12]
        if glas: ps += [tube("gs", [P[i] + (K[i][q] - P[i]) * (R + .24) for i in range(s0, s1 + 1)], .09, RA, 7) for q in range(0, m, 7)]
    for i in range(n): kv += ring(i, R)
    for j in range(n - 1):
        for i in range(m): a = j * m; i1 = (i + 1) % m; kf.append((a + i, a + m + i, a + m + i1, a + i1))
    ki = obj("langrohr_i-colonly", kv, kf, AL); kv2 = [q for i in range(0, n, 2) for q in ring(i, R + .2)[::2]]; h = m // 2; ka = obj("langrohr_a-colonly", kv2, [(j * h + i, j * h + (i + 1) % h, (j + 1) * h + (i + 1) % h, (j + 1) * h + i) for j in range(len(kv2) // h - 1) for i in range(h)], AL)
    e = P[-1]; d = (P[-1] - P[-2]).normalized(); c = e + d * 3.0                                          # Endkammer mit Auslass
    ku = lathe("ku", [(4.4 * S(a), -4.4 * C(a)) for a in np.linspace(0, PI, 30)], AL, 48); M(ku, Matrix.Translation(c)); ki2 = lathe("ki", [(4.2 * S(a), -4.2 * C(a)) for a in np.linspace(0, PI, 30)], RA, 48); M(ki2, Matrix.Translation(c)); schneide(ku, ki2)
    k1 = tube("k1", [e - d * 2.0, c], R + .02, AL, 40); k2 = tube("k2", [c, c + Vector((0, 0, -6))], 1.75, AL, 30); schneide(ku, k1, k2); ps.append(ku); kk = ku.copy(); kk.data = ku.data.copy(); bpy.context.scene.collection.objects.link(kk); kk.name = "kammer-colonly"
    ps += [lathe("au", [(1.72, 0), (2.1, 0), (2.15, .1), (2.15, .5), (2.05, .6), (1.72, .6), (1.72, 0)], RO, 36, tuple(c + Vector((0, 0, -4.55)))), M(torus("kr", (0, 0, 0), 4.42, .16, RA, 60, 9), Matrix.Translation(c))]
    a = P[0]; da = (P[0] - P[1]).normalized(); ps.append(M(lathe("mu", [(R, 0), (R + .2, 0), (R + 1.1, 1.1), (R + 1.25, 1.1), (R + 1.1, .9), (R, -.1)], RO, 48), Matrix.Translation(a) @ da.to_track_quat("Z", "Y").to_matrix().to_4x4()))             # Trichter am Anfang
    for i in range(6, n - 2, 17):                                               # Haltebuegel zur naechsten Wand
        x, y, z = P[i]; q = max(((40 - x, (1, 0, 0), 40), (x + 60, (-1, 0, 0), -60), (134 - y, (0, 1, 0), 134)), key=lambda t: -t[0]); w = Vector(q[1]); l = q[0]
        if l < 14: ps += [tube("hb", [P[i] + w * (R + .1), P[i] + w * (l + .1)], .28, RA, 12), M(lathe("hf", [(0, 0), (1.0, 0), (1.0, .2), (.7, .4), (0, .4)], RA, 24), Matrix.Translation(P[i] + w * l) @ (-w).to_track_quat("Z", "Y").to_matrix().to_4x4())] if l > R + .4 else []
    fertig("langrohr", ps, False, [ki, ka, kk], 1.6, 12, None)
    reset(); AL = A_("alu"); RO = A_("rot"); GE = A_("gelb")                                                # Blech: deckt die untere Haelfte ab; Ursprung Rohrmitte, Stroemung kommt von -z (Spiel)
    v = []; q = [(C(a) * 2.95, S(a) * 2.95) for a in np.linspace(PI + .25, math.tau - .25, 22)]; n = len(q); o = obj("bl", [(x, y, z) for y in (-.14, .14) for x, z in q], [tuple(range(n))[::-1], tuple(range(n, 2 * n))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)], GE); aussen_(o); mod(o, "BEVEL", width=.05, segments=2)
    ps = [o, tube("ka", [(q[0][0], 0, q[0][1]), (q[-1][0], 0, q[-1][1])], .20, RO, 14)] + [rb((x, .0, -2.3), (.16, .42, 1.5), RO, .04) for x in (-1.1, 0, 1.1)]; fertig("blech", ps, True, (), .8, 14, None)
def an_(p, d): return Matrix.Translation(p) @ Vector(d).to_track_quat("Z", "Y").to_matrix().to_4x4()
def rohrpost():
    """Glasroehren fuer die Kapsel (filter4), Weichenkaefige, Auswurfklappen, Bahnhof und Ziel"""
    MS, RA, RO, GE, WE, NA, GR, TU, KU = stoffe(); P = [B_(p) for p in wg.fein(wg.POST, 1.0)]; R = 1.55; GL = A_("glas_klar"); ps = []; kol = []
    def strecke(Q, name):
        ps.append(tube("gl", Q, R, GL, 18, False)); s = 0.; kol.append(tube(name + "-colonly", Q[::2] + ([Q[-1]] if len(Q) % 2 == 0 else []), R + .05, GL, 8))
        for i in range(1, len(Q) - 1):
            s += (Q[i] - Q[i - 1]).length
            if s >= 3.4: s = 0.; ps.append(M(torus("ri", (0, 0, 0), R + .03, .085, MS, 20, 5), an_(Q[i], Q[i + 1] - Q[i - 1])))
        for w in (-.5, .5):                                                     # zwei Schienen unten
            q = []
            for i, p in enumerate(Q): d = (Q[min(i + 1, len(Q) - 1)] - Q[max(i - 1, 0)]).normalized(); x = d.cross(Vector((0, 0, 1))).normalized(); u = x.cross(d); q.append(p + x * w - u * (R - .17))
            ps.append(tube("sc", q[::2] + ([q[-1]] if len(q) % 2 == 0 else []), .055, RA, 5))
    strecke(P, "post")
    for i, m in enumerate(wg.WEICHEN):
        q = [B_(p) for p in wg.stummel(m)]; strecke(q[1:], "ab%d" % i); d = (q[1] - q[0]).normalized(); K = an_(q[0], d)
        for z in (-1.7, 1.9): ps.append(M(lathe("kr", [(R + .05, -.18), (R + .62, -.18), (R + .68, -.1), (R + .68, .1), (R + .62, .18), (R + .05, .18), (R + .05, -.18)], GE, 40), K @ T(0, 0, z)))
        ps += [M(tube("st", [(C(a) * (R + .5), S(a) * (R + .5), -1.7), (C(a) * (R + .5), S(a) * (R + .5), 1.9)], .10, RA, 9), K) for a in np.arange(6) * PI / 3 + .5]
        e = q[-1]; de = (q[-1] - q[-2]).normalized(); ps.append(M(torus("nr", (0, 0, .92), R + .60, .075, NE("rot"), 32, 6), an_(e, de))); ps += [M(lathe("au", [(R, -.1), (R + .2, -.1), (R + .55, .8), (R + .62, .85), (R + .5, .95), (R + .1, .9), (0, 1.15)], RO, 36), an_(e, de)), M(rb((0, 0, 1.0), (2.2, .34, .12), WE, .04), an_(e, de)), M(rb((0, 0, 1.0), (.34, 2.2, .12), WE, .04), an_(e, de) )]
    a = P[0]; da = (P[0] - P[1]).normalized(); K = an_(a, da); ps += [M(lathe("bh", [(R, 0), (R + .2, 0), (R + .25, .1), (R + 1.0, 1.0), (R + 1.1, 1.0), (R + 1.1, .8), (R + .3, -.2), (R, -.2)], GE, 40), K)]                                     # Bahnhof: Trichter und Wiege
    x, y, z = a + da * 3.2; ps += [rb((x, y, 0), (5.2, 4.2, .5), RA, .12), rb((x, y, .5), (3.6, 2.6, z - R - .55), NA, .16), rb((x, y, z - R - .25), (4.4, 1.9, .22), GE, .06)] + [rb((x, y + s * 1.9, .5), (.5, .3, z + 1.6), RA, .08) for s in (-1, 1)] + [rb((x, y, z + 1.95), (.9, 4.3, 1.0), NA, .1)] + [M(schrift("ROHRPOST", 1.9, GE, .04, .008), T(x + s * .47, y, z + 2.45) @ Rz(s * PI / 2)) for s in (-1, 1)]
    a = P[-1]; da = (P[-1] - P[-2]).normalized(); ps.append(M(torus("ng", (0, 0, 1.34), R + 1.36, .08, NE("gruen"), 40, 6), an_(a, da))); ps.append(M(lathe("zi", [(R, -.2), (R + .2, -.2), (R + 1.3, 1.3), (R + 1.42, 1.3), (R + 1.3, 1.1), (R + .3, -.35), (R, -.35)], A_("gruen"), 44), an_(a, da)))
    for i in range(9, len(P) - 3, 15):                                          # Haenger bis zur Decke, wo nichts im Weg ist
        p = P[i]
        if all((Vector((q.x - p.x, q.y - p.y))).length > R + .9 for q in P if q.z > p.z + 2.5): ps += [tube("ha", [(p.x, p.y, p.z + R + .05), (p.x, p.y, 29.2)], .09, RA, 8), M(lathe("hr", [(R + .04, -.22), (R + .2, -.22), (R + .2, .22), (R + .04, .22), (R + .04, -.22)], RA, 28), an_(p, P[i + 1] - P[i - 1]))]
    fertig("rohrpost", ps, False, kol, 1.2, 12, None)
def kapsel():
    MS, RA, RO, GE, WE, NA, GR, TU, KU = stoffe(); ps = [M(lathe("gl", [(1.12, -.95), (1.16, -.6), (1.16, .6), (1.12, .95)], A_("glas_klar"), 36), J)]      # Kapsel: faehrt nach -y
    for s in (-1, 1): ps += [M(lathe("ka", [(1.10, .80), (1.24, .82), (1.24, 1.02), (1.12, 1.30), (.70, 1.55), (.28, 1.62), (.26, 1.75), (0, 1.78)] if s > 0 else [(1.10, .80), (1.24, .82), (1.26, 1.00), (1.20, 1.12), (1.10, 1.08), (1.10, .80)], RO if s > 0 else MS, 36), Matrix.Rotation(0 if s > 0 else PI, 4, "Z") @ J), M(torus("fi", (0, 0, .92), 1.27, .09, Q_("schwarz"), 36, 9), Matrix.Rotation(0 if s > 0 else PI, 4, "Z") @ J)]
    ps += [rb((0, 0, -1.02), (1.1, 1.7, .22), A_("leder"), .1), rb((0, .60, -.85), (1.0, .24, .42), A_("leder"), .1), rb((0, .1, -1.14), (1.3, 1.7, .16), RA, .03)]; fertig("kapsel", ps, False, (), .5, 14, None)
    MS, RA, RO, GE, WE, NA, GR, TU, KU = stoffe(); ps = [M(lathe("sl", [(0, -.06), (.95, -.06), (1.0, 0), (.95, .06), (0, .06)], NA, 40), T(0, 0, 0))] + [M(obj("pf", [(x, y, z) for z in (.06, .13) for x, y in ((-.17, .62), (.17, .62), (.17, -.05), (.46, -.05), (0, -.74), (-.46, -.05), (-.17, -.05))], [tuple(range(7)), tuple(range(13, 6, -1))] + [(i, i + 7, (i + 1) % 7 + 7, (i + 1) % 7) for i in range(7)], NE("gelb")), Matrix())]; aussen_(ps[1]); ps += [torus("ra", (0, 0, 0), .98, .07, MS, 40, 9), lathe("fu", [(0, -.5), (.12, -.5), (.12, -.06), (0, -.06)], MS, 14)]; fertig("weichenpfeil", ps, False, (), .4, 14, None)
def schacht():
    """Wartungsschacht (filter5): trockener Turm hinter der Westwand. Spielkoordinaten, innen x -76..-62, z -99.5..-86.5, y 0..36"""
    MS, RA, RO, GE, WE, NA, GR, TU, KU = stoffe(); X0, X1, Z0, Z1, H = -76., -61.9, -99.5, -86.5, 36.; W = []; kol = []
    o = platte_("wo", X1, X1 + .72, -1, H + 1, Z0 - 1, Z1 + 1, GR); k = M(lathe("k", [(0, -2), (2.5, -2), (2.5, 2), (0, 2)], GR, 40), T(X1 + .3, 93, 5) @ Ry(PI / 2)); schneide(o, k); w = platte_("ww", X0 - 1, X0, -1, H + 1, Z0 - 1, Z1 + 1, GR); k = M(lathe("k", [(0, -2), (1.75, -2), (1.75, 2), (0, 2)], GR, 40), T(X0 - .5, 93, 33.4) @ Ry(PI / 2)); schneide(w, k)
    W = [o, w, platte_("wn", X0 - 1, X1 + .7, -1, H + 1, Z0 - 1, Z0, GR), platte_("ws", X0 - 1, X1 + .7, -1, H + 1, Z1, Z1 + 1, GR), platte_("bo", X0 - 1, X1 + .7, -1, .02, Z0, Z1, NA), platte_("de", X0 - 1, X1 + .7, H, H + 1, Z0 - 1, Z1 + 1, RA)]
    W += [platte_("n1", -80.6, X0 - .9, 30.9, 31.62, -95.5, -90.5, GR), platte_("n2", -80.6, X0 - .9, 35.2, 35.9, -95.5, -90.5, GR), platte_("n3", -81.2, -80.5, 30.9, 35.9, -95.5, -90.5, GR), platte_("n4", -80.6, X0 - .9, 31, 35.8, -95.5, -94.9, GR), platte_("n5", -80.6, X0 - .9, 31, 35.8, -91.1, -90.5, GR)]   # Nische mit dem Licht
    zd = platte_("zd", X0, X1, 25.4, 26.2, Z0, Z1, RA); k = lathe("k", [(0, -2), (3.75, -2), (3.75, 2), (0, 2)], RA, 48, (-69, 93, 25.8)); schneide(zd, k); W.append(zd)                 # Zwischendecke mit Loch fuer den Luefter
    for n, a in (("A", (X0, -72.4, 6.6, 7.0, Z0, Z1)), ("B", (-65.4, X1, 14.1, 14.5, Z0, Z1)), ("C", (X0, -68.4, 21.1, 21.5, -91.0, Z1))): W.append(platte_("po" + n, a[0], a[1], a[2], a[3], a[4], a[5], RA, .05, 1))
    for q in W: c = q.copy(); c.data = q.data.copy(); bpy.context.scene.collection.objects.link(c); c.name = q.name + "-colonly"; kol.append(c)
    ps = list(W)
    def kante(x0, x1, y, z0, z1):                                               # gelbschwarzer Streifen an der Absturzkante
        l = (x1 - x0) if x1 - x0 > z1 - z0 else (z1 - z0); n = int(l / .8)
        for i in range(n):
            a, b = i / n, (i + 1) / n; ps.append(platte_("ka", *((x0 + l * a, x0 + l * b) if x1 - x0 > z1 - z0 else (x0, x1)), y, y + .03, *((z0, z1) if x1 - x0 > z1 - z0 else (z0 + l * a, z0 + l * b)), (GE, A_("schwarz"))[i % 2]))
    kante(-72.75, -72.4, 7.0, Z0, Z1); kante(-65.4, -65.05, 14.5, Z0, Z1); kante(-68.75, -68.4, 21.5, -91.0, Z1); kante(X0, -68.75, 21.5, -91.0, -90.65)
    for y in (3, 12, 21, 30):
        for a in ((X0, X1, Z0, Z0 + .25), (X0, X1, Z1 - .25, Z1), (X0, X0 + .25, Z0, Z1), (X1 - .25, X1, Z0, Z1)):
            if y == 3 and a[0] > -65 or y in (33,): continue
            ps.append(platte_("gu", a[0], a[1], y - .25, y + .25, a[2], a[3], RA, .05, 1))
    ps += [lathe("lk", [(3.72, -.55), (4.25, -.55), (4.3, -.45), (4.3, .55), (4.15, .68), (3.72, .68), (3.72, -.55)], MS, 60, (-69, 93, 25.8))] + [lathe("mu", [(0, .66), (.16, .66), (.16, .78), (0, .8)], RA, 6, (-69 + C(a) * 4.0, 93 + S(a) * 4.0, 25.8)) for a in np.arange(12) * math.tau / 12]
    for x, z, y0, y1, r, m in ((-75.5, -99.0, 7.0, 25.4, .28, KU), (-62.5, -99.0, 14.5, 25.4, .34, MS), (-62.5, -87.0, 0, 14.1, .30, KU), (-75.5, -99.0, 26.2, 36, .28, KU), (-62.6, -98.8, 26.2, 36, .36, MS)): ps += [tube("ro", [(x, -z, y0), (x, -z, y1)], r, m, 14)] + [lathe("fl", [(r, 0), (r * 1.5, 0), (r * 1.5, .25), (r, .25)], m, 16, (x, -z, y)) for y in np.arange(y0 + 1.4, y1 - .6, 4.2)]
    for x, y in ((-70., 16.31), (-70.5, 33.61)): ps += [platte_("sf", x - .24, x + .24, y, y + .10, Z0, Z1, GE, .02, 1), platte_("ss", x - .05, x + .05, y + .1, y + .5, Z0, Z1, GE, .0, 1), platte_("so", x - .20, x + .20, y + .5, y + .6, Z0, Z1, GE, .02, 1)]       # Schienen fuer die Laufkatzen
    ps += [M(lathe("kr", [(2.52, -.1), (3.2, -.1), (3.2, .2), (3.0, .32), (2.52, .3), (2.52, -.1)], MS, 48), T(X1, 93, 5) @ Ry(-PI / 2)), M(schrift("NUR FÜR TECHNIKER", 1.25, GE, .03, .006), T(-69, -Z0 - .03, 10.4)), M(schrift("LÜFTER", 1.5, GE, .03, .006), T(-69, -Z0 - .03, 23.6))]
    fertig("schacht", ps, False, kol, 2.2, 12, None)
    MS, RA, RO, GE, WE, NA, GR, TU, KU = stoffe(); ps = [rb((0, 0, .10), (.16, 1.9, .14), GE, .03) if False else M(rb((x, 0, -.14), (.10, 1.9, .14), GR, .02), Matrix()) for x in np.linspace(-1.35, 1.35, 15)] + [rb((0, y, -.16), (3.0, .12, .18), GE, .03) for y in (-.95, 0, .95)] + [rb((s * 1.48, 0, -.16), (.12, 2.0, .18), GE, .03) for s in (-1, 1)]; fertig("gitterrost", ps, False, [box("gitterrost-colonly", (0, 0, -.08), (3.08, 2.02, .18), GR, 0, 1)], .4, 14, None)
    MS, RA, RO, GE, WE, NA, GR, TU, KU = stoffe(); ps = [lathe("na", [(0, -.42), (.62, -.42), (.72, -.3), (.72, .3), (.5, .5), (.2, .6), (0, .62)], RO, 36)]                                           # Luefterfluegel, Achse z
    for i in range(3):
        v = []; n = 10
        for j in range(n + 1): r = .6 + 3.0 * j / n; w = .58 + .42 * S(PI * min(1, j / n * .9 + .1)); kp = .62 - .30 * j / n; v += [(r, -w * C(kp), -w * S(kp) * .55), (r, w * C(kp), w * S(kp) * .55)]
        o = obj("fl", v, [(2 * j, 2 * j + 2, 2 * j + 3, 2 * j + 1) for j in range(n)], TU); mod(o, "SOLIDIFY", thickness=.09, offset=0); mod(o, "BEVEL", width=.03, segments=2); ps.append(M(o, Rz(math.tau * i / 3)))
    fertig("luefterrad", ps, False, (), .6, 14, None)
    MS, RA, RO, GE, WE, NA, GR, TU, KU = stoffe(); ps = [M(lathe("kr", [(1.72, -.55), (2.25, -.55), (2.3, -.4), (2.3, .2), (2.1, .36), (1.72, .34), (1.72, -.55)], MS, 48), J)] + [mutter((C(a) * 2.0, -.30, S(a) * 2.0), .12, RA, .08) for a in np.arange(10) * math.tau / 10] + [M(lathe("ho", [(.05, 0), (.07, .25), (.13, .50), (.24, .68), (.40, .78), (.43, .78), (.43, .74), (.27, .62), (.16, .44), (.03, .10)], MS, 28), T(0, -.25, 2.5) @ J), rb((0, -.1, 2.1), (.5, .4, .6), MS, .08)]; fertig("hupkranz", ps, True, (), .5, 14, None)         # Kranz mit kleinem Trichter, der auf die Hupe hoert
def kleinkram():
    """Wandziel und Ring an der Laufkatze"""
    MS, RA, RO, GE, WE, NA, GR, TU, KU = stoffe(); ps = [M(lathe("ha", [(0, 0), (.95, 0), (1.0, .06), (1.0, .26), (.93, .32), (.86, .30), (.84, .22), (0, .22)], MS, 40), J)]
    for r0, r1, m, d in ((0, .20, RO, .300), (.20, .44, WE, .285), (.44, .66, RO, .270), (.66, .85, WE, .255)): ps.append(M(lathe("ri", [(r0, d - .05), (r0, d), (r1, d), (r1, d - .05)] if r0 else [(0, d), (r1, d), (r1, d - .05)], m, 40), J))
    ps += [mutter((C(a) * .93, -.30, S(a) * .93), .05, RA, .04) for a in np.arange(6) * PI / 3]; fertig("wandziel", ps, False, (), .4, 14, None)
    MS, RA, RO, GE, WE, NA, GR, TU, KU = stoffe(); G = A_("gold"); ps = [M(torus("gr", (0, 0, 0), .52, .085, G, 40, 12), J), lathe("oe", [(0, .58), (.10, .58), (.12, .66), (.10, .78), (0, .78)], G, 18), tube("st", [(0, 0, .74), (0, 0, 2.55)], .05, RA, 10), rb((0, 0, 2.45), (.60, .46, .42), RO, .07)]
    for s in (-1, 1): ps += [M(lathe("ro", [(0, 0), (.17, 0), (.17, .05), (.11, .07), (0, .07)], MS, 18), T(x, s * .10, 2.98) @ Rx(-s * PI / 2)) for x in (-.18, .18)] + [rb((0, s * .29, 2.60), (.5, .07, .44), RO, .02)]
    fertig("krangriff", ps, False, (), .4, 14, None)
if __name__ == "__main__": haupt(globals())
