class_name Murmelwurf
extends Node3D
## Murmelbonbon, das der Beisser im Bogen spuckt. Ein Ring am Boden zeigt, wo es runterkommt; dort zerspringt es.
const R := 0.62
var boss: Node3D                ## kennt boden(Punkt) und home
var modell := "murmelbonbon"
var _von := Vector3.ZERO
var _nach := Vector3.ZERO
var _t := 0.0
var _dauer := 1.0
var _hoch := 3.0
var _m: Node3D
var _fleck: MeshInstance3D
var _farbe: StandardMaterial3D
var _achse := Vector3.RIGHT

func _ready() -> void:
	_m = Ent.glb(modell); _m.scale = Vector3.ONE * R; add_child(_m)
	_fleck = MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(2.7, 2.7); _fleck.mesh = q; _fleck.top_level = true; _fleck.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_texture = _scheibe(); m.albedo_color = Color(0.16, 0.02, 0.05, 0.0); m.render_priority = 2; _farbe = m; _fleck.material_override = m; add_child(_fleck)
## Dunkle Scheibe mit deutlichem Rand: hier kommt gleich was runter
static var _tex: GradientTexture2D
static func _scheibe() -> Texture2D:
	if _tex == null:
		var g := Gradient.new(); g.offsets = PackedFloat32Array([0.0, 0.70, 0.76, 0.88, 0.97]); g.colors = PackedColorArray([Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.38), Color(1, 1, 1, 0.95), Color(1, 1, 1, 0.95), Color(1, 1, 1, 0.0)])
		_tex = GradientTexture2D.new(); _tex.gradient = g; _tex.fill = GradientTexture2D.FILL_RADIAL; _tex.fill_from = Vector2(0.5, 0.5); _tex.fill_to = Vector2(1.0, 0.5); _tex.width = 128; _tex.height = 128
	return _tex
func wirf(von: Vector3, nach: Vector3, dauer: float, hoch: float) -> void:
	_von = von; _nach = nach; _dauer = dauer; _hoch = hoch; global_position = von; _achse = (nach - von).cross(Vector3.DOWN).normalized(); _fleck.global_position = boss.boden(nach) + Vector3.UP * 0.04; reset_physics_interpolation()
func _physics_process(dt: float) -> void:
	_t += dt; var k := minf(_t / _dauer, 1.0); global_position = _von.lerp(_nach + Vector3.UP * R, k) + Vector3.UP * _hoch * 4.0 * k * (1.0 - k); _m.rotate(_achse, dt * 9.0); _fleck.scale = Vector3.ONE * lerpf(1.5, 1.0, k); _farbe.albedo_color = Color(0.55, 0.05, 0.08, 0.85 * smoothstep(0.0, 0.35, k))
	if k < 1.0: return
	var p := Game.player; Sfx.at("pound_hit", global_position, -5, 0.1, 1.35); Fx.burst("land", global_position - Vector3.UP * R, 1.1); Game.cam.shake(0.16)
	var d := p.global_position - global_position; if Vector2(d.x, d.z).length() < 1.35 and d.y < 0.9: p.hurt(global_position, 8.0)
	platz()
func platz() -> void:
	Fx.burst("kruemel", global_position, 1.0); Sfx.at("keks", global_position, -3, 0.1, 1.5)
	if modell != "murmelbonbon": Fx.burst("konfetti", global_position, 0.8); queue_free(); return
	for i in 4:
		var h := Ent.glb("murmelscherbe"); get_parent().add_child(h); h.global_position = global_position; h.scale = Vector3.ONE * R * randf_range(0.42, 0.68); h.rotation = Vector3(randf() * TAU, randf() * TAU, 0); var a := randf() + TAU * i / 4.0; var w := global_position + Vector3(cos(a), 0, sin(a)) * randf_range(1.3, 2.5); w.y = boss.home.y + 0.12
		var t := h.create_tween().set_parallel(); t.tween_property(h, "global_position:x", w.x, 0.55); t.tween_property(h, "global_position:z", w.z, 0.55); t.tween_property(h, "rotation", h.rotation + Vector3(9, 5, 7) * randf_range(0.6, 1.2), 0.55)
		var u := h.create_tween(); u.tween_property(h, "global_position:y", global_position.y + randf_range(0.5, 1.1), 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); u.tween_property(h, "global_position:y", w.y, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); u.tween_interval(0.6); u.tween_property(h, "scale", Vector3.ONE * 0.01, 0.25); u.tween_callback(h.queue_free)
	queue_free()
