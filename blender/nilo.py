import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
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
def anims(arm):
    A = lambda n, d, f: action(arm, n, d, f)
    blinkf = lambda t, c=.5, w=.035: 1 - .92 * max(0, 1 - abs(t - c) / w)
    def idle(t):
        b = S(tw(t)); k = blinkf(t, .32) * blinkf(t, .80)
        return {"body": {"l": (0, 0, .008 * b - .004)}, "spine": (2 + 1.5 * b, 0, 0), "head": (-2 - 2.5 * S(tw(t) - .6), 3.5 * S(tw(t)), 5 * S(tw(t) - .4)), "arm.L": (4 * S(tw(t) - .5), 8 + 3 * b, 0), "arm.R": (-4 * S(tw(t) - .5), -8 - 3 * b, 0), "fore.L": (-16, 0, 0), "fore.R": (-16, 0, 0), "key": (0, 360 * t, 0), "eye.L": {"s": (1, 1, k)}, "eye.R": {"s": (1, 1, k)}, "thigh.L": (-3 - 1.5 * b, -4, 0), "thigh.R": (-3 - 1.5 * b, 4, 0), "shin.L": (6 + 2 * b, 0, 0), "shin.R": (6 + 2 * b, 0, 0), "foot.L": (-3, 4, 10), "foot.R": (-3, -4, -10)}
    A("idle-loop", 2.8, idle)
    def loco(sw, knee, lean, bob, arms, elbow, twist, lift):
        def f(t):
            a = tw(t); p = {}
            for n, ph, s in ((".L", 0, 1), (".R", PI, -1)):
                x = a + ph; fwd = S(x)                                # +1 = Bein vorn
                p["thigh" + n] = (-sw * fwd - lift, 0, 0); p["shin" + n] = (knee * max(0, C(x)) ** 1.2 + 10 + 10 * max(0, -fwd), 0, 0); p["foot" + n] = (14 * -fwd + 12 * max(0, C(x)), 0, 0)
                p["arm" + n] = (arms * fwd, s * -6, s * 8); p["fore" + n] = (-elbow - 16 * -fwd, 0, 0)
            p["body"] = {"l": (0, 0, bob * abs(C(a + .5)) - bob * .55), "r": (lean, 3.5 * S(a), 0)}; p["hips"] = (0, 0, twist * S(a)); p["spine"] = (2, 0, -twist * 1.8 * S(a)); p["head"] = (-lean * .8 + 3 * S(2 * a - .8), -3 * S(a - .5), twist * .8 * S(a)); p["key"] = (0, 360 * t, 0); return p
        return f
    A("walk-loop", .72, loco(30, 42, 4, .030, 28, 22, 6, 4)); A("run-loop", .46, loco(56, 88, 15, .085, 62, 72, 10, 16))
    tuck = {"thigh.L": (-95, 0, 0), "thigh.R": (-95, 0, 0), "shin.L": (115, 0, 0), "shin.R": (115, 0, 0), "arm.L": (-60, 0, 0), "arm.R": (-60, 0, 0), "fore.L": (-70, 0, 0), "fore.R": (-70, 0, 0), "spine": (18, 0, 0), "head": (14, 0, 0)}
    up = {"arm.L": (-150, -8, 0), "arm.R": (-35, 30, 0), "fore.L": (-15, 0, 0), "fore.R": (-50, 0, 0), "thigh.L": (-62, 0, 0), "thigh.R": (20, 0, 0), "shin.L": (75, 0, 0), "shin.R": (30, 0, 0), "spine": (-4, 0, -8), "head": (-14, 0, 6), "foot.R": (30, 0, 0)}
    crouch = {"body": {"l": (0, 0, -.10), "s": (1, 1, 1), "r": (14, 0, 0)}, "thigh.L": (-58, 0, 0), "thigh.R": (-58, 0, 0), "shin.L": (88, 0, 0), "shin.R": (88, 0, 0), "foot.L": (-34, 0, 0), "foot.R": (-34, 0, 0), "arm.L": (45, -25, 0), "arm.R": (45, 25, 0), "head": (-8, 0, 0)}
    fall = {"arm.L": (-20, -88, 0), "arm.R": (-20, 88, 0), "fore.L": (-22, 0, 0), "fore.R": (-22, 0, 0), "thigh.L": (-38, -8, 0), "thigh.R": (-8, 8, 0), "shin.L": (48, 0, 0), "shin.R": (36, 0, 0), "spine": (8, 0, 0), "head": (12, 0, 0), "foot.L": (15, 0, 0), "foot.R": (25, 0, 0)}
    A("jump", .40, lambda t: keys(t, [(0, blend(crouch, up, .35)), (.25, up), (1, blend(up, fall, .35))]))
    A("fall-loop", .5, lambda t: blend(fall, {**fall, "arm.L": (-20, -108, 0), "arm.R": (-20, 108, 0), "thigh.L": (-28, -8, 0), "thigh.R": (-20, 8, 0)}, .5 + .5 * S(tw(t))))
    def flip(t):
        p = blend(up, tuck, ease(t / .25)) if t < .6 else blend(tuck, fall, ease((t - .6) / .4)); q = dict(p); q["body"] = {"r": (360 * ease(t * 1.12), 0, 0)}; return q
    A("jump2", .52, flip)
    star = {"arm.L": (0, -125, 0), "arm.R": (0, 125, 0), "thigh.L": (0, -38, 0), "thigh.R": (0, 38, 0), "spine": (-10, 0, 0), "head": (-14, 0, 0)}
    def spin(t):
        p = blend(up, tuck, ease(t / .2)) if t < .5 else blend(tuck, star, ease((t - .5) / .22)) if t < .8 else blend(star, fall, ease((t - .8) / .2)); q = dict(p); q["body"] = {"r": (0, 0, 0) if t <= 0 else (-360 * ease(t * 1.25), 0, 720 * ease(t * 1.1))}; return q
    A("jump3", .80, spin)
    A("land", .30, lambda t: keys(t, [(0, blend(fall, crouch, .6)), (.25, crouch), (.7, {"body": {"l": (0, 0, .012)}, "arm.L": (0, -14, 0), "arm.R": (0, 14, 0)}), (1, idle(0))]))
    def hover(t):
        a = tw(t); p = {"arm.L": (-172, -22, 0), "arm.R": (-172, 22, 0), "fore.L": (-20, 42, 0), "fore.R": (-20, -42, 0), "body": {"l": (0, 0, .018 * S(a)), "r": (6, 4 * S(a), 0)}, "head": (-4, 0, 0), "key": (0, 720 * t, 0)}
        for n, ph in ((".L", 0), (".R", PI)): p["thigh" + n] = (-22 + 24 * S(a + ph), 0, 0); p["shin" + n] = (42 + 24 * S(a + ph + 1), 0, 0); p["foot" + n] = (30, 0, 0)
        return p
    A("hover-loop", .28, hover)
    w0 = {"spine": (-6, 0, -34), "head": (0, 0, 28), "arm.R": (70, 70, 0), "fore.R": (-80, 0, 0), "arm.L": (-60, -20, 0), "hips": (0, 0, -8), "thigh.L": (-28, 0, 0), "thigh.R": (18, 0, 0), "shin.L": (20, 0, 0), "shin.R": (14, 0, 0)}
    w1 = {"spine": (18, 0, 42), "head": (-12, 0, -34), "arm.R": (-105, 6, 20), "fore.R": (-6, 0, 0), "arm.L": (48, -28, 0), "hips": (0, 0, 12), "thigh.L": (-34, 0, 0), "thigh.R": (28, 0, 0), "shin.L": (30, 0, 0), "shin.R": (18, 0, 0)}
    A("throw", .36, lambda t: keys(t, [(0, w0), (.12, w0), (.40, w1), (.7, w1), (1, idle(0))]))
    A("pound_start", .24, lambda t: {**blend(up, tuck, ease(t * 3)), "body": {"r": (360 * ease(t), 0, 0)}})
    pd = {"body": {"r": (0, 0, 0)}, "thigh.L": (-88, -10, 0), "thigh.R": (-88, 10, 0), "shin.L": (30, 0, 0), "shin.R": (30, 0, 0), "arm.L": (-150, -28, 0), "arm.R": (-150, 28, 0), "head": (16, 0, 0), "spine": (8, 0, 0)}
    A("pound-loop", .2, lambda t: {**pd, "head": (16, 3 * S(tw(t)), 0)})
    A("pound_land", .42, lambda t: keys(t, [(0, {**pd, "body": {"l": (0, 0, -.27)}}), (.45, {**pd, "body": {"l": (0, 0, -.25)}, "arm.L": (-60, -70, 0), "arm.R": (-60, 70, 0)}), (1, idle(0))]))
    ds = {"body": {"l": (0, 0, -.16), "r": (52, 0, 0)}, "head": (-46, 0, 0), "arm.L": (75, -16, 0), "arm.R": (75, 16, 0), "fore.L": (-10, 0, 0), "fore.R": (-10, 0, 0), "thigh.L": (-42, 0, 0), "thigh.R": (22, 0, 0), "shin.L": (72, 0, 0), "shin.R": (24, 0, 0), "foot.R": (30, 0, 0)}
    A("dash-loop", .3, lambda t: {**ds, "arm.L": (75 + 6 * S(tw(t)), -16, 0), "arm.R": (75 - 6 * S(tw(t)), 16, 0)})
    ws = {"body": {"r": (-10, 0, 0)}, "arm.L": (-140, -18, 0), "arm.R": (-60, 26, 0), "fore.L": (-22, 0, 0), "fore.R": (-60, 0, 0), "thigh.L": (-58, 0, 0), "thigh.R": (-20, 0, 0), "shin.L": (70, 0, 0), "shin.R": (48, 0, 0), "head": (-6, 0, 38)}
    A("wall-loop", .4, lambda t: {**ws, "head": (-6, 2 * S(tw(t)), 38)})
    A("hurt", .5, lambda t: {"body": {"r": (-28 * (1 - t), 0, 0)}, "arm.L": (-40, -85 + 20 * S(tw(t) * 2), 0), "arm.R": (-40, 85 + 20 * S(tw(t) * 2), 0), "thigh.L": (-48, -10, 0), "thigh.R": (-30, 10, 0), "shin.L": (30, 0, 0), "shin.R": (40, 0, 0), "head": (-14, 8 * S(tw(t) * 2), 0), "eye.L": {"s": (1.2, 1, .3)}, "eye.R": {"s": (1.2, 1, .3)}, "mouth": {"s": (.6, 1, 2)}})
    ch = {"body": {"l": (0, 0, .0)}, "arm.L": (-155, -30, 0), "arm.R": (-155, 30, 0), "fore.L": (-12, 0, 0), "fore.R": (-12, 0, 0), "head": (-22, 0, 0), "spine": (-8, 0, 0), "eye.L": {"s": (1.15, 1, .42)}, "eye.R": {"s": (1.15, 1, .42)}, "mouth": {"s": (1.5, 1, 1.6)}, "thigh.L": (0, -8, 0), "thigh.R": (0, 8, 0)}
    def win(t):
        if t < .16: return blend(idle(0), crouch, ease(t / .16))
        if t < .46:
            k = (t - .16) / .30; p = dict(blend(crouch, {**ch, "thigh.L": (-70, 0, 0), "shin.L": (80, 0, 0)}, ease(k * 2.5))); p["body"] = {"l": (0, 0, .62 * 4 * k * (1 - k)), "r": (0, 0, 360 * ease(k))}; return p
        if t < .56: return blend({**crouch}, ch, ease((t - .46) / .10))
        k = (t - .56) / .44; p = dict(ch); p["head"] = (-22, 6 * S(k * tw(1.5)), 0); p["body"] = {"l": (0, 0, .02 * abs(S(k * tw(1.5))))}; return p
    A("win", 2.2, win)
    closed = {"eye.L": {"s": (1.1, 1, .1)}, "eye.R": {"s": (1.1, 1, .1)}}
    lie = {"body": {"l": (0, .1, -.37), "r": (-84, 0, 0)}, "arm.L": (0, -52, 0), "arm.R": (0, 42, 0), "thigh.L": (-5, -10, 0), "thigh.R": (-12, 12, 0), "shin.R": (16, 0, 0), "head": (6, 12, 0), **closed}
    sit = {"body": {"l": (0, 0, -.27), "r": (-6, 0, 0)}, "thigh.L": (-86, -12, 0), "thigh.R": (-86, 12, 0), "shin.L": (14, 0, 0), "shin.R": (14, 0, 0), "arm.L": (32, -14, 0), "arm.R": (32, 14, 0), "head": (4, 0, 0)}
    A("sleep-loop", 3., lambda t: {**lie, "spine": (1.5 * S(tw(t)), 0, 0)})
    shake = lambda k: {**sit, "head": (0, 0, 24 * S(k * tw(3)))}
    def wake(t):
        if t < .30: return {**lie, "eye.L": {"s": (1, 1, .1 + .5 * (S(t * 60) > .2) * (t > .12))}, "eye.R": {"s": (1, 1, .1 + .5 * (S(t * 60) > .2) * (t > .12))}}
        if t < .46: return blend({**lie, "eye.L": {}, "eye.R": {}}, sit, ease((t - .30) / .16))
        if t < .68: return shake((t - .46) / .22) if t < .60 else sit
        if t < .82: return blend(sit, crouch, ease((t - .68) / .14))
        return blend(crouch, idle(0), ease((t - .82) / .18))
    A("wake", 4.2, wake)
    A("sit-loop", 3., lambda t: {**sit, "thigh.L": (-86 , -8, 0), "shin.L": (55 + 22 * S(tw(t)), 0, 0), "shin.R": (55 - 22 * S(tw(t)), 0, 0), "head": (-6, 5 * S(tw(t)), 0), "spine": (4, 0, 0)})
    A("look-loop", 3., lambda t: {**idle(t), "head": (-26 + 2 * S(tw(t)), 5, 0), "arm.R": (-38, 12, 0), "fore.R": (-95, 0, -20), "arm.L": (-34, -12, 0), "fore.L": (-92, 0, 20), "spine": (-5, 0, 0), "eye.L": {"s": (1.12, 1, 1.12)}, "eye.R": {"s": (1.12, 1, 1.12)}})
    A("wave-loop", .9, lambda t: {**idle(0), "arm.R": (0, 142 + 5 * S(tw(t)), 0), "fore.R": (0, 26 * S(tw(t)), 0), "spine": (-3, -4, 0), "head": (-10, -6 + 4 * S(tw(t)), 0), "mouth": {"s": (1.5, 1, 1.6)}, "body": {"l": (0, 0, .015 * abs(S(tw(t))))}})
    set_pose(arm, {})

if __name__ == "__main__":
    reset(); arm, o = build_nilo(); anims(arm); export("nilo", [arm, o], True)
    if "--preview" in sys.argv:
        SP = "/tmp/claude-0/s/401147757561/scratchpad/"
        preview(SP + "n1.png", (.9, -2.6, 1.15), (0, 0, .68), lens=62)
        set_pose(arm, {}); arm.animation_data.action = bpy.data.actions["run-loop"]; bpy.context.scene.frame_set(4); preview(SP + "n2.png", (-2.4, -1.4, 1.1), (0, 0, .65), lens=62)
