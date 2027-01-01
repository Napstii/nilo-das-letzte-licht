extends Node
## Partikel-Pool. CPU-Partikel, weil kleine Mengen auf Handys so am stabilsten laufen.

const DEF := {
	"dust": {"tex": "p_puff", "n": 7, "life": 0.45, "speed": [0.6, 1.8], "size": 0.34, "col": Color(0.86, 0.78, 0.64, 0.55), "grav": 0.4, "spread": 80.0, "grow": true},
	"land": {"tex": "p_puff", "n": 14, "life": 0.5, "speed": [2.0, 3.6], "size": 0.42, "col": Color(0.88, 0.80, 0.66, 0.6), "grav": 0.2, "spread": 90.0, "flat": 0.9, "grow": true},
	"stuff": {"tex": "p_puff", "n": 20, "life": 1.1, "speed": [2.5, 6.0], "size": 0.30, "col": Color(0.97, 0.94, 0.86, 1.0), "grav": -9.0, "spread": 70.0},
	"spark": {"tex": "p_star", "n": 12, "life": 0.5, "speed": [2.0, 5.0], "size": 0.26, "col": Color(1.6, 1.05, 0.45, 1.0), "grav": -4.0, "spread": 180.0, "add": true},
	"glow": {"tex": "p_glow", "n": 16, "life": 1.0, "speed": [0.5, 1.8], "size": 0.22, "col": Color(1.8, 1.1, 0.45, 1.0), "grav": 1.2, "spread": 180.0, "add": true},
	"tinte": {"tex": "p_puff", "n": 30, "life": 0.9, "speed": [3.0, 8.0], "size": 0.34, "col": Color(0.07, 0.08, 0.22, 0.95), "grav": -16.0, "spread": 40.0},
	"splash": {"tex": "p_puff", "n": 26, "life": 0.8, "speed": [3.0, 8.0], "size": 0.36, "col": Color(0.86, 0.95, 0.96, 0.85), "grav": -16.0, "spread": 35.0},
	"wolke": {"tex": "p_puff", "n": 22, "life": 1.3, "speed": [1.2, 4.0], "size": 0.95, "col": Color(0.50, 0.42, 0.85, 0.5), "grav": 0.6, "spread": 70.0, "grow": true},
	"drops": {"tex": "p_glow", "n": 14, "life": 0.55, "speed": [1.6, 3.4], "size": 0.085, "col": Color(0.80, 0.93, 1.0, 0.95), "grav": -14.0, "spread": 120.0},
	"kruemel": {"mesh": true, "n": 16, "life": 0.9, "speed": [2.5, 5.5], "size": 0.11, "col": Color(0.62, 0.38, 0.17), "grav": -18.0, "spread": 80.0},
	"erdbeer": {"mesh": true, "n": 20, "life": 1.0, "speed": [3.0, 7.0], "size": 0.13, "col": Color(0.78, 0.09, 0.10), "grav": -18.0, "spread": 75.0},
	"schoko": {"tex": "p_puff", "n": 22, "life": 0.8, "speed": [3.0, 7.0], "size": 0.30, "col": Color(0.16, 0.07, 0.035, 0.95), "grav": -16.0, "spread": 38.0},
	"milch": {"tex": "p_puff", "n": 26, "life": 0.8, "speed": [3.0, 8.0], "size": 0.34, "col": Color(1.0, 0.86, 0.86, 0.9), "grav": -16.0, "spread": 35.0},
	"blasen": {"tex": "p_blase", "n": 16, "life": 0.9, "speed": [0.5, 2.2], "size": 0.16, "col": Color(1.0, 0.80, 0.88, 0.95), "grav": 1.6, "spread": 180.0},
	"blubber": {"tex": "p_blase", "n": 12, "life": 1.3, "speed": [0.4, 2.0], "size": 0.17, "col": Color(0.88, 0.98, 1.0, 0.9), "grav": 3.2, "spread": 120.0},
	"gummi": {"mesh": true, "n": 12, "life": 0.5, "speed": [1.5, 5.0], "size": 0.09, "col": Color(0.95, 0.28, 0.45), "grav": -14.0, "spread": 120.0},
	"funken": {"tex": "p_star", "n": 14, "life": 0.35, "speed": [2.0, 6.0], "size": 0.14, "col": Color(0.7, 1.8, 1.9, 1.0), "grav": -12.0, "spread": 100.0, "add": true},
	"konfetti": {"bunt": true, "mesh": true, "n": 46, "life": 2.2, "speed": [4.0, 11.0], "size": 0.10, "col": Color.WHITE, "grav": -7.0, "spread": 60.0},
	"pixel": {"pixel": true, "mesh": true, "n": 30, "life": 0.8, "speed": [1.5, 6.0], "size": 0.13, "col": Color.WHITE, "grav": -5.0, "spread": 180.0},
	"karton": {"mesh": true, "n": 14, "life": 1.0, "speed": [2.0, 5.5], "size": 0.24, "col": Color(0.56, 0.38, 0.21), "grav": -16.0, "spread": 85.0},
	"daunen": {"modell": "daune", "mesh": true, "n": 16, "life": 2.6, "speed": [2.5, 7.5], "size": 1.0, "col": Color.WHITE, "grav": -2.6, "spread": 75.0},
	"traumsand": {"tex": "p_glow", "n": 46, "life": 2.4, "speed": [0.8, 4.2], "size": 0.13, "col": Color(1.9, 1.35, 0.55, 1.0), "grav": -0.9, "spread": 85.0, "add": true},
	"wood": {"mesh": true, "n": 14, "life": 0.9, "speed": [3.0, 6.5], "size": 0.17, "col": Color(0.55, 0.33, 0.17), "grav": -20.0, "spread": 75.0},
}
var _pool: Dictionary = {}
var _ring: Array[MeshInstance3D] = []
var _ri := 0

func _ready() -> void:
	for k: String in DEF:
		var a: Array[CPUParticles3D] = []
		for i in (6 if k in ["dust", "spark"] else 3): a.append(_make(DEF[k]))
		_pool[k] = a
	for i in 4:
		var m := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(2, 2); m.mesh = q
		m.material_override = _mat("p_ring", true, false); m.visible = false; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); _ring.append(m)

func _mat(tex: String, add: bool, bill := true) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.vertex_color_use_as_albedo = true
	m.albedo_texture = load("res://assets/textures/%s.png" % tex); m.disable_receive_shadows = true
	if bill: m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.billboard_keep_scale = true
	if add: m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return m

func _make(d: Dictionary) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.emitting = false; p.one_shot = true; p.explosiveness = 0.95; p.amount = d.n; p.lifetime = d.life; p.lifetime_randomness = 0.4
	p.direction = Vector3.UP; p.spread = d.spread; p.flatness = d.get("flat", 0.0); p.initial_velocity_min = d.speed[0]; p.initial_velocity_max = d.speed[1]
	p.gravity = Vector3(0, d.grav, 0); p.damping_min = 1.5; p.damping_max = 3.0; p.scale_amount_min = 0.6; p.scale_amount_max = 1.2; p.color = d.col
	p.angle_min = 0; p.angle_max = 360; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; p.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var c := Curve.new()
	if d.get("grow", false): c.add_point(Vector2(0, 0.35)); c.add_point(Vector2(0.4, 1)); c.add_point(Vector2(1, 0.9))
	else: c.add_point(Vector2(0, 1)); c.add_point(Vector2(0.6, 0.8)); c.add_point(Vector2(1, 0))
	p.scale_amount_curve = c
	var g := Gradient.new(); g.set_color(0, Color.WHITE); g.set_color(1, Color(1, 1, 1, 0)); g.add_point(0.55, Color(1, 1, 1, 0.8)); p.color_ramp = g
	if d.get("mesh", false):
		var b := BoxMesh.new(); b.size = Vector3(1, 0.35, 0.5) * d.size * 1.6; var m := StandardMaterial3D.new(); m.albedo_color = d.col; b.material = m; p.mesh = b; p.color = Color.WHITE; p.color_ramp = null
		if d.get("pixel", false): m.vertex_color_use_as_albedo = true; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; b.size = Vector3.ONE * d.size; var g3 := Gradient.new(); g3.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT; g3.set_color(0, Color(0.1, 0.9, 1.3)); g3.set_color(1, Color(1.3, 0.1, 0.7)); g3.add_point(0.4, Color(0.5, 0.15, 1.2)); g3.add_point(0.6, Color(1.2, 0.9, 0.1)); g3.add_point(0.72, Color(0.9, 0.95, 1.1)); p.color_initial_ramp = g3
		if d.get("bunt", false): m.vertex_color_use_as_albedo = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; b.size.y = 0.01; var g2 := Gradient.new(); g2.set_color(0, Color(0.9, 0.3, 0.4)); g2.set_color(1, Color(0.3, 0.6, 0.9)); g2.add_point(0.35, Color(1.0, 0.8, 0.3)); g2.add_point(0.7, Color(0.45, 0.85, 0.6)); p.color_initial_ramp = g2
		p.angular_velocity_min = -500; p.angular_velocity_max = 500
		if d.has("modell"):
			var v := Ent.glb(d.modell); p.mesh = (v.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh; v.free(); p.angular_velocity_min = -130; p.angular_velocity_max = 130; p.damping_min = 3.0; p.damping_max = 6.0; p.scale_amount_min = 0.9; p.scale_amount_max = 1.7
	else:
		var q := QuadMesh.new(); q.size = Vector2.ONE * d.size; q.material = _mat(d.tex, d.get("add", false)); p.mesh = q
	add_child(p)
	return p

func burst(kind: String, pos: Vector3, scale := 1.0) -> void:
	for p: CPUParticles3D in _pool[kind]:
		if not p.emitting: p.global_position = pos; p.scale = Vector3.ONE * scale; p.restart(); return
	var q: CPUParticles3D = _pool[kind].pop_front(); q.global_position = pos; q.scale = Vector3.ONE * scale; q.restart(); _pool[kind].append(q)

func ring(pos: Vector3, radius: float, time := 0.35, col := Color(1.0, 0.85, 0.6, 0.8)) -> void:
	var m := _ring[_ri]; _ri = (_ri + 1) % _ring.size()
	m.global_position = pos + Vector3.UP * 0.06; m.visible = true; m.scale = Vector3.ONE * 0.2; var mt: StandardMaterial3D = m.material_override; mt.albedo_color = col
	var t := create_tween().set_parallel(); t.tween_property(m, "scale", Vector3(radius, 1, radius) / 0.8, time).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_property(mt, "albedo_color:a", 0.0, time).set_ease(Tween.EASE_IN); t.chain().tween_callback(func() -> void: m.visible = false)

## Kurzer Zeitstopp bei Treffern – macht Einschlaege spuerbar.
func hitstop(sec := 0.06) -> void:
	Engine.time_scale = 0.05
	await get_tree().create_timer(sec, true, false, true).timeout
	Engine.time_scale = 1.0
