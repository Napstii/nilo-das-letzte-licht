class_name Coin
extends Area3D
## Mantelknopf. Fliegt bei Naehe zu Nilo.

var loose := false
var vel := Vector3.ZERO
var _m: Node3D
var _t := 0.0
var _done := false
var _pull := 0.0

func _ready() -> void:
	collision_layer = 0; collision_mask = 2; Ent.sphere(self, 0.55); _m = Ent.glb("coin"); add_child(_m); body_entered.connect(_got); _t = position.x * 0.7 + position.z * 0.5
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if not loose: Game.buttons_total += 1
	var n := VisibleOnScreenNotifier3D.new(); add_child(n)

func _process(dt: float) -> void:
	_t += dt; var p := Game.player
	if p == null: return
	var d := global_position.distance_to(p.global_position + Vector3.UP * 0.6)
	if d > 45.0: return
	_m.rotation.y = _t * 2.6; _m.position.y = sin(_t * 2.0) * 0.07
	if loose and _t < 60.0:
		vel.y -= 20.0 * dt; global_position += vel * dt
		if vel.y < 0 and _floor > -50.0 and global_position.y < _floor + 0.45: global_position.y = _floor + 0.45; vel = Vector3(vel.x * 0.5, -vel.y * 0.45, vel.z * 0.5) if vel.y < -2.0 else Vector3.ZERO
	if not _done and (d < 1.9 or _pull > 0.0) and (not loose or _age() > 0.35): _pull += dt * 26.0; global_position = global_position.move_toward(p.global_position + Vector3.UP * 0.6, _pull * dt)

var _born := Time.get_ticks_msec()
var _floor := -100.0
func _age() -> float: return (Time.get_ticks_msec() - _born) / 1000.0
func _got(b: Node3D) -> void:
	if _done or not b is Nilo or (loose and _age() < 0.25): return
	_done = true; Game.add_button(); Sfx.coin(); Fx.burst("spark", global_position, 0.7); queue_free()

static func spill(parent: Node, pos: Vector3, n: int, floor_y: float) -> void:
	for i in n:
		var c := Coin.new(); c.loose = true; var a := TAU * i / n + randf(); c.vel = Vector3(cos(a) * 2.2, randf_range(5.5, 7.5), sin(a) * 2.2); c._floor = floor_y; parent.add_child(c); c.global_position = pos
