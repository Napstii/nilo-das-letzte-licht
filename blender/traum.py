"""Schlummerland: Gelaende (Decken und Matratzen auf Wolken), Wolkenballen.  blender -b --python traum.py -- terrain ballen"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zirkus_neu import *
import traum_common as tc
from mathutils.geometry import delaunay_2d_cdt

TEILE = (("ufer", "nacht"), ("schaf", "schaf2", "alb"), ("kind", "treppe"), ("mond", "bett"))
def terrain_0(): boden_(0)
def terrain_1(): boden_(1)
def terrain_2(): boden_(2)
def terrain_3(): boden_(3)
def boden_(teil):
    """vier Teile, damit sie nebeneinander gerechnet werden koennen"""
    out = []
    for n, i in [(n, tc.ISL[n]) for n in TEILE[teil]]:
        cell = .72; loops = []; klein = min(i["r"]) < 12
        R = tc.rand(n, .62); loops += [tc.versetzt(R, o) for o in (.25, 0., -.07, -.19, -.36, -.62, -1.15)]
        for P in tc.terrassen(n, .6): loops += [tc.versetzt(P, o) for o in (.62, .25, 0., -.07, -.19, -.36, -.62, -1.15)]
        lp = np.vstack(loops); xs = np.arange(R[:, 0].min(), R[:, 0].max(), cell); zs = np.arange(R[:, 1].min(), R[:, 1].max(), cell * .866); X, Z_ = np.meshgrid(xs, zs); X[1::2] += cell / 2; X, Z_ = X.ravel(), Z_.ravel()
        k = tc.abstand(R, X, Z_) < -1.6
        for P in tc.terrassen(n): d = tc.abstand(P, X, Z_); k &= ~((d > -1.6) & (d < 1.0))
        X, Z_ = X[k], Z_[k]; pts = np.vstack([lp, np.stack([X, Z_], 1)]); ed = []; b = 0
        for q in loops: m = len(q); ed += [(b + a, b + (a + 1) % m) for a in range(m)]; b += m
        V, _, F, _, _, _ = delaunay_2d_cdt([Vector(p) for p in pts], ed, [list(range(len(loops[0])))], 1, 1e-4, False); V = np.array([(v.x, v.y) for v in V]); c = tc.abstand(tc.rand(n), V[:, 0], V[:, 1]); H = tc.hoehe(n, V[:, 0], V[:, 1], c)
        kd = np.where(c < 0, -c, 0.)                                                 # Abstand zur naechsten Kante, an der es hinuntergeht (fuer die Paspel)
        for P in tc.terrassen(n): d = tc.abstand(P, V[:, 0], V[:, 1]); kd = np.where(d <= 0, np.minimum(kd, -d), kd); kd = np.where((d > 0) & (d < .5), 0., kd)
        fs = []
        for f in F:
            a, b_, d = [V[q] for q in f]; fl = (b_[0] - a[0]) * (d[1] - a[1]) - (b_[1] - a[1]) * (d[0] - a[0]); fs.append(tuple(f) if fl < 0 else tuple(f)[::-1])
        VV = np.stack([V[:, 0], -V[:, 1], H], 1); o = obj("gel", VV, fs, mat("m_traum")); print("INSEL", n, len(VV), len(fs), round(float(H.min()), 1), round(float(H.max()), 1)); bake_ao(o, rays=18, dist=2.6)
        ca = o.data.color_attributes["Color"]; cols = np.empty(len(V) * 4, np.float32); ca.data.foreach_get("color", cols); cols = cols.reshape(-1, 4); bd = tc.band(n, V[:, 0], V[:, 1]); wand = np.zeros(len(V))
        for P in [tc.rand(n)] + tc.terrassen(n): d = tc.abstand(P, V[:, 0], V[:, 1]); wand = np.maximum(wand, tc.st(-.12, .02, d) * (d < .3))
        nor = np.empty(len(V) * 3, np.float32); o.data.vertices.foreach_get("normal", nor); nor = nor.reshape(-1, 3); fa = np.array(fs); bpy.data.objects.remove(o)
        cols[:, 1] = tc.st(.35, .65, tc.vn(V[:, 0], V[:, 1], 7, 3)); cols[:, 2] = np.clip(.5 - (bd - tc.PB) * .5, 0, 1); cols[:, 3] = 1.; mi = V[fa].mean(1); key = np.stack([mi[:, 0] // 26, mi[:, 1] // 26], 1).astype(int)
        for u in np.unique(key, axis=0):
            q = fa[(key == u).all(1)]; w, inv = np.unique(q, return_inverse=True); p = obj(f"g_{n}_{u[0]}_{u[1]}-col", VV[w], inv.reshape(-1, 3).tolist(), mat("m_traum")); at_ = p.data.color_attributes.new("Color", "FLOAT_COLOR", "POINT"); at_.data.foreach_set("color", cols[w].ravel()); p.data.color_attributes.active_color = at_
            lv = np.empty(len(p.data.loops), np.int32); p.data.loops.foreach_get("vertex_index", lv); hz = np.stack([kd[w], 1 - wand[w]], 1).astype(np.float32); zo = np.stack([np.full(len(w), i["zone"]), 1 - np.clip(bd[w] / 4., 0, 1)], 1).astype(np.float32)
            for nm, A_ in (("UVMap", hz), ("UV2", zo)): l = p.data.uv_layers.new(name=nm); l.data.foreach_set("uv", A_[lv].ravel())
            p.data.normals_split_custom_set_from_vertices([tuple(v) for v in nor[w]]); out.append(p)
    export("gelaende_traum%d" % teil, out)

def ballen():
    """Wolkenballen: mehrere Kugeln zu einem weichen Koerper verschmolzen, Radius rund 1"""
    for k in range(3):
        reset(); r = random.Random(k * 7 + 3); mb = bpy.data.metaballs.new("m"); mb.resolution = .20; mb.threshold = .55; o = bpy.data.objects.new("m", mb); bpy.context.scene.collection.objects.link(o)
        def e(p, s): q = mb.elements.new(); q.co = p; q.radius = s
        e((0, 0, 0), 1.10)
        for j in range(9): a = j * 2.399 + k; h = (j / 8 - .45) * 1.0; d = .62 * math.sqrt(max(.1, 1 - h * h * .8)); e((C(a) * d, S(a) * d, h * .62), r.uniform(.55, .82))
        bpy.context.view_layer.update(); me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); q = bpy.data.objects.new("ballen", me); bpy.context.scene.collection.objects.link(q); bpy.data.objects.remove(o); displace(q, .07, 2.2, k); q.data.shade_smooth()
        rr = max(v.co.length for v in q.data.vertices); q.data.transform(Matrix.Scale(1.12 / rr, 4)); q.data.materials.clear(); q.data.materials.append(mat("wolke")); bake_ao(q, rays=16, dist=.9); print("TRI", len(q.data.polygons)); q.name = "ballen%d" % k; export("ballen%d" % k, [q])

if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
