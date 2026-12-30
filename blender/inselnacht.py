"""Was Miras Inseln am Abend leuchten laesst.  blender -b --python inselnacht.py -- wegglas haengeglas leuchtpilz0 leuchtpilz1"""
import math, os, random, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fernrohr import *
S, C = math.sin, math.cos
def stoffe(): return mat("m_wood", (.5, .33, .2), 0, .6), mat("n_steel", (.55, .54, .52), 1., .4), mat("glas_klar", (.8, .9, 1.), 0, .05), mat("i_licht", (1., .62, .25), 0, .4, 3.), mat("n_brass", (.8, .52, .2), 1., .3), mat("p_wood", (.7, .46, .25), 0, .42)
def glas(z, seed=1, k=1.):
    """Einmachglas mit Schraubdeckel, darin eine zerknuellte Lichterkette"""
    ho, st, gl, li, br, hw = stoffe(); r = random.Random(seed); ps = []; q = lambda a: [(x * k, z + y * k) for x, y in a]
    ps.append(lathe("gl", q([(0, .004), (.082, .004), (.098, .018), (.100, .04), (.100, .175), (.092, .202), (.074, .216), (.074, .232)]), gl, 28)); ps.append(lathe("bd", q([(0, .0), (.080, .0), (.094, .010), (.097, .022), (0, .022)]), gl, 28))
    ps.append(lathe("dk", q([(0, .262), (.062, .262), (.079, .257), (.082, .250), (.082, .228), (.078, .224), (0, .224)]), st, 28))
    for i in range(26): a = math.tau * i / 26; ps.append(box("rf", (C(a) * .0825 * k, S(a) * .0825 * k, z + .239 * k), (.0055 * k, .008 * k, .022 * k), st, .002, 1, Euler((0, 0, a))))
    pts = []
    for i in range(15): a = i * 1.35 + r.random() * .5; rr = (.028 + .040 * r.random()) * k; pts.append((C(a) * rr, S(a) * rr, z + (.034 + .010 * i + .020 * r.random()) * k))
    ps.append(tube("dr", pts + [(0, 0, z + .235 * k)], .0028 * k, br, 6))
    for p in pts: ps.append(sphere("bi", (p[0], p[1], p[2] - .004), (.0125 * k, .0125 * k, .017 * k), li, 12, 8))
    return ps
def wegglas():
    """Pfosten aus einem alten Zaunpfahl, das Glas haengt an einem Drahthaken"""
    ho, st, gl, li, br, hw = stoffe(); ps = []
    ps.append(tube("pf", [(0, 0, -.25), (.006, .004, .35), (-.004, 0, .74), (0, .002, 1.02)], [.050, .046, .041, .038], ho, 9)); ps.append(lathe("kp", [(0, 1.065), (.030, 1.052), (.043, 1.020), (.040, 1.008), (0, 1.008)], ho, 9))
    for z in (.70, .735, .77): ps.append(torus("sl", (0, 0, z), .0445, .0048, hw, 22, 6))                               # Kordel um den Pfosten
    ps.append(tube("kn", [(.040, -.02, .74), (.066, -.045, .71), (.058, -.055, .66)], .0045, hw, 6)); ps.append(tube("k2", [(.040, -.02, .74), (.050, -.060, .725), (.042, -.070, .68)], .0045, hw, 6))
    ps.append(tube("ar", [(0, .02, .90), (0, -.045, .955), (0, -.11, .99), (0, -.19, .985), (0, -.225, .95), (0, -.215, .915), (0, -.192, .918)], .0095, st, 10)); ps.append(tube("st", [(0, -.02, .80), (0, -.07, .86), (0, -.12, .982)], .0075, st, 8))
    g = glas(.545, 3); b = [(-.080, 0, .782), (-.088, 0, .83), (-.050, 0, .890), (0, 0, .912), (.050, 0, .890), (.088, 0, .83), (.080, 0, .782)]; g.append(tube("bu", b, .0045, st, 8)); g.append(torus("bd", (0, 0, .783), .0835, .004, st, 26, 6))
    for o in g: o.data.transform(Matrix.Translation((0, -.2, 0)))
    ps += g; fertig_("wegglas", ps)
def haengeglas():
    """Glas an einer Kordel; Aufhaengung im Ursprung"""
    ho, st, gl, li, br, hw = stoffe(); g = glas(-.78, 8, 1.05); b = [(-.084, 0, -.53), (-.092, 0, -.48), (-.050, 0, -.415), (0, 0, -.392), (.050, 0, -.415), (.092, 0, -.48), (.084, 0, -.53)]; g.append(tube("bu", b, .0045, st, 8)); g.append(torus("bd", (0, 0, -.531), .087, .004, st, 26, 6))
    g += [tube("ko", [(0, 0, .02), (.004, .002, -.18), (0, 0, -.385)], .006, hw, 7), sphere("kn", (0, 0, -.375), (.013, .013, .017), hw, 10, 8)]; g += [tube("sf", [(0, 0, -.38), (s * .05, -.02, -.375), (s * .058, -.025, -.40), (.004 * s, 0, -.385)], .0045, hw, 6) for s in (-1, 1)]; fertig_("haengeglas", g)
def pilze(name, liste, seed):
    """Leuchtpilze aus Filz: Hut mit hellen Tupfen, Lamellen leuchten von unten, Stiel mit Naht"""
    r = random.Random(seed); hu, tu, la, sl, na = mat("i_pilzhut", (.05, .32, .36), 0, .8), mat("i_tupfen", (.55, 1., .92), 0, .5, 2.), mat("i_lamelle", (.30, .95, .85), 0, .6, 1.5), mat("i_stiel", (.62, .72, .66), 0, .85), mat("n_cream", (.86, .78, .64), 0, .5); ps = []
    for x, y, h, R, nx, ny in liste:
        top = Vector((x + nx, y + ny, h)); neig = Matrix.Translation(top) @ Euler((-ny * 2.2 / max(h, .1) * .5, nx * 2.2 / max(h, .1) * .5, r.random() * 6)).to_matrix().to_4x4()
        ps.append(tube("st", [(x, y, -.06), (x + nx * .15, y + ny * .15, h * .35), (x + nx * .55, y + ny * .55, h * .72), tuple(top)], [R * .34, R * .24, R * .20, R * .22], sl, 14)); ps.append(torus("ri", tuple(Vector((x + nx * .45, y + ny * .45, h * .64))), R * .24, R * .055, sl, 18, 8))
        teil = [lathe("hu", [(R * .97, -.02 * R), (R * 1.02, .02 * R), (R * .99, .14 * R), (R * .86, .36 * R), (R * .62, .56 * R), (R * .32, .68 * R), (0, .72 * R)], hu, 30), lathe("un", [(0, .10 * R), (R * .22, .08 * R), (R * .97, -.02 * R)], la, 30), torus("rn", (0, 0, .015 * R), R * 1.0, R * .035, na, 30, 6)]
        for i in range(18): a = math.tau * i / 18; teil.append(box("lm", (C(a) * R * .60, S(a) * R * .60, .012 * R), (R * .72, R * .018, R * .10), la, 0, 1, Euler((0, .10, a))))
        for i in range(8):
            a, t = i * 2.399 + r.random(), .22 + .68 * (i / 8.); q = [(0, .72), (.32, .68), (.62, .56), (.86, .36), (.99, .14)]; f = t * 4; j = min(3, int(f)); u = f - j; rr = q[j][0] + (q[j + 1][0] - q[j][0]) * u; zz = q[j][1] + (q[j + 1][1] - q[j][1]) * u; n = Vector((C(a) * rr, S(a) * rr, zz + .12)).normalized(); sz = R * r.uniform(.07, .14)
            o = lathe("tu", [(0, sz * .32), (sz * .7, sz * .24), (sz, 0), (sz * .9, -sz * .15), (0, -sz * .15)], tu, 14); o.data.transform(Matrix.Translation((C(a) * rr * R, S(a) * rr * R, zz * R)) @ n.to_track_quat("Z", "Y").to_matrix().to_4x4()); teil.append(o)
        for o in teil: o.data.transform(neig)
        ps += teil
    fertig_(name, ps)
def leuchtpilz0(): pilze("leuchtpilz0", [(0, 0, .46, .20, .03, -.02), (.21, .10, .27, .13, .05, .03), (-.17, .12, .20, .10, -.04, .03), (.06, -.20, .15, .075, .02, -.04)], 2)
def leuchtpilz1(): pilze("leuchtpilz1", [(0, 0, .30, .16, -.03, -.03), (.18, -.05, .18, .09, .04, -.02), (-.15, -.10, .12, .06, -.03, -.03)], 5)
if __name__ == "__main__":
    for g in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[g]()
