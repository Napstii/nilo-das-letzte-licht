class_name Drehwalze
extends AnimatableBody3D
## Trommelrolle, die sich um ihre Laengsachse (x) dreht und Nilo mitnimmt.
@export var tempo := 0.9
@export var r := 1.3
@export var lang := 4.0
func _ready() -> void:
	collision_layer = 1; sync_to_physics = false; var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = r; s.height = lang; c.shape = s; c.rotation.z = PI / 2; add_child(c)
	for i in 5: var m := MeshInstance3D.new(); var z := CylinderMesh.new(); z.top_radius = r; z.bottom_radius = r; z.height = lang / 5.0; z.radial_segments = 40; m.mesh = z; m.rotation.z = PI / 2; m.position.x = (i - 2) * lang / 5.0; m.material_override = load("res://assets/materials/%s.tres" % ["c_rot", "c_creme"][i % 2]); add_child(m)
	for s2: float in [-1.0, 1.0]: var t := TorusMesh.new(); t.inner_radius = r - 0.05; t.outer_radius = r + 0.09; t.rings = 40; t.ring_segments = 8; var m := MeshInstance3D.new(); m.mesh = t; m.rotation.z = PI / 2; m.position.x = s2 * lang * 0.5; m.material_override = load("res://assets/materials/c_gelb.tres"); add_child(m)
	for i in 6: var a := TAU * i / 6.0; var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(lang, 0.10, 0.22); m.mesh = b; m.position = Vector3(0, cos(a), sin(a)) * r; m.rotation.x = a; m.material_override = load("res://assets/materials/c_violett.tres"); add_child(m)
func _physics_process(dt: float) -> void: rotation.x = fmod(rotation.x + tempo * dt, TAU); constant_linear_velocity = global_basis.orthonormalized().x.cross(Vector3.UP) * tempo * r
