class_name Laserauge
extends Node3D
## Schwebendes Auge mit Suchstrahl. Sieht es Nilo, laedt es kurz und schiesst dorthin, wo er gerade steht.
@export var weit := 13.0
@export var bogen := 1.1
@export var gruppe := ""
var sb: Standbild
var _m: Node3D
var _a: AnimationPlayer
var _s: Strahl
var _sch: Strahl
var _t := 0.0
var _heim := 0.0
var _laden := -1.0
var _ziel := Vector3.ZERO
var _tot := false
func _ready() -> void: _m = Ent.glb("laserauge"); add_child(_m); _a = _m.find_child("AnimationPlayer", true, false); _a.play("idle"); add_to_group("hittable"); set_meta("dash_r", 0.0); set_meta("pound_r", 0.9); _heim = rotation.y; rotation.y = 0; _s = Strahl.neu(Vector3.ZERO, Vector3.DOWN, 0.02); add_child(_s); _sch = Strahl.neu(Vector3.ZERO, Vector3.DOWN, 0.09); add_child(_sch); _sch.visible = false; sb = Standbild.an(self, Vector3.ZERO, 0.6, func() -> bool: return _tot); sb.los.connect(func() -> void: _a.speed_scale = 0.0); sb.weiter.connect(func() -> void: _a.speed_scale = 1.0); if gruppe != "": add_to_group("g_" + gruppe)
func mitte() -> Vector3: return global_position
func radius() -> float: return 0.5
func hit(_kind: String, _by: Node3D) -> void:
	if _tot: return
	_tot = true; remove_from_group("hittable"); _s.visible = false; _sch.visible = false; _a.play("squash"); Sfx.at("kurzschluss", global_position, 0); Fx.burst("funken", global_position, 1.6); Coin.spill(get_parent(), global_position, 3); if gruppe != "": Game.level.zaehl(gruppe)
	await get_tree().create_timer(0.4, false).timeout; Fx.burst("pixel", global_position, 1.2); queue_free()
func _physics_process(dt: float) -> void:
	if _tot: return
	var p := Game.player; if p == null or p.global_position.distance_to(global_position) > 40.0: return
	dt = sb.dt(dt); _t += dt; if dt <= 0.0: return
	position.y += cos(_t * 1.6) * 0.10 * dt; var o := global_position; var brust := p.global_position + Vector3.UP * 0.6; var d := brust - o; var sieht := d.length() < weit and Game.state == Game.State.PLAY and not p._dead and get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, brust, 1)).is_empty()
	if _laden >= 0.0 and d.length() > weit * 1.7: _laden = -1.0; _sch.visible = false; _a.play("idle")      # weg, etwa an einer Laterne wieder eingestiegen
	var y := _heim + sin(_t * 0.7) * bogen; var f := Vector3(sin(y), -0.55, cos(y)).normalized()
	if sieht and absf(wrapf(atan2(d.x, d.z) - _m.rotation.y, -PI, PI)) < 1.0 or _laden >= 0.0: f = d.normalized(); if _laden < 0.0: _laden = 0.0; _a.play("alarm"); Sfx.at("alert", o, -3, 0.0, 1.4)
	var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + f * weit * 1.3, 1)); var e: Vector3 = h.position if h else o + f * weit * 1.3; _m.rotation.y = lerp_angle(_m.rotation.y, atan2(f.x, f.z), 1.0 - exp(-dt * 7.0))
	if _laden < 0.0: _s.visible = true; _s.lege(to_local(o + f * 0.45), to_local(e)); return
	_laden += dt; if _laden < 0.75: _ziel = _ziel.lerp(brust, 1.0 if _laden <= dt else minf(1.0, dt * 6.0)); _s.lege(to_local(o + (_ziel - o).normalized() * 0.45), to_local(o + (_ziel - o) * 1.4)); _s.visible = fmod(_laden, 0.12) < 0.08; return
	if not _sch.visible and _laden < 1.05: _s.visible = false; _sch.visible = true; _sch.lege(to_local(o + (_ziel - o).normalized() * 0.45), to_local(o + (_ziel - o) * 1.6)); Sfx.at("laser", o, 0, 0.05); Fx.burst("funken", _ziel, 0.8)
	if _sch.visible and _sch.trifft(p) and p.inv <= 0.0: p.hurt(o, 6.0)
	if _laden > 1.05: _sch.visible = false
	if _laden > 2.0: _laden = -1.0; _a.play("idle")
