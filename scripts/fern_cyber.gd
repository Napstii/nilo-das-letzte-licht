class_name FernCyber
extends Fernsicht
## Rund um die Bin-Bin-Insel: ein Meer aus Wolkenkloetzen, Werbeflieger, Drohnen und Regen aus Nullen und Einsen.
const FELD := 6.0                 ## Kantenlaenge der Kloetze
const LAND := Rect2(-156, -128, 324, 248)
var _klotz: MultiMeshInstance3D
var _regen: MultiMeshInstance3D
var _flieger: Array = []
var _mitte := Vector2.INF
var _weite := 22

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_klotz = _viele(Welt.netz_von("wolkenklotz"), load("res://assets/materials/m_wolkenklotz.tres"), 1); add_child(_klotz)
	var q := QuadMesh.new(); q.size = Vector2(0.7, 9.0); var rm := ShaderMaterial.new(); rm.shader = load("res://shaders/datenregen.gdshader"); rm.set_shader_parameter("zeichen", load("res://assets/textures/zeichen.png")); _regen = _viele(q, rm, 90); add_child(_regen); var g := RandomNumberGenerator.new(); g.seed = 8
	for i in 90: var a := g.randf() * TAU; var r := g.randf_range(150.0, 330.0); _regen.multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * g.randf_range(2.0, 5.0)), Vector3(20 + sin(a) * r, g.randf_range(20, 90), cos(a) * r))); _regen.multimesh.set_instance_custom_data(i, Color(g.randf(), g.randf(), 0, 0))
func _viele(m: Mesh, mat: Material, n: int) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = m; mm.instance_count = n; var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.material_override = mat; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.custom_aabb = AABB(Vector3(-900, -200, -900), Vector3(1800, 500, 1800)); return i
func stufe(q: int) -> void: _weite = [15, 20, 30][q]; _mitte = Vector2.INF; _regen.multimesh.visible_instance_count = [30, 60, 90][q]
## Die Kloetze liegen in einem festen Raster; gebaut wird nur, was rings um die Kamera liegt und nicht unter der Insel
func _lege(c: Vector2) -> void:
	var t: Array[Transform3D] = []; var b: Boden = Game.level.boden
	for ring in 3:                                                     # nach aussen immer groebere Kloetze
		var f: float = [6.0, 12.0, 24.0][ring]; var r: float = _weite * FELD * [1.0, 2.2, 5.0][ring]; var innen: float = 0.0 if ring == 0 else _weite * FELD * [1.0, 1.0, 2.2][ring] - f * 0.5; var n := ceili(r / f); var o := (c / f).floor()
		for i in range(-n, n + 1):
			for j in range(-n, n + 1):
				var x := (o.x + i + 0.5) * f; var z := (o.y + j + 0.5) * f; if ring > 0 and maxf(absf(x - c.x), absf(z - c.y)) < innen: continue
				if LAND.has_point(Vector2(x, z)) and _drunter(b, x, z, f): continue
				t.append(Transform3D(Basis.from_scale(Vector3(f * 0.985, f * 0.8, f * 0.985)), Vector3(x, -2.2 - f * 0.4 - ring * 0.8, z)))
	_klotz.multimesh.instance_count = t.size(); for i in t.size(): _klotz.multimesh.set_instance_transform(i, t[i])
func _drunter(b: Boden, x: float, z: float, f: float) -> bool:
	for q: Vector2 in [Vector2(0, 0), Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]: if b.art(x + q.x * f * 0.45, z + q.y * f * 0.45) == Boden.NICHTS and b.hoehe(x + q.x * f * 0.45, z + q.y * f * 0.45, 99.0) < -50.0: return false
	return true
func _process(dt: float) -> void:
	_t += dt; var cam := get_viewport().get_camera_3d(); if cam == null: return
	var c := Vector2(cam.global_position.x, cam.global_position.z); if _mitte == Vector2.INF or c.distance_to(_mitte) > FELD * 4.0: _mitte = c; _lege(c)
	visible = cam.global_position.y > -60.0
