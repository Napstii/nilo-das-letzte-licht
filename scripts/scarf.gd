class_name Scarf
extends MeshInstance3D
## Schalenden als Verlet-Kette mit eigenem Bandmesh.

const N := 8
const SEG := 0.105
const STEP := 1.0 / 60.0
var body: Nilo
var _acc := 0.0
var _time := 0.0
var _p: PackedVector3Array = []
var _o: PackedVector3Array = []
var _im := ImmediateMesh.new()
var _nass := false
var _mitte := Vector3.ZERO
var _sk: Skeleton3D
var _bn := -1
var _ru: Transform3D

func _ready() -> void:
	top_level = true; global_transform = Transform3D.IDENTITY; mesh = _im; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	material_override = (load("res://assets/materials/n_scarf.tres") as ShaderMaterial).duplicate()
	(material_override as ShaderMaterial).set_shader_parameter("scale", 2.0)
	_p.resize(N); _o.resize(N)

func _process(dt: float) -> void:
	visible = body.visual.visible and body.model.visible and body._anim not in ["sleep", "wake", "wound_lie"]      # liegend klemmt er unter dem Ruecken
	var x := body.get_global_transform_interpolated(); var vis := Basis(Vector3.UP, body.visual.rotation.y); var back := vis * Vector3(0, 0, -1); var side := vis * Vector3(1, 0, 0)
	var a := x.origin + vis * (Vector3(-0.075, 0.66, -0.15) if body.n0l1 == null else Vector3(-0.19, 0.66, -0.06))
	_nass = body.st == Nilo.S.SWIM
	if _nass:                                                            # er liegt im Wasser: Der Knoten sitzt am Brustknochen, nicht mehr senkrecht ueber den Fuessen
		if _sk == null: _sk = body.model.find_child("Skeleton3D", true, false) as Skeleton3D; _bn = _sk.find_bone("spine"); _ru = _sk.get_bone_global_rest(_bn).affine_inverse()
		var vt := x * body.visual.transform; var bt := vt * body.visual.global_transform.affine_inverse() * _sk.global_transform * _sk.get_bone_global_pose(_bn) * _ru; a = bt * (Vector3(-0.075, 0.66, -0.15) if body.n0l1 == null else Vector3(-0.19, 0.66, -0.06)); back = -(bt.basis.z.normalized()); side = bt.basis.x.normalized(); _mitte = bt * Vector3(0, 0.45, 0)
	if _p[0].distance_to(a) > 3.0: for i in N: _p[i] = a + Vector3.DOWN * SEG * i; _o[i] = _p[i]
	var from := _p[0]; _acc = minf(_acc + dt, STEP * 4.0); var n_steps := int(_acc / STEP); _acc -= n_steps * STEP
	for k in n_steps: _step(from.lerp(a, float(k + 1) / n_steps), x.origin, back, side)
	_p[0] = a; _o[0] = a
	_im.clear_surfaces(); _im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var q: PackedVector3Array = []                                       # weiche Kurve durch die Kettenglieder
	for i in N - 1:
		for k in 3: q.append(_p[i].cubic_interpolate(_p[i + 1], _p[maxi(i - 1, 0)], _p[mini(i + 2, N - 1)], k / 3.0))
	q.append(_p[N - 1]); var m := q.size()
	for pass_i in 2:
		var s := 1.0 if pass_i == 0 else -1.0
		for i in m:
			var d := (q[mini(i + 1, m - 1)] - q[maxi(i - 1, 0)]).normalized(); var w := side * (0.055 + 0.018 * i / m) * s; var n := d.cross(side).normalized() * s
			for e: float in [-1.0, 1.0]: _im.surface_set_normal(n); _im.surface_set_color(Color(1, 0, 0)); _im.surface_set_uv(Vector2(e * 0.06, i * SEG / 3.0)); _im.surface_add_vertex(q[i] + w * e + n * 0.012)
	_im.surface_end()

## Ein fester Simulationsschritt, damit der Schal bei 30 und 120 Bildern gleich faellt
func _step(a: Vector3, o: Vector3, back: Vector3, side: Vector3) -> void:
	_time += STEP; var wind := Vector3(0.8, 0.1, 0.35) * (1.6 + sin(_time * 2.3))
	if _nass: wind = Vector3(sin(_time * 1.3), 0.6, cos(_time * 0.9)) * 1.5      # im Wasser traegt es ihn, jede Bewegung kommt langsamer an
	for i in range(1, N):
		var v := (_p[i] - _o[i]) * (0.90 if _nass else 0.955); _o[i] = _p[i]
		_p[i] += v + (Vector3.DOWN * (1.2 if _nass else 11.0) + wind + back * 1.6 + side * sin(_time * 9.0 + i) * 1.4) * STEP * STEP
	_p[0] = a; _o[0] = a
	var weit := 0.27 if body.n0l1 == null else 0.36                        # mit N0L1 auf dem Ruecken haengt er rechts daneben
	for k in 3:
		for i in range(1, N):
			var d := _p[i] - _p[i - 1]; _p[i] = _p[i - 1] + (d.normalized() if d.length_squared() > 1e-8 else Vector3.DOWN) * SEG
			if _nass: var z := _p[i] - _mitte; if z.length() < 0.30: _p[i] += z.normalized() * (0.30 - z.length())
			if _nass: continue
			var c := o + Vector3.UP * clampf(_p[i].y - o.y, 0.1, 0.6); var r := _p[i] - c; r.y = 0          # nicht durch den Koerper
			if r.length() < weit and _p[i].y < o.y + 0.75: _p[i] += r.normalized() * (weit - r.length())
