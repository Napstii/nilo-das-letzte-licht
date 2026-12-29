class_name Schiffschaukel
extends Node3D
## Schwingt weit aus. Wer vorn am Bug im richtigen Moment abspringt, fliegt.
const HOCH := 7.2
@export var weit := 0.80
var laeuft := false
var _t := 0.0
var _k := 0.0
var _b: AnimatableBody3D
func _ready() -> void:
	add_child(Ent.glb("schaukelgestell")); _b = AnimatableBody3D.new(); _b.sync_to_physics = true; _b.collision_layer = 1; _b.name = "Schaukelplatte"; _b.position.y = HOCH; add_child(_b); _b.add_child(Ent.glb("schaukelboot"))
	Ent.box(_b, Vector3(3.8, 0.24, 2.0), Vector3(0, -6.04, 0)); for s: float in [-1.0, 1.0]: var c := Ent.box(_b, Vector3(1.3, 0.24, 1.5), Vector3(s * 2.35, -5.72, 0)); c.rotation.z = s * 0.55
func _physics_process(dt: float) -> void:
	_k = move_toward(_k, 1.0 if laeuft else 0.0, dt * 0.25); _t += dt * _k; _b.rotation.z = weit * _k * sin(_t * 1.45)
