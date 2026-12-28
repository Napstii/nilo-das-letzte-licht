"""Rendert die fuenf Erinnerungsbilder (Cycles, CPU). Aufruf: blender -b --python memories.py -- 1 2 3"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
import nilo, env
S, C, PI = math.sin, math.cos, math.pi
V = Vector
def place(objs, loc, yaw=0, sc=1):
    e = bpy.data.objects.new("e", None); bpy.context.scene.collection.objects.link(e)
    for o in objs: o.parent = e
    e.location = loc; e.rotation_euler = (0, 0, math.radians(yaw)); e.scale = (sc,) * 3; return e
def paint(name, col, wood=0., rough=.45):
    """bemaltes Holz: Maserung + Pinselunregelmaessigkeit + kleine Abplatzer"""
    m = mat(name, col, 0, rough)
    if m.get("done"): return m
    m["done"] = 1; nt = m.node_tree; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"); N = nt.nodes.new; L = nt.links.new
    tc, mp, n1, n2, r1, r2, mx, m2, bp = N("ShaderNodeTexCoord"), N("ShaderNodeMapping"), N("ShaderNodeTexNoise"), N("ShaderNodeTexNoise"), N("ShaderNodeValToRGB"), N("ShaderNodeValToRGB"), N("ShaderNodeMix"), N("ShaderNodeMix"), N("ShaderNodeBump")
    mp.inputs["Scale"].default_value = (26, 26, 2.2); n1.inputs["Detail"].default_value = 6; n2.inputs["Scale"].default_value = 9 if "back" not in name and "wall" not in name else 2.3; n2.inputs["Detail"].default_value = 8; L(tc.outputs["Object"], mp.inputs[0]); L(mp.outputs[0], n1.inputs["Vector"]); L(tc.outputs["Object"], n2.inputs["Vector"])
    k = .55 if wood else .86; r1.color_ramp.elements[0].position = .35; r1.color_ramp.elements[1].position = .65; r1.color_ramp.elements[0].color = (*[c * k for c in col], 1); r1.color_ramp.elements[1].color = (*col, 1); L(n1.outputs[0], r1.inputs[0])
    r2.color_ramp.elements[0].position = .695; r2.color_ramp.elements[1].position = .71; L(n2.outputs[0], r2.inputs[0]); mx.data_type = "RGBA"; L(r2.outputs[0], mx.inputs[0]); L(r1.outputs[0], mx.inputs[6]); mx.inputs[7].default_value = (.60, .40, .22, 1) if not wood else (*[c * .8 for c in col], 1); L(mx.outputs[2], b.inputs["Base Color"])
    bp.inputs["Strength"].default_value = .25; bp.inputs["Distance"].default_value = .004; L(n1.outputs[0], bp.inputs["Height"]); L(bp.outputs[0], b.inputs["Normal"]); return m
WOOD = (.74, .50, .28)
def mira(loc, yaw, lean=0, head=(0, 0, 0), hands=((.20, -.20, .52), (-.20, -.20, .52)), glove=False, base=True):
    """Mira als gedrechselte Holzfigur, 1.0 hoch, Blick -Y"""
    wd = paint("h_wood", WOOD, 1); navy = paint("h_navy", (.035, .075, .16)); cr = paint("h_cream", (.86, .78, .62)); ink = mat("s_dark", (.03, .025, .03), 0, .4); br = mat("s_brass", (.83, .53, .22), 1, .28); red = paint("h_red", (.55, .07, .04)); yarn = mat("s_yarn", (.56, .55, .54), 0, .95)
    o = []
    if base: o.append(lathe("bs", [(0, 0), (.24, 0), (.25, .015), (.245, .035), (0, .035)], wd, 40))
    o += [lathe("body", [(0, .035), (.195, .035), (.205, .055), (.195, .09), (.165, .30), (.150, .42), (.140, .54), (.118, .62), (.07, .665), (0, .67)], navy, 44), torus("t1", (0, 0, .075), .200, .010, cr, 44, 8), lathe("col", [(.06, .635), (.098, .640), (.105, .665), (.095, .69), (.05, .695)], cr, 32)]
    for z in (.30, .40, .50): o.append(sphere("bt", (.0, -.168 + (z - .30) * .13, z), .0125, br, 12, 8))
    H = [sphere("hh", (0, 0, 0), (.150, .148, .156), wd, 40, 28), sphere("ns", (0, -.152, -.018), .021, red, 14, 10)]
    for s in (1, -1):
        H += [sphere("ey", (s * .052, -.137, .014), (.0105, .006, .0125), ink, 12, 8), torus("gl", (s * .053, -.151, .012), .034, .0034, br, 28, 8, Euler((PI / 2 + .05, 0, s * .28)))]
    H += [tube("gb", [(-.020, -.158, .014), (0, -.161, .019), (.020, -.158, .014)], .003, br, 6), tube("mo", [(.026 * u + .004, -.140 + .004 * u * u, -.064 + .007 * u * u) for u in (-1, -.5, 0, .5, 1)], .0030, red, 6)]
    for i in range(8):                                             # Wollhaar: gewickelte Faeden, vorn gescheitelt
        for s in (1, -1): a0 = -.95 + i * .30; H.append(tube("yr", [(s * .012, -.100 + i * .028, .128 + .030 * S(i * .4)), (s * .085, -.098 + i * .030, .112 + .012 * S(i * .5)), (s * .146, -.052 + i * .026, .045), (s * (.150 - .004 * i), -.010 + i * .020, -.035 - .008 * i)], [.017, .021, .020, .012], yarn, 8))
    H += [torus("bn", (0, .065, .165 + .026 * i), .052 - .013 * i, .024, yarn, 22, 10) for i in range(3)] + [tube("nd", [(-.10, .09, .15), (.10, .03, .235)], .0055, red, 8)]
    he = place(H, (0, 0, .815)); he.rotation_euler = Euler([math.radians(a) for a in head]); o.append(he)
    for s, h in zip((1, -1), hands):
        a, b = V((s * .142, 0, .565)), V(h); m = a.lerp(b, .5) + V((s * .035, .02, -.035)); pts = [a.lerp(m, k / 6).lerp(m.lerp(b, k / 6), k / 6) for k in range(7)]
        o += [tube("arm", pts, [.034, .040, .040, .038, .036, .035, .035], navy, 16), sphere("nail", a + V((s * .036, -.006, 0)), .013, br, 10, 8)]
        if glove and s > 0: o.append(glb("item2", b + (b - pts[-2]).normalized() * .07, 0, .24)); o[-1].rotation_euler = (b - pts[-2]).to_track_quat("Z", "Y").to_euler()
        else: o.append(sphere("hd", b + (b - pts[-2]).normalized() * .030, .038, wd, 18, 12))
    e = place(o, loc, yaw); e.rotation_euler = Euler((math.radians(lean), 0, math.radians(yaw))); return e
def waves(y0, n, z0, cols, amp=.07, x=5., dy=.42):
    """Meer aus ausgesaegten Sperrholzwellen"""
    for k in range(n):
        v, f = [], []; N = 160; w = 2.1 + .35 * S(k * 2.1); ph = k * 1.7
        for i in range(N + 1): u = (i / N - .5) * 2 * x; t = ((u * w + ph) / PI) % 1; h = z0 + k * .055 + amp * (1 - abs(2 * t - 1) ** 1.6); yy = y0 + k * dy; v += [(u, yy, z0 - .6), (u, yy, h), (u, yy + .05, h), (u, yy + .05, z0 - .6)]
        for i in range(N): a = i * 4; f += [[a, a + 4, a + 5, a + 1], [a + 1, a + 5, a + 6, a + 2]]
        o = obj("wv", v, f, paint(f"h_wave{k % len(cols)}", cols[k % len(cols)]), False)
def hang(o, z1, p): tube("thr", [p, (p[0], p[1], z1)], .0028, mat("thr", (.8, .78, .7), 0, .9), 5)
def star(p, r, m):
    v = [(p[0], p[1] - .015, p[2])] + [(p[0] + S(k * PI / 5) * r * (1 if k % 2 == 0 else .45), p[1], p[2] + C(k * PI / 5) * r * (1 if k % 2 == 0 else .45)) for k in range(10)]; o = obj("st", v, [[0, 1 + (k + 1) % 10, 1 + k] for k in range(10)], m, False); mod(o, "SOLIDIFY", thickness=.02); return o
def cloud(p, s):
    m = mat("wool_c", (.88, .87, .84), 0, 1.); r = random.Random(int(p[0] * 50)); [displace(sphere("cl", (p[0] + x * s, p[1], p[2] + z * s), q * s, m, 24, 16), .06 * s, 6 / s, k) for k, (x, z, q) in enumerate(((0, 0, .26), (.27, -.05, .20), (-.28, -.06, .19), (.10, .13, .19), (-.14, .10, .17), (.46, -.09, .12)))]; hang(None, 4, (p[0], p[1], p[2]))
def backdrop(col, y=3.6): return box("bd", (0, y, 1.5), (12, .06, 7), paint("h_back" + str(int(col[0] * 1000)), col, 0, .9), 0)
_n = None
def nilo_at(loc, yaw, pose=None, lit=2.2, sc_=.42):
    arm, o = nilo.build_nilo(); set_pose(arm, pose or {}); g = bpy.data.materials["n_glow"]; b = next(n for n in g.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); b.inputs["Emission Strength"].default_value = lit
    sc = scarf_tail(); w = Matrix.Translation(loc) @ Matrix.Rotation(math.radians(yaw), 4, "Z") @ Matrix.Scale(sc_, 4); arm.matrix_world = w; sc.matrix_world = w; return arm
def scarf_tail():
    v = []; f = []
    for i in range(9): t = i / 8; v += [(.05 - .045 + .05 * t + .02 * S(t * 6), .17 + .06 * S(t * 5) + .10 * t, .66 - .34 * t), (.05 + .05 + .05 * t + .02 * S(t * 6), .17 + .06 * S(t * 5 + .4) + .10 * t, .66 - .34 * t)]
    for i in range(8): f.append([2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2])
    o = obj("tail", v, f, mat("n_scarf", (.80, .13, .05), 0, .8)); mod(o, "SOLIDIFY", thickness=.02); return o
def texm(name, tex, sc, bump=.4, tint=(1, 1, 1), rough=.8):
    m = mat(name, (1, 1, 1), 0, rough); nt = m.node_tree; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"); N = nt.nodes.new; tc, mp, im = N("ShaderNodeTexCoord"), N("ShaderNodeMapping"), N("ShaderNodeTexImage"); im.image = bpy.data.images.load(os.path.join(TEX, tex + "_a.png"), check_existing=True); im.projection = "BOX"; im.projection_blend = .3; mp.inputs["Scale"].default_value = (sc,) * 3
    mx = N("ShaderNodeMix"); mx.data_type = "RGBA"; mx.blend_type = "MULTIPLY"; mx.inputs[0].default_value = 1; mx.inputs[7].default_value = (*tint, 1); L = nt.links.new; L(tc.outputs["Object"], mp.inputs[0]); L(mp.outputs[0], im.inputs[0]); L(im.outputs[0], mx.inputs[6]); L(mx.outputs[2], b.inputs["Base Color"]); bp = N("ShaderNodeBump"); bp.inputs["Strength"].default_value = bump; bp.inputs["Distance"].default_value = .03; L(im.outputs[0], bp.inputs["Height"]); L(bp.outputs[0], b.inputs["Normal"]); return m
def light(kind, loc, e, col, size=.5, look=None):
    l = bpy.data.objects.new("l", bpy.data.lights.new("l", kind)); l.data.energy = e; l.data.color = col; bpy.context.scene.collection.objects.link(l); l.location = loc
    if kind == "AREA": l.data.size = size
    elif kind == "SUN": l.data.angle = size
    else: l.data.shadow_soft_size = size
    if look is not None: l.rotation_euler = (V(look) - V(loc)).to_track_quat("-Z", "Y").to_euler()
def world(col, st=1., tex=None, rot=0):
    w = bpy.data.worlds.new("w"); bpy.context.scene.world = w
    try: w.use_nodes = True
    except Exception: pass
    nt = w.node_tree; bg = next(n for n in nt.nodes if n.type == "BACKGROUND"); bg.inputs[0].default_value = (*col, 1); bg.inputs[1].default_value = st
    if tex == "sky":
        e = nt.nodes.new("ShaderNodeTexEnvironment"); e.image = bpy.data.images.load(os.path.join(TEX, "sky.hdr")); mp = nt.nodes.new("ShaderNodeMapping"); tc = nt.nodes.new("ShaderNodeTexCoord"); mp.inputs["Rotation"].default_value = (0, 0, math.radians(rot)); nt.links.new(tc.outputs["Generated"], mp.inputs[0]); nt.links.new(mp.outputs[0], e.inputs[0])
        mx = nt.nodes.new("ShaderNodeMix"); mx.data_type = "RGBA"; mx.blend_type = "MULTIPLY"; mx.inputs[0].default_value = 1; mx.inputs[7].default_value = (*col, 1); nt.links.new(e.outputs[0], mx.inputs[6]); nt.links.new(mx.outputs[2], bg.inputs[0])
def stars(n=500, dist=60, y0=(0, 1)):
    r = random.Random(2); m = mat("star", (1, .93, .8), 0, 1, 9.)
    v, f = [], []
    for i in range(n):
        a = r.uniform(PI * .1, PI * .9); el = math.asin(r.uniform(.03, .85)); p = V((C(a) * C(el), S(a) * C(el), S(el))) * dist; s = .045 * r.uniform(.4, 1.7) ** 1.5; t = p.orthogonal().normalized(); u = p.normalized().cross(t); j = len(v); v += [p + t * s, p + u * s, p - t * s, p - u * s]; f.append([j, j + 1, j + 2, j + 3])
    obj("stars", v, f, m, False)
def sea(col=(.01, .05, .07), z=0, rough=.12):
    v, f = [], []; n = 160
    for i in range(n):
        for j in range(n): x, y = (i / (n - 1) - .5) * 150, -12 + (j / (n - 1)) ** 1.7 * 150; v.append((x, y, z + noise.fractal(V((x * .22, y * .30, 0)), 1, 2, 4) * .16))
    for i in range(n - 1):
        for j in range(n - 1): f.append([i * n + j, (i + 1) * n + j, (i + 1) * n + j + 1, i * n + j + 1])
    return obj("sea", v, f, mat("sea", col, 0, rough))
def shot(k, cam, look, lens=45, f=2.8, exposure=0., samples=36):
    s = bpy.context.scene; s.render.engine = "CYCLES"; s.cycles.samples = samples; s.cycles.use_denoising = True; s.cycles.max_bounces = 5; s.render.resolution_x, s.render.resolution_y = 1280, 720
    c = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); s.collection.objects.link(c); c.location = cam; c.data.lens = lens; c.rotation_euler = (V(look) - V(cam)).to_track_quat("-Z", "Y").to_euler(); s.camera = c; c.data.dof.use_dof = True; c.data.dof.focus_distance = (V(look) - V(cam)).length; c.data.dof.aperture_fstop = f
    s.view_settings.view_transform = "AgX"; s.view_settings.exposure = exposure
    try: s.view_settings.look = "AgX - Medium High Contrast"
    except Exception: pass
    s.render.image_settings.file_format = "JPEG"; s.render.image_settings.quality = 90; s.render.filepath = os.path.join(lc.ROOT, "assets", "memories", f"memory_{k}.jpg"); bpy.ops.render.render(write_still=True)
def glb(name, loc, yaw=0, sc=1):
    b = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(MODELS, name + ".glb")); o = [x for x in bpy.data.objects if x not in b and x.parent is None]; return place(fixm(o), loc, yaw, sc)
PROP = {"t_red": (.60, .085, .045), "t_blue": (.07, .20, .36), "t_mustard": (.72, .40, .06), "t_paper": (.84, .74, .54), "t_tin": (.55, .54, .52), "t_ink": (.03, .03, .06), "t_black": (.03, .03, .035), "m_wood": (.42, .26, .14), "m_red": (.58, .09, .05), "m_brass": (.83, .53, .22), "m_glass": (1., .66, .30), "m_gold": (.95, .62, .16), "t_thread": (.88, .80, .64)}
def fixm(os_):
    for m in bpy.data.materials:                                    # Masken-Vertexfarben des Spiels nicht als Farbe benutzen
        if m.name[:2] in ("t_", "m_") and m.node_tree and not m.get("fx"):
            m["fx"] = 1; b = next((n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
            if b:
                for l in list(b.inputs["Base Color"].links): m.node_tree.links.remove(l)
                b.inputs["Base Color"].default_value = (*PROP.get(m.name.split(".")[0], (.5, .5, .5)), 1)
    return os_
def leaf_fix():
    m = next((m for m in bpy.data.materials if m.name.startswith("m_leaf")), None)
SIT = {"body": {"l": (0, 0, -.27)}, "thigh.L": (-86, -10, 0), "thigh.R": (-86, 10, 0)}
def m1():      # Werkbank: eine Schraube bleibt uebrig
    wt = paint("h_bench", (.52, .32, .17), 1); wall = paint("h_wall", (.22, .27, .25)); box("wall", (0, 1.0, 1), (6, .06, 4), wall, 0); box("tab", (0, .1, -.05), (3.4, 1.5, .10), wt, .015, 2)
    n = nilo_at((.30, -.05, 0), -38, {**SIT, "arm.L": (-24, -8, 0), "arm.R": (-58, 14, 0), "head": (-16, 0, -14)}, 3.4); mira((-.30, .10, 0), 52, 9, (10, 0, 6), ((.20, -.30, .50), (-.10, -.27, .44)))
    e = glb("item1", (-.045, -.13, .47), 0, .26); e.rotation_euler = (math.radians(100), 0, math.radians(62)); st = mat("s_steel", (.6, .6, .58), 1, .3); dk = mat("s_dark")
    for x, y in ((.02, -.52),): [o.data.transform(Matrix.Translation((x, y, .016)) @ Matrix.Rotation(1.35, 4, "Y") @ Matrix.Rotation(.6, 4, "X")) for o in screw("sc", (0, 0, .03), (0, 0, 1), .028, st, dk) + [tube("sh", [(0, 0, -.06), (0, 0, .03)], .012, st, 10)]]
    tin = lathe("dose", [(0, 0), (.20, 0), (.20, .16), (.21, .165), (.21, .15), (.0, .02)], paint("h_mustard", (.70, .40, .06)), 36, (.82, .22, 0)); [sphere("nt", (.82 + .12 * C(i * 2.4) * (i % 3) / 2, .22 + .12 * S(i * 2.4) * (i % 3) / 2, .15), .022, st, 8, 6) for i in range(11)]; glb("spool", (-.95, .35, 0), 20, .16); glb("coin", (.44, -.50, .012), 0, .22).rotation_euler = (PI / 2, 0, 0)
    [tube("tl", [(-.9 + i * .28, .95, 1.10), (-.9 + i * .28, .95, .78 - .07 * (i % 3))], .020, st, 10) for i in range(7)]; [tube("tg", [(-.9 + i * .28, .95, 1.10), (-.9 + i * .28, .95, 1.27)], .034, paint(("h_red", "h_mustard", "h_navy")[i % 3], ((.55, .07, .04), (.70, .40, .06), (.035, .075, .16))[i % 3]), 12) for i in range(7)]
    light("AREA", (.75, -.55, 1.7), 17, (1, .74, .46), .35, (.05, 0, .3)); light("AREA", (-2.2, -2, 1.4), 9, (.45, .60, 1), 1.4, (0, 0, .4)); world((.06, .07, .09), .7); shot(1, (.12, -2.75, .84), (.06, 0, .42), 47, 4)
def m2():      # Handschuh: Nilo haengt sichtbar am Faden
    backdrop((.62, .74, .78)); waves(.9, 5, -.50, ((.06, .25, .33), (.10, .34, .42), (.20, .46, .50))); g = mat("felt_g", (.24, .36, .10), 0, 1.); h = sphere("hl", (-.1, 0, -1.6), (1.9, .75, 1.6), g, 64, 40); displace(h, .012, 22, 1)
    mira((-.52, .0, -.05), 74, 0, (-16, 0, 0), ((.13, -.34, .72), (-.13, -.34, .72)), glove=True); n = nilo_at((.52, .0, .50), -82, {"body": {"r": (14, 0, 0)}, "arm.L": (-95, -30, 0), "arm.R": (-105, 30, 0), "thigh.L": (-52, -10, 0), "thigh.R": (16, 8, 0), "shin.L": (60, 0, 0), "shin.R": (38, 0, 0), "head": (-10, 0, 0), "mouth": {"s": (1.4, 1, 1.8)}}, 1.9); hang(None, 4, (.53, .0, 1.07))
    cloud((-1.1, 1.9, 1.42), .75); cloud((1.35, 2.3, 1.12), .95); r = random.Random(4); [star((r.uniform(-1.6, 1.4), -.45 + r.uniform(-.1, .1), r.uniform(-.10, .0)), .03, mat("dais", (.9, .85, .7), 0, .9)) for _ in range(12)]
    light("AREA", (-2.0, -2.4, 3.2), 95, (1, .86, .68), .9, (0, 0, .3)); light("AREA", (3, -2, 1.6), 22, (.7, .84, 1), 2, (0, 0, .4)); world((.45, .52, .58), .5); shot(2, (.05, -3.1, .74), (.02, 0, .54), 47, 4.)
def m3():      # Sternenheft: Papiersterne an Faeden
    backdrop((.018, .035, .085)); waves(1.0, 5, -.62, ((.012, .05, .09), (.02, .08, .13), (.03, .11, .17))); wt = paint("h_deck", (.42, .29, .18), 1); [box("pl", (0, -.9 + .19 * i, -.03), (3.2, .18, .06), wt, .006, 1) for i in range(9)]; rl = paint("h_rail", (.70, .64, .52)); [tube("rp", [(x, .66, 0), (x, .66, .40)], .020, rl, 10) for x in [-1.5 + .3 * i for i in range(11)]]; tube("rt", [(-1.6, .66, .41), (1.6, .66, .41)], .026, rl, 10)
    mira((-.24, .20, -.02), 186, 0, (-20, 0, 8)); n = nilo_at((.27, .12, 0), 172, {**SIT, "head": (-22, 8, 0), "arm.R": (-148, 20, 0)}, 1.9); e = glb("item3", (.02, -.32, .028), 0, .30); e.rotation_euler = (-PI / 2 + .02, 0, .5)
    p = mat("paper_s", (.95, .80, .42), 0, .8, .35); r = random.Random(12)
    for i in range(26): q = (r.uniform(-2.1, 2.1), r.uniform(1.6, 3.0), r.uniform(.72, 1.85)); star(q, r.uniform(.030, .062), p); hang(None, 4, q)
    m = lathe("mo", [(0, -.02), (.26, -.02), (.26, .02), (0, .02)], mat("paper_m", (.96, .88, .66), 0, .8, .8), 48); m.data.transform(Matrix.Translation((1.12, 2.4, 1.42)) @ Matrix.Rotation(PI / 2, 4, "X")); hang(None, 4, (1.12, 2.4, 1.68))
    light("AREA", (1.6, 1.2, 2.6), 26, (.55, .70, 1), .8, (0, 0, .2)); light("AREA", (-1.6, -2.2, 1.6), 15, (1, .72, .45), .9, (0, .2, .3)); light("AREA", (0, .8, 3.4), 22, (.85, .85, 1), 1.6, (0, 2.8, 1.1)); world((.03, .045, .09), 1.); shot(3, (.10, -2.6, .98), (.05, .3, .66), 40, 5.6, .3)
def m4():      # Zettel an der Tasse
    backdrop((.45, .50, .50), 1.3); wt = paint("h_tab4", (.58, .43, .29), 1); box("tab", (0, .1, -.05), (4, 1.7, .10), wt, .015, 2); mira((-.46, .18, 0), 26, 3, (17, 0, 0), ((.13, -.25, .40), (-.12, -.25, .38)))
    cp = paint("h_cup", (.80, .77, .68)); lathe("cup", [(0, .0), (.075, 0), (.088, .02), (.092, .18), (.084, .18), (.080, .03), (0, .03)], cp, 32, (-.13, -.22, 0)); torus("hdl", (-.03, -.22, .095), .048, .013, cp, 20, 8, Euler((PI / 2, 0, 0))); lathe("tea", [(0, .15), (.083, .15)], mat("tea", (.22, .08, .02), 0, .1), 24, (-.13, -.22, 0))
    e = glb("item4", (-.135, -.324, .095), 0, .23); e.rotation_euler = (-.06, 0, .0); r = random.Random(3); pm = mat("t_paper", (.90, .85, .70), 0, .9)
    for i, (x, z, a) in enumerate(((-1.12, .82, .05), (-.83, .70, -.08), (-1.08, .50, -.04), (.98, .92, .06), (1.24, .74, -.07), (.70, .72, .03), (1.02, .56, .09))): e = glb("item4", (x, 1.255, z), 0, .27); e.rotation_euler = (0, a, 0)
    n = nilo_at((.32, -.10, 0), -62, {"head": (-20, 7, 0), "arm.L": (-24, 4, 0), "arm.R": (-14, 2, 0), "fore.L": (-40, 0, -20), "mouth": {"s": (.8, 1, .3)}}, 1.0)
    light("AREA", (-2.4, -.9, 1.9), 34, (.80, .90, 1), 1.0, (0, 0, .3)); light("AREA", (2.2, -2.2, 1.6), 6, (1, .86, .7), 1.4, (0, 0, .3)); world((.34, .38, .42), .45); shot(4, (.10, -2.5, .72), (-.04, 0, .42), 50, 4, .15)
def m5():      # Thermoskanne auf dem Steg
    backdrop((.045, .075, .115), 6.5); waves(.55, 11, -.42, ((.015, .06, .085), (.025, .09, .12), (.04, .125, .155)), .06, 6, .42); wt = paint("h_pier", (.30, .24, .20), 1); [box("pl", (0, -1.6 + .17 * i, -.03), (1.5, .16, .06), wt, .006, 1, Euler((0, random.Random(i).uniform(-.02, .02), 0))) for i in range(12)]; [tube("po", [(x, .30, -.6), (x, .30, .20)], .055, wt, 12) for x in (-.70, .70)]
    nilo_at((.20, -.12, 0), 172, {"arm.R": (-16, 128, 0), "head": (-3, -4, 0)}, 1.7); e = glb("item5", (-.36, -.34, .165), -30, .42); glb("boat", (-.62, 2.78, -.02), 206, .36); mira((-.60, 2.76, .05), 196, 0, (0, 0, 0), base=False).scale = (.52,) * 3
    light("POINT", (-.72, 2.35, .74), 9, (1, .60, .26), .04); light("AREA", (1.5, 4.5, 3.2), 34, (.55, .70, 1), 1.2, (0, 1, 0)); light("AREA", (-1.7, -2.0, 1.7), 8, (1, .74, .5), .8, (0, 0, .2)); p = mat("paper_s", (.95, .80, .42), 0, .8, .25); [(star(q, .04, p), hang(None, 5, q)) for q in ((-1.5, 4.6, 1.5), (.2, 5., 1.75), (1.5, 4.4, 1.35), (2.3, 5, 1.7), (-2.6, 5, 1.3))]
    world((.03, .05, .08), 1.); shot(5, (-.12, -2.5, .84), (-.06, .4, .50), 42, 5.6, .55)
if __name__ == "__main__":
    for k in sys.argv[sys.argv.index("--") + 1:]: reset(); {"1": m1, "2": m2, "3": m3, "4": m4, "5": m5}[k]()
