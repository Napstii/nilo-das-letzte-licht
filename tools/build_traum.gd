extends "res://tools/build_cyber.gd"
## Baut scenes/traum.scn. Aufruf: godot --headless --fixed-fps 60 --path . res://tools/build_traum.tscn

func umgebung() -> void:
	super(); var pm := ((lvl.get_node("Umgebung") as WorldEnvironment).environment.sky.sky_material as ShaderMaterial); pm.shader = load("res://shaders/himmel_traum.gdshader"); pm.set_shader_parameter("wolken_t", load("res://assets/textures/wolken_pano.png"))
func build() -> void:
	rng.seed = 91; lvl = Node3D.new(); lvl.name = "Traum"; lvl.set_script(load("res://scripts/traum.gd")); umgebung()
	var ms: Array = []
	for i in 4: var gl := glb("gelaende_traum%d" % i, Vector3.ZERO); gl.name = "Gelaende%d" % i; for m: MeshInstance3D in gl.find_children("*", "MeshInstance3D", true, false): ms.append([m, m.position])
	belegt.clear()
	bo = Boden.aus(ms, -176, -188, 184, 156); print("boden ", ResourceSaver.save(bo, "res://assets/welt/boden_traum.res", ResourceSaver.FLAG_COMPRESS)); lvl.set("boden", load("res://assets/welt/boden_traum.res"))
	ballen(); ufer()
	ent(Nilo.new(), "Nilo", g(0, 118, 0.05)); glb("boat", Vector3(4, 4.6, 140), 0, 1.6).name = "Boot"
	lvl.set_meta("wege", wege); lvl.set_meta("ringe", ringe); var ps := PackedScene.new(); var er := ps.pack(lvl); print("pack ", er); print("save ", ResourceSaver.save(ps, "res://scenes/traum.scn", ResourceSaver.FLAG_COMPRESS)); get_tree().quit()

## Wolkenballen unter den Inseln, kachelweise zusammengefasst
func ballen() -> void:
	var p: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://level/traum.json")); var k := {}
	for b: Array in p.ballen:
		var key := Vector3i(floori(b[0] / 44.0), floori(b[2] / 44.0), int(b[5])); if not k.has(key): k[key] = PackedFloat32Array()
		var t := Transform3D(Basis(Vector3.UP, b[4]).scaled(Vector3(1.0, 0.86, 1.0) * b[3]), Vector3(b[0] - key.x * 44.0, b[1], b[2] - key.y * 44.0)); for r in 3: k[key].append_array([t.basis.x[r], t.basis.y[r], t.basis.z[r], t.origin[r]])
	for key: Vector3i in k: var m := Deko.new(); m.form = Welt.netz_von("ballen%d" % key.z); m.lagen = k[key]; m.position = Vector3(key.x * 44.0, 0, key.y * 44.0); m.name = "Ballen"; m.material_override = load("res://assets/materials/wolke.tres"); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; own(m)

const STERN := "stern"; const TAG := "tag"
func nplatte(art: String, p: Vector3, yaw := 0.0, extra := {}) -> Array: ent(s(Nachtplatte.new(), {"art": art}.merged(extra, true)), "Nachtplatte", p, yaw); return [p.x, p.y, p.z, "takt"]
## Tritt aus Wolke, die von selbst schwebt
func wolke(x: float, yy: float, z: float, yaw := 0.0, gross := false) -> Array:
	glb("wolkentritt1" if gross else "wolkentritt0", Vector3(x, yy, z), yaw); var b := StaticBody3D.new(); b.add_to_group("glatt", true); ent(b, "Wolkenkoerper", Vector3(x, yy, z)); var c := CollisionShape3D.new(); var q := CylinderShape3D.new(); q.radius = 1.95 if gross else 1.42; q.height = 0.5; c.shape = q; c.position.y = -0.27; own(c, b); return [x, yy, z]
func lampe(x: float, z: float, yaw := 0.0) -> void: glatt(glb("nachtlampe%d" % rng.randi_range(0, 2), g(x, z), yaw))
func ufer() -> void:
	# Strasse vom Boot zum Markt, Betten als Haeuser
	voll("traumhaus0", -13.0, 99.0, 90); voll("traumhaus1", -14.4, 88.4, 62); voll("traumhaus2", 12.4, 71.6, -90); voll("traumhaus0", -28.4, 84.6, 165); voll("traumhaus1", -8.8, 71.0, 90); voll("traumhaus2", 33.6, 85.6, 185)
	ent(s(Laden.new(), {"bude": "laden_traum", "form": 20, "wer": "Oma Plumeau", "hut": "schlafmuetze", "hut_y": 1.127, "topf": "flickenkorb", "theke": Vector3(0.0, 1.17, 1.33), "platz": Vector3(-0.9, 0.29, 0.15), "staender": "muetzenstaender", "lampe": Vector3(0, 2.75, 0.4), "hell": 3.2, "matte_modell": "matte_traum"}), "Laden", g(11.4, 86.4), -52)
	voll("bettbank", -3.6, 101.4, 90); voll("bettbank", 4.6, 98.6, -90); voll("bettbank", 6.0, 78.6, -100); voll("bettbank", 29.0, 73.6, 200); voll("wegweiser_ufer", 4.4, 93.8, 0)
	for q: Array in [[3.6, 113.4], [-4.4, 106.4], [5.4, 90.2], [-4.6, 93.0], [5.0, 74.4], [-2.6, 62.0], [4.4, 50.0], [-15.6, 78.0], [-29.0, 71.8], [20.0, 90.6], [36.0, 80.4], [-24.8, 94.6]]: lampe(q[0], q[1], rng.randf() * 360)
	laterne("Ankunft", "Kissenufer", g(-3.4, 112.6), PI * 0.5); laterne("Nachtbruecke", "Westufer", g(-41.0, 98.4), -PI * 0.5); laterne("Nadel", "Nähstube", g(14.4, 50.0), PI)
	volk("Koernchen", 19, "Herr Körnchen", "koernchen", 2.6, 110.4, 200); volk("Nr48", 18, "Nummer 48", "nr48", -2.8, 120.6, 60); volk("Kuno", 21, "Kuno Wecker", "kuno", -5.2, 84.8, 50)
	volk("Lotte", 23, "Lotte", "lotte", 9.4, 98.6, -60, 0.9); volk("Lina", 24, "Lina", "lina", 9.0, 100.4, -110, 0.9)
	# Kiste des Sandmanns auf der Matratze im Westen
	glatt(glb("sandkiste", g(-32.4, 101.0), 100)); ent(s(AufsatzFund.new(), {"id": "schirm"}), "Fund", g(-30.4, 101.2, 0.6))
	for q: Array in [["kissen2", -35.6, 97.0, 30], ["garnrolle1", -36.4, 104.6, 70], ["nadelkissen", -27.0, 106.0, 0]]: voll(q[0], q[1], q[2], q[3])
	# 1 Kissenberg: um den Stapel herum hinauf, die Kissen halten nur kurz
	var t := g(-17.0, 57.0); glatt(glb("erbsenturm", t, 20)); var w: Array = [[t.x + 4.0, t.y, t.z + 4.0]]; var n := 9
	for i in n:
		var a := deg_to_rad(20.0 + 48.0 + i * 52.0); var r := 3.62 + 0.35 * absf(sin(a - deg_to_rad(20.0))); var p := t + Vector3(sin(a) * (r + 0.75), 1.55 + i * 1.46, cos(a) * (r + 0.75)); ent(s(Kissentritt.new(), {"form": i % 5}), "Kissentritt", p, rad_to_deg(a)); w.append([p.x, p.y, p.z])
	w.append([t.x, t.y + 13.8, t.z]); weg("ufer1", w); licht("ufer1", t + Vector3(0, 15.2, 0))
	voll("kissen0", -10.4, 62.8, 15); voll("kissen3", -22.6, 63.6, 60); voll("kissen4", -24.4, 53.4, 100)
	# 2 Die erste Nacht: Sternplatten bis zur kleinen Insel
	w = [[-46.0, 5.0, 101.0]]; w.append(nplatte(STERN, Vector3(-51.0, 5.7, 104.0), 20)); w.append(nplatte(STERN, Vector3(-56.0, 6.4, 107.6), 50)); w.append(nplatte(STERN, Vector3(-61.0, 7.0, 105.0), 0)); w.append(wolke(-66.2, 7.4, 101.6, 40)); w.append(nplatte(STERN, Vector3(-71.0, 8.2, 104.6), 30)); w.append(nplatte(STERN, Vector3(-73.6, 8.6, 109.6), 70)); w.append([-72, 7, 114]); weg("ufer2", w)
	licht("ufer2", g(-73.0, 122.6, 1.3)); voll("knopfstapel", -78.0, 121.0, 40); voll("garnrolle2", -67.0, 125.6, 200); voll("kissen1", -76.0, 126.6, 10); lampe(-66.4, 117.6)
	# 3, 4 Kissenschlacht
	ent(Kissenschlacht.new(), "Kissenschlacht", g(19.6, 106.0), -90); licht("ufer3", g(10.6, 106.0, 1.5), "schlacht"); licht("ufer4", g(10.6, 109.4, 1.5), "schlacht_alle")
	# 5 Nadelritt
	naht()
	# Kissen und Nadelkissen als Spielplatz, Kruemelkram am Rand
	for q: Array in [["kissen1", 38.0, 97.0, 20], ["kissen0", 40.0, 94.6, 70], ["wollknaeuel1", 25.0, 60.0, 0], ["garnrolle0", 23.4, 55.0, 130], ["knopfstapel", 9.4, 46.6, 0], ["kissen4", -38.0, 84.0, 50], ["kissen2", -4.0, 124.6, 0], ["nadelkissen", 8.4, 62.6, 30]]: voll(q[0], q[1], q[2], q[3])
	ent(Klingler.new(), "Klingler", g(24.0, 78.0, 0.1)); ent(Klingler.new(), "Klingler", g(-26.0, 74.0, 0.1)); ent(Bettwanze.new(), "Bettwanze", g(14.0, 60.0, 0.1)); ent(Bettwanze.new(), "Bettwanze", g(-34.0, 78.0, 0.1)); ent(Bettwanze.new(), "Bettwanze", g(-9.0, 50.0, 0.1))
	for q: Array in [[-9.6, 106.0], [31.0, 97.6], [-32.0, 90.6], [6.6, 55.6]]: kiste(q[0], q[1])
	line(Vector2(0.4, 108), Vector2(0.2, 96), 5); line(Vector2(-10, 85), Vector2(-26, 77.6), 5); line(Vector2(10, 91), Vector2(26, 88), 5); line(Vector2(1.4, 78), Vector2(0.4, 58), 7)
## Die Nadel naeht vom Ufer in einem Bogen hinaus und zurueck zum Garnrollenturm. Laken haengen zwischen Pfosten, die auf Wolken stehen
const NAHT := [Vector3(17.0, 6.0, 52.0), Vector3(20.0, 6.9, 42.0), Vector3(30.0, 8.6, 30.0), Vector3(46.0, 10.4, 21.0), Vector3(58.0, 11.8, 30.0), Vector3(56.0, 13.0, 45.0), Vector3(46.0, 14.4, 52.0), Vector3(37.0, 15.4, 52.6)]
func naht() -> void:
	var nr := Nadelritt.new(); var b: Array[Vector3] = []; b.assign(NAHT); ent(s(nr, {"bahn": b}), "Nadelritt", Vector3.ZERO)
	var c := Curve3D.new(); c.bake_interval = 0.25; for i in b.size(): var v := (b[mini(i + 1, b.size() - 1)] - b[maxi(i - 1, 0)]) / 6.0; c.add_point(b[i], -v, v)
	var L := c.get_baked_length(); print("Naht %.1f m" % L); var k := 0
	for q: Array in [[27.0, 0], [42.0, 0], [54.0, 1], [66.0, 0], [77.0, 1], [87.0, 0]]:
		var m := c.sample_baked(q[0]); var f := (c.sample_baked(q[0] + 0.6) - c.sample_baked(q[0] - 0.6)).normalized(); var yaw := rad_to_deg(atan2(f.x, f.z)); var r := Basis(Vector3.UP, deg_to_rad(yaw)) * Vector3.RIGHT; var oben := m.y + (1.75 if q[1] == 0 else 3.55)
		for si in [-1, 1]: var p: Vector3 = Vector3(m.x, oben - 4.38, m.z) + r * si * 2.35; glb("wolkentritt1", p + Vector3.UP * 0.02, rng.randf() * 360, 0.85); glatt(glb("leinenpfosten", p, yaw + 90))
		seil(Vector3(m.x, oben, m.z) - r * 2.35, Vector3(m.x, oben, m.z) + r * 2.35, 0.035, "d_drillich")
		if q[1] == 0: glb("laken%d" % (k % 4), Vector3(m.x, oben - 0.04, m.z), yaw); var kb := StaticBody3D.new(); kb.add_to_group("glatt", true); ent(kb, "Lakenkoerper", Vector3(m.x, oben - 1.2, m.z), yaw); kasten(kb, Vector3(3.4, 2.3, 0.14), Vector3.ZERO); k += 1
		else: var kb := StaticBody3D.new(); kb.add_to_group("glatt", true); ent(kb, "Leinenkoerper", Vector3(m.x, oben - 0.3, m.z), yaw); kasten(kb, Vector3(4.4, 0.75, 0.14), Vector3.ZERO); for i in 5: glb("klammer%d" % (i % 3), Vector3(m.x, oben + 0.02, m.z) + r * (-1.4 + i * 0.7), yaw)
	var t := g(31.4, 53.6); for i in 4: glatt(glb("garnrolle%d" % (i % 3), t + Vector3.UP * i * 3.0, i * 95.0, 1.5))
	licht("ufer5", t + Vector3.UP * 13.4)
