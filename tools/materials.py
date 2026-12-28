"""Schreibt assets/materials/*.tres – ein Material pro Blender-Materialname (Zuordnung in tools/post_import.gd)."""
import os
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); O = os.path.join(R, "assets", "materials"); os.makedirs(O, exist_ok=True)
def tres(name, shader, tex, par):
    ext = [f'[ext_resource type="Shader" path="res://shaders/{shader}.gdshader" id="s"]'] + [f'[ext_resource type="Texture2D" path="res://assets/textures/{t}.png" id="{k}"]' for k, t in tex.items()]
    body = ['shader = ExtResource("s")'] + [f'shader_parameter/{k} = ExtResource("{k}")' for k in tex] + [f"shader_parameter/{k} = {'Color(%s, 1)' % ', '.join(map(str, v)) if isinstance(v, tuple) else float(v)}" for k, v in par.items()]
    open(os.path.join(O, name + ".tres"), "w").write(f'[gd_resource type="ShaderMaterial" load_steps={len(ext)+1} format=3]\n\n' + "\n".join(ext) + "\n\n[resource]\n" + "\n".join(body) + "\n")
def std(name, **k):
    c = lambda v: f"Color({', '.join(map(str, v))}, 1)"; b = [f"albedo_color = {c(k['col'])}", f"metallic = {float(k.get('metal', 0))}", f"roughness = {float(k.get('rough', .5))}", "vertex_color_use_as_albedo = false"]
    if "emit" in k: b += ["emission_enabled = true", f"emission = {c(k['ecol'] if 'ecol' in k else k['col'])}", f"emission_energy_multiplier = {float(k['emit'])}"]
    if k.get("coat"): b += ["clearcoat_enabled = true", f"clearcoat = {float(k['coat'])}", "clearcoat_roughness = 0.15"]
    open(os.path.join(O, name + ".tres"), "w").write('[gd_resource type="StandardMaterial3D" format=3]\n\n[resource]\n' + "\n".join(b) + "\n")
I = dict(grass_a="grass_a", grass_n="grass_n", rock_a="rock_a", rock_n="rock_n", sand_a="sand_a", noise_t="noise"); tres("m_island", "island", I, {})
def surf(n, a, nr, **p): tres(n, "surf", dict(alb=a, nrm=nr, noise_t="noise"), p)
surf("m_wood", "wood_a", "wood_n", tint=(1., .92, .84), scale=.55, rough=.72, bump=.8, grime=.45); surf("m_brick", "brick_a", "brick_n", scale=.36, rough=.86, bump=1.0, grime=.5, moss=.75, tint=(1., .97, .92)); surf("m_rock", "rock_a", "rock_n", scale=.34, rough=.9, bump=.9, moss=.6)
surf("m_plaster", "sand_a", "detail_n", tint=(1.1, 1.2, 1.45), scale=.21, rough=.7, bump=.35, grime=.5); surf("m_red", "sand_a", "detail_n", tint=(.72, .12, .07), scale=.21, rough=.5, bump=.3, grime=.6); surf("m_bark", "wood_a", "rock_n", tint=(.62, .52, .45), scale=.8, rough=.95, bump=1.1); surf("m_cloth", "sand_a", "detail_n", tint=(1.05, 1.05, 1.0), scale=.9, rough=.95, bump=.4)
surf("m_brass", "sand_a", "detail_n", tint=(.98, .72, .38), scale=.5, rough=.34, bump=.18, metal=1., grime=.55); surf("m_iron", "sand_a", "detail_n", tint=(.17, .20, .23), scale=.5, rough=.5, bump=.3, metal=.7, grime=.5)
def toy(n, paint, **p): tres(n, "toy", dict(noise_t="noise", detail_n="detail_n"), dict(paint=paint, **p))
W = (.62, .43, .25)
toy("n_coat", (.05, .27, .33), rough=.34, chips=.62); toy("n_tin2", (.70, .36, .055), rough=.36, chips=.70); toy("n_brass", (.80, .52, .20), metal=1., rough=.30, chips=.25, under=(.30, .20, .10)); toy("n_steel", (.55, .54, .52), metal=1., rough=.40, chips=.3, under=(.30, .17, .10)); toy("n_cream", (.80, .72, .56), rough=.42, chips=.52); toy("n_boot", (.46, .085, .04), rough=.32, chips=.66)
toy("t_red", (.60, .085, .045), rough=.33, chips=.45, scale=1.6, under=W, under_metal=0.); toy("t_blue", (.07, .20, .36), rough=.34, chips=.45, scale=1.6, under=W, under_metal=0.); toy("t_mustard", (.76, .43, .07), rough=.36, chips=.45, scale=1.6, under=W, under_metal=0.); toy("t_black", (.035, .035, .042), rough=.28, chips=.40, scale=1.8, under=W, under_metal=0.); toy("m_green", (.20, .36, .12), rough=.40, chips=.45, scale=1.6, under=W, under_metal=0.)
toy("t_paper", (.84, .74, .56), rough=.75, chips=.30, scale=1.2, under=(.60, .44, .28), under_metal=0.); toy("t_tin", (.55, .54, .52), metal=1., rough=.38, chips=.3, under=(.30, .17, .10)); toy("t_ink", (.035, .035, .06), rough=.7, chips=.1, under_metal=0.); toy("m_gold", (.95, .62, .16), metal=1., rough=.24, chips=.15, under=(.5, .3, .1))
toy("p_wood", (.70, .46, .25), rough=.42, chips=.25, scale=1.2, under=(.45, .27, .13), under_metal=0.); toy("p_navy", (.04, .085, .19), rough=.36, chips=.42, scale=1.4, under=W, under_metal=0.); toy("p_cheek", (.72, .30, .18), rough=.6, chips=.1, under_metal=0.)
def felt(n, c, f, **p): tres(n, "felt", dict(noise_t="noise"), dict(col=c, fuzz=f, **p))
felt("t_felt", (.40, .24, .36), (.72, .54, .62), scale=4.); felt("t_patch", (.72, .42, .10), (.92, .70, .36), scale=6., stripes=1.); felt("t_thread", (.88, .80, .64), (1., .95, .85)); felt("p_yarn", (.50, .49, .48), (.86, .85, .83), scale=6.); felt("n_scarf", (.72, .11, .045), (.95, .42, .26), scale=5.)
tres("n_glow", "globe", dict(noise_t="noise"), dict(glow=1.)); tres("m_leaf", "leaf", dict(leaf="leaf"), {})
std("n_eye", col=(.012, .010, .010), rough=.10, coat=1.); std("n_white", col=(1, 1, 1), rough=.3, emit=.6); std("m_window", col=(.05, .08, .10), rough=.06, metal=.4); std("m_glass", col=(.55, .40, .24), rough=.12, emit=.35, ecol=(1., .62, .26)); std("m_petal", col=(.95, .80, .52), rough=.8); std("m_white", col=(.86, .86, .84), rough=.7); std("m_stem", col=(.8, .72, .56), rough=.8)
