class_name Ventil
extends StaticBody3D
## Rotes Handrad: Schwimmstoss, Drehung, Kugel oder Funke drehen es. Meldet sich mit gedreht
signal gedreht
var _rad: Node3D
var _zeiger: Node3D
var _ruhe := 0.0
var _w := 0.0
var _v := 0.0
func _ready() -> void:
	collision_layer = 1 | 4; collision_mask = 0; add_to_group("hittable"); add_to_group("duenn"); set_meta("dash_r", 1.55); var m := Ent.glb("flutventil"); add_child(m); Ent.frei(m); _rad = m.find_child("rad", true, false); _zeiger = m.find_child("zeiger", true, false); Ent.cyl(self, 0.30, 1.2, 0.6)
func mitte() -> Vector3: return global_position + global_basis.y * 0.9
func hit(_art: String, _by: Node3D) -> void:
	if _ruhe > 0.0 or Game.state != Game.State.PLAY: return
	_ruhe = 0.7; _v = 16.0; Sfx.at("ventil", global_position, 0, 0.05); Fx.burst("blubber", mitte(), 0.8); Game.buzz(30, 0.6); gedreht.emit()
func _process(dt: float) -> void:
	_ruhe -= dt; if absf(_v) < 0.05: return
	_v = move_toward(_v, 0.0, dt * 18.0); _w += _v * dt; _rad.rotation.y = _w
