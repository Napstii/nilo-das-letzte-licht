class_name Wachwolke
extends AnimatableBody3D
## Wolke mit Gesicht. Ist sie wach, schuettelt sie jeden ab. Im Dunkeln schlaeft sie ein und haelt still.
@export var travel := Vector3.ZERO
@export var period := 6.0
@export var phase := 0.0
@export var gross := 1.0
var _m: Node3D
var _lider: Node3D
var _augen: Node3D
var _brauen: Node3D
var _mund: Node3D
var _o := Vector3.ZERO
var _t := 0.0
var _s := 0.0
var _auf := 0.0          ## so lange steht er schon drauf
var schlaeft := false
var _zz := 0.0
var _w := 0.0
func _ready() -> void:
	sync_to_physics = true; collision_layer = 1; _m = Ent.glb("wachwolke"); _m.scale = Vector3.ONE * gross; add_child(_m); _lider = _m.get_node("lider"); _augen = _m.get_node("augen"); _brauen = _m.get_node("brauen"); _mund = _m.get_node("mund"); Ent.cyl(self, 1.62 * gross, 0.6, -0.30); _o = position; _t = phase * period; _lider.visible = false
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	if not schlaeft: _t += dt                                                    # schlafend bleibt sie stehen, wo sie gerade ist
	if travel != Vector3.ZERO: position = _o + travel * smoothstep(0.05, 0.95, pingpong(_t / period * 2.0, 1.0))
	var d := p.global_position - global_position; if d.length() > 70.0: return
	var n := Nacht.drin(global_position, 0.3)
	if n != schlaeft: schlaeft = n; _s = 0.0; _lider.visible = n; _augen.visible = not n; _brauen.visible = not n; _mund.scale = Vector3.ONE * (0.6 if n else 1.0); Sfx.at("gaehn" if n else "alert", global_position, -9, 0.1, 1.5 if n else 0.7)
	_s += dt; var steht := p.is_on_floor() and Vector2(d.x, d.z).length() < 1.75 * gross and absf(d.y) < 0.4
	if schlaeft:
		_auf = 0.0; var a := 1.0 + 0.025 * sin(_s * 1.9); _m.scale = Vector3(a, 2.0 - a, a) * gross; _m.position = Vector3.ZERO; _m.rotation = Vector3.ZERO; _zz -= dt
		if _zz <= 0.0 and d.length() < 26.0: _zz = 1.3; Zz.los(global_position + Vector3(0.7, 0.5, 0.4) * gross)
		return
	_w += dt; _m.scale = Vector3.ONE * gross; _auf = _auf + dt if steht and Game.state == Game.State.PLAY else maxf(0.0, _auf - dt * 2.0); var r := clampf(_auf / 0.32, 0.0, 1.0)
	_m.position = Vector3(sin(_w * 47.0) * 0.10, absf(sin(_w * 39.0)) * 0.05, cos(_w * 43.0) * 0.10) * r; _m.rotation.z = sin(_w * 45.0) * 0.06 * r
	_brauen.position.y = -0.05 * r
	if _auf > 0.32 and steht:
		_auf = 0.0; var w := randf() * TAU; if Vector2(d.x, d.z).length() > 0.3: w = atan2(d.x, d.z)
		p.velocity = Vector3(sin(w) * 8.5, 6.5, cos(w) * 8.5); p._lock_air = 0.35; Sfx.at("bounce", global_position, -3, 0.05, 0.7); Fx.burst("dust", global_position, 1.3); Game.buzz(35, 0.6)
