class_name Grossbeisser
extends CharacterBody3D
## Boss auf der Torte. Rennt klappernd auf Nilo zu und verbeisst sich in den Erdbeeren am Rand: dann ist oben alles offen.

signal beaten
enum B { SLEEP, WAKE, AIM, RUN, SKID, STUCK, HURT, DEAD }
const SC := 2.9
const RAND := 8.3
var st := B.SLEEP
var hp := 3
var home := Vector3.ZERO
var freund := false
var _t := 0.0
var _n := 0
var _yaw := 0.0
var _m: Node3D
var _a: AnimationPlayer
var _cur := ""
var _d := Vector3.FORWARD
var _seen := false
var _klapp := 0.0

func _ready() -> void:
	collision_layer = 4 | 1; collision_mask = 1; home = global_position; _m = Ent.glb("beisser"); _m.scale = Vector3.ONE * SC; add_child(_m); _a = _m.find_child("AnimationPlayer", true, false)
	var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 1.45; s.height = 2.4; c.shape = s; c.position.y = 1.2; add_child(c); set_meta("pound_r", 3.2); set_meta("dash_r", 0.0); _play("idle", 0.7)
	if Game.has_light(Game.world, "torte2"): zahm()
	else: add_to_group("hittable")
func zahm() -> void: freund = true; st = B.DEAD; remove_from_group("hittable"); _cur = ""; _play("happy", 0.8)
func _play(n: String, sp := 1.0) -> void: if _cur != n: _cur = n; _a.play(n, 0.12, sp)
func _tempo() -> float: return 1.0 + 0.20 * (3 - hp)
func _laeufe() -> int: return 4 - hp                              ## so oft bremst er noch, bevor er sich verbeisst
func _face(d: Vector3, dt: float) -> void: _yaw = lerp_angle(_yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 7.0)); _m.rotation.y = _yaw
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	_t += dt; var to := p.global_position - global_position; var flat := Vector2(to.x, to.z).length(); var play := Game.state == Game.State.PLAY and not p._dead
	if st == B.DEAD: if freund: _face(to if flat < 9.0 else Vector3.BACK, dt); return
	if Game.state == Game.State.CUTSCENE: _t = 0.0; return
	match st:
		B.SLEEP: if play and flat < 7.5 and absf(to.y) < 2.0 and p.is_on_floor(): _meet()
		B.WAKE: _face(to, dt); if _t > 0.8: _ziel()
		B.AIM:
			_face(to, dt * 1.6); _m.position.x = sin(_t * 55.0) * 0.04 if _t > 0.35 else 0.0
			if _t > 0.95 / _tempo(): st = B.RUN; _t = 0.0; _m.position.x = 0.0; _d = Vector3(sin(_yaw), 0, cos(_yaw)); _play("chase", 1.3 * _tempo()); Sfx.at("roar", global_position, -6, 0.05, 1.5)
		B.RUN:
			_klapp += dt; if fmod(_klapp, 0.14) < dt: Sfx.at("klapper", global_position, -1, 0.08, 0.7)
			var o := global_position - home + _d * 11.5 * _tempo() * dt; o.y = 0.0
			if fmod(_klapp, 0.12) < dt: Fx.burst("dust", global_position - _d, 1.6); Game.cam.shake(0.08)
			if o.length() >= RAND and o.dot(_d) > 0.0: o = o.limit_length(RAND); _rand()
			global_position = home + o
		B.SKID: if _t > 0.5 / _tempo(): _ziel()
		B.STUCK: _play("stuck"); if _t > 4.4: _n = 0; Sfx.at("stomp", global_position, -3); Fx.burst("land", global_position, 1.5); _ziel()
		B.HURT: if _t > 1.1: _n = 0; _ziel()
	if not play or st == B.SLEEP: return
	var dy := p.global_position.y - global_position.y
	if flat < 2.0 and dy > 2.2 and dy < 3.7 and p.velocity.y < 1.0:
		if st == B.STUCK: _ouch(p)
		elif p.velocity.y < 0.5: p.bounce(2.4, "bounce", "jump2")
	elif flat < (2.15 if st == B.RUN else 1.9) and dy < 2.0 and st in [B.RUN, B.AIM, B.SKID]: p.hurt(global_position, 11.0)
	if flat > 22.0 or p.global_position.y < home.y - 5.0: _reset()
func wake() -> void: st = B.WAKE; _t = 0.0; _play("alert", 0.7)
func _meet() -> void:
	Game.cam.boss_focus = self; Game.hud.boss(true, hp, "DER BEISSER")
	if _seen or Game.level.fast: wake(); Sfx.play("roar", 0.0, 0.05, 1.3); Sfx.music("boss", 0.4)
	else: _seen = true; Game.level.story.boss_intro(self)
func _ziel() -> void: st = B.AIM; _t = 0.0; _play("crouch", _tempo())
## Am Rand: erst bremst er noch, dann erwischt er die Erdbeere
func _rand() -> void:
	_n += 1; _t = 0.0; Game.cam.shake(0.5); Game.buzz(70, 0.8)
	if _n < _laeufe(): st = B.SKID; _play("alert"); Sfx.at("whoosh", global_position, -2, 0.05, 0.6); Fx.burst("dust", global_position + _d, 2.2)
	else: st = B.STUCK; _play("stuck"); Sfx.play("klapper", 2, 0.0, 0.5); Sfx.play("stomp"); Fx.burst("erdbeer", global_position + _d * 2.0 + Vector3.UP * 1.2, 2.0)
func hit(kind: String, by: Node3D) -> void:
	if st == B.STUCK and kind == "pound": _ouch(by)
	elif kind == "funke" and st != B.DEAD: Sfx.at("tick", global_position, -4, 0.1, 0.7); Fx.burst("spark", by.global_position, 0.6)
func _ouch(p: Nilo) -> void:
	if st != B.STUCK: return
	hp -= 1; st = B.HURT; _t = 0.0; _cur = ""; _play("squash"); p.bounce(4.4, "stomp", "jump3"); Fx.burst("kruemel", global_position + Vector3.UP * 2.8, 2.2); Fx.hitstop(0.12); Game.cam.shake(0.8); Game.buzz(120, 1.0); Sfx.play("roar", -3, 0.05, 1.7); Game.hud.boss(true, hp, "DER BEISSER")
	if hp <= 0: _aus()
func _aus() -> void:
	Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music("", 0.6); st = B.DEAD; remove_from_group("hittable"); _play("dizzy"); await get_tree().create_timer(0.8).timeout; Coin.spill(get_parent(), global_position + Vector3.UP * 1.6, 14, home.y); beaten.emit()
func _reset() -> void: st = B.SLEEP; hp = 3; _n = 0; global_position = home; _cur = ""; _play("idle", 0.7); Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music(Game.level.lied)
