"""Letzter Schritt beider Spielkarten: freigestellt rendern (der Tisch liegt im Spiel darunter) und die Abbildung
x/z -> Bildpunkt als 3x3-Matrix festhalten, damit Marken im Spiel genau sitzen."""
import json, math, os
from memories import *
from bpy_extras.object_utils import world_to_camera_view as wcv
def fertig(B, hx, hy, ecken, bild, name, wid, smp):
    for o in list(bpy.data.objects):
        if o.name.startswith("bk"): bpy.data.objects.remove(o)
    t = box("tisch", (0, 0, -1), (hx * 6, hy * 6, .2), mat("tisch_m", (.5, .5, .5)), 0); t.is_shadow_catcher = True
    light("AREA", (-hx, hy * 1.8, 150 * hx / 98), 290000 * (hx / 98) ** 1.88, (1, .84, .64), 30, (0, 0, 0)); light("AREA", (hx * 1.5, -hy * 1.5, 130 * hx / 98), 70000 * (hx / 98) ** 1.88, (.60, .74, 1), 120, (10, 0, 0)); world((.12, .13, .16), .8)
    s = bpy.context.scene; s.render.engine = "CYCLES"; s.cycles.samples = smp; s.cycles.use_denoising = True; s.cycles.max_bounces = 4; s.cycles.transparent_max_bounces = 10; s.render.film_transparent = True; s.render.image_settings.color_mode = "RGBA"
    c = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); s.collection.objects.link(c); el = math.radians(62); D = 5 * hx; c.location = V((0, -math.cos(el), math.sin(el))) * D; c.data.clip_end = 9000; c.rotation_euler = (V((0, 0, 0)) - c.location).to_track_quat("-Z", "Y").to_euler(); s.camera = c
    ph = hy / hx * math.sin(el); asp = min(1.0 / (ph + .10), 1.56 if not name.startswith("see") else 1.8); s.render.resolution_x = wid; s.render.resolution_y = round(wid / asp); c.data.lens = 36 * 5 / (2 * 1.045) * .985
    s.view_settings.view_transform = "AgX"
    try: s.view_settings.look = "AgX - Medium High Contrast"
    except Exception: pass
    s.view_settings.exposure = {"suess": .82, "zirkus": .78, "cyber": .95, "traum": 1.18, "aqua": .74}.get(name, .62); bpy.context.view_layer.update()
    M, r = [], []                                                    # Homographie aus vier Punkten
    for x, z in ecken:
        p = wcv(s, c, V((*B(x, z).xy, .25))); u, v = p.x, 1 - p.y; M += [[x, z, 1, 0, 0, 0, -u * x, -u * z], [0, 0, 0, x, z, 1, -v * x, -v * z]]; r += [u, v]
    import numpy as np; h = [float(q) for q in np.linalg.solve(np.array(M), np.array(r))] + [1.0]
    f = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "welt", "karte.json"); d = json.load(open(f)) if os.path.exists(f) else {}; d[name] = [round(q, 9) for q in h]; json.dump(d, open(f, "w"))
    s.render.filepath = os.path.abspath(bild); bpy.ops.render.render(write_still=True); print("KARTE", name, s.render.resolution_x, s.render.resolution_y)
