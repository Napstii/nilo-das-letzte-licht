class_name DeskBell
extends StaticBody3D
## Tischklingel. "Ping" laesst die Knopfbruecke erscheinen.
signal rung
var _b: Node3D
var _t := 9.0
var used := false
func _ready() -> void: collision_layer = 1 | 4; var m := Ent.glb("bell"); m.scale = Vector3.ONE * 1.25; add_child(m); _b = m.get_node("sw"); Ent.cyl(self, 0.75, 1.0, 0.5); add_to_group("hittable"); set_meta("pound_r", 1.8)
func hit(_k: String, _by: Node3D) -> void:
	_t = 0.0; Sfx.at("switch", global_position, 2, 0.0, 1.6); Fx.burst("spark", global_position + Vector3.UP)
	if not used: used = true; rung.emit()
func _process(dt: float) -> void: _t += dt; _b.rotation.z = sin(_t * 46.0) * 0.10 * exp(-_t * 5.0); _b.position.y = -0.06 * exp(-_t * 14.0)
