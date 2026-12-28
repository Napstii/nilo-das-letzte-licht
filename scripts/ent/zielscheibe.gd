class_name Zielscheibe
extends StaticBody3D
## Zuckergussscheibe zum Umschiessen. Stehen mehrere zusammen, gibt es fuer die letzte einen Haufen Knoepfe.
@export var gruppe := "scheiben"
@export var fahrt := 0.0            ## so weit pendelt sie zur Seite
var _s: Node3D
var _m: Node3D
var _t := 0.0
var um := false
func _ready() -> void:
	collision_layer = 1 | 4; add_to_group("g_" + gruppe); _m = Ent.glb("zielscheibe"); add_child(_m); _s = _m.get_node("scheibe"); Ent.cyl(self, 0.24, 0.75, 0.38); _t = global_position.x
	if Game.flags.has(gruppe): um = true; _s.rotation.x = -1.75; set_physics_process(false)
	else: add_to_group("hittable")
	set_meta("dash_r", 0.0); set_meta("pound_r", 0.0)
func mitte() -> Vector3: return _s.to_global(Vector3(0, 0.5, 0.08))
func radius() -> float: return 0.5
func _physics_process(dt: float) -> void:
	if fahrt <= 0.0 or um: return
	_t += dt; _m.position.x = sin(_t * 1.5) * fahrt
func hit(kind: String, _by: Node3D) -> void:
	if um or kind == "pound": return
	um = true; remove_from_group("hittable"); Sfx.at("scheibe", global_position, 0, 0.05); Fx.burst("kruemel", mitte(), 0.9); Coin.spill(get_parent(), mitte(), 1, global_position.y); var t := create_tween(); t.tween_property(_s, "rotation:x", -1.75, 0.42).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	Game.level.zaehl(gruppe); if get_tree().get_nodes_in_group("g_" + gruppe).any(func(q: Zielscheibe) -> bool: return not q.um): return
	Game.flags[gruppe] = true; Game.save_game(); await get_tree().create_timer(0.4).timeout; Sfx.play("bereit"); Fx.burst("konfetti", global_position + Vector3.UP * 1.5); Coin.spill(get_parent(), global_position + Vector3.UP * 0.8, 10, global_position.y)
	if Game.player.n0l1: Game.player.n0l1.spiel("freu", 0.1)
