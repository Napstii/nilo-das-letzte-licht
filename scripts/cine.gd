class_name Cine
extends Camera3D
## Filmkamera: weiche Fahrten, ruhige Handkamera, Schaerfentiefe auf das Motiv, sanfte Rueckgabe an die Spielkamera.

var _p: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _l: Array[Vector3] = [Vector3.ZERO, Vector3.FORWARD]
var _f := Vector2(42, 42)
var _roll := Vector2.ZERO
var _t := 0.0
var _sec := 1.0
var _on: Node3D
var _base := Vector3.ZERO
var _hand := 1.0
var _blur := 0.0
var _ease := "io"
var _n := FastNoiseLite.new()
var _time := 0.0
var _back := 0.0
var _back_sec := 0.0
var _from := Transform3D.IDENTITY
var _from_fov := 42.0
var _um := Vector3.ZERO
var _kick := 0.0
var _fill: OmniLight3D
var _fill_e := 0.0

func _ready() -> void:
	near = 0.05; far = 900; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; process_priority = 20; _n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; _n.frequency = 0.35
	attributes = CameraAttributesPractical.new(); _fill = OmniLight3D.new(); _fill.omni_range = 7.0; _fill.omni_attenuation = 0.8; _fill.light_energy = 0.0; _fill.light_specular = 0.7; _fill.position = Vector3(-1.1, 1.0, 0.2); add_child(_fill)      # weiches Aufhelllicht neben der Kamera

## p = Kameraort, l = Blickpunkt (Anfang, Ende). Optionen: on (Node: Orte sind relativ und werden verfolgt), fov1, hand, blur, roll0/roll1, ease (io, out, lin)
func shot(p0: Vector3, l0: Vector3, p1: Vector3, l1: Vector3, sec: float, fv := 42.0, o := {}) -> void:
	_p = [p0, p1]; _l = [l0, l1]; _sec = maxf(sec, 0.01); _t = 0.0; _f = Vector2(fv, o.get("fov1", fv)); _hand = o.get("hand", 1.0); _blur = o.get("blur", 0.0); _roll = Vector2(o.get("roll0", 0.0), o.get("roll1", 0.0)); _on = o.get("on"); _fill.light_energy = o.get("fill", 0.0); _fill.light_color = o.get("fillc", Color(1.0, 0.84, 0.66)); _ease = o.get("ease", "io"); _back_sec = 0.0; _kick = 0.0
	if _on: _base = _on.global_position
	make_current(); _place(0.0); if Game.player and is_instance_valid(Game.player.funke): Game.player.funke.schnitt()
func kick(v: float) -> void: _kick = minf(1.0, _kick + v)
func _process(dt: float) -> void:
	if not current or Game.player == null: return
	RenderingServer.global_shader_parameter_set("freisicht", Vector4(global_position.x, global_position.y, global_position.z, 0.95 if Game.player and global_position.distance_to(Game.player.global_position) < 6.5 else 0.0))      # Laub vor der Linse blendet auch hier aus
	_time += dt; _kick = maxf(0.0, _kick - dt * 1.6)
	if _back_sec > 0.0:
		_back += dt / _back_sec; var k := smoothstep(0.0, 1.0, _back); global_transform = _zurueck(k); fov = lerpf(_from_fov, Game.cam.fov, k); (attributes as CameraAttributesPractical).dof_blur_amount = _blur * (1.0 - k)
		_fill.light_energy *= 1.0 - k
		if _back >= 1.0: _back_sec = 0.0; Game.cam.live = false; Game.cam.make_current()
		return
	_t += dt; _place(dt)
## Nah bei Nilo schwenkt sie im Bogen um ihn herum, statt durch ihn hindurch zu fliegen
func _zurueck(k: float) -> Transform3D:
	var zu := Game.cam.global_transform; var m := Game.player.global_position + Vector3.UP; var a := _from.origin - _um; var b := zu.origin - m; if a.length() > 7.5: return _from.interpolate_with(zu, k)
	var wa := atan2(a.x, a.z); var w := wa + wrapf(atan2(b.x, b.z) - wa, -PI, PI) * k; var r := lerpf(Vector2(a.x, a.z).length(), Vector2(b.x, b.z).length(), k); return Transform3D(Basis(_from.basis.get_rotation_quaternion().slerp(zu.basis.get_rotation_quaternion(), k)), m + Vector3(sin(w) * r, lerpf(a.y, b.y, k), cos(w) * r))
func _k() -> float:
	var x := clampf(_t / _sec, 0.0, 1.0)
	match _ease:
		"out": return 1.0 - pow(1.0 - x, 3.0)
		"lin": return x
		_: return lerpf(x, x * x * (3.0 - 2.0 * x), 0.8)
func _place(dt: float) -> void:
	var k := _k(); if _on and is_instance_valid(_on): _base = _base.lerp(_on.global_position, 1.0 - exp(-dt * 6.0))
	var o := _base if _on else Vector3.ZERO; var p := o + _p[0].lerp(_p[1], k); var l := o + _l[0].lerp(_l[1], k); var d := maxf(p.distance_to(l), 0.1)
	var n := Vector3(_n.get_noise_1d(_time), _n.get_noise_1d(_time + 80.0), _n.get_noise_1d(_time + 160.0)); var s := Vector3(sin(_time * 53.0), sin(_time * 47.0 + 1.0), sin(_time * 61.0)) * _kick * _kick
	global_position = p + n * 0.030 * _hand * minf(d * 0.25, 2.0) + s * 0.06; look_at(l + Vector3(n.y, n.z, n.x) * 0.020 * _hand * d); rotate_object_local(Vector3.BACK, deg_to_rad(lerpf(_roll.x, _roll.y, k) + n.z * 0.7 * _hand + s.x * 1.5)); fov = lerpf(_f.x, _f.y, k)
	var a := attributes as CameraAttributesPractical; var on := _blur > 0.0 and Game.quality > 0
	a.dof_blur_far_enabled = on; a.dof_blur_near_enabled = on and Look.plus(); a.dof_blur_amount = _blur; a.dof_blur_far_distance = d * 1.18 + 0.25; a.dof_blur_far_transition = d * 1.4 + 0.5; a.dof_blur_near_distance = d * 0.62; a.dof_blur_near_transition = d * 0.4
func give_back(sec := 1.0) -> void:
	Game.cam.live = true; _from = global_transform; _from_fov = fov; _um = Game.player.global_position + Vector3.UP; _back = 0.0; _back_sec = sec
