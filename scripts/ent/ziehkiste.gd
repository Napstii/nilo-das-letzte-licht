class_name Ziehkiste
extends AnimatableBody3D
## Schwere Kiste mit Griff. Die Klatschhand zieht sie jedes Mal ein Feld weit heran.
@export var feld := Rect2(-6, -6, 12, 12)       ## hier darf sie stehen (Welt, x und z)
@export var schritt := 2.0
@export var model := "ziehkiste"
@export var art := ""                           ## passt nur auf die Platte mit derselben Angabe
var _o: Vector3
var _rutscht := false
func _ready() -> void: sync_to_physics = false; collision_layer = 1; add_to_group("ziehkisten"); add_to_group("greifbar"); add_child(Ent.glb(model)); Ent.box(self, Vector3(1.66, 1.62, 1.66), Vector3(0, 0.81, 0)); _o = position
func griff() -> Vector3: return global_position + Vector3.UP * 0.95
func art_griff() -> String: return "ziehen"
func greif_bereit() -> bool:
	if _rutscht or Game.player == null: return false
	var d := Game.player.global_position - global_position; return not (Vector2(d.x, d.z).length() < 1.5 and d.y > 0.8)      # nicht, waehrend er obendrauf steht
func richtung(p: Vector3) -> Vector3: var d := p - global_position; return Vector3(signf(d.x), 0, 0) if absf(d.x) > absf(d.z) else Vector3(0, 0, signf(d.z))
func _platz(z: Vector3) -> bool:
	if not feld.grow(0.05).has_point(Vector2(z.x, z.z)): return false
	for k: Node3D in get_tree().get_nodes_in_group("ziehkisten"): if k != self and Vector2(k.global_position.x - z.x, k.global_position.z - z.z).length() < schritt * 0.8: return false
	var q := PhysicsShapeQueryParameters3D.new(); var b := BoxShape3D.new(); b.size = Vector3(1.4, 1.0, 1.4); q.shape = b; q.transform.origin = z + Vector3.UP * 0.95; q.collision_mask = 1; q.exclude = [get_rid()]; return get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()
func gegriffen(p: Nilo) -> void:
	var r := richtung(p.global_position); var z := global_position + r * schritt; var d := p.global_position - z
	if maxf(absf(d.x), absf(d.z)) < 1.25 and absf(d.y) < 1.5 or not _platz(z): _ruckel(r); return
	_rutscht = true; Sfx.at("kiste", global_position, 0, 0.05); var t := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); t.tween_property(self, "global_position", z, 0.38).set_trans(Tween.TRANS_SINE); for i in 3: Fx.burst("dust", global_position - r * 0.8 + Vector3(0, 0.1, 0), 0.9); await get_tree().create_timer(0.12).timeout
	await get_tree().create_timer(0.06).timeout; _rutscht = false
func _ruckel(r: Vector3) -> void: Sfx.at("leer", global_position, -6, 0.0, 0.7); var o := get_child(0) as Node3D; var t := create_tween(); t.tween_property(o, "position", r * 0.10, 0.06); t.tween_property(o, "position", Vector3.ZERO, 0.22).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
func zurueck() -> void: Fx.burst("dust", global_position + Vector3.UP * 0.6, 1.8); position = _o; reset_physics_interpolation(); Fx.burst("spark", global_position + Vector3.UP * 0.8); Sfx.at("appear", global_position, -6)
