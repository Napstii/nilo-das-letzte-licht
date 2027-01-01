class_name Leine
extends MeshInstance3D
## Duenne Schnur zwischen zwei Punkten (Angelschnur, Kette fuer Posen). Haengt sie durch, wird sie nur als gerader Strich gezeigt
static var _form: CylinderMesh
static func neu(dick := 0.028) -> Leine:
	if _form == null: _form = CylinderMesh.new(); _form.top_radius = 1.0; _form.bottom_radius = 1.0; _form.height = 1.0; _form.radial_segments = 6; _form.rings = 1
	var l := Leine.new(); l.mesh = _form; l.material_override = load("res://assets/materials/d_natur.tres"); l.set_meta("dick", dick); l.top_level = true; l.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; l.visibility_range_end = 130.0; return l
func zieh(a: Vector3, b: Vector3) -> void:
	var v := b - a; var n := v.length(); if n < 0.01: visible = false; return
	visible = true; var y := v / n; var x := y.cross(Vector3.BACK if absf(y.z) < 0.9 else Vector3.RIGHT).normalized(); var d: float = get_meta("dick"); global_transform = Transform3D(Basis(x * d, y * n, x.cross(y) * d), (a + b) * 0.5)
