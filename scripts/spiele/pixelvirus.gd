class_name Pixelvirus
extends Node3D
## Ein Pixelvirus aus der Reihe
var art := 0
var spiel: Node
var weg := false
func _ready() -> void: add_to_group("hittable"); add_child(Ent.glb("pixelvirus%d" % art)); scale = Vector3.ONE * 1.25
func mitte() -> Vector3: return global_position + Vector3.UP * 0.8
func radius() -> float: return 0.95
func hit(kind: String, _by: Node3D) -> void:
	if weg or kind != "kugel": return
	weg = true; remove_from_group("hittable"); Fx.burst("pixel", mitte(), 1.5); Sfx.play("pixel", -4, 0.1, 1.2); spiel.call("getroffen", self); queue_free()
