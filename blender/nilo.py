import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
from acting import *
S, C, PI = math.sin, math.cos, math.pi

def build_nilo():
    glow = mat("n_glow", (1., .62, .22), 0, .25, 2.2); brass = mat("n_brass", (.83, .53, .22), 1, .28); coat = mat("n_coat", (.045, .24, .29), 0, .38)
    cream = mat("n_cream", (.86, .78, .64), 0, .5); boot = mat("n_boot", (.48, .10, .045), 0, .34); eye = mat("n_eye", (.02, .012, .01), 0, .08, 0, 1.); white = mat("n_white", (1, 1, 1), 0, .2, 1.5); scarf = mat("n_scarf", (.80, .13, .05), 0, .8)
    tin2 = mat("n_tin2", (.72, .40, .06), 0, .4); steel = mat("n_steel", (.55, .54, .52), 1, .38)
    P = []
    def add(o, w): weight(o, w); P.append(o); return o
    def scr(p, d, r, w, m=None): [add(x, w) for x in screw("scr", p, d, r, m or steel, eye)]
    hz = .93
    # --- Kopf: alte Schiffslaterne. Deckel sitzt leicht schief, eine Strebe ist verbogen.
    add(sphere("globe", (0, 0, hz), (.272, .262, .250), glow, 40, 26), "head")
    cp = lathe("cap", [(0, 1.30), (.035, 1.30), (.05, 1.29), (.052, 1.262), (.085, 1.252), (.10, 1.236), (.105, 1.215), (.20, 1.180), (.236, 1.150), (.262, 1.128), (.268, 1.116), (.260, 1.106), (.20, 1.112)][::-1], brass, 44)
    dent = Vector((-.17, -.12, 1.19))
    for v in cp.data.vertices: d = (v.co - dent).length; v.co.z -= .022 * max(0, 1 - d / .10) ** 1.5
    ring = [cp, torus("ring", (0, 0, 1.352), .062, .012, steel, 28, 10, Euler((PI / 2, 0, .5)))]
    for k in range(8): a = k * PI / 4 + .2; ring.append(lathe("vent", [(0, -.004), (.012, -.004), (.012, .004), (0, .005)], eye, 10)); ring[-1].data.transform(Matrix.Translation((C(a) * .101, S(a) * .101, 1.228)) @ Vector((C(a), S(a), .3)).to_track_quat("Z", "Y").to_matrix().to_4x4())
    tilt = Matrix.Translation((0, 0, 1.12)) @ Euler((math.radians(-2), math.radians(4.5), 0)).to_matrix().to_4x4() @ Matrix.Translation((0, 0, -1.12))
    for r in ring: r.data.transform(tilt); add(r, "head")
    add(lathe("collar", [(.12, .665), (.185, .668), (.205, .682), (.21, .70), (.20, .715), (.215, .728), (.21, .745), (.17, .755)], brass, 40), "head")
    for i, a0 in enumerate((62, 118, 218, 322)):
        a = math.radians(a0); pts = []
        for k in range(13): e = -1.0 + 2.0 * k / 12; bend = .022 * math.exp(-((k - 7) / 2.) ** 2) if i == 3 else 0; pts.append((C(a + bend * 2) * (C(e) * .286 + bend), S(a + bend * 2) * (C(e) * .276 + bend), hz + S(e) * .258))
        add(tube("rib", pts, .0085, steel, 8), "head"); scr((C(a) * .214, S(a) * .206, .706), (C(a), S(a), 0), .017, "head")
    # Gesicht: zwei schwarze Emaille-Knoepfe, einer wurde ersetzt und ist etwas kleiner
    for sx, n, r3 in ((1, "eye.L", (.036, .014, .053)), (-1, "eye.R", (.033, .014, .047))):
        p = Vector((sx * .096, -.246, hz + .012)); r = Euler((math.radians(3), 0, math.radians(sx * 21)))
        add(sphere("e", p, r3, eye, 22, 14, r), n); add(sphere("h", p + Vector((sx * -.002 + .010, -.0125, .020)), (.0085, .004, .011), white, 10, 8, r), n)
    add(tube("mouth", [(.034 * u + .006, -.2625 + .004 * u * u, hz - .078 + .010 * u * u + .006 * u) for u in [k / 5 - 1 for k in range(11)]], [.003] + [.0055] * 9 + [.003], eye, 8), "mouth")
    # --- Rumpf: Keksdose Nr. 1, gebogen und gefalzt
    prof = [(.0, .318), (.205, .312), (.226, .306), (.234, .314), (.226, .324), (.220, .345), (.206, .43), (.190, .52), (.172, .60), (.158, .648), (.150, .662), (.120, .672), (.10, .69)]
    add(lathe("coat", prof, coat, 44), "spine")
    add(torus("hem", (0, 0, .334), .2235, .009, cream, 44, 8), "spine"); add(torus("hem2", (0, 0, .640), .1615, .006, cream, 44, 8), "spine")
    R = lambda z: .234 + (z - .32) * -.24
    for k in range(4): z = .37 + k * .078; add(box("tab", (C(2.62) * R(z), S(2.62) * R(z), z), (.018, .040, .030), steel, .004, 1, Euler((0, -.2, 2.62))), "spine")
    add(tube("seam", [(C(2.62) * (R(z) + .001), S(2.62) * (R(z) + .001), z) for z in (.33, .42, .52, .62)], .0065, coat, 6), "spine")
    add(tube("placket", [(0, -R(z) - .001, z) for z in (.342, .42, .50, .58, .635)], .006, cream, 8), "spine")
    for z, m, rr in ((.405, brass, .020), (.490, brass, .020), (.575, boot, .017)):                           # dritter Knopf: falsche Farbe
        y = -R(z) - .003; add(lathe("bt", [(0, -.004), (rr, -.004), (rr, .004), (rr * .8, .007), (rr * .7, .004), (0, .004)], m, 18), "spine"); P[-1].data.transform(Matrix.Translation((.046, y + .004, z)) @ Euler((PI / 2 - .2, 0, .2)).to_matrix().to_4x4())
        for q in ((-1, -1), (1, 1)): add(sphere("bh", (.046 + q[0] * .005, y - .001, z + q[1] * .005), .0028, eye, 6, 4), "spine")
    # --- Schal: von Mira gestrickt (Rippen)
    sc = torus("scarf", (0, 0, 0), .152, .040, scarf, 72, 14)
    for v in sc.data.vertices: a = math.atan2(v.co.y, v.co.x); r0 = math.hypot(v.co.x, v.co.y); k = .0045 * S(a * 34 + v.co.z * 60) + .006 * S(a * 3 + 1); v.co.x += C(a) * k; v.co.y += S(a) * k; v.co.z = v.co.z * (1 + .12 * S(a * 2)) + .010 * S(a * 2 + .6)
    sc.data.transform(Matrix.Translation((0, -.004, .676)) @ Euler((math.radians(5), 0, 0)).to_matrix().to_4x4()); add(sc, "spine"); add(sphere("knot", (.075, .150, .660), (.045, .040, .045), scarf, 14, 10), "spine")
    # --- Aufziehwerk
    add(lathe("gear", [(0, -.02), (.080, -.02), (.080, .012), (.066, .020), (0, .020)], steel, 24), "spine"); P[-1].data.transform(Matrix.Translation((0, .205, .52)) @ Euler((-PI / 2, 0, 0)).to_matrix().to_4x4())
    for k in range(4): a = k * PI / 2 + .6; scr((C(a) * .062, .226, .52 + S(a) * .062), (0, 1, 0), .012, "spine")
    add(tube("shaft", [(0, .21, .52), (0, .385, .52)], .014, steel, 10), "key"); add(torus("kc", (0, .30, .52), .018, .007, brass, 16, 6, Euler((PI / 2, 0, 0))), "key")
    for sx in (1, -1): add(torus("wing", (sx * .060, .395, .52), .046, .012, brass, 24, 8, Euler((PI / 2, 0, 0))), "key")
    bones = {"root": ((0, 0, 0), (0, 0, .12), None), "body": ((0, 0, .62), (0, 0, .74), "root"), "hips": ((0, 0, .36), (0, 0, .48), "body"), "spine": ((0, 0, .40), (0, 0, .66), "hips"), "head": ((0, 0, .69), (0, 0, 1.2), "spine"),
             "eye.L": ((.098, -.25, hz + .015), (.098, -.25, hz + .08), "head"), "eye.R": ((-.098, -.25, hz + .015), (-.098, -.25, hz + .08), "head"), "mouth": ((0, -.27, hz - .07), (0, -.27, hz - .01), "head"), "key": ((0, .32, .52), (0, .42, .52), "spine")}
    for sx, n in ((1, ".L"), (-1, ".R")):
        sleeve = coat if sx > 0 else tin2                                                                    # rechter Aermel: Keksdose Nr. 2
        sh, el, ha = Vector((sx * .182, 0, .590)), Vector((sx * .278, .005, .492)), Vector((sx * .352, -.015, .392))
        bones.update({"arm" + n: (sh, el, "spine"), "fore" + n: (el, ha, "arm" + n), "hand" + n: (ha, ha + (ha - el) * .6, "fore" + n)})
        add(sphere("sj", sh, .046, steel, 18, 12), "arm" + n); scr(sh + Vector((sx * .008, -.044, .006)), (sx * .2, -1, .1), .017, "arm" + n)
        u = (el - sh).normalized(); add(tube("up", [sh + u * .022, sh + u * .034, el - u * .038, el - u * .028], [.040, .047, .043, .036], sleeve, 18), "arm" + n)
        add(sphere("ej", el, .036, steel, 16, 10), "fore" + n); w = (ha - el).normalized()
        add(tube("fo", [el + w * .020, el + w * .032, ha - w * .012, ha - w * .004, ha], [.036, .043, .058, .062, .052], sleeve, 20), "fore" + n); add(torus("cuff", ha - w * .008, .060, .0075, cream, 24, 8, w.to_track_quat("Z", "Y").to_euler()), "fore" + n)
        h = ha + w * .052; m = tube("mitt", [ha - w * .005, ha + w * .018, h, h + w * .035, h + w * .052], [.026, .040, .054, .044, .012], cream, 16); add(m, "hand" + n)
        add(tube("thumb", [h + Vector((-sx * .012, -.026, .020)), h + Vector((-sx * .020, -.062, .012)), h + Vector((-sx * .018, -.076, -.004))], [.018, .021, .010], cream, 10), "hand" + n)
        hp, kn, an = Vector((sx * .092, 0, .335)), Vector((sx * .098, -.008, .215)), Vector((sx * .102, 0, .095))
        bones.update({"thigh" + n: (hp, kn, "hips"), "shin" + n: (kn, an, "thigh" + n), "foot" + n: (an, an + Vector((0, -.12, -.05)), "shin" + n)})
        add(tube("th", [hp, kn], [.030, .030], steel, 12), "thigh" + n); add(sphere("kj", kn, .038, brass, 16, 10), "shin" + n); scr(kn + Vector((sx * .036, 0, 0)), (sx, 0, 0), .015, "shin" + n)
        add(tube("sn", [kn, an], [.030, .034], steel, 12), "shin" + n)
        add(lathe("shaft", [(.050, .085), (.062, .088), (.064, .12), (.066, .155), (.074, .163), (.074, .172), (.062, .176), (.040, .172)], boot, 24, (sx * .102, 0, 0)), "shin" + n)
        f = sphere("boot", (sx * .108, -.050, .060), (.076, .130, .068), boot, 26, 16)
        for v in f.data.vertices: v.co.z = max(v.co.z, .018); v.co.z *= 1 - .22 * max(0, (-.06 - v.co.y) / .12)
        add(f, "foot" + n); add(torus("welt", (0, 0, 0), .5, .035, cream, 32, 6), "foot" + n); P[-1].data.transform(Matrix.Translation((sx * .108, -.050, .020)) @ Matrix.Diagonal((.158, .268, .30, 1)))
        so = sphere("sole", (sx * .108, -.050, .012), (.080, .135, .030), eye, 24, 8)
        for v in so.data.vertices: v.co.z = min(max(v.co.z, 0.), .018)
        add(so, "foot" + n)
    o = join(P, "Nilo"); bake_ao(o, rays=32, dist=.35, ground=0.0); wear(o)
    arm = rig("NiloRig", bones); bind(o, arm); return arm, o

def tw(t): return t * math.tau
def eyes(k, w=1.): return {"eye.L": {"s": (w, 1, k)}, "eye.R": {"s": (w, 1, k)}}
def look(x, z=0): return {"eye.L": {"l": (x, 0, z)}, "eye.R": {"l": (x, 0, z)}}     # Augen wandern ueber das Glas
def hold(x, y, z, k=1.): return {"@HL": {"l": (x, y, z)}, "@HR": {"l": (-x, y, z)}, "@hk": (k, k, 0)}      # beide Haende vor der Brust
def neutral(): return {"arm.L": (0, 20, 0), "arm.R": (0, -20, 0), "fore.L": (-22, 0, 0), "fore.R": (-22, 0, 0), "spine": (2, 0, 0), "head": (-3, 0, 0), "thigh.L": (0, -3, 0), "thigh.R": (0, 3, 0), "foot.L": (0, 0, 9), "foot.R": (0, 0, -9), "body": {"l": (0, 0, -.006)}}
SIT = []
def anims(arm, o):
    A = lambda n, d, f: action(arm, n, d, f); N = neutral()
    blinkf = lambda t, c=.5, w=.03: 1 - .92 * max(0, 1 - abs(t - c) / w)
    def idle(t):
        a = tw(t); b = S(2 * a); w = S(a); k = blinkf(t, .22, .018) * blinkf(t, .27, .018) * blinkf(t, .74, .02)        # Gewicht verlagern, zwei Atemzuege
        return legs({**N, "body": {"l": (.016 * w, 0, -.012 + .006 * b), "r": (0, 1.6 * w, 0)}, "hips": (0, -2.4 * w, 2 * w), "spine": (2.5 + 1.6 * b, 1.6 * w, -3 * w), "head": (-3 - 2.2 * S(2 * a - .7), -1.5 * w, 7 * S(a - .5)), "arm.L": (3 * S(2 * a - .6), 20 - 2.5 * b, 0), "arm.R": (-3 * S(2 * a - .9), -20 + 2.5 * b, 0), "fore.L": (-22 - 3 * S(2 * a - 1.2), 0, 0), "fore.R": (-22 - 3 * S(2 * a - 1.4), 0, 0), "key": (0, 360 * t, 0), **eyes(k)})
    A("idle-loop", 5.2, idle)
    def gait(foot, bob, hi, lean, pit, hy, roll, tws, arm_, elb, wide, side):
        """foot: Fussbahn ueber eine Schrittfolge, 0 = Aufsetzen. Becken, Brust und Kopf drehen gegeneinander, Arme laufen nach."""
        def f(t):
            a = tw(t); L, R = spline(foot, t), spline(foot, t + .5); up = C(2 * (a - tw(hi)))
            st = C(a - .35)                                    # +1 = linkes Bein vorn
            p = {"body": {"l": (-side * S(a - .2), 0, bob * up - bob * .9), "r": (lean + pit * S(2 * a + .4), roll * .5 * S(a - .2), 0)}, "hips": (0, roll * S(a - .2), -hy * st), "spine": (2 + pit * .7 * S(2 * a - .5), -roll * .9 * S(a - .5), (tws + hy) * C(a - .60)), "head": (-lean * .72 - 3 - pit * 1.2 * S(2 * a - 1.1), -roll * .5 * S(a - .9), -tws * .75 * C(a - .80)), "key": (0, 360 * t, 0)}
            for n, s, q in ((".L", 1, 1), (".R", -1, -1)):
                sw = q * C(a - .45); la = q * C(a - 1.0); p["arm" + n] = (arm_ * sw + 6, s * (wide - 7 * abs(sw)), s * 9 * sw); p["fore" + n] = (-elb + elb * .42 * la, 0, s * -10); p["hand" + n] = (14 * q * C(a - 1.5), 0, 0)
            p["thigh.L"], p["thigh.R"] = (0, -2, 0), (0, 2, 0); p["foot.L"], p["foot.R"] = (0, 0, 5), (0, 0, -5); return legs(p, L, R)
        return f
    walk = [(0, .135, .100, -20), (.14, .070, .095, 0), (.34, -.045, .095, 3), (.50, -.135, .112, 26), (.60, -.150, .150, 42), (.74, -.020, .185, 22), (.88, .115, .160, -10)]
    run = [(0, .150, .104, -16), (.09, .060, .095, 0), (.20, -.080, .097, 10), (.30, -.185, .135, 46), (.42, -.255, .250, 78), (.57, -.130, .300, 56), (.72, .080, .255, 14), (.87, .200, .175, -16)]
    A("walk-loop", .62, gait(walk, .014, .30, 3, 1.5, 7, 4.5, 7, 34, 26, 16, .016)); A("run-loop", .42, gait(run, .040, .43, 13, 3.0, 11, 4.0, 13, 58, 78, 10, .010))
    tuck = {"thigh.L": (-95, 0, 0), "thigh.R": (-95, 0, 0), "shin.L": (115, 0, 0), "shin.R": (115, 0, 0), "arm.L": (-60, 0, 0), "arm.R": (-60, 0, 0), "fore.L": (-70, 0, 0), "fore.R": (-70, 0, 0), "spine": (18, 0, 0), "head": (14, 0, 0)}
    up = {"arm.L": (-150, -8, 0), "arm.R": (-35, 30, 0), "fore.L": (-15, 0, 0), "fore.R": (-50, 0, 0), "thigh.L": (-62, 0, 0), "thigh.R": (20, 0, 0), "shin.L": (75, 0, 0), "shin.R": (30, 0, 0), "spine": (-4, 0, -8), "head": (-14, 0, 6), "foot.R": (30, 0, 0)}
    crouch = {"body": {"l": (0, 0, -.10), "s": (1, 1, 1), "r": (14, 0, 0)}, "thigh.L": (-58, 0, 0), "thigh.R": (-58, 0, 0), "shin.L": (88, 0, 0), "shin.R": (88, 0, 0), "foot.L": (-34, 0, 0), "foot.R": (-34, 0, 0), "arm.L": (45, -25, 0), "arm.R": (45, 25, 0), "head": (-8, 0, 0)}
    fall = {"arm.L": (-20, -88, 0), "arm.R": (-20, 88, 0), "fore.L": (-22, 0, 0), "fore.R": (-22, 0, 0), "thigh.L": (-38, -8, 0), "thigh.R": (-8, 8, 0), "shin.L": (48, 0, 0), "shin.R": (36, 0, 0), "spine": (8, 0, 0), "head": (12, 0, 0), "foot.L": (15, 0, 0), "foot.R": (25, 0, 0)}
    A("jump", .40, lambda t: keys(t, [(0, blend(crouch, up, .35)), (.25, up), (1, blend(up, fall, .35))]))
    A("fall-loop", .5, lambda t: blend(fall, {**fall, "arm.L": (-20, -108, 0), "arm.R": (-20, 108, 0), "thigh.L": (-28, -8, 0), "thigh.R": (-20, 8, 0)}, .5 + .5 * S(tw(t))))
    def flip(t):
        p = blend(up, tuck, ease(t / .25)) if t < .6 else blend(tuck, fall, ease((t - .6) / .4)); q = dict(p); q["body"] = {"r": (360 * ease(t * 1.12), 0, 0)}; return q
    A("jump2", .52, flip)
    star = {"arm.L": (0, -106, 0), "arm.R": (0, 106, 0), "thigh.L": (0, -38, 0), "thigh.R": (0, 38, 0), "spine": (-10, 0, 0), "head": (-14, 0, 0)}
    def spin(t):
        p = blend(up, tuck, ease(t / .2)) if t < .5 else blend(tuck, star, ease((t - .5) / .22)) if t < .8 else blend(star, fall, ease((t - .8) / .2)); q = dict(p); q["body"] = {"r": (0, 0, 0) if t <= 0 else (-360 * ease(t * 1.25), 0, 720 * ease(t * 1.1))}; return q
    A("jump3", .80, spin)
    A("land", .34, lambda t: legs(keys(t, [(0, {**blend(fall, crouch, .6)}), (.22, {**crouch, "body": {"l": (0, 0, -.12), "r": (16, 0, 0)}}), (.62, {**N, "body": {"l": (0, 0, .010)}, "arm.L": (-8, -4, 0), "arm.R": (-8, 4, 0), "head": (-9, 0, 0)}), (1, idle(0))])))
    act(arm, "skid", .42, [(0, {"body": {"l": (0, .02, -.05), "r": (-22, 0, 0)}, "arm.L": (-62, -30, 0), "arm.R": (-62, 30, 0), "head": (18, 0, 0), "@L": (.17, .10, -24), "@R": (.02, .095, 0)}), (.20, {"body": {"l": (0, .03, -.075), "r": (-26, 0, 0)}, "spine": (12, 0, 0), "arm.L": (-84, -44, 0), "arm.R": (-84, 44, 0), "head": (22, 0, 0), "@L": (.20, .10, -26), "@R": (.05, .095, 0)}, e_out), (.42, {"body": {"l": (0, 0, -.02), "r": (4, 0, 0)}, "@L": (.02, .095, 0)})], N, hold=0)
    def hover(t):
        a = tw(t); p = {"arm.L": (-14, -100 - 9 * S(a), 0), "arm.R": (-14, 100 + 9 * S(a), 0), "fore.L": (-12, -10, 0), "fore.R": (-12, 10, 0), "body": {"l": (0, 0, .018 * S(a)), "r": (6, 4 * S(a), 0)}, "head": (-4, 0, 0), "key": (0, 720 * t, 0)}
        for n, ph in ((".L", 0), (".R", PI)): p["thigh" + n] = (-22 + 24 * S(a + ph), 0, 0); p["shin" + n] = (42 + 24 * S(a + ph + 1), 0, 0); p["foot" + n] = (30, 0, 0)
        return p
    A("hover-loop", .28, hover)
    def haeng(t):
        """haengt mit dem Ring seiner Laterne an einem Haken: Arme rudern, Beine strampeln, der Blick wandert nach oben"""
        a = tw(t); return {"arm.L": (-26 + 16 * S(a), -52 - 20 * S(2 * a), 0), "arm.R": (-26 - 16 * S(a + .4), 52 + 20 * S(2 * a + .5), 0), "fore.L": (-34 - 14 * S(2 * a - .8), 0, 0), "fore.R": (-34 - 14 * S(2 * a - .3), 0, 0), "spine": (3 + 2 * S(2 * a), 0, 4 * S(a)), "head": (-5, 0, 0), "hips": (2 * S(2 * a - .5), 5 * S(a - .9), 5 * S(a)), "key": (0, 360 * t, 0),
            "thigh.L": (-20 + 26 * S(2 * a), -4, 0), "thigh.R": (-20 - 26 * S(2 * a), 4, 0), "shin.L": (34 + 22 * S(2 * a - 1.1), 0, 0), "shin.R": (34 - 22 * S(2 * a - 1.1), 0, 0), "foot.L": (24, 0, 0), "foot.R": (24, 0, 0), **look(.012 * S(a), .016)}
    A("haeng-loop", 1.5, haeng)
    # --- schwimmen: baeuchlings, der Koerper dreht um seine Mitte; der Schluessel auf dem Ruecken laeuft wie eine Schiffsschraube
    vorn = {"arm.L": (-168, -6, 0), "arm.R": (-168, 6, 0), "fore.L": (-6, 0, 0), "fore.R": (-6, 0, 0)}; weit = {"arm.L": (-62, -96, 0), "arm.R": (-62, 96, 0), "fore.L": (-16, 0, 0), "fore.R": (-16, 0, 0)}
    eng = {"arm.L": (-58, -6, 0), "arm.R": (-58, 6, 0), "fore.L": (-112, 0, 0), "fore.R": (-112, 0, 0)}; hint = {"arm.L": (28, -14, 0), "arm.R": (28, 14, 0), "fore.L": (-6, 0, 0), "fore.R": (-6, 0, 0)}
    def welle(t, tief, schub):
        """Delfinwelle: laeuft von der Brust in die Fuesse"""
        a = tw(t); return {"body": {"r": (80 + 5 * S(a) * tief, 0, 0), "l": (0, 0, .022 * S(a + .6) * tief)}, "spine": (-4 - 7 * S(a - .5) * tief, 0, 0), "head": (-52 - 7 * S(a - .9) * tief, 0, 0), "thigh.L": (4 + 21 * S(a - 1.5) * tief, -3, 0), "thigh.R": (4 + 21 * S(a - 1.5) * tief, 3, 0), "shin.L": (16 + 20 * S(a - 2.4) * tief, 0, 0), "shin.R": (16 + 20 * S(a - 2.4) * tief, 0, 0), "foot.L": (52 + 14 * S(a - 3.0) * tief, 0, 0), "foot.R": (52 + 14 * S(a - 3.0) * tief, 0, 0), "key": (0, 360 * schub * t, 0)}
    def zug(t):
        a = keys(t, [(0, vorn), (.16, vorn), (.42, weit), (.58, hint), (.74, eng), (1, vorn)]); return {**welle(t, 1., 2), **a}
    A("schwimm-loop", 1.10, zug)
    A("schwimm_stoss-loop", .30, lambda t: {**welle(t, 1.25, 2), **hint, "arm.L": (34, -8, 0), "arm.R": (34, 8, 0), "eye.L": {"s": (1.1, 1, .62)}, "eye.R": {"s": (1.1, 1, .62)}})
    def paddel(t):
        a = tw(t); p = {"body": {"r": (9 + 2 * S(a), 2.5 * S(a * 1), 0)}, "spine": (3, 0, 4 * S(a)), "head": (-10 - 2 * S(a - .7), 0, -5 * S(a)), "key": (0, 360 * t, 0), **eyes(blinkf(t, .36, .03) * blinkf(t, .46, .03))}
        for n, s, ph in ((".L", 1, 0), (".R", -1, PI)):
            p["arm" + n] = (-34 - 16 * C(a * 2 + ph * 0), s * (-58 + 20 * S(a * 2)), 0); p["fore" + n] = (-20 - 14 * S(a * 2 - .8), 0, 0); p["hand" + n] = (18 * C(a * 2), 0, 0); p["thigh" + n] = (-30 + 24 * S(a * 2 + ph), s * -5, 0); p["shin" + n] = (40 + 22 * S(a * 2 + ph - 1.2), 0, 0); p["foot" + n] = (28 - 12 * S(a * 2 + ph - 1.9), 0, 0)
        return p
    A("schwimm_ruhe-loop", 2.4, paddel)
    # --- auf dem Wels: breitbeinig, zurueckgelehnt, beide Haende am Seil
    def reit(t, k=1.):
        a = tw(t); p = {"body": {"l": (0, 0, -.10 - .018 * S(2 * a) * k), "r": (-9 + 2 * S(2 * a), 0, 0)}, "spine": (-4 + 3 * S(2 * a - .6), 0, 3 * S(a)), "head": (12 - 3 * S(2 * a - 1), 0, -3 * S(a)), "key": (0, 360 * t, 0), "eye.L": {"s": (1, 1, .9)}, "eye.R": {"s": (1, 1, .9)}}
        for n, s in ((".L", 1), (".R", -1)): p["arm" + n] = (-84 + 5 * S(2 * a + .4), s * 14, 0); p["fore" + n] = (-14 - 6 * S(2 * a), 0, 0); p["thigh" + n] = (-46 - 5 * S(2 * a), s * -24, 0); p["shin" + n] = (72 + 9 * S(2 * a), 0, 0); p["foot" + n] = (-16 - 4 * S(2 * a), 0, 0)
        return p
    A("reiten-loop", 1.0, reit)
    A("reit_hopp-loop", .5, lambda t: {**reit(t, 0), "body": (-4, 0, 0), "thigh.L": (-88, -20, 0), "thigh.R": (-88, 20, 0), "shin.L": (104, 0, 0), "shin.R": (104, 0, 0), "foot.L": (20, 0, 0), "foot.R": (20, 0, 0)})
    A("schwimm_dreh-loop", .5, lambda t: {"body": (62, 0, 0), "spine": (-8, 0, 0), "head": (-44, 0, 0), "arm.L": (-30, -92 + 4 * S(tw(t)), 0), "arm.R": (-30, 92 - 4 * S(tw(t)), 0), "fore.L": (-14, 0, 0), "fore.R": (-14, 0, 0), "thigh.L": (8, -24, 0), "thigh.R": (8, 24, 0), "shin.L": (16, 0, 0), "shin.R": (16, 0, 0), "foot.L": (40, 0, 0), "foot.R": (40, 0, 0), "mouth": {"s": (1.3, 1, 1.5)}})
    bogen = {**vorn, "body": {"r": (18, 0, 0)}, "spine": (-14, 0, 0), "head": (-18, 0, 0), "thigh.L": (22, -4, 0), "thigh.R": (22, 4, 0), "shin.L": (24, 0, 0), "shin.R": (24, 0, 0), "foot.L": (40, 0, 0), "foot.R": (40, 0, 0), "mouth": {"s": (1.5, 1, 1.6)}}
    def delfin(t):
        p = blend(bogen, {**tuck, "mouth": {"s": (1.5, 1, 1.6)}}, ease((t - .18) / .22)) if t < .62 else blend({**tuck, "mouth": {"s": (1.5, 1, 1.6)}}, fall, ease((t - .62) / .38)); q = dict(p); q["body"] = {"r": (18 + 342 * ease((t - .14) / .72), 0, 0)}; return q
    A("delfin", .86, delfin)
    def freu_nass(t):
        """Licht gefunden unter Wasser: zusammenkauern, Purzelbaum, dann haelt er es mit beiden Armen hoch und strampelt weiter"""
        a = tw(t * 2); H = {"mouth": {"s": (1.5, 1, 1.6)}, "eye.L": {"s": (1.15, 1, .42)}, "eye.R": {"s": (1.15, 1, .42)}}
        hoch = {"body": {"r": (4 + 2 * S(a), 3 * S(a * .5), 0), "l": (0, 0, .05 + .025 * S(a))}, "spine": (-7, 0, 2 * S(a)), "head": (-20, 0, 3 * S(a * .5)), "arm.L": (-158, -40 - 3 * S(a), 0), "arm.R": (-158, 40 + 3 * S(a), 0), "fore.L": (-16, 14, 0), "fore.R": (-16, -14, 0), "key": (0, 360 * t, 0), **H}
        for n, s, ph in ((".L", 1, 0), (".R", -1, PI)): hoch["thigh" + n] = (-20 + 22 * S(a * 2 + ph), s * -6, 0); hoch["shin" + n] = (34 + 20 * S(a * 2 + ph - 1.2), 0, 0); hoch["foot" + n] = (30 - 12 * S(a * 2 + ph - 1.9), 0, 0)
        p = blend(paddel(0), {**tuck, **H}, ease(t / .10)) if t < .12 else blend({**tuck, **H}, hoch, ease((t - .22) / .14)); q = dict(p)
        if t < .36: q["body"] = {"r": (-360 * ease((t - .08) / .25), 0, 0), "l": (0, 0, .05 * ease(t / .3))}
        return q
    A("freu_nass", 2.2, freu_nass)
    w0 = {"spine": (-6, 0, -34), "head": (0, 0, 28), "arm.R": (70, 70, 0), "fore.R": (-80, 0, 0), "arm.L": (-60, -20, 0), "hips": (0, 0, -8), "thigh.L": (-28, 0, 0), "thigh.R": (18, 0, 0), "shin.L": (20, 0, 0), "shin.R": (14, 0, 0)}
    w1 = {"spine": (18, 0, 42), "head": (-12, 0, -34), "arm.R": (-105, 6, 20), "fore.R": (-6, 0, 0), "arm.L": (48, -28, 0), "hips": (0, 0, 12), "thigh.L": (-34, 0, 0), "thigh.R": (28, 0, 0), "shin.L": (30, 0, 0), "shin.R": (18, 0, 0)}
    A("throw", .36, lambda t: keys(t, [(0, w0), (.12, w0), (.40, w1), (.7, w1), (1, idle(0))]))
    A("pound_start", .24, lambda t: {**blend(up, tuck, ease(t * 3)), "body": {"r": (360 * ease(t), 0, 0)}})
    pd = {"body": {"r": (0, 0, 0)}, "thigh.L": (-88, -10, 0), "thigh.R": (-88, 10, 0), "shin.L": (30, 0, 0), "shin.R": (30, 0, 0), "arm.L": (-128, -44, 0), "arm.R": (-128, 44, 0), "head": (16, 0, 0), "spine": (8, 0, 0)}
    A("pound-loop", .2, lambda t: {**pd, "head": (16, 3 * S(tw(t)), 0)})
    A("pound_land", .42, lambda t: keys(t, [(0, {**pd, "body": {"l": (0, 0, -.27)}}), (.45, {**pd, "body": {"l": (0, 0, -.25)}, "arm.L": (-60, -70, 0), "arm.R": (-60, 70, 0)}), (1, idle(0))]))
    ds = {"body": {"l": (0, 0, -.16), "r": (52, 0, 0)}, "head": (-46, 0, 0), "arm.L": (75, -16, 0), "arm.R": (75, 16, 0), "fore.L": (-10, 0, 0), "fore.R": (-10, 0, 0), "thigh.L": (-42, 0, 0), "thigh.R": (22, 0, 0), "shin.L": (72, 0, 0), "shin.R": (24, 0, 0), "foot.R": (30, 0, 0)}
    A("dash-loop", .3, lambda t: {**ds, "arm.L": (75 + 6 * S(tw(t)), -16, 0), "arm.R": (75 - 6 * S(tw(t)), 16, 0)})
    ws = {"body": {"r": (-10, 0, 0)}, "arm.L": (-140, -18, 0), "arm.R": (-60, 26, 0), "fore.L": (-22, 0, 0), "fore.R": (-60, 0, 0), "thigh.L": (-58, 0, 0), "thigh.R": (-20, 0, 0), "shin.L": (70, 0, 0), "shin.R": (48, 0, 0), "head": (-6, 0, 38)}
    A("wall-loop", .4, lambda t: {**ws, "head": (-6, 2 * S(tw(t)), 38)})
    A("hurt", .5, lambda t: {"body": {"r": (-28 * (1 - t), 0, 0)}, "arm.L": (-40, -85 + 20 * S(tw(t) * 2), 0), "arm.R": (-40, 85 + 20 * S(tw(t) * 2), 0), "thigh.L": (-48, -10, 0), "thigh.R": (-30, 10, 0), "shin.L": (30, 0, 0), "shin.R": (40, 0, 0), "head": (-14, 8 * S(tw(t) * 2), 0), "eye.L": {"s": (1.2, 1, .3)}, "eye.R": {"s": (1.2, 1, .3)}, "mouth": {"s": (.6, 1, 2)}})
    ch = {"body": {"l": (0, 0, .0)}, "arm.L": (-155, -30, 0), "arm.R": (-155, 30, 0), "fore.L": (-12, 0, 0), "fore.R": (-12, 0, 0), "head": (-22, 0, 0), "spine": (-8, 0, 0), "eye.L": {"s": (1.15, 1, .42)}, "eye.R": {"s": (1.15, 1, .42)}, "mouth": {"s": (1.5, 1, 1.6)}, "thigh.L": (0, -8, 0), "thigh.R": (0, 8, 0)}
    happy = {"mouth": {"s": (1.5, 1, 1.6)}}; shut = eyes(.10, 1.1)
    drip = lambda z, h: {"head": (4, 0, z), "spine": (6, 0, -z * .35), "body": {"l": (0, 0, -.045), "r": (6, 0, 0)}, "arm.L": (-14, -14 + h, 0), "arm.R": (-14, 14 - h, 0), **eyes(.12, 1.1)}
    act(arm, "shake", .95, [(0, {"head": (18, 0, 0), "spine": (12, 0, 0), "body": {"l": (0, 0, -.06)}}), (.16, drip(38, -20)), (.27, drip(-38, 20)), (.38, drip(34, -16)), (.49, drip(-30, 14)), (.60, drip(18, -6)), (.72, {"head": (-6, 0, 0)}), (.95, {})], N, hold=0)
    # --- liegen: Bauch im Sand, Schluessel zeigt nach oben. Hoehe wird am Modell gemessen.
    def ground(p, sink=.02):
        for _ in range(3): b = dict(zip("rls", full(p["body"]))); z = lowest(arm, o, {k: v for k, v in p.items() if k[0] != "@"}); p = {**p, "body": {"r": b["r"], "s": b["s"], "l": (b["l"][0], b["l"][1], b["l"][2] - z - sink)}}
        return p
    F = {"@ik": (0, 0, 0)}
    lie = ground({**F, "body": {"r": (86, 0, 0), "l": (0, .15, -.37)}, "head": (-14, 0, 34), "arm.L": (-96, -46, 0), "fore.L": (-30, 0, 0), "arm.R": (30, 6, 0), "fore.R": (-14, 0, 0), "thigh.L": (4, -10, 0), "thigh.R": (14, 12, 0), "shin.R": (22, 0, 0), "foot.L": (52, 0, 0), "foot.R": (44, 0, 0), **shut}, .035)
    sit = ground({**F, "body": {"l": (0, 0, -.27), "r": (-5, 0, 0)}, "thigh.L": (-86, -12, 0), "thigh.R": (-86, 12, 0), "shin.L": (12, 0, 0), "shin.R": (16, 0, 0), "foot.L": (-6, 0, 10), "foot.R": (-10, 0, -14), "arm.L": (26, 14, 0), "arm.R": (26, -14, 0), "fore.L": (-10, 0, 0), "fore.R": (-10, 0, 0), "head": (4, 0, 0), "spine": (6, 0, 0)}, .01)
    rest = {**sit, "head": (0, 0, 0)}; SIT[:] = [sit]
    act(arm, "sit_floor-loop", 6., [(0, rest), (1.6, {**rest, "head": (-6, 4, 24), "spine": (4, 0, 5)}), (3.2, {**rest, "head": (-4, -3, -20), "spine": (4, 0, -4)}), (6, rest)], blinks=(.9, 2.6, 4.7), hold=0, over=lambda t, p: {**p, "foot.L": {"r": (p["foot.L"]["r"][0] + 9 * S(t * tw(1) / 1.5), 0, 10)}, "foot.R": {"r": (p["foot.R"]["r"][0] - 9 * S(t * tw(1) / 1.5), 0, -14)}, "key": {"r": (0, 60 * t, 0)}})
    nk = lambda k, w=0., **o: {**rest, "spine": (3 + 11 * k, 7 * k + w, 0), "head": (-2 + 25 * k, 15 * k + w, 4 * k), "mouth": {"s": (.9, 1, .9 + .3 * k)}, **eyes(max(.10, 1 - 1.05 * k), 1 + .1 * k), **o}      # sitzt, wird muede und lehnt sich zur Seite
    act(arm, "einnicken", 7.0, [(0, nk(0)), (.9, nk(.1)), (1.5, nk(0, head=(-16, 0, 8), spine=(-5, 0, 0), mouth={"s": (.8, 1, 3.6)}, **eyes(.2, 1.15))), (2.5, nk(0, head=(-19, 0, 10), spine=(-6, 0, 0), mouth={"s": (.9, 1, 4.2)}, **eyes(.10, 1.2))), (3.1, nk(.25)), (4.3, nk(.85)), (4.55, nk(.9)), (4.75, nk(.12, head=(-7, 0, 0), **eyes(1.15, 1.05)), e_out), (5.2, nk(.2)), (6.3, nk(.95)), (7.0, nk(1.))])
    act(arm, "nickerchen-loop", 4.0, [(0, nk(1.)), (1.9, nk(1., .8, spine=(11, 7.5, 0), head=(20, 16, 4))), (4.0, nk(1.))], hold=0)
    act(arm, "sleep-loop", 4., [(0, lie), (4, lie)], hold=0.)
    jolt = lambda n: {**lie, "body": {**lie["body"], "l": (lie["body"]["l"][0], lie["body"]["l"][1], lie["body"]["l"][2] + .022), "r": (86, 3 * (-1) ** n, 0)}, "head": (-20, 0, 34), "key": (0, 180 * (n + 1), 0)}
    kr = lambda n: {**lie, "key": (0, 180 * (n + 1), 0)}
    ks = [(0, lie)]
    for n in range(5): ks += [(.30 + .46 * n, jolt(n), e_over), (.44 + .46 * n, kr(n))]
    act(arm, "wound_lie", 2.6, ks + [(2.6, kr(4))], hold=0.)
    push = ground({**F, "body": {"r": (62, 0, 0), "l": (0, .10, -.26)}, "head": (-52, 0, 0), "arm.L": (-62, -8, 0), "arm.R": (-62, 8, 0), "fore.L": (-4, 0, 0), "fore.R": (-4, 0, 0), "thigh.L": (-6, -8, 0), "thigh.R": (-6, 8, 0), "shin.L": (28, 0, 0), "shin.R": (28, 0, 0), "foot.L": (40, 0, 0), "foot.R": (40, 0, 0)}, .02)
    kneel = {"body": {"l": (0, .03, -.13), "r": (30, 0, 0)}, "head": (-12, 0, 0), "spine": (16, 0, 0), "arm.L": (-34, 12, 0), "arm.R": (-34, -12, 0), "@L": (.10, .095, 0), "@R": (-.12, .110, 38)}
    li = lambda **k: {**lie, **k}
    act(arm, "wake", 7.6, [(0, li()), (.5, li(**eyes(.10))), (.62, li(**eyes(.55)), e_out), (.95, li(**eyes(.10))), (1.15, li(**eyes(.8)), e_out), (1.75, li(head=(-34, 0, 20), **eyes(.7))), (1.95, li(head=(-10, 0, 26), **eyes(.10)), e_in), (2.35, li(head=(-10, 0, 26), **eyes(.10))),
        (3.05, {**push, **eyes(.75)}), (3.35, {**push, "head": (-48, 0, 14), **eyes(1)}), (3.95, kneel), (4.15, kneel), (4.65, {"body": {"l": (0, 0, .012), "r": (-3, 0, 0)}, "head": (4, 0, 0)}, e_over),
        (4.95, {"head": (8, 0, -34)}), (5.10, {"head": (8, 0, 34)}), (5.25, {"head": (6, 0, -28)}), (5.40, {"head": (4, 0, 22)}), (5.60, {}), (6.2, {"spine": (10, 0, 0), "head": (24, 0, -8), **hold(.10, -.215, .50), **look(0, -.012)}), (6.42, {"spine": (12, 0, 0), "head": (26, 0, -8), **hold(.13, -.235, .44), **look(0, -.012)}), (6.60, {"spine": (10, 0, 0), "head": (24, 0, -8), **hold(.10, -.215, .50)}), (7.3, {}), (7.6, {})], N, blinks=(4.4, 5.75, 7.35), hold=.4)
    # --- Blick hoch zum Turm: erst Augen, dann Kopf, dann Koerper; Haende am Schal, Schritt vor, Nicken
    brim = hold(.085, -.195, .610)
    act(arm, "lookup", 5.4, [(0, {}), (.35, look(0, .016)), (.9, {"head": (-26, 0, 6), "spine": (-6, 0, 0), **look(0, .010)}), (1.5, {**brim, "head": (-28, 0, 6), "spine": (-8, 0, 0), "body": {"l": (0, .01, 0), "r": (-3, 0, 0)}, **eyes(1.12, 1.1)}), (3.0, {**brim, "head": (-29, 3, 2), "spine": (-8, 0, 0), "body": {"l": (0, .01, 0), "r": (-3, 0, 0)}, **eyes(1.12, 1.1)}), (3.5, {"head": (6, 0, 0), "spine": (6, 0, 0), **look(0, -.010)}), (3.8, {"head": (10, 0, 0), "spine": (7, 0, 0), "body": {"l": (0, 0, -.03)}}), (4.1, {"head": (-10, 0, 0), "spine": (-2, 0, 0), "body": {"l": (0, 0, .008)}, "arm.L": (-46, 16, 0), "fore.L": (-88, 0, 0), "arm.R": (-46, -16, 0), "fore.R": (-88, 0, 0)}, e_over), (4.8, {"head": (-8, 0, 0), "arm.L": (-40, 16, 0), "fore.L": (-84, 0, 0), "arm.R": (-40, -16, 0), "fore.R": (-84, 0, 0)}), (5.4, {"head": (-8, 0, 0)})], N, blinks=(1.1, 2.4, 3.45, 4.7))
    act(arm, "look-loop", 4., [(0, {"head": (-24, 0, 3), "spine": (-6, 0, 0)}), (2, {"head": (-26, 3, -3), "spine": (-6, 0, 0)}), (4, {"head": (-24, 0, 3), "spine": (-6, 0, 0)})], N, blinks=(1.2, 3.1), hold=0)
    # --- Fundstueck: buecken, aufheben, vor das Gesicht halten, wenden, an sich druecken
    grab = {"body": {"l": (0, .03, -.14), "r": (34, 0, 0)}, "spine": (24, 0, 0), "head": (-12, 0, 0), **hold(.115, -.225, .470), "@L": (.08, .095, 0), "@R": (-.07, .100, 16)}
    show = {"spine": (-3, 0, 0), "head": (15, 0, 0), **hold(.105, -.240, .545), **look(0, -.008)}
    hug = {"spine": (7, 0, 0), "head": (22, 0, -9), **hold(.085, -.205, .505), "body": {"l": (0, 0, -.02)}}
    act(arm, "pickup", 7.0, [(0, {}), (.20, {"spine": (-5, 0, 0), "head": (6, 0, 0), "arm.L": (14, 16, 0), "arm.R": (14, -16, 0)}), (.62, grab), (.80, grab), (1.40, show, e_over), (2.1, {**show, "head": (15, 0, 14)}), (2.8, {**show, "head": (13, 0, -14)}), (3.4, {**show, "head": (9, 0, 0)}), (4.2, {**hug, **shut}), (6.1, {**hug, "head": (24, 0, -11), **shut}), (7.0, {})], N, blinks=(1.5, 2.45), hold=.7)
    # --- Turm bei Nacht: sitzt am Rand, wartet, dreht sich zur Lampe, laeuft ab
    dang = {**sit, "shin.L": (62, 0, 0), "shin.R": (74, 0, 0), "foot.L": (12, 0, 0), "foot.R": (12, 0, 0), "body": {"l": sit["body"]["l"], "r": (0, 0, 0)}, "arm.L": (10, 10, 0), "arm.R": (10, -10, 0), "fore.L": (-12, 0, 0), "fore.R": (-12, 0, 0)}
    dg = lambda **k: {**dang, **k}
    sw = lambda t, p, k=1.: {**p, "shin.L": {"r": (p["shin.L"]["r"][0] + 15 * k * S(t * 3.1), 0, 0)}, "shin.R": {"r": (p["shin.R"]["r"][0] - 15 * k * S(t * 3.1 + .5), 0, 0)}, "key": {"r": (0, 200 * t, 0)}}
    act(arm, "sit-loop", 4.054, [(0, dg()), (2, dg(head=(0, 4, 9))), (4.054, dg())], blinks=(1.1, 3.0), hold=0, over=sw)
    act(arm, "wave_sit", 4.8, [(0, dg()), (.5, dg(**{"arm.R": (0, 98, 0), "fore.R": (0, 16, 0)}, head=(-6, 5, 0), spine=(-2, 5, 0), **happy))] + [(.5 + .24 * (i + 1), dg(**{"arm.R": (0, 98 + 7 * (-1) ** i, 0), "fore.R": (0, 1 + 20 * (-1) ** i, 0)}, head=(-6, 5 + 2 * (-1) ** i, 0), spine=(-2, 5, 0), **happy)) for i in range(9)] + [(3.4, dg(**{"arm.R": (-10, 60, 0)})), (4.1, dg(head=(6, 0, 0))), (4.8, dg(head=(6, 0, 0)))], blinks=(3.3,), over=lambda t, p: sw(t, p, .5))
    def keyrun(t): T1 = 6.2; x = min(t / T1, 1); return 200 * T1 * (x - x * x / 2)                    # Schluessel wird langsamer und bleibt stehen
    def tired(t, p): k = max(0, 1 - t / 5.4); q = sw(t, p, .55 * k); q["key"] = {"r": (0, keyrun(t), 0)}; return q
    slump = dg(spine=(26, 0, 0), head=(30, 6, 0), **{"arm.L": (-4, 22, 0), "arm.R": (-4, -22, 0), "fore.L": (-4, 0, 0), "fore.R": (-4, 0, 0)}, **shut)
    act(arm, "rundown_sit", 9.0, [(0, dg(head=(-4, 0, 0))), (1.0, dg(head=(-4, 0, 0), **look(-.012))), (1.7, dg(head=(-8, 0, -62), spine=(0, 0, -26), **{"arm.R": (30, -10, 0)})), (3.0, dg(head=(-10, 0, -64), spine=(0, 0, -26), **{"arm.R": (30, -10, 0)})), (3.8, dg(head=(6, 0, 0), spine=(6, 0, 0))), (4.7, dg(head=(10, 0, 6), spine=(9, 0, 0), **eyes(.75))), (5.3, dg(head=(20, 3, 6), spine=(15, 0, 0), **eyes(.45)), e_in), (5.6, dg(head=(13, 2, 5), spine=(12, 0, 0), **eyes(.7)), e_out), (6.4, dg(head=(17, 3, 5), spine=(16, 0, 0), **eyes(.45))), (7.3, slump, e_in), (9.0, slump)], blinks=(2.2, 3.5), hold=.5, over=tired)
    # --- Feder laeuft im Spiel ab: Bewegung zerfaellt in immer langsamere Rucke
    low = {"body": {"l": (0, .02, -.085), "r": (15, 0, 0)}, "spine": (28, 0, 0), "head": (34, 7, 0), "arm.L": (-34, 24, 0), "arm.R": (-34, -24, 0), "fore.L": (-3, 0, 0), "fore.R": (-3, 0, 0), "@L": (.05, .095, 0), "@R": (-.03, .095, 0), **shut}
    beats = [0, .10, .22, .37, .56, .80, 1.10, 1.48, 1.94, 2.5]
    def ruck(t):
        i = max(k for k in range(len(beats)) if beats[k] <= t); x = min((t - beats[i]) / .07, 1); return (i + e_out(x)) / len(beats) * 2.2
    act(arm, "rundown", 3.0, [(0, {"body": {"l": (0, 0, -.01), "r": (-9, 0, 0)}, "arm.L": (-30, -34, 0), "arm.R": (-30, 34, 0), "head": (-9, 0, 0), **eyes(1.2, 1.15)}), (.5, {"arm.L": (-26, -4, 0), "arm.R": (-26, 4, 0), "head": (-2, 0, 22)}), (1.0, {"body": {"l": (0, 0, -.02), "r": (4, 3, 0)}, "head": (8, 0, -16), "arm.L": (-34, 10, 0), "arm.R": (-20, -12, 0), **eyes(.7)}), (1.6, {"body": {"l": (0, .01, -.05), "r": (9, 0, 0)}, "spine": (16, 0, 0), "head": (18, 4, 0), "arm.L": (-34, 20, 0), "arm.R": (-30, -20, 0), **eyes(.4)}), (2.2, low), (3.0, low)], N, hold=0., stepped=ruck, over=lambda t, p: {**p, "key": {"r": (0, 260 * min(ruck(t), 2.2), 0)}})
    up2 = {"body": {"l": (0, 0, .02), "r": (-4, 0, 0)}, "head": (-12, 0, 0), "arm.L": (-20, -52, 0), "arm.R": (-20, 52, 0), **eyes(1.15, 1.1)}
    lj = lambda n: {**low, "body": {"l": (0, .02, -.085 + .012 * n), "r": (15 - 3 * n, 4 * (-1) ** n, 0)}, "spine": (28 - 5 * n, 0, 0), "head": (34 - 9 * n, 7 * (-1) ** n, 0), "key": (0, 180 * (n + 1), 0), **eyes(.10 if n < 2 else .5, 1.1)}
    ks = [(0, low)]
    for n in range(4): ks += [(.22 + .30 * n, lj(n), e_over), (.40 + .30 * n, lj(n))]
    act(arm, "rewind", 2.5, ks + [(1.42, {**kneel, "@L": FOOT, "@R": FOOT, "body": {"l": (0, 0, -.10), "r": (8, 0, 0)}, "key": (0, 720, 0)}), (1.66, {**up2, "key": (0, 760, 0)}, e_over), (1.82, {"head": (0, 0, -30), "key": (0, 800, 0)}), (1.94, {"head": (0, 0, 28), "key": (0, 830, 0)}), (2.06, {"head": (0, 0, -14), "key": (0, 860, 0)}), (2.5, {"key": (0, 900, 0)})], N, hold=0.)
    # --- Lampe anzuenden: Flamme in den Haenden, zoegern, hochgeben
    cup = {**hold(.085, -.235, .530), "head": (17, 0, 0), "spine": (4, 0, 0), **look(0, -.010)}
    act(arm, "offer", 6.4, [(0, {"head": (-24, 0, 0), "spine": (-6, 0, 0)}), (1.0, {"head": (-26, 0, 4), "spine": (-6, 0, 0)}), (1.7, cup), (3.0, {**cup, "head": (19, 4, 0)}), (3.6, {**cup, "head": (-22, 0, 0), "spine": (-4, 0, 0)}), (4.1, {**cup, "body": {"l": (0, 0, -.09), "r": (10, 0, 0)}, "head": (-22, 0, 0), **hold(.10, -.215, .46)}), (4.45, {"body": {"l": (0, 0, .015), "r": (-7, 0, 0)}, "spine": (-9, 0, 0), "head": (-26, 0, 0), "arm.L": (-172, 14, 0), "arm.R": (-172, -14, 0), "fore.L": (-6, 0, 0), "fore.R": (-6, 0, 0), "@L": (0, .115, 22), "@R": (0, .115, 22)}, e_over), (5.3, {"spine": (-9, 0, 0), "head": (-27, 0, 0), "arm.L": (-160, 10, 0), "arm.R": (-160, -10, 0), "fore.L": (-10, 0, 0), "fore.R": (-10, 0, 0), **eyes(1.1, 1.1)}), (6.4, {"spine": (-7, 0, 0), "head": (-25, 0, 0), "arm.L": (-10, 14, 0), "arm.R": (-10, -14, 0)})], N, blinks=(.6, 2.3, 3.4, 5.9))
    # --- Boot entdeckt
    act(arm, "notice", 6.0, [(0, dg(head=(20, 0, 0), spine=(14, 0, 0), **eyes(.7))), (1.6, dg(head=(20, 3, 0), spine=(14, 0, 0), **eyes(.7))), (1.8, dg(head=(18, 3, 0), spine=(14, 0, 0), **look(.012, .008))), (2.05, dg(head=(-8, 0, 12), spine=(-3, 0, 5), **eyes(1.18, 1.12)), e_over), (3.0, dg(head=(-4, 0, 13), spine=(12, 0, 6), **{"arm.L": (-20, 8, 0), "arm.R": (-20, -8, 0)}, **eyes(1.18, 1.12))), (3.5, dg(head=(-4, 0, 13), spine=(12, 0, 6), **eyes(1, 1.05))), (3.9, dg(**{"arm.R": (0, 112, 0), "arm.L": (0, -112, 0)}, head=(-12, 0, 10), spine=(-6, 0, 4), **happy), e_over)] + [(3.9 + .2 * (i + 1), dg(**{"arm.R": (0, 104 + 9 * (-1) ** i, 0), "arm.L": (0, -104 + 9 * (-1) ** i, 0), "fore.R": (0, 14 * (-1) ** i, 0), "fore.L": (0, 14 * (-1) ** i, 0)}, head=(-12, 6 * (-1) ** i, 10), spine=(-6, 4 * (-1) ** i, 4), **happy)) for i in range(10)], blinks=(.9, 2.6), over=lambda t, p: sw(t, p, .4))
    # --- Wiedersehen: hochschauen, umdrehen (Drehung macht das Spiel), Schulterblick, aufgezogen werden
    act(arm, "greet", 3.4, [(0, {"body": {"l": (0, 0, -.03), "r": (-6, 0, 0)}, "arm.L": (-40, -16, 0), "arm.R": (-40, 16, 0), "head": (-18, 0, 0)}), (.35, {"head": (-28, 0, 0), "spine": (-7, 0, 0), **eyes(1.15, 1.1)}), (1.3, {"head": (-30, 5, 0), "spine": (-7, 0, 0), **eyes(1.15, 1.1)}), (1.7, {"head": (-28, 0, 0), "spine": (-9, 0, 0), "arm.L": (-112, 20, 0), "arm.R": (-112, -20, 0), "fore.L": (-12, 0, 0), "fore.R": (-12, 0, 0), **happy}, e_over), (2.6, {"head": (-28, -4, 0), "spine": (-9, 0, 0), "arm.L": (-116, 20, 0), "arm.R": (-116, -20, 0), "fore.L": (-12, 0, 0), "fore.R": (-12, 0, 0), **happy}), (3.4, {"head": (-10, 0, 0)})], N, blinks=(.9, 2.7))
    back = {"head": (-8, 0, 46), "spine": (3, 0, 14), **look(.012, .006)}
    ks = [(0, {}), (.6, back), (1.3, back)]; tm = 1.3
    for n in range(7): q = {"body": {"l": (0, 0, .006), "r": (3 if n % 2 else -3, 2 * (-1) ** n, 0)}, "head": (-4 - n, 3 * (-1) ** n, 24 - 4 * n), "arm.L": (-4, 12 - n, 0), "arm.R": (-4, -12 + n, 0), "key": (0, 180 * (n + 1), 0), **(shut if n > 1 else {}), **(happy if n > 2 else {})}; ks += [(tm + .24, q, e_over), (tm + .52, q)]; tm += .62
    act(arm, "wound", 7.6, ks + [(tm + .5, {"head": (-12, 0, 0), "spine": (-4, 0, 0), "key": (0, 1260, 0), "body": {"l": (0, 0, .012)}, **happy, **shut}), (7.6, {"head": (-10, 6, 0), "spine": (-2, 0, 0), "key": (0, 1260, 0), **happy, **shut})], N, hold=.6)
    # --- N0L1: anklopfen, erschrecken, abschuetteln, ueber die Schulter reden, Rueckstoss
    kl = {"body": {"l": (0, -.02, -.055), "r": (13, 0, 0)}, "spine": (15, 0, 6), "head": (8, 0, 4), "arm.L": (10, 14, 0), "@hk": (0, 1, 0)}; kh = lambda y, z: {"@HR": {"l": (-.09, y, z)}}
    act(arm, "klopf", 2.8, [(0, {}), (.35, {"head": (20, 0, 0), "spine": (6, 0, 0)}), (.85, {**kl, **kh(-.27, .50)})] + [x for i in range(3) for x in ((.98 + i * .24, {**kl, **kh(-.345, .445)}, e_in), (1.10 + i * .24, {**kl, **kh(-.26, .50)}, e_out))] + [(1.95, {**kl, "@hk": (0, .2, 0), "head": (14, 9, -10)}), (2.8, {"head": (2, 0, 0)})], N, blinks=(.6, 2.2))
    act(arm, "schreck", .8, [(0, {}), (.07, {"body": {"l": (0, 0, -.05), "r": (10, 0, 0)}, "arm.L": (10, 6, 0), "arm.R": (10, -6, 0)}, e_out), (.24, {"body": {"l": (0, 0, .20), "r": (-10, 0, 0)}, "arm.L": (-20, -120, 0), "arm.R": (-20, 120, 0), "head": (-20, 0, 0), "@L": (.10, .30, 30), "@R": (-.08, .27, 40), **eyes(1.25, 1.2), "mouth": {"s": (.7, 1, 2.4)}}, e_out), (.46, {"body": {"l": (0, 0, -.08), "r": (12, 0, 0)}, "arm.L": (-10, -50, 0), "arm.R": (-10, 50, 0), "head": (10, 0, 0), **eyes(1.2, 1.15)}, e_in), (.8, {"arm.L": (-10, -10, 0), "arm.R": (-10, 10, 0), **eyes(1.15, 1.1)})], N, hold=0)
    zerr = lambda s, h: {"body": {"l": (.02 * s, 0, h), "r": (4, 5 * s, 0)}, "hips": (0, 0, -14 * s), "spine": (4, 7 * s, 40 * s), "head": (-4, -6 * s, 44 * s), "arm.L": (66 if s > 0 else -30, -22, 0), "arm.R": (66 if s < 0 else -30, 22, 0), "fore.L": (-60 if s > 0 else -30, 0, 0), "fore.R": (-60 if s < 0 else -30, 0, 0), **eyes(1.2, 1.12)}
    act(arm, "abschuetteln", 2.0, [(0, {})] + [(.18 + i * .22, {**zerr((-1) ** i, .05 if i % 2 else -.045), **({"@L": (.03, .15, 14)} if i % 2 else {"@R": (.03, .16, 14)})}) for i in range(7)] + [(1.72, {"head": (6, 0, 0), "body": {"l": (0, 0, -.03)}}), (2.0, {})], N, hold=0)
    ub = lambda h=0, r=0, k=0: {"spine": (0, 0, 13), "head": (-4 + h, r, 36 + k), "hips": (0, 0, 5), **look(.012, .004)}
    act(arm, "schulter-loop", 4.0, [(0, ub()), (.9, ub(3, 3, 2)), (1.7, ub(-4, -2, 4)), (2.6, ub(2, -4, -2)), (4.0, ub())], N, blinks=(.7, 2.1, 3.4), hold=.5)
    act(arm, "achseln", 1.8, [(0, ub()), (.30, {**ub(-6, 9, 0), "arm.L": (-30, -34, 0), "arm.R": (-30, 34, 0), "fore.L": (-52, 0, 0), "fore.R": (-52, 0, 0), "body": {"l": (0, 0, .012)}}, e_over), (1.0, {**ub(-6, 9, 0), "arm.L": (-30, -34, 0), "arm.R": (-30, 34, 0), "fore.L": (-52, 0, 0), "fore.R": (-52, 0, 0), "body": {"l": (0, 0, .012)}}), (1.8, ub())], N, blinks=(1.1,), hold=.5)
    # Zielen: ein Fuss vor, tief in den Knien, Ellbogen raus wie ein Westernheld
    zl = lambda h=0, w=0: {"body": {"l": (0, .012, -.036 + h), "r": (5, 0, 0)}, "hips": (0, 0, -9), "spine": (4 + w, 0, 6), "head": (-7 - w, 0, 3), "arm.L": (-10 + 2 * w, -10, 0), "arm.R": (-10 - 2 * w, 10, 0), "fore.L": (-58 + 3 * w, 0, -12), "fore.R": (-58 - 3 * w, 0, 12), "@L": (.085, .095, 0), "@R": (-.070, .099, 10), **eyes(.86, 1.04)}
    act(arm, "ziel-loop", 2.4, [(0, zl()), (1.2, zl(.007, 1)), (2.4, zl())], N, blinks=(1.7,), hold=0)
    act(arm, "schuss", .34, [(0, {}), (.045, {"body": {"l": (0, .035, -.02), "r": (-9, 0, 0)}, "spine": (-6, 0, -5), "head": (7, 0, 3), "arm.L": (-24, -26, 0), "arm.R": (-24, 26, 0), "fore.L": (-20, 0, 0), "fore.R": (-20, 0, 0)}, e_out), (.34, {}, e_io)], N, hold=0)
    act(arm, "win", 2.2, [(0, {}), (.22, {"body": {"l": (0, 0, -.10), "r": (12, 0, 0)}, "arm.L": (40, 0, 0), "arm.R": (40, 0, 0)}), (.52, {"body": {"l": (0, 0, .30), "r": (-6, 0, 0)}, "arm.L": (-160, 0, 0), "arm.R": (-160, 0, 0), "head": (-16, 0, 0), "@L": (-.04, .33, 40), "@R": (.05, .36, 30), **happy}, e_out), (.80, {"body": {"l": (0, 0, -.09), "r": (8, 0, 0)}, "arm.L": (-120, 0, 0), "arm.R": (-120, 0, 0), **happy}, e_in), (1.1, {"arm.L": (-60, 10, 0), "arm.R": (-60, -10, 0), "fore.L": (-90, 0, 0), "fore.R": (-90, 0, 0), "head": (-10, 0, 0), **happy}, e_over), (2.2, {})], N, blinks=(1.3,))
    act(arm, "wave-loop", .9, [(0, {"arm.R": (0, 92, 0), "fore.R": (0, -18, 0), "head": (-8, -5, 0), **happy}), (.45, {"arm.R": (0, 100, 0), "fore.R": (0, 18, 0), "head": (-8, 0, 0), **happy}), (.9, {"arm.R": (0, 92, 0), "fore.R": (0, -18, 0), "head": (-8, -5, 0), **happy})], N, hold=0)
    set_pose(arm, {})

if __name__ == "__main__":
    reset(); arm, o = build_nilo(); anims(arm, o)
    import nilo_warten; nilo_warten.bew(arm, neutral(), SIT[0]); set_pose(arm, {}); export("nilo", [arm, o], True)
    nilo_warten.ausgeben()
    if "--preview" in sys.argv:
        SP = "/tmp/claude-0/s/401147757561/scratchpad/"
        preview(SP + "n1.png", (.9, -2.6, 1.15), (0, 0, .68), lens=62)
        set_pose(arm, {}); arm.animation_data.action = bpy.data.actions["run-loop"]; bpy.context.scene.frame_set(4); preview(SP + "n2.png", (-2.4, -1.4, 1.1), (0, 0, .65), lens=62)
