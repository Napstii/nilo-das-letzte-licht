class_name Wischer
extends Grummel
## Durchgedrehte Antivirus-Einheit: nimmt Anlauf und rast geradeaus. Ein Sprung auf den Kopf startet sie neu, danach ist sie wieder nett.
var _dir := Vector3.FORWARD
var heil := false
func _init() -> void: model = "wischer"; tempo = 3.0; sieht = 11.0; roam = 4.0; benommen = 1.6
func _ready() -> void: super(); set_meta("pound_r", 1.2)
func _laengst() -> void: st = G.DEAD; heil = true; remove_from_group("hittable"); collision_layer = 1; collision_mask = 0; _tausch(0.0); _a.play("idle")
func _tausch(yaw: float) -> void: var h := Ent.glb("volk9"); h.rotation.y = yaw; add_child(h); _m.queue_free(); _m = h; _a = h.find_child("AnimationPlayer", true, false)
func _will(d: float, to: Vector3) -> bool: return d < 8.5 and absf(to.y) < 2.2 and _t > 0.35
func _los(to: Vector3) -> void: _cur = ""; _play("anlauf"); _dir = Vector3(to.x, 0, to.z).normalized(); Sfx.at("servo", global_position, -2, 0.05, 1.2)
func _angriff(dt: float, to: Vector3, _d: float) -> Vector3:
	if _t < 0.55: _dir = _dir.slerp(Vector3(to.x, 0, to.z).normalized(), minf(1.0, dt * 5.0)); _face(_dir, dt * 2.0); return Vector3.ZERO
	if _t < 1.35:
		_play("chase", 1.6); zaeh = 14.0; if fmod(_t, 0.1) < dt: Fx.burst("dust", global_position, 0.7)
		if is_on_wall() and _t > 0.7: st = G.DIZZY; _t = 0.0; Sfx.at("slam", global_position, -5); Game.cam.shake(0.15)
		return _dir * 13.0
	_play("idle"); zaeh = 5.0; if _t > 2.3: st = G.CHASE; _t = 0.0; zaeh = 8.0
	return Vector3.ZERO
func _die() -> void:
	if st == G.DEAD: return
	stop.frei(); st = G.DEAD; heil = true; remove_from_group("hittable"); collision_layer = 1; collision_mask = 0; _cur = ""; _play("neustart"); Sfx.at("stomp", global_position); Sfx.at("n0l1_an", global_position, -2, 0.0, 1.1); Game.cam.shake(0.22); Fx.burst("funken", global_position + Vector3.UP * 1.8, 1.4); Fx.hitstop(0.045); await get_tree().create_timer(0.6, false).timeout
	if gruppe != "": Game.level.zaehl(gruppe)
	Coin.spill(get_parent(), global_position + Vector3.UP * 1.2, 4, global_position.y); _tausch(_m.rotation.y); _a.play("wave"); Fx.burst("glow", global_position + Vector3.UP, 1.2); Game.level.merk_text("wischer"); await get_tree().create_timer(2.6, false).timeout; if is_instance_valid(_a): _a.play("idle", 0.3)
