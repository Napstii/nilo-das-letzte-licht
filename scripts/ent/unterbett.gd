class_name Unterbett
extends Node3D
## Unter dem Riesenbett ist es stockdunkel. Nur das Drehnachtlicht wirft Lichtflecken auf den Boden. Wer zu lange im Dunkeln steht, den holen die Handschuhe.
## Ursprung = Bettmitte am Boden, Kopfende bei -x, offen ist nur das Fussende bei +x.
const HALB := Vector2(11.6, 7.0)
const DUNKEL := 0.62                       ## so lange darf er im Dunkeln sein
## Flecken: [Halbmesser der Bahn in x, in z, Mitte des Bogens (Grad), halber Bogen (Grad, 0 = ganz herum), Zeit je Runde oder Hin und Her, Phase, Groesse]
const BAHN := [[8.9, 5.3, 0.0, 58.0, 7.4, 0.0, 1.55], [3.9, 3.7, 0.0, 0.0, 9.0, 0.0, 1.45], [3.9, 3.7, 0.0, 0.0, 9.0, 0.333, 1.45], [3.9, 3.7, 0.0, 0.0, 9.0, 0.667, 1.45], [8.6, 5.2, 142.0, 30.0, 5.2, 0.0, 1.25], [8.6, 5.2, 218.0, 30.0, 5.2, 0.55, 1.25]]
const ZEUG := [["altesocke", 6.9, 4.5, 0.5], ["buchstapel", 6.6, -4.4, -0.4], ["blechauto", -5.8, 5.4, 0.35], ["pantoffel", -6.2, -5.3, 2.5], ["buchstapel", -2.0, 6.0, 1.2], ["altesocke", -1.6, -5.7, 2.2]]
## Bodos Leuchtsterne: hierhin sind sie gerollt, immer ein Stueck neben die Flecken
const STERNE := [Vector2(8.3, -4.9), Vector2(3.4, 6.0), Vector2(0.6, -5.9), Vector2(-8.7, 4.5), Vector2(-8.5, -4.5)]
const KETTE := Vector3(-11.55, 4.1, 0.0)
const MAUS := [[Vector2(6.2, -1.8), Vector2(6.2, 6.0), 4.2, 0.0], [Vector2(-5.9, 3.4), Vector2(-5.9, -3.6), 3.6, 0.5], [Vector2(-9.6, -5.2), Vector2(-4.4, -2.0), 3.9, 0.2]]
var _l: Node3D
var _trommel: Node3D
var _boden: ShaderMaterial
var _nacht: ShaderMaterial
var _fl: Array[Vector3] = []
var _lampen: Array[OmniLight3D] = []
var _kegel: Array[MeshInstance3D] = []
var _haende: Array[Node3D] = []
var _pfuetze: Array[Node3D] = []
var _maus: Array[Node3D] = []
var _t := 0.0
var _w := 0.0                              ## Stellung des Nachtlichts, laeuft mal vor, mal zurueck
var _ri := 1.0
var _wende := 6.0
var _v := 1.0
var dunkel := 0.0
var _zu := false
var _mtick := 0.0
var _warnung := false
var _sterne: Array[Node3D] = []
var _hab: Array[bool] = [false, false, false, false, false]
var _fertig := false
var _gesagt := false
func _ready() -> void:
	var b := Ent.glb("albbett"); add_child(b); for q: StaticBody3D in b.find_children("*", "StaticBody3D", true, false): q.add_to_group("glatt")
	var m := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = HALB * 2.0 + Vector2(0.3, 0.3); pm.subdivide_width = 1; m.mesh = pm; _boden = ShaderMaterial.new(); _boden.shader = load("res://shaders/flecken.gdshader"); _boden.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); m.material_override = _boden; m.position.y = 0.035; m.visibility_range_end = 60.0; add_child(m)
	var nk := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(24.4, 6.4, 15.8); nk.mesh = bm; _nacht = ShaderMaterial.new(); _nacht.shader = load("res://shaders/bettdunkel.gdshader"); _nacht.render_priority = -1; _nacht.set_shader_parameter("hin", Projection(global_transform.affine_inverse())); nk.material_override = _nacht; nk.position.y = 3.0; nk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; nk.visibility_range_end = 90.0; add_child(nk)
	_l = Ent.glb("drehnachtlicht"); add_child(_l); _trommel = _l.find_child("trommel", true, false); for q: StaticBody3D in _l.find_children("*", "StaticBody3D", true, false): q.add_to_group("glatt")
	for z: Array in ZEUG: var n := Ent.glb(z[0]); n.position = Vector3(z[1], 0.03, z[2]); n.rotation.y = z[3]; n.scale = Vector3.ONE * (1.5 if z[0] == "pantoffel" else 1.0); add_child(n)
	for i in BAHN.size():
		var o := OmniLight3D.new(); o.light_color = Color(1.0, 0.78, 0.46); o.omni_range = 3.4; o.light_energy = 1.5; add_child(o); _lampen.append(o); _fl.append(Vector3.ZERO)
		var k := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.17; c.bottom_radius = BAHN[i][6]; c.height = 1.0; c.radial_segments = 28; c.rings = 1; c.cap_top = false; c.cap_bottom = false; k.mesh = c; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/beam.gdshader"); sm.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); sm.set_shader_parameter("power", 0.16); sm.set_shader_parameter("along", 0.9); k.material_override = sm; k.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(k); _kegel.append(k)
	for i in 5:
		var h := Ent.glb("schattenhand"); h.visible = false; add_child(h); _haende.append(h); var q := MeshInstance3D.new(); var d := CylinderMesh.new(); d.top_radius = 0.5; d.bottom_radius = 0.5; d.height = 0.02; d.radial_segments = 24; q.mesh = d; q.material_override = load("res://assets/materials/d_schatten.tres"); q.visible = false; add_child(q); _pfuetze.append(q)
	for a: Array in MAUS: var w := Ent.glb("wollmaus"); add_child(w); _maus.append(w)
	_fertig = Game.geloest("bodo"); var ke := Ent.glb("bodokette"); ke.position = KETTE; add_child(ke)
	for i in STERNE.size():
		var n := Ent.glb("bodostern"); add_child(n); _sterne.append(n); var o := OmniLight3D.new(); o.light_color = Color(1.0, 0.86, 0.5); o.omni_range = 2.2; o.light_energy = 0.9; o.position.y = -0.4; n.add_child(o); if _fertig: _hab[i] = true; _haengt(i)
	_stell()
## Platz an der Kordel
func _haken(i: int) -> Vector3: var z := 2.6 - 1.3 * i; return KETTE + Vector3(0.0, -0.95 * (1.0 - pow(z / 3.6, 2.0)) - 0.10, z)
func _haengt(i: int) -> void: _sterne[i].position = _haken(i); _sterne[i].rotation = Vector3(0, PI * 0.5, 0)
func fleck(i: int) -> Vector3: return _fl[i]
func drunter(q: Vector3) -> bool: return absf(q.x) < HALB.x + 0.3 and absf(q.z) < HALB.y + 0.3 and q.y < 5.5 and q.y > -1.0
func _stell() -> void:
	_trommel.rotation.y = -_w * TAU / 9.0
	for i in BAHN.size():
		var b: Array = BAHN[i]; var a: float = b[5] * TAU + _w * TAU / b[4]
		if b[3] > 0.0: a = deg_to_rad(b[2]) + deg_to_rad(b[3]) * sin(a)
		_fl[i] = Vector3(cos(a) * b[0], 0.0, sin(a) * b[1]); _lampen[i].position = _fl[i] + Vector3.UP * 1.3
		var von := Vector3(0, 2.3, 0) + _fl[i].normalized() * 0.62; var d := _fl[i] + Vector3(0, 0.05, 0) - von; var y := -d.normalized(); var x := y.cross(Vector3.UP).normalized(); var z := x.cross(y); _kegel[i].transform = Transform3D(Basis(x, y * d.length(), z), von + d * 0.5)
	var v: Array[Vector4] = []; for i in BAHN.size(): v.append(Vector4(_fl[i].x, _fl[i].z, BAHN[i][6], _w * 0.5 + i))
	v.append(Vector4(-10.9, 0.0, 1.5, 0.3)); _boden.set_shader_parameter("fl", v); _nacht.set_shader_parameter("fl", v)      # bei Bodo steht noch eine kleine Lampe
## im Licht?
func hell(q: Vector3) -> bool:
	if _fertig: return true
	if q.x > HALB.x - 0.7 or Vector2(q.x + 10.9, q.z).length() < 1.75 or Vector2(q.x, q.z).length() < 1.35: return true
	for i in BAHN.size(): if Vector2(q.x - _fl[i].x, q.z - _fl[i].z).length() < BAHN[i][6] + 0.12: return true
	return false
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	var q := to_local(p.global_position); var nah := q.length() < 40.0; for o in _lampen: o.visible = nah
	if not nah: return
	# Das Nachtlicht dreht sich, ruckelt und dreht dann andersherum
	_t += dt; _wende -= dt; var ruck := _wende < 0.8; _v = move_toward(_v, 0.0 if ruck else 1.0, dt * 2.6); _w += _v * _ri * dt; var wack := sin(_t * 42.0) * 0.06 if ruck and _wende > 0.05 else 0.0
	if ruck and not _warnung: _warnung = true; Sfx.at("ratchet", _l.global_position + Vector3.UP * 2.0, -4, 0.05, 0.8)
	if _wende <= 0.0: _wende = 5.5 + 3.5 * absf(sin(_t * 1.7)); _ri = -_ri; _warnung = false
	_stell(); _trommel.rotation.y += wack
	for i in MAUS.size():
		var a: Array = MAUS[i]; var k := pingpong((_t / float(a[2]) + float(a[3])) * 2.0, 1.0); var o: Vector2 = (a[0] as Vector2).lerp(a[1], smoothstep(0.0, 1.0, k)); var n := _maus[i]; var alt := n.position; n.position = Vector3(o.x, 0.03 + absf(sin(_t * 7.0 + i)) * 0.14, o.y); var r := n.position - alt; r.y = 0; if r.length() > 0.004: n.rotation.y = lerp_angle(n.rotation.y, atan2(r.x, r.z), 1.0 - exp(-dt * 9.0))
		n.rotation.z = sin(_t * 7.0 + i) * 0.12; var d := q - n.position; if Game.state == Game.State.PLAY and not _zu and Vector2(d.x, d.z).length() < 1.0 and d.y < 1.3 and d.y > -0.5 and _mtick <= 0.0:
			_mtick = 0.5; if d.y > 0.75: p.bounce(2.2, "bounce", "jump2")
			else: var s := Vector3(d.x, 0, d.z).normalized(); p.velocity = global_basis * s * 8.5 + Vector3.UP * 4.5; p._lock_air = 0.22; Sfx.at("plopp", n.global_position, -2, 0.1, 0.8)
			Fx.burst("dust", n.global_position + Vector3.UP * 0.6, 0.8)
	_mtick -= dt; _sterne_an(dt, p, q); if _zu: return
	var unten := drunter(q) and Game.state == Game.State.PLAY and not p._dead; dunkel = minf(dunkel + dt, DUNKEL + 0.2) if unten and not hell(q) else maxf(0.0, dunkel - dt * 2.2); _greifen(q, dt); _boden.set_shader_parameter("greif", clampf(dunkel / DUNKEL, 0.0, 1.0)); _boden.set_shader_parameter("nilo", Vector2(q.x, q.z))
	if dunkel >= DUNKEL + 0.05 and p.st not in [Nilo.S.LOCK, Nilo.S.HURT] and (q.y < 1.6 or dunkel > DUNKEL + 0.18): _holen(p)
var _gr := 0.0
func _greifen(q: Vector3, dt: float) -> void:
	_gr = lerpf(_gr, clampf(dunkel / DUNKEL, 0.0, 1.0), 1.0 - exp(-dt * 14.0)); var da := _gr > 0.03
	for i in 5:
		var h := _haende[i]; h.visible = da; _pfuetze[i].visible = da; if not da: continue
		var w := i * TAU / 5.0 + 0.3; var o := Vector3(cos(w), 0, sin(w)) * (1.45 - 0.35 * _gr); var ort := Vector3(clampf(q.x, -HALB.x + 0.6, HALB.x - 0.6), 0, clampf(q.z, -HALB.y + 0.6, HALB.y - 0.6)) + o
		if _gr < 0.10: h.position = ort
		h.position = h.position.lerp(ort, 1.0 - exp(-dt * 5.0)); h.position.y = -3.35 * (1.0 - smoothstep(0.0, 1.0, _gr)) * 1.0; var z := Vector3(q.x, 0, q.z) - h.position; h.rotation = Vector3(0.30 * _gr + 0.10 * sin(_t * 6.0 + i * 2.0), atan2(z.x, z.z), 0.12 * sin(_t * 5.0 + i)); _pfuetze[i].position = Vector3(h.position.x, 0.05, h.position.z); _pfuetze[i].scale = Vector3(1, 1, 1) * clampf(_gr * 3.0, 0.05, 1.0)
		for f in 4: (h.get_node("f%d" % f) as Node3D).rotation.x = -0.15 + 0.35 * sin(_t * 9.0 + f + i) + _krumm
		(h.get_node("daumen") as Node3D).rotation.x = _krumm * 0.6
var _krumm := 0.0
## Erwischt: Die Handschuhe setzen ihn vor das Bett
func _holen(p: Nilo) -> void:
	_zu = true; p.stop_all(); p.st = Nilo.S.LOCK; p.play("hurt", 0.05); Sfx.play("albtraum", -2, 0.0, 0.8); Game.buzz(60, 0.8); Game.cam.shake(0.3); create_tween().tween_property(self, "_krumm", 1.1, 0.25).set_trans(Tween.TRANS_BACK)
	var t := 0.0
	while t < 0.3: t += get_physics_process_delta_time(); _greifen(to_local(p.global_position), get_physics_process_delta_time()); await get_tree().physics_frame
	await Game.hud.iris_out(0.28); dunkel = 0.0; _gr = 0.0; _krumm = 0.0; _greifen(Vector3.ZERO, 1.0); p.teleport(to_global(Vector3(14.6, 0.1, 0.0)), global_rotation.y - PI * 0.5); p.st = Nilo.S.NORMAL; Game.cam.snap(global_rotation.y + PI * 0.5); _zu = false; Game.hud.iris_in(0.32); Game.level.merk_text("bett_hand")
## Die Sterne liegen am Boden und wackeln; eingesammelt fliegen sie an Bodos Kordel
func _sterne_an(dt: float, p: Nilo, q: Vector3) -> void:
	var k := 0.32 if _fertig else 1.0; _nacht.set_shader_parameter("k_", lerpf(float(_nacht.get_shader_parameter("k_") if _nacht.get_shader_parameter("k_") != null else k), k, 1.0 - exp(-dt * 1.5)))
	if not _fertig and not _gesagt and q.x < 13.0 and drunter(q): _gesagt = true; Game.level.merk_text("bodo_los")
	for i in _sterne.size():
		if _hab[i]: continue
		var n := _sterne[i]; var w := sin(_t * 3.1 + i * 1.7); n.position = Vector3(STERNE[i].x, 1.15 + 0.10 * sin(_t * 2.2 + i), STERNE[i].y); n.rotation = Vector3(0, _t * 1.3 + i, 0.16 * w)
		if Game.state == Game.State.PLAY and not _zu and not p._dead and Vector2(q.x - STERNE[i].x, q.z - STERNE[i].y).length() < 1.0 and q.y < 2.2: _nimm(i)
func _nimm(i: int) -> void:
	_hab[i] = true; var n := _sterne[i]; var z := _hab.count(true); Fx.burst("glow", n.global_position, 0.9); Sfx.play("sternschnuppe", -6, 0.0, 0.9 + 0.08 * z); Game.hud.zaehler(z, _sterne.size()); var a := n.position; var b := _haken(i); var t := create_tween()
	t.tween_method(func(k: float) -> void: n.position = a.lerp(b, k) + Vector3.UP * 1.2 * sin(k * PI); n.rotation = Vector3(0, lerpf(0.0, PI * 2.5, k), 0), 0.0, 1.0, 0.9).set_trans(Tween.TRANS_SINE); t.tween_callback(func() -> void: _haengt(i); Sfx.at("blip", n.global_position, -4, 0.0, 1.4))
	if z == _sterne.size(): _fertig = true; await get_tree().create_timer(1.0, false).timeout; Game.level.merk_text("bodo_fertig"); Sfx.play("bereit"); Fx.burst("konfetti", to_global(KETTE + Vector3(1.2, -0.4, 0)), 1.0); var bo := Game.level.get_node_or_null("Bodo") as Volk; if bo: bo.jubel(4.0)
	if z == _sterne.size(): Game.level.fertig("bodo")
	elif z == 1 or z == _sterne.size() - 1: Game.level.merk_text("bodo_noch", _sterne.size() - z)
