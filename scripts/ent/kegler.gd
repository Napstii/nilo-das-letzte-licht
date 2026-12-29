class_name Kegler
extends Grummel
## Kegel mit Laune: nimmt Anlauf, wirft sich auf den Bauch und rutscht. Danach liegt er erst mal da.
var _r := Vector3.FORWARD
func _init() -> void: model = "kegler"; tempo = 4.6; sieht = 10.0; rest_fx = "konfetti"; benommen = 1.9
func _will(d: float, to: Vector3) -> bool: return d < 7.0 and absf(to.y) < 1.4 and _t > 0.7
func _los(to: Vector3) -> void: to.y = 0; _r = to.normalized(); _play("sprung"); Sfx.at("alert", global_position, -2, 0.05, 1.3)
func _angriff(dt: float, to: Vector3, _d: float) -> Vector3:
	if _t < 0.42: to.y = 0; _r = to.normalized(); _face(to, dt * 1.6); return Vector3.ZERO
	if _cur != "rutsch": _play("rutsch"); Sfx.at("rutsch", global_position, -2, 0.06); velocity = _r * 12.0
	zaeh = 9.0; if Engine.get_physics_frames() % 5 == 0: Fx.burst("dust", global_position, 0.8)
	if is_on_wall() and _t > 0.5: Sfx.at("kegel", global_position, 0, 0.06); Fx.burst("dust", global_position, 1.4); velocity = -_r * 4.0 + Vector3.UP * 4.0; st = G.DIZZY; _t = 0.0; return Vector3.ZERO
	if _t > 1.25: st = G.DIZZY; _t = 0.0; Sfx.at("kegel", global_position, -8, 0.1, 0.8)
	return _r * 11.0 * clampf((1.25 - _t) * 2.4, 0.25, 1.0)
func _die() -> void:
	if st != G.DEAD: Sfx.at("kegel", global_position, 1, 0.08)
	super()
