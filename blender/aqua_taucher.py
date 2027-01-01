"""Aquarialand: der Riesentaucher (24 m, hohl, zum Hindurchschwimmen) und die grosse Schatztruhe. Masse x/y/z in Metern, y = -z im Spiel.
   Ursprung jeweils auf dem Kies. Beide schauen nach -y"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aqua_stoff import *
from aqua_burg import schneide
from aqua_wald import verschmolzen
from traum_teile import fein
from traum_ufer import brett
from zirkus import schrift
AZ = lambda: A_("anzug")
def kette(P, ra, rb=None, n=14, m=None):
    """Kugeln von Punkt zu Punkt, Radien laufen mit"""
    o = []; P = [Vector(p) for p in P]; R = ra if isinstance(ra, (list, tuple)) else [ra] * len(P)
    for i in range(len(P) - 1):
        k = max(2, int((P[i + 1] - P[i]).length / .55))
        for j in range(k + (i == len(P) - 2)): t = j / k; r = R[i] + (R[i + 1] - R[i]) * t; o.append(sphere("ke", tuple(P[i].lerp(P[i + 1], t)), (r, r, r), m or AZ(), 22, 14))
    return o
KNIE = [(3.0, 0, 7.0), (-3.0, 0, 7.0)]
GANG = {"stiefel": [(3.0, 5.0, 1.95), (3.0, 1.0, 2.1), (3.0, -.3, 2.6)], "bein": [(3.0, -.1, 2.6), (3.0, 0, 7.0), (2.1, 0, 11.0)], "bein2": [(-3.0, .3, 2.6), (-3.0, 0, 7.0), (-2.1, 0, 11.0)], "rumpf": [(0, 0, 11.6), (0, 0, 13.9)], "hals": [(0, 0, 13.9), (0, 0, 16.4), (0, 0, 20.4)], "tasche": [(3.0, 0, 7.0), (5.6, 0, 6.8)], "arm": [(0, 0, 14.3), (4.1, 0, 14.5), (6.1, -.4, 12.6)], "arm2": [(0, 0, 14.3), (-4.1, 0, 14.5), (-6.1, -.4, 12.6)]}
def taucher():
    G = GANG; au = []
    for s in (1, -1): au += kette([(s * 3.0, 0, 2.6), (s * 3.0, 0, 7.0), (s * 2.1, 0, 11.0)], [2.15, 2.45, 2.75]) + kette([(s * 2.6, 0, 14.3), (s * 4.3, 0, 14.5), (s * 6.4, -.4, 12.5), (s * 6.0, -3.0, 10.8)], [2.1, 2.05, 1.85, 1.45])
    au += kette([(0, 0, 11.4), (0, -.15, 12.8), (0, 0, 14.3), (0, 0, 17.6)], [4.15, 4.25, 3.85, 2.55]); H = verschmolzen(au, .34, AZ(), .7)
    r = random.Random(3)
    for v in H.data.vertices:                                                    # Falten: um die Gelenke enger, sonst lange weiche
        c = v.co; n = v.normal; j = min((c - Vector(p)).length for p in ((3, 0, 7), (-3, 0, 7), (3, 0, 3.2), (-3, 0, 3.2), (6.3, -.5, 12.5), (-6.3, -.5, 12.5), (2.3, 0, 10.6), (-2.3, 0, 10.6), (3.9, 0, 14.5), (-3.9, 0, 14.5))); k = math.exp(-(j / 2.3) ** 2)
        w = c.z * 2.9 + c.x * .7 * (1 if c.x > 0 else -1) + 2.4 * noise.noise(c * .35); v.co = c + n * (.17 * k * S(w * 1.6) + .11 * S(w * .8 + 2.) * (1 - k) + .16 * noise.noise(c * .55))
    H.data.update(); inn = kette([(3.0, 4.0, 1.95), (3.0, 1.0, 2.1), (3.0, -.1, 2.6)], [1.5, 1.52, 1.55]) + kette(G["bein"], [1.55, 1.75, 1.85]) + kette(G["bein2"], [1.5, 1.7, 1.8]) + kette(G["rumpf"], [3.1, 2.9]) + kette(G["hals"], [2.9, 2.0, 1.75]) + kette(G["arm"], [1.3, 1.25, 1.15]) + kette(G["arm2"], [1.3, 1.25, 1.15]) + kette([(3.0, 0, 7.0), (4.4, 0, 6.9)], 1.45)
    I = verschmolzen(inn, .36, A_("gummituch"), .6); schneide(H, I); [setattr(p, "use_smooth", True) for p in H.data.polygons]; ps = [H]
    for s in (1, -1):                                                            # Bleischuhe: Sohle, Leder, Messingkappe, drei Riemen mit Schnallen
        X = T(s * 3.0, 0, 0) @ Rz(-s * .10); so = []; um = [(1.72 * C(a) * (1.0 if S(a) < 0 else .92), -.7 + 3.35 * S(a)) for a in np.linspace(0, math.tau, 40, endpoint=False)]; k = len(um)
        sb = obj("so", [(x * f, (y + .7) * f - .7, z) for z, f in ((0, .96), (.10, 1.), (.72, 1.), (.82, .96)) for x, y in um], [tuple(range(k))[::-1], tuple(range(3 * k, 4 * k))] + [(q * k + i, q * k + (i + 1) % k, q * k + k + (i + 1) % k, q * k + k + i) for q in range(3) for i in range(k)], A_("blei")); so.append(sb)
        ob = verschmolzen([sphere("ob", (0, 1.05, 1.9), (1.92, 1.95, 1.90), A_("leder"), 28, 18), sphere("ob", (0, -.4, 1.6), (1.85, 2.3, 1.45), A_("leder"), 28, 18), sphere("ob", (0, -2.2, 1.35), (1.62, 1.75, 1.05), A_("leder"), 28, 18), sphere("ob", (0, .3, 3.0), (2.28, 2.28, 1.2), A_("leder"), 28, 18)], .26, A_("leder"), .8); displace(ob, .05, 1.2, 5)
        if s > 0: schneide(ob, M(verschmolzen(kette([(0, 5.0, 1.95), (0, 1.0, 2.1), (0, -.3, 2.6)], [1.5, 1.55, 1.6]) + kette([(0, 0, 2.6), (0, 0, 4.6)], 1.55) + [sphere("x", (0, -1.3, 1.95), (1.25, 1.5, 1.0), AZ(), 20, 12)], .28, A_("gummituch"), .7), Matrix()))
        else: schneide(ob, verschmolzen(kette([(0, .3, 2.5), (0, 0, 4.6)], 1.5) + [sphere("x", (0, -.9, 2.0), (1.25, 1.7, 1.0), AZ(), 20, 12)], .28, A_("gummituch"), .7))
        [setattr(p, "use_smooth", True) for p in ob.data.polygons]; so.append(ob)
        ka = M(lathe("ka", [(1.90, 0), (1.86, .55), (1.60, 1.15), (1.05, 1.58), (0, 1.75), (0, 1.60), (.95, 1.45), (1.45, 1.05), (1.72, .5), (1.76, 0)], A_("messing"), 30, arc=PI), Rz(PI)); so.append(M(ka, T(0, -2.28, .78) @ Matrix.Diagonal((.93, 1.0, .98, 1))))
        for y, zz, b in ((-1.85, 2.36, 1.72),):
            so.append(ring_([(C(a) * b * 1.03, y + S(a) * .18 * 0 + (.0 if S(a) > 0 else .15), 1.55 + S(a) * (zz - 1.50)) for a in np.linspace(0, math.tau, 36, endpoint=False)], .12, A_("gurt"), 8)); so += [rb((b * .55, y - .05, zz - .46), (.55, .5, .55), A_("messing"), .07)]
        [M(o, X) for o in so]; ps += so
    ri = [M(torus("lo", (0, 0, 0), 1.55, .19, A_("messing"), 44, 12), Rx(PI / 2))] + [M(lathe("bo", [(0, 0), (.13, 0), (.13, .10), (0, .13)], A_("kupfer"), 6), Rx(-PI / 2) @ Ry(0) @ T(C(a) * 1.55, S(a) * 1.55, .15)) for a in np.arange(10) * math.tau / 10]; X = T(3.0, 0, 0) @ Rz(-.10) @ T(0, 2.94, 1.97); ps += [M(o, X) for o in ri]
    # Beintasche ueber dem Hohlraum am rechten Knie
    ta = box("ta", (0, 0, 0), (3.2, 3.5, 3.5), A_("leder"), .45, 4); schneide(ta, sphere("x", (-.35, 0, 0), (1.45, 1.45, 1.45), A_("gummituch"), 24, 16), lathe("x", [(0, -2.6), (1.15, -2.6), (1.15, 0), (0, 0)], A_("gummituch"), 28).__class__ and M(lathe("y", [(0, -3), (1.42, -3), (1.42, 0), (0, 0)], A_("gummituch"), 28), Ry(PI / 2))); [bpy.data.objects.remove(o) for o in list(bpy.data.objects) if o.name.startswith("x") and o is not ta]
    ps += [M(ta, T(5.45, 0, 6.85)), rb((5.55, 0, 7.75), (3.36, 3.66, .95), A_("leder2"), .25), rb((7.12, 0, 7.2), (.20, .8, .9), A_("messing"), .08)] + [ring_([(cx + C(a) * 2.66, S(a) * 2.66, z) for a in np.linspace(0, math.tau, 40, endpoint=False)], .16, A_("gurt"), 8) for cx, z in ((3.0, 5.1), (2.66, 8.6))]
    # Guertel mit Bleigewichten
    gu = lathe("gu", [(4.38, -.55), (4.62, -.55), (4.62, .55), (4.38, .55)], A_("gurt"), 72, (0, 0, 11.7)); ps.append(gu)
    for i in range(11):
        a = -PI / 2 + math.tau * i / 11; Y = Rz(a) @ T(4.78, 0, 11.7)
        if i == 0: ps += [M(box("sn", (0, 0, 0), (.30, 1.7, 1.5), A_("messing"), .10, 2), Y), M(box("sn", (.14, 0, 0), (.20, .95, .75), A_("gurt"), .05, 2), Y), M(box("sn", (.26, .1, 0), (.14, 1.25, .18), A_("messing"), .05, 2), Y)]
        else: ps += [M(box("bl", (0, 0, 0), (.62, 1.35, 1.75), A_("blei"), .16, 3), Y), M(lathe("bs", [(0, 0), (.17, 0), (.15, .08), (0, .10)], A_("messing"), 12), Y @ T(.31, 0, 0) @ Ry(PI / 2))]
    # Brustplatte mit Fluegelmuttern
    br = lathe("br", [(4.25, 16.3), (4.45, 16.25), (4.50, 16.5), (4.05, 17.2), (3.35, 17.75), (2.75, 18.05), (2.70, 18.55), (2.45, 18.55), (2.45, 17.95), (3.1, 17.5), (3.8, 16.95), (4.2, 16.3)], A_("kupfer"), 72); ps.append(br); ps.append(torus("bw", (0, 0, 16.42), 4.46, .15, A_("messing"), 72, 10)); ps += [torus("hr", (0, 0, z), 2.86, .20, A_("messing"), 60, 10) for z in (18.35, 18.75)]
    for i in range(12): a = math.tau * (i + .5) / 12; Y = Rz(a) @ T(4.06, 0, 17.10) @ Ry(.72); ps += [M(lathe("mu", [(0, 0), (.20, 0), (.20, .22), (.10, .26), (.10, .5), (0, .5)], A_("messing"), 8), Y), M(box("fl", (0, 0, .40), (.10, .78, .24), A_("messing"), .05, 2), Y)]
    # Helm: Kugel aus Kupfer, vorn grosses Loch fuers Bullauge, seitlich und oben vergitterte Fenster
    zz = np.linspace(-1.30, 1.5706, 30); he = lathe("he", [(2.55, 18.5)] + [(3.72 * C(a), 21.15 + 3.55 * S(a)) for a in np.linspace(-.80, 1.5, 26)] + [(0, 24.70), (0, 24.42)] + [(3.44 * C(a), 21.15 + 3.27 * S(a)) for a in np.linspace(1.5, -.80, 26)] + [(2.35, 18.5)], A_("kupfer"), 80)
    schneide(he, M(lathe("x", [(0, 0), (1.95, 0), (1.95, 3), (0, 3)], A_("kupfer"), 48), T(0, -2.0, 21.1) @ Rx(PI / 2)))
    for s in (-1, 1): schneide(he, M(lathe("x", [(0, 0), (1.15, 0), (1.15, 3), (0, 3)], A_("kupfer"), 40), T(s * 2.0, 0, 21.3) @ Ry(s * PI / 2)))
    for v in he.data.vertices:
        for d, t_, b in (((2.3, 1.6, 23.3), .22, 1.1), ((-2.6, 1.9, 20.6), .25, 1.2), ((-1.2, -2.0, 23.9), .16, .9)):
            l = (v.co - Vector(d)).length
            if l < b: v.co -= (v.co - Vector((0, 0, 21.1))).normalized() * t_ * (1 - l / b) ** 2
    ps.append(he); X = T(0, -3.06, 21.1) @ Rx(PI / 2); ps += [M(torus("br", (0, 0, 0), 2.0, .26, A_("messing"), 56, 12), X), M(lathe("bi", [(1.90, -.9), (2.12, -.9), (2.12, .05), (1.90, .05)], A_("messing"), 56), X)] + [M(lathe("bo", [(0, 0), (.14, 0), (.14, .12), (0, .15)], A_("kupfer"), 6), X @ T(C(a) * 2.0, S(a) * 2.0, .20)) for a in np.arange(12) * math.tau / 12]
    for s in (-1, 1):
        X = T(s * 3.42, 0, 21.3) @ Ry(s * PI / 2); ps += [M(torus("fr", (0, 0, 0), 1.24, .20, A_("messing"), 44, 10), X), M(lathe("gl", [(0, -.02), (1.18, -.02), (1.18, .04), (0, .04)], A_("glas_bull"), 36), X)] + [M(tube("gi", [(q, -C(q / 1.25 * 1.3) * 1.15, .26), (q, 0, .46), (q, C(q / 1.25 * 1.3) * 1.15, .26)], .065, A_("messing"), 8), X) for q in (-.6, 0, .6)] + [M(tube("gi", [(-C(q / 1.25 * 1.3) * 1.15, q, .26), (0, q, .46), (C(q / 1.25 * 1.3) * 1.15, q, .26)], .065, A_("messing"), 8), X) for q in (-.55, .55)]
    # Ventil, Luftschlauch bis zur Boje an der Oberflaeche
    ps += [M(lathe("ve", [(0, 0), (.62, 0), (.62, .35), (.40, .5), (.40, .9), (.55, 1.0), (.55, 1.25), (0, 1.3)], A_("messing"), 24), T(1.6, 2.7, 22.7) @ Rx(-.95) @ Ry(.3)), M(lathe("an", [(0, 0), (.75, 0), (.75, .4), (.52, .5), (.52, 1.1), (0, 1.1)], A_("messing"), 28), T(0, 3.2, 20.9) @ Rx(-PI / 2))]
    P, _ = fein([(0, 4.1, 20.9), (0, 5.6, 21.6), (.8, 7.2, 24.5), (-.4, 8.4, 29.0), (.9, 9.0, 33.0), (.4, 9.2, 36.0)], [1] * 6, 9); ps += [tube("lu", P, .34, Q_("rot"), 14)] + [torus("lk", tuple(P[i]), .40, .07, Q_("weiss"), 20, 6, (P[min(i + 1, len(P) - 1)] - P[i - 1]).to_track_quat("Z", "Y").to_euler()) for i in range(2, len(P) - 1, 2)]
    ps += [lathe("bj", [(0, 35.3), (.9, 35.4), (1.75, 35.9), (2.05, 36.5), (1.75, 37.1), (.9, 37.6), (.3, 37.75), (.3, 38.4), (0, 38.4)], Q_("rot"), 40, (.4, 9.2, 0)), lathe("bk", [(2.06, 36.32), (2.10, 36.5), (2.06, 36.68)], Q_("weiss"), 40, (.4, 9.2, 0)), torus("bg", (.4, 9.2, 38.65), .32, .07, A_("messing"), 24, 8, Euler((PI / 2, 0, 0)))]
    # Haende: die rechte haelt die Harpune, die linke ist zum Gruss halb offen
    def hand(s, zu):
        X = T(s * 6.0, -3.2, 10.4) @ Rx(.9); q = [sphere("ha", (0, -.35, -.5), (1.10, .75, 1.15), A_("handschuh"), 22, 14)]; n = [(-.72, .9), (-.25, 1.05), (.25, 1.0), (.70, .8)]
        for x, l in n: q += kette([(x, -.5, -1.3), (x * 1.05, -.9 - .2 * zu, -1.3 - l * .6), (x * .95, -.9 - 1.0 * zu, -1.3 - l * (1.1 - .5 * zu))], [.36, .33, .28], m=A_("handschuh"))
        q += kette([(-s * .95, -.5, -.3), (-s * 1.55, -.95, -.8), (-s * 1.45, -1.35, -1.35)], [.40, .36, .30], m=A_("handschuh")); o = verschmolzen(q, .14, A_("handschuh"), .6); M(o, X); cu = M(lathe("cu", [(1.50, -.45), (1.66, -.40), (1.66, .40), (1.50, .45)], A_("messing"), 40), T(s * 6.0, -3.0, 10.8) @ Rx(.9)); return [o, cu]
    ps += hand(1, .25) + hand(-1, 1.0); hx, hy = -6.0, -5.1
    ps += [lathe("st", [(0, -.6), (.20, -.6), (.20, 16.6), (.26, 16.7), (.26, 17.2), (.14, 17.3), (0, 17.3)], A_("rinde"), 16, (hx, hy, 0)), lathe("sp", [(.14, 17.2), (.20, 17.3), (.16, 19.0), (.34, 19.0), (.10, 20.3), (0, 20.5)], A_("messing"), 16, (hx, hy, 0))] + [M(lathe("wi", [(0, 0), (.10, 0), (.03, .9), (0, .95)], A_("messing"), 8), T(hx, hy, 19.1) @ Rz(a) @ Ry(2.5)) for a in (0, math.tau / 3, math.tau * 2 / 3)] + [tube("le", [(hx + C(t * 4.2) * .24, hy + S(t * 4.2) * .24, 8.2 + t * .11) for t in np.linspace(0, 12, 70)], .06, D("natur"), 6)]
    H = join([p for p in ps if p], "taucher"); kol = H.copy(); kol.data = H.data.copy(); bpy.context.collection.objects.link(kol); mod(kol, "DECIMATE", ratio=.22); kol.name = "taucher-colonly"; bake_ao(H, rays=14, dist=1.6, ground=0.); wear(H); export("taucher", [H, kol])
def bullauge():
    """Vorderes Fenster, Scharnier rechts. Ursprung im Scharnier, Glas schaut nach -y"""
    g = lathe("gl", [(0, -.05), (1.84, -.05), (1.84, .05), (0, .05)], A_("glas_bull"), 48); r = [torus("ra", (0, 0, 0), 1.86, .13, A_("messing"), 52, 10)] + [tube("gi", [(q, -C(q / 1.9 * 1.3) * 1.8, .12), (q, 0, .22), (q, C(q / 1.9 * 1.3) * 1.8, .12)], .05, A_("messing"), 8) for q in (-.7, .7)]
    X = T(-2.1, 0, 0) @ Rx(PI / 2); r += [M(o, Matrix()) for o in []]; [M(o, X) for o in [g] + r]; r += [lathe("sc", [(0, -.5), (.13, -.5), (.13, .5), (0, .5)], A_("messing"), 14), box("sb", (-.18, 0, 0), (.42, .16, .55), A_("messing"), .04, 2), box("kn", (-4.1, -.12, 0), (.34, .30, .62), A_("messing"), .07, 2)]
    o = join(r, "rahmen"); bake_ao(o, rays=12, dist=.5); wear(o); export("bullauge", [o, join([g], "glas")])
def truhe():
    """16 x 10 m, Deckel dreht um die Hinterkante (0, 5, 7). Innen Muenzberge"""
    H_ = A_("rinde"); MS = A_("messing"); B, TI, HO = 16., 10., 7.; ps = []; r = random.Random(6); n = 5; h = HO / n
    for i in range(n):
        z = h * (i + .5)
        for s in (-1, 1): ps += [brett((0, s * (TI / 2 - .25), z), (B, .5, h - .04), H_, .09), brett((s * (B / 2 - .25), 0, z), (.5, TI - 1.0, h - .04), H_, .09)]
    ps.append(brett((0, 0, .18), (B - .9, TI - .9, .36), H_, .05))
    for x in (-B / 2 + .8, -2.7, 2.7, B / 2 - .8):
        for s in (-1, 1): ps += [rb((x, s * (TI / 2 + .06), 0), (.9, .16, HO), MS, .05)] + [M(lathe("ni", [(0, 0), (.16, 0), (.13, .09), (0, .13)], A_("kupfer"), 12), T(x, s * (TI / 2 + .14), z) @ Rx(s * -PI / 2)) for z in (.5, 1.9, 3.3, 4.7, 6.1)]
    for s in (-1, 1):
        for y in (-TI / 2 + .6, TI / 2 - .6): ps.append(rb((s * (B / 2 + .06), y, 0), (.16, .9, HO), MS, .05))
        ps += [torus("gr", (s * (B / 2 + .45), 0, 4.3), 1.0, .17, MS, 36, 10, Euler((0, PI / 2, 0)))] + [rb((s * (B / 2 + .2), y, 4.9), (.5, .35, .7), MS, .06) for y in (-.85, .85)]
    ps += [M(lathe("fu", [(0, -.5), (.95, -.5), (.95, 0), (.75, .35), (0, .4)], MS, 24), T(s * (B / 2 - .9), q * (TI / 2 - .9), -.05)) for s in (-1, 1) for q in (-1, 1)]
    rn = [(0, -TI / 2 - .12, HO - .02)]; ps += [rb((0, s * (TI / 2 - .25), HO - .10), (B + .1, .62, .16), MS, .05) for s in (-1, 1)] + [rb((s * (B / 2 - .25), 0, HO - .10), (.62, TI - 1, .16), MS, .05) for s in (-1, 1)]; ps += [rb((0, -TI / 2 - .16, 4.9), (2.0, .3, 2.0), MS, .12), M(lathe("sl", [(0, 0), (.30, 0), (.30, .03), (0, .03)], A_("schwarz"), 20), T(0, -TI / 2 - .31, 6.1) @ Rx(PI / 2)), rb((0, -TI / 2 - .30, 5.3), (.24, .05, .75), A_("schwarz"), .01)]
    def berg(x, y, R, hh, k):                                                    # Muenzhaufen: Huegel und lose Muenzen obendrauf
        q = lathe("bg", [(R * t, hh * (C(PI * t) + 1) / 2) for t in np.linspace(1, 0, 12)], A_("gold"), 40, (x, y, .34)); displace(q, .14, 1.4, k); z = [q]
        for i in range(int(R * 26)):
            d = R * math.sqrt(r.random()) * .97; a = r.uniform(0, math.tau); px, py = x + C(a) * d, y + S(a) * d
            if abs(px) > B / 2 - .8 or abs(py) > TI / 2 - .8: continue
            z.append(M(lathe("mz", [(0, 0), (.25, 0), (.27, .03), (.25, .06), (.20, .06), (.19, .045), (0, .045)], A_("gold"), 14), T(px, py, .34 + hh * (C(PI * d / R) + 1) / 2 + .03) @ Rz(r.uniform(0, 6)) @ Rx(r.uniform(-.7, .7)) @ Ry(r.uniform(-.6, .6))))
        return z
    for q in ((-5.0, 1.8, 2.9, 1.5, 1), (4.6, -1.3, 3.0, 1.35, 2), (.2, 2.6, 2.2, .9, 3), (-1.6, -2.6, 2.0, .7, 4)): ps += berg(*q)
    def kelch(x, y, z, g, kipp): return M(lathe("ke", [(0, 0), (.42, 0), (.40, .07), (.12, .16), (.09, .62), (.16, .70), (.42, .85), (.52, 1.15), (.50, 1.5), (.46, 1.5), (.46, 1.15), (.36, .90), (0, .80)], MS, 28), T(x, y, z) @ Rx(kipp) @ Matrix.Diagonal((g, g, g, 1)))
    ps += [kelch(-4.0, .3, 1.55, 1.1, .5), kelch(5.9, -.4, 1.35, .9, -.7), kelch(1.2, 1.7, .95, 1.0, .25)]; kr = lathe("kr", [(.72, 0), (.80, 0), (.84, .62), (.76, .62)], A_("gold"), 40); Y = T(-5.4, 2.6, 1.72) @ Rx(-.35) @ Ry(.2); ps += [M(kr, Y)] + [M(lathe("kz", [(0, .55), (.16, .58), (.05, 1.0), (.10, 1.08), (0, 1.18)], A_("gold"), 10), Y @ Rz(a) @ T(.80, 0, 0)) for a in np.arange(8) * math.tau / 8]
    o = join(ps, "truhe"); K = [box("k%d-colonly" % i, c, s, H_, 0, 1) for i, (c, s) in enumerate([((0, -TI / 2 + .25, HO / 2), (B, .6, HO)), ((0, TI / 2 - .25, HO / 2), (B, .6, HO)), ((-B / 2 + .25, 0, HO / 2), (.6, TI, HO)), ((B / 2 - .25, 0, HO / 2), (.6, TI, HO)), ((0, 0, .1), (B, TI, .5))])]
    kb = join([lathe("b", [(R * t, hh * (C(PI * t) + 1) / 2) for t in np.linspace(1, 0, 6)], H_, 14, (x, y, .34)) for x, y, R, hh in ((-5.0, 1.8, 2.9, 1.5), (4.6, -1.3, 3.0, 1.35), (.2, 2.6, 2.2, .9), (-1.6, -2.6, 2.0, .7))], "berge-colonly"); bake_ao(o, rays=12, dist=1.4, ground=0.); wear(o); export("schatztruhe", [o] + K + [kb]); reset()
    H_ = A_("rinde"); MS = A_("messing"); ps = []; R = TI / 2; hz = 3.3; m = 7      # Deckel: Latten im Bogen, Ursprung an der Hinterkante
    def pt(a, dr=0.): return (-R + (R + dr) * C(a), (hz + dr) * S(a))
    for i in range(m):
        a0, a1 = PI * i / m + .012, PI * (i + 1) / m - .012; V = [(x, *pt(a, d)) for x in (-B / 2, B / 2) for a, d in ((a0, 0), (a1, 0), (a1, -.5), (a0, -.5))]; q = obj("la", V, [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], H_, False); aussen(q); mod(q, "BEVEL", width=.07, segments=2); ps.append(q)
    for s in (-1, 1): q = obj("gi", [(x, *pt(a, -.3)) for x in (s * (B / 2 - .5), s * (B / 2 - .02)) for a in np.linspace(0, PI, 20)], [tuple(range(20)), tuple(range(20, 40))[::-1]] + [(i, i + 20, (i + 1) % 20 + 20, (i + 1) % 20) for i in range(20)], H_, False); aussen(q); ps.append(q)
    for x in (-B / 2 + .8, -2.7, 2.7, B / 2 - .8):
        q = obj("ba", [(x + dx, *pt(a, d)) for dx in (-.45, .45) for d in (.13, -.02) for a in np.linspace(0, PI, 24)], [(i, i + 1, i + 25, i + 24) for i in range(23)] + [(i + 48, i + 72, i + 73, i + 49) for i in range(23)] + [(i, i + 48, i + 49, i + 1) for i in range(23)], MS, False); aussen(q); ps.append(q); ps += [M(lathe("ni", [(0, 0), (.16, 0), (.13, .09), (0, .13)], A_("kupfer"), 12), T(x, *pt(a, .12)) @ Rx(-(a - PI / 2) * -1)) for a in (.35, .95, PI / 2, PI - .95, PI - .35)]
    ps += [rb((0, -TI - .16, -.9), (1.5, .28, 1.9), MS, .10)] + [rb((0, s, -.02), (B + .1, .62, .2), MS, .05) for s in (-.3, -TI + .3)] + [M(lathe("sa", [(0, -.9), (.20, -.9), (.20, .9), (0, .9)], MS, 14), T(x, .15, 0) @ Ry(PI / 2)) for x in (-5.3, 0, 5.3)]
    o = join(ps, "deckel"); bake_ao(o, rays=12, dist=1.2); wear(o); k = obj("deckel-colonly", [(x, *pt(a, d)) for x in (-B / 2, B / 2) for d in (.1, -.6) for a in np.linspace(0, PI, 11)], [f for i in range(10) for f in ((i, i + 1, i + 23, i + 22), (i + 11, i + 33, i + 34, i + 12), )] + [(i, i + 11, i + 12, i + 1) for i in range(10)] + [(i + 22, i + 23, i + 34, i + 33) for i in range(10)], H_, False); export("truhendeckel", [o, k]); reset()
    for i, c in enumerate(("rot", "gruen", "blau", "gelb", "lila")):            # Juwelen in Messingfassung, schauen nach -y
        N = 10; U = [(.62 * C(a), .62 * S(a)) for a in np.arange(N) * math.tau / N]; V = [(x * .62, -.50, z * .62) for x, z in U] + [(x, -.26, z) for x, z in U] + [(x, -.14, z) for x, z in U] + [(x * .2, .2, z * .2) for x, z in U]
        st = obj("juwel", V, [tuple(range(N))] + [(q * N + j, q * N + N + j, q * N + N + (j + 1) % N, q * N + (j + 1) % N) for q in range(3) for j in range(N)], Q_(c), False); aussen(st); fa = [M(lathe("fa", [(.66, .18), (.98, .18), (1.0, .05), (.86, -.10), (.70, -.20), (.62, -.16), (.64, .1)], A_("messing"), 36), Rx(PI / 2) @ Matrix.Diagonal((1, 1, -1, 1)))] + [M(sphere("kr", (0, 0, 0), (.10, .09, .16), A_("messing"), 10, 7), Ry(a) @ T(0, -.26, .66)) for a in np.arange(6) * math.tau / 6]; aussen(fa[0]); f = join(fa, "fassung"); bake_ao(f, rays=10, dist=.4); wear(f); export("juwel%d" % i, [f, st]); reset()
def aussen(o): bpy.context.view_layer.objects.active = o; bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode="OBJECT"); return o
if __name__ == "__main__": haupt(globals())
