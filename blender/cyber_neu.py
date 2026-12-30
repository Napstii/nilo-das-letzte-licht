"""Version 1.2: Kondensator mit eigenem Kolben, Teslaspule, Laserdach, Paketluke, Anlegesteg, Tunneltor, Scheinwerfer.  blender -b --python cyber_neu.py -- <gruppe...>"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cyber_req3 import *
def teile(name, **netze):
    """Mehrere bewegliche Netze in einer Datei. Wert = Liste von Teilen, bei "neon_..." ohne Abnutzung"""
    o = []
    for n, ps in netze.items(): q = join([p for r in ps for p in (r if isinstance(r, list) else [r])], n); o.append(q)
    for q in o: bake_ao(q, [], dist=.6, rays=20); wear(q)
    export(name, o); [bpy.data.objects.remove(q) for q in o]
def schraube(x, y, z, r=.05, m="alu"): return lathe("sb", [(0, 0), (r, 0), (r, r * .5), (r * .7, r * .8), (0, r * .8)], Y(m), 6, (x, y, z))
def kreis(n, r, z, f, a0=0.): return [f(C(a0 + math.tau * i / n) * r, S(a0 + math.tau * i / n) * r, z) for i in range(n)]
def warnband(x0, x1, y0, y1, z, n, achse="x"):
    """Schraege gelb-schwarze Streifen auf einer waagrechten Flaeche, buendig 1 cm darueber"""
    ps = [q_(((x0 + x1) / 2, (y0 + y1) / 2, z), (x1 - x0, y1 - y0, .012), Y("schwarz"), 0)]; l = (x1 - x0) / n
    for i in range(n): a = x0 + i * l; ps.append(obj("wb", [(a, y0, z + .016), (a + l * .5, y0, z + .016), (min(x1, a + l * .9), y1, z + .016), (a + l * .4, y1, z + .016)], [[0, 1, 2, 3]], Y("gelb"), False))
    return ps
# ---------------------------------------------------------------- Kondensator: niedrige Wanne, darin ein dicker Kolben (Ursprung von beiden am Boden)
def abschuss():
    r = 1.42; blitz = [(.12, .62), (-.42, -.05), (-.02, -.05), (-.12, -.62), (.42, .08), (.03, .08)]
    hu = [lathe("f", [(0, 0), (r + .22, 0), (r + .22, .10), (r + .14, .18), (r + .02, .22), (r, .34), (r, .84), (r + .05, .92), (r + .05, 1.0), (r - .02, 1.03), (r - .085, 1.0), (r - .085, .40), (0, .40)], Y("violett"), 48)]
    hu += [torus("t", (0, 0, z), r + .005, .036, NE("gelb"), 48, 8) for z in (.45, .59, .73)] + kreis(8, r + .13, .165, lambda x, y, z: schraube(x, y, z, .055), PI / 8)
    for s in (0, PI): hu += [M(q, Rz(s)) for q in (q_((0, -r - .20, .12), (.62, .34, .46), Y("schwarz"), .05), q_((-.15, -r - .37, .22), (.12, .04, .24), LED(), .01), q_((.13, -r - .37, .24), (.22, .03, .05), Y("alu"), .01), q_((.13, -r - .37, .34), (.22, .03, .05), Y("alu"), .01), tube("ka", [(.32, -r - .2, .3), (.62, -r - .24, .2), (.9, -r + .05, .1)], .05, Y("rot"), 8), tube("kb", [(-.32, -r - .2, .3), (-.62, -r - .24, .2), (-.9, -r + .05, .1)], .05, Y("tuerkis"), 8))]
    ko = [lathe("k", [(0, .62), (1.27, .62), (1.27, 1.36), (1.31, 1.40), (1.31, 1.50), (1.25, 1.58), (1.12, 1.60), (1.10, 1.575), (.98, 1.575), (.96, 1.60), (0, 1.60)], Y("alu"), 48)] + [torus("d", (0, 0, z), 1.275, .028, GUM(), 48, 6) for z in (1.02, 1.12, 1.22)]
    ko += [flach(blitz, 1.60, .014, NE("gelb"))] + [M(q_((0, 0, 1.575), (.10, .16, .02), GUM(), .006), Rz(a) @ T(0, 1.04, 0)) for a in np.linspace(0, math.tau, 24, False)]
    teile("abschuss", huelle=hu, kolben=ko)
# ---------------------------------------------------------------- Teslaspule: Mast des Kabeltanzes, oben Kugel mit spitzer Haube
def kabelmast():
    ps = [lathe("m", [(0, 0), (1.05, 0), (1.05, .12), (.95, .24), (.80, .30), (.66, .55), (.60, .62), (.60, 4.35), (.70, 4.42), (.88, 4.46), (.88, 4.60), (0, 4.60)], Y("orange"), 40)]
    wi = []; n = 34
    for i in range(n * 14 + 1): a = math.tau * i / 14; wi.append((C(a) * .635, S(a) * .635, .95 + 3.1 * i / (n * 14)))
    ps += [tube("wi", wi, .040, Y("kupfer"), 6)] + [torus("i", (0, 0, z), .66, .07, Y("weiss"), 36, 10) for z in (.86, 4.14)] + kreis(8, .92, .255, lambda x, y, z: schraube(x, y, z, .06))
    ps += [torus("tor", (0, 0, 4.95), .98, .34, Y("alu"), 48, 18), lathe("hb", [(0, 4.6), (.62, 4.6), (.62, 4.95), (.95, 5.0), (.72, 5.36), (.44, 5.9), (.26, 6.6), (.13, 7.4), (.05, 8.2), (0, 8.36)], Y("alu"), 36)] + [torus("r", (0, 0, z), q, .035, NE("tuerkis"), 32, 6) for z, q in ((5.62, .60), (6.15, .395), (6.8, .245))]
    ps += [M(q, Rz(a)) for a in (0, math.tau / 3, 2 * math.tau / 3) for q in (q_((0, -.86, .28), (.34, .30, .55), Y("schwarz"), .04), M(schrift("!", .42, Y("gelb"), .012, font="BowlbyOneSC"), T(0, -1.02, .56)), tube("k", [(.17, -.88, .5), (.42, -.92, .35), (.55, -1.02, .06)], .05, Y("schwarz"), 8))]
    ein("kabelmast", ps, False, ground=0.)
# ---------------------------------------------------------------- Dach ueber dem Lasergang, 3,92 m tief; liegt mit der Unterseite bei z = 0 auf den Regalen
def laser():
    b, l = 9.7, 3.92; ps = [q_((0, 0, 0), (b, l, .34), Y("tief"), .03)]
    ps += [q_((0, y, -.26), (6.0, .22, .30), Y("dunkel"), .04) for y in (-1.3, 1.3)] + [q_((s * (b / 2 - .12), 0, .30), (.24, l - .02, .22), Y("dunkel"), .04) for s in (-1, 1)]
    ps += [q_((s * 1.9, 0, -.10), (.62, l - .1, .10), Y("schwarz"), .03) for s in (-1, 1)] + [neon([(s * 1.9, -l / 2 + .25, -.13), (s * 1.9, l / 2 - .25, -.13)], "rot", .045, 8) for s in (-1, 1)]
    for i, c in enumerate(("rot", "gelb", "tuerkis", "schwarz")): ps.append(tube("k", [(-.42 + .28 * i, y, -.06 - .05 * abs(math.sin(y * 1.2 + i))) for y in np.linspace(-l / 2, l / 2, 9)], .07, Y(c), 8))
    ps += [q_((0, y, -.16), (1.3, .10, .06), Y("alu"), .02) for y in (-.7, .7)] + luefter((-2.4, 0, .33), 1.0, 7, "tuerkis") + [q_((2.3, 0, .33), (2.0, 2.6, .50), Y("grau"), .06)] + [q_((2.3, -1.0 + .28 * k, .82), (1.6, .12, .04), Y("schwarz"), 0) for k in range(8)] + [schraube(sx * 4.4, sy * 1.7, .345, .06) for sx in (-1, 1) for sy in (-1, 1)]
    ein("laserdach", ps, True, ground=None)
    # Sturz ueber jedem Tor: fuellt die Oeffnung zwischen Strahlen und Dach
    ps = [q_((0, 0, 0), (6.5, .62, 2.80), Y("schwarz"), .05), q_((0, 0, -.02), (6.56, .74, .20), Y("gelb"), .04)]
    for s in (-1, 1): e = [q_((x, -.33, .42), (1.3, .05, 1.9), Y("tief"), .03) for x in (-2.3, 2.3)] + [q_((x - .44 + .22 * k, -.365, .62 + .3 * j), (.10, .02, .10), LED(), 0) for x in (-2.3, 2.3) for k in range(5) for j in range(5)] + [M(schrift(t, .40, NE("rot"), .02, font="Wallpoet"), T(0, -.34, z)) for t, z in (("KEIN", 1.72), ("DURCHGANG", 1.16))]; ps += [M(q, Rz(0 if s < 0 else PI)) for q in e]
    ein("lasersturz", ps, False, ground=None)
# ---------------------------------------------------------------- Paketluke: Oeffnung im Container mit Gummistreifen; Ursprung unten in der Mitte, schaut nach -y (im Spiel +z)
def luke():
    ps = [q_((s * 1.95, 0, -.3), (.42, .55, 2.75), Y("orange"), .06) for s in (-1, 1)] + [q_((0, 0, 1.98), (4.32, .55, .56), Y("orange"), .06), q_((0, .05, -.42), (4.0, .5, .34), Y("dunkel"), .05), q_((0, .32, -.1), (3.6, .06, 2.1), Y("schwarz"), 0)]
    ps += [q_((0, -.29, 2.12), (2.5, .05, .30), Y("schwarz"), .02), M(schrift("AUSGABE", .30, NE("gelb"), .012, font="Wallpoet"), T(0, -.32, 2.27))]
    ps += [M(schraube(0, 0, 0, .06), T(s * 1.95, -.27, z) @ Rx(PI / 2)) for s in (-1, 1) for z in (.0, 1.0, 1.8)] + [lathe("bl", [(0, 0), (.16, 0), (.16, .05), (.12, .22), (0, .28)], NE("orange"), 16, (s * 1.95, 0, 2.54)) for s in (-1, 1)]
    st = []
    for i in range(9):
        x = -1.52 + .38 * i; st.append(obj("gs", [(x + u, -.05 - .10 * math.sin(k * .9) * k / 5 - .015 * (i % 2), 1.96 - .345 * k) for k in range(6) for u in (-.175, .175)], [[2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2][::-1] for k in range(5)], GUM(), True)); mod(st[-1], "SOLIDIFY", thickness=.03)
    teile("paketluke", rahmen_=ps, streifen=st)
# ---------------------------------------------------------------- Anlegesteg fuer das Pixelfloss; Oberkante z = 0, Anlegeseite -y (im Spiel +z)
def steg():
    ps = [q_((-1.95 + 1.3 * i, -1.95 + 1.3 * j, -.62), (1.27, 1.27, .62), Y(("dunkel", "grau")[(i + j) % 2]), .05) for i in range(4) for j in range(4)] + [q_((0, 0, -1.2), (4.6, 4.6, .7), Y("schwarz"), .10), rahmen(2.62, 2.62, -.40, "gelb", .05)]
    ps += warnband(-2.55, 2.55, -2.5, -2.05, .0, 10) + [q_((s * 2.25, -1.6, 0), (.34, .34, .16), Y("schwarz"), .04) for s in (-1, 1)] + [M(lathe("po", [(0, 0), (.20, 0), (.20, .30), (.30, .38), (.30, .50), (.22, .56), (0, .56)], Y("gelb"), 20), T(s * 2.25, -1.6, .15)) for s in (-1, 1)]
    ps += [streben([(s * 2.25, 2.2, 0), (s * 2.25, 2.2, 3.0)], .09, Y("alu"), 10) for s in (-1, 1)] + [q_((0, 2.2, 2.35), (4.9, .22, .95), Y("tief"), .05), M(schrift("ANLEGER", .66, NE("tuerkis"), .02, font="Audiowide"), T(0, 2.07, 2.82))]
    # Kontakte an der Stirnseite: leuchten auf, sobald das Floss dort anliegt
    ko = [q for s in (-1, 1) for q in (q_((s * 1.3, -2.66, -.52), (.95, .10, .34), NE("gruen"), .03),)] + [neon([(-1.9, 2.05, 2.42), (1.9, 2.05, 2.42)], "gruen", .035)]
    fe = [q_((s * 1.3, -2.62, -.62), (1.2, .14, .56), Y("alu"), .04) for s in (-1, 1)]; teile("anlegesteg", steg=ps + fe, kontakt=ko)
# ---------------------------------------------------------------- Tunneltor: Rollladen, der nur fuer den Zug hochfaehrt. Oeffnung 4,5 x 6,8, Unterkante Panzer z = -.6; Dicke entlang x
def tor():
    ps = [q_((0, s * 2.55, -.6), (.9, .55, 7.9), Y("dunkel"), .06) for s in (-1, 1)] + [q_((0, 0, 6.35), (1.3, 5.9, 1.15), Y("schwarz"), .10), q_((0, 0, -.62), (.9, 4.7, .10), Y("dunkel"), .02)]
    ps += [neon([(sx * .47, s * 2.30, -.4), (sx * .47, s * 2.30, 6.3)], "orange", .04) for s in (-1, 1) for sx in (-1, 1)] + [M(schrift("NUR FÜR ZÜGE", .52, NE("orange"), .015, font="Wallpoet"), Rz(PI / 2 * sx) @ T(0, -.66, 6.92)) for sx in (-1, 1)]
    n = 17; h = 6.85 / n; la = {}                                       # jede Lamelle ist ein eigenes Netz, Ursprung an ihrer Unterkante
    for i in range(n): la["l%d" % i] = [q_((0, 0, 0), (.20, 4.62, h - .015), Y("gelb" if i % 4 < 2 else "schwarz") if i < 8 else Y("hell"), .05), q_((0, 0, h * .32), (.25, 4.60, h * .30), Y("gelb" if i % 4 < 2 else "schwarz") if i < 8 else Y("hell"), .04)] + ([q_((0, 0, -.06), (.30, 4.6, .14), GUM(), .04)] if i == 0 else []) + ([q_((sx * .16, 0, .12), (.08, .9, .12), Y("alu"), .03) for sx in (-1, 1)] if i == 3 else [])
    teile("rolltor", rahmen_=ps, **la)
# ---------------------------------------------------------------- Suchscheinwerfer: Dreibock, Gabel (dreht), Kopf (kippt). Drehpunkt des Kopfes bei z = 3.0
def scheinwerfer():
    so = [lathe("d", [(0, 0), (1.12, 0), (1.12, .16), (1.0, .26), (.62, .32), (.50, .44), (.44, 1.30), (.56, 1.40), (.62, 1.44), (.62, 1.56), (0, 1.56)], Y("dunkel"), 40)] + kreis(8, .86, .275, lambda x, y, z: schraube(x, y, z, .07)) + [torus("ri", (0, 0, 1.50), .625, .03, NE("tuerkis"), 40, 6)]
    so += [q_((0, -.52, .52), (.52, .26, .62), Y("gelb"), .05), q_((0, -.66, .66), (.34, .03, .30), Y("schwarz"), .02), q_((-.08, -.68, .78), (.08, .02, .08), LED(), 0), q_((.08, -.68, .78), (.08, .02, .08), LED(), 0), tube("ka", [(.26, -.52, .7), (.72, -.62, .5), (.95, -.70, .30), (1.25, -.9, .05), (1.7, -.9, .04)], .06, Y("schwarz"), 9)]
    ein("scheinwerfer", so, True)
    ga = [lathe("t", [(0, -1.42), (.56, -1.42), (.56, -1.30), (.30, -1.22), (0, -1.20)], Y("alu"), 32)] + [q_((0, 0, -1.28), (2.06, .46, .20), Y("gelb"), .06)] + [q_((s * .98, 0, -1.24), (.16, .46, 1.42), Y("gelb"), .06) for s in (-1, 1)] + [M(q, T(s * .98, 0, 0) @ Ry(s * PI / 2)) for s in (-1, 1) for q in (lathe("la", [(0, -.14), (.27, -.14), (.27, .10), (.20, .14), (.20, .26), (.12, .30), (0, .30)], Y("schwarz"), 24), *kreis(5, .235, .10, lambda x, y, z: schraube(x, y, z, .025)))]
    ein("scheinwerfer_gabel", ga, False, ground=None)
    # Kopf entlang +z gebaut, danach nach vorn gekippt
    k = [lathe("ge", [(0, -.78), (.34, -.76), (.56, -.66), (.70, -.46), (.74, -.30), (.74, .56), (.80, .62), (.84, .66), (.84, .80), (.78, .82), (.735, .80), (.70, .66), (.62, .40), (.40, .10), (0, .0)], Y("weiss"), 48)]
    k += [lathe("ri%d" % i, [(.72, 0), (.80, 0), (.80, .035), (.72, .035)], Y("dunkel"), 40, (0, 0, -.24 + .085 * i)) for i in range(6)] + [torus("zi", (0, 0, .36), .745, .03, Y("orange"), 44, 8), torus("dr", (0, 0, .74), .85, .025, Y("alu"), 44, 6)]
    k += [lathe("li", [(0, .74), (.18, .735), (.20, .715), (.36, .705), (.38, .685), (.54, .67), (.56, .65), (.73, .64)], NE("weiss"), 44), lathe("bi", [(0, -.79), (.13, -.79), (.13, -.90), (.09, -.94), (0, -.94)], Y("rot"), 20), tube("gr", [(-.34, 0, -.70), (-.34, 0, -1.02), (.34, 0, -1.02), (.34, 0, -.70)], .035, Y("schwarz"), 8)]
    k += [streben([(C(a) * .76, S(a) * .76, .78), (0, 0, .86)], .016, Y("alu"), 6) for a in np.linspace(0, math.tau, 6, False)] + [lathe("nb", [(0, .85), (.07, .85), (.07, .89), (0, .90)], Y("alu"), 16)]
    for s in (0, PI): k.append(M(obj("kl", [(x, .80 + .42 * v, .80 + .46 * v) for v in (0, 1) for x in (-.62 - .12 * v, .62 + .12 * v)], [[0, 1, 3, 2]], Y("schwarz"), False), Rz(s))); mod(k[-1], "SOLIDIFY", thickness=.03)
    ein("scheinwerfer_kopf", [M(q, Rx(PI / 2)) for q in k], False, ground=None)
if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
