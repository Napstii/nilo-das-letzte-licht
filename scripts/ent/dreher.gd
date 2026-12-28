class_name Dreher
extends AnimatableBody3D
## Dreht ein Modell gleichmaessig um die Hochachse; mehrere Arme moeglich (radius > 0)
@export var model := "waffelsteg"
@export var arme := 1
@export var radius := 0.0
@export var tempo := 0.5
@export var masse := Vector3(4.4, 0.36, 3.0)
@export var runter := -0.18
func _ready() -> void:
	sync_to_physics = true; collision_layer = 1
	for i in arme:
		var m := Ent.glb(model); for b: Node in m.find_children("*", "StaticBody3D", true, false): b.free()
		var h := Node3D.new(); h.rotation.y = TAU * i / arme; m.position.z = radius; h.add_child(m); add_child(h); var c := Ent.box(self, masse, Basis(Vector3.UP, TAU * i / arme) * Vector3(0, runter, radius)); c.rotation.y = TAU * i / arme
func _physics_process(dt: float) -> void: rotation.y = fmod(rotation.y + tempo * dt, TAU)
