class_name Albtraeumchen
extends Node3D
## Kleiner Schatten mit Kulleraugen. Es gibt ihn nur im Dunkeln unter dem Schirm: Dann schwebt er durch Waende auf Nilo zu. Licht und Funke vertreiben ihn.
@export var tempo := 3.3
@export var weit := 15.0               ## so nah muss Nilo sein, damit es ihn bemerkt
var _m: Node3D
var _a: AnimationPlayer
var _da := false
var _o := Vector3.ZERO
var _t := 0.0
var _pause := 0.0
func _ready() -> void:
	_m = Ent.glb("albtraeumchen"); add_child(_m); _a = _m.find_child("AnimationPlayer", true, false); _m.visible = false; _o = global_position; add_to_group("hittable"); set_meta("pound_r", 0.0); set_meta("dash_r", 0.0); _t = randf() * 6.0
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	_pause -= dt; var n := Nacht.r > 6.0 and Game.state == Game.State.PLAY and not p._dead and _pause <= 0.0 and _o.distance_to(p.global_position) < weit + (6.0 if _da else 0.0) and p.schirm.offen
	if n and not _da: _da = true; global_position = _o; _m.visible = true; _m.scale = Vector3.ONE * 0.05; _a.play("flug", 0.1); reset_physics_interpolation(); Sfx.at("albtraum", _o, -5, 0.1)
	elif not n and _da: _weg()
	if not _da: return
	_t += dt; var z := p.global_position + Vector3.UP * 0.15; var d := z - global_position; var k := minf(1.0, _m.scale.x + dt * 2.4); _m.scale = Vector3.ONE * k
	if k < 0.98: return                                                         # erst ganz da sein, dann losfliegen
	var v := d.normalized() * tempo; v += Vector3(sin(_t * 2.1), sin(_t * 3.0) * 0.4, cos(_t * 1.7)) * 1.1; global_position += v * dt; _m.rotation.y = lerp_angle(_m.rotation.y, atan2(d.x, d.z), 1.0 - exp(-dt * 6.0))
	if Vector2(d.x, d.z).length() < 0.75 and absf(d.y) < 0.95: p.hurt(global_position); _weg(); _pause = 2.0
func _weg() -> void:
	_da = false; _a.play("weg", 0.05); Fx.burst("dust", global_position + Vector3.UP * 0.7, 0.8); var t := create_tween(); t.tween_property(_m, "scale", Vector3.ONE * 0.05, 0.25); t.tween_callback(func() -> void: if not _da: _m.visible = false; global_position = _o)
func hit(kind: String, _by: Node3D) -> void: if _da and kind in ["funke", "kugel", "hand"]: Sfx.at("albtraum", global_position, -6, 0.1, 1.5); _weg(); _pause = 3.0
