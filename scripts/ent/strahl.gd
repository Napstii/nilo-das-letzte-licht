class_name Strahl
extends MeshInstance3D
## Laserstrahl zwischen zwei Punkten. trifft() sagt, ob Nilo ihn beruehrt.
static var _form: CylinderMesh
static func neu(a: Vector3, b: Vector3, dick := 0.045, farbe := "rot") -> Strahl:
	if _form == null: _form = CylinderMesh.new(); _form.top_radius = 1.0; _form.bottom_radius = 1.0; _form.height = 1.0; _form.radial_segments = 8; _form.rings = 1
	var s := Strahl.new(); s.mesh = _form; s.material_override = load("res://assets/materials/neon_%s.tres" % farbe); s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s.set_meta("dick", dick); s.lege(a, b); return s
func lege(a: Vector3, b: Vector3) -> void:
	var d := b - a; var l := maxf(d.length(), 0.01); var y := d / l; var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized(); var r: float = get_meta("dick"); transform = Transform3D(Basis(x * r, y * l, x.cross(y) * r), (a + b) * 0.5)
func trifft(p: Nilo, r := 0.34) -> bool:
	if p == null or p._dead or Game.state != Game.State.PLAY: return false
	var y := global_basis.y * 0.5; var o := global_position; var h := 0.42 if p._low else 0.90; var q := Geometry3D.get_closest_points_between_segments(o - y, o + y, p.global_position + Vector3.UP * 0.28, p.global_position + Vector3.UP * h); return q[0].distance_to(q[1]) < r
