class_name Kette
extends Node3D
## Lichterkette am Leuchtturm: eine je Welt, und so viele Birnen brennen, wie Nilo von dort heimgebracht hat.
var N := 24
var gr := 6                        ## so viele Birnen teilen sich ein Licht
var _b: Array[Node3D] = []
var _g: Array[MeshInstance3D] = []
var _l: Array[OmniLight3D] = []
var _orte: Array[Vector3] = []
var _kabel: Array[Vector3] = []
var _mm: MultiMesh
var _je := 1
var _gross := 0.62
var _an := 0
var _t := 0.0
## punkte: Aufhaengungen, dazwischen haengt das Kabel durch
func bauen(punkte: Array, an: int, zahl := 24, gross := 0.62) -> void:
	N = zahl; gr = ceili(N / 4.0); _gross = gross
	var kabel := _kabel; var je := ceili(N / float(punkte.size() - 1)); var mat := StandardMaterial3D.new(); mat.albedo_color = Color(0.03, 0.05, 0.04); mat.roughness = 0.6
	for s in punkte.size() - 1:
		var a: Vector3 = punkte[s]; var b: Vector3 = punkte[s + 1]; var tief := a.distance_to(b) * 0.11
		for i in 17: var k := i / 16.0; kabel.append(a.lerp(b, k) + Vector3.DOWN * tief * 4.0 * k * (1.0 - k))
		for i in je: var k := (i + 0.5) / je; _orte.append(a.lerp(b, k) + Vector3.DOWN * tief * 4.0 * k * (1.0 - k))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var c := CylinderMesh.new(); c.top_radius = 0.028; c.bottom_radius = 0.028; c.height = 1.0; c.radial_segments = 6; c.rings = 1; mm.mesh = c; mm.instance_count = kabel.size() - 1
	_mm = mm; _je = je; for i in kabel.size() - 1: _stueck(i, kabel[i], kabel[i + 1])
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = mat; add_child(mi)
	for i in N:
		var b := Ent.glb("birnchen"); b.position = _orte[i] + Vector3.DOWN * 0.68 * gross; b.scale = Vector3.ONE * gross; b.rotation.y = i * 1.3; add_child(b); _b.append(b)
		var g := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * 2.74 * gross; g.mesh = q; var mt: StandardMaterial3D = Fx._mat("p_glow", true); mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; mt.albedo_color = Color(1.0, 0.66, 0.26, 0.62); g.material_override = mt; g.position = b.position; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(g); _g.append(g)
	for i in 4: var o := OmniLight3D.new(); o.position = _orte[mini(gr / 2 + i * gr, N - 1)] + Vector3.DOWN * 0.8; o.omni_range = 9.0; o.light_color = Color(1.0, 0.70, 0.36); o.light_energy = 0.0; add_child(o); _l.append(o)
	zeige(an)
func _stueck(i: int, a: Vector3, b: Vector3) -> void: var d := b - a; var lang := d.length() > 0.01; var y := d.normalized() if lang else Vector3.UP; var x := y.cross(Vector3(0.3, 0.1, 1)).normalized(); _mm.set_instance_transform(i, Transform3D(Basis(x, d if lang else Vector3.UP * 0.01, x.cross(y)), (a + b) * 0.5))
func anfang() -> Vector3: return _kabel[0]
## Der Haken am Turm wandert um d: das erste Kabelstueck dehnt sich mit, das andere Ende bleibt am Pfosten
var _zug := Vector3.ZERO
func zug(d: Vector3) -> void:
	if d.is_equal_approx(_zug): return
	_zug = d; for i in 16: _stueck(i, _kabel[i] + d * (1.0 - i / 16.0), _kabel[i + 1] + d * (1.0 - (i + 1) / 16.0))
	for i in mini(_je, N): _b[i].position = _orte[i] + Vector3.DOWN * 0.68 * _gross + d * (1.0 - (i + 0.5) / _je); _g[i].position = _b[i].position
func zeige(n: int) -> void:
	_an = clampi(n, 0, N)
	for i in N: _setz(i, i < _an)
	for i in 4: _l[i].light_energy = 1.5 * clampf((_an - i * gr) / float(gr), 0.0, 1.0); _l[i].visible = _l[i].light_energy > 0.0
func _setz(i: int, an: bool) -> void:
	_g[i].visible = an; for k: String in ["glas", "faden"]: (_b[i].find_child(k, true, false) as Node3D).visible = an             # leere Fassung, bis eine Birne drinsteckt
func ort(i: int) -> Vector3: return to_global(_orte[clampi(i, 0, N - 1)])
func _process(dt: float) -> void:
	_t += dt; for i in _b.size(): _b[i].rotation.z = 0.10 * sin(_t * 1.1 + i * 0.7)
