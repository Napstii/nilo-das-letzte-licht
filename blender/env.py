import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
S, C, PI = math.sin, math.cos, math.pi
def M(n):
    return {"island": lambda: mat("m_island", (.35, .5, .2), 0, .9), "wood": lambda: mat("m_wood", (.45, .28, .15), 0, .75), "brick": lambda: mat("m_brick", (.75, .68, .55), 0, .85), "rock": lambda: mat("m_rock", (.6, .5, .4), 0, .9),
            "white": lambda: mat("m_plaster", (.90, .86, .78), 0, .6), "red": lambda: mat("m_red", (.62, .09, .05), 0, .45), "brass": lambda: mat("m_brass", (.83, .53, .22), 1, .3), "iron": lambda: mat("m_iron", (.10, .13, .15), .8, .45),
            "leaf": lambda: mat("m_leaf", (.4, .6, .2), 0, .7), "bark": lambda: mat("m_bark", (.30, .19, .12), 0, .95), "crystal": lambda: mat("m_crystal", (.25, .85, .95), 0, .12, .6), "memory": lambda: mat("m_memory", (1., .70, .30), 0, .1, 1.6),
            "glass": lambda: mat("m_glass", (1., .75, .40), 0, .15, .5), "window": lambda: mat("m_window", (.10, .16, .20), .2, .08), "cap": lambda: mat("m_cap", (.85, .16, .07), 0, .3, 0, .6), "stem": lambda: mat("m_stem", (.90, .82, .66), 0, .7), "gold": lambda: mat("m_gold", (1., .68, .16), 1, .2, .25),
            "cloth": lambda: mat("m_cloth", (.88, .80, .64), 0, .9), "petal": lambda: mat("m_petal", (1, .85, .5), 0, .7), "green": lambda: mat("m_green", (.25, .45, .12), 0, .8), "dark": lambda: mat("g_body", (.075, .045, .12), 0, .42), "horn": lambda: mat("g_horn", (.45, .30, .55), 0, .35), "eye": lambda: mat("g_eye", (.95, .95, .85), 0, .15, .8), "pupil": lambda: mat("g_pupil", (.02, .01, .03), 0, .1), "felt": lambda: mat("t_felt", (.42, .27, .40), 0, .95), "felt2": lambda: mat("t_patch", (.70, .46, .14), 0, .95), "thread": lambda: mat("t_thread", (.90, .84, .70), 0, .9), "tin": lambda: mat("t_tin", (.55, .54, .52), 1, .38), "bred": lambda: mat("t_red", (.62, .10, .05), 0, .3), "bblue": lambda: mat("t_blue", (.08, .22, .38), 0, .3), "bblack": lambda: mat("t_black", (.03, .03, .035), 0, .25), "mustard": lambda: mat("t_mustard", (.80, .47, .08), 0, .35), "paper": lambda: mat("t_paper", (.90, .85, .70), 0, .9), "ink": lambda: mat("t_ink", (.05, .06, .14), 0, .7), "foam": lambda: mat("m_white", (.95, .95, .95), 0, .6)}[n]()

def island(i, L):
    rf = lc.outline(i); n = 144 if i["rx"] > 12 else 96; seed = i["seed"]; sandy = i["sand"] > .5
    tr = 16 if i["rx"] > 12 else 9; depth = i["y"] + 4 if i["name"] != "huegel" else 3.6
    prof = [(k / tr * .965, 0) for k in range(1, tr + 1)] + ([(1.0, -.12)] if sandy else [(.99, -.10), (1.004, -.30), (.995, -.52), (.965, -.66)])
    steps = max(5, int(depth / 1.1)); z0 = .9 if not sandy else .5
    prof += [(lc.side_scale(i, z0 + (depth - z0) * k / steps), -(z0 + (depth - z0) * k / steps)) for k in range(steps + 1)]
    v, f, kind = [Vector((0, 0, 0))], [], [0]
    off = Vector((seed * 11.3, seed * 5.7, 0))
    for j, (r, z) in enumerate(prof):
        for k in range(n):
            a = math.tau * k / n; R = r * rf(a); x, y = C(a) * R * i["rx"], -S(a) * R * i["rz"]; q = Vector((x, y, z)) ; zz = z
            if j < tr:                                          # sanfte Kuppen, am Rand flach
                e = 1 - ease((r - .55) / .4); zz += noise.noise(q * .16 + off) * .28 * e + noise.noise(q * .55 + off) * .05
            elif sandy: zz += noise.noise(q * .4 + off) * .10
            elif z < -.6:                                       # Fels: Schichtstufen + Brocken
                nrmv = Vector((C(a), -S(a), 0)); w = min(1, (-z - .6) / 1.2)
                d = noise.fractal(Vector((x * .20, y * .20, z * .34)) + off, 1, 2.1, 4) * 1.5 + (abs(noise.noise(Vector((x * .5, y * .5, z * .22)) + off)) - .2) * 1.3 + .22 * S(z * 3.1 + 2 * noise.noise(q * .2))
                q2 = nrmv * d * w * min(1.0, i["rx"] / 9); x += q2.x; y += q2.y
            else: zz += noise.noise(q * .9 + off) * .09
            v.append(Vector((x, y, zz))); kind.append(j)
    for k in range(n): f.append([0, 1 + (k + 1) % n, 1 + k])
    for j in range(len(prof) - 1):
        for k in range(n): a, b = 1 + j * n + k, 1 + j * n + (k + 1) % n; f.append([a, b, b + n, a + n])
    o = obj("island_" + i["name"], v, f, M("island")); weld(o, 1e-4)
    top = max(o.data.polygons, key=lambda q: q.center.z)
    if top.normal.z < 0: o.data.flip_normals()
    segs = [(Vector(a), Vector(b)) for p in L["paths"] for a, b in zip(p, p[1:])]
    def mask(vt):
        g = Vector((vt.co.x + i["x"], -vt.co.y + i["z"])); d = 99
        for a, b in segs: t = max(0, min(1, (g - a).dot(b - a) / (b - a).length_squared)); d = min(d, (g - a.lerp(b, t)).length)
        p = 1 - ease((d + noise.noise(vt.co * .7) * .7 - .65) / .8) if vt.co.z > -.2 else 0
        rr = math.hypot(vt.co.x / i["rx"], vt.co.y / i["rz"]); s = (ease((rr + .22 * noise.noise(vt.co * .25 + off) - .40) / .16) if sandy else 0)
        if i["name"] == "huegel": p = 0
        return (s, p)
    bake_ao(o, rays=24, dist=3.0, mask=mask, power=1.0); o.name = "island_" + i["name"] + "-col"; export("island_" + i["name"], [o])

def rocks():
    for k in range(3):
        o = sphere("rock", (0, 0, .3), (.9, .7, .6), M("rock"), 20, 14); displace(o, .42, .9, k + 3); displace(o, .10, 3.2, k + 9)
        for v in o.data.vertices: v.co.z = max(v.co.z, -.15)
        bake_ao(o, ground=0.0, dist=.9); export(f"rock{k}", [o])
def leafblobs(blobs, per, size, seed):
    r = random.Random(seed); v, f, uv, nr, ao = [], [], [], [], []; top = max(b[0][2] + b[1] for b in blobs); lo = min(b[0][2] - b[1] for b in blobs)
    for c, R in blobs:
        c = Vector(c)
        for i in range(int(per * R * R)):
            z = 1 - 2 * (i + .5) / int(per * R * R); a = i * 2.39996 + r.random(); q = math.sqrt(1 - z * z); d = Vector((q * C(a), q * S(a), z * .86)); p = c + d * R * r.uniform(.74, .98)
            t = d.orthogonal().normalized(); t = Quaternion(d, r.random() * math.tau) @ t; b = d.cross(t); tilt = Quaternion(t, r.uniform(-.7, .7)); b = tilt @ b; s = size * r.uniform(.75, 1.2)
            j = len(v); v += [p - t * s - b * s, p + t * s - b * s, p + t * s + b * s, p - t * s + b * s]; f.append([j, j + 1, j + 2, j + 3]); uv += [(0, 0), (1, 0), (1, 1), (0, 1)]
            for w in v[-4:]:
                n = ((w - c).normalized() + Vector((0, 0, .35))).normalized(); nr.append(n); inside = max(0, max(1 - (w - Vector(c2)).length / R2 for c2, R2 in blobs)); ao.append((max(.25, min(1, .45 + .6 * (w.z - lo) / (top - lo) - inside * .9)), r.random() * .0 + (w.z - lo) / (top - lo), 0, 1))
    o = obj("leaves", v, f, M("leaf"), uvs=uv); o.data.normals_split_custom_set_from_vertices(nr)
    ca = o.data.color_attributes.new("Color", "BYTE_COLOR", "POINT"); o.data.color_attributes.active_color = ca
    for i, a in enumerate(ao): ca.data[i].color = a
    return o
def trees():
    for k, (h, blobs) in enumerate((
        (2.6, [((0, 0, 3.6), 1.35), ((1.0, .2, 3.0), .95), ((-.95, .35, 3.1), 1.0), ((.1, -.95, 3.0), .95), ((.2, .7, 4.3), .95)]),
        (3.4, [((0, 0, 4.7), 1.2), ((.8, .1, 4.0), .9), ((-.7, -.4, 3.8), .85), ((-.1, .4, 5.6), .85)]),
        (1.6, [((0, 0, 2.3), 1.0), ((.75, .3, 1.9), .75), ((-.6, .4, 2.0), .7)]))):
        r = random.Random(k); b = [(r.uniform(-.12, .12) * t, r.uniform(-.12, .12) * t, h * 1.25 * t) for t in [q / 6 for q in range(7)]]; b[0] = (0, 0, -.2)
        tr = tube("trunk", b, [.36, .24, .19, .17, .15, .13, .08], M("bark"), 10); parts = [tr]
        for c, R in blobs[1:4]: parts.append(tube("br", [(0, 0, h * .72), Vector(c) * .5 + Vector((0, 0, h * .42)), c], [.10, .07, .04], M("bark"), 6))
        for a in range(5): parts.append(tube("rt", [(0, 0, .30), (C(a * 1.26) * .30, S(a * 1.26) * .30, .08), (C(a * 1.26) * .62, S(a * 1.26) * .62, -.10)], [.13, .10, .04], M("bark"), 6))
        t = join(parts, "trunk"); bake_ao(t, ground=0.0, dist=.8); lv = leafblobs(blobs, 24, .52, k + 5); export(f"tree{k}", [t, lv])
    lv = leafblobs([((0, 0, .38), .62), ((.5, .1, .28), .45), ((-.4, .25, .3), .48)], 52, .34, 31); export("bush", [lv])
def plants():
    r = random.Random(4); v, f, ao = [], [], []
    for k in range(6):
        a = r.random() * math.tau; R = r.uniform(0, .16); c = Vector((C(a) * R, S(a) * R, 0)); d = Vector((C(a * 3 + k), S(a * 3 + k), 0)); s = d.cross(Vector((0, 0, 1))); h = r.uniform(.26, .46); w = r.uniform(.018, .028); b = r.uniform(.05, .17); j = len(v)
        v += [c - s * w, c + s * w, c + d * b * .3 + s * w * .8 + Vector((0, 0, h * .55)), c + d * b * .3 - s * w * .8 + Vector((0, 0, h * .55)), c + d * b + Vector((0, 0, h))]; f += [[j, j + 1, j + 2, j + 3], [j + 3, j + 2, j + 4]]; ao += [0, 0, .55, .55, 1]
    o = obj("tuft", v, f, M("green")); ca = o.data.color_attributes.new("Color", "BYTE_COLOR", "POINT"); o.data.color_attributes.active_color = ca
    o.data.normals_split_custom_set_from_vertices([(0, 0, 1)] * len(v))
    for i, a in enumerate(ao): ca.data[i].color = (a, a, a, 1)
    export("tuft", [o])
    ps = [tube("st", [(0, 0, 0), (.02, 0, .2), (0, .02, .36)], [.012, .010, .008], M("green"), 5)]
    for k in range(6): a = k * PI / 3; ps.append(sphere("p", (C(a) * .062, S(a) * .062 + .02, .375), (.050, .032, .014), M("petal"), 6, 3, Euler((0, -.35, a))))
    ps.append(sphere("c", (0, .02, .385), (.032, .032, .022), M("gold"), 8, 5)); o = join(ps, "flower"); bake_ao(o, rays=10, dist=.2); export("flower", [o])
def apply_curve(o):
    me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); bpy.data.objects.remove(o); t = bpy.data.objects.new("tx", me); bpy.context.scene.collection.objects.link(t); bpy.context.view_layer.update()
def big_button(R, m, at, holes=4):
    """Mantelknopf: Wulstrand, vertiefte Mitte, dunkle Loecher mit Garnkreuz"""
    h = R * .15; ps = [lathe("bt", [(0, 0), (R * .90, 0), (R * .98, h * .4), (R, h * .8), (R * .97, h * 1.25), (R * .88, h * 1.38), (R * .78, h * 1.25), (R * .70, h * .95), (R * .60, h * .88), (0, h * .92)], m, 48 if R > .5 else 24)]
    if holes:
        q = R * .19
        for x, y in ((-q, -q), (q, -q), (q, q), (-q, q)): ps.append(lathe("ho", [(0, h * .93), (R * .095, h * .935), (R * .125, h * .99), (R * .14, h * .90)], M("ink"), 14)); ps[-1].data.transform(Matrix.Translation((x, y, 0)))
        if R > .1: ps += [tube("th", [(-q, -q, h * .9), (0, 0, h * 1.25), (q, q, h * .9)], R * .035, M("thread"), 6), tube("th", [(q, -q, h * .9), (0, 0, h * 1.32), (-q, q, h * .9)], R * .035, M("thread"), 6)]
    o = join(ps, "button"); o.data.transform(Matrix.Translation(at)); return o
def items():
    """Miras fuenf Sachen"""
    w, b, t = M("wood"), M("brass"), M("tin")
    o = join([lathe("g", [(0, 0), (.09, 0), (.12, .05), (.10, .16), (.125, .28), (.10, .40), (.06, .44)], M("bred"), 12), lathe("tp", [(.118, .15), (.124, .16), (.128, .26), (.122, .27)], M("bblue"), 16), tube("sh", [(0, 0, .42), (0, 0, .92)], .035, t, 10), box("tip", (0, 0, .97), (.10, .02, .12), t, .006, 1)], "item1"); o.data.transform(Matrix.Translation((0, 0, -.5)))
    v = lathe("m", [(.16, 0), (.17, .02), (.16, .16), (.15, .18), (.21, .32), (.23, .50), (.20, .66), (.11, .76), (0, .79)], M("bred"), 24); v.data.transform(Matrix.Diagonal((1, .45, 1, 1)))
    o2 = join([v, tube("th", [(.17, 0, .30), (.29, 0, .40), (.32, 0, .52)], [.075, .08, .05], M("bred"), 12)] + [torus("cf", (0, 0, z), .165, .022, M("paper"), 24, 6) for z in (.02, .06, .10, .14)], "item2")
    for q in o2.data.vertices:
        if q.co.z < .17 and abs(q.co.y) > .075: q.co.y *= .5
    o2.data.transform(Matrix.Translation((0, 0, -.4)))
    o3 = join([box("cv", (0, 0, 0), (.56, .10, .74), M("bblue"), .02), box("pg", (.02, 0, 0), (.56, .075, .70), M("paper"), .005, 1), box("lb", (0, -.052, .12), (.32, .006, .18), M("paper"), .002, 1), tube("bd", [(.17, -.056, -.37), (.17, -.056, .37)], .010, M("bred"), 6)] + [sphere("st", (x, -.056, z), (.018, .004, .018), M("ink"), 6, 4) for x, z in ((-.10, .15), (-.03, .09), (.05, .16), (.10, .10))], "item3")
    o4 = obj("pp", [(x * .33, .03 * S(x * 2.5 + z), z * .25) for z in (-1, -.5, 0, .5, 1) for x in (-1, -.6, -.2, .2, .6, 1)], [[j * 6 + i, j * 6 + i + 1, j * 6 + i + 7, j * 6 + i + 6] for j in range(4) for i in range(5)], M("paper")); mod(o4, "SOLIDIFY", thickness=.012); o4 = join([o4, box("tp", (0, 0, .25), (.20, .03, .10), M("mustard"), .003, 1)] + [tube("ln", [(-.24 + .06 * i, .03 * S((-.24 + .06 * i) * 7.5 + z * 4) - .016, z + .012 * S(i * 2.6 + z * 9)) for i in range(n)], .007, M("ink"), 5) for z, n in ((.10, 9), (0, 8), (-.10, 5))], "item4")
    o5 = join([lathe("th", [(0, 0), (.16, 0), (.175, .03), (.175, .52), (.15, .58), (.12, .61)], M("bred"), 28), torus("r", (0, 0, .10), .176, .012, t, 28, 6), torus("r", (0, 0, .47), .176, .012, t, 28, 6), lathe("cp", [(.13, .60), (.14, .62), (.13, .80), (.11, .82), (0, .82)], t, 28), tube("hn", [(.16, 0, .46), (.27, 0, .42), (.27, 0, .20), (.16, 0, .16)], .018, t, 8)], "item5"); o5.data.transform(Matrix.Translation((0, 0, -.4)))
    for i, x in enumerate((o, o2, o3, o4, o5)): bake_ao(x, dist=.3); wear(x); x.name = f"item{i+1}"; export(f"item{i+1}", [x])
def props():
    w, b, i = M("wood"), M("brass"), M("iron")
    # Kiste
    ps = [box("c", (0, 0, .5), (.92, .92, .92), w, .03)]
    for x in (-1, 1):
        for y in (-1, 1): ps.append(box("e", (x * .45, y * .45, .5), (.13, .13, 1.0), w, .02))
        for z in (.06, .94): ps += [box("e", (x * .45, 0, z), (.12, .84, .12), w, .02), box("e", (0, x * .45, z), (.84, .12, .12), w, .02)]
        for y in (-1, 1):
            for z in (.05, .95): ps.append(box("k", (x * .46, y * .46, z), (.17, .17, .17), b, .03))
    o = join(ps, "crate"); bake_ao(o, ground=0.0, dist=.5); export("crate", [o])
    # Sprungkissen: Polster mit Knopfheftung auf einer Matratzenfeder
    st = join([tube("coil", [(C(q * .42) * (.50 - .10 * S(q / 62 * PI)), S(q * .42) * (.50 - .10 * S(q / 62 * PI)), .06 + .62 * q / 62) for q in range(63)], .035, M("tin"), 8), lathe("bs", [(0, 0), (.66, 0), (.66, .06), (.60, .09), (0, .09)], w, 28)], "stem")
    v = lathe("cap", [(0, .66), (.80, .66), (.98, .72), (1.05, .84), (.98, .97), (.80, 1.05), (.55, 1.10), (.28, 1.09), (.10, 1.04), (.0, 1.02)], M("bred"), 48)
    for q in v.data.vertices:
        r = math.hypot(q.co.x, q.co.y); a = math.atan2(q.co.y, q.co.x)
        if q.co.z > .9: q.co.z += .035 * abs(S(a * 4)) * min(1, r * 2.2) * (1 - r * .5)
    v.data.update(); ps = [v, torus("pp", (0, 0, .845), 1.045, .03, M("mustard"), 48, 8), big_button(.16, M("mustard"), (0, 0, 1.045))]; c = join(ps, "cap"); bake_ao(st, [c], ground=0.0, dist=.8); bake_ao(c, [st], ground=0.0, dist=.6); export("spring", [st, c])
    # Plattformen
    ps = [box("p", (0, 0, -.14), (2.9, 2.9, .28), w, .06), box("r1", (0, 1.42, -.15), (3.1, .22, .40), b, .05), box("r2", (0, -1.42, -.15), (3.1, .22, .40), b, .05), box("r3", (1.42, 0, -.15), (.22, 2.8, .40), b, .05), box("r4", (-1.42, 0, -.15), (.22, 2.8, .40), b, .05), lathe("c", [(0, -1.0), (.30, -.85), (.55, -.5), (.75, -.28)], i, 24), torus("t", (0, 0, -.62), .47, .05, b)]
    ps.append(sphere("g", (0, 0, -.98), .2, M("glass"), 16, 10)); o = join(ps, "platform"); bake_ao(o, dist=.8); export("platform", [o])
    for nm, m in (("button_red", "bred"), ("button_blue", "bblue")): o = big_button(1.45, M(m), (0, 0, -.20)); o.name = nm; bake_ao(o, dist=.8); wear(o); export(nm, [o])
    o = big_button(.24, M("gold"), (0, 0, 0)); o.data.transform(Matrix.Translation((0, .02, 0)) @ Matrix.Rotation(PI / 2, 4, "X")); o.name = "coin"; bake_ao(o, dist=.2); export("coin", [o])
    # Bauklotz, Bleistift, Garnrolle, Dominostein (Nilo ist nur 45 cm gross)
    for k, (m, g) in enumerate((("bred", "M"), ("bblue", "I"), ("mustard", "R"), ("green", "A"))):
        cu = box("cube", (0, 0, 1.0), (2, 2, 2), M("paper"), .10, 3); ps = [cu]
        for f in range(4):
            q = Matrix.Rotation(f * PI / 2, 4, "Z"); fr = [box("fr", (x, -1.0, 1 + z), sz, M(m), .015, 1) for x, z, sz in ((-.78, 0, (.12, .05, 1.68)), (.78, 0, (.12, .05, 1.68)), (0, .78, (1.6, .05, .12)), (0, -.78, (1.6, .05, .12)))]
            tc = bpy.data.curves.new("t", "FONT"); tc.body = g; tc.font = bpy.data.fonts.load(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "fonts", "LilitaOne.ttf"), check_existing=True); tc.size = 1.45; tc.extrude = .03; tc.align_x = "CENTER"; tc.align_y = "CENTER"; tc.resolution_u = 3; to = bpy.data.objects.new("t", tc); bpy.context.scene.collection.objects.link(to); apply_curve(to); tx = bpy.context.scene.collection.objects["tx"]; tx.data.materials.clear(); tx.data.materials.append(M(m)); tx.data.transform(Matrix.Translation((0, -1.0, 1.0)) @ Matrix.Rotation(PI / 2, 4, "X")); fr.append(tx); tx.name = "letter"
            for x in fr: x.data.transform(q); ps.append(x)
        o = join(ps, "block"); bake_ao(o, ground=0., dist=.7, rays=16); wear(o); o.name = f"block{k}-col"; export(f"block{k}", [o])
    L6 = 9.; ps = [lathe("bd", [(0, 0), (.42, 0), (.42, L6 - 1.6)], M("mustard"), 6), lathe("wd", [(.42, L6 - 1.6), (.16, L6 - .45)], M("paper"), 6), lathe("ld", [(.16, L6 - .45), (0, L6)], M("ink"), 6), lathe("fr", [(.43, .02), (.45, .05), (.45, .60), (.43, .63)], M("tin"), 24), lathe("er", [(0, -.5), (.34, -.48), (.40, -.35), (.40, .05)], M("bred"), 24)]
    for x in ps[:3]: x.data.shade_flat()
    o = join(ps, "pencil"); o.data.transform(Matrix.Translation((0, L6 / 2, -.36)) @ Matrix.Rotation(PI / 2, 4, "X") @ Matrix.Rotation(PI / 6, 4, "Z")); bake_ao(o, dist=.6); wear(o); o.name = "pencil-col"; export("pencil", [o])
    ps = [lathe("a", [(0, 0), (.85, 0), (.85, .16), (.50, .28), (.42, .30)], w, 32), lathe("b", [(.42, 1.5), (.50, 1.52), (.85, 1.64), (.85, 1.8), (.16, 1.8), (.16, 1.6), (0, 1.6)], w, 32), lathe("y", [(.42, .28)] + [(.66 + .028 * abs(S(q * PI / 2 + .3)), .30 + 1.2 * q / 52) for q in range(53)] + [(.42, 1.52)], M("bblue"), 32), tube("th", [(.68, 0, .9), (.85, -.15, .5), (.95, -.4, .1), (1.3, -.7, .03), (1.6, -.5, .03), (1.9, -.8, .03)], .025, M("bblue"), 6)]
    o = join(ps, "spool"); bake_ao(o, ground=0., dist=.7); o.name = "spool-col"; export("spool", [o])
    ps = [box("d", (0, 0, 1.4), (1.4, .42, 2.8), M("bblack"), .06, 3), box("l", (0, -.205, 1.4), (1.2, .03, .05), M("tin"), .005, 1)] + [sphere("p", (x, -.208, 1.4 + z), (.12, .02, .12), M("paper"), 14, 6) for x, z in ((-.35, .95), (.35, .35), (0, .65), (-.35, -.35), (.35, -.95), (-.35, -.95), (.35, -.35))]; o = join(ps, "domino"); bake_ao(o, ground=0., dist=.5); wear(o); o.name = "domino-col"; export("domino", [o])
    items()
    # Laternenpfosten (Checkpoint)
    ps = [lathe("b", [(0, 0), (.34, 0), (.34, .10), (.22, .18), (.10, .28), (.075, .5), (.07, 1.75), (.10, 1.82), (.10, 1.9), (0, 1.9)], i, 20), lathe("t", [(0, 2.62), (.05, 2.60), (.10, 2.52), (.26, 2.42), (.30, 2.36), (0, 2.36)][::-1], b, 20), torus("r", (0, 0, 2.68), .06, .014, b, 18, 8, Euler((PI / 2, 0, 0))), lathe("u", [(0, 1.88), (.20, 1.9), (.22, 1.97), (0, 1.99)], b, 20)]
    for a in range(4): ps.append(tube("s", [(C(a * PI / 2 + .78) * .2, S(a * PI / 2 + .78) * .2, 1.95), (C(a * PI / 2 + .78) * .25, S(a * PI / 2 + .78) * .25, 2.38)], .016, b, 6))
    o = join(ps, "post"); g = lathe("glass", [(0, 1.98), (.16, 1.98), (.215, 2.36), (0, 2.36)], M("glass"), 16); bake_ao(o, ground=0., dist=.5); export("lantern", [o, g])
    # Schalter: Tischklingel
    ps = [lathe("b", [(0, 0), (.62, 0), (.62, .10), (.52, .18), (0, .18)], M("bblack"), 36), lathe("p", [(0, .15), (.05, .15), (.05, .74), (0, .74)], M("tin"), 10)]; bl = join([lathe("bl", [(.52, .24), (.54, .26), (.50, .42), (.38, .58), (.20, .68), (0, .71)], b, 40), lathe("kn", [(0, .70), (.045, .70), (.045, .80), (.09, .82), (.09, .86), (.05, .89), (0, .89)], M("tin"), 18)], "sw"); o = join(ps, "base"); bake_ao(o, [bl], ground=0., dist=.4); bake_ao(bl, ground=0., dist=.3); export("bell", [o, bl])
    # Schild, Zaun, Fass
    ps = [tube("p", [(0, .05, -.2), (.02, .05, 1.25)], [.07, .055], w, 8), box("s", (.08, -.03, 1.02), (1.05, .07, .42), w, .03), box("a", (.62, -.03, 1.02), (.30, .069, .30), w, .02, 2, Euler((0, PI / 4, 0)))]; o = join(ps, "sign"); bake_ao(o, ground=0., dist=.4); export("sign", [o])
    ps = [tube("p", [(x, 0, -.2), (x + .02, 0, .85)], [.07, .055], w, 8) for x in (-.9, .9)] + [box("r", (0, -.05, z), (2.0, .05, .13), w, .02, 2, Euler((0, a, 0))) for z, a in ((.35, .03), (.66, -.03))]; o = join(ps, "fence"); bake_ao(o, ground=0., dist=.4); export("fence", [o])
    ps = [lathe("b", [(0, 0), (.34, 0), (.42, .25), (.44, .48), (.42, .71), (.34, .96), (.30, .93), (0, .93)], w, 24)] + [torus("h", (0, 0, z), R, .022, i, 24, 6) for z, R in ((.2, .405), (.76, .405), (.48, .44))]; o = join(ps, "barrel"); bake_ao(o, ground=0., dist=.5); export("barrel", [o])
    # Boot
    v, f = [], []; n = 13
    for k in range(n):
        t = k / (n - 1) * 2 - 1; wd = .72 * (1 - abs(t) ** 2.6) + .02; hh = .62 + .30 * t * t
        for j in range(9): a = (j / 8 - .5) * PI; v.append((S(a) * wd, t * 1.9, hh - C(a) ** .7 * (.62 - .16 * t * t)))
    for k in range(n - 1):
        for j in range(8): f.append([k * 9 + j, k * 9 + j + 1, k * 9 + j + 10, k * 9 + j + 9])
    h = obj("hull", v, f, w); mod(h, "SOLIDIFY", thickness=.06); h.data.shade_smooth(); ps = [h] + [box("s", (0, y, .48), (1.25 - abs(y) * .3, .26, .05), w, .015) for y in (-.7, .5)] + [tube("rim", [v[k * 9 + j] for k in range(n)], .04, M("red"), 8) for j in (0, 8)] + [tube("mast", [(0, -.7, .4), (0, -.7, 2.3)], [.05, .035], w, 8), torus("rg", (0, -.7, 2.36), .05, .012, b, 14, 6, Euler((PI / 2, 0, 0)))]
    o = join(ps, "boat"); g = lathe("lamp", [(0, 1.92), (.09, 1.92), (.12, 2.14), (0, 2.2)], M("glass"), 12); g.data.transform(Matrix.Translation((0, -.86, 0))); bake_ao(o, ground=-.4, dist=.7); export("boat", [o, g])
    # Moewe
    bd = sphere("bd", (0, 0, 0), (.10, .26, .09), M("foam"), 14, 10); hd = sphere("hd", (0, -.25, .06), .075, M("foam"), 12, 8); bk = sphere("bk", (0, -.345, .05), (.02, .05, .018), M("gold"), 8, 6); tl = box("tl", (0, .28, .01), (.12, .16, .02), M("foam"), .005); gb = join([bd, hd, bk, tl], "gull"); ws = []
    for sx, nm in ((1, "wing_l"), (-1, "wing_r")): wg = obj(nm, [(0, -.10, 0), (sx * .38, -.14, .05), (sx * .80, .02, .02), (sx * .40, .06, .05), (0, .12, 0)], [[0, 1, 3, 4], [1, 2, 3]] if sx > 0 else [[4, 3, 1, 0], [3, 2, 1]], M("foam")); mod(wg, "SOLIDIFY", thickness=.018); ws.append(wg)
    export("gull", [gb, *ws])
def ruins():
    k = M("brick")
    def done(name, ps, col=True): o = join(ps, name); bake_ao(o, ground=0., dist=1.6); o.name = name + ("-col" if col else ""); export(name, [o])
    ps = [box("l", (-2, 0, 1.6), (.95, .95, 3.4), k, .08, 2), box("r", (2, 0, 1.6), (.95, .95, 3.4), k, .08, 2), box("cl", (-2, 0, 3.35), (1.2, 1.2, .28), k, .06), box("cr", (2, 0, 3.35), (1.2, 1.2, .28), k, .06)]
    for i in range(9): a = PI * (i + .5) / 9; ps.append(box("v", (C(a) * 2.02, 0, 3.5 + S(a) * 2.02), (.82 + (i == 4) * .2, .9 + (i == 4) * .15, .66), k, .05, 2, Euler((0, PI / 2 - a + PI / 2, 0))))
    done("ruin_arch", ps)
    done("ruin_pillar", [box("b", (0, 0, .15), (1.3, 1.3, .34), k, .06), lathe("s", [(0, .3), (.52, .3), (.46, .5), (.44, 2.4), (.50, 2.6), (.30, 2.75), (.0, 2.62)], k, 20), torus("t", (0, 0, .42), .47, .07, k, 24, 8)])
    o = box("w", (0, 0, 3.4), (4, .8, 7), k, .08, 3); done("ruin_wall", [o, box("c", (0, 0, 6.98), (4.3, 1.1, .3), k, .06), box("f", (0, 0, .12), (4.3, 1.1, .34), k, .06)])
    r = random.Random(2); done("ruin_low", [box("w", (-1.5 + x, r.uniform(-.05, .05), (h - .2) / 2), (.98, .7, h + .2), k, .07, 2, Euler((0, r.uniform(-.03, .03), r.uniform(-.06, .06)))) for x, h in ((0, 1.4), (1, 1.05), (2, .75), (3, .5))])
    done("ruin_block", [box("w", (0, 0, .95), (2, 2, 2.1), k, .10, 3), box("c", (0, 0, 1.9), (2.2, 2.2, .24), k, .06)])
    done("ruin_slab", [box("w", (0, 0, -.2), (3, 3, .4), k, .07, 2)])
def tower():
    wt, rd, b, ir, k = M("white"), M("red"), M("brass"), M("iron"), M("brick"); H = 24.0; R = lambda z: 4.0 - 1.35 * (z / H) ** .8; bands = [0, 4.8, 9.6, 14.4, 19.2, 24]
    ps = [lathe("plinth", [(0, -.6), (5.6, -.6), (5.5, .35), (5.3, .5), (4.6, .55), (4.5, .9), (4.2, 1.0), (0, 1.0)], k, 48)]
    for i in range(5): a, c = bands[i], bands[i + 1]; ps.append(lathe("t", [(R(z), z) for z in [a + (c - a) * q / 6 for q in range(7)]], wt if i % 2 == 0 else rd, 56)); ps.append(torus("rg", (0, 0, c - .02), R(c) + .02, .09, wt, 56, 8))
    for z, a in ((6.8, 1.57), (11.8, .9), (16.6, 2.2), (21, 1.57), (7.6, -.75), (12.0, -1.85), (16.8, -1.05), (21, -1.75)):
        q = Euler((0, 0, a - PI / 2)); p = Vector((C(a), S(a), 0)); ps += [box("wf", p * (R(z) - .02) + Vector((0, 0, z)), (1.15, .5, 1.75), wt, .10, 3, q), box("wd", p * (R(z) + .13) + Vector((0, 0, z)), (.78, .28, 1.34), M("window"), .05, 2, q), box("wc", p * (R(z) + .20) + Vector((0, 0, z)), (.07, .2, 1.36), wt, .01, 1, q), box("wc", p * (R(z) + .20) + Vector((0, 0, z)), (.8, .2, .07), wt, .01, 1, q)]
    ps += [box("df", (0, -R(1.5) + .1, 2.1), (2.3, .9, 3.0), k, .12, 3), box("dr", (0, -R(1.5) - .22, 1.95), (1.6, .35, 2.5), M("wood"), .06, 2), sphere("dk", (.55, -R(1.5) - .44, 1.9), .09, b, 12, 8)]
    ps += [lathe("gal", [(R(H) - .1, 23.2), (3.1, 23.5), (4.6, 23.9), (4.75, 24.0), (4.75, 24.25), (0, 24.25)], k, 56)]
    for i in range(24): a = math.tau * i / 24; ps.append(tube("rl", [(C(a) * 4.5, S(a) * 4.5, 24.2), (C(a) * 4.5, S(a) * 4.5, 25.2)], .04, ir, 6))
    ps += [torus("r1", (0, 0, 25.2), 4.5, .06, ir, 56, 8), torus("r2", (0, 0, 24.75), 4.5, .035, ir, 56, 6)]
    ps += [lathe("lb", [(2.05, 24.2), (2.05, 25.0), (1.95, 25.05), (0, 25.05)], rd, 32), lathe("rf", [(2.45, 28.1), (2.4, 28.25), (2.0, 28.9), (1.2, 29.6), (.35, 30.0), (.30, 30.4), (.12, 30.6), (.05, 31.8), (0, 31.85)], rd, 40), lathe("ru", [(0, 28.1), (2.45, 28.1)], rd, 40), torus("rt", (0, 0, 28.12), 2.42, .08, b, 40, 8), sphere("bl", (0, 0, 30.55), .3, b, 16, 12)]
    for i in range(10): a = math.tau * i / 10; ps.append(tube("st", [(C(a) * 1.95, S(a) * 1.95, 25), (C(a) * 1.95, S(a) * 1.95, 28.15)], .055, ir, 6))
    ps += [lathe("lh", [(0, 25), (.7, 25), (.5, 25.4), (.45, 25.7), (0, 25.7)], b, 24)]
    o = join(ps, "tower"); ln = lathe("lens", [(0, 25.7), (.55, 25.8), (.72, 26.2), (.60, 26.35), (.82, 26.6), (.82, 26.9), (.60, 27.15), (.72, 27.3), (.55, 27.7), (0, 27.8)], M("glass"), 28)
    bake_ao(o, ground=0., dist=2.4); o.name = "tower-col"; export("tower", [o, ln])
    # Windmuehle
    ps = [lathe("b", [(0, -.5), (2.5, -.5), (2.4, .5), (2.2, .6), (2.1, 1.0), (1.55, 6.2), (0, 6.2)], wt, 36), lathe("s", [(2.42, .3), (2.48, .5), (2.3, .72), (2.05, .75)], k, 36), lathe("r", [(1.85, 6.1), (1.75, 6.35), (.9, 7.6), (.25, 8.2), (0, 8.35)], rd, 36), lathe("u", [(0, 6.1), (1.85, 6.1)], rd, 36), box("d", (0, -2.1, 1.3), (1.1, .35, 2.0), M("wood"), .06), box("df", (0, -2.0, 1.35), (1.45, .35, 2.4), k, .08), box("w", (0, -1.72, 4.0), (.75, .3, .9), M("window"), .05), tube("ax", [(0, -1., 6.7), (0, -2.35, 6.7)], .15, ir, 12)]
    o = join(ps, "mill"); ss = [sphere("h", (0, -2.35, 0), .26, b, 16, 10)]
    for i in range(4):
        q = Matrix.Rotation(i * PI / 2, 4, "Y"); t = [box("p", (0, -2.4, 2.1), (.12, .10, 4.2), M("wood"), .02), box("cl", (.48, -2.36, 2.6), (.80, .03, 2.9), M("cloth"), .01, 1)] + [box("l", (.48, -2.42, 1.2 + z * .56), (.9, .05, .06), M("wood"), .01, 1) for z in range(6)] + [box("l2", (.90, -2.42, 2.6), (.06, .06, 2.95), M("wood"), .01, 1)]
        for x in t: x.data.transform(q); ss.append(x)
    sl = join(ss, "sails"); bake_ao(sl, dist=.6, rays=14); sl.location = (0, 0, 6.7); bake_ao(o, ground=0., dist=1.6); o.name = "mill-col"; export("mill", [o, sl])
def grummel():
    d, h, th, bl, t = M("felt"), M("felt2"), M("thread"), M("bblack"), M("tin"); P = []
    def add(o, w): weight(o, w); P.append(o); return o
    prf = [(.0, .10), (.30, .11), (.44, .18), (.505, .34), (.47, .54), (.375, .72), (.24, .85), (.10, .91), (0, .92)]; bd = lathe("bd", prf, d, 36); mod(bd, "SUBSURF", levels=1)
    rad = lambda z: next(a[0] + (b_[0] - a[0]) * (z - a[1]) / max(b_[1] - a[1], 1e-6) for a, b_ in zip(prf, prf[1:]) if z <= b_[1])
    for v in bd.data.vertices:                                      # klumpige Fuellung + eingezogene Naht vorn
        n = noise.noise(v.co * 2.4 + Vector((3, 1, 7))) * .035; r = math.hypot(v.co.x, v.co.y); a = math.atan2(v.co.y, v.co.x); k = 1 + n / max(r, .2) - .035 * math.exp(-((a + PI / 2) / .05) ** 2) * (v.co.z > .56); v.co.x *= k; v.co.y *= k
    add(bd, "body")
    def onb(a, z, k=1.0): r = rad(z) * k; return Vector((C(a) * r, S(a) * r, z))
    def stitch(a, z, dz, da=0., ln=.045, w="body"):
        p0, p1 = onb(a - da, z - dz, 1.0), onb(a + da, z + dz, 1.0); m = (p0 + p1) / 2 * 1.0; m.x *= 1.035; m.y *= 1.035; add(tube("s", [p0, m, p1], .0085, th, 5), w)
    for i in range(6): stitch(-PI / 2 + .012 * (-1) ** i, .60 + .045 * i, .006, .075)
    for i in range(7): z = .24 + .09 * i; stitch(2.2 + .03 * S(i * 5), z, .008, .06)
    # Flicken an der Seite
    pv, pf = [], []
    for i in range(7):
        for j in range(7): pv.append(onb(-.35 + .62 * i / 6 + .04 * S(j), .20 + .30 * j / 6 + .02 * S(i * 2), 1.02) )
    for i in range(6):
        for j in range(6): pf.append([i * 7 + j, (i + 1) * 7 + j, (i + 1) * 7 + j + 1, i * 7 + j + 1])
    pt = obj("patch", pv, pf, h); mod(pt, "SOLIDIFY", thickness=.016, offset=1); add(pt, "body")
    for i in range(5): u = -.33 + .58 * i / 4; stitch(u, .20, .028); stitch(u, .50, .028)
    for i in range(3): z = .26 + .09 * i; stitch(-.36, z, .004, .05); stitch(.27, z, .004, .05)
    for sx, s_ in ((1, ".L"), (-1, ".R")):
        ear = tube("ear", [(sx * .22, .02, .74), (sx * .32, .0, .90), (sx * .40, -.03, .98 if sx > 0 else .92), (sx * .50, -.06, .94 if sx > 0 else .74), (sx * .53, -.08, .84 if sx > 0 else .58)], [.08, .105, .11, .085, .02], d, 14); add(ear, "ear" + s_)
        # ungleiche Knopfaugen
        big = sx > 0; b_ = big_button(.135 if big else .098, M("bred") if big else bl, (0, 0, 0)); q = Vector((sx * .36, -1, .12)).normalized(); b_.data.transform(Matrix.Translation(onb(-PI / 2 + sx * .40, .50, .985)) @ q.to_track_quat("Z", "Y").to_matrix().to_4x4()); add(b_, "eye" + s_)
        br = tube("br", [onb(-PI / 2 + sx * .10, .60, 1.04), onb(-PI / 2 + sx * .38, .665, 1.09), onb(-PI / 2 + sx * .72, .665, 1.05)], [.016, .024, .012], bl, 8); add(br, "brow")
        f = sphere("f", (sx * .20, -.08, .075), (.135, .185, .085), h if sx < 0 else d, 18, 12)
        for v in f.data.vertices: v.co.z = max(v.co.z, 0.)
        add(f, "foot" + s_); [add(tube("t", [(sx * .20 + x, -.245, .055), (sx * .20 + x, -.262, .09), (sx * .20 + x, -.225, .135)], .007, th, 5), "foot" + s_) for x in (-.045, .0, .045)]
    zz = [onb(-PI / 2 - .34 + .68 * i / 8, .305 + .028 * (-1) ** i, 1.015) for i in range(9)]; add(tube("m", zz, .0095, bl, 6), "body")
    add(tube("ks", [(0, .42, .42), (0, .64, .42)], .022, t, 10), "key"); [add(torus("kw", (sx * .075, .66, .42), .058, .017, t, 22, 8, Euler((PI / 2, 0, 0))), "key") for sx in (1, -1)]
    st = sphere("wl", (-.16, -.02, .90), (.07, .06, .05), M("paper"), 12, 8); displace(st, .05, 9, 2); add(st, "body")   # Fuellwatte quillt raus
    o = join(P, "Grummel"); bake_ao(o, ground=0., dist=.5); wear(o); B = {"root": ((0, 0, 0), (0, 0, .1), None), "body": ((0, 0, .1), (0, 0, .5), "root"), "ear.L": ((.22, .02, .74), (.36, 0, .92), "body"), "ear.R": ((-.22, .02, .74), (-.36, 0, .92), "body"), "key": ((0, .45, .42), (0, .6, .42), "body"), "brow": ((0, -.4, .6), (0, -.4, .7), "body"), "eye.L": ((.16, -.4, .5), (.16, -.4, .6), "body"), "eye.R": ((-.16, -.4, .5), (-.16, -.4, .6), "body"), "foot.L": ((.2, 0, .07), (.2, -.15, .07), "root"), "foot.R": ((-.2, 0, .07), (-.2, -.15, .07), "root")}
    arm = rig("GrummelRig", B); bind(o, arm); T = lambda t: t * math.tau; sq = lambda k: (1 + k * .5, 1 + k * .5, 1 - k)
    def walk(t): a = T(t); return {"body": {"r": (3, 11 * S(a), 7 * S(a)), "l": (0, 0, .05 * abs(C(a))), "s": sq(.07 * C(2 * a))}, "key": (0, 360 * t, 0), "ear.L": (0, 9 * C(2 * a), 0), "ear.R": (0, -9 * C(2 * a), 0), "foot.L": {"l": (0, -.13 * S(a), .11 * max(0, C(a))), "r": (-22 * max(0, C(a)), 0, 0)}, "foot.R": {"l": (0, .13 * S(a), .11 * max(0, -C(a))), "r": (-22 * max(0, -C(a)), 0, 0)}}
    action(arm, "idle-loop", 1.6, lambda t: {"body": {"s": sq(.045 * S(T(t))), "r": (0, 3 * S(T(t)), 0)}, "eye.L": {"s": (1, 1, 1 - .9 * max(0, 1 - abs(t - .6) / .05))}, "eye.R": {"s": (1, 1, 1 - .9 * max(0, 1 - abs(t - .6) / .05))}}); action(arm, "walk-loop", .7, walk); action(arm, "chase-loop", .36, lambda t: {**walk(t), "brow": {"l": (0, 0, -.045), "r": (12, 0, 0)}, "eye.L": {"s": (1, 1, .8)}, "eye.R": {"s": (1, 1, .8)}})
    action(arm, "alert", .5, lambda t: {"body": {"l": (0, 0, .34 * max(0, S(T(t) * .5) - .0) * (t < .99)), "s": sq(-.22 * S(PI * t) + .18 * max(0, 1 - t * 6))}, "brow": {"l": (0, 0, .07 * S(PI * t))}, "eye.L": {"s": (1.25,) * 3}, "eye.R": {"s": (1.25,) * 3}, "foot.L": {"l": (0, 0, .3 * S(PI * t))}, "foot.R": {"l": (0, 0, .3 * S(PI * t))}})
    action(arm, "squash", .35, lambda t: {"body": {"s": sq(.80 * ease(t * 5))}, "eye.L": {"s": (1.2, 1, .25)}, "eye.R": {"s": (1.2, 1, .25)}})
    action(arm, "crouch", .5, lambda t: {"body": {"s": sq(.35 * ease(t * 1.4)), "r": (0, 3 * S(t * 70) * t, 0)}, "brow": {"l": (0, 0, -.05)}}); action(arm, "air-loop", .4, lambda t: {"body": {"s": sq(-.16), "r": (0, 4 * S(T(t)), 0)}, "foot.L": {"l": (0, 0, -.05), "r": (40, 0, 0)}, "foot.R": {"l": (0, 0, -.05), "r": (40, 0, 0)}, "brow": {"l": (0, 0, -.04)}})
    action(arm, "dizzy-loop", 1.2, lambda t: {"body": {"r": (7 * S(T(t)), 7 * C(T(t)), 0), "s": sq(.10)}, "eye.L": {"s": (1.1, 1, .45 + .1 * S(T(t) * 2)), "r": (0, 20 * S(T(t)), 0)}, "eye.R": {"s": (1.1, 1, .45 - .1 * S(T(t) * 2)), "r": (0, -20 * S(T(t)), 0)}, "brow": {"l": (0, 0, .06)}}); set_pose(arm, {})
    export("grummel", [arm, o], True)
    # Kronkorken als Krone
    v = []; f = []; n = 84; pr = [(.0, .16), (.24, .16), (.29, .14), (.32, .09), (.345, .03), (.37, .0)]
    for k in range(n):
        a = math.tau * k / n
        for i, (r, z) in enumerate(pr): q = r + (.017 * S(a * 21) * max(0, i - 2) / 2); v.append((C(a) * q, S(a) * q, z))
    for k in range(n):
        for i in range(5): f.append([k * 6 + i, k * 6 + i + 1, ((k + 1) % n) * 6 + i + 1, ((k + 1) % n) * 6 + i])
    o = obj("cap", v, f, M("bred")); weld(o); mod(o, "SOLIDIFY", thickness=.014); o.data.shade_smooth(); o = join([o, torus("ri", (0, 0, .162), .17, .010, M("paper"), 32, 6)], "crown"); bake_ao(o, dist=.2); wear(o); export("crown", [o])
if __name__ == "__main__":
    a = sys.argv[sys.argv.index("--") + 1:]; L = lc.load(); fns = dict(rocks=rocks, trees=trees, plants=plants, props=props, ruins=ruins, tower=tower, grummel=grummel)
    for n in a:
        reset()
        if n in fns: fns[n]()
        elif n.startswith("isl"):
            for i in L["islands"]:
                if i["seed"] % 2 == int(n[3]): reset(); island(i, L)
