class_name Zwickkrabbe
extends Grummel
## Laeuft seitwaerts durch den Kies. Schwimmt jemand ueber ihr, duckt sie sich und springt ihm schnappend entgegen
var _hoch := 0.0
func _ready() -> void: model = "zwickkrabbe"; tempo = 4.6; sieht = 8.0; roam = 5.0; super(); _m.scale = Vector3.ONE * 1.05
func _play(n: String, sp := 1.0) -> void: super({"dizzy": "dizzy"}.get(n, n), sp)
## seitwaerts statt vorwaerts
func _face(d: Vector3, dt: float) -> void: var q := atan2(d.x, d.z) + (PI / 2 if st in [G.WALK, G.CHASE] else 0.0); _yaw = lerp_angle(_yaw, q, 1.0 - exp(-dt * 8.0)); _m.rotation.y = _yaw
func _will(_d: float, to: Vector3) -> bool: return Vector2(to.x, to.z).length() < 2.6 and is_on_floor()
func _los(_to: Vector3) -> void: _play("ducken"); _hoch = 0.0
func _angriff(dt: float, to: Vector3, _d: float) -> Vector3:
	_hoch += dt
	if _hoch < 0.5: _face(to, dt); return Vector3.ZERO
	if _hoch - dt < 0.5: velocity.y = clampf(sqrt(80.0 * clampf(to.y + 0.6, 0.6, 4.2)), 7.0, 18.0); _play("schnapp"); Sfx.at("schnapp", global_position, -2, 0.06); Fx.burst("blubber", global_position + Vector3.UP * 0.5, 1.0)
	if _hoch > 0.75 and is_on_floor(): st = G.DIZZY; _t = benommen - 1.1; return Vector3.ZERO
	return Vector3(to.x, 0, to.z).limit_length(1.0) * 3.4
