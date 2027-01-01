class_name Wassertier
extends CharacterBody3D
## Unterbau fuer alles, was frei im Wasser schwimmt und Nilo in die Quere kommt
@export var gruppe := ""
@export var weit := 5.0               ## so weit streift es um sein Zuhause
var heim := Vector3.ZERO
var m: Node3D
var stop: Standbild
var tot := false
var t := 0.0
var wend := 6.0
var yaw := 0.0
var nick := 0.0
var r := 0.6
var rest_fx := "stuff"
var _ziel := Vector3.ZERO
var _zt := 0.0
func bau(model: String, radius: float) -> void:
	r = radius; collision_layer = 4; collision_mask = 1; motion_mode = CharacterBody3D.MOTION_MODE_FLOATING; heim = global_position; _ziel = heim; yaw = rotation.y; rotation = Vector3.ZERO; t = fmod(absf(heim.x * 1.7 + heim.z), 5.0)
	m = Ent.glb(model); add_child(m); m.rotation.y = yaw; Ent.sphere(self, r * 0.9); add_to_group("hittable"); stop = Standbild.an(self, Vector3.ZERO, r, func() -> bool: return tot)
	if gruppe != "": add_to_group("g_" + gruppe); if Game.geloest(gruppe): Ent.weg(self)
func teil(n: String) -> Node3D: return m.find_child(n, true, false) as Node3D
func mitte() -> Vector3: return global_position
func nah() -> bool: return Game.player != null and Game.player.global_position.distance_to(global_position) < 60.0
## Zu Nilos Koerpermitte; INF, wenn er gerade tabu ist
func zu_nilo() -> Vector3:
	var p := Game.player; if p == null or p._dead or Game.state != Game.State.PLAY or p.schutz != Vector3.INF: return Vector3.INF
	return p.schwimm.mitte() - global_position
func frei_zu(o: Vector3) -> bool: return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position, o, 1)).is_empty()
func streife(dt: float, tempo: float) -> void:
	_zt -= dt
	if _zt <= 0.0 or global_position.distance_to(_ziel) < 0.5:
		_zt = randf_range(2.0, 4.5); var a := randf() * TAU; _ziel = heim + Vector3(cos(a) * weit, randf_range(-0.35, 0.35) * weit, sin(a) * weit) * randf_range(0.3, 1.0)
	fahre((_ziel - global_position).normalized() * tempo, dt, 1.6)
func fahre(v: Vector3, dt: float, zaeh := 4.0) -> void:
	velocity = velocity.lerp(v, 1.0 - exp(-dt * zaeh)); move_and_slide(); if is_on_wall() and _zt > 0.5: _zt = 0.5
	if global_position.y > 39.2 - r and velocity.y > 0.0: global_position.y = 39.2 - r; velocity.y = 0.0
func schau(d: Vector3, dt: float, schnell := 5.0) -> void:
	if d.length() < 0.05: return
	var h := Vector2(d.x, d.z).length(); if h > 0.05: yaw = lerp_angle(yaw, atan2(d.x, d.z), 1.0 - exp(-dt * schnell))
	nick = lerpf(nick, -atan2(d.y, maxf(h, 0.05)), 1.0 - exp(-dt * schnell)); m.rotation = Vector3(nick, yaw, 0)
func beruehrt(abstand: float) -> bool: var d := zu_nilo(); return d != Vector3.INF and d.length() < abstand + 0.38
func stirb(ton := "gummi") -> void:
	if tot: return
	tot = true; stop.frei(); remove_from_group("hittable"); collision_layer = 0; Sfx.at(ton, global_position, 0, 0.05); Game.cam.shake(0.18); Game.buzz(30, 0.7); Fx.hitstop(0.04); _ende()
func _ende() -> void:
	var w := create_tween(); w.tween_property(m, "scale", Vector3(1.3, 0.6, 1.3), 0.08); w.tween_property(m, "scale", Vector3.ONE * 0.05, 0.20); await w.finished
	if gruppe != "": Game.level.zaehl(gruppe)
	Fx.burst(rest_fx, global_position, 1.1); Fx.burst("blubber", global_position, 2.0); Coin.spill(get_parent(), global_position, 3, global_position.y - 1.0); queue_free()
