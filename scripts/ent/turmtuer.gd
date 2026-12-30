class_name Turmtuer
extends Node3D
## Firewall vor dem Serverturm. Mit genug Lichtern schalten die Einheiten sie ab, dahinter wartet der Aufzug aufs Dach.
var offen := false
var _m: Node3D
var _b: StaticBody3D
var _nah := false
func _ready() -> void:
	_m = Ent.glb("feuerwand"); add_child(_m); _b = StaticBody3D.new(); _b.collision_layer = 1; _b.add_to_group("glatt"); add_child(_b); Ent.box(_b, Vector3(6.4, 5.8, 0.5), Vector3(0, 2.9, 0)); if Game.flags.has("firewall") or Game.has_light("cyber", "turm1"): auf(0.0)
func auf(sek := 1.4) -> void:
	offen = true; _b.collision_layer = 0; if sek <= 0.0: _m.visible = false; return
	Sfx.play("firewall"); Fx.burst("pixel", global_position + Vector3.UP * 3.0, 4.0); var t := create_tween(); t.tween_property(_m, "scale", Vector3(1.0, 0.01, 1.0), sek).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT); t.tween_callback(func() -> void: _m.visible = false)
func _physics_process(_dt: float) -> void:
	if offen or Game.player == null: return
	var d := Game.player.global_position.distance_to(global_position + Vector3(0, 0, 1.0)); var nah := d < 6.5 and Game.state == Game.State.PLAY and Game.player.is_on_floor()
	if nah and not _nah: Game.level.firewall(self)
	if nah: _nah = true
	elif d > 9.0: _nah = false
