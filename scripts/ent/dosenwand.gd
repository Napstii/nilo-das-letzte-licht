class_name Dosenwand
extends Node3D
## Dosenwerfen: alle Dosen vom Brett, bevor die Zeit um ist. Die Uhr laeuft ab dem ersten Treffer.
@export var gruppe := "dosen"
@export var zeit := 14.0
var _d: Array = []
var _rest := 0.0
var geschafft := false
func _ready() -> void:
	for r in [[0.0, 0.0, 4], [0.0, 1.0, 3], [0.0, 2.0, 2], [0.0, 3.0, 1]]:
		for i: int in r[2]: _dose(Vector3((i - (r[2] - 1) * 0.5) * 0.66, r[1] * 0.70, 0), 0.0)
	_dose(Vector3(-2.3, 1.9, -0.1), 0.5); _dose(Vector3(2.3, 1.9, -0.1), 0.5)
func _dose(o: Vector3, fahrt: float) -> void: var d := Dose.new(); d.wand = self; d.position = o; d.fahrt = fahrt; add_child(d); _d.append(d)
func getroffen() -> void:
	if _d.all(func(q: Dose) -> bool: return q.weg):
		_rest = 0.0; Game.hud.uhr(0.0); if not geschafft: geschafft = true; Fx.burst("konfetti", global_position + Vector3.UP * 1.5, 1.5); Sfx.play("bereit"); Game.level.fertig(gruppe)
		return
	if _rest <= 0.0: _rest = zeit; Game.level.zeitlauf(gruppe, zeit)
	Game.hud.zaehler(_d.filter(func(q: Dose) -> bool: return q.weg).size(), _d.size())
func _process(dt: float) -> void:
	if _rest <= 0.0: return
	_rest -= dt; if _rest <= 0.0: Sfx.play("daneben", -4); for q: Dose in _d: q.auf()
class Dose extends StaticBody3D:
	var wand: Dosenwand
	var fahrt := 0.0
	var weg := false
	var _m: Node3D
	var _o: Vector3
	var _v := Vector3.ZERO
	var _t := 0.0
	func _ready() -> void: collision_layer = 4; add_to_group("hittable"); set_meta("pound_r", 0.0); set_meta("dash_r", 0.0); _m = Ent.glb("dose"); add_child(_m); Ent.cyl(self, 0.30, 0.68, 0.34); _o = position; _t = position.x
	func mitte() -> Vector3: return global_position + global_basis.y * 0.34
	func radius() -> float: return 0.36
	func hit(kind: String, by: Node3D) -> void:
		if weg or kind == "pound": return
		weg = true; remove_from_group("hittable"); collision_layer = 0; _t = 0.0; var d := (global_position - by.global_position).normalized() if by else Vector3.FORWARD; _v = global_basis.inverse() * (d * 5.0) + Vector3(randf_range(-1.5, 1.5), 4.5, 0); Sfx.at("dose", global_position, 0, 0.1); wand.getroffen()
	func auf() -> void:
		if not weg: return
		weg = false; _v = Vector3.ZERO; collision_layer = 4; add_to_group("hittable"); position = _o; _m.rotation = Vector3.ZERO; _m.scale = Vector3.ONE * 0.05; visible = true; create_tween().tween_property(_m, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	func _physics_process(dt: float) -> void:
		_t += dt
		if weg: if visible: _v.y -= 20.0 * dt; position += _v * dt; _m.rotation += Vector3(9, 3, 6) * dt; if _t > 1.2: visible = false
		elif fahrt > 0.0: position.y = _o.y + sin(_t * 1.8) * fahrt
