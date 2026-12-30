class_name Druckplatte
extends Node3D
## Bodenplatte. Gilt als gedrueckt, solange eine Ziehkiste (oder mit nilo auch Nilo selbst) darauf steht. Sind alle einer Gruppe unten, ist die Aufgabe geloest.
@export var gruppe := ""
@export var nilo := false
@export var model := "druckplatte"
@export var art := ""
var an := false
var _s: Node3D
var _t := 0.0
func _ready() -> void:
	add_to_group("pl_" + gruppe); var m := Ent.glb(model); add_child(m); _s = m.get_node_or_null("sw"); if _s == null: _s = m
	if model != "druckplatte": return
	var b := StaticBody3D.new(); add_child(b); Ent.cyl(b, 1.45, 0.20, 0.10)
func _physics_process(dt: float) -> void:
	_t += dt; if _t < 0.08: return
	_t = 0.0; var war := an; an = get_tree().get_nodes_in_group("ziehkisten").any(func(k: Node3D) -> bool: return _drauf(k.global_position, 0.75) and (art == "" or (k as Ziehkiste).art == art)) or (nilo and Game.player and Game.player.is_on_floor() and _drauf(Game.player.global_position, 1.3))
	if an == war: return
	create_tween().tween_property(_s, "position:y", (-0.12 if model == "druckplatte" else -0.03) if an else 0.0, 0.12); Sfx.at("switch" if an else "tick", global_position, -3, 0.0, 1.0 if an else 0.8); if an: Fx.burst("spark", global_position + Vector3.UP * 0.5); Game.cam.shake(0.12)
	if an and gruppe != "" and get_tree().get_nodes_in_group("pl_" + gruppe).all(func(q: Druckplatte) -> bool: return q.an): Game.level.fertig(gruppe)
func _drauf(q: Vector3, r: float) -> bool: return Vector2(q.x - global_position.x, q.z - global_position.z).length() < r and absf(q.y - global_position.y) < 0.9
