class_name MiraDa
extends StaticBody3D
## Mira im Hof am Leuchtturm. Was sie sagt, entscheidet die Welt.
var rolle := "mira"
var wer := "Mira"
var text := ""
var _m: Node3D
var _a: AnimationPlayer
var _yaw := 0.0
var _heim := 0.0
var _nah := false
var _wink := 0.0
func _ready() -> void:
	collision_layer = 1; _m = Ent.glb("mira"); add_child(_m); _a = _m.find_child("AnimationPlayer", true, false); _a.play("idle"); Ent.cyl(self, 0.42, 1.6, 0.8); _heim = rotation.y; rotation.y = 0.0; _yaw = _heim
	var a := Area3D.new(); a.collision_layer = 0; a.collision_mask = 2; add_child(a); Ent.sphere(a, 3.4, 0.6); a.body_entered.connect(func(b: Node3D) -> void: if b is Nilo: _an()); a.body_exited.connect(func(b: Node3D) -> void: if b is Nilo and _nah: _nah = false; Game.hint.emit(""))
func _an() -> void:
	if Game.state != Game.State.PLAY: return
	_nah = true; Game.hint.emit("@Mira@" + (Game.level as Level).mira_sagt()); Sfx.at("blip", global_position, -10, 0.05, 0.6)
func _process(dt: float) -> void:
	var p := Game.player; if p == null: return
	var d := p.global_position - global_position; var weit := d.length(); if weit > 40.0: return
	_yaw = lerp_angle(_yaw, atan2(d.x, d.z) if _nah else _heim, 1.0 - exp(-dt * 4.0)); _m.rotation.y = _yaw; _wink -= dt
	if not _nah and weit < 12.0 and weit > 5.0 and _wink < 0.0: _wink = 22.0; _a.play("wave", 0.35); _a.queue("idle")
