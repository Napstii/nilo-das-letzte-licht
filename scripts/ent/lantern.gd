class_name Checkpoint
extends Area3D
@export var face := PI
@export var ort := ""
var lit := false
var _g: MeshInstance3D
var _mt: StandardMaterial3D
var _l: OmniLight3D
func _ready() -> void:
	collision_layer = 0; collision_mask = 2; var m := Ent.glb("lantern"); add_child(m); Ent.cyl(self, 1.9, 3.0, 1.5); _g = m.get_node("glass"); _mt = (load("res://assets/materials/m_glass.tres") as StandardMaterial3D).duplicate(); _mt.emission_energy_multiplier = 0.0; _g.material_override = _mt
	_l = OmniLight3D.new(); _l.position.y = 2.2; _l.light_color = Color(1, 0.65, 0.3); _l.omni_range = 6.5; _l.light_energy = 0; add_child(_l); body_entered.connect(_on)
	var b := StaticBody3D.new(); add_child(b); Ent.cyl(b, 0.14, 2.0, 1.0); add_to_group("laternen"); if Game.alle_lampen: _merk()
	if name in Game.lamps.get(Game.world, []): _an(0.0)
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
