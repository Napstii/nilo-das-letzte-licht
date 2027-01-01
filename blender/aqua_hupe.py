"""Blubberhupe fuer N0L1: alte Ballhupe mit einer Schlinge im Rohr.  blender -b --python aqua_hupe.py -- hupe"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aqua_stoff import *
def horn(m, k=1.):
    """liegt in der x-z-Ebene um den Ursprung, Trichter nach -y (vorn), Ball nach +y"""
    p = [(0, .145, 0), (0, .10, 0), (0, .05, 0)] + [(.0 + .030 * (i / 20), .005 + .052 * -S(math.tau * i / 20) * -1 * -1, .052 - .052 * C(math.tau * i / 20)) for i in range(1, 20)] + [(.030, -.05, 0), (.028, -.10, 0), (.026, -.15, 0)]
    R = [.010, .011, .012] + [.0125 + .003 * i / 19 for i in range(19)] + [.017, .020, .024]
    o = [tube("ro", p, R, m["messing"], 16)]
    tr = lathe("tr", [(.020, -.02), (.026, .0), (.034, .035), (.048, .070), (.072, .098), (.100, .112), (.106, .116), (.106, .122), (.098, .122), (.068, .106), (.042, .074), (.026, .035), (.014, .01), (0, .008)], m["messing"], 40); M(tr, T(.026, -.135, 0) @ Rx(PI / 2)); o.append(tr)
    o.append(M(torus("rd", (0, 0, 0), .104, .006, m["messing"], 40, 8), T(.026, -.255, 0) @ Rx(PI / 2)))
    ba = lathe("ba", [(0, -.085), (.030, -.082), (.058, -.064), (.076, -.030), (.080, .005), (.070, .042), (.044, .072), (.024, .084), (.018, .100), (0, .100)], m["ball"], 40); M(ba, T(0, .235, 0) @ Rx(PI / 2)); o.append(ba)
    for z in (-.030, .030): r = .0785 if z < 0 else .0735; o.append(M(torus("rl", (0, 0, 0), r, .0035, m["ball"], 36, 6), T(0, .235 - z, 0) @ Rx(PI / 2)))
    o.append(M(lathe("kr", [(.014, 0), (.027, 0), (.029, .006), (.029, .022), (.024, .028), (.012, .030)], m["messing"], 22), T(0, .158, 0) @ Rx(PI / 2)))
    o += [M(torus("kl", (0, 0, 0), .0165, .004, m["stahl"], 16, 6), T(.015, -.03, 0) @ Rx(PI / 2))]
    return o
def hupe():
    import n0l1 as nl; m = nl.mats(); m["ball"] = Q_("rot"); H = lambda *p: Vector(p) - nl.HALT; W_ = H(-.235, .250, .655)
    P = [box("block", (0, .004, -.012), (.070, .052, .040), m["messing"], .010, 2), box("riegel", (0, .036, -.012), (.034, .014, .020), m["rot"], .004, 2), tube("rohr", [p for p, _ in nl.bogen([H(-.02, .30, .312), H(-.150, .335, .318), H(-.235, .330, .400), H(-.235, .300, .56), H(-.235, .250, .640)], 24)], .017, m["stahl"], 14), M(lathe("sch", [(.020, -.02), (.030, -.018), (.030, .012), (.018, .016)], m["messing"], 18), T(*(W_ + Vector((0, 0, -.03)))))]
    o = join(P, "automat"); bake_ao(o, rays=30, dist=.2); wear(o); o.name = "automat"
    lauf = join(horn(m), "lauf"); bake_ao(lauf, rays=30, dist=.14); wear(lauf); lauf.name = "lauf"; lauf.location = W_ + Vector((0, -.02, .0)); export("aufsatz_hupe", [o, lauf]); lauf.hide_render = True; bpy.data.objects.remove(o)
    b = join(horn(m), "bild"); bake_ao(b, rays=30, dist=.14); wear(b); M(b, T(-.27, 0, .68) @ Ry(-.10) @ Rz(-1.02) @ Rx(-.30) @ Matrix.Scale(1.12, 4)); mat("r_glas", (.75, .92, .95), 0, .05)
    for q in bpy.data.materials:
        if q.name in ("q_rot",) and q.node_tree: next(n for n in q.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (.72, .05, .05, 1)
    nl.bildchen("hupe", [b])
if __name__ == "__main__": haupt(globals())
