class_name Knacknuss
extends AnimatableBody3D
## Walnuss des Beissers. Fliegt im Bogen, wackelt am Boden, und wer sie anstupst, schiesst sie ihm zurueck.
enum N { FLUG, LIEGT, SCHUSS, MUND }
const R := 0.62
var st := N.FLUG
var bleibt := false
var boss: Grossbeisser
var _von := Vector3.ZERO
var _nach := Vector3.ZERO
var _t := 0.0
var _dauer := 1.0
var _hoch := 3.0
var _m: Node3D
var _fleck: MeshInstance3D
var _farbe: StandardMaterial3D
var _ins_maul := false
var _achse := Vector3.RIGHT
var _anstoss := 9.0

func _ready() -> void:
	sync_to_physics = false; collision_layer = 0; collision_mask = 0; _m = Ent.glb("knacknuss"); _m.scale = Vector3.ONE * 1.2; add_child(_m)
	var c := CollisionShape3D.new(); var s := SphereShape3D.new(); s.radius = R; c.shape = s; add_child(c); set_meta("dash_r", 1.45); set_meta("pound_r", 1.5)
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
	_von = von; _nach = nach; _dauer = dauer; _hoch = hoch; _t = 0.0; st = N.FLUG; global_position = von; _achse = (nach - von).cross(Vector3.DOWN).normalized(); _fleck.global_position = boss.boden(nach) + Vector3.UP * 0.04; reset_physics_interpolation()
func _physics_process(dt: float) -> void:
	_t += dt; _anstoss += dt
	match st:
		N.FLUG:
			var k := minf(_t / _dauer, 1.0); global_position = _von.lerp(_nach + Vector3.UP * R, k) + Vector3.UP * _hoch * 4.0 * k * (1.0 - k); _m.rotate(_achse, dt * 9.0)
			_fleck.scale = Vector3.ONE * lerpf(1.5, 1.0, k); _farbe.albedo_color = Color(0.55, 0.05, 0.08, 0.85 * smoothstep(0.0, 0.35, k))
			if k >= 1.0: _auf()
		N.LIEGT: _m.position = Vector3(sin(_t * 31.0), 0, cos(_t * 27.0)) * 0.035 * float(boss.klebt()); _m.scale = Vector3.ONE * (1.2 + 0.05 * sin(_t * 9.0) * float(boss.klebt()))
		N.SCHUSS:
			var k := minf(_t / _dauer, 1.0); var z := boss.maul() if _ins_maul else _nach; global_position = _von.lerp(z, k) + Vector3.UP * _hoch * 4.0 * k * (1.0 - k); _m.rotate(_achse, dt * 16.0)
			if Engine.get_physics_frames() % 3 == 0: Fx.burst("dust", global_position, 0.6)
			if k >= 1.0:
				if not _ins_maul: _lieg()
				elif boss.klebt(): st = N.MUND; boss.treffer(self)
				elif boss.offen(): boss.zu_schnell(); _prall()
				else: boss.klonk(); _prall()
func _auf() -> void:
	var p := Game.player; Sfx.at("pound_hit", global_position, -5, 0.1, 1.35); Fx.burst("land", global_position - Vector3.UP * R, 1.1); Game.cam.shake(0.16)
	var d := p.global_position - global_position; if Vector2(d.x, d.z).length() < 1.35 and d.y < 0.9: p.hurt(global_position, 8.0)
	if bleibt: _lieg()
	else: knack()
func _lieg() -> void:
	st = N.LIEGT; _t = 0.0; _fleck.visible = true; _fleck.scale = Vector3.ONE * 0.62; _farbe.albedo_color = Color(0.10, 0.04, 0.05, 0.45); _fleck.global_position = boss.boden(global_position) + Vector3.UP * 0.04; global_position.y = _fleck.global_position.y + R - 0.08; collision_layer = 4 | 1; if not is_in_group("hittable"): add_to_group("hittable")
	_schieb()
## Liegt sie da, wo Nilo steht, rueckt er zur Seite, statt zu klemmen
func _schieb() -> void:
	var p := Game.player; var d := p.global_position - global_position; var l := Vector2(d.x, d.z).length(); if l < R + 0.32 and d.y < R: p.global_position += (Vector3(d.x, 0, d.z) / l if l > 0.05 else -p.facing()) * (R + 0.34 - l)
func hit(k: String, by: Node3D) -> void:
	if st != N.LIEGT or _anstoss < 0.25 or (k == "kugel" and not boss.klebt()): return
	var d := global_position - by.global_position; d.y = 0; d = d.normalized() if d.length() > 0.1 else (by as Nilo).facing(); var zu := boss.global_position - global_position; zu.y = 0
	_ins_maul = d.dot(zu.normalized()) > 0.35; _anstoss = 0.0; _von = global_position; _t = 0.0; st = N.SCHUSS; collision_layer = 0; remove_from_group("hittable"); _fleck.visible = false; _achse = d.cross(Vector3.DOWN).normalized()
	if _ins_maul: _dauer = maxf(zu.length() / 17.0, 0.12); _hoch = 0.25 + zu.length() * 0.05
	else: _dauer = 0.45; _hoch = 0.5; _nach = boss.rand(global_position + d * 3.0) + Vector3.UP * R
	Sfx.play("stomp", -2, 0.05, 1.5); Fx.burst("spark", global_position, 1.2); Game.buzz(35, 0.7); Game.cam.shake(0.18)
func _prall() -> void:
	var d := global_position - boss.global_position; d.y = 0; _ins_maul = false; _von = global_position; _nach = boss.rand(boss.global_position + d.normalized() * 5.2) + Vector3.UP * R; _t = 0.0; _dauer = 0.6; _hoch = 1.4
func knack() -> void:
	Fx.burst("kruemel", global_position, 1.0); Sfx.at("keks", global_position, -3, 0.1, 1.3)
	for i in 2:
		var h := Ent.glb("nusshaelfte"); get_parent().add_child(h); h.global_position = global_position; h.scale = Vector3.ONE * 1.2; h.rotation = Vector3(randf() * TAU, randf() * TAU, 0); var a := randf() * TAU + PI * i; var w := global_position + Vector3(cos(a), 0, sin(a)) * randf_range(1.4, 2.4); w.y = boss.home.y + 0.1
		var t := h.create_tween().set_parallel(); t.tween_property(h, "global_position:x", w.x, 0.55); t.tween_property(h, "global_position:z", w.z, 0.55); t.tween_property(h, "rotation", h.rotation + Vector3(9, 5, 7) * randf_range(0.6, 1.2), 0.55)
		var u := h.create_tween(); u.tween_property(h, "global_position:y", global_position.y + 0.9, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); u.tween_property(h, "global_position:y", w.y, 0.35).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); u.tween_interval(0.6); u.tween_property(h, "scale", Vector3.ONE * 0.01, 0.25); u.tween_callback(h.queue_free)
	queue_free()
