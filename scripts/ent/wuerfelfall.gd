class_name Wuerfelfall
extends Node3D
## Fallende Wuerfel in mehreren Spalten. Wer schnell genug springt, kommt gegen den Strom nach oben.
@export var spalten: Array[Vector3] = [Vector3(-2.3, 0, 0), Vector3(2.3, 0, 0)]
@export var hoch := 22.0
@export var tempo := 1.9
@export var abstand := 4.6
var _w: Array[AnimatableBody3D] = []
var _m: Array[MeshInstance3D] = []
var _sb: Array[Standbild] = []
var _vor: Array[float] = []           ## wie weit er durch Anhalten zurueckhaengt
var _t := 0.0
func _ready() -> void:
	for s in spalten.size():
		for i in ceili(hoch / abstand):
			var b := AnimatableBody3D.new(); b.sync_to_physics = true; b.collision_layer = 1; b.add_to_group("glatt"); var n := Ent.glb("glitchwuerfel"); b.add_child(n); Ent.box(b, Vector3(2.6, 1.3, 2.6), Vector3(0, -0.65, 0)); b.position = spalten[s]; add_child(b); _w.append(b); _m.append(n.find_children("*", "MeshInstance3D", true, false)[0]); _vor.append(i * abstand + abstand * float(s) / spalten.size()); var q := Standbild.an(b, Vector3.UP * 0.1, 1.6); _sb.append(q); b.set_meta("spalte", s)
	_physics_process(0.0)
func _physics_process(dt: float) -> void:
	var lang := ceili(hoch / abstand) * abstand
	for i in _w.size(): _vor[i] += _sb[i].dt(dt) * tempo; var f := fmod(_vor[i], lang); var y := hoch - f; var o: Vector3 = spalten[int(_w[i].get_meta("spalte"))]; var alt := _w[i].position.y; _w[i].position = Vector3(o.x, y, o.z); if y > alt + 2.0: _w[i].reset_physics_interpolation()
	for i in _w.size(): var y := _w[i].position.y; var an := y > -0.4 and y < hoch - 0.2; _w[i].collision_layer = 1 if an else 0; _m[i].visible = an; _m[i].set_instance_shader_parameter("unruhe", smoothstep(1.6, 0.0, y))
