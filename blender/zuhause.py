"""Miras Inseln, spaeter dazugekommen: die Wand aus Buechern und der Kran mit dem Eimer."""
import os, sys, random, time; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
import bpy
T0 = time.time(); S, C, PI = math.sin, math.cos, math.pi
FONT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "fonts", "Londrina.ttf")
CO = {"e_rot": (.45, .07, .05), "e_blau": (.06, .15, .30), "e_gruen": (.09, .24, .15), "e_ocker": (.68, .40, .08), "e_wein": (.26, .05, .11), "e_creme": (.74, .64, .46), "e_petrol": (.04, .25, .27)}
def M(n): return mat(n, CO.get(n, (.8, .7, .5)), 0, .5)
def schrift(t, hoehe, breite, m, font="Londrina"):
    """Praegeschrift, liest sich entlang x, liegt in der xz-Ebene und schaut nach -y"""
    cu = bpy.data.curves.new("t", "FONT"); cu.body = t; cu.font = bpy.data.fonts.load(FONT.replace("Londrina", font), check_existing=True); cu.align_x = "CENTER"; cu.align_y = "CENTER"; cu.size = 1.; cu.extrude = .012; cu.resolution_u = 1
    o = bpy.data.objects.new("t", cu); bpy.context.collection.objects.link(o); bpy.context.view_layer.update(); k = min(breite / max(o.dimensions.x, .01), hoehe / .72); me = bpy.data.meshes.new_from_object(o); bpy.data.objects.remove(o)
    n = bpy.data.objects.new("t", me); bpy.context.collection.objects.link(n); me.materials.clear(); me.materials.append(m)
    for v in me.vertices: x, y, z = v.co; v.co = (x * k, -z, y * k)
    uv = me.uv_layers.new(name="UVMap") if not me.uv_layers else me.uv_layers[0]
    for l in me.loops: uv.data[l.index].uv = (me.vertices[l.vertex_index].co.x, me.vertices[l.vertex_index].co.z)
    return n
def buch(d, h, t, farbe, titel, seed, zier="m_gold"):
    """Stehendes Buch: Ruecken nach -y, Dicke d (x), Hoehe h (z), Tiefe t (y). Unterkante z=0, Mitte bei x=0,y=0"""
    r = random.Random(seed); m = M(farbe); ps = []; f = t / 2
    for sx in (-1, 1): ps.append(box("deckel", (sx * (d / 2 - .035), .03, h / 2), (.07, t - .06, h), m, .025, 2))
    n = 9; v = []; fl = []                                                   # gewoelbter Ruecken mit Buenden
    zs = [0, .05] + [q for b in (.16, .30, .72, .86) for q in (h * b - .06, h * b - .035, h * b + .035, h * b + .06)] + [h - .05, h]
    for z in zs:
        wulst = .035 if any(abs(z - h * b) < .04 for b in (.16, .30, .72, .86)) else 0
        for i in range(n): a = PI * i / (n - 1); v.append((-C(a) * d / 2, -f + .06 - S(a) * (.10 + wulst + d * .07), z))
    for k in range(len(zs) - 1): fl += [[k * n + i, k * n + i + 1, (k + 1) * n + i + 1, (k + 1) * n + i] for i in range(n - 1)]
    fl.append(list(range(n))[::-1]); fl.append([(len(zs) - 1) * n + i for i in range(n)]); ps.append(obj("ruecken", v, fl, m))
    ps.append(box("seiten", (0, .02, h / 2), (d - .12, t - .16, h - .14), M("t_paper"), .01, 1))
    for z in (h * .16 + .10, h * .30 - .10, h * .72 + .10, h * .86 - .10): ps.append(box("linie", (0, -f + .06 - .105 - d * .07, z), (d * .34, .015, .022), M(zier), .004, 1))
    if titel: s = schrift(titel, min(d * .62, .8), h * .36, M(zier), ("Rye", "CourierPrime", "Londrina", "Lobster", "Sancreek", "BowlbyOneSC")[(seed * 5 + len(titel)) % 6]); s.rotation_euler = (0, -PI / 2, 0); s.location = (0, -f + .06 - .112 - d * .07, h * .51); apply(s); ps.append(s)
    o = join(ps, "buch"); [setattr(p, "use_smooth", True) for p in o.data.polygons]; return o
def dreh(o, loc, rot=(0, 0, 0)): o.location = loc; o.rotation_euler = rot; apply(o); return o
TITEL = ["STERNE, BAND 2", "WETTER", "KNOTEN", "SCHIFFE", "UHREN UND ANDERES", "MEERE", "MOTTEN", "LAMPEN", "KOCHEN FÜR ZWEI", "FEDERN", "FAHRPLÄNE", "SCHRAUBEN A–K", "SCHRAUBEN L–Z", "INSELN", "MONDE", "LEIM", "WIND"]
def buecher():
    """Wand quer zu z (Godot), 21 m breit, in der Mitte ein Durchschlupf von 2,4 x 0,92 m"""
    r = random.Random(4); fs = list(CO); ps = []; k = 0
    for sx in (-1, 1):
        x = 1.62
        while x < 10.2:
            d = r.uniform(.95, 1.55); h = r.uniform(5.7, 6.7); nei = 0
            if k in (6, 13): d = 1.0; nei = sx * -.13; x += .42                      # eins lehnt am Nachbarn
            b = buch(d, h, r.uniform(1.75, 2.05), fs[(k * 3 + (sx > 0)) % len(fs)], TITEL[k % len(TITEL)], k, "t_paper" if fs[(k * 3 + (sx > 0)) % len(fs)] == "e_ocker" else "m_gold"); dreh(b, (sx * (x + d / 2), r.uniform(-.10, .10), -.55), (0, nei, r.uniform(-.02, .02))); ps.append(b); x += d + .03 + (.30 if nei else 0); k += 1
    # Mitte: Stapel liegt auf zwei Kloetzen
    for sx in (-1, 1): ps.append(box("klotz", (sx * 1.38, 0, .19), (.40, 1.7, 1.50), M("t_red" if sx < 0 else "t_blue"), .05, 3))
    ps.append(box("schwelle", (0, 0, -.12), (2.5, 2.3, .28), M("e_creme"), .04, 2)); z = .94
    for i in range(6):
        d = [.86, .92, .74, .98, .80, .70][i]; b = buch(d, 3.05 + r.uniform(-.12, .12), 1.9, fs[(i * 2 + 1) % len(fs)], ["LEUCHTFEUER", "NOCH MEHR KNOTEN", "SAGEN", "STERNE, BAND 1", "GEZEITEN", "FLICKEN"][i], 40 + i); dreh(b, (-1.52 + r.uniform(-.06, .06), 0, z + d / 2), (0, PI / 2, r.uniform(-.06, .06) if i else 0.)); ps.append(b); z += d + .01
    o = join(ps, "buecher"); print("VERTS", len(o.data.vertices), time.time() - T0, flush=True); bake_ao(o, rays=10, ground=0., dist=.8); wear(o); o.name = "buecher"; export("buecher", [o])
def kran():
    """Galgen mit Seilwinde am Inselrand. Arm zeigt nach -y (Godot +z), Haken bei y=-3.4, z=4.9"""
    w = M("m_wood"); e = M("m_iron"); ps = [box("fuss", (0, 0, .10), (1.5, 1.9, .24), w, .04, 2), box("mast", (0, .25, 2.7), (.34, .34, 5.2), w, .04, 2), box("arm", (0, -1.55, 5.1), (.28, 4.4, .30), w, .04, 2)]
    st = box("strebe", (0, 0, 0), (.20, 2.6, .20), w, .03, 2); dreh(st, (0, -.72, 4.1), (.88, 0, 0)); ps.append(st)
    for sx in (-1, 1): q = box("stuetze", (0, 0, 0), (.16, .16, 1.7), w, .03, 2); dreh(q, (sx * .42, .25, .85), (0, sx * -.42, 0)); ps.append(q)
    ps.append(lathe("trommel", [(0, -.36), (.30, -.36), (.30, -.31), (.17, -.30), (.17, .30), (.30, .31), (.30, .36), (0, .36)], w, 24)); dreh(ps[-1], (0, -.13, 1.45), (0, PI / 2, 0))
    ps.append(tube("wickel", [(-.26 + .52 * i / 90, -.13 + C(i * .7) * .20, 1.45 + S(i * .7) * .20) for i in range(91)], .028, M("t_thread"), 6)); ps.append(tube("kurbel", [(.36, -.13, 1.45), (.50, -.13, 1.45), (.50, -.13, 1.08), (.76, -.13, 1.08)], .035, e, 8)); ps.append(sphere("knauf", (.78, -.13, 1.08), .07, M("t_red"), 14, 10))
    for y, z in ((-3.4, 5.02), (.05, 5.42)): q = lathe("rolle", [(0, -.05), (.21, -.05), (.17, 0), (.21, .05), (0, .05)], e, 24); dreh(q, (0, y, z - .10 if y < -1 else z), (0, PI / 2, 0)); ps.append(q)
    ps.append(tube("seil", [(0, -.13 + .20, 1.50), (0, .24, 5.44), (0, .05, 5.63), (0, -3.3, 5.12)], .026, M("t_thread"), 6))
    o = join(ps, "kran"); bake_ao(o, ground=0., dist=.8); wear(o); o.name = "kran-col"; export("kran", [o])
def eimer():
    b = M("e_blau"); e = M("m_iron"); ps = [lathe("eimer", [(0, .03), (.86, .03), (.90, .0), (.94, .05), (1.14, 1.02), (1.19, 1.05), (1.19, 1.10), (1.12, 1.10), (1.09, 1.04), (.90, .12), (0, .10)], b, 40), torus("r1", (0, 0, .34), 1.01, .025, e, 40, 8), torus("r2", (0, 0, .80), 1.105, .025, e, 40, 8)]
    ps.append(tube("buegel", [(1.18 * C(a), 0, .98 + 1.25 * S(a)) for a in [PI * i / 24 for i in range(25)]], .035, e, 8)); ps.append(tube("seil", [(0, 0, 2.22), (0, 0, 4.6)], .026, M("t_thread"), 6))
    for sx in (-1, 1): ps.append(sphere("oese", (sx * 1.16, 0, 1.0), .09, e, 14, 10))
    o = join(ps, "eimer"); bake_ao(o, ground=0., dist=.8); wear(o); o.name = "eimer"; export("eimer", [o])
def druckknopf():
    """Blechdose mit grossem rotem Knopf; der Knopf (sw) wird im Spiel eingedrueckt"""
    k = lathe("sw", [(0, .20), (.80, .20), (.82, .30), (.80, .40), (.72, .47), (.50, .52), (0, .54)], M("t_red"), 40); bake_ao(k, dist=.4); wear(k); k.name = "sw"
    b = [lathe("dose", [(0, 0), (1.04, 0), (1.10, .04), (1.10, .10), (1.05, .14), (1.05, .22), (1.08, .26), (1.05, .30), (.88, .31), (.86, .28), (.86, .16), (0, .14)], M("t_mustard"), 44)] + [sphere("niete", (C(a) * .965, S(a) * .965, .305), .035, M("t_tin"), 10, 6) for a in [i * math.tau / 8 for i in range(8)]]
    o = join(b, "dose"); bake_ao(o, [k], ground=0., dist=.5); wear(o); o.name = "dose"; export("druckknopf", [o, k])
def kleiderschrank():
    """Miras Werkstattecke mit offenem Kleiderschrank, Garnrolle zum Draufstellen davor (Ursprung). Schaut nach -y"""
    r = random.Random(5); w = M("m_wood"); p = M("e_petrol"); c = M("e_creme"); g = M("m_brass"); W = 2.3; H = 3.0; Y0 = 1.15; Y1 = 1.95; ps = []
    x = -4.6
    while x < 6.6: b = r.uniform(.42, .58); ps.append(box("wand", (x + b / 2, 2.12 + r.uniform(0, .025), 2.0), (b - .02, .10, 4.4), M("e_wein"), .018, 2)); x += b
    ps += [box("leiste", (1, 2.03, .16), (11.4, .10, .32), c, .03, 3), box("latte", (1, 2.02, 2.42), (11.4, .09, .14), w, .025, 2)]
    for i in range(11): ps.append(box("diele", (1, -2.6 + .46 * i, -.05), (11.4, .45, .10), w, .014, 2))
    for sx in (-1, 1): ps += [box("seite", (sx * W / 2, (Y0 + Y1) / 2, H / 2 + .1), (.10, Y1 - Y0, H), p, .025, 3), sphere("fuss", (sx * (W / 2 - .06), Y0 + .10, .08), (.11, .11, .09), g, 18, 10)]
    ps += [box("rueck", (0, Y1 - .03, H / 2 + .1), (W, .05, H), c, .01, 1), box("boden", (0, (Y0 + Y1) / 2, .20), (W, Y1 - Y0, .10), p, .02, 2), box("lade", (0, Y0 + .02, .43), (W - .14, .10, .36), p, .035, 3), box("ladeb", (0, (Y0 + Y1) / 2 + .03, .64), (W - .06, Y1 - Y0 - .06, .06), w, .015, 2)]
    ps += [box("fach", (0, (Y0 + Y1) / 2 + .03, 2.52), (W - .06, Y1 - Y0 - .06, .06), w, .015, 2), box("deckel", (0, (Y0 + Y1) / 2, H + .13), (W + .16, Y1 - Y0 + .10, .12), p, .03, 3), box("sims", (0, (Y0 + Y1) / 2 - .02, H + .24), (W + .34, Y1 - Y0 + .22, .12), p, .05, 4)]
    gb = []                                                                          # geschwungener Giebel mit Messingknopf
    for i in range(25): t = -1 + i / 12; gb.append((t * (W / 2 + .10), Y0 - .02, H + .30 + .42 * (1 - abs(t)) ** 1.4 * (1 + .35 * S(abs(t) * 7))))
    o = obj("giebel", [(a, b, H + .26) for a, b, z in gb] + gb, [(i, i + 1, 26 + i, 25 + i) for i in range(24)], p); mod(o, "SOLIDIFY", thickness=.09, offset=0.); ps += [o, sphere("knauf", (0, Y0 - .03, H + .80), .095, g, 20, 12)]
    ps += [sphere("griff", (sx * .55, Y0 - .06, .43), .05, g, 16, 10) for sx in (-1, 1)] + [tube("stange", [(-W / 2, 1.55, 2.30), (W / 2, 1.55, 2.30)], .032, g, 12)]
    for sx in (-1, 1):                                                               # offene Tueren, innen helles Papier
        a = sx * math.radians(118); D = W / 2; T = Matrix.Translation((sx * W / 2, Y0 - .03, 0)) @ Matrix.Rotation(a, 4, "Z") @ Matrix.Translation((-sx * D / 2, 0, 0))
        q = [box("tuer", (0, 0, 1.92), (D - .02, .07, 2.52), p, .02, 3), box("papier", (0, .040, 1.92), (D - .26, .02, 2.24), c, .008, 1), box("feld", (0, -.045, 1.92), (D - .30, .03, 2.18), p, .03, 3), sphere("tk", (-sx * (D / 2 - .10), -.075, 1.8), .045, g, 16, 10)]
        for o in q: o.data.transform(T); ps.append(o)
    for i, (x, f) in enumerate(((-.78, "t_mustard"), (-.42, "t_red"), (.30, "e_creme"), (.70, "t_blue"))):      # Buegel mit Stoffresten
        ps += [tube("haken", [(x, 1.55, 2.24)] + [(x, 1.55 + .045 * C(t), 2.32 + .045 * S(t)) for t in [-PI / 2 + PI * 1.4 * k / 10 for k in range(11)]], .010, M("m_iron"), 6), tube("buegel", [(x + .05 * t, 1.55 + .30 * t, 2.22 - .13 * abs(t) ** 1.5) for t in [-1 + k / 8 for k in range(17)]], .026, w, 8)]
        L = r.uniform(.75, 1.15); v = []; fl = []; n = 25; m = 12
        for a in range(n):
            t = -1 + 2 * a / (n - 1)
            for b in range(m): k = b / (m - 1); v.append((x + .05 * t + .035 * S(t * 9 + i * 2) * (.3 + k), 1.55 + .29 * t * (1 + .10 * k), 2.235 - .13 * abs(t) ** 1.5 - L * k - .02 * S(t * 7) * k))
        for a in range(n - 1):
            for b in range(m - 1): j = a * m + b; fl.append((j, j + 1, j + m + 1, j + m))
        o = obj("stoff", v, fl, M(f)); mod(o, "SOLIDIFY", thickness=.022, offset=0.); ps.append(o)
    for j, (x, f) in enumerate(((-.72, "e_rot"), (.62, "e_gruen"))): ps += [lathe("schachtel", [(0, 0), (.27, 0), (.28, .02), (.28, .26), (0, .26)], M(f), 36, (x, 1.58, 2.55)), lathe("dk", [(0, .35), (.29, .35), (.305, .33), (.305, .23), (.285, .23)], c, 36, (x, 1.58, 2.55)), torus("bd", (x, 1.58, 2.70), .284, .014, g, 36, 6)]
    # Hakenleiste rechts und links, Bord mit Kram
    for i in range(12):
        x = -4.2 + i * .82
        if abs(x) > 1.5: ps += [tube("zapfen", [(x, 1.98, 2.42), (x, 1.80, 2.46), (x, 1.76, 2.50)], [.03, .028, .040], g, 10)]
    ps += [tube("schnur", [(-2.56, 1.78, 2.45), (-2.52, 1.74, 1.9), (-2.60, 1.76, 1.45)], .012, M("t_thread"), 6), torus("reif", (-2.60, 1.80, 1.16), .28, .035, M("t_mustard"), 36, 10, Euler((PI / 2, 0, 0))), torus("reif2", (-3.38, 1.80, 2.08), .36, .03, M("e_rot"), 40, 10, Euler((PI / 2, 0, 0)))]
    ps += [lathe("spule", [(0, 0), (.50, 0), (.52, .03), (.52, .07), (.50, .10), (.36, .12), (.36, .30), (.50, .32), (.52, .35), (.52, .39), (.50, .42), (0, .42)], w, 48)] + [torus("garn", (0, 0, .135 + .021 * i), .362, .0135, M("t_red"), 44, 7) for i in range(8)]
    o = join(ps, "kleiderschrank"); bake_ao(o, dist=.9); wear(o); o.name = "kleiderschrank"; export("kleiderschrank", [o])
if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
