class_name MovingPlatform
extends AnimatableBody3D
## Pendelt weich zwischen Start und Start + travel.

@export var travel := Vector3(6, 0, 0)
@export var period := 6.0
@export var phase := 0.0
@export var model := "platform"
@export var masse := Vector3(3.1, 0.4, 3.1)
@export var runter := -0.17
@export var halt := false          ## der Zeitlupen-Knopf kann sie anhalten
var sb: Standbild
var _o := Vector3.ZERO
var _t := 0.0

func _ready() -> void:
	add_to_group("fahrend")
	sync_to_physics = true; collision_layer = 1; var m := Ent.glb(model)
	for b: Node in m.find_children("*", "StaticBody3D", true, false): b.free()
	add_child(m); Ent.box(self, masse, Vector3(0, runter, 0)); _o = position; _t = phase * period; position = _o + travel * _k()
	if halt: sb = Standbild.an(self, Vector3.UP * 0.2, masse.length() * 0.6); sb.weit = 20.0
func _k() -> float: return smoothstep(0.08, 0.92, pingpong(_t / period * 2.0, 1.0))
func _physics_process(dt: float) -> void: _t += sb.dt(dt) if sb else dt; position = _o + travel * _k()
