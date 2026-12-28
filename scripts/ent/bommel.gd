class_name Bommel
extends CharacterBody3D
## Zwischenboss: das groesste vergessene Stofftier, gekroent mit einem Kronkorken.

signal beaten
enum B { SLEEP, WAKE, CROUCH, AIR, LAND, DIZZY, HURT, DEAD }
const SC := 3.3
const ARENA := 10.0
var st := B.SLEEP
var hp := 3
var home := Vector3.ZERO
var _t := 0.0
var _jumps := 0
var _yaw := 0.0
var _m: Node3D
var _a: AnimationPlayer
var _cur := ""
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _waves: Array = []

func _ready() -> void:
	collision_layer = 4 | 1; collision_mask = 1; home = global_position; _m = Ent.glb("grummel"); _m.scale = Vector3.ONE * SC; add_child(_m); _a = _m.find_child("AnimationPlayer", true, false)
	var sk := _m.find_child("Skeleton3D", true, false) as Skeleton3D; var at := BoneAttachment3D.new(); at.bone_name = "body"; sk.add_child(at); var k := Ent.glb("crown"); k.position = Vector3(0.05, 0.80, 0.0); k.rotation = Vector3(0.08, 0, 0.24); k.scale = Vector3.ONE * 0.72; at.add_child(k)
	var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 1.35; s.height = 2.3; c.shape = s; c.position.y = 1.15; add_child(c); add_to_group("hittable"); set_meta("pound_r", 3.6); set_meta("dash_r", 0.0); _play("idle", 0.6)

func _play(n: String, sp := 1.0) -> void: if _cur != n: _cur = n; _a.play(n, 0.12, sp)
func _speed() -> float: return 1.0 + 0.18 * (3 - hp)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	_t += dt; var to := p.global_position - global_position; var flat := Vector2(to.x, to.z).length(); var play := Game.state == Game.State.PLAY and not p._dead
	if Game.state == Game.State.CUTSCENE: _t = 0.0; if st == B.WAKE: _face(to, dt)
	if Game.state == Game.State.CUTSCENE and st != B.DEAD: return
	match st:
		B.SLEEP:
			if play and flat < 8.5 and absf(to.y) < 3.0 and p.is_on_floor(): _meet()
		B.WAKE: _face(to, dt); if _t > 1.3: _go_crouch()
		B.CROUCH: _face(to, dt * 1.5); if _t > 0.62 / _speed(): _leap(p)
		B.AIR:
			var k := minf(_t / (0.95 / _speed()), 1.0); global_position = _from.lerp(_to, k) + Vector3.UP * 5.2 * 4.0 * k * (1.0 - k)
			if k >= 1.0: _slam()
		B.LAND: if _t > 0.55 / _speed(): _go_dizzy() if _jumps >= 3 else _go_crouch()
		B.DIZZY: _play("dizzy"); if _t > 4.2: _jumps = 0; _go_crouch()
		B.HURT: if _t > 1.0: _jumps = 0; _go_crouch()
		B.DEAD: return
	for w: Dictionary in _waves.duplicate():
		w.r += dt * 9.0 * _speed(); if w.r > 12.0: _waves.erase(w); continue
		var pd := Vector2(p.global_position.x - w.p.x, p.global_position.z - w.p.z).length()
		if play and absf(pd - w.r) < 0.55 and p.global_position.y - w.p.y < 0.55: p.hurt(w.p)
	if st in [B.SLEEP, B.DEAD] or not play: return
	var dy := p.global_position.y - global_position.y
	if flat < 2.0 and dy > 2.1 and dy < 3.5 and p.velocity.y < 1.0 and st != B.AIR:
		if st == B.DIZZY: _ouch(p)
		elif p.st != Nilo.S.NORMAL or p.velocity.y < 0.5: p.bounce(2.2, "bounce", "jump2")
	elif flat < 1.95 and dy < 2.0 and st in [B.AIR, B.CROUCH, B.LAND]: p.hurt(global_position, 10.0)
	if flat > 26.0 or p.global_position.y < home.y - 8: _reset()

var _seen := false
func wake() -> void: st = B.WAKE; _t = 0; _play("alert", 0.7)
func _meet() -> void:
	Game.cam.boss_focus = self; Game.hud.boss(true, hp)
	if _seen or Game.level.fast: wake(); Sfx.play("roar"); Game.cam.shake(0.7); Game.buzz(200, 0.8); Sfx.music("boss", 0.4)
	else: _seen = true; Game.level.story.boss_intro(self)
func _go_crouch() -> void: st = B.CROUCH; _t = 0; _play("crouch", _speed())
func _go_dizzy() -> void: st = B.DIZZY; _t = 0; _play("dizzy"); Sfx.at("alert", global_position, 0, 0, 0.5)
func _leap(p: Nilo) -> void:
	st = B.AIR; _t = 0; _jumps += 1; _from = global_position; _to = p.global_position; _to.y = home.y; var o := _to - home; o.y = 0; _to = home + o.limit_length(ARENA); var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(_to + Vector3.UP * 4, _to + Vector3.DOWN * 4, 1, [get_rid()])); if h: _to.y = h.position.y
	collision_layer = 0                                            # im Flug nicht fest: sonst drueckt er Nilo durch den Boden
	_play("air"); Sfx.at("spring", global_position, 0, 0.05, 0.55)
func _slam() -> void:
	st = B.LAND; _t = 0; _cur = ""; _play("squash", 1.4); global_position = _to; _push_out(); collision_layer = 4 | 1; Sfx.play("slam", -2); Game.cam.shake(0.65); Game.buzz(90, 1.0); Fx.burst("land", global_position, 3.0); Fx.ring(global_position, 12.0, 12.0 / (9.0 * _speed()), Color(1.0, 0.55, 0.25, 1.0)); Fx.ring(global_position, 11.0, 12.0 / (9.0 * _speed()), Color(1.0, 0.85, 0.5, 0.7)); _waves.append({"p": global_position, "r": 1.4})
## Steht Nilo unter der Landestelle, wird er seitlich herausgeschoben, nie nach unten.
func _push_out() -> void:
	var p := Game.player; var d := p.global_position - global_position; if absf(d.y) > 2.6: return
	d.y = 0; var l := d.length(); if l > 1.85: return
	p.global_position += (d / l if l > 0.05 else p.facing()) * (1.85 - l); p.global_position.y = maxf(p.global_position.y, global_position.y + 0.05)
func hit(kind: String, by: Node3D) -> void:
	if st == B.DIZZY and kind == "pound": _ouch(by)
	elif kind == "funke" and st != B.DEAD: Sfx.at("stomp", global_position, -8, 0.1, 0.8)
func _ouch(p: Nilo) -> void:
	if st != B.DIZZY: return
	hp -= 1; st = B.HURT; _t = 0; _cur = ""; _play("squash"); p.bounce(4.2, "stomp", "jump3"); Fx.burst("stuff", global_position + Vector3.UP * 2.8, 2.0); Fx.hitstop(0.12); Game.cam.shake(0.8); Game.buzz(120, 1.0); Sfx.play("roar", -2, 0.05, 1.25); Game.hud.boss(true, hp); if hp <= 0: _die()
func _die() -> void:
	st = B.DEAD; _waves.clear(); remove_from_group("hittable"); collision_layer = 0; Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music("", 0.6)
	for i in 5: await get_tree().create_timer(0.28).timeout; Fx.burst("stuff", global_position + Vector3(randf_range(-1, 1), randf_range(0.6, 2.4), randf_range(-1, 1)), 1.6); Sfx.play("stomp", -6, 0.1, 0.8 + i * 0.1); var t := create_tween(); t.tween_property(_m, "scale", Vector3.ONE * SC * (0.85 - i * 0.15), 0.2).set_trans(Tween.TRANS_BACK)
	Sfx.play("pound_hit"); Coin.spill(get_parent(), global_position + Vector3.UP, 12, home.y); beaten.emit(); queue_free()
func _reset() -> void: st = B.SLEEP; collision_layer = 4 | 1; hp = 3; _jumps = 0; _waves.clear(); global_position = home; _cur = ""; _play("idle", 0.6); Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music("world")
func _face(d: Vector3, dt: float) -> void: _yaw = lerp_angle(_yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 5.0)); _m.rotation.y = _yaw
