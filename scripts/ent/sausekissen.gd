class_name Sausekissen
extends AnimatableBody3D
## Kissen an Gardinenringen, saust an der Stange hin und her. Nur angehalten kann man drauf stehen, sonst schuettelt es einen ab.
const TIEF := 5.4
@export var fahrt := Vector3(0, 0, 26.0)
@export var dauer := 2.1                 ## eine Strecke
var sb: Standbild
var t := 0.0
var _o := Vector3.ZERO
var _m: Node3D
var _nick := 0.0
var _nv := 0.0
var _v := 0.0
func _ready() -> void:
	_o = position; sync_to_physics = true; collision_layer = 1; add_to_group("glatt"); add_to_group("fluechtig"); _m = Ent.glb("sausekissen"); add_child(_m)
	var c := CollisionShape3D.new(); var f := ConvexPolygonShape3D.new(); var p := PackedVector3Array()
	for q: Array in [[1.05, -TIEF + 0.12], [1.55, -TIEF - 0.12], [1.66, -TIEF - 0.36], [1.5, -TIEF - 0.66]]: for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: p.append(Vector3(s.x * q[0], q[1], s.y * q[0]))
	f.points = p; c.shape = f; add_child(c); sb = Standbild.an(self, Vector3(0, -TIEF, 0), 1.9); sb.weit = 27.0
func ort(zeit: float) -> Vector3: var k := pingpong(zeit / dauer, 1.0); return _o + fahrt * (k * k * (3.0 - 2.0 * k))
func _physics_process(dt: float) -> void:
	var d := sb.dt(dt); var vor := t; t += d; var a := position; position = ort(t); var v := (position - a).dot(fahrt.normalized()) / maxf(dt, 0.001)
	if int(vor / dauer) != int(t / dauer): Sfx.at("gardine", global_position, -1, 0.05)
	_nv += ((v - _v) * 0.10 - _nick * 46.0 * dt - _nv * 3.2 * dt); _v = v; _nick = clampf(_nick + _nv * dt, -0.42, 0.42)
	var x := Vector3.UP.cross(fahrt.normalized()); _m.basis = Basis(x, _nick * (0.25 if sb.steht else 1.0))
	var p := Game.player; if p == null or sb.steht or p._dead or Game.state != Game.State.PLAY: return
	var r := p.global_position - global_position; if p.is_on_floor() and absf(r.x) < 1.9 and absf(r.z) < 1.9 and absf(r.y + TIEF) < 0.5: p.velocity = Vector3.UP * 7.0 - fahrt.normalized() * signf(v) * 7.5; p._lock_air = 0.35; Sfx.at("kissen", p.global_position, 0, 0.05); Fx.burst("daunen", p.global_position, 0.8); Game.buzz(50, 0.6)
