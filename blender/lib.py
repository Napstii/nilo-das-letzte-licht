import bpy, math, os, sys, random
from mathutils import Vector, Matrix, Quaternion, Euler, noise
from mathutils.bvhtree import BVHTree
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import layout_common as lc
MODELS = os.path.join(lc.ROOT, "assets", "models")
TEX = os.path.join(lc.ROOT, "assets", "textures")
os.makedirs(MODELS, exist_ok=True)

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.context.scene.render.fps = 30

def mat(name, col=(.8, .8, .8), metal=0., rough=.5, emit=0., coat=0.):
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name)
    try: m.use_nodes = True
    except Exception: pass
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*col, 1); b.inputs["Metallic"].default_value = metal; b.inputs["Roughness"].default_value = rough
    if coat: b.inputs["Coat Weight"].default_value = coat
    if emit: b.inputs["Emission Color"].default_value = (*col, 1); b.inputs["Emission Strength"].default_value = emit
    m.diffuse_color = (*col, 1); return m

def obj(name, verts, faces, material=None, smooth=True, uvs=None):
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in verts], [], faces); me.update()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    if material: me.materials.append(material)
    if smooth: me.shade_smooth()
    if uvs:
        l = me.uv_layers.new(name="UVMap")
        for p in me.polygons:
            for li, vi in zip(p.loop_indices, p.vertices): l.data[li].uv = uvs[vi]
    return o

def lathe(name, prof, material, segs=32, center=(0, 0, 0), arc=math.tau):
    """prof: [(radius, z)] von unten nach oben"""
    v, f = [], []; n = len(prof)
    for i in range(segs):
        a = arc * i / segs
        for r, z in prof: v.append((center[0] + math.cos(a) * r, center[1] + math.sin(a) * r, center[2] + z))
    for i in range(segs):
        j = (i + 1) % segs
        for k in range(n - 1):
            a, b, c, d = i * n + k, j * n + k, j * n + k + 1, i * n + k + 1
            q = [a, b, c, d]
            if prof[k][0] < 1e-6: q = [a, c, d]
            elif prof[k + 1][0] < 1e-6: q = [a, b, c]
            f.append(q)
    o = obj(name, v, f, material); weld(o); return o

def weld(o, d=1e-5):
    import bmesh
    bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=d); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(o.data); bm.free(); o.data.shade_smooth()

def sphere(name, c, r, material, segs=24, rings=16, rot=None):
    r = (r, r, r) if isinstance(r, (int, float)) else r; v, f = [], []
    prof = [(math.sin(math.pi * k / rings), -math.cos(math.pi * k / rings)) for k in range(rings + 1)]
    prof[0] = (0, -1); prof[-1] = (0, 1); o = lathe(name, prof, material, segs)
    M = Matrix.Translation(c) @ ((rot.to_matrix().to_4x4()) if rot else Matrix()) @ Matrix.Diagonal((*r, 1)); o.data.transform(M); o.data.update(); return o

def tube(name, pts, rad, material, segs=12, cap=True):
    pts = [Vector(p) for p in pts]; n = len(pts); rad = rad if isinstance(rad, (list, tuple)) else [rad] * n
    v, f = [], []; up = None
    for i, p in enumerate(pts):
        t = (pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]).normalized()
        if up is None: up = t.orthogonal().normalized()
        up = (up - t * up.dot(t)).normalized(); s = t.cross(up)
        for k in range(segs):
            a = math.tau * k / segs; v.append(p + (up * math.cos(a) + s * math.sin(a)) * rad[i])
    for i in range(n - 1):
        for k in range(segs):
            q = (k + 1) % segs; f.append([i * segs + k, i * segs + q, (i + 1) * segs + q, (i + 1) * segs + k])
    if cap: f.append(list(range(segs))[::-1]); f.append([(n - 1) * segs + k for k in range(segs)])
    o = obj(name, v, f, material); weld(o); return o

def torus(name, c, R, r, material, a=32, b=10, rot=None):
    v, f = [], []
    for i in range(a):
        for j in range(b):
            u, w = math.tau * i / a, math.tau * j / b; v.append(((R + r * math.cos(w)) * math.cos(u), (R + r * math.cos(w)) * math.sin(u), r * math.sin(w)))
            f.append([i * b + j, ((i + 1) % a) * b + j, ((i + 1) % a) * b + (j + 1) % b, i * b + (j + 1) % b])
    o = obj(name, v, f, material); o.data.transform(Matrix.Translation(c) @ (rot.to_matrix().to_4x4() if rot else Matrix())); return o

def box(name, c, size, material, bevel=.04, segs=2, rot=None):
    x, y, z = [s / 2 for s in size]
    v = [(-x, -y, -z), (x, -y, -z), (x, y, -z), (-x, y, -z), (-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z)]
    o = obj(name, v, [[0, 3, 2, 1], [4, 5, 6, 7], [0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]], material)
    if bevel: mod(o, "BEVEL", width=bevel, segments=segs, harden_normals=False)
    o.data.transform(Matrix.Translation(c) @ (rot.to_matrix().to_4x4() if rot else Matrix())); return o

def mod(o, kind, **kw):
    m = o.modifiers.new("m", kind)
    for k, v in kw.items(): setattr(m, k, v)
    apply(o); return o
def apply(o):
    dg = bpy.context.evaluated_depsgraph_get(); dg.update(); me = bpy.data.meshes.new_from_object(o.evaluated_get(dg)); o.modifiers.clear(); o.data = me

def aussen(o):
    """Flaechen, die nach innen zeigen, umdrehen: sonst sieht man im Spiel durch sie hindurch.
    Erst innerhalb eines Stuecks alle gleich ausrichten (die Mehrheit gewinnt), dann geschlossene Koerper nach aussen drehen"""
    me = o.data; ids = {}; w = [ids.setdefault((round(v.co.x * 5e3), round(v.co.y * 5e3), round(v.co.z * 5e3)), len(ids)) for v in me.vertices]; F = []; kant = {}
    for i, p in enumerate(me.polygons):
        q = [w[k] for k in p.vertices]; F.append([(a, b) for a, b in zip(q, q[1:] + q[:1]) if a != b])
        for a, b in F[i]: kant.setdefault((min(a, b), max(a, b)), []).append((i, a < b))
    s = [0] * len(F); dreh = [False] * len(F)
    for i in range(len(F)):                                                          # gleich ausrichten
        if s[i]: continue
        s[i] = 1; st = [i]; teil = []
        while st:
            c = st.pop(); teil.append(c)
            for a, b in F[c]:
                k = kant[(min(a, b), max(a, b))]
                if len(k) != 2 or k[0][0] == k[1][0]: continue
                d = k[1] if k[0][0] == c else k[0]
                if not s[d[0]]: s[d[0]] = s[c] * (-1 if d[1] == (a < b) else 1); st.append(d[0])
        minus = sum(me.polygons[c].area for c in teil if s[c] < 0) > sum(me.polygons[c].area for c in teil if s[c] > 0)
        for c in teil: dreh[c] = (s[c] < 0) != minus
    up = list(range(len(ids)))
    def wurzel(a):
        while up[a] != a: up[a] = up[up[a]]; a = up[a]
        return a
    for p in me.polygons:
        for k in p.vertices[1:]: up[wurzel(w[k])] = wurzel(w[p.vertices[0]])
    vol = {}; offen = {wurzel(a) for (a, b), k in kant.items() if len(k) % 2}
    for i, p in enumerate(me.polygons): c = wurzel(w[p.vertices[0]]); vol[c] = vol.get(c, 0.) + p.center.dot(p.normal) * p.area * (-1 if dreh[i] else 1)
    um = [p for i, p in enumerate(me.polygons) if dreh[i] != ((c := wurzel(w[p.vertices[0]])) not in offen and vol[c] < -1e-7)]
    for p in um: p.flip()
    if um: me.update(); print("AUSSEN", o.name, len(um), "Flaechen gedreht")
def join(objs, name):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1: bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active; o.name = name; o.data.name = name; aussen(o); return o

def displace(o, amp, scale, seed=0, along=None):
    s = Vector((seed * 13.7, seed * 7.1, seed * 3.3)); ns = [v.normal.copy() for v in o.data.vertices]
    for v, n in zip(o.data.vertices, ns): v.co += (along or n) * noise.fractal(v.co * scale + s, 1.0, 2.1, 4) * amp
    o.data.update()

def bake_ao(o, others=(), rays=28, dist=1.2, mask=None, ground=None, power=1.):
    """Verdeckungsgrad -> Vertexfarbe.r ; g/b = freie Masken"""
    vs, fs = [], []
    for q in (o, *others):
        b = len(vs); vs += [q.matrix_world @ v.co for v in q.data.vertices]; fs += [[b + i for i in p.vertices] for p in q.data.polygons]
    if ground is not None: b = len(vs); vs += [Vector((x, y, ground)) for x, y in ((-99, -99), (99, -99), (99, 99), (-99, 99))]; fs.append([b, b + 1, b + 2, b + 3])
    t = BVHTree.FromPolygons(vs, fs); rnd = random.Random(1); dirs = []
    for i in range(rays):
        z = (i + .5) / rays; r = math.sqrt(1 - z); a = i * 2.39996; dirs.append(Vector((r * math.cos(a), r * math.sin(a), math.sqrt(z))))
    ca = o.data.color_attributes.get("Color") or o.data.color_attributes.new("Color", "BYTE_COLOR", "POINT")
    o.data.color_attributes.active_color = ca
    M = o.matrix_world
    for i, v in enumerate(o.data.vertices):
        n = (M.to_3x3() @ v.normal).normalized(); q = Vector((0, 0, 1)).rotation_difference(n); p = M @ v.co + n * .004; occ = 0
        for d in dirs:
            h = t.ray_cast(p, q @ d, dist)
            if h[0] is not None: occ += 1 - (h[3] / dist) * .8
        ao = max(.12, 1 - occ / rays) ** power; m = mask(v) if mask else (0, 0); ca.data[i].color = (ao, m[0], m[1], 1)

def wear(o):
    """Kanten-Maske (konvexe Kruemmung) in Vertexfarbe.g + Box-UV in Ruhepose (fuer Lackabplatzer)"""
    me = o.data; ca = me.color_attributes["Color"]; acc = [0.] * len(me.vertices); cnt = [0] * len(me.vertices)
    for e in me.edges:
        a, b = e.vertices; d = me.vertices[b].co - me.vertices[a].co
        if d.length < 1e-6: continue
        d.normalize(); acc[a] += -me.vertices[a].normal.dot(d); acc[b] += me.vertices[b].normal.dot(d); cnt[a] += 1; cnt[b] += 1
    for i in range(len(acc)):
        c = list(ca.data[i].color); c[1] = max(0., min(1., acc[i] / max(cnt[i], 1) * 2.2)); ca.data[i].color = c
    l = me.uv_layers.get("UVMap") or me.uv_layers.new(name="UVMap")
    for p in me.polygons:
        n = p.normal; ax = max(range(3), key=lambda k: abs(n[k]))
        for li, vi in zip(p.loop_indices, p.vertices): c = me.vertices[vi].co; l.data[li].uv = (c[(ax + 1) % 3], c[(ax + 2) % 3])
    fe = me.uv_layers.get("Fest")                          # eigene Abwicklung (Muetzen, Matratzenseiten), siehe uv_fest
    if fe:
        for a, b in zip(l.data, fe.data):
            if b.uv[0] or b.uv[1]: a.uv = b.uv
        me.uv_layers.remove(me.uv_layers["Fest"])
def uv_fest(o, fn):
    """Muster folgt der Form statt dem Kasten: fn(Punktnummer) -> (u, v) in Metern; Naht: Umfang springt nicht zurueck"""
    me = o.data; l = me.uv_layers.get("Fest") or me.uv_layers.new(name="Fest")
    for p in me.polygons:
        q = [fn(v) for v in p.vertices]; per = q[0][2] if len(q[0]) > 2 else 0
        for li, (u, *w) in zip(p.loop_indices, q):
            if per and max(a[0] for a in q) - u > per / 2: u += per
            l.data[li].uv = (u + 1e-3, w[0] + 1e-3)
    return o

def screw(name, p, d, r, m, dark):
    """Schlitzschraube mit Kopf in Richtung d"""
    q = Vector(d).normalized().to_track_quat("Z", "Y").to_matrix().to_4x4(); M = Matrix.Translation(p) @ q
    a = lathe(name, [(0, -r * .3), (r, -r * .3), (r, r * .22), (r * .75, r * .42), (0, r * .5)], m, 14); b = box(name + "s", (0, 0, r * .50), (r * 1.7, r * .30, r * .16), dark, 0)
    a.data.transform(M); b.data.transform(M @ Matrix.Rotation(random.Random(p[0] * 91 + p[2] * 37).random() * 3, 4, "Z")); return [a, b]

def export(name, objs=None, anim=False):
    bpy.ops.object.select_all(action="DESELECT")
    for o in (objs or bpy.data.objects): o.select_set(True)
    kw = dict(filepath=os.path.join(MODELS, name + ".glb"), export_format="GLB", use_selection=True, export_apply=not anim, export_yup=True, export_animations=anim, export_materials="EXPORT")
    props = bpy.ops.export_scene.gltf.get_rna_type().properties.keys()
    for k, v in dict(export_vertex_color="ACTIVE", export_all_vertex_colors=False, export_active_vertex_color_when_no_material=True, export_animation_mode="ACTIONS", export_force_sampling=True, export_optimize_animation_size=True, export_image_format="NONE", export_tangents=False).items():
        if k in props: kw[k] = v
    bpy.ops.export_scene.gltf(**kw)
    tri = sum(len(p.vertices) - 2 for o in (objs or bpy.data.objects) if o.type == "MESH" for p in o.data.polygons); print("EXPORT", name, "tris", tri)

# ---------- Rig ----------
def rig(name, bones):
    """bones: {name: (head, tail, parent)}"""
    ad = bpy.data.armatures.new(name); ao = bpy.data.objects.new(name, ad); bpy.context.scene.collection.objects.link(ao)
    bpy.context.view_layer.objects.active = ao; bpy.ops.object.mode_set(mode="EDIT")
    for n, (h, t, p) in bones.items():
        b = ad.edit_bones.new(n); b.head = h; b.tail = t
        if p: b.parent = ad.edit_bones[p]
    bpy.ops.object.mode_set(mode="OBJECT")
    for pb in ao.pose.bones: pb.rotation_mode = "QUATERNION"
    return ao

def weight(o, w):
    """w: Knochenname oder Funktion(co)->{bone: gewicht}"""
    for v in o.data.vertices:
        for b, x in (({w: 1.0}) if isinstance(w, str) else w(v.co)).items():
            g = o.vertex_groups.get(b) or o.vertex_groups.new(name=b); g.add([v.index], x, "REPLACE")

def bind(o, arm):
    o.parent = arm; m = o.modifiers.new("Armature", "ARMATURE"); m.object = arm

def set_pose(arm, pose):
    """Rotationen (Grad) um Armature-Achsen: +X = nach vorn neigen, Y = seitlich, Z = drehen; Blick = -Y"""
    for pb in arm.pose.bones:
        p = pose.get(pb.name, {}); p = {"r": p} if isinstance(p, tuple) else p
        B = pb.bone.matrix_local.to_3x3(); r = p.get("r", (0, 0, 0)); R = Euler([math.radians(a) for a in r], "XYZ").to_matrix()
        pb.rotation_quaternion = (B.inverted() @ R @ B).to_quaternion(); pb.location = B.inverted() @ Vector(p.get("l", (0, 0, 0)))
        s = p.get("s", (1, 1, 1)); S = B.inverted() @ Matrix.Diagonal(s) @ B; pb.scale = (S[0][0], S[1][1], S[2][2])

def action(arm, name, dur, fn, step=1):
    """fn(t 0..1) -> Pose"""
    if not arm.animation_data: arm.animation_data_create()
    act = bpy.data.actions.new(name); arm.animation_data.action = act; n = max(2, round(dur * 30)); last = {}
    for f in range(0, n + 1, step):
        set_pose(arm, fn(f / n))
        for pb in arm.pose.bones:
            q = pb.rotation_quaternion
            if pb.name in last and last[pb.name].dot(q) < 0: pb.rotation_quaternion = -q
            last[pb.name] = pb.rotation_quaternion.copy()
            for ch in ("location", "rotation_quaternion", "scale"): pb.keyframe_insert(ch, frame=f)
    act.use_fake_user = True
    tr = arm.animation_data.nla_tracks.new(); tr.name = name
    st = tr.strips.new(name, 0, act); tr.mute = True
    if hasattr(st, "action_slot") and act.slots: st.action_slot = act.slots[0]
    arm.animation_data.action = None

def ease(t): t = min(max(t, 0), 1); return t * t * (3 - 2 * t)
def keys(t, ks):
    """weiche Interpolation zwischen Posen [(zeit, pose)]"""
    for (a, p), (b, q) in zip(ks, ks[1:]):
        if t <= b: return blend(p, q, ease((t - a) / max(b - a, 1e-6)))
    return ks[-1][1]
def full(p): p = {"r": p} if isinstance(p, tuple) else p; return p.get("r", (0,) * 3), p.get("l", (0,) * 3), p.get("s", (1,) * 3)
def blend(p, q, k):
    o = {}
    for b in {*p, *q}:
        A, B = full(p.get(b, {})), full(q.get(b, {})); r, l, s = [tuple(x + (y - x) * k for x, y in zip(u, v)) for u, v in zip(A, B)]; o[b] = {"r": r, "l": l, "s": s}
    return o

# ---------- Vorschau ----------
def preview(path, cam, look, size=(700, 700), lens=50, samples=24, sun=3.5):
    s = bpy.context.scene; s.render.engine = "CYCLES"; s.cycles.samples = samples; s.cycles.use_denoising = True
    s.render.resolution_x, s.render.resolution_y = size
    c = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); s.collection.objects.link(c); c.location = cam; c.data.lens = lens
    c.rotation_euler = (Vector(look) - Vector(cam)).to_track_quat("-Z", "Y").to_euler(); s.camera = c
    l = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); l.data.energy = sun; l.data.angle = .1; l.rotation_euler = (math.radians(48), 0, math.radians(-40)); s.collection.objects.link(l)
    w = bpy.data.worlds.new("w"); s.world = w
    try: w.use_nodes = True
    except Exception: pass
    bg = next((n for n in w.node_tree.nodes if n.type == "BACKGROUND"), None); bg.inputs[0].default_value = (.45, .58, .8, 1); bg.inputs[1].default_value = .8
    s.view_settings.view_transform = "AgX"; s.render.filepath = path; bpy.ops.render.render(write_still=True)
    for o in (c, l): bpy.data.objects.remove(o)
