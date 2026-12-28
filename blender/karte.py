"""Stellt die echten Spielmodelle als Miniaturen auf Miras Karte und rendert sie auf der Werkbank (Cycles, CPU).
blender -b --python karte.py -- papier.png level.json ziel.png [breite] [samples]"""
import json, os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from memories import *
A = sys.argv[sys.argv.index("--") + 1:]; WID = int(A[3]) if len(A) > 3 else 960; SMP = int(A[4]) if len(A) > 4 else 16; SPIEL = A[5] if len(A) > 5 else ""     # SPIEL: Karte fuers Spiel, ohne Figur, Garn und Kram
def B(x, z, up=0.): X, Y = 26 - z - 98, 60 - (x + 52); return V((X, Y, hgt(X, Y) + up))
def hgt(X, Y):                                                       # Papier liegt nicht ganz flach: Falten und hochstehende Ecken
    h = .25 + .35 * noise.noise(V((X * .025, Y * .03, 3))) + .10 * noise.noise(V((X * .09, Y * .09, 8)))
    for c in (-32.7, 32.7): h += .55 * math.exp(-abs(X - c) / 3.)
    h += .45 * math.exp(-abs(Y) / 3.); e = max(0, abs(X) / 98 - .86) * max(0, abs(Y) / 60 - .70); return max(.05, h + (0 if X > 0 > Y else e * 95))
reset(); PROP.update({"m_rock": (.34, .30, .25), "m_bark": (.17, .10, .06), "m_brick": (.50, .38, .24), "m_plaster": (.84, .79, .68), "m_iron": (.06, .07, .08), "m_window": (.04, .06, .08), "m_cloth": (.80, .74, .60), "m_green": (.16, .32, .09), "t_felt": (.36, .17, .32), "t_patch": (.72, .38, .07), "t_paper": (.66, .46, .24), "t_red": (.58, .06, .03), "m_red": (.60, .07, .035)})
def leaf():                                                          # Laub wie im Shader: Blattkarte, unten kuehl, oben sonnig
    m = next((m for m in bpy.data.materials if m.name.startswith("m_leaf") and not m.get("lf")), None)
    if not m: return
    m["lf"] = 1; nt = m.node_tree; N = nt.nodes.new; K = nt.links.new; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"); [nt.links.remove(l) for q in ("Base Color", "Alpha") for l in list(b.inputs[q].links)]
    im = N("ShaderNodeTexImage"); im.image = bpy.data.images.load(os.path.join(TEX, "leaf.png"), check_existing=True); vc = N("ShaderNodeVertexColor"); sp = N("ShaderNodeSeparateColor"); K(vc.outputs[0], sp.inputs[0]); a, c, d = (N("ShaderNodeMix") for _ in range(3))
    for q in (a, c, d): q.data_type = "RGBA"
    a.inputs[6].default_value = (.55, .85, .30, 1); a.inputs[7].default_value = (1.7, 1.55, .55, 1); a.clamp_factor = False; K(sp.outputs[1], a.inputs[0]); c.blend_type = d.blend_type = "MULTIPLY"; c.inputs[0].default_value = 1; d.inputs[0].default_value = .7; K(im.outputs[0], c.inputs[6]); K(a.outputs[2], c.inputs[7]); K(c.outputs[2], d.inputs[6]); K(sp.outputs[0], d.inputs[7]); K(d.outputs[2], b.inputs["Base Color"])
    ct = N("ShaderNodeMath"); ct.operation = "GREATER_THAN"; ct.inputs[1].default_value = .45; K(im.outputs[1], ct.inputs[0]); K(ct.outputs[0], b.inputs["Alpha"]); b.inputs["Roughness"].default_value = .7
# Papier
nx, ny = 196, 120; v = [(-98 + 196 * i / nx, -60 + 120 * j / ny, 0) for j in range(ny + 1) for i in range(nx + 1)]; v = [(x, y, hgt(x, y)) for x, y, _ in v]; w = nx + 1
f = [[j * w + i, j * w + i + 1, (j + 1) * w + i + 1, (j + 1) * w + i] for j in range(ny) for i in range(nx)]
pap = obj("papier", v, f, None, True); uv = pap.data.uv_layers.new(name="u")
for l in pap.data.loops: c = pap.data.vertices[l.vertex_index].co; uv.data[l.index].uv = ((c.x + 98) / 196, (c.y + 60) / 120)
pm = mat("papier_m", (1, 1, 1), 0, .88); pap.data.materials.clear(); pap.data.materials.append(pm); nt = pm.node_tree; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"); im = nt.nodes.new("ShaderNodeTexImage"); im.image = bpy.data.images.load(os.path.abspath(A[0])); um = nt.nodes.new("ShaderNodeUVMap"); um.uv_map = "u"; nt.links.new(um.outputs[0], im.inputs[0]); hs = nt.nodes.new("ShaderNodeHueSaturation"); hs.inputs["Saturation"].default_value = 1.28; nt.links.new(im.outputs[0], hs.inputs["Color"]); nt.links.new(hs.outputs[0], b.inputs["Base Color"]); nt.links.new(im.outputs[1], b.inputs["Alpha"])
nz = nt.nodes.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 1.6; nz.inputs["Detail"].default_value = 8; tc = nt.nodes.new("ShaderNodeTexCoord"); nt.links.new(tc.outputs["Object"], nz.inputs["Vector"]); bp = nt.nodes.new("ShaderNodeBump"); bp.inputs["Strength"].default_value = .22; bp.inputs["Distance"].default_value = .3; nt.links.new(nz.outputs[0], bp.inputs["Height"]); nt.links.new(bp.outputs[0], b.inputs["Normal"])
# Werkbank
for i in range(-5, 6):
    t = texm("bench%d" % (i % 3), "wood", .022, .5, ((.30, .23, .20), (.25, .19, .165), (.34, .26, .22))[i % 3], .55); o = box("bk", (0, i * 23.0, -2.0), (420, 22.7, 4), t, .5, 2)
# Miniaturen: einmal laden, dann Kopien
cache = {}
def mini(name, loc, yaw=0., sc=1., tilt=0.):
    if name not in cache:
        old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(MODELS, name + ".glb")); new = [o for o in bpy.data.objects if o not in old]; fixm(new); leaf(); bpy.context.view_layer.update(); cache[name] = [(o.data, o.matrix_world.copy()) for o in new if o.type == "MESH" and not o.name.startswith("Icosphere")]; [bpy.data.objects.remove(o) for o in new]
    M = Matrix.Translation(loc) @ Matrix.Rotation(math.radians(tilt), 4, "X") @ Matrix.Rotation(math.radians(yaw), 4, "Z") @ Matrix.Scale(sc, 4)
    for d, m in cache[name]: o = bpy.data.objects.new(name, d); bpy.context.scene.collection.objects.link(o); o.matrix_world = M @ m
SC = {"tree0": 1.35, "tree1": 1.35, "tree2": 1.35, "bush": 1.3, "rock0": 1.3, "rock1": 1.3, "rock2": 1.3, "barrel": 1.7, "spool": 1.7, "block0": 1.9, "block1": 1.9, "block2": 1.9, "block3": 1.9, "domino": 1.7, "fence": 1.4, "boat": 1.8, "ruin_arch": 1.5, "ruin_pillar": 1.3, "ruin_low": 1.3, "ruin_wall": 1.2, "ruin_block": 1.2, "ruin_slab": 1.2}
for e in json.load(open(A[1])):
    x, y, z = e["p"]; n = e["f"][:-4]
    if n in ("mill", "tower", "pencil", "platform") or e["n"] == "Boot" or (n == "rock2" and z < -88): continue
    if n: mini(n, B(x, z, .15 if n.startswith("block") and z < -10 and z > -18 else 0), e["r"] - 90, SC.get(n, 1.) * e["k"])
    elif e["n"].startswith("Bruecke") or e["n"].startswith("Taktknopf"): mini("button_red" if int(e["n"][-1]) % 2 else "button_blue", B(x, z, .35), (z * 37) % 90, 1.0)
    elif e["n"].startswith("Kiste"): mini("crate", B(x, z), e["r"] - 90, 1.5)
    elif e["n"].startswith("Schild"): mini("sign", B(x, z), 10, 1.6)
    elif e["n"].startswith("Laterne"):
        k = int(e["n"].strip("Laternb") or 1); mini("lantern", B(x, z), 0, 2.1)
        if k <= 4: light("POINT", B(x, z - .0, 4.9) + V((0, -.9, 0)), 260, (1, .60, .24), .5)
mini("bell", B(11.9, -84, .2), 0, 1.9)
mini("platform", B(23.5, -42, .3), 20, 1.3)
mini("mill", B(41.5, -52.5), -20, 1.5); mini("tower", B(-9, -146.5), 14, .92)
a, c = B(48.2, -68.4), B(36.3, -80.5); m = (a + c) / 2; mini("pencil", m + V((0, 0, 2.2)), math.degrees(math.atan2(-(c - a).x, (c - a).y)), 2.0)
for x, z, y in ((8, -27, -30), (13, -86, 40), (-28, -97, 20)): mini("grummel", B(x, z), y, 4.2)
mini("grummel", B(0, -131), -24, 10.5); mini("crown", B(0, -131, 9.6), 0, 9.5, 6)
if SPIEL:
    import karte_spiel; karte_spiel.fertig(B, 98, 60, ((-40, 0), (40, 0), (-40, -150), (40, -150)), A[2], SPIEL, WID, SMP); sys.exit(0)
# Nilo als Spielfigur, wo man gerade steht
nl = nilo_at(B(24.5, -88.5), 14, {"arm.R": (-150, 18, 0), "arm.L": (-10, -14, 0), "head": (-6, 0, 8), "mouth": {"s": (1.3, 1, 1.3)}}, 1.15, 10.5); light("POINT", B(31, -88.5, 8), 260, (1, .66, .30), .6)
# Garn: der Weg bis hierher, mit Stecknadeln
L = lc.load(); way = [(-0., 8.5), (1, 2), (0, -8), (0, -19), (-2, -27), (6, -31), (15, -39), (31.5, -44.6), (37, -50), (44, -57), (50, -65), (48.2, -68.4), (36.3, -80.5), (30, -84), (26, -87.4)]
def crv(p, n):
    q = [p[0]] + p + [p[-1]]; o = []
    for i in range(1, len(q) - 2):
        a, b, c, d = [V(k) for k in q[i - 1:i + 3]]; o += [.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3) for t in (k / n for k in range(n))]
    return o + [V(p[-1])]
yarn = mat("garn", (.52, .035, .02), 0, .95); tc_ = lambda X, Y: (60 - Y - 52, 26 - 98 - X); pts = [B(q.x, q.y, .34) for q in crv([(x, z, 0) for x, z in [tc_(-81, -43), tc_(-89, -30), tc_(-92, -12), tc_(-90, 2)] + way], 14)]
for s in (0, PI): tube("garn", [p + V((0, .17 * C(i * 1.5 + s), .17 * S(i * 1.5 + s))) for i, p in enumerate(crv([tuple(p) for p in pts], 4))], .20, yarn, 6)
for k, (x, z) in enumerate(((0, 9), (0, -19), (31.5, -44.6), (50, -65))):
    p = B(x, z); t = V((.5, .25, 1)).normalized(); tube("nadel", [p, p + t * 4.2], .10, mat("stahl", (.6, .6, .62), 1, .25), 8); sphere("kopf", p + t * 4.6, .85, mat("glas_rot", (.62, .04, .025), 0, .12, 0, 1.), 24, 16)
# Kram auf der Werkbank, haelt die Ecken unten
mini("spool", V((-84, -46, .5)), 35, 7.0)
for o in bpy.data.objects:
    if o.name.startswith("spool") and o.scale.x > 6: o.data = o.data.copy(); [o.data.materials.__setitem__(i, yarn) for i, m in enumerate(o.data.materials) if m.name.startswith("t_blue")]
mini("block1", V((94, 57, 1.0)), 24, 5.6); mini("button_blue", V((88, -61, 2.2)), 20, 4.6); mini("item1", V((-3, 50.5, 2.0)), 0, 14, 82)
r = random.Random(4)
for x, y, q in ((-104, -6, 8), (102, 8, 9), (105, -5, 8), (-103, 24, 9), (-52, 65, 8)): mini("coin", V((x, y, 1.0)), r.uniform(0, 90), q, -90)
light("AREA", (-95, 110, 150), 300000, (1, .82, .60), 30, (0, 0, 0)); light("AREA", (150, -90, 130), 75000, (.55, .70, 1), 120, (10, 0, 0)); world((.10, .11, .14), .7)
s = bpy.context.scene; s.render.engine = "CYCLES"; s.cycles.samples = SMP; s.cycles.use_denoising = True; s.cycles.max_bounces = 5; s.cycles.transparent_max_bounces = 12; s.render.resolution_x, s.render.resolution_y = WID, WID * 9 // 16
c = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); s.collection.objects.link(c); look = V((0, -4, 0)); el = math.radians(60); c.location = look + V((0, -C(el), S(el))) * 420; c.data.lens = 69; c.data.clip_end = 3000; c.rotation_euler = (look - c.location).to_track_quat("-Z", "Y").to_euler(); s.camera = c; c.data.dof.use_dof = True; c.data.dof.focus_distance = 420; c.data.dof.aperture_fstop = .035
s.view_settings.view_transform = "AgX"
try: s.view_settings.look = "AgX - Medium High Contrast"
except Exception: pass
s.view_settings.exposure = .55; s.render.filepath = os.path.abspath(A[2]); bpy.ops.render.render(write_still=True)
