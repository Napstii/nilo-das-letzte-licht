"""Aquarialand: Mittellinien der Roehren und Gaenge, in Spielkoordinaten (x, y, z). Modelle und Aufbau lesen beide von hier.
   python3 blender/aqua_wege.py schreibt tools/aqua_wege.json fuer build_aqua.gd"""
import json, math, os
TANG = [(33, 6.8, -18), (40, 6.6, -17), (47, 7.4, -14), (53, 7.0, -8), (54, 7.6, -1), (50, 10, 4), (43, 12.5, 3), (38, 16, -4), (41, 17.2, -12), (48, 17, -18), (55, 14.6, -18), (59, 11.5, -23), (58, 9.5, -28)]
TANG_A = [(47, 7.4, -14), (46, 7.6, -20), (42, 8.4, -25)]                 # Sackgassen
TANG_B = [(41, 17.2, -12), (34, 18.2, -14), (28, 17.2, -10)]
RUTSCHE = [(93, 34, 50), (93, 33, 42), (92.5, 30.5, 31), (90, 28.5, 18), (80, 27, 8.5), (67, 25, 8), (55, 25, 15), (48, 23, 28), (54, 20, 41), (68, 18, 46), (82, 16, 42), (90, 13.5, 29), (85, 11.5, 14), (72, 10.5, 11), (58, 9.6, 17), (52, 8.8, 29), (59, 8.0, 40), (73, 7.6, 42.5), (84, 7.3, 34), (85, 7.2, 27)]
TANG_E = [(58, 9.5, -28), (53.5, 9.6, -33), (48.5, 9.9, -38)]               # Ausgang aus der letzten Kammer
GROTTE = [(82, 6.6, -17), (86, 7.4, -23), (89, 9.5, -31), (88.5, 11.5, -39), (83, 12.5, -45), (77, 11.5, -40), (76, 9.0, -32), (81, 8.2, -27.5)]
GROTTE_E = [(81, 8.2, -27.5), (80, 14, -26), (79, 19, -25)]
# ---- Filterwerk: Halle x -60..40, y 0..30, z -84.2..-134
ROHR = [(27, 5.5, -90), (32, 5.8, -91.5), (35.8, 6.5, -98), (36, 8, -112), (35, 11, -125), (28, 16, -130), (14, 21, -130.3), (-4, 24, -130), (-22, 25.6, -129), (-38, 26, -126), (-50, 26, -118), (-54.5, 26, -106), (-54.5, 26, -97)]
POST = [(14, 3.2, -92.5), (4, 3.2, -92.5), (-5, 3.6, -93), (-14, 5, -96), (-20, 8, -104), (-20, 11, -113), (-13, 13.6, -119), (-3, 14, -118), (6, 13, -112), (15, 11, -116), (24, 9, -113), (27.5, 7.4, -104), (22, 6.6, -98), (12, 8, -100), (4, 11, -104.5), (-5, 15, -101), (-12, 18, -95), (-4, 20, -90), (8, 19, -89.5), (18, 17, -94), (20, 16.4, -102), (13, 17, -108), (4, 17.5, -109)]
WEICHEN = [17.0, 37.0, 58.0, 81.0, 102.0, 111.5, 133.0, 153.0]                     # Meter ab Anfang; die zwei in der Mitte liegen dicht beieinander
# Schwamm: Knoten (i, j, k) auf einem Gitter; erst der Weg zum Licht, dann die Sackgassen
SCHWAMM_O = (-40, 11, -110)
SCHWAMM_WEG = [(3, 0, 2), (2, 0, 2), (2, 1, 2), (3, 1, 2), (3, 1, 1), (3, 2, 1), (2, 2, 1), (2, 1, 1), (1, 1, 1), (1, 0, 1), (0, 0, 1), (0, 1, 1), (0, 1, 0), (0, 2, 0)]
SCHWAMM_TOT = [[(2, 0, 2), (1, 0, 2), (0, 0, 2), (0, 1, 2)], [(3, 1, 1), (3, 0, 1), (3, 0, 0)], [(3, 2, 1), (3, 2, 2), (2, 2, 2), (1, 2, 2)], [(2, 1, 1), (2, 1, 0), (3, 1, 0), (3, 2, 0)], [(1, 1, 1), (1, 2, 1), (1, 2, 0)], [(1, 0, 1), (1, 0, 0), (2, 0, 0), (2, 0, 1)]]
def knoten(c):
    i, j, k = c; w = lambda s: math.sin(i * 12.9 + j * 78.2 + k * 37.7 + s) * .55
    return (SCHWAMM_O[0] - 9.6 + 6.4 * i + w(0), SCHWAMM_O[1] - 6.0 + 6.0 * j + w(1.7), SCHWAMM_O[2] - 6.5 + 6.5 * k + w(3.1))
SCHWAMM = [(-23.5, 5.2, -103.5)] + [knoten(c) for c in SCHWAMM_WEG]
SCHWAMM_T = [[knoten(c) for c in w] for w in SCHWAMM_TOT]
def _lauf(P, m):
    """Ort und Richtung bei Meter m auf der geglaetteten Linie"""
    f = fein(P, .5); l = 0.
    for a, b in zip(f, f[1:]):
        d = math.dist(a, b)
        if l + d >= m: t = (m - l) / d; return tuple(x + (y - x) * t for x, y in zip(a, b)), tuple((y - x) / d for x, y in zip(a, b))
        l += d
    return f[-1], (1, 0, 0)
def stummel(m, l=7.0):
    """Falscher Abzweig an einer Weiche: laeuft geradeaus weiter und biegt dorthin ab, wo weder die richtige Roehre noch der Blick der Kamera entlangfuehrt"""
    p, d = _lauf(POST, m); q, _ = _lauf(POST, m + l); f = fein(POST, 1.); best = None
    u = (-d[2], 0., d[0]); n = math.hypot(*u); u = tuple(a / n for a in u); v = (u[1] * d[2] - u[2] * d[1], u[2] * d[0] - u[0] * d[2], u[0] * d[1] - u[1] * d[0])
    for k in range(24):
        a = math.tau * k / 24; w = tuple(x * math.cos(a) + y * math.sin(a) for x, y in zip(u, v)); o = [tuple(x + y * t + z * .088 * t * t for x, y, z in zip(p, d, w)) for t in [l * i / 8 for i in range(9)]]; e = o[-1]
        raus = max(0, 2.6 - e[1], e[1] - 27, -24.5 - e[0], e[0] - 32, -130.5 - e[2], e[2] + 87.2)
        frei = min(math.dist((e[0], e[1] - 1.2, e[2]), x) for i, x in enumerate(f) if abs(i - m) > 11); weg = math.dist(e, q); g = min(frei, 7.) + min(weg, 7.) * 1.3 + .6 * abs(math.cos(a)) - 9. * raus
        if best is None or g > best[0]: best = (g, o, frei, weg)
    return best[1]
def fein(P, schritt=1.5):
    """Catmull-Rom wie Stroemung.fein in Godot"""
    o = []
    for i in range(len(P) - 1):
        a, b = P[i], P[i + 1]; p0 = P[i - 1] if i else tuple(2 * x - y for x, y in zip(a, b)); p3 = P[i + 2] if i + 2 < len(P) else tuple(2 * y - x for x, y in zip(a, b)); n = max(1, math.ceil(math.dist(a, b) / schritt))
        for j in range(n): t = j / n; o.append(tuple(.5 * (2 * q1 + (q2 - q0) * t + (2 * q0 - 5 * q1 + 4 * q2 - q3) * t * t + (3 * q1 - q0 - 3 * q2 + q3) * t ** 3) for q0, q1, q2, q3 in zip(p0, a, b, p3)))
    return o + [tuple(P[-1])]
if __name__ == "__main__":
    STUMMEL = [stummel(m) for m in WEICHEN]
    for m, q in zip(WEICHEN, STUMMEL): print("Weiche %.0f m: Abzweig endet %.1f m neben der Roehre" % (m, math.dist(q[-1], _lauf(POST, m + 8)[0])), [round(x, 1) for x in q[-1]])
    f = fein(POST, 1.); eng = [(round(i), round(j), round(math.dist(f[i], f[j]), 1)) for i in range(len(f)) for j in range(i + 8, len(f)) if math.dist(f[i], f[j]) < 4.2]; print("Roehre zu dicht an sich selbst:", eng[:8])
    for i, q in enumerate(STUMMEL): e = min((math.dist(q[-1], p), k) for k, p in enumerate(f) if abs(k - WEICHEN[i]) > 12); print(i, e)
    d = {k.lower(): v for k, v in globals().items() if k.isupper()}; json.dump(d, open(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "tools", "aqua_wege.json"), "w"))
    for k, v in d.items():
        if k not in ("tang", "rutsche", "grotte", "rohr", "post", "schwamm"): continue
        f = fein(v); print(k, "%.0f m" % sum(math.dist(a, b) for a, b in zip(f, f[1:])))
