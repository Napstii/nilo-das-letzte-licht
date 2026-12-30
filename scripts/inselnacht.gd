class_name Inselnacht
extends Node3D
## Was Miras Inseln am Abend leuchten laesst: Glaeser mit Lichterketten an den Wegen und in den Baeumen, Leuchtpilze, Gluehwuermchen.
## Die Plaetze hat tools/inselnacht.gd ausgesucht (scripts/inselnacht_orte.gd). Echte Lampen gibt es nur eine Handvoll, sie wandern zu den naechsten Glaesern.
var _orte: Array[Vector3] = []
var _farben: Array[Color] = []
var _lampen: Array[OmniLight3D] = []
var _t := 0.0
func _ready() -> void:
	var w := InselnachtOrte.WEG; var b := InselnachtOrte.BAUM; var p := InselnachtOrte.PILZ
	_streu("wegglas", w, 1.0, 60.0); _streu("haengeglas", b, 1.0, 60.0); for k in 2: _streu("leuchtpilz%d" % k, p.filter(func(q: Vector4) -> bool: return int(absf(q.w) * 100.0) % 2 == k), 1.0, 55.0)
	for q in w: _orte.append(Vector3(q.x, q.y + 0.62, q.z) + Vector3(sin(q.w), 0, cos(q.w)) * 0.2); _farben.append(Color(1.0, 0.62, 0.28)); _pfosten(q)
	for q in b: _orte.append(Vector3(q.x, q.y - 0.70, q.z)); _farben.append(Color(1.0, 0.62, 0.28))
	for q in p: _orte.append(Vector3(q.x, q.y + 0.35, q.z)); _farben.append(Color(0.25, 0.95, 0.82))
	for i in (16 if Look.plus() else 5): var l := OmniLight3D.new(); l.light_energy = 0.0; l.omni_range = 5.2; l.omni_attenuation = 1.1; l.light_specular = 0.3; l.shadow_enabled = false; add_child(l); _lampen.append(l)
	_schein(); _wuermer()
func _pfosten(q: Vector4) -> void: var k := StaticBody3D.new(); k.position = Vector3(q.x, q.y, q.z); k.add_to_group("duenn"); add_child(k); Ent.cyl(k, 0.07, 1.05, 0.52)
func _streu(m: String, orte: Array, g: float, weit: float) -> void:
	if orte.is_empty(): return
	var s := Ent.glb(m); var netz: Mesh = (s.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh; s.free(); var z := {}                     # in Stuecken, damit nur gezeichnet wird, was in der Naehe steht
	for q: Vector4 in orte:
		var k := Vector2i(floori(q.x / 24.0), floori(q.z / 24.0))
		if not z.has(k): z[k] = []
		z[k].append(q)
	for k: Vector2i in z:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = netz; mm.instance_count = z[k].size(); var mi := MultiMeshInstance3D.new(); var mitte := Vector3((k.x + 0.5) * 24.0, 0, (k.y + 0.5) * 24.0); mi.position = mitte
		for i in z[k].size(): var q: Vector4 = z[k][i]; mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, q.w).scaled(Vector3.ONE * g), Vector3(q.x, q.y, q.z) - mitte))
		mi.multimesh = mm; mi.visibility_range_end = weit + 17.0; add_child(mi)
## weicher Schein um jedes Licht, auch von Weitem zu sehen
func _schein() -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var q := QuadMesh.new(); q.size = Vector2.ONE; mm.mesh = q; mm.instance_count = _orte.size()
	for i in _orte.size(): var g := 1.5 if _farben[i].r > 0.5 else 1.25; mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * g), _orte[i])); mm.set_instance_color(i, _farben[i] * (0.62 if _farben[i].r > 0.5 else 0.26))
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.billboard_keep_scale = true; m.vertex_color_use_as_albedo = true; m.albedo_texture = load("res://assets/textures/p_glow.png"); m.disable_receive_shadows = true; m.disable_fog = true
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
func _wuermer() -> void:
	var r := RandomNumberGenerator.new(); r.seed = 5; var o: Array[Vector3] = []; var alle := InselnachtOrte.PILZ + InselnachtOrte.BAUM
	for q: Vector4 in alle:
		for i in (5 if Look.plus() else 3): var a := r.randf() * TAU; var d := r.randf_range(0.5, 5.0); var x := q.x + sin(a) * d; var z := q.z + cos(a) * d; var h: float = (Game.level as Welt).boden.hoehe(x, z); if h > -50.0: o.append(Vector3(x, h + r.randf_range(0.5, 2.3), z))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; var qm := QuadMesh.new(); qm.size = Vector2.ONE; mm.mesh = qm; mm.instance_count = o.size()
	for i in o.size(): mm.set_instance_transform(i, Transform3D(Basis(), o[i])); mm.set_instance_custom_data(i, Color(r.randf(), r.randf(), r.randf(), r.randf()))
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/gluehwurm.gdshader"); var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.extra_cull_margin = 4.0; add_child(mi)
## Die echten Lampen sitzen immer in den Lichtern, die der Kamera am naechsten sind, und blenden weich auf und ab
func _process(dt: float) -> void:
	_t -= dt; if _t > 0.0: return
	_t = 0.12; var cam := get_viewport().get_camera_3d(); if cam == null: return
	var c := cam.global_position - cam.global_basis.z * 5.0; var ab := []
	for i in _orte.size(): ab.append([c.distance_squared_to(_orte[i]), i])
	ab.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); var n := _lampen.size(); var rand := minf(sqrt(ab[mini(n, ab.size() - 1)][0]), 46.0); var soll := {}
	for k in mini(n, ab.size()): soll[ab[k][1]] = sqrt(ab[k][0])
	var frei: Array[OmniLight3D] = []
	for l in _lampen:
		var i: int = l.get_meta("ort", -1)
		if soll.has(i): _stelle(l, i, soll[i], rand); soll.erase(i)
		else: frei.append(l)
	for i: int in soll: _stelle(frei.pop_back(), i, soll[i], rand)
	for l in frei: l.light_energy = 0.0; l.set_meta("ort", -1)
func _stelle(l: OmniLight3D, i: int, d: float, rand: float) -> void:
	l.set_meta("ort", i); l.position = _orte[i]; l.light_color = _farben[i]; l.light_energy = (1.9 if _farben[i].r > 0.5 else 1.1) * (1.0 - smoothstep(rand * 0.72, rand, d))
