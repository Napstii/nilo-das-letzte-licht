"""Modelle fuer die Bin-Bin-Insel: Gelaende, Glitch-Ecksee, Stadt, Datenbank, Bauteilwald, Luefterpark, Tastenfeld.  blender -b --python cyber.py -- <gruppe...>"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zirkus_neu import *
import cyber_common as cy

# ================================================================ Gelaende: Zellen mit gebrochenen Kanten
def _stueck(name, V, F, COL, U1, U2, m, col=True):
    o = obj(name + ("-col" if col else ""), V, F, m, False); a = o.data.color_attributes.new("Color", "BYTE_COLOR", "POINT"); a.data.foreach_set("color", np.array(COL, np.float32).ravel()); o.data.color_attributes.active_color = a
    lv = np.empty(len(o.data.loops), np.int32); o.data.loops.foreach_get("vertex_index", lv)
    for nm, A in (("UVMap", U1), ("UV2", U2)): l = o.data.uv_layers.new(name=nm); l.data.foreach_set("uv", np.array(A, np.float32)[lv].ravel())
    return o
def terrain():
    H, Zo = cy.karte(); C_ = cy.C; k = .13; parts = {}; hx = lambda j, i: H[j, i] if 0 <= j < cy.NZ and 0 <= i < cy.NX else cy.LEER
    def teil(i, j): return parts.setdefault((i // 16, j // 16), ([], [], [], [], []))
    def vier(P, pts, ao, d, wand, zone):
        """Punkte in Spielachsen (x, y, z); UV = (Abstand zur Kante oder Tiefe an der Wand, Wand?), UV2.x = Zone"""
        V, F, K_, U1, U2 = P; b = len(V); F.append([b, b + 1, b + 2, b + 3])
        for p, a, q in zip(pts, ao, d): V.append((p[0], -p[2], p[1])); K_.append((a, a, a, 1)); U1.append((q, 1 - wand)); U2.append((zone, 0.))
    n = 0
    for j in range(cy.NZ):
        for i in range(cy.NX):
            h = H[j, i]
            if h < 0: continue
            x0, z0 = cy.X0 + i * C_, cy.Z0 + j * C_; P = teil(i, j); zo = Zo[j, i]; eck = []
            for di, dj in ((0, 0), (0, 1), (1, 1), (1, 0)):                    # gegen den Uhrzeiger von oben (x, z)
                nb = {(a, b): hx(j + dj + b, i + di + a) for a in (-1, 0) for b in (-1, 0)}; tief = {q: v < h - .01 for q, v in nb.items()}; hoch = any(v > h + .01 for v in nb.values())
                t = [q for q, v in tief.items() if v]; o = (-di, -dj); sx = sz = 0.                                      # Kante bricht von den tieferen Zellen weg
                if len(t) == 1: sx, sz = (k if t[0][0] else -k), (k if t[0][1] else -k)
                elif len(t) == 2 and t[0][0] == t[1][0]: sx = k if t[0][0] else -k
                elif len(t) == 2 and t[0][1] == t[1][1]: sz = k if t[0][1] else -k
                elif len(t) >= 2: sx, sz = (-k if o[0] else k), (-k if o[1] else k)
                eck.append((x0 + di * C_, z0 + dj * C_, sx, sz, 0. if any(tief.values()) else 2., .52 if hoch else 1.))
            vier(P, [(e[0] + e[2], h, e[1] + e[3]) for e in eck], [e[5] for e in eck], [e[4] for e in eck], 0, zo)
            for (a, b), (di, dj) in (((0, 1), (-1, 0)), ((1, 2), (0, 1)), ((2, 3), (1, 0)), ((3, 0), (0, -1))):
                u = hx(j + dj, i + di)
                if u >= h - .01: continue
                A, B = eck[a], eck[b]; unten = -1.4 if u == cy.LEER else (-.6 if u == cy.SEE else u)
                vier(P, [(A[0] + A[2], h, A[1] + A[3]), (A[0], h - k, A[1]), (B[0], h - k, B[1]), (B[0] + B[2], h, B[1] + B[3])], [1] * 4, [0, k, k, 0], 1, zo)
                ys = list(np.arange(h - k, unten, -2.)) + [unten]
                if len(ys) > 2 and ys[-2] - ys[-1] < .7: ys.pop(-2)
                for y1, y2 in zip(ys[:-1], ys[1:]):
                    q = lambda y: 1. if u < 0 or y > u + 1 else .5
                    vier(P, [(A[0], y1, A[1]), (A[0], y2, A[1]), (B[0], y2, B[1]), (B[0], y1, B[1])], [q(y1), q(y2), q(y2), q(y1)], [h - y1, h - y2, h - y2, h - y1], 1, zo)
            n += 1
    for r in cy.RAMPEN:
        x0, z0, x1, z1, ha, hb, d, zo = r; P = teil(int((x0 - cy.X0) // C_), int((z0 - cy.Z0) // C_)); L = (x1 - x0) if d[0] == "x" else (z1 - z0); m = max(2, int(L / 2)); w = (z1 - z0) if d[0] == "x" else (x1 - x0)
        def pt(t, s, dy=0.):
            """t laengs 0..1 (Anfang..Ende), s quer 0..1"""
            tt = t if d[1] == "+" else 1 - t; return ((x0 + tt * (x1 - x0), ha + (hb - ha) * t + dy, z0 + s * (z1 - z0)) if d[0] == "x" else (x0 + s * (x1 - x0), ha + (hb - ha) * t + dy, z0 + tt * (z1 - z0)))
        qs = [0, k / w, 2. / w, 1 - 2. / w, 1 - k / w, 1]; ds = [k, 0, 2, 2, 0, k]
        flip = (d[0] == "x") == (d[1] == "+")
        for e in range(m):
            t0, t1 = e / m, (e + 1) / m
            for s in range(1, 4):
                p = [pt(t0, qs[s]), pt(t0, qs[s + 1]), pt(t1, qs[s + 1]), pt(t1, qs[s])]; dd = [ds[s], ds[s + 1], ds[s + 1], ds[s]]
                if not flip: p, dd = p[::-1], dd[::-1]
                vier(P, p, [1] * 4, dd, 0, zo)
            for s0, s1, u in ((0, 1, 0), (4, 5, 1)):
                a, b = (qs[s1], qs[s0]) if u == 0 else (qs[s0], qs[s1]); f2 = flip if u == 1 else not flip
                p = [pt(t0, a), pt(t0, b, -k), pt(t1, b, -k), pt(t1, a)]; p = p if f2 else p[::-1]; dd = [0, k, k, 0]; vier(P, p, [1] * 4, dd, 1, zo)
                unt = min(ha, hb) - 1.6; q0, q1 = pt(t0, b, -k), pt(t1, b, -k); p = [q0, (q0[0], unt, q0[2]), (q1[0], unt, q1[2]), q1]; vier(P, p if f2 else p[::-1], [1, .7, .7, 1], [k, k + q0[1] - unt, k + q1[1] - unt, k], 1, zo)      # echte Tiefe, sonst zackt das Leuchtband
    print("ZELLEN", n); out = [_stueck(f"g_{a}_{b}", *P, mat("m_cyber")) for (a, b), P in parts.items()]; export("gelaende_cyber", out)
    # Glitch-Ecksee: ein Klotz je Zelle, Mitte der Zelle in UV
    V, F, K_, U1, U2 = [], [], [], [], []
    for j in range(cy.NZ):
        for i in range(cy.NX):
            if H[j, i] != cy.SEE: continue
            x, z = cy.X0 + (i + .5) * C_, cy.Z0 + (j + .5) * C_; b = len(V); rand = min(1., min([math.hypot(a, c) for a in range(-3, 4) for c in range(-3, 4) if hx(j + c, i + a) != cy.SEE] or [4]) / 4)
            for y in (0, -1.1): V += [(x + a, -(z + c), y) for a, c in ((-1, -1), (-1, 1), (1, 1), (1, -1))]
            K_ += [(rand, 0, 0, 1)] * 4 + [(rand, 1, 0, 1)] * 4; U1 += [(x, 1 - z)] * 8; U2 += [(0, 0), (0, 1), (1, 1), (1, 0)] * 2
            F += [[b, b + 1, b + 2, b + 3]] + [[b + q, b + 4 + q, b + 4 + (q + 1) % 4, b + (q + 1) % 4] for q in range(4)]
    o = _stueck("glitchsee", V, F, K_, U1, U2, mat("m_glitch"), False); export("glitchsee", [o])
    reset(); export("wolkenklotz", [box("wk", (0, 0, 0), (1, 1, 1), mat("m_wolkenklotz"), 0)])

if __name__ == "__main__":
    for n in sys.argv[sys.argv.index("--") + 1:]: reset(); globals()[n]()
