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

func _process(dt: float) -> void:
	_t += dt; _life += dt; var p := Game.player
	if p == null: return
	var d := global_position.distance_to(p.global_position + Vector3.UP * 0.6); _m.visible = d < 55.0
	if d > 45.0: return
	_m.rotation.y = _t * 2.6; _m.position.y = sin(_t * 2.0) * 0.07
	if loose and _t < 60.0:
		vel.y = maxf(vel.y - 20.0 * dt, -22.0); _flieg(dt)
	if not _done and (global_position.y > -0.3 or Game.world == "aqua") and (d < 1.9 or _pull > 0.0) and (not loose or _age() > 0.35): _pull += dt * 26.0; global_position = global_position.move_toward(p.global_position + Vector3.UP * 0.6, _pull * dt)

## Lose Knoepfe fallen wirklich: ueber Kanten hinunter, an Waenden prallen sie ab, im Wasser gehen sie unter
const DICK := 0.45
func _flieg(dt: float) -> void:
	var a := global_position; var b := a + vel * dt; var sp := get_world_3d().direct_space_state
	var fl := Vector3(vel.x, 0, vel.z); if fl.length() > 0.3:
		var w := sp.intersect_ray(PhysicsRayQueryParameters3D.create(a, a + fl * dt + fl.normalized() * 0.35, 1)); if w and w.normal.y < 0.6: vel = vel.slide(w.normal) * 0.6 + w.normal * 0.6; b = Vector3(a.x, b.y, a.z)
	if vel.y <= 0.0:
		var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(b + Vector3.UP * 0.5, b + Vector3.DOWN * DICK, 1))
		if h and h.normal.y > 0.35: b.y = h.position.y + DICK; vel = Vector3(vel.x * 0.55, -vel.y * 0.45, vel.z * 0.55) if vel.y < -2.0 else Vector3(vel.x, 0, vel.z).move_toward(Vector3.ZERO, dt * 9.0) + (Vector3(h.normal.x, 0, h.normal.z) * dt * 6.0 if h.normal.y < 0.9 else Vector3.ZERO)
	global_position = b
	if b.y < -0.2 and not _nass: _nass = true; vel *= 0.15; Fx.burst("splash", Vector3(b.x, 0.05, b.z), 0.35); Sfx.at("splash", b, -20, 0.1, 1.9)
	if b.y < -1.6: _done = true; queue_free()
var _nass := false
var _life := 0.0
func _age() -> float: return _life
func _got(b: Node3D) -> void:
	if _done or not b is Nilo or (loose and _age() < 0.25): return
	_done = true; Game.add_button(); Sfx.coin(); Fx.burst("spark", global_position, 0.7); queue_free()

static func spill(parent: Node, pos: Vector3, n: int, _floor_y := 0.0) -> void:
	for i in n:
		var c := Coin.new(); c.loose = true; var a := TAU * i / n + randf(); c.vel = Vector3(cos(a) * 2.2, randf_range(5.5, 7.5), sin(a) * 2.2); parent.add_child(c); c.global_position = pos
