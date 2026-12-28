class_name Crate
extends StaticBody3D
@export var loot := 3
var _dead := false
func _ready() -> void: collision_layer = 1 | 4; add_child(Ent.glb("crate")); Ent.box(self, Vector3(0.98, 1.0, 0.98), Vector3(0, 0.5, 0)); add_to_group("hittable"); set_meta("pound_r", 2.0); set_meta("dash_r", 1.15)
func hit(_kind: String, _by: Node3D) -> void:
	if _dead: return
	_dead = true; remove_from_group("hittable"); Sfx.at("crate", global_position); Fx.burst("wood", global_position + Vector3.UP * 0.5); Fx.burst("dust", global_position + Vector3.UP * 0.4, 1.5); Coin.spill(get_parent(), global_position + Vector3.UP * 0.6, loot, global_position.y); Game.cam.shake(0.15); Game.buzz(20, 0.5); queue_free()
