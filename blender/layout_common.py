"""Gemeinsame Insel-Geometrie: wird von Blender (Meshes) und numpy (Kuesten-SDF) benutzt."""
import json, math, os, random
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def load():
    return json.load(open(os.path.join(ROOT, "level", "layout.json")))

def outline(isl):
    rnd = random.Random(isl["seed"] * 7919)
    h = [(k, 0.16 / k * rnd.uniform(0.5, 1.0), rnd.uniform(0, math.tau)) for k in (2, 3, 4, 5, 7)]
    def r(t):
        return 1.0 + sum(a * math.sin(k * t + p) for k, a, p in h)
    return r

def side_scale(isl, below):
    """Radius-Faktor in Abhaengigkeit der Tiefe unter der Oberkante (Meter)."""
    d = max(0.0, below)
    if isl["sand"] > 0.5:                       # flacher Strand
        return 1.0 + 0.16 * min(d, 4.0)
    f = 1.0 - 0.07 * min(d / 2.0, 1.0)          # Ueberhang der Grasnarbe
    return f + 0.10 * max(0.0, d - 3.0) / max(isl["depth"], 1)
