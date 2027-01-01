class_name Holzbahn
extends Node3D
## Holzeisenbahn im Kreis. Man kann mitfahren.
const R := 6.0
@export var tempo := 2.6
var _w: Array[AnimatableBody3D] = []
var _s := 0.0
var _t := 0.0
func _ready() -> void:
	for i in 12: var g := Ent.glb("schiene"); g.rotation.y = i * PI / 6.0; g.position = Vector3(sin(i * PI / 6.0), 0, cos(i * PI / 6.0)) * R; add_child(g)
	for i in 3:
		var b := AnimatableBody3D.new(); b.sync_to_physics = true; b.collision_layer = 1; b.add_to_group("glatt"); add_child(b); var m := Ent.glb(["holzlok", "holzwagen0", "holzwagen1"][i]); m.rotation.y = -PI / 2; b.add_child(m); _w.append(b)
		if i == 0: Ent.box(b, Vector3(1.5, 2.3, 1.5), Vector3(0, 1.45, -1.05)); Ent.box(b, Vector3(1.3, 1.5, 1.9), Vector3(0, 1.1, 0.7))
		else: Ent.box(b, Vector3(1.5, 1.35, 2.8), Vector3(0, 0.85 if i == 2 else 1.0, 0))
	_setz()
func _setz() -> void: for i in 3: var a: float = _s / R - [0.0, 3.55, 6.75][i] / R; _w[i].transform = Transform3D(Basis(Vector3.UP, a + PI / 2), Vector3(sin(a), 0.20 / R, cos(a)) * R)
func _physics_process(dt: float) -> void:
	if Game.player == null or global_position.distance_to(Game.player.global_position) > 75.0: return
	_s += tempo * dt; _setz(); _t -= dt; if _t < 0.0: _t = 11.0; Sfx.at("pfeif", _w[0].global_position, -16, 0.0, 0.8)
