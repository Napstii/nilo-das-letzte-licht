extends Node
## Baut scenes/level_01.tscn aus dem Levelplan. Aufruf: godot --headless --path . res://tools/build_level.tscn

var lvl: Node3D
var isl: Dictionary = {}
var rng := RandomNumberGenerator.new()

func _ready() -> void: build.call_deferred()
func own(n: Node, p: Node = lvl) -> Node: p.add_child(n, true); n.owner = lvl; return n
func glb(name: String, pos: Vector3, yaw := 0.0, sc := 1.0, p: Node = lvl) -> Node3D:
	var n := (load("res://assets/models/%s.glb" % name) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node3D; n.position = pos; n.rotation.y = deg_to_rad(yaw); n.scale = Vector3.ONE * sc; own(n, p)
	if KOERPER.has(name): festige(n, name)
	return n
## Modelle ohne eigenen Koerper bekommen hier einen: [Art, duenn]. Duenn heisst: die Kamera schaut daran vorbei, und niemand springt daran hoch
const KOERPER := {"boat": ["genau", false], "eimer": ["genau", false], "zaun": ["huelle", true], "fence": ["huelle", true], "kandis": ["huelle", false], "erdbeere": ["huelle", false], "sahne": ["huelle", false], "wolke": ["huelle", false], "barrel": ["huelle", false], "rock0": ["huelle", false], "rock1": ["huelle", false], "rock2": ["huelle", false], "elefant": ["netz", false], "seeloewe": ["netz", false], "zylinder": ["netz", false]}
var _formen := {}
func form(name: String, art: String) -> Shape3D:
	if _formen.has(name): return _formen[name]
	var src := (load("res://assets/models/%s.glb" % name) as PackedScene).instantiate(); var v: PackedVector3Array = []; var f: PackedVector3Array = []
	for m: MeshInstance3D in src.find_children("*", "MeshInstance3D", true, false):
		for q in m.mesh.get_faces(): f.append(m.transform * q)
	src.free(); var e: Shape3D
	if art == "genau":
		for i in range(0, f.size(), 3): if maxf(f[i].y, maxf(f[i + 1].y, f[i + 2].y)) < 1.2: v.append_array(f.slice(i, i + 3))      # ohne Buegel, Seil und Laterne
		e = ConcavePolygonShape3D.new(); e.set_faces(v); e.backface_collision = true
	elif art.begins_with("netz"): e = ConcavePolygonShape3D.new(); e.backface_collision = true; e.data = f
	else:
		if art == "kopf":                                                # nur Kugel oder Scheibe, nicht der Stiel
			for i in range(0, f.size(), 3): if Vector2(f[i].x, f[i].z).length() > 0.34: v.append_array(f.slice(i, i + 3))
		var am := ArrayMesh.new(); var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v if art == "kopf" else f; am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); e = am.create_convex_shape(true, true)
	_formen[name] = e; return e
func festige(n: Node3D, name: String) -> void:
	var b := StaticBody3D.new(); b.name = "Fest"; if KOERPER[name][1]: b.add_to_group("duenn", true)
	own(b, n); var c := CollisionShape3D.new(); c.shape = form(name, KOERPER[name][0]); own(c, b)
func ent(n: Node3D, name: String, pos: Vector3, yaw := 0.0) -> Node3D: n.name = name; n.position = pos; n.rotation.y = deg_to_rad(yaw); own(n); return n
func y(x: float, z: float, fallback := 0.0) -> float:
	var best := -99.0
	for k: String in isl:
		var o: Vector3 = isl[k].o; var f: PackedVector3Array = isl[k].f; var p := Vector2(x - o.x, z - o.z)
		for i in range(0, f.size(), 3):
			var a := f[i]; var b := f[i + 1]; var c := f[i + 2]; var d := (b.z - c.z) * (a.x - c.x) + (c.x - b.x) * (a.z - c.z); if absf(d) < 1e-6: continue
			var u := ((b.z - c.z) * (p.x - c.x) + (c.x - b.x) * (p.y - c.z)) / d; var v := ((c.z - a.z) * (p.x - c.x) + (a.x - c.x) * (p.y - c.z)) / d
			if u >= -0.001 and v >= -0.001 and u + v <= 1.001: best = maxf(best, o.y + u * a.y + v * b.y + (1 - u - v) * c.y)
	if best < -50: push_error("Kein Boden bei %s, %s" % [x, z]); return fallback
	return best
func g(x: float, z: float, up := 0.0) -> Vector3: return Vector3(x, y(x, z) + up, z)
func coins(pts: Array) -> void: for p: Vector3 in pts: ent(Coin.new(), "Knopf", p)
func line(a: Vector2, b: Vector2, n: int) -> void: for i in n: var q := a.lerp(b, float(i) / maxf(n - 1, 1)); coins([g(q.x, q.y, 0.75)])
func arc(a: Vector3, b: Vector3, h: float, n: int) -> void: for i in n: var k := (i + 1.0) / (n + 1.0); coins([a.lerp(b, k) + Vector3.UP * (h * 4 * k * (1 - k) + 0.8)])
func tree(k: int, x: float, z: float, s := 1.0) -> void:
	var p := g(x, z); glb("tree%d" % k, p, rng.randf() * 360, s); var b := StaticBody3D.new(); b.position = p; b.add_to_group("duenn", true); own(b); var c := CollisionShape3D.new(); var sh := CylinderShape3D.new(); sh.radius = 0.26 * s; sh.height = 3.0; c.shape = sh; c.position.y = 1.5; own(c, b)
func rock(k: int, x: float, z: float, s := 1.0) -> void:
	var p := g(x, z); glb("rock%d" % k, p, rng.randf() * 360, s)
func plat(n: ButtonPlatform, name: String, p: Vector3) -> void: ent(n, name, p)
func sgn(x: float, z: float, yaw: float, t: String) -> void: var s := HintSign.new(); s.text = t; ent(s, "Schild", g(x, z), yaw)

func kasten(b: Node3D, size: Vector3, pos: Vector3) -> void: var c := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = size; c.shape = sh; c.position = pos; own(c, b)
func lat(name: String, x: float, z: float, ort: String, face := PI) -> void: var c := Checkpoint.new(); c.ort = ort; c.face = face; ent(c, name, g(x, z))

func umgebung() -> void:
	# Licht und Himmel
	var we := WorldEnvironment.new(); we.name = "Umgebung"; var e := Environment.new(); e.background_mode = Environment.BG_SKY; var sky := Sky.new(); var pm := ShaderMaterial.new(); pm.shader = load("res://shaders/sky.gdshader"); pm.set_shader_parameter("pano", load("res://assets/textures/sky.hdr")); sky.sky_material = pm; sky.radiance_size = Sky.RADIANCE_SIZE_128; sky.process_mode = Sky.PROCESS_MODE_QUALITY; e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; e.ambient_light_energy = 0.85; e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.tonemap_exposure = 1.12; e.glow_enabled = true; e.glow_intensity = 0.55; e.glow_bloom = 0.04; e.glow_hdr_threshold = 1.05; e.fog_enabled = true; e.fog_light_color = Color(0.70, 0.76, 0.82); e.fog_density = 0.0017; e.fog_sun_scatter = 0.12; e.fog_sky_affect = 0.0; e.fog_aerial_perspective = 0.35; e.adjustment_enabled = true; e.adjustment_saturation = 1.16; e.adjustment_contrast = 1.06; we.environment = e; own(we)
	var s := DirectionalLight3D.new(); s.name = "Sonne"; s.basis = Basis.looking_at(-Level.SUN_DIR.normalized(), Vector3.UP); s.light_color = Color(1.0, 0.89, 0.72); s.light_energy = 1.75; s.light_angular_distance = 0.6; s.shadow_enabled = true; s.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; s.directional_shadow_split_1 = 0.28; s.directional_shadow_max_distance = 52; s.shadow_bias = 0.04; s.shadow_normal_bias = 1.4; s.shadow_blur = 1.3; own(s)

func build() -> void:
	rng.seed = 11; lvl = Node3D.new(); lvl.name = "Level01"; lvl.set_script(load("res://scripts/level.gd"))
	var L: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://level/layout.json"))
	umgebung()
	var sea := MeshInstance3D.new(); sea.name = "Meer"; var pl := PlaneMesh.new(); pl.size = Vector2(1800, 1800); pl.subdivide_depth = 24; pl.subdivide_width = 24; sea.mesh = pl; sea.position = Vector3(10, 0, -66); sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var wm := ShaderMaterial.new(); wm.shader = load("res://shaders/water.gdshader"); wm.set_shader_parameter("wn", load("res://assets/textures/water_n.png")); wm.set_shader_parameter("shore", load("res://assets/textures/shore.png")); wm.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); sea.material_override = wm; own(sea)
	var gi := Node3D.new(); gi.name = "Inseln"; own(gi)
	var ms: Array = []
	for i: Dictionary in L.islands:
		var n := glb("island_" + i.name, Vector3(i.x, i.y, i.z), 0, 1, gi); var mi := n.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D; ms.append([mi, Vector3(i.x, i.y, i.z)]); var a := mi.mesh.surface_get_arrays(0); var v: PackedVector3Array = a[0]; var f: PackedVector3Array = []
		for k: int in a[Mesh.ARRAY_INDEX]: f.append(v[k])
		var up: PackedVector3Array = []
		for k in range(0, f.size(), 3): if (f[k + 2] - f[k]).cross(f[k + 1] - f[k]).normalized().y > 0.6 and f[k].y > -1.5: up.append_array(f.slice(k, k + 3))
		isl[i.name] = {"o": Vector3(i.x, i.y, i.z), "f": up}
	ent(Nilo.new(), "Nilo", g(0.3, 10.5, 0.05))

	# 1 STRAND
	glb("boat", g(-6.5, 9.5, -0.15), 118).rotation.z = 0.28
	for q: Array in [[0, -8, 1, 1.1], [1, 10, -3.5, 1.0], [2, -9, -2.5, 1.3], [0, 9, 9, 0.8]]: rock(q[0], q[1], q[2], q[3])
	tree(0, -5.5, 0.5, 1.0); tree(2, 6.5, -1.0, 1.1); glb("barrel", g(-4.2, 8.0), 20); glb("barrel", g(-3.4, 8.9), 80); glb("spool", g(7.0, 5.0), 30, 0.9); glb("bush", g(-3.0, -2.0), 10, 1.4)
	sgn(2.6, 6.2, 12, "Links laufen, rechts umschauen.\nDer große Knopf ist zum Springen.|WASD zum Laufen, Maus zum Umschauen.\nLeertaste zum Springen.|{ls} zum Laufen, {rs} zum Umschauen.\n{jump} zum Springen."); sgn(-2.4, -6.0, -10, "Drück in der Luft noch mal {jump}\nund halt gedrückt, um zu schweben.")
	line(Vector2(0.2, 5), Vector2(0.6, -4), 6)
	for q: Vector2 in [Vector2(5, 7.5), Vector2(-7.5, 4), Vector2(8, 2)]: ent(Gull.new(), "Moewe", g(q.x, q.y), rng.randf() * 360)
	glb("block0", Vector3(0.2, -0.8, -11.6), 8); arc(Vector3(0.2, 1.4, -12.4), Vector3(-0.8, 3.0, -18.8), 0.7, 4); coins([Vector3(0.2, 2.0, -11.6)])

	# 2 WIESE + HUEGEL
	for q: Array in [[0, -14, -26, 1.1], [1, -13.5, -33, 1.1], [0, 12, -24.5, 1.0], [2, 7.5, -41.5, 1.2], [1, 3, -42.5, 1.0], [2, -5, -21, 1.0], [0, 9.5, -40.8, 0.9], [1, -10.5, -40, 0.75]]: tree(q[0], q[1], q[2], q[3])
	for q: Array in [[0, 14.5, -31, 1.0], [2, -8, -24, 0.9], [1, 5, -37.5, 1.3], [0, -15.5, -29.5, 1.2]]: rock(q[0], q[1], q[2], q[3])
	for q: Array in [[9, -26, 1.3], [-11, -28, 1.2], [1.5, -40, 1.4], [16, -35.5, 1.1], [-2, -44, 1.2]]: glb("bush", g(q[0], q[1]), rng.randf() * 360, q[2])
	glb("domino", g(4.5, -22), -30); glb("domino", g(6.2, -22.9), -22); glb("domino", g(8.0, -23.4), -12); glb("spool", g(-12.4, -25.2), 0, 1.0)
	for x in 2: glb("fence", g(12.5 + x * 1.9, -26.4 + x * 0.5), -14)
	lat("Laterne1", -1.8, -20.5, "Wiese"); sgn(3.0, -23.6, 14, "Drück {throw}, um Funke auf die Grummel zu werfen.\nDann wird ihnen schwindelig und du kannst draufspringen."); sgn(6.6, -30.2, -30, "Spring beim Laufen dreimal direkt hintereinander.\nDer dritte Sprung geht besonders hoch."); sgn(-3.4, -28.6, -18, "Drück {map}, um die Karte zu öffnen.\nDort kannst du zu jeder brennenden Laterne reisen.")
	line(Vector2(-0.5, -23), Vector2(-1.8, -28), 5); line(Vector2(3, -30), Vector2(13, -37), 7)
	for q: Array in [[5.5, -27.5], [9, -32.5]]: ent(Grummel.new(), "Grummel", g(q[0], q[1], 0.1))
	for q: Array in [[-6.5, -28.2], [-7.6, -28.0], [13.8, -28.0]]: ent(Crate.new(), "Kiste", g(q[0], q[1]), rng.randf_range(-15, 15))
	glb("block2", g(1.3, -34.6, -0.35), 20, 0.85); glb("block3", g(-5.0, -30.2, -0.2), -12, 0.75); var it := MemoryItem.new(); it.index = 0; ent(it, "Sache1", g(-9.0, -38.2, 1.0)); ent(Grummel.new(), "Grummel", g(-7, -35.5, 0.1)).set("roam", 2.0); coins([g(-10.5, -35, 0.8), g(-11.5, -36.5, 0.8), g(-6.0, -40, 0.8)])

	# Klotzturm: nur mit dem dritten Sprung zu schaffen
	var kt := g(15.2, -39.0, -0.12); for q: Array in [["block1", 0.0, 34], ["block0", 1.99, 27]]: glb(q[0], kt + Vector3.UP * q[1], q[2]).add_to_group("glatt", true)
	coins([kt + Vector3(0, 4.9, 0)])

	# 3 MUEHLE
	var mp := MovingPlatform.new(); mp.travel = Vector3(8.4, -0.6, -2.6); mp.period = 7.5; ent(mp, "Plattform1", Vector3(19.5, 6.7, -40.9)); arc(Vector3(19.5, 7.0, -40.9), Vector3(28, 6.4, -43.5), 0.4, 3)
	glb("mill", g(42.5, -52.5), -38); lat("Laterne2", 31.6, -46.6, "Mühle", 2.4); tree(2, 33.5, -55, 1.0); tree(0, 44.5, -45.5, 0.9); rock(1, 47, -50, 1.1); glb("bush", g(36, -57), 0, 1.3)
	var bw := g(35.2, -48.2); glb("buecher", bw, -45); var bk := StaticBody3D.new(); bk.name = "Buecherwand"; bk.position = bw; bk.rotation.y = deg_to_rad(-45); own(bk)
	for sx: float in [-1.0, 1.0]: kasten(bk, Vector3(10.6, 6.9, 1.85), Vector3(sx * 6.50, 2.9, 0))
	kasten(bk, Vector3(2.8, 5.2, 1.85), Vector3(0, 3.54, 0)); kasten(bk, Vector3(2.5, 0.28, 2.3), Vector3(0, -0.12, 0))
	line(Vector2(33.4, -46.4), Vector2(34.1, -47.1), 2); line(Vector2(36.5, -49.5), Vector2(38.6, -51.6), 3); ent(Grummel.new(), "Grummel", g(37.4, -56.0, 0.1))
	for q: Array in [[34.4, -54.4], [35.5, -54.9], [34.8, -55.8]]: ent(Crate.new(), "Kiste", g(q[0], q[1]), rng.randf_range(-20, 20))
	sgn(35.7, -45.3, -35, "Drück beim Laufen {pound}, um zu rutschen.\nSo kommst du unter niedrigen Hindernissen durch."); sgn(37.2, -53.2, -30, "Spring und drück in der Luft {pound}, um zu stampfen.\nSo kannst du den roten Knopf drücken."); var dk := Schalter.new(); dk.model = "druckknopf"; ent(dk, "Knopf_Feder", g(39.6, -54.4)); var sp := SpringPad.new(); sp.height = 9.6; ent(sp, "Feder1", g(44.2, -57.0))
	for i in 4: coins([Vector3(44.6 + i * 0.7, y(44.2, -57) + 3.6 + i * 1.9, -57.6 - i * 0.9)])

	# 4 NADEL -> Bleistift
	glb("block0", g(53.2, -67.2, -0.15), 24); glb("spool", g(50.9, -67.7, -0.05), 0, 1.0); it = MemoryItem.new(); it.index = 1; ent(it, "Sache2", g(53.2, -67.2, 2.85)); tree(1, 54.6, -63.8, 0.7); lat("Laterne3", 49.6, -64.2, "Nadel", -2.4)
	var pa := g(48.2, -68.4); var pb := g(36.3, -80.5); var d := pb - pa; var pn := glb("pencil", (pa + pb) / 2 + Vector3.UP * 0.02, rad_to_deg(atan2(-d.x, -d.z)) , 1.0); pn.rotation.x = atan2(d.y, Vector2(d.x, d.z).length()); pn.scale = Vector3.ONE * ((d.length() + 1.6) / 9.4)
	for i in 5: coins([pa.lerp(pb, 0.14 + i * 0.18) + Vector3.UP * 0.85])

	# 5 RUINEN
	glb("ruin_arch", g(31.5, -81.0, -0.1), -40, 1.15); glb("ruin_pillar", g(27.5, -78.2, -0.1)); glb("ruin_pillar", g(34.5, -87, -0.1), 30, 0.9); glb("ruin_low", g(29, -92, -0.1), 25); glb("ruin_low", g(18, -76.5, -0.1), 170); glb("ruin_block", g(24.5, -95, -0.2), 12); glb("ruin_pillar", g(13, -95.5, -0.1), 0, 1.0); tree(0, 32.5, -91, 1.0); tree(1, 12, -79.5, 0.95); rock(2, 26.5, -88.5, 1.2); rock(0, 9.5, -84, 1.0)
	for q: Array in [[30, -85, 1.2], [15, -90.5, 1.3], [21, -97, 1.2]]: glb("bush", g(q[0], q[1]), rng.randf() * 360, q[2])
	lat("Laterne4", 33.0, -83.6, "Ruinen", -2.0); var w := g(19.4, -81.6, -0.35); glb("ruin_wall", w + Vector3(-1.75, 0, 0), 90); glb("ruin_wall", w + Vector3(1.75, 0, 0), 90); glb("ruin_block", w + Vector3(-3.4, 3.9, 0), 0, 1.0); it = MemoryItem.new(); it.index = 2; ent(it, "Sache3", w + Vector3(-3.4, 7.3, 0))
	for i in 3: coins([w + Vector3(0, 2.2 + i * 1.8, 0)])
	glb("ruin_block", w + Vector3(-3.4, 1.9, 0)); glb("ruin_block", w + Vector3(-3.4, 0, 0)); sgn(22.6, -84.6, -20, "Spring zwischen den Wänden hin und her,\num nach oben zu kommen.") # Klingel: nur von oben zu treffen
	var ks := g(11.9, -84.0, -0.1); glb("ruin_pillar", ks); glb("ruin_pillar", ks + Vector3.UP * 2.70, 40); glb("ruin_slab", ks + Vector3.UP * 5.84, 10); ent(DeskBell.new(), "Klingel", ks + Vector3.UP * 5.84)
	line(Vector2(29.0, -83.5), Vector2(23.5, -86.5), 5); line(Vector2(17, -88.4), Vector2(11.8, -89.0), 4)
	for q: Array in [[25, -84.5], [20.5, -90], [13, -86.5]]: ent(Grummel.new(), "Grummel", g(q[0], q[1], 0.1))
	for q: Array in [[27.5, -91], [28.6, -90.4], [16, -93.5]]: ent(Crate.new(), "Kiste", g(q[0], q[1]), rng.randf_range(-20, 20))
	sgn(14.6, -87.4, 25, "Lieber Nilo, wenn du über die Brücke willst,\nkletter hoch und wirf Funke auf die Klingel.   Mira"); sgn(8.6, -94.0, 40, "Drück in der Luft {throw} und lande auf Funke,\ndann springst du noch mal hoch.\nDanach kannst du auch noch schweben.")
	var ax := g(6.2, -91.8); var ez := g(-19.4, -94.8)
	var bz: Array[Vector3] = [Vector3(2.5, ax.y + 0.25, -91.9), Vector3(-1.1, ax.y + 0.35, -92.7), Vector3(-10.4, ez.y + 1.35, -93.6), Vector3(-14.6, ez.y + 0.85, -94.6)]
	for i in 4: var bp := ButtonPlatform.new(); bp.hidden_until = true; plat(bp, "Bruecke%d" % i, bz[i]); coins([bz[i] + Vector3.UP * 0.8])
	coins([Vector3(-5.6, ax.y + 3.6, -93.1)])

	# 6 KNOPFINSEL
	lat("Laterne5", -21.4, -92.6, "Knopfinsel", -1.9); it = MemoryItem.new(); it.index = 3; ent(it, "Sache4", g(-29.2, -95.6, 1.0)); ent(Grummel.new(), "Grummel", g(-26, -95.5, 0.1)).set("roam", 2.5); ent(Grummel.new(), "Grummel", g(-27.5, -98.5, 0.1)).set("roam", 2.5); tree(2, -31, -92.6, 1.0); glb("spool", g(-30.6, -98.8, -0.05), 40, 0.8); glb("block2", g(-24.6, -90.9, -0.3), 30, 0.7); rock(1, -21.6, -98.4, 0.8)
	var ra := g(-22.6, -101.2); var rb := g(-11.0, -122.2)
	for i in 6: var k := (i + 1.0) / 7.0; var bp := ButtonPlatform.new(); bp.beat = i % 2; var q := ra.lerp(rb, k) + Vector3(sin(i * 1.7) * 0.9, 0.2, 0); plat(bp, "Taktknopf%d" % i, q); coins([q + Vector3.UP * 0.85])

	# 7 LEUCHTTURM
	glb("tower", Vector3(-4, y(-4, -141.5) - 0.1, -145)).name = "Turm"; lat("Laterne6", -12.6, -124.4, "Leuchtturm"); ent(Bommel.new(), "Bommel", g(-4, -132, 0.05))
	for q: Array in [[0, -19.5, -132, 1.1], [1, 10.5, -127, 1.1], [0, 13, -137, 1.2], [2, -20.5, -141, 1.2], [1, 9.5, -149, 1.2], [2, -14.5, -150.5, 1.1]]: tree(q[0], q[1], q[2], q[3])
	for q: Array in [[0, 9.8, -127.6, 1.0], [2, -18.5, -136.5, 1.2], [1, 8, -143.5, 1.3]]: rock(q[0], q[1], q[2], q[3])
	glb("boat", g(-15.5, -144.5, 0.1), 70); glb("barrel", g(3.2, -141.8), 0); glb("barrel", g(4.1, -142.4), 50)
	for q: Array in [[4.0, -124.6], [5.2, -124.0], [-17.5, -128.5]]: ent(Crate.new(), "Kiste", g(q[0], q[1]), rng.randf_range(-20, 20))
	for q: Array in [[8.5, -124.5, 1.3], [-16, -147, 1.2], [5.6, -145.4, 1.2]]: glb("bush", g(q[0], q[1]), rng.randf() * 360, q[2])
	it = MemoryItem.new(); it.index = 4; ent(it, "Sache5", g(-9.6, -137.2, 1.0)); line(Vector2(-11, -124.5), Vector2(-6, -127), 4); glb("boat", Vector3(92, -0.12, -188), 60, 1.6).name = "Boot"
	glb("kran", g(15.0, -133.4, -0.06), 90).name = "Kran"; var ei := g(15.0, -133.4); glb("eimer", Vector3(18.4, ei.y - 0.35, -133.4), 0).name = "Eimer"; var ab := Abreise.new(); ab.raus = Vector3(-4.6, 0.9, 1.2); ab.radius = 1.0; ab.hoch = 1.4; ent(ab, "Abreise", Vector3(18.4, ei.y - 0.35, -133.4))
	var ek := StaticBody3D.new(); ek.position = Vector3(18.4, ei.y - 0.35, -133.4); own(ek); var bc := CollisionShape3D.new(); var cs := CylinderShape3D.new(); cs.radius = 0.95; cs.height = 0.2; bc.shape = cs; own(bc, ek)
	var bo := Boden.aus(ms, -40, -162, 66, 24, 0.5); ResourceSaver.save(bo, "res://assets/welt/boden_insel.res", ResourceSaver.FLAG_COMPRESS); lvl.set("boden", load("res://assets/welt/boden_insel.res"))
	var ps := PackedScene.new(); var er := ps.pack(lvl); print("pack ", er); print("save ", ResourceSaver.save(ps, "res://scenes/level_01.tscn")); get_tree().quit()
