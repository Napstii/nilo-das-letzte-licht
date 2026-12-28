class_name BroeselKeks
extends AnimatableBody3D
## Keks, der kurz nach dem Betreten zerbroeselt und spaeter wiederkommt.
@export var halt := 0.65
@export var wieder := 3.2
var _m: Node3D
var _c: CollisionShape3D
var _t := -1.0
var _weg := false
func _ready() -> void:
	sync_to_physics = false; collision_layer = 1; _m = Ent.glb("keks")
	for b: StaticBody3D in _m.find_children("*", "StaticBody3D", true, false): b.free()
	add_child(_m); _c = Ent.cyl(self, 1.68, 0.42, -0.21); _m.rotation.y = position.x * 1.7
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	if _t < 0.0:
		var d := p.global_position - global_position; if p.is_on_floor() and Vector2(d.x, d.z).length() < 1.75 and absf(d.y) < 0.35: _t = 0.0; Sfx.at("keks", global_position, -4)
		return
	_t += dt
	if not _weg:
		_m.position = Vector3(sin(_t * 70.0) * 0.04, -0.05, cos(_t * 63.0) * 0.04)
		if _t > halt: _weg = true; _t = 0.0; _c.disabled = true; _m.visible = false; Sfx.at("keks", global_position, 0, 0.1, 0.8); Fx.burst("kruemel", global_position, 1.4); Fx.burst("dust", global_position, 1.5)
	elif _t > wieder: _weg = false; _t = -1.0; _c.disabled = false; _m.visible = true; _m.position = Vector3.ZERO; _m.scale = Vector3.ONE * 0.05; create_tween().tween_property(_m, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
