"""Orgelsaal und Oktavia.  blender -b --python aqua_orgel.py -- saal orgel horn kleinkram oktavia arm
Ursprung vom Saal = Mitte vom Boden; Norden (+y) steht die Orgel, im Sueden liegt der Eingang auf 12 m Hoehe. Winkel von Norden aus, nach Osten gezaehlt"""
import os, sys, bmesh; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aqua_stoff import *
from aqua_burg import schneide, stueck
from aqua_filter import aussen_, mutter, NE
from aqua_figuren import *
from zirkus import schrift
from cyber_figuren import rb
from cyber_teile import q_
J = Rx(PI / 2); G_ = math.radians
RW = 27.; EIN = 12.; RE = 4.7                                                    # Radius vom Saal, Hoehe und Radius vom Eingang
HOERNER = [(-52, 8.5), (52, 8.5), (0, 16.2), (-98, 12.5), (98, 12.5)]            # Winkel, Hoehe: dieselben Zahlen stehen in scripts/ent/oktavia.gd
LOECHER = [22.5 + 45 * i for i in range(8)]; RL = 15.                             # Rohre im Boden, aus denen die Arme kommen
def pol(a, r, z=0.): return (S(G_(a)) * r, C(G_(a)) * r, z)
def an(o, a, r, z=0.): return M(o, T(*pol(a, r, z)) @ Rz(-G_(a)))                # im Norden gebaut (Blick nach -y), an den Winkel gestellt
def sektor(n, r0, r1, z0, z1, a0, a1, m, segs=24, b=.03, c=(0, 0)):
    """Stueck von einem Ring mit gebrochenen Kanten"""
    v = []; f = []
    for i in range(segs + 1): a = G_(a0 + (a1 - a0) * i / segs); v += [(c[0] + S(a) * r, c[1] + C(a) * r, z) for r, z in ((r0, z0), (r1, z0), (r1, z1), (r0, z1))]
    for i in range(segs):
        for j in range(4): p, q = i * 4, i * 4 + 4; f.append((p + j, p + (j + 1) % 4, q + (j + 1) % 4, q + j))
    f += [(0, 1, 2, 3), tuple(segs * 4 + j for j in (3, 2, 1, 0))]; o = obj(n, v, f, m)
    if b > 0: mod(o, "BEVEL", width=b, segments=2, limit_method="ANGLE")
    aussen_(o); return o
def kuppel(t, r=RW, h=12., z=18.): return r * C(t), z + h * S(t)
def saal():
    KE, KU, MS, RA, SW_, CR = (A_(n) for n in "kessel kupfer messing rahmen schwarz creme".split()); W1 = A_("saal_wand"); W2 = A_("saal_wand2"); BO = A_("saal_boden"); ps = []; kol = []
    def ring(n, r0, r1, z0, z1, m, segs=96, stufen=1): zs = [z0 + (z1 - z0) * i / stufen for i in range(stufen + 1)]; return lathe(n, [(r1, z) for z in zs] + [(r0, z) for z in zs[::-1]] + [(r1, z0)], m, segs)
    loch = lambda m: M(lathe("k", [(0, -4), (RE, -4), (RE, 4), (0, 4)], m, 64), T(0, -RW - .5, EIN) @ J)
    ps += [ring("w1", RW, RW + 1.2, -1.2, 6.2, W1, 128, 6), schneide(ring("w2", RW, RW + 1.2, 6.2, 18., W2, 128, 8), loch(KE))]
    ps.append(lathe("bo", [(3.3, 0)] + [(r, 0) for r in (3.9, 5, 7, 9.5, 12, 14, 16, 19, 22, 24.5, 26.2, 28)] + [(28, -1.2), (3.3, -1.2), (3.3, 0)], BO, 128)); aussen_(ps[-1])
    # Abfluss in der Mitte: Messingrahmen, Gitter, darunter ein Schacht
    ps += [torus("ar", (0, 0, .06), 3.42, .22, MS, 64, 10), lathe("as", [(0, -6.1), (3.25, -6.1), (3.25, -6.0), (0, -6.0)], SW_, 40), M(lathe("aw", [(3.3, -6), (3.5, -6), (3.5, 0), (3.3, 0), (3.3, -6)], RA, 64), Matrix())]
    for i in range(12): a = 15 + 30 * i; ps.append(an(rb((0, 0, -.16), (.16, 2.7, .16), MS, .03, 2), a, 1.85))
    ps += [torus("g%d" % i, (0, 0, -.08), r, .075, MS, 48, 7) for i, r in enumerate((1.2, 2.3))] + [lathe("gn", [(0, -.2), (.62, -.2), (.62, .06), (.4, .18), (0, .2)], MS, 28)]
    # Rohre fuer die Arme
    for a in LOECHER:
        x, y, _ = pol(a, RL); ps += [lathe("lr", [(1.45, -.1), (2.25, -.1), (2.3, .12), (2.1, .3), (1.95, .72), (1.78, .88), (1.55, .84), (1.45, .7), (1.45, -.1)], KU, 44, (x, y, 0)), lathe("ld", [(0, .0), (1.5, .0), (1.5, .05), (0, .05)], SW_, 32, (x, y, 0))] + [mutter((0, 0, 0), .11, MS, .08) for _ in range(0)]
        for i in range(10): b = math.tau * i / 10; ps.append(M(lathe("mu", [(0, 0), (.11, 0), (.11, .07), (.07, .12), (0, .12)], MS, 6), T(x + C(b) * 2.13, y + S(b) * 2.13, .22)))
    # Gurte, Pfeiler, Rippen
    for z, h, t, m in ((0, .7, .55, RA), (6.0, .5, .42, KU), (17.3, .9, .85, KU)): ps.append(lathe("gu", [(RW + .1, z), (RW - t, z), (RW - t - .06, z + h * .3), (RW - t * .8, z + h * .75), (RW - t * .5, z + h), (RW + .1, z + h), (RW + .1, z)], m, 128)); aussen_(ps[-1])
    ps += [torus("gt", (0, 0, z), RW - t, .09, MS, 128, 7) for z, t in ((6.62, .18), (17.1, .32), (.78, .36))]
    for i in range(16):
        a = 11.25 + 22.5 * i; q = [rb((0, 0, .6), (1.0, .6, 16.9), KE, .1, 3), rb((0, -.04, .6), (1.3, .8, .9), KU, .1, 3), rb((0, -.04, 16.2), (1.35, .85, 1.1), KU, .12, 3), rb((0, -.06, 6.0), (1.16, .74, .56), KU, .08, 3)] + [lathe("pn", [(0, 0), (.16, 0), (.15, .07), (0, .1)], MS, 12) for _ in range(0)]
        ps += [an(o, a, RW - .18) for o in q]; P = [(0, kuppel(t)[0] - .1, kuppel(t)[1] - .1) for t in np.linspace(0, 1.42, 16)]; ps.append(M(tube("ri", P, [.42] * 14 + [.34, .28], KU, 9, False), Rz(-G_(a))))
        for t in np.linspace(.12, 1.3, 9): r, z = kuppel(t); d = Vector((0, -C(t) / RW, -S(t) / 12.)).normalized(); ps.append(M(lathe("ni", [(0, 0), (.13, 0), (.11, .08), (0, .11)], MS, 8), Rz(-G_(a)) @ T(0, r - .1 + d.y * .42, z - .1 + d.z * .42) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4()))
    # Kuppel aus Kesselblech
    T_i = np.linspace(0, 1.42, 15); ps.append(lathe("ku", [(kuppel(t, RW + 1., 13.)[0], kuppel(t, RW + 1., 13.)[1]) for t in T_i] + [kuppel(t) for t in T_i[::-1]] + [(RW + 1., 18.)], KE, 128)); aussen_(ps[-1])
    for t in (.42, .85): r, z = kuppel(t); ps.append(torus("kr", (0, 0, z - .1), r - .12, .26, KU, 96, 8))
    r, z = kuppel(1.42); ps += [torus("or", (0, 0, z - .1), r, .42, KU, 48, 10), lathe("od", [(0, z + .3), (r, z + .3), (r, z + .6), (0, z + .6)], RA, 40)]
    # Bullaugen rundum, dahinter das Meer
    for a in (67.5, 90, 112.5, 135, 157.5, 202.5, 225, 247.5, 270, 292.5):
        q = [M(lathe("bu", [(1.55, -.25), (2.05, -.25), (2.1, .05), (2.0, .28), (1.72, .36), (1.58, .2), (1.55, -.25)], MS, 44), J), M(lathe("bg", [(0, -.05), (1.6, -.05), (1.6, .04), (0, .1)], A_("scheibe"), 40), J)] + [mutter((C(b) * 1.86, -.26, S(b) * 1.86), .10, KU, .08) for b in np.arange(10) * math.tau / 10]
        ps += [an(o, a, RW - .05, 11.6) for o in q]
    # Gang zum Filterwerk
    ps.append(M(lathe("tu", [(RE, 26.6), (RE, 29), (RE, 31), (RE, 33.5), (RE + .9, 33.5), (RE + .9, 26.6), (RE, 26.6)], KE, 64), T(0, 0, EIN) @ J)); aussen_(ps[-1])
    for y in (26.55, 28.9, 31.2, 33.3): ps.append(M(torus("tr", (0, 0, y), RE + .06, .2, KU, 64, 8), T(0, 0, EIN) @ J))
    ps += [mutter((C(b) * (RE + .62), -0, S(b) * (RE + .62)), .15, MS, .1) for b in ()] + [M(lathe("tk", [(RE, 0), (RE + 1.05, 0), (RE + 1.0, .22), (RE + .1, .3), (RE, .2), (RE, 0)], KU, 64), T(0, -26.85, EIN) @ Rx(-PI / 2))] + [M(lathe("mu", [(0, 0), (.16, 0), (.16, .1), (.11, .16), (0, .16)], MS, 6), T(C(b) * (RE + .56), -26.68, EIN + S(b) * (RE + .56)) @ Rx(-PI / 2)) for b in np.arange(14) * math.tau / 14]
    # Kronleuchter: drei Ringe aus Messing, Birnen daran
    ps.append(tube("kh", [(0, 0, 30.4), (0, 0, 24.6)], .12, MS, 10))
    for r, z, n in ((3.4, 24.8, 12), (2.2, 25.9, 8)):
        ps.append(torus("kl", (0, 0, z), r, .15, MS, 56, 9))
        for i in range(n):
            b = math.tau * i / n; x, y = C(b) * r, S(b) * r; ps += [lathe("kf", [(0, .0), (.14, .0), (.17, .1), (.15, .3), (0, .3)], MS, 12, (x, y, z + .1)), lathe("kb", [(0, .28), (.10, .28), (.16, .42), (.19, .56), (.15, .72), (0, .80)], mat("neon_birne", (1, .8, .5), 0, .2, 3.), 14, (x, y, z + .1))]
        ps += [tube("ks", [(C(b) * r, S(b) * r, z), (C(b) * r * .5, S(b) * r * .5, z + (1.5 if r > 3 else 1.3)), (0, 0, z + (2.6 if r > 3 else 2.2))], .05, MS, 6, False) for b in np.arange(4) * PI / 2]
    ps.append(lathe("kk", [(0, 23.9), (.25, 24.0), (.42, 24.3), (.30, 24.6), (.12, 24.8), (0, 24.8)], MS, 20))
    kol = [lathe("bo-colonly", [(0, -1.2), (28, -1.2), (28, 0), (0, 0)], BO, 40), ring("w1-colonly", RW + .1, RW + 1.2, -1., 6.2, W1, 48), schneide(ring("w2-colonly", RW + .1, RW + 1.2, 6.2, 18., W2, 48), loch(KE)), lathe("ku-colonly", [(kuppel(t, RW + 1., 13.)[0], kuppel(t, RW + 1., 13.)[1]) for t in np.linspace(0, PI / 2, 7)] + [kuppel(t, RW + .55, 12.5) for t in np.linspace(0, PI / 2, 7)[::-1]] + [(RW + 1., 18.)], KE, 40), M(lathe("tu-colonly", [(RE + .06, 26.6), (RE + .06, 33.6), (RE + .9, 33.6), (RE + .9, 26.6), (RE + .06, 26.6)], KE, 32), T(0, 0, EIN) @ J)]
    kol += [lathe("lr%d-colonly" % i, [(0, -.1), (2.25, -.1), (1.8, .88), (0, .88)], KU, 14, (*pol(a, RL)[:2], 0)) for i, a in enumerate(LOECHER)]; [aussen_(o) for o in kol]
    fertig("orgelsaal", ps, False, kol, 2.2, 12, None)
def pfeife(R, h, m, z0=2.1):
    """Eine Orgelpfeife: Fuss, Mund mit Ober- und Unterlippe, offenes Rohr mit Kranz"""
    MS = A_("messing"); SW_ = A_("schwarz"); f = z0 + 1.5 + R; zm = f + R * .55; o = [lathe("pf", [(R * .28, z0 - .05), (R * .34, z0), (R * .98, f), (R, f + .06), (R, h * .5 + f * .5), (R, h), (R * 1.03, h + .02), (R * 1.03, h + .10), (R * .90, h + .10), (R * .88, h - .7), (0, h - .7)], m, 20), torus("pk", (0, 0, h - .25), R * 1.02, R * .07, MS, 24, 6), torus("pq", (0, 0, f), R * 1.02, R * .06, MS, 24, 6)]
    def blatt(pts, m_, d, n=8):                                                 # flaches Blatt, das sich um die Pfeife legt; pts = [(Hoehe, halber Winkel)]
        v = []; q = []
        for e in (d, d + .03):
            for z, w in pts: v += [(S(w * (2 * i / n - 1)) * (R + e), -C(w * (2 * i / n - 1)) * (R + e), z) for i in range(n + 1)]
        k = n + 1; L = len(pts)
        for i in range(L - 1):
            for j in range(n): a, b = i * k + j, (i + 1) * k + j; c = L * k; q += [(a, a + 1, b + 1, b), (c + a, c + b, c + b + 1, c + a + 1)]
        for j in range(n): a = j; b = (L - 1) * k + j; c = L * k; q += [(a, c + a, c + a + 1, a + 1), (b, b + 1, c + b + 1, c + b)]
        for i in range(L - 1): a, b = i * k, (i + 1) * k; c = L * k; q += [(a, b, c + b, c + a), (a + n, c + a + n, c + b + n, b + n)]
        x = obj("bl", v, q, m_); aussen_(x); return x
    o += [blatt([(zm - R * .30, .62), (zm + R * .34, .62)], SW_, .0), blatt([(zm + R * .30, .74), (zm + R * .9, .70), (zm + R * 1.6, .50), (zm + R * 2.1, .22), (zm + R * 2.3, .04)], MS, .015), blatt([(zm - R * 1.0, .30), (zm - R * .7, .58), (zm - R * .26, .70)], MS, .015, 8)]; return o
def orgel():
    KU, MS, RA, HO, CR, RO, SW_, SI, KE = (A_(n) for n in "kupfer messing rahmen braun creme rot schwarz silber kessel".split()); ps = []; kol = []
    # Buehne mit zwei Stufen
    for r, z, m in ((10.2, .6, HO), (9.1, 1.2, HO)): ps += [lathe("bu", [(0, 0), (r, 0), (r, z - .08), (r - .08, z), (0, z)], m, 72, (0, 19.4, 0)), torus("bm", (0, 19.4, z - .03), r - .02, .07, MS, 72, 7)]
    for i in range(28): a = math.tau * i / 28; ps.append(rb((C(a) * 10.18, 19.4 + S(a) * 10.18, .1), (.16, .16, .36), MS, .04, 2)) if S(a) < .25 else None
    # Windlade, darauf die Pfeifen. Wo ein Horn steht, bleibt Platz
    ps += [sektor("wl", 23.9, 26.9, 0, 1.9, -66, 66, HO, 44, .08), sektor("wk", 23.75, 26.9, 1.9, 2.15, -66.3, 66.3, MS, 44, .05), sektor("wf", 23.8, 24.0, .5, 1.5, -64, 64, CR, 44, .04)] + [an(rb((0, 0, .35), (.22, .2, 1.45), MS, .05, 2), a, 23.84) for a in np.arange(-64, 65, 8)]
    hoehe = lambda a: 9.6 + 9.2 * max(math.exp(-(a / 15.) ** 2), .80 * math.exp(-((abs(a) - 37) / 9.) ** 2), .42 * math.exp(-((abs(a) - 62) / 6.) ** 2)); a = 0.; L = []
    while a < 64:
        h = hoehe(a); R = .30 + .030 * h; L.append((a, h, R)); nx = a
        for _ in range(4): R2 = .30 + .030 * hoehe(nx); nx = a + math.degrees((R + R2 + .10) / 25.3)
        a = nx
    n = 0
    for a, h, R in L:
        for s in ((1, -1) if a > 0 else (1,)):
            if any(abs(s * a - w) < math.degrees((R + 1.15) / 25.) for w, _ in HOERNER): continue
            n += 1; ps += [an(o, s * a, 25.3) for o in pfeife(R, h, (KU, SI, MS)[(int(round(a * 2)) + (s > 0)) % 3 if a > 1 else 0])]
    print("Pfeifen", n)
    for z in (8.2,): ps += [sektor("st", 23.86, 24.1, z, z + .5, -66, 66, HO, 44, .06), sektor("s2", 23.78, 23.9, z + .15, z + .35, -66, 66, MS, 44, .03)]
    for a in (-66.3, 66.3): ps += [an(rb((0, 0, 0), (.7, 2.6, 13.6), HO, .12, 3), a, 25.4), an(lathe("kn", [(0, 0), (.5, 0), (.56, .12), (.34, .3), (.30, .5), (.5, .8), (.56, 1.15), (.38, 1.5), (0, 1.62)], MS, 26), a, 24.9, 13.5)]
    # Standrohre der fuenf Hoerner
    for a, h in HOERNER:
        z0 = 0. if abs(a) > 66 else 2.1; ps += [an(lathe("sr", [(.78, z0), (.78, h - 1.5)], MS, 30), a, 23.6)] if False else [an(tube("sr", [(0, 0, z0), (0, 0, h - 1.45)], .78, MS, 30, False), a, 23.6), an(lathe("sf", [(.7, z0), (1.25, z0), (1.25, z0 + .18), (.98, z0 + .28), (.92, z0 + .8), (.7, z0 + .85)], KU, 32), a, 23.6), an(lathe("sg", [(.72, h - 1.75), (1.05, h - 1.75), (1.1, h - 1.6), (1.05, h - 1.4), (.72, h - 1.4)], KU, 32), a, 23.6)]
        for z in np.arange(z0 + 3.4, h - 2.2, 4.4): ps += [an(lathe("sb", [(.76, 0), (.94, 0), (.94, .34), (.76, .34)], KU, 30), a, 23.6, z), an(rb((0, 1.7, .02), (.34, 2.2, .3), KU, .05, 2), a, 23.6, z)]
        kol.append(an(lathe("h%d-colonly" % len(kol), [(0, z0), (.9, z0), (.9, h - 1.4), (0, h - 1.4)], MS, 12), a, 23.6))
    # Spieltisch: Hufeisen um Oktavia, drei Reihen Tasten, aussen Holz mit Muschel
    c = (0, 18.4); sk = lambda n, *q, **k: sektor(n, *q, c=c, **k); A0, A1 = 62, 298
    ps += [sk("tw", 5.15, 5.75, 1.2, 4.5, A0, A1, HO, segs=52, b=.08), sk("td", 4.95, 5.95, 4.5, 4.72, A0 - 1, A1 + 1, HO, segs=52, b=.07), sk("ts", 5.1, 5.9, 1.2, 1.6, A0 - .5, A1 + .5, HO, segs=52, b=.07)] + [sk("tl", 5.74, 5.80, z, z + .09, A0, A1, MS, segs=52, b=0) for z in (1.72, 4.28)]
    for a in np.linspace(A0 + 3, A1 - 3, 23): ps.append(M(rb((0, 0, 1.6), (.20, .16, 2.9), MS if abs(a - 180) > 14 else HO, .05, 2), T(c[0], c[1], 0) @ T(*pol(a, 5.76)) @ Rz(-G_(a))))
    for i in range(3):
        r0 = 3.35 + .58 * i; z = 2.9 + .36 * i; ps += [sk("mk", r0, r0 + .66, z - .34, z, A0 + 2, A1 - 2, HO, segs=48, b=.04)]; nt = 44 + 4 * i
        for k in range(nt):
            a = A0 + 4 + (A1 - A0 - 8) * (k + .5) / nt; w = (A1 - A0 - 8) / nt * PI / 180 * (r0 + .25) * .90; K = T(c[0], c[1], 0) @ T(*pol(a, r0 + .24, z)) @ Rz(-G_(a)); ps.append(M(q_((0, 0, .01), (w, .50, .10), CR, .018), K))
            if k % 7 not in (2, 6) and k < nt - 1: b = a + (A1 - A0 - 8) / nt / 2; ps.append(M(q_((0, .10, .11), (w * .5, .28, .09), SW_, .02), T(c[0], c[1], 0) @ T(*pol(b, r0 + .24, z)) @ Rz(-G_(b))))
    for s in (-1, 1):                                                             # Registerknoepfe an den Enden
        for i in range(3):
            for j in range(5): a = 180 + s * (100 + i * 5); p = pol(a, 4.9); ps.append(M(lathe("re", [(0, 0), (.05, 0), (.05, .22), (.13, .25), (.14, .32), (0, .36)], (CR, RO, MS)[j % 3], 14), T(c[0] + p[0], c[1] + p[1], 3.0 + .28 * j) @ Rz(-G_(a)) @ J))
    for a in np.linspace(-70, 70, 11): q = Vector((S(G_(a)), 0, C(G_(a)))); ps.append(tube("mu", [(0, 12.58, 2.0), tuple(Vector((0, 12.46, 2.0)) + q * .9), tuple(Vector((0, 12.52, 2.0)) + q * 1.85)], [.10, .20, .13], MS, 8))
    ps += [sphere("mp", (0, 12.45, 2.0), .28, CR, 18, 12), torus("sk", (0, 18.4, 1.24), 1.95, .1, MS, 40, 8), lathe("ho", [(0, 1.2), (1.9, 1.2), (1.9, 1.5), (1.6, 1.6), (1.55, 2.2), (1.85, 2.4), (1.9, 2.65), (1.7, 2.85), (0, 2.95)], RO, 40, (0, 18.4, 0))]
    # Notenpult mit Blaettern, vorn die Halterung fuer die Birne
    ps += [M(rb((0, 0, 0), (2.5, .10, 1.45), HO, .05, 3), T(0, 12.9, 4.80) @ Rx(-.42)), M(rb((0, .16, -.05), (2.5, .28, .10), HO, .03, 2), T(0, 12.9, 4.80) @ Rx(-.42))] + [M(rb((x, .065, .06), (1.05, .012, 1.3), CR, .004, 1), T(0, 12.9, 4.80) @ Rx(-.42) @ Rz(w)) for x, w in ((-.56, .03), (.56, -.03))]
    for x in (-.56, .56):
        for l in range(4): ps += [M(rb((x, .075, .22 + .28 * l + .032 * k), (.90, .004, .006), SW_, 0., 1), T(0, 12.9, 4.80) @ Rx(-.42)) for k in range(5)] + [M(sphere("no", (x - .36 + .12 * k, .078, .24 + .28 * l + .032 * ((k * 3 + l) % 5)), (.030, .004, .022), SW_, 8, 5), T(0, 12.9, 4.80) @ Rx(-.42)) for k in range(7)]
    ps += [tube("bh", [(0, 12.95, 4.6), (0, 12.3, 4.75), (0, 11.75, 5.5), (0, 11.5, 6.35), (0, 11.05, 6.62), (0, 10.7, 6.45)], [.10, .09, .08, .08, .08, .09], MS, 10), lathe("bs", [(0, 6.02), (.24, 6.02), (.28, 6.1), (.26, 6.42), (.12, 6.5), (0, 6.52)], MS, 22, (0, 10.7, 0))]
    # vier Rohre hinten auf der Buehne: darin verschwinden ihre anderen Arme
    for x, y in ((-2.0, 22.1), (2.0, 22.1), (-4.8, 21.6), (4.8, 21.6)): ps += [lathe("al", [(.72, 1.1), (1.12, 1.1), (1.15, 1.3), (1.0, 1.42), (.95, 1.75), (.8, 1.82), (.72, 1.7), (.72, 1.1)], KU, 32, (x, y, 0)), lathe("ad", [(0, 1.2), (.75, 1.2), (.75, 1.25), (0, 1.25)], SW_, 24, (x, y, 0))]
    kol += [lathe("bu-colonly", [(0, 0), (10.2, 0), (10.2, .6), (9.1, .6), (9.1, 1.2), (0, 1.2)], HO, 32, (0, 19.4, 0)), sektor("wl-colonly", 23.9, 26.9, 0, 2.1, -66, 66, HO, 20, 0), sektor("pf-colonly", 24.5, 26.5, 2., 17., -66, 66, HO, 20, 0), sektor("tw-colonly", 3.5, 5.75, 1.2, 4.7, A0, A1, HO, 24, 0, c)]; [aussen_(o) for o in kol]
    fertig("okt_orgel", ps, False, kol, 1.6, 12, None)
def horn():
    """Schalltrichter mit Bogen. Ursprung auf der Achse vom Standrohr, in Hoehe der Trichtermitte; blaest nach vorn"""
    MS = A_("messing"); KU = A_("kupfer"); RO = A_("rot"); B = [(0, -1.55 * (1 - C(t)) , -1.55 + 1.55 * S(t)) for t in np.linspace(0, PI / 2, 9)]; ps = [tube("bo", [(0, 0, -1.6)] + B + [(0, -1.75, 0)], .78, MS, 30, False), M(torus("b1", (0, 0, 1.7), .82, .12, KU, 34, 8), J)]
    a = [(.78, 1.6), (.82, 2.2), (.96, 2.9), (1.28, 3.55), (1.74, 4.05), (2.22, 4.36), (2.42, 4.44), (2.44, 4.50), (2.38, 4.52), (2.16, 4.42), (1.68, 4.10), (1.20, 3.60), (.88, 2.94), (.74, 2.2), (.70, 1.7), (.78, 1.6)]
    t = lathe("ta", a, MS, 48); aussen_(t); t.data.materials.append(RO)
    for p in t.data.polygons: q = p.center; r = Vector((q.x, q.y, 0)).normalized(); p.material_index = 1 if p.normal.dot(r) < .05 and p.normal.dot(Vector((0, 0, 1))) > -.2 else 0
    ps += [M(t, J), M(torus("tr", (0, 0, 4.47), 2.43, .11, KU, 56, 9), J), M(lathe("tk", [(0, 1.72), (.74, 1.72), (.74, 1.76), (0, 1.76)], A_("schwarz"), 28), J)]
    fertig("okt_horn", ps, False, (), 1.0, 14, None)
def kleinkram():
    # Noten als Geschosse
    LI = Q_("lila"); PI_ = Q_("pink"); MS = A_("messing"); k = lambda x, z: M(sphere("ko", (0, 0, 0), (.40, .27, .29), LI, 24, 16), T(x, 0, z) @ Ry(-.38))
    fa = [(.34, 0, -.42), (.34, 0, .74)]; f = [tube("ha", fa, .075, LI, 10), k(0, -.48), M(flosse([(0, 0, .78), (.10, 0, .42), (.46, 0, .16), (.50, 0, -.22), (.40, 0, -.02), (.02, 0, .30)], PI_, .07), T(.34, 0, 0))]; fertig("note0", f, False, (), .4, 14, None); reset()
    LI = Q_("lila"); PI_ = Q_("pink"); k = lambda x, z: M(sphere("ko", (0, 0, 0), (.34, .24, .25), LI, 22, 14), T(x, 0, z) @ Ry(-.38)); f = [k(-.62, -.56), k(.38, -.46), tube("h1", [(-.33, 0, -.5), (-.33, 0, .62)], .065, LI, 10), tube("h2", [(.67, 0, -.4), (.67, 0, .74)], .065, LI, 10), M(rb((0, 0, -.13), (1.14, .17, .26), PI_, .07, 4), T(.17, 0, .68) @ Ry(-.118))]; fertig("note1", f, False, (), .4, 14, None); reset()
    # Notenmarke fuer das Meisterstueck: runder Teppich aus Mosaik mit Violinschluessel
    MS = A_("messing"); ps = [lathe("pl", [(0, 0), (1.5, 0), (1.5, .10), (1.42, .16), (0, .16)], A_("nacht"), 48), torus("pr", (0, 0, .14), 1.46, .07, MS, 48, 8)]; n = lambda o: M(o, T(0, 0, .15))                          # Achtelnote
    ps += [n(M(lathe("vk", [(0, 0), (.36, 0), (.36, .05), (0, .05)], NE("gelb"), 28), T(-.20, -.62, 0) @ Rz(.35) @ Matrix.Diagonal((1, .72, 1, 1)))), n(q_((.10, .16, 0), (.11, 1.5, .05), NE("gelb"), .01)), n(M(flosse([(0, 0, .78), (.16, 0, .48), (.50, 0, .22), (.52, 0, -.16), (.40, 0, .06), (.02, 0, .40)], NE("gelb"), .05), T(.10, .12, .025) @ Rx(-PI / 2)))]; fertig("okt_marke", ps, True, (), .5, 14, None)
def kette_(f, pts, rr, namen, m, ab=(0., 1.), segs=18, naepfe=None, seite=(0, 0, -1), np_=14, vor=None):
    """Fangarm als ein Schlauch, weich auf die Knochenkette namen verteilt. ab: Anteile, an denen der erste Knochen anfaengt und der letzte aufhoert; seite: wohin die Saugnaepfe zeigen"""
    P, q = fein(pts, rr, 7); L = [0.]
    for a, b in zip(P, P[1:]): L.append(L[-1] + (b - a).length)
    L = [l / L[-1] for l in L]; n = len(namen)
    def gew(co):
        i = min(range(len(P)), key=lambda j: (P[j] - Vector(co)).length_squared); t = max(0., min(n - 1e-4, (L[i] - ab[0]) / (ab[1] - ab[0]) * n)); k = int(t); u = t - k; d = {}
        if vor and k == 0 and u < .5: w = .5 + u; return {vor: 1 - w, namen[0]: w}
        if u < .5 and k > 0: w = .5 + u; d = {namen[k - 1]: 1 - w, namen[k]: w}
        elif u >= .5 and k < n - 1: w = 1.5 - u; d = {namen[k]: w, namen[k + 1]: 1 - w}
        else: d = {namen[k]: 1.}
        return d
    f.add(tube("ar", P, q, m, segs), gew)
    if naepfe:
        for j in range(np_):
            t = .24 + .72 * j / (np_ - 1); i = min(range(len(L)), key=lambda a: abs(L[a] - t)); d = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized(); s_ = Vector(seite(t) if callable(seite) else seite); s_ = (s_ - d * s_.dot(d)).normalized(); x = d.cross(s_)
            for e in (-1, 1): c = P[i] + d * (.0 if e < 0 else .0) + (s_ * .86 + x * e * .50) * q[i]; r = q[i] * .30; K = Matrix.Translation(c) @ (s_ * .86 + x * e * .5).to_track_quat("Z", "Y").to_matrix().to_4x4(); g = gew(P[i]); o = M(lathe("sn", [(0, -.05 * r), (r * .55, 0), (r * .8, r * .35), (r * 1.1, r * .30), (r * 1.15, -.1 * r), (r * .95, -.5 * r)], naepfe, 12), K); aussen_(o) if False else None; f.add(o, (lambda g_: lambda co: g_)(g))
    return P, q
def oktavia():
    """Die Kuenstlerin selbst. Ursprung = Saalboden unter ihrem Hocker, Blick nach vorn (-y)"""
    f = Figur(); A = f.add; G = Q_("beere"); G2 = Q_("beere2"); H = Q_("creme"); W_ = WE(); GO = A_("gold"); RO = A_("rot"); TU = A_("tuerkis")
    hk = lambda co: (lambda w: {"head": w, "body": 1 - w} if 0 < w < 1 else ({"head": 1.} if w >= 1 else {"body": 1.}))((co.z - 4.9) / .9)
    ko = lathe("ko", [(0, 2.75), (1.0, 2.75), (1.75, 2.85), (2.0, 3.2), (1.85, 3.7), (1.45, 4.3), (1.15, 4.9), (1.12, 5.35), (1.5, 5.8), (2.05, 6.35), (2.38, 7.1), (2.42, 7.8), (2.2, 8.6), (1.75, 9.25), (1.1, 9.7), (.45, 9.9), (0, 9.95)], G, 44)
    for v in ko.data.vertices:
        if v.co.z > 5.4: v.co.y = v.co.y * .93 - .12 * S(min(1., (v.co.z - 5.4) / 2.) * PI / 2)
    A(ko, hk); kf = (0, -.12, 7.45); kr = (2.42, 2.25, 2.5); F = lambda x, z: -.12 - 2.25 * math.sqrt(max(.02, 1 - (x / kr[0]) ** 2 - ((z - 7.45) / 2.62) ** 2))
    # Halskrause
    n = 168; m = 7; v = []; q = []
    for j in range(m):
        u = j / (m - 1); r = 1.12 + 1.42 * u
        for i in range(n): a = math.tau * i / n; v.append((C(a) * r, S(a) * r * .96, 5.18 + .10 * u - .22 * u * u + S(a * 21) * .25 * u))
    for j in range(m - 1): q += [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for i in range(n)]
    kr_ = obj("kr", v, q, W_); mod(kr_, "SOLIDIFY", thickness=.05, offset=0); A(kr_, "krause"); A(torus("kb", (0, 0, 5.16), 1.17, .11, TU, 44, 9), "krause"); A(sphere("br", (0, -1.28, 5.12), (.24, .14, .28), A_("perle"), 20, 14), "krause"); A(torus("bf", (0, -1.26, 5.12), .27, .05, GO, 26, 7, Euler((PI / 2, 0, 0))), "krause")
    # Augen mit Lidschatten und Wimpern, geschwungene Brauen
    for s in (-1, 1):
        x = s * .86; z = 7.75; y = F(.86, 7.75) + .12; auge(f, (x, y, z), .62, "head", "gruen", TU, .32, (-s * .05, -.03), dr=.60)
        for i in range(4): a = .15 + .42 * i; p = Vector((x + s * .60 * C(a), y - .30, z + .34 + .22 * S(a))); d = Vector((s * (.40 + .06 * i) * C(a * .8), -.30, .30 + .10 * i)); A(tube("wi", [p, p + d * .55 + Vector((0, 0, -.03)), p + d], [.045, .034, .010], SW(), 7), "eye.L" if s > 0 else "eye.R")
        P, r = fein([(s * .34, F(.34, 8.62) - .02, 8.62), (s * .80, F(.80, 8.95) - .03, 8.95), (s * 1.30, F(1.30, 8.86) - .03, 8.86), (s * 1.62, F(1.62, 8.50) - .02, 8.50)], [.06, .10, .075, .03], 5); A(tube("bu", P, r, G2, 9), "brow.L" if s > 0 else "brow.R")
        bk = sphere("bk", (s * 1.45, F(1.45, 7.0) + .05, 7.0), (.34, .12, .24), Q_("pink"), 18, 12); A(M(bk, Matrix()), "head"); oh = Vector((s * 2.36, -.30, 6.75)); A(tube("oh", [oh + Vector((0, 0, .32)), oh], .035, GO, 7), "ohr"); A(sphere("op", oh + Vector((0, 0, -.22)), .24, A_("perle"), 20, 14), "ohr"); A(torus("or", oh + Vector((0, 0, .02)), .10, .035, GO, 18, 6), "ohr")
    A(sphere("sf", (-.62, F(.62, 6.55) - .01, 6.55), (.055, .03, .055), G2, 12, 8), "head")
    # Mund: Hoehle, volle Lippen, Zunge
    my = F(0, 6.52); A(sphere("mh", (0, my + .06, 6.52), (.34, .12, .17), SW(), 24, 14), "mouth"); A(sphere("zu", (0, my + .0, 6.43), (.20, .08, .07), Q_("rosa"), 16, 10), "mouth")
    for o_, z0, k in ((1, .11, 1), (0, -.11, 1)):
        pt = [(-.42, 0), (-.24, .11 if o_ else -.13), (-.07, .145 if o_ else -.185), (0, .105 if o_ else -.19), (.07, .145 if o_ else -.185), (.24, .11 if o_ else -.13), (.42, 0)]; P, r = fein([(a, F(a, 6.52) - .02, 6.52 + b) for a, b in pt], [.03, .085, .10, .085, .10, .085, .03] if o_ else [.03, .09, .125, .13, .125, .09, .03], 5); A(tube("li", P, r, RO, 10), "mouth")
    # Hochsteckfrisur: zwei Locken, ein Dutt, der Taktstock steckt darin
    def locke(p, s, k, n_): P = []; r = []; [(P.append(Vector(p) + Vector((s * (.30 + .10 * i * .5) * 0, 0, 0)) + Vector((s * k * (1 - i / 46.) * C(i * .30) , -.10 * i / 46. * 3, k * (1 - i / 46.) * S(i * .30)))), r.append(.24 * (1 - i / 60.))) for i in range(40)]; return tube("lo", P, r, n_, 12)
    A(sphere("du", (0, .15, 9.95), (1.15, 1.05, .62), G2, 32, 20), "hut"); A(sphere("d2", (0, .15, 10.72), (.80, .76, .58), G2, 28, 18), "hut"); A(torus("db", (0, .15, 10.28), .80, .12, GO, 36, 9), "hut")
    for s in (-1, 1): A(locke((s * .95, -.95, 9.62), s, .52, G2), "hut")
    A(M(lathe("ts", [(0, -1.9), (.035, -1.9), (.055, .9), (0, .9)], W_, 12), T(.1, .1, 10.62) @ Ry(1.12) @ Rx(.12)), "hut"); A(M(lathe("tg", [(0, .85), (.10, .87), (.19, 1.05), (.16, 1.35), (.06, 1.5), (0, 1.5)], A_("kork"), 18), T(.1, .1, 10.62) @ Ry(1.12) @ Rx(.12)), "hut")
    for i in range(3): A(sphere("pe", (S(-.5 + .5 * i) * .9, .15 - C(-.5 + .5 * i) * .86, 10.30), .12, A_("perle"), 14, 10), "hut")
    # Arme: vier spielen, vier stecken hinten in den Rohren
    u_ = lambda t: (0, .0 if t < .5 else .3, -1)
    for s, n_ in ((1, "L"), (-1, "R")):
        kette_(f, [(s * .9, -.5, 3.7), (s * 2.0, -1.3, 4.55), (s * 2.75, -2.3, 5.15), (s * 2.55, -3.25, 4.75), (s * 1.95, -3.8, 4.10), (s * 1.45, -4.0, 3.72)], [.60, .50, .41, .33, .25, .13], ["a%s%d" % (n_, i) for i in range(3)], G, (.10, 1.), 18, H, lambda t: (0, .4, -1) if t < .6 else (0, .9, -.5), 11, "body")
        kette_(f, [(s * 1.1, .1, 3.7), (s * 2.5, .0, 4.85), (s * 3.55, -.45, 5.35), (s * 4.10, -1.05, 4.85), (s * 4.10, -1.55, 4.2), (s * 3.95, -1.95, 3.85)], [.58, .48, .39, .31, .23, .12], ["b%s%d" % (n_, i) for i in range(3)], G, (.10, 1.), 18, H, lambda t: (-s * .3, .2, -1) if t < .6 else (-s * .8, .3, -.4), 11, "body")
        for p, r in (([(s * .8, .8, 3.6), (s * 1.3, 2.0, 4.5), (s * 1.85, 3.2, 3.9), (s * 2.0, 3.7, 2.4), (s * 2.0, 3.7, .6)], [.58, .50, .46, .44, .42]), ([(s * 1.1, .5, 3.6), (s * 2.7, 1.5, 4.9), (s * 4.3, 2.8, 4.3), (s * 4.8, 3.2, 2.6), (s * 4.8, 3.2, .6)], [.56, .50, .46, .44, .42])): kette_(f, p, r, ["body", "root"], G, (.0, .75), 16)
        A(torus("rg", (0, 0, 0), .47, .075, GO, 26, 8), "a%s1" % n_); M(f.P[-1], T(s * 2.72, -2.55, 5.10) @ Vector((-.1 * s, -.9, -.35)).to_track_quat("Z", "Y").to_matrix().to_4x4() @ Matrix.Scale(.95, 4)); A(torus("rg", (0, 0, 0), .44, .075, GO, 26, 8), "b%s1" % n_); M(f.P[-1], T(s * 3.60, -.48, 5.33) @ Vector((.7 * s, -.6, -.15)).to_track_quat("Z", "Y").to_matrix().to_4x4())
    K_ = {"root": ((0, 0, 0), (0, 0, .5), None), "body": ((0, 0, 2.8), (0, 0, 4.6), "root"), "krause": ((0, 0, 5.1), (0, 0, 5.5), "body"), "head": ((0, 0, 5.2), (0, 0, 7.4), "body"), "hut": ((0, .1, 9.6), (0, .1, 10.6), "head"), "ohr": ((0, -.3, 7.05), (0, -.3, 6.6), "head"), "mouth": ((0, my, 6.52), (0, my, 6.8), "head")}
    for s, n_ in ((1, "L"), (-1, "R")):
        K_["eye." + n_] = ((s * .86, F(.86, 7.75) + .12, 7.75), (s * .86, F(.86, 7.75) + .12, 8.1), "head"); K_["brow." + n_] = ((s * .95, -2.0, 8.85), (s * .95, -2.0, 9.1), "head")
        for c_, pt in (("a", [(s * 1.3, -.8, 4.0), (s * 2.72, -2.2, 5.12), (s * 2.35, -3.5, 4.5), (s * 1.45, -4.0, 3.72)]), ("b", [(s * 1.5, .05, 4.05), (s * 3.3, -.35, 5.3), (s * 4.13, -1.2, 4.7), (s * 3.95, -1.95, 3.85)])):
            for i in range(3): K_["%s%s%d" % (c_, n_, i)] = (pt[i], pt[i + 1], "%s%s%d" % (c_, n_, i - 1) if i else "body")
    def z(*d):
        o = {}
        for x in d:
            for k, w in x.items(): o[k] = {**(o[k] if isinstance(o.get(k), dict) else {}), **(w if isinstance(w, dict) else {"r": w})}
        return o
    bl = lambda t, *ts: (lambda k: {"eye.L": {"s": (1, 1, k)}, "eye.R": {"s": (1, 1, k)}})(1 - .92 * max([0.] + [1 - abs(t - a) / .035 for a in ts])); au = lambda k: {"eye.L": {"s": (1, 1, k)}, "eye.R": {"s": (1, 1, k)}}; mu = lambda w, h: {"mouth": {"s": (w, 1, h)}}
    br = lambda l, k=0.: {"brow.L": {"l": (0, 0, l), "r": (0, k, 0)}, "brow.R": {"l": (0, 0, l), "r": (0, -k, 0)}}
    def druck(t, hub, schl):                                                      # Arme heben und schlagen; schl: (Arm, Phase)
        o = {}
        for n_, ph in schl: h = hub * max(0., S(T_(t) * 1 + ph)) ** .7; e = -1 if "L" in n_ else 1; o[n_ + "0"] = (-h * .6, e * h * .45, 0); o[n_ + "1"] = (-h * .7, 0, 0); o[n_ + "2"] = (h * .9, 0, 0)
        return o
    def arme(r0, r1, r2, sp=0.):                                                  # alle vier gleich: hoch, Ellbogen, Spitze
        o = {}
        for n_ in ("aL", "aR", "bL", "bR"): e = (-1 if "L" in n_ else 1) * (-1 if r0 < -25 else 1); o[n_ + "0"] = (r0, e * sp, 0); o[n_ + "1"] = (r1, e * sp * .4, 0); o[n_ + "2"] = (r2, 0, 0)
        return o
    wieg = lambda t, k: {"body": {"r": (1.5 * k * C(T_(t) * 2), 4 * k * S(T_(t)), 0), "s": (1 + .02 * k * S(T_(t) * 2), 1 + .02 * k * S(T_(t) * 2), 1 - .02 * k * S(T_(t) * 2))}, "head": {"r": (2 * k * S(T_(t) * 2), 6 * k * S(T_(t) - .5), 6 * k * S(T_(t) + .6))}, "hut": {"r": (-3 * k * C(T_(t) * 2), -4 * k * S(T_(t) - 1.1), 0)}, "ohr": {"r": (0, -12 * k * S(T_(t) - 1.2), 0)}, "krause": {"r": (0, 3 * k * S(T_(t) - .8), 0)}}
    vier = lambda t, h: druck(t * 2, h, (("aL", 0), ("aR", PI), ("bL", PI * .5), ("bR", PI * 1.5)))
    M0 = {}; HOCH = z(arme(-58, -30, -20, 46), {"body": {"s": (.94, .94, 1.08)}, "head": {"r": (-14, 0, 0)}, "hut": {"r": (6, 0, 0)}}, mu(1.0, 2.1), br(.16)); SCHL = z(arme(10, 6, 4, 0), {"body": {"s": (1.07, 1.07, .91), "r": (8, 0, 0)}, "head": {"r": (14, 0, 0)}, "hut": {"r": (-8, 0, 0)}}, mu(1.2, .7), br(-.10, 10))
    MATT = z(arme(14, 10, 24, 16), {"body": {"r": (12, 0, 0), "s": (1.05, 1.05, .90)}, "head": {"r": (24, 0, 8)}, "hut": {"r": (10, 0, 14)}, "krause": {"r": (5, 0, 0)}}, mu(.9, 1.9), br(.14, -12), au(.55))
    f.fertig("oktavia", K_, [
        ("spiel-loop", 2.0, lambda t: z(wieg(t, 1), vier(t, 20), mu(1, .75), bl(t, .3), br(.05 * S(T_(t) * 2)))),
        ("wild-loop", 1.0, lambda t: z(wieg(t, 1.8), vier(t, 34), mu(1.15, 1 + .9 * abs(S(T_(t) * 2))), br(-.08, 10))),
        ("ruf", 1.0, lambda t: keys(t, [(0, M0), (.55, HOCH), (.82, HOCH), (.95, SCHL), (1, SCHL)])),
        ("wach", 1.4, lambda t: keys(t, [(0, z(au(.1), {"head": {"r": (10, 0, 0)}})), (.25, z(au(1.12), {"head": {"r": (-8, 0, 0)}}, br(.2), mu(.7, 1.6))), (.55, z(au(1.1), {"head": {"r": (10, 0, 0)}, "body": {"r": (8, 0, 0)}}, br(-.1, 12), mu(1, .8))), (1, M0)])),
        ("luft", .9, lambda t: keys(t, [(0, M0), (.25, z({"head": {"r": (-10, 0, 0)}, "body": {"s": (1.05, 1.05, 1.04)}}, au(1.15), mu(.8, 1.5), br(.2), arme(-20, -10, 0, 20))), (1, MATT)])),
        ("luft-loop", 1.2, lambda t: z(MATT, {"body": {"r": (12 + 1.5 * S(T_(t)), 0, 0), "s": (1.05 + .03 * S(T_(t)), 1.05 + .03 * S(T_(t)), .90 + .03 * S(T_(t)))}, "head": {"r": (24 + 4 * S(T_(t) + .7), 0, 8)}}, mu(.9, 1.7 + .7 * S(T_(t))))),
        ("treffer", 1.0, lambda t: keys(t, [(0, MATT), (.14, z(arme(-64, -24, -30, 60), {"body": {"s": (1.14, 1.14, .84)}, "head": {"r": (-26, 0, -12)}, "hut": {"r": (22, 0, -16)}}, au(.08), mu(1.3, 2.6), br(.22))), (.45, z(arme(-50, -30, -10, 50), {"head": {"r": (-10, 0, 16)}, "hut": {"r": (-10, 0, 10)}}, au(.08), mu(1.1, 2.2), br(.18))), (1, M0)])),
        ("wut", 1.5, lambda t: z(keys(t, [(0, M0), (.3, z(arme(-10, -6, 0, 10), {"body": {"s": (1.08, 1.08, .90)}, "head": {"r": (12, 0, 0)}}, br(-.14, 16), mu(.8, .6))), (.5, z(arme(-66, -26, -24, 50), {"body": {"s": (.95, .95, 1.10)}, "head": {"r": (-10, 0, 0)}}, br(-.14, 18), mu(1.3, 2.7))), (.85, z(arme(-60, -30, -20, 46), {"body": {"s": (.95, .95, 1.10)}, "head": {"r": (-8, 0, 0)}}, br(-.14, 18), mu(1.3, 2.5))), (1, M0)]), {"ohr": {"r": (0, 16 * S(t * 40) * S(PI * t), 0)}})),
        ("talk-loop", 1.2, lambda t: z(wieg(t, .8), {"aL0": (-26 + 8 * S(T_(t)), -24, 0), "aL1": (-20, 0, 0), "aL2": (-10 * S(T_(t) * 2), 0, 0), "aR0": (-8, 8 + 6 * S(T_(t) * 2), 0)}, mu(1.02 - .2 * abs(S(T_(t) * 3)), .8 + 1.5 * abs(S(T_(t) * 3 + .4))), bl(t, .62), br(.08 * S(T_(t) * 2)))),
        ("stolz-loop", 2.4, lambda t: z(wieg(t, .6), {"head": {"r": (-7, 3 * S(T_(t)), 5 * S(T_(t) + .6))}}, mu(1, .7), bl(t, .2, .8), br(.08), au(.86 - .8 * max(0, 1 - abs(t - .5) / .05)))),
        ("sorge-loop", 2.0, lambda t: z(arme(6, 4, 8, 6), {"body": {"r": (6, 0, 2 * S(T_(t)))}, "head": {"r": (14, 0, 7 * S(T_(t)))}, "hut": {"r": (4, 0, 6)}}, mu(.8, 1.0 + .2 * S(T_(t) * 2)), bl(t, .5), br(.15, -14))),
        ("jubel-loop", 1.0, lambda t: z(wieg(t, 1.5), arme(-54 + 8 * S(T_(t) * 2), -22, -18, 44 + 8 * S(T_(t))), {"body": {"l": (0, 0, .12 * abs(S(T_(t)))), "s": (1 + .04 * C(T_(t) * 2), 1 + .04 * C(T_(t) * 2), 1 - .05 * C(T_(t) * 2))}}, mu(1.25, 1.9), br(.14))),
        ("verbeug", 2.0, lambda t: keys(t, [(0, M0), (.30, z(arme(-30, -20, -10, 40), {"head": {"r": (-6, 0, 0)}}, mu(1.1, .8))), (.55, z(arme(4, 0, -6, 46), {"body": {"r": (22, 0, 0)}, "head": {"r": (22, 0, 0)}, "hut": {"r": (4, 0, 0)}}, au(.1), mu(1, .7))), (.72, z(arme(4, 0, -6, 46), {"body": {"r": (22, 0, 0)}, "head": {"r": (22, 0, 0)}, "hut": {"r": (4, 0, 0)}}, au(.1), mu(1, .7))), (1, M0)]))])
def arm():
    """Einer ihrer Arme, kommt aus dem Rohr im Boden. Ursprung = Saalboden, schlaegt nach vorn"""
    f = Figur(); G = Q_("beere"); H = Q_("creme"); N = 10; L = 13.; n = ["c%d" % i for i in range(N)]; z_ = [-2.6 + (L + 2.6) * i / 12 for i in range(13)]
    kette_(f, [(0, 0, a) for a in z_], [1.12 - .92 * max(0., i / 12.) ** 1.15 for i in range(13)], n, G, (2.6 / (L + 2.6), 1.), 20, H, (0, -1, 0), 22)
    for z0, r in ((9.2, .50),): f.add(torus("rg", (0, 0, z0), r, .09, A_("gold"), 28, 8), "c7")
    K_ = {"root": ((0, 0, 0), (0, 0, .5), None)}
    for i in range(N): K_[n[i]] = ((0, 0, L * i / N), (0, 0, L * (i + 1) / N), n[i - 1] if i else "root")
    w = lambda fn, **k: {**{n[i]: {"r": fn(i)} for i in range(N)}, **k}; ruhe = lambda t, k=1.: w(lambda i: ((3 + 3.2 * S(T_(t) - i * .55)) * k * (.4 + i * .11) - 2.5, 4.2 * k * S(T_(t) - i * .6 + 1.3) * (.4 + i * .11), 0)); hin = lambda t, z0: {**t, "root": {"l": (0, 0, z0)}}
    def dazu(a, b, k): return {m: {"r": tuple(x + (y - x) * k for x, y in zip(a[m].get("r", (0, 0, 0)), b[m].get("r", (0, 0, 0)))), "l": tuple(x + (y - x) * k for x, y in zip(a[m].get("l", (0, 0, 0)), b[m].get("l", (0, 0, 0))))} for m in set(a) & set(b)}
    HOL = hin(w(lambda i: (-13 + i * 1.2, 0, 0)), 0); LIEG = hin(w(lambda i: ([38, 32, 18, 6, 0, -2, -2, -3, -6, -12][i], 0, 0)), 0); UNT = -15.
    kru = hin(w(lambda i: (22, 6, 0)), UNT); R0 = hin(ruhe(0), 0); FEG = lambda t: hin(w(lambda i: ([30, 20, 10, 2, 0, -1, -2, -4, -8, -12][i] + 2 * S(T_(t) - i * .6), 0, 3 * S(T_(t) - i * .5))), 0)
    f.fertig("okt_arm", K_, [("weg", .2, lambda t: kru), ("raus", 1.0, lambda t: dazu(kru, R0, ease(min(1., t * 1.05)))), ("wiegt-loop", 2.0, lambda t: hin(ruhe(t), 0)), ("hol", .5, lambda t: dazu(R0, HOL, ease(t))), ("schlag", .25, lambda t: dazu(HOL, LIEG, t * t)), ("haftet-loop", .5, lambda t: dazu(LIEG, hin(w(lambda i: ([38, 32, 18, 6, 0, -2, -2, -3, -2, 4][i], 0, 0)), 0), .5 + .5 * S(T_(t)))), ("hoch", .75, lambda t: dazu(LIEG, R0, ease(t))), ("runter", .8, lambda t: dazu(R0, kru, ease(t))), ("feg-loop", 1.0, FEG), ("vorfeg", .5, lambda t: dazu(R0, FEG(0), ease(t))), ("nachfeg", .6, lambda t: dazu(FEG(0), R0, ease(t)))])
if __name__ == "__main__": haupt(globals())
