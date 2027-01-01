"""Schlummerland, Treppenhaus: Traumtueren, Drehzimmer, Flur ohne Ende, Salon auf dem Kopf, Metronom mit Klappstufen, verdrehte Treppentuerme.  blender -b --python traum_haus.py -- tueren dreh ...     Vorn = -y"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from traum_ufer import *
def teil(name, ps, dist=.5, rays=12):
    """bewegliches Teil als eigenes Netz"""
    ps = [p for q in ps for p in (q if isinstance(q, list) else [q])]; e = join(ps, name); bake_ao(e, dist=dist, rays=rays); wear(e); e.name = name; return e
def ganz(name, ps, extra=(), col=None, dist=1.2, rays=14, ground=0., fest=True):
    """Hauptnetz + bewegliche Teile + einfache Kollision (Liste von Netzen)"""
    ps = [p for q in ps for p in (q if isinstance(q, list) else [q])]; o = join(ps, name); bake_ao(o, dist=dist, rays=rays, ground=ground); wear(o); o.name = name + ("-col" if fest and col is None else ""); out = [o, *extra]
    if col: c = join(col, "weg-colonly"); c.name = "weg-colonly"; out.append(c)
    export(name, out); reset()
def polster(c, s, m, kordel="creme", seed=1): return kissen((c[0], c[1], c[2]), s[0], s[1], s[2], D(m), D(kordel), seed, .8, 12)
def bohlen(x0, x1, y0, y1, z, m=None, b=.55, d=.12, laengs=True):
    """Dielen mit Fugen, Oberkante z"""
    ps = []; n = max(1, round(((y1 - y0) if laengs else (x1 - x0)) / b)); r = random.Random(3)
    for i in range(n):
        if laengs: w = (y1 - y0) / n; c = ((x0 + x1) / 2, y0 + w * (i + .5), z - d); s = (x1 - x0, w - .03, d)
        else: w = (x1 - x0) / n; c = (x0 + w * (i + .5), (y0 + y1) / 2, z - d); s = (w - .03, y1 - y0, d)
        ps.append(q_(c, s, m or NATUR(), .02))
    return ps
def stufen(n, hoch, lang, b, haupt, tritt, laeufer, wange="weiss", voll=True):
    """Treppe: beginnt bei (0, 0, 0), steigt nach +y; unten schraeg geschlossen"""
    ps = []
    for i in range(n):
        z = hoch * (i + 1); y = lang * i; ps.append(q_((0, y + lang / 2 + .04, z - .10), (b, lang + .12, .10), tritt, .03)); ps.append(q_((0, y + lang / 2 + .03, z - hoch), (b - .08, lang, hoch - .08), haupt, .01))
        if laeufer: ps.append(q_((0, y + lang / 2 + .005, z - .005), (b * .58, lang + .10, .028), laeufer, .008)); ps.append(q_((0, y - .015, z - hoch + .02), (b * .58, .03, hoch - .03), laeufer, .005)); ps.append(tube("st", [(-b * .31, y - .03, z - hoch + .05), (b * .31, y - .03, z - hoch + .05)], .018, BR(), 6))
    L, H = n * lang, n * hoch; w = D("weisslack") if wange == "weiss" else lack(wange)
    for s in (-1, 1):
        x = s * (b / 2 + .05); pt = [(0, -.02), (.0, hoch + .12), (L, H + .12), (L, H - .55), (.62, -.02)] if voll else [(0, 0), (0, hoch + .12), (L, H + .12), (L, H - .45)]; v = [(x + d, y, z) for d in (-.06, .06) for y, z in pt]; k = len(pt); o = obj("wg", v, [list(range(k)), list(range(k, 2 * k))[::-1]] + [(i + k, (i + 1) % k + k, (i + 1) % k, i) for i in range(k)], w); aussen(o) if "aussen" in globals() else None; ps.append(o)
    u = obj("un", [(s * b / 2, y, z) for s in (-1, 1) for y, z in ((.5, -.01), (L, H - .5), (L, H - .1))], [(0, 1, 4, 3), (1, 2, 5, 4)], haupt); ps.append(u); return ps
def gelaender(pts, m="weiss", h=1.05, abst=.55):
    """Gedrechselte Staebe mit Handlauf entlang eines Linienzugs"""
    ps = []; P = [Vector(p) for p in pts]; mm = D("weisslack") if m == "weiss" else lack(m)
    for a, b in zip(P, P[1:]):
        n = max(1, round((b - a).length / abst))
        for i in range(n + 1): q = a.lerp(b, i / n); ps.append(lathe("gs", [(0, 0), (.055, 0), (.06, .08), (.03, .16), (.05, .42), (.055, .60), (.028, .82), (.04, h), (0, h)], mm, 8, q))
    ps.append(tube("gh", [p + Vector((0, 0, h + .04)) for p in P], .07, lack("rot"), 10)); ps += [sphere("gk", p + Vector((0, 0, h + .12)), .13, BR(), 14, 10) for p in (P[0], P[-1])]; return ps
# ---------------------------------------------------------------- Moebel: stehen auf z = 0, Rueckseite bei y = .55, vorn -y
def m_bett(f="koralle_karo", k="creme", w=3.4):
    ps = matratze((0, .02, .34), w - .3, 1.0, .42, D(f), D("drillich"), D("creme"), None, 7., .10, 48, .04); ps += [brett((s * (w / 2 - .06), .02, .5 + .35 * (s < 0)), (.14, 1.1, 1.0 + .7 * (s < 0)), lack("blau"), .05) for s in (-1, 1)] + [brett((0, -.48, .30), (w - .2, .10, .30), lack("blau"), .03)]
    ps += polster((-w / 2 + .62, .02, .74), (.85, .90, .34), k, "gold_satin", 3); ps.append(tuch(lambda u, v: (-w / 2 + 1.25 + u * (w - 1.5), .52 - v * 1.06, .80 + .03 * S(u * 11) * C(v * 5)), 20, 10, D("himmel_stern"), .07)); return ps
def m_schrank(c="rosa"):
    ps = [q_((0, .05, .16), (2.3, 1.0, 3.1), lack(c), .06), q_((0, .0, 3.26), (2.6, 1.2, .18), lack("creme"), .05), q_((0, .0, 0), (2.5, 1.12, .2), lack("creme"), .05)]
    for s in (-1, 1): ps += [q_((s * .56, -.47, .34), (1.02, .08, 2.74), lack("creme"), .03), q_((s * .56, -.52, .55), (.74, .05, 1.0), lack(c), .02), q_((s * .56, -.52, 1.80), (.74, .05, 1.05), lack(c), .02), sphere("kn", (s * .13, -.57, 1.62), .07, BR(), 12, 8)]
    return ps
def m_kommode(c="mint" , lampe=True):
    c = "gruen" if c == "mint" else c; ps = [q_((0, .05, .18), (2.0, .95, 1.35), lack(c), .05), q_((0, .02, 1.53), (2.2, 1.08, .10), NATUR(), .03)] + [lathe("fu", [(0, 0), (.06, 0), (.10, .18), (0, .18)], NATUR(), 12, (s * .85, t * .32 + .05, 0)) for s in (-1, 1) for t in (-1, 1)]
    for i in range(3): z = .26 + i * .42; ps += [q_((0, -.45, z), (1.84, .07, .37), lack("creme"), .03)] + [sphere("kn", (s * .5, -.52, z + .19), .055, BR(), 12, 8) for s in (-1, 1)]
    if lampe: ps += [lathe("lf", [(0, 1.63), (.20, 1.63), (.22, 1.68), (.07, 1.76), (.12, 2.0), (.04, 2.18), (.03, 2.36), (0, 2.36)], lack("gelb"), 20, (.45, 0, 0)), lathe("ls", [(.42, 2.22), (.40, 2.24), (.22, 2.72), (.20, 2.72), (.38, 2.22)], D("rosa_punkt"), 26, (.45, 0, 0)), sphere("lb", (.45, 0, 2.38), .11, D("leucht"), 14, 10)] + wecker_((-.45, -.05, 1.63))
    return ps
def wecker_(p): x, y, z = p; return [M(lathe("we", [(0, -.10), (.20, -.10), (.23, 0), (.20, .10), (0, .10)], lack("rot"), 24), T(x, y, z + .27) @ Rx(PI / 2)), M(lathe("wz", [(.18, 0), (0, .01)], D("creme"), 24), T(x, y - .101, z + .27) @ Rx(PI / 2)), sphere("g1", (x - .12, y, z + .50), .085, BR(), 12, 8), sphere("g2", (x + .12, y, z + .50), .085, BR(), 12, 8), brett((x, y - .115, z + .31), (.02, .01, .10), D("holzdunkel"), .002), brett((x + .035, y - .115, z + .27), (.08, .01, .02), D("holzdunkel"), .002)] + [lathe("wf", [(0, 0), (.03, 0), (.025, .08), (0, .08)], BR(), 8, (x + s * .11, y, z)) for s in (-1, 1)]
def m_stuhl(c="gelb", pol="blau_cord"):
    ps = [lathe("sb", [(0, 0), (.05, 0), (.065, .3), (.04, .5), (.06, .85), (0, .85)], lack(c), 12, (s * .36, t * .34, 0)) for s in (-1, 1) for t in (-1, 1)] + [q_((0, 0, .85), (.95, .90, .10), lack(c), .03)] + polster((0, 0, .93), (.84, .80, .20), pol.split("_")[0] + "_cord", "creme", 7)
    ps += [tube("sl", [(s * .38, .38, .9), (s * .40, .46, 2.05)], .05, lack(c), 10) for s in (-1, 1)] + [M(brett((0, 0, 0), (.95, .07, .28), lack(c), .03), T(0, .45, 1.95) @ Rx(-.07)), M(brett((0, 0, 0), (.80, .05, .16), lack(c), .02), T(0, .425, 1.45) @ Rx(-.07))]; return ps
def m_stehuhr():
    ps = [q_((0, .1, 0), (1.15, .85, .5), lack("braun") if False else D("holzdunkel"), .04), q_((0, .1, .5), (.86, .62, 1.9), D("holzgelb"), .04), q_((0, .1, 2.4), (1.15, .80, 1.15), D("holzdunkel"), .05), q_((0, .1, 3.55), (1.3, .9, .14), D("holzgelb"), .04), lathe("zi", [(0, 0), (.44, 0), (.46, .03), (.40, .05), (0, .05)], D("creme"), 30, (0, 0, 0)), torus("zr", (0, -.31, 2.98), .45, .05, BR(), 32, 8, Euler((PI / 2, 0, 0)))]; M(ps[-2], T(0, -.29, 2.98) @ Rx(PI / 2))
    ps += [brett((0, -.35, 3.10), (.04, .02, .26), D("holzdunkel"), .004), M(brett((0, 0, 0), (.04, .02, .34), D("holzdunkel"), .004), T(.13, -.355, 2.90) @ Ry(-.9)), q_((0, -.22, .75), (.56, .04, 1.4), D("fenster"), .02), lathe("pe", [(0, -.03), (.17, -.03), (.17, .03), (0, .03)], BR(), 22)]; M(ps[-1], T(.05, -.26, 1.02) @ Rx(PI / 2)); ps.append(tube("ps", [(0, -.26, 2.1), (.05, -.26, 1.1)], .016, BR(), 6)); return ps
def m_pflanze(c="koralle"):
    ps = [lathe("to", [(0, 0), (.30, 0), (.40, .55), (.46, .58), (.46, .70), (.38, .70), (.34, .60), (0, .60)], lack("rot"), 26)]; r = random.Random(5)
    for i in range(11): a = i * 2.4; h = 1.1 + r.random() * .9; w = .25 + .4 * r.random(); ps.append(tuch(lambda u, v, a=a, h=h, w=w: (C(a) * (w * v * v + .02) + S(a) * (u - .5) * .30 * S(PI * min(1, v + .12)), S(a) * (w * v * v + .02) * .8 - C(a) * (u - .5) * .30 * S(PI * min(1, v + .12)), .60 + h * v - .5 * w * v ** 3), 3, 9, D("gruen_satin" if i % 3 else "mint_satin"), .025))
    return ps
def w_bild(w, h, rahmen="gelb", motiv="schaf"):
    """Bild an der Wand: Mitte im Ursprung, Rueckseite bei y = 0"""
    ps = [brett((0, -.05, 0), (w, .08, h), D("himmel" if motiv != "mond" else "nacht"), .01)] + [brett((s * w / 2, -.08, 0), (.16, .18, h + .16), lack(rahmen), .05) for s in (-1, 1)] + [brett((0, -.08, s * h / 2), (w + .16, .18, .16), lack(rahmen), .05) for s in (-1, 1)]; y = -.095
    wiese = lambda: [obj("wi", [(-w / 2 + w * i / 16, y, -h * .22 + .08 * S(i * .6)) for i in range(17)] + [(-w / 2 + w * i / 16, y, -h / 2) for i in range(17)], [(i + 17, i + 18, i + 1, i) for i in range(16)], D("gruen"))]
    if motiv in ("schaf", "wiese"):
        ps += wiese() + [M(lathe("so", [(.24, 0), (0, .03)], lack("gelb"), 20), T(w * .30, y, h * .28) @ Rx(PI / 2))]
        if motiv == "schaf": ps += [sphere("sl", (-.15 + .17 * C(a), y - .01, -.10 + .10 * S(a)), (.16, .04, .14), D("creme"), 14, 8) for a in np.linspace(0, math.tau, 8)[:-1]] + [sphere("sk", (.20, y - .03, -.03), (.11, .04, .13), D("holzdunkel"), 14, 8)] + [brett((x, y - .01, -.32), (.05, .03, .20), D("holzdunkel"), .008) for x in (-.30, -.12, .02)]
    elif motiv == "mond": ps += [M(lathe("mo", [(.44, 0), (0, .03)], lack("gelb"), 30), T(0, y, .05) @ Rx(PI / 2)), M(lathe("m2", [(.38, 0), (0, .035)], D("nacht"), 30), T(.20, y - .012, .12) @ Rx(PI / 2))] + [M(zacken(.10), T(a, y - .01, b)) for a, b in ((-.5 * w * .7, .3 * h), (.33 * w, -.28 * h), (.36 * w, .32 * h))]
    elif motiv == "haus": ps += wiese() + [brett((0, y - .005, -.05), (.62, .03, .56), D("creme"), .01), obj("da", [(-.42, y - .02, .22), (.42, y - .02, .22), (0, y - .02, .62)], [(0, 1, 2)], lack("rot")), brett((.02, y - .02, -.18), (.16, .03, .30), lack("blau"), .01), brett((-.19, y - .02, .02), (.13, .03, .13), D("fenster"), .01), brett((.21, y - .02, .02), (.13, .03, .13), D("fenster"), .01)]
    elif motiv == "nilo": ps += [lathe("hu", [(0, .30), (.05, .30), (.07, .24), (.30, .12), (.31, .08), (0, .08)], D("koralle"), 20), lathe("ko", [(0, -.28), (.15, -.28), (.25, -.18), (.27, -.05), (.25, .08), (0, .08)], lack("gelb"), 20), sphere("a1", (-.09, -.27, -.09), (.03, .01, .05), D("holzdunkel"), 8, 6), sphere("a2", (.09, -.27, -.09), (.03, .01, .05), D("holzdunkel"), 8, 6)]; [M(q, T(0, y, .05) @ Matrix.Diagonal((1.35, .14, 1.35, 1))) for q in ps[-4:]]; ps.append(obj("sc", [(-.34, y - .02, -.33), (.34, y - .02, -.33), (.42, y - .02, -h / 2), (-.42, y - .02, -h / 2)], [(0, 1, 2, 3)], lack("rot")))
    return ps
def zacken(r): return obj("zk", [(0, 0, 0)] + [(C(PI / 2 + i * PI / 5) * r * (1 if i % 2 == 0 else .45), 0, S(PI / 2 + i * PI / 5) * r * (1 if i % 2 == 0 else .45)) for i in range(10)], [(0, 1 + (i + 1) % 10, 1 + i) for i in range(10)], lack("gelb"))
def w_fenster(w=2.2, h=2.4, nacht=False, rahmen="weiss"):
    f = D("weisslack"); ps = [brett((0, -.04, 0), (w, .05, h), D("nacht_stern") if nacht else D("fenster"), .01)] + [brett((s * w / 2, -.10, 0), (.20, .24, h + .2), f, .05) for s in (-1, 1)] + [brett((0, -.10, h / 2), (w + .3, .26, .20), f, .05), brett((0, -.22, -h / 2), (w + .5, .50, .16), f, .05), brett((0, -.09, 0), (.09, .10, h), f, .02), brett((0, -.09, .1), (w, .10, .09), f, .02)]
    ps += [tube("gs", [(-w / 2 - .45, -.30, h / 2 + .32), (w / 2 + .45, -.30, h / 2 + .32)], .05, lack("gelb"), 10)] + [sphere("gk", (s * (w / 2 + .50), -.30, h / 2 + .32), .10, lack("rot"), 12, 8) for s in (-1, 1)]
    for s in (-1, 1): ps.append(tuch(lambda u, v, s=s: (s * (w / 2 + .38 - u * (.72 - .40 * S(PI * min(1, v * 1.6)))), -.30 - .07 * S(u * 22) * (.5 + .5 * v), h / 2 + .30 - v * (h + .25)), 24, 12, D("koralle_punkt"), .035))
    return ps
# ---------------------------------------------------------------- Traumtueren
def tueren():
    B, H = 2.3, 2.5
    for i, (c, r, z_) in enumerate((("blau", "gelb", "1"), ("gruen", "rosa", "2"), ("rot", "blau", "3"), ("gelb", "rot", "4"), ("pflaume", "creme", "5"))):
        q = B / 2; ps = [q_((0, -.10, 0), (4.0, 1.5, .16), D("weisslack"), .05), q_((0, -.05, .16), (3.5, 1.15, .14), lack(r), .05)] + [brett((s * 1.50, 0, 1.55), (.62, .62, 2.55), lack(r), .08) for s in (-1, 1)]
        # Rahmen als Bogen aus einzelnen Keilen
        for k in range(9): a = PI * (k + .5) / 9; ps.append(M(q_((0, 0, -.21), (.60, .62, .42), lack(r if k % 2 else "creme"), .05), T(-C(a) * 1.50, 0, H + .30 + S(a) * 1.50) @ Ry(-(PI / 2 - a) ) @ Ry(PI / 2)))
        ps += [bogenplatte("nz", B, H, .16, .06, D("nacht_stern"))]; M(ps[-1], T(0, 0, .30)); ps += [bogenplatte("hz", B + .3, H, .30, .08, lack(c))]; M(ps[-1], T(0, 0, .26)); ps += [tube("bo", [(x, .345, .4), (x, .345, H + .3 + math.sqrt(max(0, 1.2 ** 2 - x * x)) - .05)], .02, D("holzdunkel"), 6) for x in (-.72, -.24, .24, .72)]
        # Sinnbild oben auf dem Bogen
        zz = H + .30 + 1.95; ps += [M(lathe("em", [(0, -.10), (.62, -.10), (.70, -.02), (.70, .10), (0, .10)], lack("creme"), 36), T(0, 0, zz + .32) @ Rx(PI / 2)), torus("er", (0, -.06, zz + .32), .66, .07, BR(), 36, 8, Euler((PI / 2, 0, 0)))]; y = -.125; w = lack(c)
        if i < 2:
            for j in range(1 + i):
                R = .42 - .17 * j; a0, a1 = .6, 5.4; ps.append(tube("pf", [(R * C(a), y, zz + .32 + R * S(a)) for a in np.linspace(a0, a1, 24)], .055, w, 8)); e = Vector((R * C(a1), y, zz + .32 + R * S(a1))); t = Vector((-S(a1), 0, C(a1))); n_ = Vector((C(a1), 0, S(a1))); ps.append(obj("sp", [e + n_ * .15, e - n_ * .15, e + t * .22] + [e + n_ * .15 - Vector((0, .05, 0)), e - n_ * .15 - Vector((0, .05, 0)), e + t * .22 - Vector((0, .05, 0))], [(0, 1, 2), (5, 4, 3), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)], w))
        elif i == 2: ps += [brett((-.36 + .18 * k, y, zz + .32 - .36 + .09 * (k + 1)), (.17, .07, .18 * (k + 1)), w, .01) for k in range(5)]
        elif i == 4: ps += [tube("au", [(.46 * C(a), y, zz + .32 + (.27 if S(a) > 0 else .22) * S(a)) for a in np.linspace(0, math.tau, 40)], .05, w, 8), M(lathe("ai", [(0, 0), (.17, 0), (.15, .05), (0, .06)], D("holzdunkel"), 24), T(0, y, zz + .32) @ Rx(PI / 2)), sphere("al", (.06, y - .05, zz + .38), .04, D("weisslack"), 10, 8)] + [tube("aw", [(.30 * C(a), y, zz + .32 + .30 * S(a)), (.44 * C(a), y, zz + .32 + .44 * S(a))], .035, w, 6) for a in np.linspace(.7, PI - .7, 5)]
        else: ps += [tube("ks", [(0, y, zz - .22), (0, y, zz + .22)], .035, D("holzdunkel"), 8), M(lathe("kl", [(.34, .0), (.30, .03), (.10, .34), (0, .34)], w, 20), T(0, y + .02, zz + .56) @ Rx(PI) @ Matrix.Diagonal((1, .25, 1, 1))), sphere("kb", (0, y, zz + .60), (.13, .05, .13), D("leucht"), 14, 10)]
        ps += [M(lathe("nr", [(0, 0), (.25, 0), (.27, .03), (.22, .05), (0, .05)], lack("creme"), 24), T(1.50, -.31, 1.95) @ Rx(PI / 2)), M(schrift(z_, .34, lack(c), .02, .004, "LilitaOne"), T(1.50, -.37, 1.95))]
        # Blatt: Drehpunkt links
        bl = [bogenplatte("tb", B - .06, H - .02, 0, .14, lack(c)), bogenrand("tr", B - .34, H - .1, -.08, .05, lack("creme"), .25)]; bl += [bogenplatte("tf", 1.3, .55, -.085, .04, lack("creme"))]; M(bl[-1], T(0, 0, 1.85)); bl += [q_((0, -.085, .42), (1.35, .05, 1.1), lack("creme"), .02), sphere("kn", (.86, -.20, 1.45), .12, BR(), 18, 12), M(lathe("ks", [(0, 0), (.14, 0), (.10, .05), (0, .05)], BR(), 18), T(.86, -.06, 1.45) @ Rx(PI / 2)), sphere("k2", (.86, .20, 1.45), .12, BR(), 18, 12)]; bl += [brett((-.95, -.09, z), (.34, .04, .14), BR(), .01) for z in (.6, 2.2)]
        [M(p, T(B / 2 - .03, 0, 0)) for p in bl]; b = teil("blatt", bl); b.location = (-(B / 2 - .03), -.06, .31)
        ke = obj("ke", [(x, y_, z) for x in (-1.9, 1.9) for y_, z in ((-1.12, 0), (-.60, .30), (.60, .30), (.60, 0))], [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], D("creme")); aussen(ke)      # vorn schraeg, damit man einfach hineinlaufen kann
        k = [ke] + [q_((s * 1.50, 0, 0), (.66, .66, 4.4), D("creme"), 0) for s in (-1, 1)] + [q_((0, 0, 3.9), (3.0, .66, .8), D("creme"), 0), q_((0, .24, 0), (2.5, .20, 4.2), D("creme"), 0)]
        ganz("traumtuer%d" % i, ps, [b], k)
# ---------------------------------------------------------------- Drehzimmer: ein aufgeschnittenes Puppenhaus, Mitte im Ursprung
TIEF = 5.0
def dreh_(n, c, rand, moebel, wand):
    W = 4. * n; h = W / 2; ps = []; t = .7; SE = ("natur", "blau_karo", "creme_punkt", "mint_cord"); ZI = [0, PI / 2, PI, -PI / 2]
    for k in range(4):                       # Boden, rechts, Decke, links: jede Seite hat ihren eigenen Belag
        q = bohlen(-h, h, -TIEF / 2, TIEF / 2, 0., None, .5) if k == 0 else [q_((0, 0, -.12), (W, TIEF, .12), D(SE[k]), .01)]; q += [q_((0, 0, -t), (W + 2 * t, TIEF + .3, t - .12), lack(c), .10), brett((0, -TIEF / 2 - .12, -t / 2), (W + 2 * t + .1, .22, t + .06), lack(rand), .08), brett((0, TIEF / 2 - .10, .22), (W, .10, .44), D("weisslack"), .03)]
        [M(p, Ry(-ZI[k]) @ T(0, 0, -h)) for p in q]; ps += q
    ps += [brett((0, TIEF / 2 + .10, 0), (W + .6, .20, W + .6), D("himmel_blume" if n == 4 else "mint_blume"), .01)]
    for s in (-1, 1):
        for r in (-1, 1): ps += [brett((s * (h + t / 2), -TIEF / 2 - .25, r * (h + t / 2)), (.95, .12, .95), BR(), .06)] + [sphere("sr", (s * (h + t / 2 + a * .28), -TIEF / 2 - .32, r * (h + t / 2 + b * .28)), .07, BR(), 10, 6) for a in (-1, 1) for b in (-1, 1)]
    for x, y, g, q in moebel: M_ = T((x - (n - 1) / 2) * 4, TIEF / 2 - .62, (y - (n - 1) / 2) * 4) @ Ry(-ZI[g]) @ T(0, 0, -2.); [M(p, M_) for p in q]; ps += q
    for x, y, g, q in wand: M_ = T((x - (n - 1) / 2) * 4, TIEF / 2 - .01, (y - (n - 1) / 2) * 4) @ Ry(-ZI[g]); [M(p, M_) for p in q]; ps += q
    ganz("dreh%d" % n, ps, dist=1.6, rays=16, ground=None, fest=False)
def plan(k, moebel, wand):
    """Passt die Einrichtung zum Grundriss? Jedes Moebel braucht eine freie Aussenseite und ein Fach fuer sich"""
    import json
    q = json.load(open(os.path.join(tt.tc_ROOT if hasattr(tt, "tc_ROOT") else os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "level", "drehzimmer.json")))[k]; n = q["n"]; K = {tuple(x[:3]) for x in q["knoepfe"]}; KF = {x[:2] for x in K}; S_ = {tuple(x) for x in q["stacheln"]}; f = [m[:2] for m in moebel] + [w[:2] for w in wand]
    for x, y, g, _ in moebel: assert {0: y == 0, 1: x == n - 1, 2: y == n - 1, 3: x == 0}[g] and (x, y) not in KF and (x, y, g) not in S_ and [x, y] != q["ziel"], ("Moebel", x, y, g)
    for x, y, g, _ in wand: assert (x, y) not in KF and [x, y] != q["ziel"], ("Wand", x, y)
    assert len(set(f)) == len(f), "zwei Sachen in einem Fach"; dreh_(n, *(("rot", "gelb") if k == 0 else ("gruen", "rosa")), moebel, wand)
def dreh4():
    plan(0, [(1, 0, 0, m_bett()), (3, 0, 1, m_kommode("rosa")), (0, 1, 3, m_stehuhr()), (3, 3, 2, m_schrank("blau")), (3, 1, 1, m_pflanze())], [(0, 0, 0, tuerchen_()), (2, 1, 0, w_fenster(2.2, 2.2)), (2, 2, 1, w_bild(2.2, 1.7, "gelb", "mond")), (1, 2, 2, w_bild(1.9, 1.6, "rot", "schaf")), (1, 1, 0, w_bild(1.6, 1.9, "gruen", "nilo"))])
def dreh5():
    plan(1, [(2, 0, 0, m_schrank("gelb")), (3, 0, 0, m_stuhl("rot", "gelb_cord")), (2, 4, 2, m_bett("mint_karo", "rosa", 3.0)), (0, 3, 3, m_stehuhr()), (1, 0, 0, m_pflanze())], [(0, 0, 0, tuerchen_()), (2, 1, 0, w_fenster(2.3, 2.3, True)), (1, 3, 2, w_bild(2.4, 1.9, "rot", "haus")), (1, 2, 3, w_bild(2.0, 1.7, "gelb", "nilo")), (3, 2, 1, w_bild(1.8, 1.6, "blau", "mond")), (3, 1, 0, w_bild(1.9, 1.5, "rosa", "schaf"))])
def tuerchen_():
    """kleine Tuer in der Rueckwand, durch die man wieder hinausgeht; Mitte des Fachs im Ursprung"""
    ps = [bogenplatte("tu", 1.55, 1.75, -.06, .12, lack("blau")), bogenrand("tr", 1.75, 1.75, -.10, .12, lack("gelb")), sphere("kn", (.50, -.20, 1.05), .09, BR(), 14, 10), bogenplatte("tf", .9, .5, -.13, .04, D("fenster"))]; M(ps[-1], T(0, 0, 1.35)); [M(p, T(0, 0, -2.)) for p in ps]; return ps + [q_((0, -.45, -1.995), (1.7, .8, .05), D("koralle_strick"), .02)]
def drehteile():
    for i, (a, b) in enumerate((("natur", "rot"), ("natur", "blau"), ("natur", "gelb"))):
        ps = [brett((0, 0, 0), (4.0, TIEF - .1, .30), lack(a), .06), brett((0, -TIEF / 2 + .02, 0), (4.0, .14, .36), lack(b), .05)] + [q_((s * 1.55, TIEF / 2 - .35, -.62), (.10, .5, .5), BR(), .02) for s in (-1, 1)]; ganz("dreh_brett%d" % i, ps, ground=None, fest=False)
    for nm, sg in (("dreh_knopf_r", -1), ("dreh_knopf_l", 1)):
        # Sockel auf z = 0; dahinter das runde Schild mit dem Drehpfeil. Kissen bewegt sich
        ps = [lathe("so", [(0, 0), (1.0, 0), (1.05, .06), (.98, .16), (.80, .20), (.80, .14), (0, .14)], BR(), 36)]
        ps += [tube("sh", [(0, 1.5, 0), (0, 1.5, 1.2)], .07, BR(), 10), M(lathe("sd", [(0, -.07), (.92, -.07), (1.0, 0), (1.0, .07), (0, .07)], lack("creme"), 40), T(0, 1.5, 2.05) @ Rx(PI / 2)), torus("sr", (0, 1.46, 2.05), .97, .075, lack("rot" if sg < 0 else "blau"), 40, 8, Euler((PI / 2, 0, 0)))]; f = lack("rot" if sg < 0 else "blau"); R = .56; a0, a1 = (PI * .35, PI * .35 - 4.9) if sg < 0 else (PI * .65, PI * .65 + 4.9)
        ps.append(tube("pf", [(R * C(a), 1.40, 2.05 + R * S(a)) for a in np.linspace(a0, a1, 30)], .10, f, 10)); e = Vector((R * C(a1), 1.40, 2.05 + R * S(a1))); t = Vector((-S(a1), 0, C(a1))) * sg; n_ = Vector((C(a1), 0, S(a1))); y = Vector((0, .08, 0)); ps.append(obj("sp", [e + n_ * .30 + y, e - n_ * .30 + y, e + t * .46 + y, e + n_ * .30 - y, e - n_ * .30 - y, e + t * .46 - y], [(0, 1, 2), (5, 4, 3), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)], f))
        kn = lathe("kn", [(0, .10), (.78, .10), (.80, .26), (.70, .42), (.40, .50), (0, .52)], lack("rot" if sg < 0 else "blau"), 40); k = teil("knopf", [kn, torus("kr", (0, 0, .40), .60, .035, lack("creme"), 36, 8)]); ganz(nm, ps, [k], fest=False)
    # Nadelkissen quer ueber ein Fach
    ps = kissen((0, 0, 0), 3.7, TIEF - .5, .75, D("rot_satin"), D("gold_satin"), 4, .7, 22, None, .05); r = random.Random(2)
    for i in range(46): x, y = r.uniform(-1.6, 1.6), r.uniform(-2.0, 2.0); z = .38 + .36 * (max(0, 1 - abs(x / 1.85) ** 3) * max(0, 1 - abs(y / 2.25) ** 3)) ** .42; a, b = r.uniform(-.22, .22), r.uniform(-.22, .22); h = r.uniform(.45, .75); ps += [tube("na", [(x, y, z - .1), (x + a * h, y + b * h, z + h)], .022, BR(), 5)] + ([sphere("nk", (x + a * h, y + b * h, z + h), .075, lack(("gelb", "blau", "creme", "gruen")[i % 4]), 10, 8)] if i % 2 else [])
    ganz("dreh_nadeln", ps, fest=False)
# ---------------------------------------------------------------- Flur ohne Ende: Treppe rechts hinauf, links hinab
FB, FL, FH = 4.6, 12.0, 5.8
def flur():
    n, hoch, lang = 8, .5, .72; L = n * lang; ps = []
    ps += bohlen(-FL / 2, FL / 2, -FB / 2, FB / 2, 0., None, .46); ps += [q_((0, 0, -.9), (FL, FB, .78), D("weisslack"), .03), brett((0, -FB / 2 - .06, -.22), (FL + .1, .16, .44), lack("gelb"), .05)]
    q = stufen(n, hoch, lang, FB - .12, D("weisslack"), NATUR(), D("koralle_streif")); [M(p, T(FL / 2, 0, 0) @ Rz(-PI / 2)) for p in q]; ps += q
    q = stufen(n, hoch, lang, FB - .12, D("weisslack"), NATUR(), D("koralle_streif")); [M(p, T(-FL / 2 - L, 0, -n * hoch) @ Rz(-PI / 2)) for p in q]; ps += q
    # Rueckwand: Tapete folgt den Treppen, unten Holzvertaefelung, oben Decke
    def wand(x0, z0, x1, z1, u, o, y, m, d=.12):
        v = [(x0, y, z0 + u), (x1, y, z1 + u), (x1, y, z1 + o), (x0, y, z0 + o)]; o = obj("wa", v + [(a, y + d, c) for a, b, c in v], [(0, 1, 2, 3), (7, 6, 5, 4), (3, 2, 6, 7), (1, 0, 4, 5), (1, 5, 6, 2), (0, 3, 7, 4)], m, False); aussen(o); return o
    S_ = [(-FL / 2 - L, -n * hoch, -FL / 2, 0), (-FL / 2, 0, FL / 2, 0), (FL / 2, 0, FL / 2 + L, n * hoch)]
    for x0, z0, x1, z1 in S_:
        ps += [wand(x0, z0, x1, z1, -.8, FH, FB / 2, D("himmel_punkt")), wand(x0, z0, x1, z1, 0, 1.35, FB / 2 - .07, D("weisslack"), .08), wand(x0, z0, x1, z1, 1.33, 1.50, FB / 2 - .14, lack("gelb"), .16), wand(x0, z0, x1, z1, 0, .24, FB / 2 - .12, lack("gelb"), .14), wand(x0, z0, x1, z1, FH - .35, FH, FB / 2 - .14, D("weisslack"), .16)]
        ps.append(obj("de", [(x0, -FB / 2, z0 + FH), (x0, FB / 2 + .12, z0 + FH), (x1, FB / 2 + .12, z1 + FH), (x1, -FB / 2, z1 + FH), (x0, -FB / 2, z0 + FH + .5), (x0, FB / 2 + .12, z0 + FH + .5), (x1, FB / 2 + .12, z1 + FH + .5), (x1, -FB / 2, z1 + FH + .5)], [(0, 1, 2, 3), (7, 6, 5, 4), (0, 3, 7, 4)], D("creme"), False)); ps.append(wand(x0, z0, x1, z1, FH - .04, FH + .54, -FB / 2 - .12, lack("gelb"), .14))
        k = round((x1 - x0) / 1.1); ps += [brett((x0 + (x1 - x0) * (i + .5) / k, FB / 2 - .10, z0 + (z1 - z0) * (i + .5) / k + .78), (.72, .05, .74), D("weisslack"), .02) for i in range(k)]
    # dunkle Boegen an beiden Enden, mit Vorhang
    for s, z in ((1, n * hoch), (-1, -n * hoch)):
        x = s * (FL / 2 + L); ps += [brett((x + s * .5, 0, z + FH / 2 - .1), (.10, FB + .2, FH + 1.0), D("nacht_stern"), .01), q_((x + s * .25, 0, z - .5), (.6, FB, .5), D("weisslack"), .02)]
        for t in (-1, 1): ps.append(tuch(lambda u, v, t=t: (x + s * .12 + .09 * S(u * 24) * (.4 + .6 * v), t * (FB / 2 - u * (1.75 - .9 * S(PI * min(1, v * 1.5)))), z + FH - .1 - v * (FH - .15)), 30, 12, D("nacht_satin"), .04))
        ps += [tube("vs", [(x + s * .10, -FB / 2, z + FH - .18), (x + s * .10, FB / 2, z + FH - .18)], .07, BR(), 10)]
    col = [q_((0, 0, -.9), (FL, FB + 2, .9), D("creme"), 0)]
    for a, b in (((FL / 2, 0), (FL / 2 + L, n * hoch)), ((-FL / 2 - L, -n * hoch), (-FL / 2, 0))): v = [(x, y, z + d) for d in (.02, -1.2) for x, z in (a, b) for y in (-FB / 2 - 1, FB / 2 + 1)]; col.append(obj("ra", v, [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)], D("creme"), False))
    ganz("flur", ps, (), col, 1.6, 14, None)
def flursachen():
    for nm, a in (("flur_bild0", (1.9, 1.5, "gelb", "schaf")), ("flur_bild0x", (1.9, 1.5, "gelb", "wiese")), ("flur_bild1", (1.4, 1.7, "rot", "mond")), ("flur_bild2", (1.5, 1.8, "blau", "nilo")), ("flur_bild3", (1.7, 1.4, "gruen", "haus"))): ganz(nm, w_bild(*a), ground=None, fest=False)
    ps = m_kommode("rosa", False); ganz("flur_kommode", ps, fest=False)
    ps = [lathe("va", [(0, 0), (.16, 0), (.27, .22), (.24, .45), (.10, .62), (.13, .74), (.09, .74), (.07, .62), (0, .58)], lack("blau"), 26), torus("vr", (0, 0, .36), .262, .02, lack("gelb"), 26, 6)]; r = random.Random(1)
    vase = ps[:]; bl = []
    for i in range(7): a = i * 2.4; w = .12 + .09 * (i % 3); h = 1.05 + .13 * (i % 4); p = (C(a) * w * 1.6, S(a) * w * 1.6, h); bl += [tube("sg", [(0, 0, .60), (C(a) * w * .6, S(a) * w * .6, .85), p], .016, D("gruen"), 6), sphere("mi", p, .055, lack("gelb"), 10, 8)] + [sphere("bb", (p[0] + .105 * C(b), p[1] + .05 * S(b) - .01, p[2] + .105 * S(b)), (.062, .03, .062), D(("koralle", "rosa", "creme")[i % 3]), 10, 6) for b in np.linspace(0, math.tau, 7)[:-1]]
    ganz("flur_blumen", vase + bl, fest=False); ps = [lathe("va", [(0, 0), (.16, 0), (.27, .22), (.24, .45), (.10, .62), (.13, .74), (.09, .74), (.07, .62), (0, .58)], lack("blau"), 26), torus("vr", (0, 0, .36), .262, .02, lack("gelb"), 26, 6)]
    for i in range(4): a = i * 1.7 + .4; ps += [tube("lo", [(0, 0, .6), (C(a) * .14, S(a) * .1, 1.0), (C(a) * .16, S(a) * .12, 1.16)], .022, BR(), 8), sphere("lk", (C(a) * .18, S(a) * .13, 1.34), (.13, .05, .19), BR(), 14, 10)]
    ganz("flur_loeffel", ps, fest=False); ganz("flur_stuhl", m_stuhl("gelb", "blau_cord"), fest=False); ganz("flur_fenster", w_fenster(2.0, 2.2), ground=None, fest=False); ganz("flur_fensterx", w_fenster(2.0, 2.2, True), ground=None, fest=False)
    # Wanduhr mit eigenen Zeigern
    ps = [M(lathe("uh", [(0, 0), (.78, 0), (.82, .10), (.70, .22), (.66, .12), (0, .12)], lack("rot"), 40), Rx(PI / 2)), M(lathe("uz", [(.67, .125), (0, .13)], D("creme"), 40), Rx(PI / 2))] + [M(brett((0, 0, .54), (.05 if i % 3 else .08, .02, .12 if i % 3 else .17), D("holzdunkel"), .004), T(0, -.135, 0) @ Ry(i * PI / 6)) for i in range(12)] + [sphere("um", (0, -.16, 0), .05, BR(), 12, 8)]
    g = teil("gross", [brett((0, -.165, .22), (.05, .02, .52), D("holzdunkel"), .006)]); k = teil("klein", [brett((0, -.15, .15), (.07, .02, .36), lack("rot"), .006)]); ganz("flur_uhr", ps, [g, k], ground=None, fest=False)
    for nm, sch in (("flur_lampe", "gelb_karo"), ("flur_lampex", "gruen_satin")): ganz(nm, [tube("la", [(0, 0, 0), (0, 0, -1.0)], .025, D("holzdunkel"), 6), lathe("lo", [(0, 0), (.16, 0), (.13, -.08), (0, -.10)][::-1], BR(), 18), lathe("sc", [(.10, -.90), (.12, -.92), (.62, -1.42), (.58, -1.42), (.08, -.92)][::-1], D(sch), 30), torus("sr", (0, 0, -1.42), .60, .03, D("gold_satin"), 30, 6), sphere("bi", (0, 0, -1.22), .17, D("leucht"), 16, 12)], ground=None, fest=False)
    for nm, a, b in (("flur_teppich", "koralle_cord", "creme"), ("flur_teppichx", "blau_cord", "creme")): ganz(nm, [q_((0, 0, .0), (6.4, 2.3, .05), D(a), .02), q_((0, 0, .045), (5.8, 1.8, .018), D(b), .006), q_((0, 0, .058), (5.6, 1.6, .018), D(a), .006)] + [tube("fr", [(s * 3.2, y, .03), (s * 3.42, y + .02, .012)], .018, D("creme"), 4) for s in (-1, 1) for y in np.linspace(-1.1, 1.1, 26)], fest=False)
    for nm, sg in (("flur_tuer", 1), ("flur_tuerx", -1)):
        ps = [q_((0, -.05, 0), (1.7, .14, 3.3), lack("blau"), .02)] + [brett((s * .97, -.10, 1.75), (.26, .26, 3.5), D("weisslack"), .05) for s in (-1, 1)] + [brett((0, -.10, 3.45), (2.3, .30, .28), D("weisslack"), .05)] + [q_((x, -.14, z), (.58, .06, h), lack("creme"), .02) for x in (-.38, .38) for z, h in ((.25, 1.15), (1.65, 1.4))] + [sphere("kn", (sg * .68, -.24, 1.5), .09, BR(), 14, 10)]; ganz(nm, ps, fest=False)
    ps = [lathe("ss", [(0, 0), (.30, 0), (.33, .1), (.28, .9), (.32, .95), (.28, .95), (.24, .15), (0, .15)], lack("gruen"), 26)]
    for i, c in enumerate(("rot", "gelb")): a = i * 2.2 + .6; ps += [tube("sm", [(C(a) * .1, S(a) * .1, .2), (C(a) * .16, S(a) * .16, 1.35)], .05, D(c + "_punkt"), 8), tube("sg", [(C(a) * .16, S(a) * .16, 1.35), (C(a) * .17, S(a) * .17, 1.58), (C(a) * .26, S(a) * .2, 1.66), (C(a) * .34, S(a) * .2, 1.58)], .03, NATUR(), 8)]
    ganz("flur_schirme", ps, fest=False)
    # Schild fuer das Stockwerk
    ps = schild("", 1.9, .72, (0, -.06, 0), "blau", "creme"); ganz("flur_schild", ps, ground=None, fest=False)
# ---------------------------------------------------------------- Salon auf dem Kopf: Gelaufen wird auf der Zimmerdecke, die Moebel haengen oben. Alles in Achtmeterstuecken laengs x
SB, SH = 7.0, 10.0
def salon():
    # begehbares Deckenstueck: Oberkante z = 0, mit Stuckleisten und Rosette
    for nm, lg in (("salon_decke8", 8.), ("salon_decke4", 4.)):
        ps = [q_((0, 0, -1.0), (lg, SB, .95), D("creme"), .05), q_((0, 0, -.06), (lg - .5, SB - .9, .06), D("creme_satin"), .02)] + [brett((0, s * (SB / 2 - .18), .10), (lg, .36, .30), D("weisslack"), .08) for s in (-1, 1)] + [brett((s * (lg / 2 - .12), 0, .02), (.24, SB, .10), lack("gelb"), .03) for s in (-1, 1)] + [brett((0, -SB / 2 - .05, -.5), (lg + .02, .14, .28), lack("gelb"), .04)]
        m = 2 if lg > 5 else 1
        for i in range(m): x = (i - (m - 1) / 2) * 4; ps += [torus("ro", (x, 0, .0), r, d, D("weisslack"), 40, 8) for r, d in ((1.35, .07), (.95, .05))] + [M(sphere("rb", (0, 0, 0), (.13, .30, .07), D("weisslack"), 12, 8), T(x, 0, .0) @ Rz(k * math.tau / 10) @ T(0, 1.15, 0)) for k in range(10)]
        # Dachlatten darunter: man sieht, dass es nur eine Zimmerdecke ist
        ps += [brett((0, y, -1.12), (lg, .22, .26), NATUR(), .03) for y in (-2.4, 0, 2.4)]; ganz(nm, ps, (), [q_((0, 0, -1.0), (lg, SB, 1.0), D("creme"), 0)], ground=None, dist=.8)
    # Rueckwand, 8 m: im Spiel steht sie auf dem Kopf, darum hier schon umgedreht gebaut (Tapete unten hell, oben Vertaefelung)
    for k in range(3):
        ps = [brett((0, .08, SH / 2), (8., .16, SH), D("mint_punkt"), .01), brett((0, -.10, .22), (8., .30, .44), D("weisslack"), .06), brett((0, -.06, SH - .75), (8., .10, 1.5), D("weisslack"), .03), brett((0, -.10, SH - 1.56), (8., .20, .16), lack("gelb"), .04), brett((0, -.12, SH - .14), (8., .22, .28), lack("gelb"), .05)] + [brett((-3.2 + 1.6 * i, -.13, SH - .80), (1.1, .05, .86), D("mint"), .02) for i in range(6) if abs(-3.2 + 1.6 * i) < 3.9]
        if k == 0: q = w_fenster(2.6, 3.0); [M(p, T(0, 0, 5.2) @ Ry(PI)) for p in q]; ps += q
        if k == 1: q = w_bild(2.4, 1.8, "gelb", "schaf"); [M(p, T(-1.9, 0, 5.4) @ Ry(PI)) for p in q]; q2 = w_bild(1.7, 2.1, "rot", "nilo"); [M(p, T(1.9, 0, 5.2) @ Ry(PI)) for p in q2]; ps += q + q2
        if k == 2:
            for s in (-1, 1): q = [tube("wa", [(s * 2., 0, 5.0), (s * 2., -.42, 5.0), (s * 2., -.45, 5.25)], .05, BR(), 8), lathe("ws", [(.14, 0), (.34, .42), (.31, .42), (.11, .02)], D("rosa_punkt"), 24, (s * 2., -.45, 5.15)), sphere("wb", (s * 2., -.45, 5.4), .13, D("leucht"), 12, 8)]; ps += q
            q = w_bild(1.9, 1.5, "blau", "haus"); [M(p, T(0, 0, 5.6) @ Ry(PI)) for p in q]; ps += q
        ganz("salon_wand%d" % k, ps, ground=None, fest=False)
    # Fussboden ueber dem Kopf: Dielen, Teppich, darauf die Moebel, alles verkehrt herum; Oberkante (Dielen) bei z = 0, haengt nach unten
    def kopf(ps): return [M(p, Ry(PI)) for p in ps]
    for k in range(3):
        ps = bohlen(-4., 4., -SB / 2, SB / 2, 0., None, .5) + [q_((0, 0, -.7), (8., SB, .58), D("holzdunkel"), .02)]
        if k == 0: ps += [q_((0, -.3, 0), (5.6, 3.8, .05), D("koralle_cord"), .02), q_((0, -.3, .05), (5.0, 3.2, .015), D("creme"), .005)] + [lathe("tb", [(0, .05), (.75, .05), (.78, .12), (.20, .28), (.14, 1.1), (.3, 1.35), (0, 1.35)], lack("rot"), 26, (0, -.3, 0)), lathe("tp", [(0, 1.35), (1.35, 1.35), (1.40, 1.42), (1.35, 1.50), (0, 1.50)], NATUR(), 40, (0, -.3, 0))]
        if k == 0:
            for s in (-1, 1): q = m_stuhl("gelb", "blau_cord"); [M(p, T(s * 2.15, -.3, .05) @ Rz(-s * PI / 2)) for p in q]; ps += q
            ps += [lathe("ka", [(0, 1.5), (.30, 1.5), (.38, 1.72), (.30, 2.0), (.12, 2.1), (.1, 2.18), (0, 2.18)], lack("blau"), 24, (-.3, -.4, 0)), tube("kt", [(-.02, -.4, 1.68), (.28, -.4, 1.80), (.36, -.4, 2.02)], .05, lack("blau"), 10), sphere("kd", (-.3, -.4, 2.2), .07, lack("gelb"), 10, 8)] + [lathe("ta", [(0, 1.5), (.09, 1.5), (.17, 1.74), (.15, 1.74), (.07, 1.55), (0, 1.55)], lack("creme"), 18, (x, y, 0)) for x, y in ((.45, -.75), (.55, .15))]
        if k == 1: q = m_bett("lila_stern", "creme", 4.2); [M(p, T(-1.2, 1.9, 0)) for p in q]; q2 = m_kommode("rosa"); [M(p, T(2.6, 2.6, 0)) for p in q2]; ps += q + q2 + [q_((-1.0, -.6, 0), (4.2, 2.2, .05), D("mint_cord"), .02)]
        if k == 2: q = m_schrank("blau"); [M(p, T(-2.2, 2.7, 0)) for p in q]; q2 = m_stehuhr(); [M(p, T(.6, 2.8, 0)) for p in q2]; q3 = m_pflanze(); [M(p, T(2.7, 2.3, 0)) for p in q3]; ps += q + q2 + q3
        kopf(ps); ganz("salon_boden%d" % k, ps, ground=None, fest=False)
    # Kronleuchter: steht hier wie ein Baum; oben ein begehbarer Glasring
    for nm, h, R in (("salon_kron0", 2.0, 1.55), ("salon_kron1", 3.6, 1.75)):
        ps = [lathe("kf", [(0, 0), (.55, 0), (.58, .08), (.30, .22), (.10, .34), (.07, h - .9), (.16, h - .8), (.22, h - .6), (.12, h - .4), (0, h - .4)], BR(), 30), lathe("kt", [(R * .30, h - .22), (R, h - .22), (R + .05, h - .11), (R, h), (0, h + .012), (0, h - .22)], lack("creme"), 44), torus("kr", (0, 0, h - .11), R + .05, .07, BR(), 44, 8), lathe("kd", [(R * .68, h + .004), (R * .72, h + .022), (R * .76, h + .004)], lack("gelb"), 44)]
        for i in range(8):
            a = i * PI / 4; c, s = C(a), S(a); ps += [tube("ka", [(c * .15, s * .15, h - .62), (c * R * .55, s * R * .55, h - .86), (c * R * .92, s * R * .92, h - .70), (c * R * .95, s * R * .95, h - .42)], .035, BR(), 8), lathe("kk", [(0, 0), (.10, .02), (.08, .10), (0, .10)], BR(), 14, (c * R * .95, s * R * .95, h - .50)), sphere("kb", (c * (R + .16), s * (R + .16), h - .55), (.11, .11, .16), D("leucht"), 12, 10), tube("kh", [(c * (R + .02), s * (R + .02), h - .5), (c * (R + .16), s * (R + .16), h - .68)], .025, BR(), 6)]
        ganz(nm, ps, (), [lathe("kc", [(0, h - .22), (R + .1, h - .22), (R + .1, h), (0, h)], BR(), 20), lathe("kc2", [(0, 0), (.30, 0), (.14, h - .22), (0, h - .22)], BR(), 10)], dist=.6)
    # Ventilator: Nabe auf einer Stange, vier Fluegel drehen sich
    ps = [lathe("vf", [(0, 0), (.42, 0), (.45, .08), (.12, .20), (.08, .75), (0, .75)], BR(), 26)]; fl = [lathe("vn", [(0, .55), (.45, .55), (.55, .66), (.50, .92), (.25, 1.02), (0, 1.04)], lack("blau"), 30)]
    for i in range(4): q = [q_((2.05, 0, .70), (2.9, .95, .12), NATUR(), .05), q_((.62, 0, .72), (.5, .30, .08), BR(), .02), q_((3.30, 0, .695), (.24, .97, .13), lack("gelb"), .03)]; [M(p, Rz(i * PI / 2)) for p in q]; fl += q
    ganz("salon_venti", ps, [teil("fluegel", fl)], fest=False)
    # Haengelampe: schwingt als Pendel, hier von oben (vom Fussboden) herab
    ps = [tube("pa", [(0, 0, 0), (0, 0, -7.9)], .035, D("holzdunkel"), 8), lathe("ps", [(1.05, -8.6), (1.08, -8.56), (.35, -7.75), (.12, -7.7), (.12, -7.76), (1.0, -8.6)], lack("rot"), 36), torus("pr", (0, 0, -8.58), 1.06, .05, lack("creme"), 36, 8), sphere("pb", (0, 0, -8.42), .30, D("leucht"), 20, 14)]; ganz("salon_pendel", ps, ground=None, fest=False)
    # runde Deckenlampe: federt wie ein Trampolin
    ps = [lathe("df", [(0, 0), (1.25, 0), (1.3, .10), (1.2, .20), (0, .20)], BR(), 40)]; fertig_ = teil("glas", [lathe("dg", [(1.16, .18), (1.12, .42), (.85, .66), (.40, .78), (0, .80)], D("fenster"), 40), sphere("dk", (0, 0, .82), .11, BR(), 14, 10)]); ganz("salon_lampe", ps, [fertig_], fest=False)
# ---------------------------------------------------------------- Metronom mit Klappstufen
MH = 23.2
def metronom():
    """Vorn (-y) schwingt das Pendel. Oberkante der Platte oben: z = 24"""
    w0, d0, w1, d1, z0, z1 = 9.0, 8.0, 3.4, 3.1, 1.5, MH; ps = [q_((0, 0, .35), (10.6, 9.6, .75), D("holzdunkel"), .16), q_((0, 0, 1.05), (9.8, 8.8, .50), lack("gelb"), .10)] + [lathe("fu", [(0, 0), (.45, 0), (.62, .2), (.5, .4), (0, .4)], BR(), 24, (s * 4.6, t * 4.1, 0)) for s in (-1, 1) for t in (-1, 1)]
    e = lambda s, t, k: Vector((s * (w0 + (w1 - w0) * k) / 2, t * (d0 + (d1 - d0) * k) / 2, z0 + (z1 - z0) * k)); HB = D("holzrot")
    for a, b in (((-1, 1), (1, 1)), ((1, 1), (1, -1)), ((-1, -1), (-1, 1))):      # hinten, rechts, links
        q = obj("wa", [e(*a, 0), e(*b, 0), e(*b, 1), e(*a, 1)], [(0, 1, 2, 3)], HB); mod(q, "SOLIDIFY", thickness=.25, offset=0.); aussen(q); ps.append(q)
        m_ = [e(*a, .06).lerp(e(*b, .06), .14), e(*a, .06).lerp(e(*b, .06), .86), e(*a, .94).lerp(e(*b, .94), .80), e(*a, .94).lerp(e(*b, .94), .20)]; n_ = (m_[1] - m_[0]).cross(m_[3] - m_[0]).normalized(); n_ = n_ if n_.dot(m_[0]) > 0 else -n_; ps.append(ring_([p + n_ * .14 for p in m_], .07, lack("gelb"), 6))
    # Vorderseite: Rahmen mit tiefem Schacht, darin die Skala
    for s in (-1, 1): q = obj("vr", [e(s, -1, 0), e(s * .62, -1, 0), e(s * .58, -1, 1), e(s, -1, 1)], [(0, 1, 2, 3)], HB); mod(q, "SOLIDIFY", thickness=.25, offset=0.); aussen(q); ps.append(q)
    ps += [obj("sk", [e(-.66, -.72, .0), e(.66, -.72, .0), e(.62, -.62, 1), e(-.62, -.62, 1)], [(0, 1, 2, 3)], lack("creme"))]; f = lambda x, k, d=0.: e(-.66, -.72, 0).lerp(e(-.62, -.62, 1), k).lerp(e(.66, -.72, 0).lerp(e(.62, -.62, 1), k), (x / .64 + 1) / 2) + Vector((0, -.04 - d, 0))
    for i, t in enumerate(("208", "176", "144", "120", "96", "80", "66", "54", "44")):
        k = .30 + i * .07; ps += [tube("sl", [f(-.30, k), f(-.12, k)], .035, D("holzdunkel"), 5), tube("sl", [f(.12, k), f(.30, k)], .035, D("holzdunkel"), 5), M(schrift(t, .62, D("holzdunkel"), .012, .003, "Lobster"), T(*f(-.48 if i % 2 else .48, k)) @ Rx(.10))]
    ps += [tube("kt", [e(s, t, 0), e(s, t, 1)], .17, lack("gelb"), 10) for s in (-1, 1) for t in (-1, 1)]; ps += [q_((0, 0, MH - .1), (4.1, 3.8, .45), D("holzdunkel"), .10), q_((0, 0, MH + .35), (4.6, 4.3, .45), lack("gelb"), .10), q_((0, 0, MH + .79), (4.0, 3.7, .03), D("koralle_cord"), .01)]
    # Aufziehschluessel rechts
    k_ = [M(lathe("sw", [(0, 0), (.16, 0), (.16, 1.0), (0, 1.0)], BR(), 18), T(4.1, 0, 4.6) @ Ry(PI / 2 - .12)), torus("sr", (5.15, .48, 4.75), .42, .12, BR(), 26, 10, Euler((0, PI / 2, 0))), torus("sr", (5.15, -.48, 4.75), .42, .12, BR(), 26, 10, Euler((0, PI / 2, 0)))]; ps += k_
    pe = [lathe("ps", [(0, -.6), (.10, -.6), (.07, 18.5), (0, 18.5)], BR(), 12), lathe("pk", [(0, 18.4), (.16, 18.5), (.10, 18.8), (0, 18.85)], BR(), 14), lathe("pg", [(0, -.32), (.42, -.32), (.50, -.2), (.50, .2), (.42, .32), (0, .32)], BR(), 28)]; M(pe[-1], Rx(PI / 2)); q = obj("gw", [(x, y, z) for y in (-.28, .28) for x, z in ((-.75, 10.2), (.75, 10.2), (1.05, 12.2), (-1.05, 12.2))], [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], lack("blau")); mod(q, "BEVEL", width=.10, segments=3); aussen(q); pe += [q, M(lathe("gk", [(0, 0), (.22, 0), (.18, .12), (0, .12)], BR(), 20), T(0, -.28, 11.2) @ Rx(PI / 2))]
    p = teil("pendel", pe); p.location = (0, -3.35, 3.4)
    v = [e(s * 1.02, t * 1.02, k) for k in (0, 1) for t in (-1, 1) for s in (-1, 1)]; c = obj("kk", v, [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)], D("creme"), False); aussen(c)
    ganz("metronom", ps, [p], [c, q_((0, 0, 0), (10.6, 9.6, 1.55), D("creme"), 0), q_((0, 0, MH - .1), (4.6, 4.3, .90), D("creme"), 0)], 1.6)
def klappstufen():
    # Ursprung an der Innenkante oben; das Brett zeigt nach -y (nach aussen), der Arm nach +y (zum Metronom)
    for nm, c, z in (("klappstufe0", "rot", "kreis"), ("klappstufe1", "blau", "raute"), ("klappstufe2", "gelb", "fest")):
        br = [q_((0, -1.25, -.24), (2.9, 2.4, .24), lack(c), .07), q_((0, -1.25, -.012), (2.45, 1.95, .03), D({"rot": "koralle_cord", "blau": "blau_cord", "gelb": "gelb_cord"}[c]), .01), tube("sc", [(-1.2, -.02, -.12), (1.2, -.02, -.12)], .10, BR(), 12)] + [sphere("se", (s * 1.25, -.02, -.12), .13, BR(), 12, 8) for s in (-1, 1)]
        if z == "kreis": br.append(torus("zk", (0, -1.25, .012), .52, .06, lack("creme"), 32, 6))
        elif z == "raute": br.append(ring_([(0, -1.9, .012), (.65, -1.25, .012), (0, -.6, .012), (-.65, -1.25, .012)], .06, lack("creme"), 6))
        br += [brett((s * .9, -1.1, -.30), (.14, 1.9, .14), BR(), .02) for s in (-1, 1)]; o = teil(nm, br); export(nm, [o]); reset()
    ps = [tube("ar", [(s * .9, -.02, -.14), (s * .9, .5, -.18), (s * .9, 2.6, -.20)], .09, BR(), 10) for s in (-1, 1)] + [tube("as", [(s * .9, .30, -.20), (s * .9, 2.4, -1.5)], .06, BR(), 8) for s in (-1, 1)]; ganz("klapparm", ps, ground=None, fest=False)
# ---------------------------------------------------------------- Verdrehter Treppenturm
def turm_(name, c0, c1, lauf, spiegel):
    """Drei Ebenen (0, 6, 12); eine Treppe geht man wirklich, andere haengen an der Wand und unter der Decke"""
    R = 6.5; ps, col = [], []; W = D("weisslack"); E = D("creme")
    def t_(q, M_): [M(p, M_) for p in q]; ps.extend(q)
    def rampe(M_, L, H, b): v = [M_ @ Vector((x, y, z)) for z_ in (.02, -.6) for y, z in ((0, z_), (L, H + z_)) for x in (-b / 2, b / 2)]; c = obj("ra", v, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 2, 6, 4), (1, 5, 7, 3), (0, 4, 5, 1), (2, 3, 7, 6)], W, False); aussen(c); col.append(c)
    def kl(c, s): ps.append(q_(c, s, E, .05)); col.append(q_(c, s, E, 0))
    sp = -1 if spiegel else 1
    for x in (-1, 1):
        for y in (-1, 1):
            h = 17.4; ps += [q_((x * R, y * R, 0), (1.5, 1.5, h), W, .08), q_((x * R, y * R, 0), (1.8, 1.8, .7), lack(c0), .08)] + [q_((x * R, y * R, z), (1.72, 1.72, .35), lack(c0), .06) for z in (5.05, 11.05, h)]; col.append(q_((x * R, y * R, 0), (1.5, 1.5, h + .3), W, 0)); ps += knauf((x * R, y * R, h + .33), .42, BR())
    # Ebenen mit Ausschnitt fuer die Treppe
    def ebene(z, loch):
        x0, x1, y0, y1 = loch; St = [((-R, x0), (-R, R)), ((x1, R), (-R, R)), ((x0, x1), (-R, y0)), ((x0, x1), (y1, R))]
        for (a, b), (c, d) in St:
            if b - a > .05 and d - c > .05:
                m = ((a + b) / 2, (c + d) / 2); s = (b - a, d - c); ps.append(q_((m[0], m[1], z - .55), (s[0], s[1], .53), E, .01)); col.append(q_((m[0], m[1], z - .55), (s[0], s[1], .55), E, 0)); nx, ny = max(1, round(s[0] / 1.3)), max(1, round(s[1] / 1.3))
                for i in range(nx):
                    for j in range(ny): ps.append(q_((a + s[0] * (i + .5) / nx, c + s[1] * (j + .5) / ny, z - .03), (s[0] / nx - .05, s[1] / ny - .05, .035), D("lila" if (round((a + s[0] * (i + .5) / nx + 40) / 1.3) + round((c + s[1] * (j + .5) / ny + 40) / 1.3)) % 2 else "creme"), .012))
        ps.extend(brett((0, s * (R + .02), z - .28), (2 * R - 1.5, .22, .64), lack(c0), .05) for s in (-1, 1)); ps.extend(brett((s * (R + .02), 0, z - .28), (.22, 2 * R - 1.5, .64), lack(c0), .05) for s in (-1, 1))
    # Treppe 1: links (x = -4.6) von vorn nach hinten hinauf; Treppe 2: hinten von links nach rechts
    TX = -4.45 * sp; n, hoch, lang = 12, .5, .68; L = n * lang
    ebene(6.0, (min(TX - 1.35, TX + 1.35), max(TX - 1.35, TX + 1.35), -3.9, 4.3)); M1 = T(TX, -3.9, 0); t_(stufen(n, hoch, lang, 2.5, E, NATUR(), D(lauf)), M1); rampe(M1, L, 6.0, 2.6)
    ebene(12.0, (-4.1, 4.1, 3.35, 5.75)); M2 = T(-4.1 * sp, 4.55, 6.0) @ Rz(-PI / 2 * sp); t_(stufen(n, hoch, lang, 2.2, E, NATUR(), D(lauf)), M2); rampe(M2, L, 6.0, 2.3)
    # Gelaender um die Ausschnitte und aussen herum
    g = gelaender([(TX + 1.5 * sp, 3.9, 6), (TX + 1.5 * sp, -3.9, 6), (TX - 1.3 * sp, -4.0, 6)]); ps += g; g = gelaender([(4.2 * sp, 3.2, 12), (-4.2 * sp, 3.2, 12)]); ps += g
    for a, b in (((TX + 1.5 * sp, -3.9), (TX + 1.5 * sp, 3.9)), ): m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2); col.append(q_((m[0], m[1], 6), (.14, 7.8, 1.1), E, 0))
    col.append(q_((0, 3.2, 12), (8.4, .14, 1.1), E, 0)); col.append(q_((TX + .1 * sp, -4.0, 6), (2.8, .14, 1.1), E, 0))
    # Boegen zwischen den Pfeilern
    for z in (0, 6):
        for k in range(4):
            q = [bogenrand("bo", 2 * R - 1.7, 0.01, 0, .30, lack(c1), 0., 26)]; M(q[0], Rz(k * PI / 2) @ T(0, -R, z + .0) @ Matrix.Diagonal((1, 1, .0 + (5.2 / (R - .85)), 1))); ps += q
    # Wand rechts aussen mit seitlicher Treppe: dreht man den Kopf, kann man sie hinaufgehen
    X = R * sp; ps.append(brett((X, 0, 8.7), (.30, 2 * R - 1.5, 5.0), D("himmel_blume"), .02)); col.append(q_((X, 0, 6.0), (.3, 2 * R - 1.5, 5.2), E, 0))
    q = stufen(9, .5, .68, 1.9, E, NATUR(), D(lauf)); t_(q, T(X + .16 * sp, -3.1, 6.35) @ Ry(PI / 2 * sp) @ T(-1.05 * sp, 0, 0) ); q = tuerblatt_("rot" if c0 != "rot" else "blau"); t_(q, T(X + .16 * sp, 4.35, 8.1) @ Ry(PI / 2 * sp) @ Rz(0) )
    # Oben ein Balken, daran haengt eine Treppe kopfueber und eine Tuer
    ps += [brett((0, 0, 17.1), (2 * R, 3.0, .6), E, .05), brett((0, -1.55, 17.1), (2 * R + .1, .16, .7), lack(c0), .04), brett((0, 1.55, 17.1), (2 * R + .1, .16, .7), lack(c0), .04)] + [brett((0, s * R, 17.0), (2 * R, .9, .7), E, .05) for s in (-1, 1)] + [brett((s * R, 0, 17.0), (.9, 2 * R, .7), E, .05) for s in (-1, 1)]; col.append(q_((0, 0, 16.8), (2 * R, 3.0, .6), E, 0))
    q = stufen(6, .5, .68, 2.2, E, NATUR(), D(lauf)); t_(q, T(4.6 * sp, 0, 16.82) @ Ry(PI) @ Rz(-PI / 2 * sp)); q = tuerblatt_("gelb"); t_(q, T(-3.6 * sp, 0, 16.82) @ Ry(PI))
    ganz(name, ps, (), col, 1.8, 12)
def tuerblatt_(c):
    """Zierde: Tuer mit Rahmen und Matte, steht auf z = 0"""
    ps = [bogenplatte("tu", 1.5, 1.7, 0, .14, lack(c)), bogenrand("tr", 1.7, 1.7, 0, .14, lack("creme")), sphere("kn", (.48, -.16, 1.1), .09, BR(), 12, 8), sphere("kn", (.48, .16, 1.1), .09, BR(), 12, 8), q_((0, -.55, 0), (1.5, .8, .05), D("mint_strick"), .02)] + [tube("fu", [(x, -.08, .1), (x, -.08, 1.9)], .02, D("holzdunkel"), 5) for x in (-.37, 0, .37)]; return ps
def turm0(): turm_("treppenturm0", "blau", "gelb", "koralle_streif", False)
def turm1(): turm_("treppenturm1", "rot", "gruen", "mint_streif", True)
# ENDE
if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
