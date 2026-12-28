class_name Scarf
extends MeshInstance3D
## Schalenden als Verlet-Kette mit eigenem Bandmesh.

const N := 8
const SEG := 0.105
var body: Nilo
var _p: PackedVector3Array = []
var _o: PackedVector3Array = []
var _im := ImmediateMesh.new()

func _ready() -> void:
	top_level = true; global_transform = Transform3D.IDENTITY; mesh = _im; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	material_override = (load("res://assets/materials/n_scarf.tres") as ShaderMaterial).duplicate()
	(material_override as ShaderMaterial).set_shader_parameter("scale", 2.0)
	_p.resize(N); _o.resize(N)

func _process(dt: float) -> void:
	visible = body.visual.visible and body.model.visible
	var x := body.get_global_transform_interpolated(); var vis := Basis(Vector3.UP, body.visual.rotation.y); var back := vis * Vector3(0, 0, -1); var side := vis * Vector3(1, 0, 0)
	var a := x.origin + vis * Vector3(-0.075, 0.66, -0.15)
	if _p[0].distance_to(a) > 3.0: for i in N: _p[i] = a + Vector3.DOWN * SEG * i; _o[i] = _p[i]
	dt = minf(dt, 0.033); var t := Time.get_ticks_msec() * 0.001; var wind := Vector3(0.8, 0.1, 0.35) * (1.6 + sin(t * 2.3)) 
	for i in range(1, N):
		var v := (_p[i] - _o[i]) * 0.94; _o[i] = _p[i]
		_p[i] += v + (Vector3.DOWN * 9.0 + wind + back * 1.6 + side * sin(t * 9.0 + i) * 1.4) * dt * dt
	_p[0] = a; _o[0] = a
	for k in 4:
		for i in range(1, N):
			var d := _p[i] - _p[i - 1]; _p[i] = _p[i - 1] + d.normalized() * SEG
			var c := x.origin + Vector3.UP * clampf(_p[i].y - x.origin.y, 0.1, 0.6); var r := _p[i] - c; r.y = 0          # nicht durch den Koerper
			if r.length() < 0.27 and _p[i].y < x.origin.y + 0.75: _p[i] += r.normalized() * (0.27 - r.length())
	_im.clear_surfaces(); _im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for pass_i in 2:
		var s := 1.0 if pass_i == 0 else -1.0
		for i in N:
			var d := (_p[mini(i + 1, N - 1)] - _p[maxi(i - 1, 0)]).normalized(); var w := side * (0.055 + 0.018 * i / N) * s; var n := d.cross(side).normalized() * s
			for e: float in [-1.0, 1.0]: _im.surface_set_normal(n); _im.surface_set_color(Color(1, 0, 0)); _im.surface_set_uv(Vector2(e * 0.06, i * SEG)); _im.surface_add_vertex(_p[i] + w * e + n * 0.012)
	_im.surface_end()
