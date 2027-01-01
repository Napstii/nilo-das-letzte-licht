class_name Turmrakete
extends Node3D
## Was im Leuchtturm steckt: Triebwerk, Flossen und Startplatte. Beim Start hebt der ganze Turm mitsamt Lampe und Lichterketten ab.
const WINKEL := [45.0, 135.0, 225.0, 315.0]
const AB := 1                                              ## diese Flosse uebersteht den ersten Start nicht
const STERN := Vector3(-24, 180, -84)                      ## dort oben steht die Insel des Lichts, vom Turm aus gesehen
var l: Level
var hoehe := 0.0
var neig := Vector2.ZERO                                   ## der Turm kippelt
var zittern := 0.0
var schub := 0.0
var platte_k := 0.0                                        ## Startplatte: 0 im Boden, 1 oben
var schlitz_k := 0.0
var aus: Array[float] = [0.0, 0.0, 0.0, 0.0]               ## Flossen: 0 im Turm, 1 draussen
var flossen: Array[Node3D] = []
var _schlitz: Array[Node3D] = []
var _nabe := Node3D.new()
var _trieb: Node3D
var _platte: Node3D
var _mit := {}                                             ## faehrt mit dem Turm mit: Knoten -> Platz im Ruhezustand
var _strahl: Array = []
var _sm: Array[ShaderMaterial] = []
var _schein: OmniLight3D
var _rauch: CPUParticles3D
var _funkel: CPUParticles3D
var _t := 0.0
var _ruht := false
var _bau: Array[Node3D] = []
var stern_k := 1.0
var _stern: MeshInstance3D

func setup(lv: Level) -> void:
	l = lv; l.add_child(self); add_child(_nabe); _nabe.position = Vector3(Level.TOWER.x, 15.0, Level.TOWER.z)
	for n: Node3D in [l.get_node("Turm"), l.kette4, l.kette5, l._beam]: _mit[n] = n.global_transform
	_trieb = Ent.glb("turm_triebwerk"); _nabe.add_child(_trieb); _platte = Ent.glb("startplatte"); add_child(_platte)
	for i in 4:
		var a := deg_to_rad(WINKEL[i]); var g := Node3D.new(); g.rotation.y = a - PI / 2; _nabe.add_child(g); var s := Ent.glb("turm_schlitz"); g.add_child(s); _schlitz.append(s); var f := Ent.glb("turm_flosse"); g.add_child(f); flossen.append(f)
		f.set_meta("y", l.boden_an(_nabe.position + Vector3(sin(a), 0, cos(a)) * 6.75).y - 15.02)
	_feuer(); _stell()
func _feuer() -> void:
	var nt := load("res://assets/textures/noise.png")
	for q: Array in [[Vector3(0, -3.9, 0), 1.55, 8.0], [Vector3(2.19, -2.7, 2.19), 0.70, 4.2], [Vector3(-2.19, -2.7, 2.19), 0.70, 4.2], [Vector3(2.19, -2.7, -2.19), 0.70, 4.2], [Vector3(-2.19, -2.7, -2.19), 0.70, 4.2]]:
		for k in 2:
			var m := MeshInstance3D.new(); var c := CylinderMesh.new(); var r: float = q[1] * (1.0 if k == 0 else 0.55); c.top_radius = r; c.bottom_radius = r * 1.9; c.height = 1.0; c.cap_top = false; c.cap_bottom = false; c.radial_segments = 32; c.rings = 4; m.mesh = c; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 20
			var s := ShaderMaterial.new(); s.shader = load("res://shaders/triebstrahl.gdshader"); s.set_shader_parameter("noise_t", nt); if k == 1: s.set_shader_parameter("aussen", Color(1.0, 0.78, 0.42))
			m.material_override = s; _nabe.add_child(m); _sm.append(s); _strahl.append([m, q[0], float(q[2]) * (1.0 if k == 0 else 0.7)])
	_schein = OmniLight3D.new(); _schein.omni_range = 34.0; _schein.light_color = Color(1.0, 0.68, 0.34); _schein.light_energy = 0.0; _schein.shadow_enabled = Look.plus(); _nabe.add_child(_schein); _schein.position = Vector3(0, -5.6, 0)
	_rauch = CPUParticles3D.new(); _rauch.emitting = false; _rauch.amount = 130 if Look.plus() else 70; _rauch.lifetime = 3.6; _rauch.lifetime_randomness = 0.35; _rauch.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING; _rauch.emission_ring_axis = Vector3.UP; _rauch.emission_ring_radius = 5.4; _rauch.emission_ring_inner_radius = 2.5; _rauch.emission_ring_height = 0.5
	_rauch.direction = Vector3.RIGHT; _rauch.spread = 180.0; _rauch.flatness = 1.0; _rauch.initial_velocity_min = 3.0; _rauch.initial_velocity_max = 11.0; _rauch.damping_min = 2.4; _rauch.damping_max = 3.6; _rauch.gravity = Vector3(0, 0.9, 0); _rauch.angle_min = -38.0; _rauch.angle_max = 38.0; _rauch.angular_velocity_min = -14.0; _rauch.angular_velocity_max = 14.0; _rauch.scale_amount_min = 0.7; _rauch.scale_amount_max = 1.5
	var cu := Curve.new(); cu.add_point(Vector2(0, 0.25)); cu.add_point(Vector2(0.35, 0.8)); cu.add_point(Vector2(1, 1.0)); _rauch.scale_amount_curve = cu; var g := Gradient.new(); g.set_color(0, Color(1.25, 0.90, 0.58, 0.0)); g.set_color(1, Color(0.36, 0.38, 0.52, 0.0)); g.add_point(0.08, Color(1.15, 0.84, 0.58, 0.80)); g.add_point(0.45, Color(0.64, 0.56, 0.60, 0.60)); _rauch.color_ramp = g
	var qm := QuadMesh.new(); qm.size = Vector2.ONE * 4.8; var rm := Fx._mat("p_rauch", false); rm.proximity_fade_enabled = Look.plus(); rm.proximity_fade_distance = 1.6; qm.material = rm; _rauch.mesh = qm; _rauch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_rauch); _rauch.position = _nabe.position + Vector3.UP * 0.6
	_funkel = CPUParticles3D.new(); _funkel.emitting = false; _funkel.amount = 150 if Look.plus() else 80; _funkel.lifetime = 1.5; _funkel.lifetime_randomness = 0.5; _funkel.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; _funkel.emission_sphere_radius = 1.6; _funkel.direction = Vector3.DOWN; _funkel.spread = 26.0; _funkel.initial_velocity_min = 9.0; _funkel.initial_velocity_max = 20.0; _funkel.gravity = Vector3(0, 2.0, 0); _funkel.damping_min = 4.0; _funkel.damping_max = 9.0
	var qf := QuadMesh.new(); qf.size = Vector2.ONE * 0.34; qf.material = Fx._mat("p_glow", true); _funkel.mesh = qf; _funkel.color = Color(2.2, 1.6, 0.8); var g2 := Gradient.new(); g2.set_color(0, Color.WHITE); g2.set_color(1, Color(1, 0.5, 0.2, 0)); _funkel.color_ramp = g2; _funkel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _nabe.add_child(_funkel); _funkel.position = Vector3(0, -4.4, 0)
func _process(dt: float) -> void:
	_t += dt; if not _ruht: _stell()
	if _stern: (_stern.material_override as StandardMaterial3D).albedo_color = Color(1.25, 0.92, 0.52) * stern_k * (0.85 + 0.15 * sin(_t * 1.1))
## Die Insel des Lichts, von unten gesehen: ein warmer Stern schraeg ueber dem Turm
func stern_an() -> void:
	if _stern: return
	_stern = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2.ONE * 30.0; _stern.mesh = q; var mt: StandardMaterial3D = Fx._mat("p_glow", true); mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; mt.disable_fog = true; _stern.material_override = mt; _stern.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_stern); _stern.position = Level.TOWER + Vector3.UP * 26.7 + STERN.normalized() * 420.0
func _stell() -> void:
	var z := Vector3(sin(_t * 41.0), sin(_t * 53.0) * 0.6, sin(_t * 47.0 + 1.0)) * 0.045 * zittern; var t := Vector3(Level.TOWER.x, 15.0, Level.TOWER.z); var x := Transform3D(Basis.from_euler(Vector3(neig.x, 0, neig.y)), t + Vector3.UP * hoehe + z) * Transform3D(Basis(), -t)
	for n: Node3D in _mit:
		if n == l._beam: n.position = x * (_mit[n] as Transform3D).origin
		else: n.global_transform = x * (_mit[n] as Transform3D)
	_nabe.global_transform = x * Transform3D(Basis(), t); for k: Kette in [l.kette, l.kette2]: k.zug(x * k.anfang() - k.anfang())
	_trieb.visible = hoehe > 0.01; _platte.visible = platte_k > 0.0; _platte.position = Vector3(t.x, lerpf(13.7, 15.06, platte_k), t.z)
	for i in 4:
		_schlitz[i].visible = schlitz_k > 0.0; _schlitz[i].position.x = -0.30 * (1.0 - schlitz_k)
		flossen[i].visible = aus[i] > 0.0; flossen[i].position = Vector3(-4.0 * (1.0 - aus[i]), float(flossen[i].get_meta("y")), 0)
	var an := schub > 0.01; _rauch.emitting = schub > 0.25; _rauch.speed_scale = 1.0; _funkel.emitting = schub > 0.35; _schein.visible = an; _schein.light_energy = schub * (9.0 + 1.2 * sin(_t * 7.0) * sin(_t * 4.3))
	for i in _strahl.size():
		var q: Array = _strahl[i]; var h: float = float(q[2]) * (0.25 + 0.75 * schub) * (1.0 + 0.05 * sin(_t * 9.0 + i)); (q[0] as Node3D).visible = an; (q[0] as Node3D).scale = Vector3(1, h, 1); (q[0] as Node3D).position = (q[1] as Vector3) + Vector3.DOWN * h * 0.5; _sm[i].set_shader_parameter("kraft", schub * 2.3)
## So steht er seit dem ersten Startversuch da: drei Flossen draussen, an der vierten wird gebaut
func baustelle() -> void:
	hoehe = 0.0; neig = Vector2.ZERO; zittern = 0.0; schub = 0.0; platte_k = 1.0; schlitz_k = 1.0
	for i in 4: aus[i] = 0.0 if i == AB else 1.0
	flossen[AB].rotation = Vector3.ZERO; stern_k = 1.0; stern_an()
	_stell(); _ruht = true; maehen(6.5); if not _bau.is_empty(): return
	var a := deg_to_rad(WINKEL[AB])
	for q: Array in [["geruest", Vector3(Level.TOWER.x + sin(a) * 5.375, 15.0, Level.TOWER.z + cos(a) * 5.375), a + PI, false], ["flosse_bock", Vector3(-12.8, 15, -134.2), PI / 2, true], ["lichttank", Vector3(6.2, 15, -140.2), 0.54, true], ["bauplan", Vector3(4.3, 15, -136.9), 0.05, true], ["werkzeug", Vector3(-8.9, 15, -130.9), 0.7, true]]:
		var n := Ent.glb(q[0]); add_child(n); n.position = l.boden_an(q[1]) - Vector3.UP * 0.02 if q[3] else q[1]; n.rotation.y = q[2]; _bau.append(n)
var _kurz: Array = []
## Gras, das nur der Kamera im Weg stand, steht hinterher wieder da
func nachwachsen() -> void:
	for q: Array in _kurz: (q[0] as MultiMesh).set_instance_transform(q[1], q[2])
	_kurz.clear()
## Auf und neben der Startplatte waechst kein Gras mehr
func maehen(r: float, t := Level.TOWER, kurz := false) -> void:
	for n in l.get_children():
		var g := n as MultiMeshInstance3D; if g == null or g.multimesh == null or not g.multimesh.use_custom_data: continue
		if Vector2(g.position.x - t.x, g.position.z - t.z).length() > r + 14.0: continue
		for i in g.multimesh.instance_count:
			var x := g.multimesh.get_instance_transform(i); var o := g.position + x.origin
			if Vector2(o.x - t.x, o.z - t.z).length() > r: continue
			if kurz: _kurz.append([g.multimesh, i, x])
			g.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), x.origin + Vector3.DOWN * 2.0))
