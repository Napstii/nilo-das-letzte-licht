class_name Bettwanze
extends Grummel
## Aufziehkaefer aus Knoepfen. Krabbelt weg, dreht sich um und wirft mit Flusen.
var _warf := false
func _init() -> void: model = "bettwanze"; tempo = 3.4; sieht = 12.0; rest_fx = "stuff"; roam = 4.0; benommen = 2.4
func _will(d: float, to: Vector3) -> bool: return d > 2.6 and d < 11.0 and absf(to.y) < 3.0 and _t > 1.3
func _los(_to: Vector3) -> void: _warf = false; _play("wurf"); Sfx.at("tick", global_position, -4, 0.1, 0.6)
func _angriff(dt: float, to: Vector3, _d: float) -> Vector3:
	_face(-to if _t < 0.6 else to, dt * 1.4)
	if not _warf and _t > 0.62: _warf = true; Fluse.los(get_parent(), global_position + Vector3.UP * 0.7, Game.player); Sfx.at("wurf", global_position, -3, 0.08)
	if _t > 1.15: st = G.CHASE; _t = 0.0
	return Vector3.ZERO
