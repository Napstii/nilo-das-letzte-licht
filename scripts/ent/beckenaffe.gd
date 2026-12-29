class_name Beckenaffe
extends Grummel
## Blechaffe mit Becken: jeder Schlag schickt eine Schallwelle ueber den Boden. Drueberspringen!
func _init() -> void: model = "beckenaffe"; tempo = 2.2; sieht = 10.0; rest_fx = "konfetti"; roam = 3.0
func _ready() -> void: super(); _m.scale = Vector3.ONE * 1.15
func _will(d: float, to: Vector3) -> bool: return d < 7.5 and absf(to.y) < 2.0 and _t > 0.5
func _los(_to: Vector3) -> void: _cur = ""; _play("klatsch")
func _angriff(dt: float, to: Vector3, _d: float) -> Vector3:
	_face(to, dt); if _t > 0.55 and _t - dt <= 0.55: Schallring.los(get_parent(), global_position, 7.5, 6.6); Sfx.at("becken", global_position, 1, 0.05); Fx.burst("spark", global_position + Vector3.UP * 0.9, 1.0); Game.cam.shake(0.14)
	if _t > 0.95: _play("idle")
	if _t > 1.9: st = G.CHASE; _t = 0.0
	return Vector3.ZERO
