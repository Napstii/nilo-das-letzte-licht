"""Rund ums Himmelbett: Riesen-Nachttisch mit Lampe, Buechern und Milchglas, Gardinenstange, ausrollbarer Laeufer, sausendes Kissen, Pantoffeln, Bettvorleger.  blender -b --python traum_tisch.py -- nachttisch tischsachen stange laeufer pantoffeln"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from traum_figuren import *
from traum_haus import ganz, teil, brett
GM = BR
def griff(p, r): x, y, z = p; return [M(lathe("gr", [(0, 0), (r * 1.25, 0), (r * 1.3, r * .18), (r * .5, r * .34), (r * .42, r * .8), (r * .95, r * 1.25), (r * 1.0, r * 1.7), (r * .6, r * 2.05), (0, r * 2.15)], GM(), 26), T(x, y, z) @ Rx(PI / 2))]
def front(c, b, h, y, farbe="creme"):
    """Schubladenfront mit Fuellung, Vorderkante nach -y"""
    x, z = c; return [q_((x, y, z), (b, .42, h), lack("blau"), .10), q_((x, y - .20, z + .30), (b - .7, .16, h - .6), lack(farbe), .07), q_((x, y - .27, z + .62), (b - 1.5, .10, h - 1.24), lack("blau"), .05)]
def nachttisch():
    """11 x 9.8 m, Platte bei 12 m. Die mittlere Schublade steht offen, drin liegen Decken und Strumpfknaeuel"""
    L = lack("blau"); ps = []; W, D_ = 10.0, 9.0
    for s in (-1, 1):
        for t in (-1, 1): x, y = s * 4.55, t * 4.05; ps += [lathe("fu", [(0, 0), (.42, 0), (.62, .12), (.78, .45), (.66, .78), (.40, .95), (.52, 1.15), (.62, 1.3), (0, 1.3)], GM() if False else lack("gelb"), 26, (x, y, 0)), q_((x, y, 1.25), (.9, .9, 10.2), L, .12)] + [torus("pr", (x, y, z), .60, .07, GM(), 24, 8) for z in ()]
    ps += [q_((s * 4.72, 0, 1.45), (.36, 7.4, 9.9), lack("creme"), .05) for s in (-1, 1)] + [q_((0, 4.20, 1.45), (8.4, .36, 9.9), L, .05), q_((0, -.0, 1.35), (9.2, 8.3, .35), L, .05), q_((0, 0, 11.1), (10.4, 9.3, .40), L, .10), q_((0, 0, 11.44), (11.2, 10.0, .56), lack("rot"), .16)]
    for s in (-1, 1): ps += [q_((s * 4.92, 0, 2.2), (.16, 5.8, 3.6), L, .05), q_((s * 4.92, 0, 6.6), (.16, 5.8, 3.6), L, .05)]
    ps += [q_((0, -3.95, z), (8.3, .9, .34), L, .06) for z in (4.62, 7.96)] + [q_((0, -3.95, 1.35), (8.3, .9, .40), L, .06)]
    for z in (1.72, 8.28): ps += front((0, z), 8.2, 2.86, -4.2) + griff((-2.0, -4.52, z + 1.43), .34) + griff((2.0, -4.52, z + 1.43), .34)
    # offene Schublade
    o = 4.0; ps += front((0, 5.0), 8.2, 2.86, -4.2 - o) + griff((-2.0, -4.52 - o, 6.43), .34) + griff((2.0, -4.52 - o, 6.43), .34) + [q_((0, -2.0 - o / 2, 5.02), (7.7, 4.2 + o, .26), D("natur"), .03)] + [q_((s * 3.75, -2.0 - o / 2, 5.05), (.28, 4.2 + o, 2.45), D("natur"), .05) for s in (-1, 1)]
    for i, (f, h) in enumerate((("himmel_karo", .62), ("rosa_punkt", .60), ("gelb_streif", .58))): ps += [q_((.10 * (i - 1), -5.0, 5.28 + i * .60), (6.9 - .2 * i, 5.3 - .12 * i, h), D(f), .24)]
    ps += [q_((0, -2.2, 5.3), (6.8, .5, 2.55), D("nacht"), .02)]
    for (x, y, f, r) in ((-2.75, -7.1, "koralle_streif", .58), (2.7, -3.4, "mint_streif", .62), (-2.8, -3.3, "gelb_punkt", .52)): ps += [sphere("so", (x, y, 7.06 + r * .72), (r * 1.1, r, r * .86), D(f), 22, 14), torus("sb", (x, y - r * .34, 7.06 + r * .78), r * .62, r * .20, D("creme_strick"), 22, 8, Euler((1.15, 0, .2)))]
    # Spitzendeckchen auf der Platte
    n = 96; v = [(0, 0, 12.045)]; f = []
    for k, r in enumerate((1.2, 2.4, 3.3, 3.85)):
        for i in range(n): a = math.tau * i / n; q = r * (1 + (.045 * abs(S(a * 8)) if k == 3 else 0)); v.append((C(a) * q - .6, S(a) * q * .98 - .2, 12.045 - (.018 if k == 3 else 0)))
    v[0] = (-.6, -.2, 12.05); f += [(0, 1 + i, 1 + (i + 1) % n) for i in range(n)]
    for k in range(3): f += [(1 + k * n + i, 1 + (k + 1) * n + i, 1 + (k + 1) * n + (i + 1) % n, 1 + k * n + (i + 1) % n) for i in range(n)]
    ps.append(obj("dk", v, f, D("creme_satin"))); ps += [torus("dr", (-.6, -.2, 12.045), r, .05, D("weisslack"), 64, 5) for r in (1.25, 2.45)] + [torus("dl", (-.6 + C(a) * 3.05, -.2 + S(a) * 3.0, 12.045), .42, .04, D("weisslack"), 18, 5) for a in np.linspace(0, math.tau, 17)[:-1]]
    fertig("nachttisch", ps, True, (), 2.6, 14, 0.)
def titel(t, h, p, farbe="papier"):
    from traum_alb import text_
    o = text_(t, h, "Pacifico", farbe, .05); return M(o, T(*p) @ Rx(PI / 2))
def buch(b, t, h, f, tx, ring="gold_satin"):
    """liegt flach, Ruecken nach -y"""
    ps = [q_((0, .10, .16), (b - .5, t - .5, h - .32), D("papier"), .06), q_((0, 0, 0), (b, t, .18), lack(f), .05), q_((0, 0, h - .18), (b, t, .18), lack(f), .05)]; n = 12
    rk = obj("rk", [(x, -t / 2 + .10 - .30 * S(PI * i / n), h * i / n) for x in (-b / 2, b / 2) for i in range(n + 1)], [(i, n + 1 + i, n + 2 + i, i + 1) for i in range(n)], lack(f)); mod(rk, "SOLIDIFY", thickness=.16, offset=0.); ps.append(rk)
    ps += [tube("rr", [(x, -t / 2 + .08 - .30 * S(PI * i / n), .04 + (h - .08) * i / n) for i in range(n + 1)], .055, D(ring), 7) for x in (-b / 2 + .55, b / 2 - .55)] + [q_((-b / 2 + .9 + .0, t / 2 - .22, .2), (.10, .10, .1), D("papier"), 0)]
    for i in range(1, 8): z = .18 + (h - .36) * i / 8; ps += [tube("bl", [(-b / 2 + .252, t / 2 - .16, z), (b / 2 - .252, t / 2 - .16, z)], .012, D("creme_cord"), 4)]
    o = titel(tx, h * .62, (0, 0, h / 2))
    for w in o.data.vertices: w.co.y = -t / 2 + .10 - .30 * S(PI * min(1, max(0, w.co.z / h))) - .088 + w.co.y * .6
    ps.append(o); return ps
def tischsachen():
    # Lampe: Keramikfuss, Messinghals, Schirm mit Fransen
    fu = lathe("fu", [(0, 0), (1.35, 0), (1.42, .14), (1.30, .30), (1.0, .42), (1.45, 1.0), (1.72, 1.75), (1.55, 2.5), (1.0, 3.1), (.55, 3.45), (.45, 3.7), (0, 3.7)], lack("gruen"), 48); ps = [fu] + [torus("fr", (0, 0, z), r, .07, GM(), 40, 8) for z, r in ((.34, 1.22), (3.48, .56))]
    ps += [M(stern(.30, .13, 0, .06, GM()), T(C(a) * 1.72, S(a) * 1.72, 1.75) @ Rz(a + PI / 2) @ Rx(PI / 2)) for a in np.linspace(0, math.tau, 9)[:-1]] + [lathe("ha", [(.30, 3.7), (.34, 3.8), (.18, 3.95), (.16, 4.6), (.30, 4.7), (.30, 5.1), (.20, 5.2), (0, 5.2)], GM(), 24)]; n = 80
    def sch(u, v): a = u * math.tau; r = (2.45 - 1.05 * v ** .9) * (1 + .014 * S(a * 24) * (1 - v * .6)); return (C(a) * r, S(a) * r, 4.5 + 2.9 * v)
    ps.append(tuch(sch, 96, 10, D("gelb_stern"), .06)); ps += [ring_([Vector(sch(i / n, v)) for i in range(n)], .075, D("gold_satin"), 8) for v in (0, 1)] + [tube("ar", [(C(a) * .2, S(a) * .2, 5.1), (C(a) * 1.38, S(a) * 1.38, 7.32)], .035, GM(), 6) for a in (0, math.tau / 3, math.tau * 2 / 3)]
    for i in range(56): q = Vector(sch(i / 56, 0)); a = math.tau * i / 56; ps.append(tube("fn", [q, q + Vector((C(a) * .04, S(a) * .04, -.22)), q + Vector((C(a) * .02, S(a) * .02, -.50 - .04 * (i % 2)))], [.045, .06, .03], D("gold_satin"), 6))
    ps += [sphere("bi", (0, 0, 5.75), (.52, .52, .62), D("leucht"), 22, 16), tube("zk", [(.5, -.55, 5.2), (.52, -.60, 4.3), (.50, -.60, 3.5)], .03, GM(), 6), sphere("zg", (.50, -.60, 3.4), .13, D("holzrot"), 14, 10)]; fertig("tischlampe", ps, True, (), 1.8, 16, 0.)
    # zwei Buecherstapel
    ps = []; [[M(q, T(x, y, z) @ Rz(a)) for q in B] and ps.extend(B) for B, x, y, z, a in ((buch(4.6, 3.5, 1.35, "gruen", "Tausend Schafe"), 0, 0, 0, .10), (buch(4.0, 3.0, 1.15, "gelb", "Mein Kissen und ich"), .1, .05, 1.35, -.14))]; fertig("buecher0", ps, True, (), 1.4, 14, 0.)
    ps = []; [[M(q, T(x, y, z) @ Rz(a)) for q in B] and ps.extend(B) for B, x, y, z, a in ((buch(5.0, 3.9, 1.45, "blau", "Gute Nacht"), 0, 0, 0, -.08), (buch(4.7, 3.6, 1.20, "rosa", "Schlaflieder"), -.1, .05, 1.45, .12), (buch(4.8, 3.5, 1.30, "pflaume", "Der müde Bär"), .1, 0, 2.65, -.05), (buch(4.4, 3.4, 1.05, "rot", "Nur noch ein Kapitel"), 0, 0, 3.95, .09))]; fertig("buecher1", ps, True, (), 1.4, 14, 0.)
    # Milchglas und Kekse
    ps = [lathe("ml", [(0, .16), (.82, .16), (.98, 1.9), (0, 1.9)], D("weisslack"), 40), lathe("gl", [(0, 0), (.86, 0), (.94, .10), (1.16, 2.7), (1.14, 2.76), (1.06, 2.7), (.86, .14), (0, .12)], D("klarglas"), 44), tube("st", [(-.35, 0, .3), (.55, .1, 3.1), (1.15, .15, 3.45)], .11, D("rot_streif"), 14)]; fertig("milchglas", ps, True, (), .9, 14, 0.)
    ps = [lathe("te", [(0, .06), (.95, .06), (1.05, 0), (1.15, .06), (1.95, .30), (2.02, .36), (1.95, .40), (1.10, .18), (0, .16)], D("weisslack"), 48), torus("tr", (0, 0, .36), 1.90, .035, lack("blau"), 48, 6)]; r = random.Random(4)
    for x, y, z, k in ((-.6, .3, .16, 0), (.65, .35, .16, 1), (.05, -.7, .16, 0), (.1, .1, .52, 1)):
        ps += [M(lathe("ke", [(0, 0), (.62, 0), (.74, .10), (.72, .26), (.55, .36), (0, .40)], D("braun"), 26), T(x, y, z))]; ps += [sphere("ks", (x + C(a) * q, y + S(a) * q, z + .37 - .10 * q), (.10, .09, .06), D("holzdunkel"), 8, 6) for a, q in ((r.uniform(0, 6.28), r.uniform(.05, .52)) for _ in range(7))]
    fertig("keksteller", ps, True, (), .7, 14, 0.)
    # Lesebrille, zusammengeklappt abgelegt
    ps = []
    for s in (-1, 1): ps += [torus("bg", (s * 1.05, 0, .84), .80, .085, D("holzrot"), 40, 10, Euler((PI / 2 - .12, 0, 0))), M(lathe("bl", [(0, -.015), (.76, -.015), (.76, .015), (0, .015)], D("klarglas"), 40), T(s * 1.05, 0, .84) @ Rx(PI / 2 - .12)), tube("bb", [(s * 1.83, .02, 1.05), (s * 1.93, .18, 1.02), (s * 1.90, 1.9, .40), (s * 1.84, 2.7, .12)], [.08, .08, .07, .09], D("holzrot"), 10)]
    ps += [tube("bn", [(-.30, 0, 1.05), (0, -.04, 1.22), (.30, 0, 1.05)], .075, D("holzrot"), 10)]; fertig("lesebrille", ps, True, (), .6, 14, 0.)
def stange():
    """Gardinenstange 43 m laengs der linken Bettseite, Mitte bei (0, 0, 0). Messingarme greifen um die Knaeufe der Pfosten"""
    L_ = 43.; ps = [tube("st", [(0, -L_ / 2, 0), (0, L_ / 2, 0)], .26, D("holznatur"), 22)]
    for s in (-1, 1): ps += [M(lathe("kn", [(0, 0), (.34, 0), (.42, .12), (.30, .30), (.34, .46), (.70, .95), (.78, 1.4), (.55, 1.9), (.20, 2.15), (.26, 2.35), (0, 2.5)], GM(), 30), T(0, s * L_ / 2, 0) @ Rx(-s * PI / 2))]
    for y in (-17., 17.): ps += [torus("ba", (4.5, y, -.62), .80, .17, GM(), 32, 10), tube("ar", fein([(3.72, y, -.62), (2.9, y, -.66), (1.6, y, -.95), (.5, y, -.72), (.05, y, -.34)], [.16, .15, .14, .14, .15])[0], .15, GM(), 12), torus("hr", (0, y, -.02), .36, .10, GM(), 26, 9, Euler((PI / 2, 0, 0)))]
    ps = [o for o in ps]; fertig("gardinenstange", ps, True, (), 1.4, 12, None)
def ring_haken(y=0.): return [torus("ri", (0, y, 0), .40, .075, GM(), 30, 9, Euler((PI / 2, 0, 0))), torus("ro", (0, y, -.50), .11, .035, GM(), 16, 7, Euler((PI / 2, 0, 0)))]
SEIL = 5.4                                                                             # so tief haengen Bretter und Kissen unter der Stange
def laeufer():
    # Brett an vier Seilen: Ursprung = Oberkante Brett, die Stange liegt SEIL darueber
    ps = [q_((0, 0, -.24), (4.4, 3.4, .24), lack("gelb"), .07)] + [q_((0, t * 1.45, -.38), (4.5, .26, .18), lack("rot"), .04) for t in (-1, 1)]
    for t in (-1, 1):
        k = Vector((0, t * 1.1, SEIL - .58)); ps += [M(q, T(0, 0, SEIL)) for q in ring_haken(t * 1.1)]
        for s in (-1, 1): ps += [tube("se", [(s * 2.05, t * 1.45, -.40), (s * 2.05, t * 1.45, .3), k], .055, D("creme_strick"), 8), sphere("sk", (s * 2.05, t * 1.45, -.46), .15, D("creme_strick"), 12, 8), sphere("sh", (s * 2.05, t * 1.45, .04), .12, D("rot"), 12, 8)]
    ps += polster_((0, 0, .0), 3.7, 2.7); fertig("haengebrett", ps, False, (), .9, 14, None)
    # Rolle: Achse laengs x, Halbmesser 1 (im Spiel skaliert), Stirnseiten mit Schneckenmuster
    n = 34; v = []; k = 10; B_ = 3.1
    for j in range(k + 1):
        for i in range(n): a = math.tau * i / n; v.append(((j / k - .5) * B_, C(a), S(a)))
    ps = [uv_fest(obj("ro", v, [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(k) for i in range(n)], D("koralle_cord")), lambda w: ((w // n) / k * B_, (w % n) / n * math.tau, math.tau))]
    for s in (-1, 1): ps += [M(lathe("rs", [(1.0, 0), (0, 0)], D("creme"), n), T(s * B_ / 2, 0, 0) @ Ry(s * PI / 2)), tube("rw", [(s * (B_ / 2 + .012), C(a) * (.10 + .88 * a / (math.tau * 4)), S(a) * (.10 + .88 * a / (math.tau * 4))) for a in np.linspace(0, math.tau * 4, 120)], .035, D("koralle"), 5), M(torus("rg", (0, 0, 0), .985, .05, D("gold_satin"), 40, 7), T(s * (B_ / 2 - .09), 0, 0) @ Ry(PI / 2))]
    fertig("laeufer_rolle", ps, False, (), .6, 12, None)
    # ein halber Meter Bahn, laengs y, Oberkante bei 0
    ps = [q_((0, 0, -.10), (2.9, .5, .10), D("koralle_cord"), 0), q_((0, 0, -.005), (1.9, .5, .012), D("creme"), 0), q_((0, 0, .004), (1.7, .5, .012), D("koralle_cord"), 0)] + [tube("rk", [(s * 1.47, -.25, -.05), (s * 1.47, .25, -.05)], .075, D("gold_satin"), 9, False) for s in (-1, 1)]; fertig("laeufer_bahn", ps, False, (), .5, 8, None)
    ps = [tube("fs", [(x, 0, -.04), (x + .03 * S(x * 9), -.20, -.06), (x, -.42, -.16)], [.035, .045, .02], D("gold_satin"), 6) for x in np.linspace(-1.42, 1.42, 34)] + [tube("fk", [(-1.5, 0, -.045), (1.5, 0, -.045)], .07, D("gold_satin"), 8)]; fertig("laeufer_franse", ps, False, (), .3, 8, None)
    # Scheibe am Scharnier: Ursprung = Scharnier oben, haengt herunter
    ps = [M(lathe("sc", [(0, -.05), (.50, -.05), (.56, 0), (.50, .05), (0, .05)], D("weisslack"), 40), T(0, 0, -.68) @ Rx(PI / 2)), M(torus("s1", (0, 0, 0), .54, .05, lack("rot"), 40, 8), T(0, 0, -.68) @ Rx(PI / 2)), M(lathe("s2", [(0, .05), (.34, .05), (.34, .075), (0, .075)], lack("rot"), 34), T(0, 0, -.68) @ Rx(PI / 2)), M(stern(.24, .105, 0, .05, D("sterngold")), T(0, -.075, -.68) @ Rx(PI / 2)), M(lathe("s4", [(0, .05), (.34, .05), (.34, .075), (0, .075)], lack("rot"), 34), T(0, 0, -.68) @ Rx(-PI / 2)), torus("oe", (0, 0, 0), .09, .03, GM(), 16, 7, Euler((0, PI / 2, 0))), tube("ob", [(0, 0, -.05), (0, 0, -.16)], .03, GM(), 7)]; fertig("laeufer_scheibe", ps, False, (), .5, 16, None)
    # Halter dafuer: Buegel ueber dem Brett
    ps = [tube("hb", fein([(-2.0, 0, 0), (-2.0, 0, 2.2), (-1.7, 0, 2.55), (0, 0, 2.62), (1.7, 0, 2.55), (2.0, 0, 2.2), (2.0, 0, 0)], [.06] * 7)[0], .06, GM(), 9)] + [lathe("hf", [(0, 0), (.16, 0), (.16, .05), (.08, .10), (0, .10)], GM(), 16, (s * 2.0, 0, 0)) for s in (-1, 1)]; fertig("laeufer_halter", ps, False, (), .5, 10, None)
    # sausendes Kissen an zwei Gardinenringen: Ursprung = Ringmitte auf der Stange
    ps = [M(q, T(0, 0, 0)) for t in (-.55, .55) for q in ring_haken(t)]; kp = kissen((0, 0, -SEIL - .78), 3.5, 3.5, .95, D("lila_stern"), D("gold_satin"), 52, 1.0, 22); ps += kp
    for s in (-1, 1):
        for t in (-1, 1): ps += [tube("ks", [(0, t * .55, -.60), (s * 1.42, t * 1.42, -SEIL - .25)], .045, D("gold_satin"), 7)] + quaste((s * 1.62, t * 1.62, -SEIL - .30), .62, D("gold_satin"), .13)
    fertig("sausekissen", ps, False, (), .9, 14, None)
def polster_(c, b, t): return [o for o in kissen((c[0], c[1], c[2] - .06), b, t, .13, D("rot_karo"), D("gold_satin"), 9, .4, 14)]
def pantoffeln():
    """Riesenpantoffel, 7 m lang, Spitze nach -y"""
    for nr, sg in ((0, 1), (1, -1)):
        def soh(a): x, y = C(a), S(a); b = 1.45 + .32 * (1 if y < 0 else 0) * abs(y) ** .5 - .18 * math.exp(-((y - .15) / .3) ** 2); return (x * b + sg * .22 * y * y * (1 if y < 0 else 0), y * 3.5)
        n = 60; um = [soh(math.tau * i / n) for i in range(n)]; v = []; pr = [(.94, 0), (1.0, .10), (1.0, .34), (.96, .44)]
        for k_, z in pr: v += [(x * k_, y * (1 - (1 - k_) * .5), z) for x, y in um]
        f = [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in range(3) for i in range(n)]; ps = [obj("so", v, f, D("holzdunkel")), obj("s2", [(x * .96, y * .98, .44 + .10 * (1 - (i % 1))) for i, (x, y) in enumerate(um)] + [(0, 0, .60)], [(i, (i + 1) % n, n) for i in range(n)], D("creme_strick"))]
        def ob(u, w):
            a = -PI + PI * u; y0 = -3.42 + 3.9 * w; hb = (1.0 - ((min(0, y0 + .6)) / 2.83) ** 2 if y0 < -.6 else 1.) ; hb = math.sqrt(max(0., hb)); b = 1.84 * hb; h = (.40 + 1.62 * ease(w * 1.05)) * (.25 + .75 * hb) ; return (-C(a) * b * 1.0 + sg * .22 * max(0, -y0 / 3.5) ** 2, y0, .42 + max(0, -S(a)) ** .8 * h)
        ps.append(tuch(ob, 36, 22, D("rosa_strick"), .22)); ps.append(tube("pl", [ob(u, 1) for u in np.linspace(0, 1, 30)], .30, D("wolle"), 12)); displace(ps[-1], .07, 1.6, 3)
        ps += [bommel((sg * .05, -1.5, 2.05), .62, D("wolle"), 7)]; fertig("pantoffel%d" % nr, ps, True, (), 1.4, 16, 0.)
    # Bettvorleger: runder Flickenteppich
    ps = []; F_ = ("koralle_cord", "creme_cord", "himmel_cord", "gelb_cord", "lila_cord", "mint_cord"); r0 = 0
    for i, r1 in enumerate((1.3, 2.3, 3.4, 4.3, 5.4, 6.2)): n = 72; ps.append(lathe("vr", [(r0, .09), (r1, .09), (r1 + .04, .05), (r1, 0)], D(F_[i]), n)); ps.append(torus("vk", (0, 0, .09), r1, .05, D("creme_strick"), n, 6)); r0 = r1
    fertig("bettvorleger", ps, False, (), .6, 8, 0.)
if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
