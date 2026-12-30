class_name Windscheibe
extends StaticBody3D
## Zielscheibe am Windturm. Getroffen faehrt sie fuer kurze Zeit die Platten ihrer Gruppe aus, dann klappt sie wieder hoch.
@export var gruppe := ""
@export var zeit := 7.0
var _s: Node3D
var _rest := 0.0
func _ready() -> void: collision_layer = 1 | 4; var m := Ent.glb("zielscheibe_neon"); m.scale = Vector3.ONE * 1.5; add_child(m); _s = m.get_node("scheibe"); Ent.cyl(self, 0.3, 1.1, 0.55); add_to_group("hittable"); add_to_group("glatt"); set_meta("dash_r", 0.0); set_meta("pound_r", 0.0)
func mitte() -> Vector3: return _s.to_global(Vector3(0, 0.5, 0.05))
func radius() -> float: return 0.8
func hit(kind: String, _by: Node3D) -> void:
	if _rest > 0.0 or kind != "kugel": return
	_rest = zeit; remove_from_group("hittable"); Sfx.at("scheibe", global_position, 2, 0.04); Fx.burst("funken", mitte(), 1.4); create_tween().tween_property(_s, "rotation:x", -1.6, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT); Game.level.zeitlauf(gruppe, zeit)
func _process(dt: float) -> void:
	if _rest <= 0.0: return
	var v := _rest; _rest -= dt; if fmod(v, 1.0 if _rest > 2.5 else 0.5) < dt: Sfx.play("tick", -9 if _rest > 2.5 else -4, 0.0, 1.0 if _rest > 2.5 else 1.3)
	if _rest <= 0.0: add_to_group("hittable"); create_tween().tween_property(_s, "rotation:x", 0.0, 0.3).set_trans(Tween.TRANS_BACK); Sfx.at("switch", global_position, -8)
