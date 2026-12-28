class_name Beisser
extends Grummel
## Aufziehgebiss: klappert, rennt in Schueben und schnappt.
var _klapp := 0.0
func _init() -> void: model = "beisser"; tempo = 5.2; sieht = 8.5; rest_fx = "kruemel"
func _lauf(dt: float) -> float:
	_klapp += dt; if fmod(_klapp, 0.21) < dt: Sfx.at("klapper", global_position, -7, 0.08)
	return tempo * (1.25 if fmod(_klapp, 2.2) < 1.3 else 0.25)
