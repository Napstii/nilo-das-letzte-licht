class_name Checkpoint
extends Area3D
## Laterne: Rueckkehrpunkt. Sie geht schon im Vorbeilaufen an, aber nicht durch eine Wand oder Decke hindurch.
const WEIT := 4.5
@export var face := PI
@export var ort := ""
var lit := false
var _g: MeshInstance3D
var _mt: StandardMaterial3D
var _l: OmniLight3D
var _mast: StaticBody3D
func _ready() -> void:
	collision_layer = 0; collision_mask = 2; var m := Ent.glb("lantern"); add_child(m); Ent.cyl(self, WEIT, 3.4, 1.5); _g = m.get_node("glass"); _mt = (load("res://assets/materials/m_glass.tres") as StandardMaterial3D).duplicate(); _mt.emission_energy_multiplier = 0.0; _g.material_override = _mt
	_l = OmniLight3D.new(); _l.position.y = 2.2; _l.light_color = Color(1, 0.65, 0.3); _l.omni_range = 6.5; _l.light_energy = 0; add_child(_l); body_entered.connect(func(b: Node3D) -> void: if b is Nilo: _nah = b; set_physics_process(true)); body_exited.connect(func(b: Node3D) -> void: if b is Nilo: _nah = null; set_physics_process(false)); set_physics_process(false)
	_mast = StaticBody3D.new(); var b := _mast; add_child(b); Ent.cyl(b, 0.14, 2.0, 1.0); add_to_group("laternen"); if Game.alle_lampen: _merk()
	if name in Game.lamps.get(Game.world, []): _an(0.0)
var _nah: Nilo
func _physics_process(_dt: float) -> void:
	if _nah == null or _nah._dead or Game.state != Game.State.PLAY: return
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 2.3, _nah.global_position + Vector3.UP * 0.8, 1); q.exclude = [_mast.get_rid()]
	if get_world_3d().direct_space_state.intersect_ray(q).is_empty(): set_physics_process(false); _on(_nah)
func _merk() -> void:
	if not Game.lamps.has(Game.world): Game.lamps[Game.world] = []
	if not str(name) in Game.lamps[Game.world]: Game.lamps[Game.world].append(str(name))
func platz() -> Vector3: return global_position + Vector3(sin(face + PI * 0.5), 0, cos(face + PI * 0.5)) * 1.3
func _an(sek: float) -> void:
	lit = true; var t := create_tween().set_parallel(); t.tween_property(_mt, "emission_energy_multiplier", 2.4, sek).set_trans(Tween.TRANS_BACK); t.tween_property(_l, "light_energy", 1.6, sek)
func _on(b: Node3D) -> void:
	if not b is Nilo: return
	var neu: bool = Game.last_lamp.get(Game.world, "") != str(name); b.checkpoint = platz(); Game.last_lamp[Game.world] = str(name); b.checkpoint_yaw = face
	if lit:
		if neu: Game.save_game()      # auch an einer Laterne, die schon brennt: Ab hier geht es weiter
		return
	_an(0.5); b.heal(3); Sfx.play("checkpoint", -3); Fx.burst("glow", global_position + Vector3.UP * 2.2); Game.buzz(15, 0.3)
	if not Game.lamps.has(Game.world): Game.lamps[Game.world] = []
	Game.lamps[Game.world].append(str(name)); Game.save_game()
