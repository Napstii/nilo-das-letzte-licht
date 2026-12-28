import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import *
import nilo, memories as m
reset(); a = m.nilo_at((0, 0, 0), 20, {"head": (-4, 5, 0), "arm.R": (0, 128, 0)}, 2.4, 1.0); m.backdrop((.06, .20, .28), 2.2); m.light("AREA", (-2, -3, 3), 160, (1, .85, .65), 1.4, (0, 0, .7)); m.light("AREA", (3, 0, 2), 110, (.5, .75, 1), 1, (0, 0, .7)); m.world((.2, .3, .4), .6)
import bpy; s = bpy.context.scene; s.render.engine = "CYCLES"; s.cycles.samples = 48; s.cycles.use_denoising = True; s.render.resolution_x = s.render.resolution_y = 512
c = bpy.data.objects.new("c", bpy.data.cameras.new("c")); s.collection.objects.link(c); c.location = (0, -3.2, 1.05); c.data.lens = 74; c.rotation_euler = (Vector((0, 0, .90)) - c.location).to_track_quat("-Z", "Y").to_euler(); s.camera = c; s.view_settings.view_transform = "AgX"; s.render.filepath = os.path.join(lc.ROOT, "assets", "ui", "icon.png"); bpy.ops.render.render(write_still=True)
