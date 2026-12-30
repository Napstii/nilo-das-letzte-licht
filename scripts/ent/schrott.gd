class_name Schrott
extends Node3D
## Eine kaputte Maschine im Zucker. Sie funkt noch ab und zu, und kaputt ist sie auch nicht.
var n: N0l1
var _t := 1.0
var _los := false
func _ready() -> void:
	if Game.n0l1: Ent.weg(self); return
	var k := Ent.glb("krater"); add_child(k); _neigen.call_deferred(k); n = N0l1.new(); add_child(n); n.auge_an = 0.0; n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var a := Area3D.new(); a.collision_layer = 0; a.collision_mask = 2; add_child(a); Ent.cyl(a, 2.7, 3.0, 1.2); a.body_entered.connect(func(b: Node3D) -> void: if b is Nilo: _find())
## Der Zucker schmiegt sich an den Hang
func _neigen(k: Node3D) -> void:
	await get_tree().physics_frame; var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 1.5, global_position + Vector3.DOWN * 2.0, 1))
	if h and is_instance_valid(k): k.global_basis = Basis(Quaternion(Vector3.UP, h.normal)) * k.global_basis
func _process(dt: float) -> void:
	if _los or n == null or Game.player == null: return
	_t -= dt; if _t > 0.0 or Game.state != Game.State.PLAY: return
	_t = randf_range(1.6, 3.4); if global_position.distance_to(Game.player.global_position) > 22.0: return
	n.spiel("zucken", 0.0); n.auge_an = 0.8; Fx.burst("funken", global_position + Vector3(0, 0.45, 0), 0.7); Sfx.at("kurzschluss", global_position, -7); create_tween().tween_property(n, "auge_an", 0.0, 0.35)
func _find() -> void:
	if _los or Game.state != Game.State.PLAY: return
	_los = true; if Game.level.fast: Game.n0l1 = true; n.queue_free(); Game.player.mit_n0l1(); Game.changed.emit(); return
	while not Game.player.is_on_floor(): await get_tree().physics_frame
	(Game.level.story as StorySuess).n0l1_szene(self)
