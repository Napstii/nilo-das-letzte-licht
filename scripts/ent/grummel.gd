class_name Grummel
extends CharacterBody3D
## Liegengebliebenes Stofftier. Latscht herum, regt sich auf, laesst sich platthuepfen.

enum G { WALK, ALERT, CHASE, DIZZY, DEAD, ANGRIFF }
@export var roam := 4.5
@export var model := "grummel"
@export var gruppe := ""
var tempo := 4.3
var sieht := 7.0
var rest_fx := "stuff"
var zaeh := 8.0          ## wie schnell er sein Tempo annimmt
var benommen := 2.8
var home := Vector3.ZERO
var st := G.WALK
var rest := 0.0          ## kurz desinteressiert, z. B. nach einer Zwischensequenz
var _t := 0.0
var _goal := Vector3.ZERO
var _yaw := 0.0
var _m: Node3D
var _a: AnimationPlayer
var _cur := ""
var stop: Standbild       ## der Zeitlupen-Knopf haelt ihn an

func _ready() -> void:
	collision_layer = 4; collision_mask = 1; floor_snap_length = 0.3; home = global_position; _goal = home; _yaw = randf() * TAU; _m = Ent.glb(model); add_child(_m); _a = _m.find_child("AnimationPlayer", true, false)
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 0.42; s.height = 0.95; c.shape = s; c.position.y = 0.48; add_child(c); add_to_group("hittable"); set_meta("pound_r", 0.8); _play("idle"); _t = randf() * 2.0
	if gruppe != "": add_to_group("g_" + gruppe); if Game.geloest(gruppe): _laengst()
	stop = Standbild.an(self, Vector3.UP * 0.6, 0.6, func() -> bool: return st == G.DEAD); stop.weit = 16.0; stop.los.connect(func() -> void: _a.speed_scale = 0.0); stop.weiter.connect(func() -> void: _a.speed_scale = 1.0)

func calm() -> void:
	if st == G.DEAD: return
	st = G.WALK; _t = 0.0; rest = 3.0; _goal = home; if home.distance_to(Game.player.global_position) > 2.5: global_position = home; reset_physics_interpolation()
func _play(n: String, sp := 1.0) -> void: if _cur != n: _cur = n; _a.play(n, 0.12, sp)
func _physics_process(dt: float) -> void:
	var p := Game.player
	if p == null or st == G.DEAD: return
	var to := p.global_position - global_position; var d := to.length()
	if stop.steht:                                                      # steht wie eine Statue: draufspringen geht, wehtun kann er nicht
		if Game.state == Game.State.PLAY and not p._dead and Vector2(to.x, to.z).length() < 0.95 and to.y > 0.45 and to.y < 1.25 and p.velocity.y < 0.5 and not p.is_on_floor(): stop.frei(); _tritt(p)
		return
	_t += dt; rest -= dt
	if d > 55.0: return
	var v := Vector3.ZERO; var active := Game.state == Game.State.PLAY and p.schutz == Vector3.INF      # wer eben erst an einer Laterne ankommt, wird noch in Ruhe gelassen
	match st:
		G.WALK:
			var g := _goal - global_position; g.y = 0
			if g.length() < 0.4 or _t > 5.0:
				_play("idle"); if _t > 1.6 + fmod(home.x * 7.3, 1.5): _t = 0; var a := randf() * TAU; _goal = home + Vector3(cos(a), 0, sin(a)) * randf_range(1.5, roam)
			else: v = g.normalized() * 1.3; _play("walk", 0.9)
			if active and rest <= 0.0 and d < sieht and absf(to.y) < 2.5: st = G.ALERT; _t = 0; _play("alert"); Sfx.at("alert", global_position)
		G.ALERT: _face(to, dt * 3.0); if _t > 0.5: st = G.CHASE; _t = 0
		G.CHASE:
			_play("chase"); to.y = 0; v = to.normalized() * _lauf(dt)
			if active and _will(d, to): st = G.ANGRIFF; _t = 0; _los(to)
			elif not active or d > 11.0 or global_position.distance_to(home) > roam + 7.0: st = G.WALK; _t = 0; _goal = home
		G.ANGRIFF: v = _angriff(dt, to, d); if not active: st = G.WALK; _t = 0
		G.DIZZY: _play("dizzy"); if _t > benommen: st = G.CHASE; _t = 0
	if v != Vector3.ZERO:
		var f := global_position + v.normalized() * 0.7        # nicht ueber Kanten laufen
		if get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(f + Vector3.UP * 0.6, f + Vector3.DOWN * 1.2, 1)).is_empty(): v = Vector3.ZERO; if st == G.WALK: _goal = home
		_face(v, dt)
	velocity.x = lerpf(velocity.x, v.x, minf(1.0, dt * zaeh)); velocity.z = lerpf(velocity.z, v.z, minf(1.0, dt * zaeh)); velocity.y = velocity.y - 40.0 * dt if not is_on_floor() else -1.0
	move_and_slide(); if global_position.y < -2 and not _zaehlt(): queue_free()
	if _zaehlt(): var b := float(Game.level.tief(global_position)) + 0.2; if global_position.y < b and home.y > b or global_position.y < home.y - 30.0: _zurueck()      # im Turmkampf gilt eine andere Tiefe, die ihn nichts angeht
	if not active or p._dead: return
	if p.st == Nilo.S.SWIM:                                             # unter Wasser springt ihm niemand auf den Kopf, da hilft nur Drehung oder Schwimmstoss
		if st != G.DIZZY and p.schwimm.mitte().distance_to(global_position + Vector3.UP * 0.55) < 0.98: _beruehrt(p)
		return
	var flat := Vector2(to.x, to.z).length(); var dy := p.global_position.y - global_position.y
	if flat < 0.95 and dy > 0.45 and dy < 1.25 and p.velocity.y < 0.5 and not p.is_on_floor():
		_tritt(p)
	elif flat < 0.74 and dy > -0.9 and dy < 0.7 and st != G.DIZZY: _beruehrt(p)

## Haengt eine Aufgabe an ihm? Dann darf er nie einfach verschwinden, sonst wird sie unloesbar
func _zaehlt() -> bool: return gruppe != ""
func _zurueck() -> void: Fx.burst(rest_fx, global_position + Vector3.UP * 0.6, 1.2); global_position = home + Vector3.UP * 0.2; velocity = Vector3.ZERO; st = G.WALK; _t = 0.0; rest = 1.5; _goal = home; reset_physics_interpolation(); Fx.burst(rest_fx, home + Vector3.UP * 0.6, 1.2)
## Seine Aufgabe ist schon geschafft, wenn die Welt geladen wird
func _laengst() -> void: Ent.weg(self)
func _lauf(_dt: float) -> float: return tempo
## Fuer die Unterarten: eigener Angriff, eigene Reaktion auf einen Tritt oder eine Beruehrung
func _will(_d: float, _to: Vector3) -> bool: return false
func _los(_to: Vector3) -> void: pass
func _angriff(_dt: float, _to: Vector3, _d: float) -> Vector3: st = G.CHASE; return Vector3.ZERO
func _tritt(p: Nilo) -> void:
	if p.st != Nilo.S.POUND: p.bounce(2.6 if not Input.is_action_pressed("jump") else 3.6, "stomp", "jump2")
	_die()
func _beruehrt(p: Nilo) -> void: p.hurt(global_position)
func _face(d: Vector3, dt: float) -> void: _yaw = lerp_angle(_yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 8.0)); _m.rotation.y = _yaw
func hit(kind: String, by: Node3D) -> void:
	if st == G.DEAD: return
	if kind in ["funke", "kugel", "hand"] and st != G.DIZZY: st = G.DIZZY; _t = 0; Sfx.at("stomp", global_position, -6, 0.1, 1.4); var d := (global_position - by.global_position); d.y = 0; velocity = d.normalized() * 6.0 + Vector3.UP * 4.0
	else: _die()

## Stampfer daneben: er purzelt weg und ist kurz benommen, besiegt ist er damit nicht
func schubs(von: Vector3) -> void:
	if st == G.DEAD: return
	st = G.DIZZY; _t = 1.4; _play("dizzy"); var d := global_position - von; d.y = 0; velocity = d.normalized() * 7.0 + Vector3.UP * 5.0; Sfx.at("bounce", global_position, -6, 0.1, 1.2); Fx.burst("dust", global_position)
func _die() -> void:
	if st == G.DEAD: return
	stop.frei(); st = G.DEAD; remove_from_group("hittable"); collision_layer = 0; _play("squash"); Sfx.at("stomp", global_position); Game.cam.shake(0.22); Game.buzz(30, 0.7); Fx.burst("dust", global_position); Fx.hitstop(0.045)
	await get_tree().create_timer(0.38).timeout
	if gruppe != "": Game.level.zaehl(gruppe)
	Fx.burst(rest_fx, global_position + Vector3.UP * 0.4); Sfx.at("bounce", global_position, -8, 0.1, 0.7); Coin.spill(get_parent(), global_position + Vector3.UP * 0.4, 3, global_position.y); queue_free()
