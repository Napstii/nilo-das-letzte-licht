"""Aquarialand, Sachen an der Oberflaeche und auf dem Lampenbalken: Reifenbojen, Angeln, Posen, Wasserballfeld, offener Lampenrahmen"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aqua_stoff import *
from aqua_burg import stueck, BU, schneide
from traum_teile import fein
def boje(x, y, r, c="rot", h=1.25):
    """dicke Schwimmboje mit Streifen, Wasserlinie bei z 0"""
    P = [(0, -.62), (.45, -.60), (.80, -.40), (.98, -.05), (1.0, .18), (.92, .48), (.62, .78), (.34, .92), (.30, h), (0, h)]; ps = [lathe("bo", [(a * r, b * r) for a, b in P], A_(c), 40, (x, y, 0)), lathe("bw", [(0.985 * r, .02 * r), (1.02 * r, .06 * r), (1.02 * r, .30 * r), (.975 * r, .34 * r)], A_("weiss"), 40, (x, y, 0)), torus("gu", (x, y, -.02 * r), 1.0 * r, .055 * r, Q_("schwarz"), 40, 8)]
    return ps + [lathe("na", [(0, 0), (.07, 0), (.07, .05), (0, .08)], ME(), 10, (x + C(a) * .46 * r, y + S(a) * .46 * r, .82 * r)) for a in np.arange(6) * PI / 3]
def reifen():
    """Sechs Bojen mit einem Reifen, der an kurzen Seilen vom Querholm haengt. Reifenmitte ueber dem Wasser: HOCH"""
    HOCH = (2.3, 2.7, 3.1, 2.7, 3.5, 3.9); R = 1.62
    for i, h in enumerate(HOCH):
        reset(); w = 2.75; o = h + R + .75; ps = []
        for s in (-1, 1): ps += boje(s * w, 0, .82, "rot" if i % 2 else "blau") + [tube("ma", [(s * w, 0, .6), (s * w, 0, o)], .105, A_("weiss"), 14)] + [tube("mr", [(s * w, 0, z), (s * w, 0, z + .34)], .113, A_("rot" if i % 2 else "blau"), 14) for z in np.arange(1.35, o - .5, .9)] + [sphere("mk", (s * w, 0, o + .02), .19, A_("gelb"), 18, 12), tube("st", [(s * w, 0, o - .75), (s * (w - .75), 0, o - .02)], .05, A_("weiss"), 9)]
        ps += [tube("qu", [(-w, 0, o), (w, 0, o)], .10, A_("weiss"), 14), tube("un", [(-w, 0, -.42), (0, 0, -.55), (w, 0, -.42)], .10, A_("silber"), 12)]
        for s in (-1, 1): ps += [tube("se", [(s * .95, 0, o - .05), (s * .95, 0, h + math.sqrt(R * R - .95 ** 2) + .05)], .03, D("natur"), 7), torus("sk", (s * .95, 0, o), .13, .028, D("natur"), 14, 6, Euler((0, PI / 2, 0))), torus("sk", (s * .95, 0, h + math.sqrt(R * R - .95 ** 2) + .02), .20, .028, D("natur"), 14, 6, Euler((0, .62 * s, 0)))]
        ps += [lathe("sb", [(0, -.06), (.50, -.06), (.54, -.03), (.54, .03), (.50, .06), (0, .06)], A_("gelb"), 32)]; M(ps[-1], T(0, 0, o + .62) @ Rx(PI / 2)); ps += [tube("sh", [(0, 0, o), (0, 0, o + .2)], .06, A_("weiss"), 10)]
        for q in (0, PI): ps.append(M(schrift(str(i + 1), 2.1, A_("nacht"), .03, 0, "Bungee"), T(0, 0, o + .62) @ Rz(q) @ T(0, -.065, 0)))
        for s in (-1, 1):                                            # Wimpel am Querholm
            for k in range(3): x = s * (1.25 + k * .42); ps.append(obj("wi", [(x - .15, -.005, o - .10), (x + .15, -.005, o - .10), (x, -.02, o - .46), (x - .15, .012, o - .10), (x + .15, .012, o - .10), (x, -.003, o - .46)], [(0, 2, 1), (3, 4, 5), (0, 1, 4, 3), (1, 2, 5, 4), (2, 0, 3, 5)], A_(("gelb", "rot", "tuerkis")[k]), False))
        b = stueck(ps, "boje", 1.0); n = 16; rp = [tube("ri", [(C(a) * R, 0, S(a) * R) for a in np.linspace(k * math.tau / n, (k + 1) * math.tau / n, 6)], .165, Q_("orange" if k % 2 else "weiss"), 16, False) for k in range(n)]; r_ = stueck(rp, "reif", .5); M(r_, T(0, 0, h)); K = []
        for s in (-1, 1): K += [box("c%d-colonly" % (s + 1), (s * w, 0, o / 2 + .3), (.24, .24, o), BU(), 0, 1), box("d%d-colonly" % (s + 1), (s * w, 0, .15), (1.4, 1.4, 1.5), BU(), .3, 2)]
        K.append(box("e-colonly", (0, 0, o), (2 * w, .22, .22), BU(), 0, 1)); export("reifenboje%d" % (i + 1), [b, r_] + K)
def angeln():
    """Angel zum Festklemmen an der Kante des Lampenbalkens (Kante bei y 0, Oberkante z 0, Rute nach -y), Angelhaken zum Dranhaengen, Posen zum Draufstehen"""
    for k, (weit, hoch) in enumerate(((9.2, 3.4), (5.2, 3.0), (3.2, 3.0))):
        reset(); al = A_("alu"); ps = [rb((0, .62, .06), (1.1, 1.5, .18), A_("rot"), .07), rb((0, -.10, -1.5), (1.0, .18, 1.72), A_("rot"), .07), rb((0, .30, -1.48), (.9, .9, .18), A_("rot"), .07), lathe("sp", [(0, 0), (.13, 0), (.13, .9), (0, .9)], al, 14, (0, .45, -1.40)), lathe("sg", [(0, -.34), (.30, -.34), (.34, -.30), (.34, -.18), (.30, -.14), (0, -.14)], ME(), 20, (0, .45, -1.40)), lathe("st", [(0, .9), (.26, .9), (.26, 1.0), (0, 1.0)], al, 20, (0, .45, -1.40))]
        ps += [rb((0, .55, .16), (.62, .90, .75), A_("rot"), .10), tube("gr", *fein([(0, 1.35, .30), (0, .9, .48), (0, .2, .80), (0, -.25, 1.00)], [.20, .17, .17, .15], 5), D("holzdunkel"), 16)]
        Q = [(0, -.2, .98), (0, -weit * .35, 1.0 + hoch * .52), (0, -weit * .7, 1.0 + hoch * .86), (0, -weit, 1.0 + hoch)]; F, W = fein(Q, [.13, .10, .07, .045], 8); ps.append(tube("ru", F, W, A_("gelb"), 14)); m = len(F)
        for j in range(3, m, max(1, m // 7)): p = Vector(F[j]); ps += [torus("oe", p + Vector((0, 0, -W[j] - .10)), .085, .020, al, 16, 6, Euler((PI / 2, 0, 0))), torus("ob", p, W[j] + .012, .026, A_("rot"), 16, 6, Euler((PI / 2 - .35, 0, 0)))]
        ps.append(torus("sp", Vector(F[-1]) + Vector((0, -.06, -.06)), .09, .022, al, 16, 6, Euler((PI / 2, 0, 0)))); b = stueck(ps, "angel", .8)
        ro = [lathe("ro", [(0, -.34), (.42, -.34), (.42, -.28), (.22, -.24), (.22, .24), (.42, .28), (.42, .34), (0, .34)], al, 32), lathe("rs", [(.22, -.24), (.33, -.20), (.34, 0), (.33, .20), (.22, .24)], A_("weiss"), 32), tube("ku", [(0, 0, .30), (0, 0, .50), (.0, .0, .50)], .05, al, 10), rb((.17, 0, .50), (.44, .09, .06), al, .02), tube("kk", [(.36, 0, .52), (.36, 0, .74)], .07, D("holzdunkel"), 12)]; [M(o, Ry(PI / 2)) for o in ro]; r_ = stueck(ro, "rolle", .4); export("angel%d" % k, [b, r_, box("k-colonly", (0, .55, .45), (.95, 1.5, .95), BU(), 0, 1)])
    # Haken: Ursprung dort, wo die Haende greifen (Bogen unten); die Schnur sitzt bei z 2.05
    reset(); B = [(0, 0, 1.9), (0, 0, .95), (.02, 0, .45), (.20, 0, .10), (.52, 0, -.02), (.86, 0, .14), (1.0, 0, .46), (.98, 0, .74)]; f, w = fein(B, [.075, .085, .095, .10, .10, .095, .085, .07], 7)
    f = [(x - .5, y, z + .02) for x, y, z in f]; ps = [tube("ha", f, w, A_("silber"), 16), sphere("gk", (.48, 0, .80), .17, Q_("rot"), 20, 14), torus("ge", (-.5, 0, 1.98), .11, .035, A_("silber"), 18, 8, Euler((PI / 2, 0, 0))), lathe("bl", [(0, 0), (.14, .05), (.20, .25), (.14, .48), (0, .52)], A_("blau"), 22, (-.5, 0, 1.22)), lathe("pe", [(0, 0), (.10, .03), (.13, .12), (.10, .21), (0, .24)], A_("gelb"), 18, (-.5, 0, 1.75))]; ps += [tube("ba", [(-.5 + .02, 0, .86), (-.34, 0, 1.02)], .028, A_("silber"), 7)]; fertig("angelhaken", ps, False, (), .5, 14, None)
    for k, (c, c2) in enumerate((("rot", "weiss"), ("tuerkis", "gelb"), ("orange", "nacht"))):       # Posen: oben flach, eine Stange mit Oese in der Mitte
        reset(); R = 1.95; ps = [lathe("ob", [(.20, .0), (1.30, .0), (1.34, .03), (1.55, .03), (1.62, -.01), (1.84, -.10), (R, -.34), (R + .02, -.52)], A_(c), 56), lathe("mi", [(R + .02, -.52), (R + .06, -.55), (R + .06, -.74), (R + .02, -.77)], A_("schwarz"), 56), lathe("un", [(R + .02, -.77), (1.86, -1.05), (1.45, -1.45), (.85, -1.80), (.34, -2.02), (.24, -2.4), (.16, -2.9), (0, -2.95)], A_(c2), 56)]
        ps += [lathe("fu", [(0, -.01), (.34, 0), (.34, .05), (.20, .10), (.13, .18), (0, .18)], al_(), 24), tube("sg", [(0, 0, .1), (0, 0, 2.5)], .075, al_(), 14), torus("oe", (0, 0, 2.62), .14, .04, al_(), 20, 8, Euler((PI / 2, 0, 0)))]
        for j in range(3):
            rr = .55 + j * .30; n = 8 + j * 6; ps += [lathe("no", [(0, 0), (.055, 0), (.045, .022), (0, .026)], Q_("schwarz"), 10, (C(a) * rr, S(a) * rr, .0)) for a in np.arange(n) * math.tau / n]
        fertig("pose%d" % k, ps, [cyl_kol(1.72, 1.9, -.95), box("s-colonly", (0, 0, 1.3), (.18, .18, 2.6), BU(), 0, 1)], (), .9, 16, None)
def al_(): return A_("alu")
def cyl_kol(r, h, z): return lathe("k-colonly", [(0, z - h / 2), (r * .8, z - h / 2), (r, z), (r, z + h / 2), (0, z + h / 2)], BU(), 20)
def wasserball():
    """Aufblasbarer Ball, Tor auf Luftschlaeuchen, Schwimmleine"""
    reset(); R = 1.0; o = sphere("ba", (0, 0, 0), R, A_("weiss"), 48, 28); F = [A_(c) for c in ("rot", "weiss", "gelb", "weiss", "blau", "weiss")]; o.data.materials.clear(); [o.data.materials.append(m) for m in F]
    for f in o.data.polygons: c = f.center; f.material_index = 1 if abs(c.z) > .93 else int((math.atan2(c.y, c.x) % math.tau) / (math.tau / 6) + 1e-4) % 6
    ps = [o] + [tube("na", [(C(a) * S(t) * 1.003, S(a) * S(t) * 1.003, C(t) * 1.003) for t in np.linspace(.38, PI - .38, 24)], .012, A_("weiss"), 6) for a in np.arange(6) * PI / 3] + [torus("nr", (0, 0, s * .928), .372, .013, A_("weiss"), 36, 6) for s in (-1, 1)] + [lathe("ve", [(0, 0), (.09, 0), (.085, .03), (.045, .035), (.045, .07), (0, .075)], Q_("weiss"), 16, (0, 0, .985))]; fertig("wasserball", ps, False, (), .8, 14, None)
    reset(); w, h, t = 3.0, 2.7, 1.9; sl = .34; ps = []
    U = [(-w, 0, .05), (w, 0, .05), (w, t, .05), (-w, t, .05)]                                                          # Luftschlauch rundherum
    for a, b, c in ((0, 1, "gelb"), (1, 2, "blau"), (2, 3, "gelb"), (3, 0, "blau")): ps += [tube("ls", [U[a], U[b]], sl, Q_(c), 20)] + [torus("lr", Vector(U[a]).lerp(Vector(U[b]), q), sl + .01, .025, Q_("weiss"), 20, 6, Euler((0, PI / 2, 0) if c == "gelb" else (PI / 2, 0, 0))) for q in (.2, .4, .6, .8)]
    ps += [sphere("le", u, sl * 1.12, Q_("weiss"), 20, 14) for u in U]; K = []
    for s in (-1, 1): ps += [tube("pf", [(s * w, 0, .2), (s * w, 0, h)], .15, Q_("weiss"), 16), tube("pr", [(s * w, 0, h), (s * w, .55, h - .05), (s * w, t, .3)], .07, A_("silber"), 12), sphere("pe", (s * w, 0, h), .19, Q_("rot"), 18, 12)] + [tube("ps", [(s * w, 0, z), (s * w, 0, z + .35)], .156, Q_("rot"), 16) for z in (.9, 1.7)]; K.append(box("p%d-colonly" % (s + 1), (s * w, 0, h / 2), (.3, .3, h), BU(), 0, 1))
    ps += [tube("la", [(-w, 0, h), (w, 0, h)], .15, Q_("weiss"), 16)] + [tube("lb", [(x, 0, h), (x + .5, 0, h)], .156, Q_("rot"), 16) for x in (-2.0, -.25, 1.5)]
    hi = lambda x, v: (x, v * t, h - .05 - (h - .35) * v ** 1.6 + .0)                                                     # Netz: hinten schraeg herunter, seitlich zu
    for x in np.linspace(-w, w, 15): ps.append(tube("nz", [hi(x, v) for v in np.linspace(0, 1, 7)], .014, A_("weiss"), 5))
    for v in np.linspace(0, 1, 8): a = hi(-w, v); b = hi(w, v); ps.append(tube("nq", [a, (0, a[1], a[2] - .05), b], .014, A_("weiss"), 5))
    for s in (-1, 1):
        for v in np.linspace(.12, .88, 6): q = hi(s * w, v); ps.append(tube("ns", [q, (q[0], q[1], .3)], .014, A_("weiss"), 5))
        for z in np.linspace(.55, 2.2, 6): v = min(1., ((h - .05 - z) / (h - .35)) ** (1 / 1.6)); ps.append(tube("nh", [(s * w, 0, z), (s * w, v * t, z)], .014, A_("weiss"), 5))
    fertig("wassertor", ps, K + [box("h-colonly", (0, t, .9), (2 * w, .16, 1.8), BU(), 0, 1)] + [box("q%d-colonly" % (s + 1), (s * w, t / 2, 1.0), (.16, t, 2.0), BU(), 0, 1) for s in (-1, 1)] + [box("l-colonly", (0, 0, h), (2 * w, .3, .3), BU(), 0, 1)], (), .8, 14, None)
    reset(); ps = [tube("ka", [(-2, 0, .02), (2, 0, .02)], .03, D("natur"), 7)]; n = 10                                     # Schwimmleine, 4 m
    for i in range(n): x = -2 + .2 + i * .4; o = lathe("sc", [(0, -.15), (.10, -.15), (.17, -.11), (.17, .11), (.10, .15), (0, .15)], A_("rot" if (i // 2) % 2 else "weiss"), 18); M(o, T(x, 0, .02) @ Ry(PI / 2)); ps.append(o)
    fertig("schwimmleine", ps, False, (), .3, 12, None)
def roehren():
    """Offener Lampenabschnitt: nur der Rahmen, quer darin sechs Fassungen. Und die Roehre dazu"""
    L = 29.4; reset(); ra = mat("a_rahmen"); al = mat("a_alu"); ps = []; K = []
    for s in (-1, 1):
        w = [(5.55, .3), (6.4, .15), (7.0, 1.2), (7.0, 2.6), (6.72, 3.3), (6.28, 4.75), (5.84, 3.3), (5.55, 2.6)]; n = len(w); v = [(x, s * y, z) for x in (-L / 2, L / 2) for y, z in w]; f = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(i, n + i, n + (i + 1) % n, (i + 1) % n) for i in range(n)]; o = obj("tr", v, f, ra, False); aussen(o); mod(o, "BEVEL", width=.06, segments=2, limit_method="ANGLE"); ps.append(o)
        for i in range(14):                                                                                                # Warnstreifen auf der Haube, damit keiner darauf laufen will
            x = -L / 2 + 1.05 + i * 2.1; ps.append(obj("ws", [(x - .5, s * 5.80, 3.34), (x + .1, s * 5.80, 3.34), (x + .6, s * 6.23, 4.74), (x, s * 6.23, 4.74), (x - .5, s * 5.77, 3.30), (x + .1, s * 5.77, 3.30), (x + .6, s * 6.20, 4.78), (x, s * 6.20, 4.78)], [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], A_("gelb"), False)); aussen(ps[-1])
        k = obj("t%d-colonly" % (s + 1), v, f, ra, False); aussen(k); K.append(k)
        for x in (-12, 0, 12): ps += [lathe("sb", [(0, 0), (.30, 0), (.30, .12), (.20, .20), (0, .22)], al, 14)]; M(ps[-1], T(x, s * 7.0, 1.9) @ Rx(s * -PI / 2))
        for i in range(6): x = -12.25 + 4.9 * i; q = [lathe("fa", [(0, 0), (1.02, 0), (1.06, .05), (1.06, .30), (.90, .42), (0, .42)], mat("a_weiss"), 30), torus("fr", (0, 0, .36), .96, .05, al, 30, 7)]; [M(o, T(x, s * 5.58, 2.72) @ Rx(s * PI / 2)) for o in q]; ps += q
    for s in (-1, 1): ps.append(box("st", (s * (L / 2 - .2), 0, .9), (.5, 14.1, 1.5), ra, .10, 2)); K.append(box("q%d-colonly" % (s + 1), (s * (L / 2 - .2), 0, .9), (.5, 14.1, 1.5), ra, 0, 1))
    ps += [tube("kb", [(x, s * 5.35, .8) for x in np.linspace(-L / 2 + .3, L / 2 - .3, 12)], .07, Q_("schwarz"), 8) for s in (-1, 1)]; fertig("lampenbalken_offen", ps, K, (), 2.5, 14, None)
    reset(); al = mat("a_alu"); g = tube("gl", [(0, y, 0) for y in np.linspace(-4.72, 4.72, 18)], .70, mat("a_roehre"), 28); g = stueck([g], "glas", .6); ps = []
    for s in (-1, 1): q = [lathe("ka", [(0, 0), (.62, 0), (.80, .05), (.80, .52), (.74, .58), (0, .58)], al, 30), torus("kr", (0, 0, .12), .80, .035, al, 30, 6), torus("kr", (0, 0, .44), .80, .035, al, 30, 6)]; [M(o, T(0, s * 4.62, 0) @ Rx(-s * PI / 2)) for o in q]; ps += q
    k = stueck(ps, "kappen", .5); kol = tube("r-colonly", [(0, -5.2, 0), (0, 5.2, 0)], .72, al, 14); export("roehre_heiss", [g, k, kol])
def stiefel():
    """Der dickste Fisch: ein Gummistiefel, oben offen, haengt an zwei Haken am Schaftrand. Ursprung in der Mitte der Oeffnung"""
    reset(); gu = Q_("gruen"); n = 48; R = 1.55; tief = 1.9
    def ring(z):                                                                                      # Querschnitt: unten Fuss nach -y, oben rund
        k = min(1., max(0., (-z - 2.9) / 1.5)); k = k * k * (3 - 2 * k); vorn = R * (1 + k * 1.15); hint = R * (1.0 + .04 * k); b = R * (.98 + .02 * math.sin(z * 2.2)) * (1 - .10 * k); u = min(1., max(0., (-z - 4.55) / .6)); e = 1 - .22 * u * u
        kn = 1 + .018 * math.sin(z * 7.5) * (1 - k) * min(1, max(0, (-z - 1.6)))
        return [(S(a) * b * e * kn, -(C(a) * vorn if C(a) > 0 else C(a) * hint) * (e if u else 1) * kn, z + (.30 * max(0, C(a)) ** 2 * k * (1 - u * .8) if z > -4.9 else 0)) for a in np.linspace(0, math.tau, n, False)]
    Z = list(np.linspace(0, -2.8, 15)) + list(np.linspace(-3.0, -4.9, 16)) + [-5.05, -5.12]; v = [p for z in Z for p in ring(z)]; m = len(Z); f = [(j * n + i, (j + 1) * n + i, (j + 1) * n + (i + 1) % n, j * n + (i + 1) % n) for j in range(m - 1) for i in range(n)] + [tuple(range(n)), tuple(reversed(range((m - 1) * n, m * n)))]; o = obj("st", v, f, gu); aussen(o)
    ho = lathe("ho", [(0, -tief), (R * .86, -tief), (R * .90, -tief + .15), (R * .93, -.4), (R * .93, .4), (0, .4)], gu, n); schneide(o, ho); ps = [o, lathe("rand", [(R * .91, -.16), (R * 1.03, -.16), (R * 1.07, -.08), (R * 1.07, .05), (R * 1.0, .11), (R * .92, .07)], A_("gelb"), n), torus("rb", (0, 0, -.62), R * 1.0, .07, A_("gelb"), n, 8)]
    so = [(x * 1.03, y * 1.02, z) for z in (-5.06, -5.42) for x, y, _ in ring(-4.9)]; s = obj("so", so, [(i, n + i, n + (i + 1) % n, (i + 1) % n) for i in range(n)] + [tuple(range(n)), tuple(reversed(range(n, 2 * n)))], Q_("schwarz"), False); aussen(s); mod(s, "BEVEL", width=.07, segments=2, limit_method="ANGLE"); ps.append(s)
    for y in np.arange(-2.1, 1.1, .42): ps.append(q_((0, y, -5.46), (1.7, .20, .16), Q_("schwarz"), .03))
    ps += [q_((0, 1.63, -.62), (.50, .09, .95), Q_("gelb"), .05), M(schrift("45", 1.9, A_("weiss"), .05, 0, "Bungee"), T(0, -1.56, -1.45) @ Rx(-.02))]
    for s_ in (-1, 1): ps += [torus("oe", (s_ * R * 1.0, 0, .22), .17, .045, A_("silber"), 20, 8, Euler((PI / 2, 0, 0))), tube("dr", [(s_ * R * 1.0, 0, .38), (s_ * .10, 0, 2.55)], .035, A_("silber"), 8)]
    ps += [torus("oo", (0, 0, 2.66), .15, .04, A_("silber"), 20, 8, Euler((PI / 2, 0, 0)))]; b = stueck(ps, "stiefel", 1.2); Kp = []
    for i in range(12): a = (i + .5) * math.tau / 12; Kp.append(box("w%d-colonly" % i, (S(a) * R * .99, C(a) * R * .99, -1.9), (.86, .16, 3.9), BU(), 0, 1, Euler((0, 0, -a))))
    Kp += [lathe("bo-colonly", [(0, -5.4), (1.5, -5.4), (1.5, -tief), (0, -tief)], BU(), 16), box("fu-colonly", (0, -1.9, -4.5), (2.6, 2.8, 1.9), BU(), .3, 2)]; export("stiefel_gross", [b] + Kp)
def lager():
    """Das Anglerlager oben auf dem Balken: Klapphocker, Dose mit Gummiwuermern, Verbotsschild vom Bademeister"""
    reset(); ho = D("holz") if "d_holz" in str(D("holz").name) else D("holzdunkel"); ps = []
    for s in (-1, 1):
        for q in (-1, 1): ps.append(tube("be", [(s * .82, q * .62, .05), (s * .82, -q * .62, 1.30)], .065, A_("weiss"), 12)); M(ps[-1], T(s * (.05 if q > 0 else -.05), 0, 0))
        ps += [tube("la", [(-.95, s * .62, 1.30), (.95, s * .62, 1.30)], .065, A_("weiss"), 12), tube("lu", [(-.95, s * .62, .07), (.95, s * .62, .07)], .065, A_("weiss"), 12), lathe("nb", [(0, 0), (.10, 0), (.10, .05), (0, .07)], ME(), 12, (0, 0, 0))]; M(ps[-1], T(s * .90, 0, .675) @ Ry(s * PI / 2))
    for i in range(7): x = -.78 + i * .26; n = 14; P = [(x + d, y, 1.30 - .20 * (1 - (y / .70) ** 2) + h) for h in (.035, 0) for d in (-.13, .13) for y in np.linspace(-.70, .70, n)]; F = [(a, a + 1, n + a + 1, n + a) for a in range(n - 1)]; F = F + [tuple(2 * n + q for q in reversed(f)) for f in F] + [(a, 2 * n + a, 2 * n + a + 1, a + 1) for a in range(n - 1)] + [(n + a, n + a + 1, 3 * n + a + 1, 3 * n + a) for a in range(n - 1)] + [(0, n, 3 * n, 2 * n), (n - 1, 3 * n - 1, 4 * n - 1, 2 * n - 1)]; o = obj("sz", P, F, A_("rot" if i % 2 else "weiss")); aussen(o); ps.append(o)
    fertig("klapphocker", ps, [box("k-colonly", (0, 0, .62), (1.9, 1.35, 1.24), BU(), 0, 1)], (), .7, 16, 0.)
    reset(); R = .78; ps = [lathe("do", [(0, .0), (R, 0), (R + .03, .03), (R + .03, .08), (R, .10), (R, 1.30), (R + .03, 1.32), (R + .03, 1.38), (R - .02, 1.40), (R - .05, 1.34), (R - .05, 1.02), (0, 1.02)], A_("silber"), 44), lathe("et", [(R + .004, .18), (R + .012, .19), (R + .012, 1.22), (R + .004, 1.23)], A_("gelb"), 44)]
    t = schrift("GUMMIWÜRMER", .30, A_("rot"), .02, 0, "LilitaOne"); x = [v.co.x for v in t.data.vertices]; br = max(x) - min(x)
    for v in t.data.vertices: a = v.co.x / (R + .02); rr = R + .012 - v.co.y; v.co.x, v.co.y = S(a) * rr, -C(a) * rr
    M(t, T(0, 0, .72)); ps.append(t); r = random.Random(4)
    for i in range(13):                                                                                # Wuermer schauen heraus und haengen ueber den Rand
        a = r.uniform(0, math.tau); d = r.uniform(.15, .55); q = [(C(a) * d, S(a) * d, 1.0), (C(a) * (d + .05), S(a) * (d + .05), 1.35 + r.uniform(0, .2))]; b = a + r.uniform(-.6, .6); z = 1.45 + r.uniform(0, .22); q += [(C(b) * (d + .22), S(b) * (d + .22), z), (C(b) * (R + .13), S(b) * (R + .13), 1.42), (C(b) * (R + .17), S(b) * (R + .17), .95 + r.uniform(-.25, .2))] if i % 3 == 0 else [(C(b) * (d * .6), S(b) * (d * .6), z + .1), (C(b + 1) * (d * .5), S(b + 1) * (d * .5), 1.20)]
        F_, W = fein(q, [.085] * len(q), 7); W = [w * (1 + .13 * math.sin(k * 2.1)) * (1 if k < len(W) - 3 else .8) for k, w in enumerate(W)]; c = ("rot", "gruen", "orange", "tuerkis", "gelb")[i % 5]; ps += [tube("wu", F_, W, Q_(c), 12), sphere("wk", F_[-1], .085, Q_(c), 12, 8)]
    fertig("wurmdose", ps, [cyl_z(R + .03, 1.4)], (), .7, 18, 0.)
    reset(); ps = [tube("pf", [(0, .06, 0), (0, .06, 2.1)], .07, A_("weiss"), 12), lathe("fu", [(0, 0), (.55, 0), (.58, .05), (.50, .16), (.12, .22), (0, .22)], Q_("rot"), 28, (0, .06, 0)), rb((0, 0, 1.3), (2.5, .09, 1.5), A_("weiss"), .05), rb((0, .012, 1.24), (2.62, .07, 1.62), A_("rot"), .05)]
    for i, (z_, g, zt) in enumerate((("ANGELN", 1.30, 2.43), ("VERBOTEN!", 1.02, 2.00), ("Der Bademeister", .34, 1.58))): ps.append(M(schrift(z_, g, A_("rot" if i < 2 else "nacht"), .02, 0, "Bungee" if i < 2 else "PatrickHand"), T(0, -.05, zt)))
    fertig("schild_angeln", ps, [box("k-colonly", (0, .03, 1.4), (2.5, .2, 2.8), BU(), 0, 1)], (), .8, 16, 0.)
def cyl_z(r, h): return lathe("k-colonly", [(0, 0), (r, 0), (r, h), (0, h)], BU(), 16)
if __name__ == "__main__": haupt(globals())
