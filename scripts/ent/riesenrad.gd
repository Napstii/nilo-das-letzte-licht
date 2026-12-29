class_name Riesenrad
extends Node3D
## Acht Gondeln, die immer aufrecht haengen. Steht still, bis genug Lampen brennen.
const HOCH := 14.6
const R := 12.0
const HAENGT := 2.55
@export var tempo := 0.17
var laeuft := false
var _w := 0.0
var _a := 0.0
var _kranz: Node3D
var _g: Array[AnimatableBody3D] = []
func _ready() -> void:
	add_child(Ent.glb("radgestell")); _kranz = Ent.glb("radkranz"); _kranz.position.y = HOCH; add_child(_kranz)
	for i in 8:
		var b := AnimatableBody3D.new(); b.sync_to_physics = false; b.collision_layer = 1; b.name = "Gondel%d" % i; b.add_child(Ent.glb("gondel")); Ent.cyl(b, 1.40, 0.34, -0.17); add_child(b); _g.append(b)
		var d := StaticBody3D.new(); d.add_to_group("duenn"); b.add_child(d); Ent.cyl(d, 1.32, 0.45, 2.62)
	_stell()
func gondel(i: int) -> Node3D: return _g[i]
func _stell() -> void:
	_kranz.rotation.z = _a
	for i in 8: var w := _a + TAU * i / 8.0 - PI / 2; _g[i].position = Vector3(cos(w) * R, HOCH + sin(w) * R - HAENGT, 0.0)
func _physics_process(dt: float) -> void:
	_w = move_toward(_w, tempo if laeuft else 0.0, dt * 0.05); if _w > 0.0: _a = fmod(_a + _w * dt, TAU); _stell()
