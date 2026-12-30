class_name Abschuss
extends StaticBody3D
## Kondensator: laedt sich auf, solange Nilo draufsteht, und schiesst ihn dann hoch
@export var height := 8.0
@export var laden := 1.5
@export var wurf := Vector3.ZERO
var _k: Node3D
var _r: Array = []
var _l := 0.0
var _v := 0.0
var _a := 0.0
func _ready() -> void:
	collision_layer = 1; add_to_group("glatt"); var m := Ent.glb("abschuss"); add_child(m); _k = m.get_node("kolben"); _r = m.find_children("huelle", "MeshInstance3D", true, false); Ent.cyl(self, 1.35, 1.6, 0.8); _farbe()
func _farbe() -> void: for q: MeshInstance3D in _r: q.set_instance_shader_parameter("an", 0.12 + 0.88 * _l)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	var d := p.global_position - global_position; var drauf := p.is_on_floor() and Vector2(d.x, d.z).length() < 1.45 and absf(d.y - 1.6) < 0.35 and Game.state == Game.State.PLAY; var alt := _l
	_l = minf(1.0, _l + dt / laden) if drauf else maxf(0.0, _l - dt * 1.4); if alt != _l: _farbe()
	if drauf and int(alt * 5.0) != int(_l * 5.0): Sfx.at("ratchet", global_position, -4, 0.0, 0.8 + _l * 0.8); Fx.burst("funken", global_position + Vector3(0, 1.0, 0), 0.4 + _l)
	if _l >= 1.0: _l = 0.0; _farbe(); p.bounce(height, "spring", "jump3"); p._long = wurf != Vector3.ZERO; p.velocity += wurf; Sfx.at("abschuss", global_position, -1, 0.04); Game.cam.shake(0.35); Fx.burst("funken", global_position + Vector3.UP * 1.8, 2.0); Fx.ring(global_position + Vector3.UP * 1.6, 3.0, 0.4, Color(1.0, 0.85, 0.3)); _v = 14.0
	_v += (-_a * 300.0 - _v * 10.0) * dt; _a += _v * dt; _k.position.y = 1.3 + clampf(_a - _l * 0.22, -0.3, 1.2)
