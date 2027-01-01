"""Was zum Konzert gehoert: Steeldrum auf ihrem Gestell, Schaltpult fuer die Pumpen.  blender -b --python aqua_band.py -- steeldrum pult"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aqua_stoff import *
import bmesh
from aqua_burg import stueck, BU, schneide
from zirkus import schrift
from cyber_figuren import rb
from traum_teile import fein
WE = lambda: A_("weiss"); SW = lambda: A_("schwarz")
def steeldrum():
    """Aus einem alten Oelfass: eingesenktes Spielfeld mit Beulen, jede Beule ein Ton. Hoehe passt zu den Krakenkindern"""
    ps = []; R = .44; zo = .46; BL = A_("blau"); GE = A_("gelb"); RO = A_("rot"); SI = A_("silber")
    ps += [lathe("fa", [(R - .03, zo - .30), (R, zo - .30), (R, zo - .02), (R - .012, zo), (R - .03, zo - .012), (R - .03, zo - .30)], BL, 56), lathe("rg", [(R - .002, zo - .17), (R + .014, zo - .165), (R + .014, zo - .135), (R - .002, zo - .13)], GE, 56), torus("ru", (0, 0, zo - .30), R - .008, .016, RO, 56, 8), torus("ro", (0, 0, zo - .002), R - .012, .016, RO, 56, 8)]
    # Spielfeld: flache Schale, darin sieben Beulen aussen und drei innen
    be = [(.30 * C(a), .30 * S(a), .092) for a in np.arange(7) * math.tau / 7 + .2] + [(.12 * C(a), .12 * S(a), .062) for a in np.arange(3) * math.tau / 3 + .9]
    def ho(x, y): r = math.hypot(x, y); h = zo - .024 - .115 * (1 - (r / R) ** 2); d = min((math.hypot(x - bx, y - by) / br, br) for bx, by, br in be); return h + (.24 * d[1] * (1 - d[0] ** 2) if d[0] < 1 else -.006 * math.exp(-((d[0] - 1) / .12) ** 2))
    v = [(0, 0, ho(0, 0))]; n, m = 84, 30; v += [((R - .028) * j / m * C(a), (R - .028) * j / m * S(a), ho((R - .028) * j / m * C(a), (R - .028) * j / m * S(a))) for j in range(1, m + 1) for a in np.linspace(0, math.tau, n, endpoint=False)]
    fc = [(0, 1 + i, 1 + (i + 1) % n) for i in range(n)] + [(1 + (j - 1) * n + i, 1 + j * n + i, 1 + j * n + (i + 1) % n, 1 + (j - 1) * n + (i + 1) % n) for j in range(1, m) for i in range(n)]; ps += [obj("sf", v, fc, SI, True)]
    for a in (PI / 2, PI / 2 + math.tau / 3, PI / 2 - math.tau / 3):                                                                  # Gestell: drei Beine, Haken am Rand
        c_, s_ = C(a), S(a); P, q = fein([((R + .03) * c_, (R + .03) * s_, zo - .10), ((R + .035) * c_, (R + .035) * s_, zo - .25), ((R + .06) * c_, (R + .06) * s_, .10), ((R + .13) * c_, (R + .13) * s_, .025)], [.014] * 4, 5); ps += [tube("be", P, q, SI, 10), sphere("fu", ((R + .135) * c_, (R + .135) * s_, .026), (.034, .034, .026), A_("schwarz"), 14, 9), M(box("ha", (0, 0, 0), (.05, .026, .05), SI, .006), T((R + .018) * c_, (R + .018) * s_, zo - .115) @ Rz(a))]
    ps += [torus("st", (0, 0, .16), R + .044, .010, SI, 48, 7)]
    fertig("steeldrum", ps, False, [], .6, 24, 0.)
def pult():
    """Schaltpult fuer die Pumpen, steht in der Filterhalle: schraege Platte, zwei Zeiger, ein grosser Hebel (eigenes Teil)"""
    ps = []; GR = A_("gruen"); G2 = A_("braun"); CR = A_("creme"); SI = A_("silber")
    u = [(-.42, 0), (.36, 0), (.36, 1.16), (.10, 1.22), (-.42, .80)]; B = 1.9                                                  # Querschnitt (y, z), vorn ist -y
    k = obj("ko", [(x, y, z + .10) for x in (-B / 2, B / 2) for y, z in u], [tuple(range(5))[::-1], tuple(range(5, 10))] + [(i, (i + 1) % 5, 5 + (i + 1) % 5, 5 + i) for i in range(5)], GR, False); bm = bmesh.new(); bm.from_mesh(k.data); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(k.data); bm.free(); mod(k, "BEVEL", width=.035, segments=4); ps += [k]
    ps += [rb((0, 0, 0), (B + .10, .92, .12), A_("schwarz"), .025)]
    nei = math.atan2(.42, .52); P = T(0, -.16, 1.11) @ Rx(nei)                                                           # auf der Schraege: x, y nach hinten, z heraus
    ps += [M(rb((0, 0, 0), (B - .18, .56, .018), CR, .008), P)]; ps += [M(sphere("ni", (sx * (B / 2 - .14), sy * .24, .022), (.020, .020, .010), ME(), 12, 7), P) for sx in (-1, 1) for sy in (-1, 1)]
    for x, t in ((-.60, .9), (-.18, -.6)):                                                                               # zwei Druckanzeigen mit Zeiger
        ps += [M(lathe("zi", [(0, .0), (.165, .0), (.165, .045), (.150, .058), (.140, .040), (0, .040)], ME(), 40), P @ T(x, .02, .016)), M(lathe("zb", [(0, .0), (.139, .0), (.139, .002), (0, .002)], WE(), 36), P @ T(x, .02, .0575))]
        ps += [M(rb((0, 0, 0), (.010, .024, .004), A_("rot") if i > 7 else A_("schwarz"), 0), P @ T(x, .02, .060) @ Rz(2.2 - i * .44) @ T(0, .116, 0)) for i in range(11)]; ps += [M(rb((0, .045, 0), (.014, .105, .005), A_("rot"), .002), P @ T(x, .02, .066) @ Rz(t)), M(sphere("zn", (0, 0, 0), (.018, .018, .010), SW(), 14, 8), P @ T(x, .02, .066))]
    ps += [M(rb((0, 0, 0), (.34, .50, .030), A_("schwarz"), .010), P @ T(.52, 0, .014)), M(rb((0, 0, 0), (.060, .40, .006), A_("grau"), .002), P @ T(.52, 0, .043))]
    for t, y, m in (("AN", .205, "gruen"), ("AUS", -.205, "rot")): ps += [M(rb((0, 0, 0), (.13, .070, .010), A_(m), .006), P @ T(.52 + .105, y, .043)), M(schrift(t, .17, WE(), .006, 0, "Bungee"), P @ T(.52 + .105, y, .058) @ Rx(-PI / 2))]
    ps += [M(rb((0, 0, 0), (1.0, .03, .22), CR, .010), T(0, -.43, .50) ), M(schrift("PUMPEN", .52, A_("blau"), .012, 0, "Bungee"), T(0, -.452, .612))]
    for x in (-.55, 0, .55): ps += [tube("lr", [(x, .40, .30), (x, .52, .30), (x, .56, .36), (x, .56, 1.0), (x, .50, 1.08), (x, .30, 1.10)], .045, ME(), 14)]
    fertig("pumpenpult", ps, False, [box("pult-colonly", (0, 0, .62), (1.95, .95, 1.24), GR, 0)], 1., 18, 0.)
    hb = [tube("hb", [(0, 0, 0), (0, 0, .40)], .024, SI, 14), sphere("hk", (0, 0, .46), (.070, .070, .070), A_("rot"), 26, 18), M(lathe("hl", [(0, -.06), (.055, -.06), (.055, .06), (0, .06)], ME(), 24), Ry(PI / 2))]; fertig("pumpenhebel", hb, False, [], .4, 16, None)
haupt(globals())
