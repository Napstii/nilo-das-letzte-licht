"""Schauspiel-Helfer: Posen in Sekunden, Nachlauf je Koerperteil, Fuss-IK, Blinzeln, lebendiges Halten."""
import math, bpy
from lib import action, full, set_pose
S, C = math.sin, math.cos
HIP, KNEE = .335, .12                                   # Huefthoehe, Laenge Ober-/Unterschenkel
FOOT = (0., .095, 0.)                                   # Knoechel: vor, hoch, Neigung (+ = Zehen runter)
LAG = {"spine": .035, "head": .075, "arm": .05, "fore": .10, "hand": .14, "ear": .12}
def lag(b): return LAG.get(b.split(".")[0], 0.)
def e_io(t): return t * t * (3 - 2 * t)
def e_out(t): return 1 - (1 - t) ** 3
def e_in(t): return t ** 3
def e_over(t): c = 1.9; return 1 + (c + 1) * (t - 1) ** 3 + c * (t - 1) ** 2      # schiesst ueber und federt zurueck
def e_lin(t): return t
def spline(ks, u, per=1.0):
    """geschlossene Catmull-Rom-Kurve durch [(u, werte...)]"""
    n = len(ks); u %= per; i = max(k for k in range(n) if ks[k][0] <= u)
    def P(j): q, r = divmod(j, n); return (ks[r][0] + q * per, ks[r][1:])
    (t0, a), (t1, b), (t2, c), (t3, d) = P(i - 1), P(i), P(i + 1), P(i + 2); h = t2 - t1; x = (u - t1) / h; o = []
    for A, B, D, E in zip(a, b, c, d):
        m1 = (D - A) / (t2 - t0) * h; m2 = (E - B) / (t3 - t1) * h; o.append((2 * x ** 3 - 3 * x * x + 1) * B + (x ** 3 - 2 * x * x + x) * m1 + (-2 * x ** 3 + 3 * x * x) * D + (x ** 3 - x * x) * m2)
    return o
def rot(p, piv, deg):
    a = math.radians(deg); f, z = p[0] - piv[0], p[1] - piv[1]; return piv[0] + f * C(a) + z * S(a), piv[1] - f * S(a) + z * C(a)
def legs(p, L=FOOT, R=FOOT, k=1.):
    """setzt Beinwinkel so, dass die Knoechel genau auf L/R stehen; k mischt mit vorhandenen Winkeln"""
    p = {b: dict(zip("rls", full(v))) for b, v in p.items()}; g = lambda b: p.get(b, {"r": (0, 0, 0), "l": (0, 0, 0)})
    bx, hx = g("body")["r"][0], g("hips")["r"][0]; h = rot(rot((0, HIP), (0, .36), hx), (0, .62), bx); h = (h[0] - g("body")["l"][1], h[1] + g("body")["l"][2])
    for n, (f, z, pt) in ((".L", L), (".R", R)):
        df, dz = f - h[0], z - h[1]; D = min(max(math.hypot(df, dz), .06), 2 * KNEE - .0006); a = math.degrees(math.atan2(-df, -dz)); b = math.degrees(math.acos(D / (2 * KNEE)))
        for nm, v in (("thigh", a - b - bx - hx), ("shin", 2 * b), ("foot", pt - a - b)):
            o = g(nm + n)["r"]; p[nm + n] = {"r": (o[0] + (v - o[0]) * k, o[1], o[2]), "l": (0, 0, 0), "s": (1, 1, 1)}
    return p
def mixp(p, q, k):
    o = {}
    for b in {*p, *q}: o[b] = {n: tuple(x + (y - x) * k for x, y in zip(u, v)) for n, u, v in zip("rls", full(p.get(b, {})), full(q.get(b, {})))}
    return o
def act(arm, name, dur, ks, base=None, limb=None, blinks=(), hold=.8, over=None, stepped=None):
    """ks: [(sekunde, pose, easing)]. Sonderkanaele: '@L'/'@R' = Fussziel, '@ik' = 1 Fuesse fest / 0 frei. over(t, pose) legt etwas darueber."""
    base = base or {}; D = {"@L": FOOT, "@R": FOOT, "@ik": (1, 0, 0), "@hk": (0, 0, 0)}
    K = [(k[0], {**{b: ({"r": v} if isinstance(v, tuple) else v) for b, v in {**D, **base, **k[1]}.items()}}, k[2] if len(k) > 2 else e_io) for k in ks]
    for h in ("@HL", "@HR"):
        have = [k[1][h] for k in K if h in k[1]]
        if have:
            last = have[0]
            for k in K: last = k[1].setdefault(h, last)
    names = {b for k in K for b in k[1]}
    def at(b, t):
        if t <= K[0][0]: return full(K[0][1].get(b, {}))
        for (a, p, _), (c, q, e) in zip(K, K[1:]):
            if t <= c: x = e((t - a) / max(c - a, 1e-6)); A, B = full(p.get(b, {})), full(q.get(b, {})); return tuple(tuple(u + (v - u) * x for u, v in zip(m, n)) for m, n in zip(A, B))
        return full(K[-1][1].get(b, {}))
    def f(u):
        t = u * dur; ts = stepped(t) if stepped else t
        p = {b: dict(zip("rls", at(b, ts - (0 if stepped else lag(b))))) for b in names}; L, R, ik = p.pop("@L")["r"], p.pop("@R")["r"], p.pop("@ik")["r"][0]; hk = p.pop("@hk")["r"]; HL, HR = p.pop("@HL", {"l": (.25, -.10, .45)})["l"], p.pop("@HR", {"l": (-.25, -.10, .45)})["l"]
        for b, a, w in (("spine", 1., 1.7), ("head", 1.3, 1.1)):                          # nie ganz stillstehen
            q = p.setdefault(b, {"r": (0, 0, 0), "l": (0, 0, 0), "s": (1, 1, 1)}); r = q["r"]; q["r"] = (r[0] + hold * a * S(t * w * 1.9), r[1] + hold * a * .7 * S(t * w * 1.3 + 1), r[2] + hold * a * S(t * w + 2))
        for b0 in blinks:
            k = max(0, 1 - abs(t - b0) / .075)
            for e in ("eye.L", "eye.R"):
                if k > 0: q = p.setdefault(e, {"r": (0, 0, 0), "l": (0, 0, 0), "s": (1, 1, 1)}); q["s"] = (q["s"][0], q["s"][1], q["s"][2] * (1 - .92 * k))
        p = hands(p, HL, HR, hk[0], hk[1], limb or ARM)
        if ik > 0: p = legs(p, L, R, ik)
        return over(t, p) if over else p
    action(arm, name, dur, f)
def lowest(arm, o, pose):
    """tiefster Punkt der Figur in dieser Pose"""
    set_pose(arm, pose); bpy.context.view_layer.update(); d = bpy.context.evaluated_depsgraph_get(); e = o.evaluated_get(d); m = e.to_mesh(); z = min((e.matrix_world @ v.co).z for v in m.vertices); e.to_mesh_clear(); return z

# ---------- Haende: Ziel relativ zur Brust (Ruhepose). '@HL'/'@HR' = Handgelenk als "l", '@hk' = Gewicht links/rechts
from mathutils import Vector as V3, Matrix as M3, Euler as EU, Quaternion as QU
ARM = {"s": (.182, 0, .590), "e": (.278, .005, .492), "h": (.352, -.015, .392), "pole": (.6, .55, -.75)}
def frame(d, pole):
    x = d.normalized(); z = x.cross(pole).normalized(); y = z.cross(x); return M3((x, y, z)).transposed()
def hands(p, HL, HR, kl, kr, arm=ARM):
    for n, sx, T, k in ((".L", 1, HL, kl), (".R", -1, HR, kr)):
        if k <= 0: continue
        m = lambda q: V3((q[0] * sx, q[1], q[2])); s, e, h, po = m(arm["s"]), m(arm["e"]), m(arm["h"]), m(arm["pole"]); a, b = (e - s).length, (h - e).length
        d = V3(T) - s; D = min(max(d.length, abs(a - b) + .01), a + b - .002); u = d.normalized(); pp = (po - u * po.dot(u)).normalized(); c = (a * a + D * D - b * b) / (2 * a * D); E_ = s + u * a * c + pp * a * math.sqrt(max(0, 1 - c * c)); H = s + u * D
        r0 = (h - e).normalized(); ref = (e - s).cross(h - e); ref = ref if ref.length > 1e-4 else V3((0, 1, 0)); q0 = frame(e - s, po - (e - s).normalized() * po.dot((e - s).normalized())); q1 = frame(E_ - s, pp); Ra = q1 @ q0.transposed()
        f0 = frame(h - e, po); f1 = frame(H - E_, pp); Rf = Ra.transposed() @ (f1 @ f0.transposed())
        for nm, R in (("arm", Ra), ("fore", Rf)):
            o = p.setdefault(nm + n, {"r": (0, 0, 0), "l": (0, 0, 0), "s": (1, 1, 1)}); q = EU([math.radians(x) for x in o["r"]], "XYZ").to_quaternion().slerp(R.to_quaternion(), min(k, 1)); o["r"] = tuple(math.degrees(x) for x in q.to_euler("XYZ"))
    return p
