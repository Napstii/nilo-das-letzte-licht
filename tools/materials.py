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

for k, c in {"rot": (.45, .07, .05), "blau": (.06, .15, .30), "gruen": (.09, .24, .15), "ocker": (.68, .40, .08), "wein": (.26, .05, .11), "creme": (.74, .64, .46), "petrol": (.04, .25, .27)}.items(): toy("e_" + k, c, lack=0., rough=.80, chips=.30, scale=1.1, under=tuple(min(1., q * 1.7 + .10) for q in c), under_metal=0.)   # Leineneinbaende

# ---------- N0L1 ----------
toy("r_weiss", (.80, .74, .60), rough=.32, chips=.52, scale=3.6); toy("r_orange", (.86, .26, .045), rough=.34, chips=.60, scale=3.6)
std("r_kaugummi", col=(.95, .26, .42), rough=.24, coat=.8)
open(os.path.join(O, "r_glas.tres"), "w").write('[gd_resource type="StandardMaterial3D" format=3]\n\n[resource]\ntransparency = 1\nalbedo_color = Color(0.86, 0.97, 1, 0.13)\nroughness = 0.04\nmetallic_specular = 0.9\nrim_enabled = true\nrim = 0.6\n')
std("r_gummi", col=(.030, .030, .034), rough=.72); std("r_auge", col=(.03, .30, .28), rough=.10, emit=1.5, ecol=(.10, .95, .86), coat=1.); std("r_bereit", col=(.03, .30, .28), rough=.16, emit=2.2, ecol=(.10, .95, .86), coat=1.)

# ---------- Suesses Paradies ----------
COL = {"rosa": (.86, .42, .50), "himbeer": (.62, .05, .13), "minze": (.36, .70, .55), "zitrone": (.93, .68, .12), "blau": (.22, .50, .78), "sahne": (.92, .86, .75), "karamell": (.58, .28, .07), "schoko": (.085, .034, .016), "milch": (.24, .105, .045), "lakritz": (.016, .014, .02), "flieder": (.52, .38, .76), "orange": (.92, .36, .05)}
def zucker(n, c, **p): tres(n, "zucker", dict(noise_t="noise", detail_n="detail_n"), dict(col=c, **p))
for k, c in COL.items():
    m = k in ("schoko", "milch"); sa = k == "sahne"; zucker("z_" + k, c, rough=.30 if m else (.34 if sa else .15), trans=.12 if m else (.25 if sa else .45), coat=.45 if m else (.30 if sa else .9)); zucker("g_" + k, c, rough=.42, trans=.7, grain=1., coat=.2); zucker("j_" + k, c, rough=.08, trans=.9, coat=1., wob=1.); zucker("l_" + k, c, rough=.25, trans=.25, coat=.6)
zucker("l_teig", (.40, .175, .07), rough=.85, trans=.08, coat=0., grain=.35); zucker("l_zahn", (.90, .84, .70), rough=.14, trans=.35, coat=1.)
T = {"keks": (.98, .60, .27), "lebkuchen": (.62, .27, .11), "biskuit": (1.18, .86, .44), "waffel": (1.05, .60, .22), "kakao": (.30, .14, .07)}
for k, c in T.items(): tres("b_" + k, "surf", dict(alb="krume_a", nrm="krume_n", noise_t="noise"), dict(tint=c, scale=.55, rough=.86, bump=.9, grime=.35))
tres("m_suess", "suess", dict(grass_a="grass_a", grass_n="grass_n", krume_a="krume_a", krume_n="krume_n", sand_a="sand_a", sand_n="sand_n", noise_t="noise"), {}); tres("s_stab", "stab", dict(noise_t="noise"), {}); tres("s_fluss", "fluss", dict(noise_t="noise", wn="water_n"), {})
def leafy(n, lo, hi): tres(n, "watte", dict(leaf="watte"), dict(lo=lo, hi=hi))
tres("w_watte1", "watte", dict(noise_t="noise"), dict(lo=(.88, .40, .56), hi=(1.0, .76, .84))); tres("w_watte2", "watte", dict(noise_t="noise"), dict(lo=(.42, .66, .92), hi=(.84, .95, 1.0))); tres("w_wolke", "watte", dict(noise_t="noise"), dict(lo=(.92, .52, .66), hi=(1.0, .82, .88), dichte=.55))
felt("w_sahne", (.84, .78, .70), (1., .96, .90), scale=2.); felt("w_rosa", (.84, .46, .54), (1., .78, .82), scale=2.); felt("w_minze", (.46, .74, .62), (.80, 1., .92), scale=2.); felt("w_zucker", (.80, .78, .76), (1., 1., 1.), scale=9.)
std("s_flamme", col=(1., .55, .16), rough=.6, emit=3.2, ecol=(1., .52, .14)); std("s_fenster", col=(.55, .30, .08), rough=.12, emit=.9, ecol=(1., .58, .20)); std("s_faden", col=(1., .8, .4), emit=7., ecol=(1., .62, .22)); std("s_birne", col=(1., .80, .45), rough=.06, emit=1.4, ecol=(1., .62, .24))

# ---------- Zirkus Absurdio ----------
CC = {"rot": (.56, .040, .035), "creme": (.84, .73, .54), "blau": (.035, .13, .40), "violett": (.20, .055, .31), "tuerkis": (.020, .34, .36), "gelb": (.88, .52, .045), "schwarz": (.022, .019, .028), "pink": (.80, .13, .31), "gruen": (.08, .33, .11), "orange": (.84, .21, .028), "weiss": (.82, .80, .75), "nacht": (.022, .034, .12)}
for k, c in CC.items():
    toy("c_" + k, c, rough=.30, chips=.50, scale=1.7, under=(.55, .37, .21), under_metal=0.); tres("f_" + k, "stoff", dict(noise_t="noise", detail_n="detail_n"), dict(col=c, glut=.55 if k != "nacht" else 0.))
    zucker("p_" + k, c, rough=.12, trans=.55, coat=1.); felt("w_" + k, tuple(min(1., q * 1.05 + .01) for q in c), tuple(min(1., q * .55 + .45) for q in c), scale=5.)
for k, c in {"warm": (1., .66, .28), "rot": (1., .16, .09), "gelb": (1., .78, .16), "blau": (.20, .48, 1.), "gruen": (.25, 1., .35), "pink": (1., .28, .55)}.items(): tres("lampe_" + k, "lampe", {}, dict(col=c))
tres("m_zirkus", "zirkus", dict(sand_a="sand_a", sand_n="sand_n", detail_n="detail_n", noise_t="noise"), {}); tres("c_spiegel", "toy", dict(noise_t="noise", detail_n="detail_n"), dict(paint=(.86, .88, .90), metal=1., rough=.06, chips=.05, scale=.6))
felt("w_braun", (.19, .085, .04), (.46, .30, .20), scale=5.)
toy("c_haut", (.66, .37, .19), rough=.42, chips=.35, scale=1.6, under=(.55, .37, .21), under_metal=0.)
tres("c_stab", "stab", dict(noise_t="noise"), dict(a=(.84, .73, .54), b=(.56, .040, .035)))
open(os.path.join(O, "c_wimpel.tres"), "w").write("""[gd_resource type="StandardMaterial3D" format=3]

[resource]
cull_mode = 2
vertex_color_use_as_albedo = true
roughness = 0.85
""")

# ---------- Bin-Bin-Insel ----------
tres("m_cyber", "cyber", dict(platine="platine", riffel_n="riffel_n", zeichen="zeichen", noise_t="noise", detail_n="detail_n"), {}); tres("m_glitch", "glitch", dict(zeichen="zeichen", noise_t="noise"), {}); tres("m_wolkenklotz", "wolkenklotz", dict(noise_t="noise"), {})
YC = {"schwarz": (.022, .024, .034), "weiss": (.80, .82, .86), "grau": (.20, .22, .27), "hell": (.46, .50, .58), "blau": (.025, .11, .52), "tief": (.018, .034, .115), "pink": (.80, .045, .28), "tuerkis": (.015, .46, .50), "gelb": (.92, .56, .03), "orange": (.90, .22, .025), "gruen": (.05, .46, .14), "violett": (.23, .055, .52), "rot": (.68, .035, .035), "platine": (.008, .105, .070), "creme": (.80, .72, .55), "braun": (.24, .12, .05), "haut": (.80, .52, .34)}
for k, c in YC.items(): toy("y_" + k, c, rough=.30 if k != "schwarz" else .38, chips=.16, scale=1.5, under=tuple(min(1., q * .45 + .03) for q in c), under_metal=0.)
toy("y_alu", (.60, .64, .70), metal=1., rough=.30, chips=.10, scale=1.2, under=(.34, .37, .42)); toy("y_dunkel", (.14, .155, .19), metal=1., rough=.36, chips=.14, scale=1.2, under=(.40, .42, .46)); toy("y_kupfer", (.80, .34, .13), metal=1., rough=.24, chips=.08, under=(.42, .20, .10)); toy("y_goldkontakt", (.98, .68, .22), metal=1., rough=.18, chips=.05, under=(.5, .3, .1)); std("y_gummi", col=(.018, .018, .022), rough=.75)
NC = {"pink": (1., .02, .40), "tuerkis": (0., .72, 1.), "gelb": (1., .62, .02), "gruen": (0., 1., .30), "orange": (1., .26, 0.), "violett": (.42, .04, 1.), "rot": (1., .02, .03), "weiss": (.75, .88, 1.), "blau": (.02, .16, 1.)}
for k, c in NC.items(): tres("neon_" + k, "neon", {}, dict(col=c, staerke=2.4)); tres("holo_" + k, "holo", {}, dict(col=c))
A, Bb, Cc, Pp, Gg = (1., .56, .22), (.06, .60, 1.), (.75, .88, 1.), (1., .10, .45), (.15, 1., .45)
for k, (w, a, b, fx, fy, gx, gy, an_, rd) in {"a": ((.040, .046, .085), A, Bb, 1.5, 2., .78, .66, .55, 0), "b": ((.085, .030, .075), A, Pp, 1.5, 2., .62, .72, .45, 0), "c": ((.030, .075, .085), Cc, Bb, 3., 2., .90, .56, .60, 0), "d": ((.16, .165, .18), A, Cc, 1., 2., .60, .70, .40, 0), "e": ((.022, .024, .034), Gg, Bb, 2., 1., .86, .52, .35, 0), "f": ((.070, .045, .150), Pp, Bb, 1.5, 4., .55, .84, .62, 0), "rund": ((.030, .070, .20), A, Bb, 1.5, 2., .70, .62, .52, 4.297)}.items():
    p_ = os.path.join(O, "fassade_" + k + ".tres"); tres("fassade_" + k, "fassade", dict(noise_t="noise"), dict(wand=w, licht_a=a, licht_b=b, an=an_, rund=float(rd))); q = open(p_).read(); open(p_, "w").write(q.rstrip() + f"\nshader_parameter/feld = Vector2({fx}, {fy})\nshader_parameter/glas = Vector2({gx}, {gy})\n")
tres("led", "led", {}, {}); 
for n_, t_, r_, p_ in (("schirm", "werbung", None, None), ("schirm_breit", "werbung_breit", (4, 4), (128, 64)), ("schirm_druck", "automaten_titel", (1, 4), (4096, 1024))):
    open(os.path.join(O, n_ + ".tres"), "w").write('[gd_resource type="ShaderMaterial" load_steps=3 format=3]\n\n[ext_resource type="Shader" path="res://shaders/schirm.gdshader" id="s"]\n[ext_resource type="Texture2D" path="res://assets/ui/%s.png" id="t"]\n\n[resource]\nshader = ExtResource("s")\nshader_parameter/bogen = ExtResource("t")\n' % t_ + ("" if r_ is None else "shader_parameter/raster = Vector2(%d, %d)\nshader_parameter/punkte = Vector2(%d, %d)\n" % (*r_, *p_)))
open(os.path.join(O, "y_glas.tres"), "w").write('[gd_resource type="StandardMaterial3D" format=3]\n\n[resource]\ntransparency = 1\nalbedo_color = Color(0.55, 0.85, 1, 0.16)\nroughness = 0.04\nmetallic = 0.2\nmetallic_specular = 0.7\n')
tres("y_gurt", "gurt", dict(noise_t="noise"), {}); tres("glitch_fest", "glitchblock", dict(noise_t="noise", zeichen="zeichen"), dict(boese=0.)); tres("glitch_boese", "glitchblock", dict(noise_t="noise", zeichen="zeichen"), dict(boese=1.))
for n_, c in (("y_salbei", (.20, .30, .22)), ("y_salbei2", (.30, .42, .32)), ("virus_a", (.24, .02, .56)), ("virus_b", (.72, .02, .42)), ("popup_bild", (.95, .74, .05)), ("y_lcd", (.03, .07, .05))): toy(n_, c, rough=.30, chips=.14, scale=1.5, under=tuple(q * .5 + .03 for q in c), under_metal=0.)
# Popcorn: matt und luftig, nicht wie Zuckerguss
std("popcorn", col=(.90, .83, .64), rough=.95); std("popcorn_b", col=(.88, .62, .22), rough=.85); std("popcorn_k", col=(.36, .17, .05), rough=.5)
open(os.path.join(O, "glas_klar.tres"), "w").write('[gd_resource type="StandardMaterial3D" format=3]\n\n[resource]\ntransparency = 1\nalbedo_color = Color(0.92, 0.96, 1, 0.05)\nroughness = 0.04\nmetallic = 0.0\nmetallic_specular = 0.6\n')

# ---------- Schlummerland ----------
tres("m_traum", "traum", dict(noise_t="noise", detail_n="detail_n", holz_a="wood_a", holz_n="wood_n", teppich="teppich"), {}); tres("wolke", "wolke", dict(noise_t="noise", wolken_n="wolken_n"), {})
tres("wolkenmeer", "wolkenmeer", dict(wolken_n="wolken_n"), {}); tres("wolke_platte", "wolke", dict(noise_t="noise", wolken_n="wolken_n"), dict(franse=0.0, hell=(1.0, .985, .97), dunkel=(.52, .56, .98)))

def druck(n, art, a, b=(.92, .87, .78), mass=.3, **p): tres("d_" + n, "druck", dict(noise_t="noise"), dict(art=float(art), a=a, b=b, mass=mass, **p))
TC = dict(blau=(.13, .27, .58), rosa=(.74, .30, .38), mint=(.30, .60, .50), gelb=(.86, .60, .20), lila=(.36, .26, .66), creme=(.86, .79, .66), rot=(.62, .10, .12), nacht=(.045, .055, .20), gruen=(.16, .38, .22), himmel=(.44, .62, .86), koralle=(.88, .42, .30), grau=(.42, .42, .50), braun=(.34, .18, .09))
for i, (k, c) in enumerate(TC.items()): druck(k, 0, c); druck(k + "_punkt", 1, c, mass=.34); druck(k + "_streif", 2, c, mass=.30); druck(k + "_karo", 3, c, mass=.24); druck(k + "_blume", 4, c, mass=.42); druck(k + "_cord", 5, c, mass=.055); druck(k + "_stern", 6, c, (.95, .82, .48), mass=.46); druck(k + "_strick", 7, c, mass=.11); druck(k + "_satin", 8, c, mass=.3, glanz=.5)
druck("wolle", 9, (.80, .76, .70), (.97, .95, .90), mass=.42); druck("wolle_schwarz", 9, (.10, .09, .12), (.26, .24, .30), mass=.42); druck("drillich", 2, (.24, .36, .62), (.86, .82, .72), mass=.22); druck("plueschbraun", 9, (.40, .22, .10), (.60, .37, .19), mass=.16); druck("fell_nacht", 9, (.13, .11, .26), (.32, .27, .52), mass=.34); druck("leder", 0, (.30, .13, .06), glanz=.6)
druck("gold_satin", 8, (.80, .52, .16), glanz=.7); toy("d_weisslack", (.86, .82, .74), rough=.32, chips=.35, scale=1.4, under=W, under_metal=0.); toy("d_holzblau", (.17, .27, .52), rough=.36, chips=.40, scale=1.4, under=W, under_metal=0.); toy("d_holzrosa", (.78, .40, .42), rough=.36, chips=.40, scale=1.4, under=W, under_metal=0.); toy("d_holzgelb", (.88, .60, .16), rough=.36, chips=.40, scale=1.4, under=W, under_metal=0.); toy("d_holzgruen", (.22, .50, .34), rough=.36, chips=.40, scale=1.4, under=W, under_metal=0.); toy("d_holzrot", (.70, .13, .10), rough=.36, chips=.40, scale=1.4, under=W, under_metal=0.); toy("d_holznatur", (.60, .37, .17), rough=.48, chips=.22, scale=1.4, under=(.36, .20, .09), under_metal=0.); toy("d_holzcreme", (.86, .79, .64), rough=.36, chips=.30, scale=1.4, under=W, under_metal=0.); toy("d_holzpflaume", (.155, .085, .235), rough=.44, chips=.30, scale=1.2, under=(.34, .20, .30), under_metal=0.); toy("d_holzdunkel", (.085, .055, .13), rough=.50, chips=.30, scale=1.4, under=(.20, .13, .22), under_metal=0.)
surf("d_dielen_alb", "wood_a", "wood_n", tint=(.62, .46, .70), scale=.42, rough=.6, bump=.6, grime=.35); druck("flurtapete", 2, (.150, .085, .250), (.235, .150, .355), mass=.30); druck("flurdecke", 0, (.10, .065, .165)); surf("d_tafelgruen", "sand_a", "detail_n", tint=(.13, .33, .27), scale=.35, rough=.85, bump=.12, grime=.5); druck("mondstoff", 9, (.90, .66, .24), (.99, .87, .52), .42, glanz=.1, nachtglanz=1.1); druck("naht_nacht", 8, (.05, .07, .30), nachtglanz=1.5); druck("naht_tag", 8, (.92, .56, .12), nachtglanz=4.0); druck("sterngold", 8, (.86, .58, .18), glanz=.7, nachtglanz=5.0); druck("nacht_grossstern", 6, (.045, .055, .20), (.80, .60, .26), mass=1.9)
druck("rodel_nacht", 6, (.045, .055, .20), (.95, .76, .36), mass=1.1, nur_nacht=1.); druck("rodel_nachtkante", 8, (.80, .52, .16), glanz=.7, nur_nacht=1.); druck("rodel_tag", 6, (.90, .62, .22), (1., .95, .82), mass=1.1, nur_nacht=-1.); druck("rodel_tagkante", 8, (.88, .42, .30), glanz=.5, nur_nacht=-1.)
surf("d_natur", "wood_a", "wood_n", tint=(1.25, 1.08, .86), scale=.5, rough=.62, bump=.5, grime=.25); surf("d_mond", "sand_a", "rock_n", tint=(1.02, 1.02, 1.10), scale=.11, rough=.95, bump=.8, grime=.2); std("d_fenster", col=(1., .78, .40), rough=.3, emit=1.6, ecol=(1., .66, .28)); std("d_papier", col=(.90, .86, .76), rough=.9); std("d_glas", col=(.70, .85, .95), rough=.05, metal=.1); std("d_leucht", col=(1., .92, .62), rough=.4, emit=2.2, ecol=(1., .82, .42)); std("d_nachtleucht", col=(.55, .75, 1.), rough=.4, emit=1.6, ecol=(.40, .66, 1.))
open(os.path.join(O, "d_klarglas.tres"), "w").write('[gd_resource type="StandardMaterial3D" format=3]\n\n[resource]\ntransparency = 1\nalbedo_color = Color(0.72, 0.86, 1, 0.13)\nmetallic = 0.1\nroughness = 0.05\nrim_enabled = true\nrim = 0.8\nrim_tint = 0.2\nclearcoat_enabled = true\nclearcoat = 1.0\n')
std("d_auge", col=(.95, .93, .88), rough=.25, coat=.6); std("d_iris", col=(.010, .010, .018), rough=.08, coat=1.); std("d_schatten", col=(.022, .016, .055), rough=1.); druck("sand", 9, (.78, .44, .09), (1., .72, .28), mass=.05); std("d_zunge", col=(.72, .16, .22), rough=.45); std("d_mund", col=(.14, .02, .05), rough=.7)
# Pappe fuer das Aufklappbuch: matt, mit etwas Faser
for k_, c_ in dict(rot=(.74, .20, .16), blau=(.22, .36, .66), gelb=(.92, .70, .26), gruen=(.30, .54, .30), creme=(.95, .88, .74), grau=(.56, .55, .60), rosa=(.88, .52, .54), himmel=(.56, .74, .88), nacht=(.12, .13, .32), braun=(.50, .32, .18), orange=(.90, .46, .16)).items(): surf("d_pappe" + k_, "sand_a", "detail_n", tint=tuple(round(v * 1.32, 3) for v in c_), scale=.7, rough=.95, bump=.22, grime=.10)
