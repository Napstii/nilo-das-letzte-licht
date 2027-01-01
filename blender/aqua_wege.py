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
def fein(P, schritt=1.5):
    """Catmull-Rom wie Stroemung.fein in Godot"""
    o = []
    for i in range(len(P) - 1):
        a, b = P[i], P[i + 1]; p0 = P[i - 1] if i else tuple(2 * x - y for x, y in zip(a, b)); p3 = P[i + 2] if i + 2 < len(P) else tuple(2 * y - x for x, y in zip(a, b)); n = max(1, math.ceil(math.dist(a, b) / schritt))
        for j in range(n): t = j / n; o.append(tuple(.5 * (2 * q1 + (q2 - q0) * t + (2 * q0 - 5 * q1 + 4 * q2 - q3) * t * t + (3 * q1 - q0 - 3 * q2 + q3) * t ** 3) for q0, q1, q2, q3 in zip(p0, a, b, p3)))
    return o + [tuple(P[-1])]
if __name__ == "__main__":
    d = {k.lower(): v for k, v in globals().items() if k.isupper()}; json.dump(d, open(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "tools", "aqua_wege.json"), "w"))
    for k, v in d.items(): f = fein(v); print(k, "%.0f m" % sum(math.dist(a, b) for a, b in zip(f, f[1:])))
