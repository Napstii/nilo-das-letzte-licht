"""Was Perla verkauft: alter Taucherhelm aus Kupfer und ein Kleid aus schimmernden Fischschuppen. In Nilos Koerpermassen gebaut"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aqua_stoff import *
from traum_ufer import brett, schild
from traum_teile import fein
HZ = .93
def auf(o, p, n): return M(o, T(*p) @ Vector(n).to_track_quat("Z", "Y").to_matrix().to_4x4())
def helm():
    """Umschliesst Nilos ganze Laterne samt Deckel und Ring. Vorn das grosse Bullauge, offen, das Glas ist hochgeklappt"""
    K, ME_ = A_("kupfer"), A_("messing"); R = lambda z: float(np.interp(z, [.72, .76, .82, .93, 1.05, 1.15, 1.25, 1.33, 1.39, 1.435, 1.46], [.262, .292, .325, .345, .345, .334, .300, .252, .190, .110, 0]))
    zz = np.concatenate([np.linspace(.735, 1.40, 46), np.linspace(1.405, 1.46, 10)]); ho = lathe("ho", [(R(z), z) for z in zz] + [(max(0, R(z) - .016), z - .012) for z in zz[::-1][1:]] + [(R(.735), .735)], K, 72)
    bpy.context.view_layer.objects.active = ho; welded(ho); loch = [((0, -.5, HZ + .005), (0, -1, 0), .205), ((.5, .03, HZ + .03), (1, 0, 0), .088), ((-.5, .03, HZ + .03), (-1, 0, 0), .088)]
    for c, n, r in loch: cu = lathe("cu", [(0, 0), (r, 0), (r, .36), (0, .36)], K, 48); auf(cu, tuple(Vector(c) - Vector(n) * 0), tuple(-Vector(n))); schneid(ho, cu)
    rr = random.Random(8)
    for v in ho.data.vertices:                                               # Beulen vom langen Gebrauch
        for d, t_, b in (((.20, -.12, 1.30), .012, .10), ((-.27, .16, 1.10), .014, .11), ((.10, .30, .98), .010, .09)):
            l = (v.co - Vector(d)).length
            if l < b: v.co -= Vector((v.co.x, v.co.y, (v.co.z - 1.05) * .8)).normalized() * t_ * (1 - l / b) ** 2 * 1.6
    ps = [ho]
    # Ring ums grosse Bullauge, mit acht Schrauben, oben ein Scharnier
    y0 = -math.sqrt(R(HZ) ** 2 - .205 ** 2) - .012; ps += [M(lathe("rg", [(.190, -.050), (.236, -.050), (.240, -.030), (.240, .016), (.230, .028), (.204, .030), (.196, .018), (.190, -.050)], ME_, 56), T(0, y0, HZ + .005) @ Rx(PI / 2))]
    for i in range(8): a = math.tau * (i + .5) / 8; ps += [M(lathe("sr", [(0, .024), (.014, .024), (.014, .036), (.010, .042), (0, .042)], ME_, 6), T(C(a) * .218, y0, HZ + .005 + S(a) * .218) @ Rx(PI / 2))]
    sch = Vector((0, y0 - .030, HZ + .236)); ps += [M(tube("sn", [(-.052, 0, 0), (.052, 0, 0)], .014, ME_, 10), T(*sch))] + [M(box("sb", (s * .030, .014, -.010), (.024, .040, .040), ME_, .005, 2), T(*sch)) for s in (-1, 1)]
    klapp = T(*sch) @ Rx(-math.radians(152))                                                                       # Fenster steht hochgeklappt wie ein Visier
    fe = [M(lathe("fr", [(.168, -.012), (.212, -.012), (.216, 0), (.212, .012), (.168, .012), (.168, -.012)], ME_, 48), Rx(PI / 2)), M(lathe("gl", [(0, -.004), (.170, -.004), (.170, .004), (0, .004)], mat("a_glas_klar"), 40), Rx(PI / 2)), box("zu", (0, 0, .018), (.030, .024, .030), ME_, .005, 2), M(lathe("fl", [(0, -.014), (.012, -.014), (.012, .026), (0, .026)], ME_, 10), T(0, -.012, -.428) @ Rx(PI / 2)), box("fk", (0, -.034, -.428), (.050, .010, .016), ME_, .004, 2)]
    for o in fe: M(o, klapp @ (T(0, 0, -.214) if o.name.startswith(("fr", "gl")) else Matrix())); ps.append(o)
    # kleine Seitenfenster mit Gitter
    for s in (-1, 1):
        x0 = math.sqrt(R(HZ + .03) ** 2 - .088 ** 2); J = T(s * x0, .03, HZ + .03) @ Ry(s * PI / 2)
        ps.append(M(lathe("r2", [(.076, -.020), (.106, -.020), (.110, .004), (.106, .020), (.086, .022), (.078, .014), (.076, -.020)], ME_, 36), J)); ps.append(M(lathe("g2", [(0, -.004), (.080, -.004), (.080, .004), (0, .004)], mat("a_glas_tuerkis"), 28), J))
        for k in (-1, 0, 1): w = math.sqrt(.090 ** 2 - (k * .040) ** 2); ps += [M(tube("gt", [(k * .040, -w, .016), (k * .040, -w * .5, .030), (k * .040, w * .5, .030), (k * .040, w, .016)], .0055, ME_, 7), J), M(tube("gt", [(-w, k * .040, .016), (-w * .5, k * .040, .030), (w * .5, k * .040, .030), (w, k * .040, .016)], .0055, ME_, 7), J)]
    # Halsring, Nahtband ueber den Scheitel mit Nieten, Ventil und Luftstutzen hinten
    ps.append(lathe("hr", [(.255, .708), (.300, .708), (.312, .722), (.312, .748), (.300, .762), (.286, .764), (.262, .740), (.255, .708)], ME_, 60))
    for i in range(16): a = math.tau * i / 16; ps.append(M(lathe("ni", [(0, .012), (.010, .010), (.012, 0), (0, 0)], ME_, 9), T(C(a) * .309, S(a) * .309, .735) @ Rz(a) @ Ry(PI / 2)))
    band = lambda a: (0, S(a) * (R(1.05 + .41 * C(a)) if abs(a) < 1.3 else .334), 1.05 + .41 * C(a))
    bp = [(0, math.copysign(R(z) + .003, s), z) for s, zs in ((1, np.linspace(.80, 1.45, 24)),) for z in zs]; bp = [p for p in bp] + [(0, 0, 1.463)] + [(0, -R(z) - .003, z) for z in np.linspace(1.45, 1.235, 9)]
    B_ = [Vector(p) for p in bp]; NO = []; V, Fa = [], []
    for i, p in enumerate(B_): t = (B_[min(i + 1, len(B_) - 1)] - B_[max(i - 1, 0)]).normalized(); NO.append(Vector((0, t.z, -t.y)) if t.z > 0 or p.y > 0 else Vector((0, t.z, -t.y)))
    for p, n in zip(B_, NO): V += [(x, p.y + n.y * h, p.z + n.z * h) for x, h in ((-.024, -.006), (-.021, .006), (.021, .006), (.024, -.006))]
    Fa = [(i * 4 + j, i * 4 + j + 1, i * 4 + j + 5, i * 4 + j + 4) for i in range(len(B_) - 1) for j in range(3)]; bd = obj("bd", V, Fa + [(3, 2, 1, 0), tuple(len(V) - 4 + j for j in range(4))], ME_); welded(bd); ps.append(bd)
    for p, n in list(zip(B_, NO))[2::3]: ps += [auf(lathe("ni", [(0, .0085), (.0070, .006), (.0085, 0), (0, 0)], ME_, 8), (s * .013, p.y + n.y * .0055, p.z + n.z * .0055), tuple(n)) for s in (-1, 1)]
    ps += [auf(lathe("st", [(0, -.03), (.040, -.03), (.040, .020), (.030, .024), (.030, .062), (.044, .066), (.044, .086), (.026, .090), (0, .070)], ME_, 20), (.10, R(.95) * .94, .96), (.28, .92, .10))]
    ps += [auf(lathe("vt", [(0, -.03), (.046, -.03), (.046, .012), (.036, .018), (.034, .036), (0, .040)], ME_, 20), (-.205, .228, 1.04), (-.66, .74, .10))] + [auf(M(box("fg", (0, 0, .030), (.085, .016, .022), A_("rot"), .005, 2), Rz(.5)), (-.232, .258, 1.045), (-.66, .74, .10)), auf(lathe("fa", [(0, -.01), (.014, -.01), (.014, .046), (0, .050)], ME_, 10), (-.232, .258, 1.045), (-.66, .74, .10))]
    o = join(ps, "taucherhelm"); bake_ao(o, rays=14, dist=.14); wear(o); export("taucherhelm", [o], False)
def welded(o):
    import bmesh; bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.0004); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free()
def schneid(o, cu):
    welded(cu); m = o.modifiers.new("b", "BOOLEAN"); m.operation = "DIFFERENCE"; m.object = cu; m.solver = "EXACT"; bpy.context.view_layer.objects.active = o; bpy.ops.object.modifier_apply(modifier="b"); bpy.data.objects.remove(cu, do_unlink=True)
def schuppen():
    """Kleid aus vier Reihen ueberlappender Schuppen, Kragen aus Flossenstrahlen, hinten eine kleine Schwanzflosse unter dem Aufziehschluessel"""
    R = lambda z: float(np.interp(z, [.30, .32, .345, .43, .52, .60, .648, .67], [.236, .234, .226, .212, .196, .178, .164, .154])); ps = []; F = ("schuppe0", "schuppe1", "schuppe2", "schuppe3"); N = (17, 16, 15, 14, 13); Z = (.352, .416, .480, .540, .596)
    for j, z in enumerate(Z):
        for i in range(N[j]):
            a = math.tau * (i + .5 * (j % 2)) / N[j]; w = math.pi * R(z) / N[j] * 1.17; h = .086; V, Fa = [], []; nu, nv = 8, 6
            for p in range(nv + 1):
                t = p / nv; z_ = z + .030 - h * t; br = w * (1 if t < .45 else math.sqrt(max(.0, 1 - ((t - .45) / .55) ** 2))); 
                for q in range(nu + 1): u = -1 + 2 * q / nu; b = a + u * br / R(z); rr = R(max(.31, z_)) + .008 + .016 * t + .010 * (1 - u * u) * (.4 + .6 * t); V.append((C(b) * rr, S(b) * rr, z_))
            for p in range(nv):
                for q in range(nu): k = p * (nu + 1) + q; Fa.append((k, k + nu + 1, k + nu + 2, k + 1))
            o = obj("s", V, Fa, mat(F[(i * 3 + j * 2 + (i // 4)) % 4])); welded_rand(o); mod(o, "SOLIDIFY", thickness=.006, offset=-1.); ps.append(o)
    ps += [torus("sa", (0, 0, .318), .240, .010, mat("schuppe2"), 54, 8), torus("kr", (0, 0, .638), .172, .012, A_("messing"), 48, 8)]
    # Kragen: Haut zwischen Strahlen, vorn offen, damit Schal und Gesicht frei bleiben
    n = 15; V, Fa = [], []; A0, A1 = -PI / 2 + .55, 1.5 * PI - .55
    for i in range(n * 2 - 1):
        a = A0 + (A1 - A0) * i / (n * 2 - 2); aus = (.118 if i % 2 == 0 else .086) * (1 - .25 * abs(2 * i / (n * 2 - 2) - 1) ** 3)
        for k in range(5): t = k / 4; r = .176 + aus * t; V.append((C(a) * r, S(a) * r, .636 + .030 * t - .060 * t * t + (.008 * (-1) ** i) * t))
    for i in range(n * 2 - 2):
        for k in range(4): q = i * 5 + k; Fa.append((q, q + 5, q + 6, q + 1))
    ha = obj("haut", V, Fa, A_("koralle")); mod(ha, "SOLIDIFY", thickness=.005, offset=0.); ps.append(ha)
    for i in range(0, n * 2 - 1, 2): ps.append(tube("ra", [V[i * 5 + k] for k in range(5)], [.007, .007, .006, .005, .003], A_("gelb"), 6))
    # Schwanzflosse
    def blatt(s):
        V, Fa = [], []; M_ = 7
        for i in range(M_ + 1):
            e = math.radians(8 + 62 * i / M_); l = .150 * (1 - .22 * math.sin(PI * i / M_)) * (1.0 + .05 * (-1) ** i)
            for k in range(6): t = k / 5; V.append((.004 * (-1) ** i * t + .02 * t * t, .225 + C(e) * l * t + .01, .372 + s * S(e) * l * t))
        for i in range(M_):
            for k in range(5): q = i * 6 + k; Fa.append((q, q + 1, q + 7, q + 6) if s > 0 else (q, q + 6, q + 7, q + 1))
        o = obj("fl", V, Fa, A_("koralle")); mod(o, "SOLIDIFY", thickness=.006, offset=0.); return [o] + [tube("ra", [V[i * 6 + k] for k in range(6)], [.008, .007, .006, .005, .004, .003], A_("gelb"), 6) for i in range(0, M_ + 1)]
    ps += blatt(1) + blatt(-1) + [sphere("wu", (0, .222, .368), (.034, .040, .030), A_("gelb"), 16, 10)]
    o = join(ps, "schuppenkleid"); bake_ao(o, rays=14, dist=.10); wear(o); export("schuppenkleid", [o], False)
def welded_rand(o): pass
haupt(globals())
