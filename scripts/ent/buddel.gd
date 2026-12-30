class_name Buddel
extends Node3D
## Aufgewuehlte Stelle im Zucker: Stampfen graebt etwas aus.
@export var gruppe := ""
var _m: Node3D
func _ready() -> void:
	if Game.geloest(gruppe): Ent.weg(self); return
	add_to_group("hittable"); add_to_group("g_" + gruppe); set_meta("pound_r", 2.0); set_meta("dash_r", 0.0); _m = Ent.glb("streuselhaufen"); _m.scale = Vector3.ONE * 1.2; add_child(_m)
func _process(_dt: float) -> void: if Game.player and global_position.distance_to(Game.player.global_position) < 25.0 and Engine.get_process_frames() % 50 == 0: Fx.burst("dust", global_position, 0.8)
func hit(kind: String, _by: Node3D) -> void:
	if kind != "pound": return
	remove_from_group("hittable"); Fx.burst("land", global_position, 2.0); Fx.burst("kruemel", global_position, 1.6); Sfx.play("crate", -3, 0.1, 0.7); Coin.spill(get_parent(), global_position + Vector3.UP * 0.4, 4, global_position.y); Game.level.zaehl(gruppe); _m.queue_free(); set_process(false)
