class_name Look
extends Node
## Bildstimmung: Tageszeiten, Farbabstimmung (blasser Filmlook) und Grafikstufen fuer Handy und PC.

const MOODS := {
	"tag": {"sky": 1.0, "tint": Color(1, 1, 1, 0), "amb": 0.85, "fog": Color(0.72, 0.78, 0.84), "dens": 0.0019, "sun": 1.95, "sunc": Color(1.0, 0.89, 0.73), "dir": Vector3(-0.65, 0.60, 0.35), "exp": 1.10, "beam": 0.0},
	# blaue Stunde ueber Miras Inseln: tiefblauer Sternenhimmel, Mond ueber dem Meer, im Westen glueht der Horizont nach
	"insel": {"sky": 0.19, "tint": Color(0.36, 0.55, 1.08, 1.0), "amb": 1.55, "fog": Color(0.075, 0.100, 0.215), "sat": 1.06, "dens": 0.0021, "sun": 1.05, "sunc": Color(0.60, 0.72, 1.0), "dir": Vector3(0.55, 0.50, 0.45), "exp": 1.20, "beam": 0.30, "glut": Color(1.0, 0.40, 0.17, 1.0)},
	"abend": {"sky": 0.52, "tint": Color(1.02, 0.66, 0.52, 0.10), "amb": 0.85, "fog": Color(0.62, 0.40, 0.36), "dens": 0.0026, "sun": 1.75, "sunc": Color(1.0, 0.50, 0.24), "dir": Vector3(-0.72, 0.20, 0.52), "exp": 1.12, "beam": 0.38},
	"suess": {"sky": 1.0, "tint": Color(1.10, 0.86, 0.92, 0.07), "amb": 0.92, "fog": Color(0.93, 0.76, 0.76), "sat": 1.12, "dens": 0.0010, "sun": 1.95, "sunc": Color(1.0, 0.88, 0.74), "dir": Vector3(-0.62, 0.62, 0.42), "exp": 1.10, "beam": 0.0},
	"nacht": {"sky": 0.26, "tint": Color(0.34, 0.52, 0.92, 1.0), "amb": 1.25, "fog": Color(0.055, 0.090, 0.165), "dens": 0.0030, "sun": 0.55, "sunc": Color(0.52, 0.68, 1.0), "dir": Vector3(0.55, 0.62, 0.45), "exp": 1.20, "beam": 0.24},
	# im Steuerraum unter dem Turm gibt es keinen Himmel, nur Lampen
	"kammer": {"sky": 0.05, "tint": Color(0.60, 0.48, 0.40, 0.6), "amb": 0.34, "fog": Color(0.05, 0.035, 0.03), "sat": 1.04, "dens": 0.0008, "sun": 0.0, "sunc": Color(1.0, 0.8, 0.6), "dir": Vector3(0.55, 0.62, 0.45), "exp": 1.16, "beam": 0.0},
	# hoch ueber den Wolken, bei der Insel des Lichts
	"hoch": {"vol": 0.0, "sky": 0.16, "tint": Color(0.30, 0.44, 1.02, 1.0), "amb": 1.9, "fog": Color(0.050, 0.070, 0.160), "sat": 1.10, "dens": 0.0006, "sun": 1.5, "sunc": Color(0.62, 0.72, 1.0), "dir": Vector3(-0.55, 0.52, 0.62), "exp": 1.16, "beam": 0.0},
	"zirkus_dunkel": {"sky": 0.34, "tint": Color(0.50, 0.42, 0.86, 0.85), "amb": 1.25, "fog": Color(0.115, 0.105, 0.20), "sat": 0.86, "dens": 0.0032, "sun": 0.70, "sunc": Color(0.60, 0.64, 1.0), "dir": Vector3(-0.52, 0.55, 0.50), "exp": 1.18, "beam": 0.0},
	"manege": {"sky": 0.10, "tint": Color(0.50, 0.42, 0.86, 0.85), "amb": 0.42, "fog": Color(0.05, 0.035, 0.07), "sat": 1.05, "dens": 0.0010, "sun": 0.0, "sunc": Color(0.60, 0.64, 1.0), "dir": Vector3(-0.52, 0.55, 0.50), "exp": 1.18, "beam": 0.0},
	"cyber": {"sky": 1.0, "tint": Color(1, 1, 1, 0), "amb": 1.28, "fog": Color(0.034, 0.028, 0.090), "sat": 1.10, "dens": 0.0030, "sun": 0.85, "sunc": Color(0.62, 0.66, 1.0), "dir": Vector3(0.45, 0.70, 0.42), "exp": 1.20, "beam": 0.0},
	# Schlummerland: erst viel zu hell, mit jedem Licht mehr Abend, am Schluss Nacht
	"traum": {"vol": 0.0018, "sky": 1.0, "tint": Color(1, 1, 1, 0), "amb": 0.95, "fog": Color(0.86, 0.80, 0.92), "sat": 1.12, "dens": 0.0012, "sun": 1.75, "sunc": Color(1.0, 0.92, 0.82), "dir": Vector3(-0.55, 0.62, 0.52), "exp": 1.06, "beam": 0.0},
	"traum_abend": {"vol": 0.0018, "sky": 1.0, "tint": Color(1, 1, 1, 0), "amb": 1.05, "fog": Color(0.62, 0.36, 0.42), "sat": 1.12, "dens": 0.0020, "sun": 1.70, "sunc": Color(1.0, 0.58, 0.36), "dir": Vector3(-0.66, 0.30, 0.60), "exp": 1.12, "beam": 0.0},
	"traum_nacht": {"vol": 0.0018, "sky": 1.0, "tint": Color(1, 1, 1, 0), "amb": 1.55, "fog": Color(0.050, 0.060, 0.170), "sat": 1.08, "dens": 0.0022, "sun": 0.95, "sunc": Color(0.62, 0.72, 1.0), "dir": Vector3(0.50, 0.55, 0.60), "exp": 1.22, "beam": 0.0},
	# Aquarialand: Mittag ueber dem Becken; unter Wasser erst gruene Bruehe, mit jedem Licht klarer und blauer
	"aqua_innen": {"vol": 0.0010, "sky": 0.55, "tint": Color(1, 1, 1, 0), "amb": 1.05, "fog": Color(0.40, 0.52, 0.62), "sat": 1.10, "dens": 0.0020, "sun": 1.2, "sunc": Color(1.0, 0.93, 0.80), "dir": Vector3(-0.42, 0.80, 0.38), "exp": 1.18, "beam": 0.0},
	"aqua": {"vol": 0.0020, "sky": 1.0, "tint": Color(1, 1, 1, 0), "amb": 0.92, "fog": Color(0.66, 0.80, 0.86), "sat": 1.12, "dens": 0.0014, "sun": 2.05, "sunc": Color(1.0, 0.93, 0.80), "dir": Vector3(-0.42, 0.80, 0.38), "exp": 1.08, "beam": 0.0},
	"aqua_trueb": {"vol": 0.0140, "sky": 0.60, "tint": Color(1, 1, 1, 0), "amb": 2.0, "fog": Color(0.135, 0.215, 0.128), "sat": 0.92, "dens": 0.0270, "sun": 1.40, "sunc": Color(0.78, 1.0, 0.62), "dir": Vector3(-0.42, 0.80, 0.38), "exp": 1.22, "beam": 0.0},
	"aqua_klar": {"vol": 0.0085, "sky": 0.80, "tint": Color(1, 1, 1, 0), "amb": 1.55, "fog": Color(0.018, 0.190, 0.265), "sat": 1.20, "dens": 0.0118, "sun": 1.75, "sunc": Color(0.72, 1.0, 0.94), "dir": Vector3(-0.42, 0.80, 0.38), "exp": 1.14, "beam": 0.0},
	"aqua_tang": {"vol": 0.0040, "sky": 0.05, "tint": Color(1, 1, 1, 0), "amb": 0.34, "fog": Color(0.004, 0.022, 0.020), "sat": 1.10, "dens": 0.0240, "sun": 0.0, "sunc": Color(0.72, 1.0, 0.94), "dir": Vector3(-0.42, 0.80, 0.38), "exp": 1.16, "beam": 0.0},
	"aqua_dunkel": {"vol": 0.0050, "sky": 0.34, "tint": Color(1, 1, 1, 0), "amb": 2.7, "fog": Color(0.020, 0.085, 0.112), "sat": 1.10, "dens": 0.0130, "sun": 0.0, "sunc": Color(0.72, 1.0, 0.94), "dir": Vector3(-0.42, 0.80, 0.38), "exp": 1.16, "beam": 0.0},
	"zirkus": {"sky": 0.62, "tint": Color(1.10, 0.60, 0.66, 0.35), "amb": 1.12, "fog": Color(0.48, 0.28, 0.34), "sat": 1.10, "dens": 0.0020, "sun": 1.55, "sunc": Color(1.0, 0.62, 0.38), "dir": Vector3(-0.66, 0.34, 0.50), "exp": 1.14, "beam": 0.0},
}
const SONST := {"vol": 0.0075, "sat": 0.98, "glut": Color(0, 0, 0, 0)}
var env: Environment
var sun: DirectionalLight3D
var beam := 0.0
var _now := {}
var _tw: Tween
var _sat := 0.98

static func plus() -> bool: return RenderingServer.get_current_rendering_method() == "forward_plus"

func setup(we: WorldEnvironment, s: DirectionalLight3D) -> void:
	env = we.environment.duplicate(); we.environment = env; sun = s                  # eigene Kopie: sonst ueberlebt die Nacht einen Neustart
	env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.adjustment_enabled = true; env.adjustment_contrast = 1.05; env.adjustment_saturation = _sat; env.adjustment_color_correction = _grade()
	env.glow_enabled = true; env.glow_intensity = 0.62; env.glow_strength = 1.05; env.glow_bloom = 0.035; env.glow_hdr_threshold = 1.0; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.fog_aerial_perspective = 0.45; env.fog_sun_scatter = 0.18; _apply(_voll("insel")); quality(Game.quality)

## Filmischer Look als 3D-Tabelle: angehobene, leicht kuehle Tiefen, warme Lichter, weniger Saettigung in den Schatten.
static func _grade() -> ImageTexture3D:
	var n := 17; var im: Array[Image] = []
	for b in n:
		var i := Image.create_empty(n, n, false, Image.FORMAT_RGB8)
		for g in n:
			for r in n:
				var c := Vector3(r, g, b) / float(n - 1); var l := c.dot(Vector3(0.30, 0.59, 0.11)); c = Vector3.ONE * l + (c - Vector3.ONE * l) * lerpf(0.80, 0.97, smoothstep(0.0, 0.65, l))
				var k := pow(1.0 - l, 3.0); c += Vector3(0.036, 0.046, 0.060) * k; c = c.lerp(Vector3(c.x * 1.015 + 0.004, c.y, c.z * 0.955), smoothstep(0.45, 1.0, l)); c = c * 0.985
				i.set_pixel(r, g, Color(clampf(c.x, 0, 1), clampf(c.y, 0, 1), clampf(c.z, 0, 1)))
		im.append(i)
	var t := ImageTexture3D.new(); t.create(Image.FORMAT_RGB8, n, n, n, false, im); return t

static func _voll(n: String) -> Dictionary: var d := SONST.duplicate(); d.merge(MOODS[n], true); return d
func mood(name: String, sec := 0.0) -> void:
	if _tw: _tw.kill()
	var a := _now.duplicate(); var b := _voll(name)
	if sec <= 0.0: _apply(b); return
	_tw = create_tween(); _tw.tween_method(func(k: float) -> void:
		var m := {}
		for q: String in b: m[q] = (a[q] as Vector3).slerp(b[q], k) if q == "dir" else lerp(a[q], b[q], k)
		_apply(m), 0.0, 1.0, sec).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
## Zwischen zwei Stimmungen, k = 0..1
func misch(von: String, nach: String, k: float, sec := 0.0) -> void:
	var a := _voll(von); var b := _voll(nach); var z := {}
	for q: String in b: z[q] = (a[q] as Vector3).slerp(b[q], k) if q == "dir" else lerp(a[q], b[q], k)
	if _tw: _tw.kill()
	var alt := _now.duplicate(); if sec <= 0.0: _apply(z); return
	_tw = create_tween(); _tw.tween_method(func(j: float) -> void:
		var m := {}
		for q: String in z: m[q] = (alt[q] as Vector3).slerp(z[q], j) if q == "dir" else lerp(alt[q], z[q], j)
		_apply(m), 0.0, 1.0, sec).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
func _apply(m: Dictionary) -> void:
	_now = m; _sat = m.sat; RenderingServer.global_shader_parameter_set("sky_glut", Vector4(m.glut.r, m.glut.g, m.glut.b, m.glut.a)); env.adjustment_saturation = _sat; env.background_energy_multiplier = m.sky; env.ambient_light_energy = m.amb; env.fog_light_color = m.fog; env.fog_density = m.dens; env.volumetric_fog_density = m.vol; env.tonemap_exposure = m.exp; beam = m.beam
	sun.light_energy = m.sun; sun.light_color = m.sunc; sun.basis = Basis.looking_at(-(m.dir as Vector3).normalized(), Vector3.UP); var t: Color = m.tint; RenderingServer.global_shader_parameter_set("sky_mood", Vector4(t.r, t.g, t.b, t.a))
## 1 = normal, 0 = fast grau (Feder abgelaufen)
func colour(k: float) -> void: env.adjustment_saturation = lerpf(0.12, _sat, k)

func quality(q: int) -> void:
	var p := plus(); var m := mini(q, 2)
	sun.directional_shadow_max_distance = ([40.0, 60.0, 80.0] if p else [26.0, 38.0, 50.0])[m]; env.glow_enabled = q > 0; sun.shadow_blur = 1.1 if p else 1.4; sun.light_angular_distance = 0.5 if p and q > 1 else 0.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if p and q > 0 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	RenderingServer.directional_shadow_atlas_set_size(([2048, 4096, 8192] if p else [1024, 2048, 3072])[m], not p)
	RenderingServer.directional_soft_shadow_filter_set_quality((([RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_HIGH] if p else [RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW])[m]))
	if not p: return
	env.ssao_enabled = q > 0; env.ssao_radius = 0.9; env.ssao_intensity = 2.2; env.ssao_power = 1.4; env.ssao_light_affect = 0.12; env.ssil_enabled = q > 1; env.ssil_radius = 4.0; env.ssil_intensity = 0.9
	env.ssr_enabled = q > 1; env.ssr_max_steps = 72; env.ssr_fade_in = 0.2; env.ssr_fade_out = 1.6; env.volumetric_fog_enabled = q > 0; env.volumetric_fog_albedo = Color(0.92, 0.95, 1.0); env.volumetric_fog_anisotropy = 0.62; env.volumetric_fog_length = 90.0; env.volumetric_fog_sky_affect = 0.0; env.volumetric_fog_ambient_inject = 0.25
	env.sdfgi_enabled = q > 2; env.sdfgi_use_occlusion = true; env.sdfgi_energy = 0.9; env.sdfgi_max_distance = 120.0
