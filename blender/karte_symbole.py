"""Rendert Knopf und Fundstuecke freigestellt fuer die Anzeige ueber der Karte: blender -b --python karte_symbole.py -- ordner"""
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from memories import *
out=sys.argv[sys.argv.index('--')+1]
for k in (*range(1,6),'coin'):
    reset(); n='coin' if k=='coin' else 'item%d'%k; e=glb(n,(0,0,0),25 if k!='coin' else 0); bpy.context.view_layer.update()
    if k==1: e.rotation_euler=(0,math.radians(35),0)
    bpy.context.view_layer.update(); vs=[o.matrix_world@v.co for o in bpy.data.objects if o.type=='MESH' for v in o.data.vertices]; lo=V([min(v[i] for v in vs) for i in range(3)]); hi=V([max(v[i] for v in vs) for i in range(3)]); m=(lo+hi)/2; R=max((v-m).length for v in vs)
    light('AREA',m+V((-3,-4,5))*R,260*R*R,(1,.86,.68),2*R,m); light('AREA',m+V((4,-3,1))*R,70*R*R,(.6,.75,1),3*R,m); world((.3,.32,.36),.8)
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.samples=32; s.cycles.use_denoising=True; s.render.film_transparent=True; s.render.resolution_x=s.render.resolution_y=320
    c=bpy.data.objects.new('cam',bpy.data.cameras.new('cam')); s.collection.objects.link(c); c.data.type='ORTHO'; c.data.ortho_scale=2.05*R; c.location=m+V((0,-1,.35 if k!='coin' else 0))*10*R; c.rotation_euler=(m-c.location).to_track_quat('-Z','Y').to_euler(); s.camera=c
    s.view_settings.view_transform='AgX'; s.view_settings.exposure=.3; s.render.image_settings.color_mode='RGBA'; s.render.filepath=out+'/%s.png'%n; bpy.ops.render.render(write_still=True)
