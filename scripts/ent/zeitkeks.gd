class_name Zeitkeks
extends StaticBody3D
## Butterkeks, der nur eine Weile da ist (Bonbonknopf am Fluss).
@export var gruppe := ""
@export var model := "butterkeks"
@export var masse := Vector3(3.5, 0.3, 2.6)
@export var rest_fx := "kruemel"
var _m: Node3D
var _c: CollisionShape3D
var _rest := 0.0
func _ready() -> void:
	collision_layer = 1; _m = Ent.glb(model)
	for b: Node in _m.find_children("*", "StaticBody3D", true, false): b.free()
	add_child(_m); _c = Ent.box(self, masse, Vector3(0, -masse.y * 0.5, 0)); _c.disabled = true; _m.visible = false; add_to_group("z_" + gruppe)
func an(sek: float, spaeter: float) -> void:
	await get_tree().create_timer(spaeter).timeout; _rest = sek - spaeter; _c.disabled = false; _m.visible = true; _m.scale = Vector3.ONE * 0.05; create_tween().tween_property(_m, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Sfx.at("appear", global_position, -5); Fx.burst("dust", global_position, 1.2)
func _process(dt: float) -> void:
	if _rest <= 0.0: return
	_rest -= dt; _m.position.x = sin(_rest * 60.0) * 0.03 if _rest < 2.0 else 0.0
	if _rest <= 0.0: _c.disabled = true; _m.visible = false; Fx.burst(rest_fx, global_position)
