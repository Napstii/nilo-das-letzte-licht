extends "res://tools/build_cyber.gd"
## Baut scenes/traum.scn. Aufruf: godot --headless --fixed-fps 60 --path . res://tools/build_traum.tscn

func umgebung() -> void:
	super(); var pm := ((lvl.get_node("Umgebung") as WorldEnvironment).environment.sky.sky_material as ShaderMaterial); pm.shader = load("res://shaders/himmel_traum.gdshader"); pm.set_shader_parameter("wolken_t", load("res://assets/textures/wolken_pano.png"))
func build() -> void:
	rng.seed = 91; lvl = Node3D.new(); lvl.name = "Traum"; lvl.set_script(load("res://scripts/traum.gd")); umgebung()
	var ms: Array = []
	for i in 4: var gl := glb("gelaende_traum%d" % i, Vector3.ZERO); gl.name = "Gelaende%d" % i; for m: MeshInstance3D in gl.find_children("*", "MeshInstance3D", true, false): ms.append([m, m.position])
	belegt.clear(); for q: float in [123.0, 125.4, 127.8]: belegt.append(Vector3(0.4, 2.6, q))
	for q: Array in BRUECKEN: for k in 2: var e: Vector2 = q[1 + k]; var u := ((q[2] - q[1]) as Vector2).normalized() * (-1.0 if k == 0 else 1.0); for d in 3: belegt.append(Vector3(e.x + u.x * d * 1.8, 2.3, e.y + u.y * d * 1.8))
	bo = Boden.aus(ms, -176, -188, 184, 156); print("boden ", ResourceSaver.save(bo, "res://assets/welt/boden_traum.res", ResourceSaver.FLAG_COMPRESS)); lvl.set("boden", load("res://assets/welt/boden_traum.res"))
	for q: Array in BRUECKEN: glb("bruecke_" + q[0], Vector3.ZERO).name = "Kissenbruecke_" + q[0]
	ballen(); ufer(); schafweide(); kinderzimmer(); treppenhaus(); mond(); albtraum(); himmelbett(); bewuchs(); mehr_knoepfe("traum")
	ent(Nilo.new(), "Nilo", g(0, 118, 0.05)); glatt(glb("buegelsteg", Vector3(0.4, 5.20, 125.0), 0)); glb("boat", Vector3(3.9, 4.6, 134.6), 0, 1.6).name = "Boot"; ent(s(Abreise.new(), {"raus": Vector3(-3.4, 1.5, -1.0), "radius": 1.7, "hoch": 2.2}), "Abreise", Vector3(3.9, 4.9, 134.4))
	lvl.set_meta("wege", wege); lvl.set_meta("ringe", ringe); var ps := PackedScene.new(); var er := ps.pack(lvl); print("pack ", er); print("save ", ResourceSaver.save(ps, "res://scenes/traum.scn", ResourceSaver.FLAG_COMPRESS)); get_tree().quit()

## Kissenbruecken: Modell und beide Auflager (x, z) aus blender/traum_common.py, bruecken_ende
const BRUECKEN := [["kind", Vector2(-42.9, 69.8), Vector2(-68.3, 49.3)], ["schaf", Vector2(45.2, 76.1), Vector2(71.7, 49.4)], ["treppe", Vector2(0, 37.8), Vector2(0, 0.6)], ["mond", Vector2(104.3, 2.4), Vector2(104.3, -38.6)], ["alb", Vector2(-106.6, -3.1), Vector2(-106.7, -46.0)], ["osten", Vector2(31.6, -37.9), Vector2(71.6, -62.6)], ["westen", Vector2(-30.6, -37.2), Vector2(-68.8, -63.2)]]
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
	voll("bettbank", -3.6, 101.4, 90); voll("bettbank", 4.6, 98.6, -90); voll("bettbank", 6.0, 78.6, -100); voll("bettbank", 36.4, 76.0, 250); voll("wegweiser_ufer", 4.4, 93.8, 0)
	for q: Array in [[3.6, 113.4], [-4.4, 106.4], [5.4, 90.2], [-4.6, 93.0], [5.0, 74.4], [-2.6, 62.0], [4.4, 50.0], [-15.6, 78.0], [-29.0, 71.8], [20.0, 90.6], [36.0, 80.4], [-24.8, 94.6]]: lampe(q[0], q[1], rng.randf() * 360)
	laterne("Ankunft", "Kissenufer", g(-3.4, 112.6), PI * 0.5); laterne("Nachtbruecke", "Westufer", g(-41.0, 98.4), -PI * 0.5); laterne("Nadel", "Nähstube", g(14.4, 50.0), PI)
	volk("Koernchen", 19, "Herr Körnchen", "koernchen", 2.6, 110.4, 200)
	volk("Lotte", 23, "Lotte", "lotte", 9.4, 98.6, -60, 0.9); volk("Lina", 24, "Lina", "lina", 9.0, 100.4, -110, 0.9)
	# Kiste des Sandmanns auf der Matratze im Westen
	glatt(glb("sandkiste", g(-32.4, 101.0), 100)); ent(s(AufsatzFund.new(), {"id": "schirm"}), "Fund", g(-32.4, 101.0, 0.55))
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

# ---------------------------------------------------------------- Schafweide
func schafweide() -> void:
	laterne("Weide", "Schafweide", g(77.4, 54.6), PI * 0.5); laterne("Zaehlbude", "Zählbude", g(90.6, 71.0), PI); laterne("Schlucht", "Schafschlucht", g(135.4, 56.6), PI * 0.5); laterne("Wachwolken", "Hohe Matratze", g(129.0, 20.0), PI)
	# 1, 4 Schafe zaehlen
	ent(Schafzaehlen.new(), "Schafzaehlen", g(97.0, 71.6), 180); licht("schaf1", g(93.4, 67.4, 1.5), "schafe"); licht("schaf4", g(100.6, 67.4, 1.5), "schafe_alle"); volk("Nr48", 18, "Nummer 48", "nr48", 101.6, 72.4, 200)
	# 2 Schaefchenritt: vier Reihen quer durch die Schlucht
	var a := Vector2(141.0, 59.2); var u := (Vector2(165, 73) - Vector2(106.7, 39.4)).normalized(); var w: Array = [[a.x, 9.0, a.y]]
	for i in 4:
		var q: Vector2 = a + u * (3.9 + i * 3.45); var yy: float = [7.3, 8.1, 8.9, 9.6][i]; var n := ent(s(Schafreihe.new(), {"tempo": [3.0, -3.8, 4.4, -5.0][i], "abstand": [8.0, 8.0, 12.0, 12.0][i], "schwarz": [0, 0, 3, 2][i], "weite": [12.0, 12.0, 18.0, 18.0][i]}), "Schafreihe", Vector3(q.x, yy, q.y), rad_to_deg(atan2(u.x, u.y)))
		for k in range(-4, 5): if absf(k * 4.0) <= (12.5 if i < 2 else 16.5): var t := n.transform * Vector3(k * 4.0, 0, 0); st("ballen%d" % (absi(k) % 3), t.x, yy - 1.05, t.z, k * 70.0, 1.35)
		w.append([q.x, yy + 1.8, q.y, "takt"])
	licht("schaf2", g(167.0, 75.0, 1.4)); voll("kissen3", 161.6, 78.0, 40); voll("wollknaeuel0", 171.0, 69.0, 0); lampe(168.6, 79.4)
	# 3 Wachwolken: hinauf in einer weiten Runde
	var mi := Vector2(113.6, 13.0); w = [[126.0, 13.0, 14.0]]; var n := 12; var an := deg_to_rad(80.0)
	for i in n:
		var r := 11.0 - i * 0.48; an += 2.0 * asin(2.75 / r); var p := Vector3(mi.x + sin(an) * r, 13.0 + 1.55 * (i + 1), mi.y + cos(an) * r); var art := i % 12
		if art in [3, 7]: w.append(wolke(p.x, p.y, p.z, i * 50.0, true)); continue
		if art == 6: w.append(nplatte(STERN, p, i * 40.0)); continue
		var extra := {}; if art == 4: extra = {"travel": Vector3(0, 1.8, 0), "period": 5.0}
		if art == 8: extra = {"travel": Vector3(sin(an), 0, cos(an)) * 2.4, "period": 5.5}
		if art in [5, 9, 10]: extra = {"gross": 0.8}
		ent(s(Wachwolke.new(), extra), "Wachwolke", p, rad_to_deg(an)); w.append([p.x, p.y, p.z, "takt"])
	w.append(wolke(mi.x, 13.0 + 1.55 * (n + 1), mi.y, 0, true)); weg("schaf3", w); licht("schaf3", Vector3(mi.x, 13.0 + 1.55 * (n + 1) + 1.3, mi.y))
	# Herde, Zaeune, Wolle
	for q: Array in [[76.0, 36.6], [79.4, 30.0], [118.0, 46.6], [122.6, 42.0], [88.6, 12.0], [102.0, 37.0], [126.0, 64.0], [113.0, 30.0]]: ent(s(Weideschaf.new(), {"dunkel": rng.randf() < 0.3}), "Weideschaf", g(q[0], q[1], 0.05), rng.randf() * 360)
	for i in 7: voll("wollzaun", 74.0 + i * 2.25, 41.6 - i * 0.55, 13.6)
	for q: Array in [["wollknaeuel0", 118.0, 53.0, 20], ["wollknaeuel1", 84.6, 15.0, 0], ["wollknaeuel2", 76.0, 62.0, 0], ["garnrolle1", 120.0, 69.0, 40], ["garnrolle0", 98.0, 41.0, 200], ["nadelkissen", 130.0, 36.0, 0], ["kissen1", 73.0, 31.0, 30], ["bettbank", 99.0, 49.6, 180], ["traumhaus1", 88.0, 56.0, 20]]: voll(q[0], q[1], q[2], q[3])
	for q: Array in [[84.0, 50.6], [103.0, 46.4], [121.0, 49.0], [109.6, 33.0], [105.4, 22.0], [112.0, 72.0]]: lampe(q[0], q[1], rng.randf() * 360)
	gegner_("bettwanze", 111.0, 41.0); gegner_("bettwanze", 127.0, 50.0); gegner_("wutkissen", 75.6, 23.0); gegner_("wutkissen", 118.0, 24.0); gegner_("klingler", 112.0, 52.0)
	kiste(70.6, 44.0); kiste(132.6, 62.0); line(Vector2(80, 49.6), Vector2(94, 45.4), 5); line(Vector2(106.7, 36), Vector2(106.0, 14), 6)
func gegner_(art: String, x: float, z: float) -> void: ent({"bettwanze": Bettwanze, "wutkissen": Wutkissen, "klingler": Klingler, "albtraeumchen": Albtraeumchen}[art].new(), art.capitalize(), g(x, z, 0.1))

# ---------------------------------------------------------------- Kinderzimmer
func klotzstapel(x: float, z: float, n: int, sc := 1.25) -> Array:
	var o := g(x, z); var F := ["klotz_rot", "klotz_blau", "klotz_gelb", "klotz_gruen"]
	for i in n: glb(F[(i + absi(int(x))) % 4], o + Vector3.UP * i * 1.6 * sc, rng.randf_range(-7, 7) + 90 * rng.randi_range(0, 3), sc).name = "Klotz"
	var b := StaticBody3D.new(); b.add_to_group("glatt", true); ent(b, "Klotzkoerper", o); kasten(b, Vector3(1.56 * sc, 1.6 * sc * n, 1.56 * sc), Vector3(0, 0.8 * sc * n, 0)); return [x, o.y + 1.6 * sc * n, z]
func kinderzimmer() -> void:
	laterne("Kinderzimmer", "Kinderzimmer", g(-77.0, 42.6), -PI * 0.5); laterne("Domino", "Dominosteine", g(-132.6, 43.4), PI * 0.5); laterne("Murmel", "Murmelbahn", g(-83.4, 20.0), 0.0); laterne("Mobile", "Mobile", g(-114.0, 9.4), PI)
	voll("kindwand1", -139.4, 15.4, 90); voll("kindwand0", -139.4, 31.4, 90); voll("kindwand0", -130.9, 7.0, 0)
	# 1 Mobile
	var m := Vector2(-122.5, 22.0); ent(Mobile.new(), "Mobile", g(m.x, m.y), 45); licht("kind1", g(m.x, m.y, 21.9 + 1.35))
	# 2 Dominolauf
	var P: Array[Vector2] = []; var k := Curve2D.new(); k.add_point(Vector2(-127.0, 39.6)); k.add_point(Vector2(-96.0, 39.6), Vector2.ZERO, Vector2(4.4, 0)); k.add_point(Vector2(-88.0, 31.6), Vector2(0, 4.4)); k.add_point(Vector2(-88.0, 15.0), Vector2.ZERO, Vector2(0, -3.9)); k.add_point(Vector2(-95.0, 8.0), Vector2(3.9, 0)); k.add_point(Vector2(-101.0, 8.0))
	var st_: Array = []; var H := [4, 4, 5, 5, 6, 6, 5, 5, 6, 5, 6, 6, 5, 6, 6, 5, 6, 5, 6, 6, 5, 6, 6, 6, 6, 6, 6]; var s_ := 0.0; var i := 0; var w: Array = []
	while s_ < k.get_baked_length() and i < H.size(): var q := k.sample_baked(s_); st_.append([q.x, q.y, H[i]]); w.append([q.x, 9.0 + H[i], q.y, "takt"]); s_ += 4.3 if i in [9, 15, 20] else 3.1; i += 1
	var bo_ := g(-100.0, 39.6).y; ent(s(Dominolauf.new(), {"steine": st_, "boden": bo_}), "Dominolauf", Vector3.ZERO); var e: Array = st_[-1]; w.push_front(klotzstapel(-129.9, 39.6, 1, 1.5)); voll("klotzturm0", e[0] - 3.3, e[1], 90, 1.1); licht("kind2", g(e[0] - 3.3, e[1], 6.11 + 1.3)); w.append([e[0] - 3.3, 9.0 + 6.11, e[1]]); wege["kind2"] = w; print("Domino ", st_.size())
	# 3 Murmelbahn
	ent(Murmelritt.new(), "Murmelritt", Vector3.ZERO); w = [[-88.6, 9.0, 12.0]]; for q: Array in [[-85.4, 12.4, 1], [-82.0, 13.6, 2], [-79.6, 11.0, 3], [-77.4, 8.4, 4]]: w.append(klotzstapel(q[0], q[1], q[2]))
	weg("kind3", w); licht("kind3", g(-76.6, 35.4, 1.4), "murmel"); glatt(glb("spielkiste", g(-97.0, 53.4), 190))
	# 4 Wecker auf der Flucht
	volk("Kuno", 21, "Kuno Wecker", "kuno", -80.4, 48.4, 40); ent(s(Weckerflucht.new(), {"mitte": g(-104.0, 27.0), "radius": Vector2(31, 23), "regal": [g(-83.4, 50.6, 0.0), g(-85.2, 51.2, 0.0), g(-87.0, 51.6, 0.0)]}), "Weckerflucht", g(-104.0, 27.0)); licht("kind4", g(-79.4, 45.0, 1.4), "wecker")
	# 5 Brummbert
	ent(Brummbert.new(), "Brummbert", g(-101.0, 24.5)); licht("kind5", g(-97.6, 27.4, 1.5), "brumm")
	# 6 Aufklappbuch
	ent(Aufklappbuch.new(), "Aufklappbuch", g(-112.0, 56.6), 180); licht("kind6", g(-112.0, 47.4, 1.5), "buch")
	ent(Holzbahn.new(), "Holzbahn", g(-78.5, 23.5, 0.02))
	voll("klotzbruecke", -72.6, 46.2, 52, 2.0); voll("stapelringe", -135.6, 46.0, 0); voll("stoffball", -91.4, 50.0, 30); voll("klotzturm1", -134.6, 23.0, 15, 1.1); voll("klotzturm2", -117.0, 5.0, -20, 1.2); voll("klotzturm2", -71.6, 19.0, 40); voll("buntstift0", -134.6, 27.0, 24); voll("buntstift1", -135.4, 33.6, 8); voll("buntstift2", -92.0, 1.4, 8)
	for q: Array in [[-91.0, 41.6], [-134.0, 11.0], [-75.0, 31.0], [-108.0, 3.6], [-124.0, 48.6], [-84.0, 38.6]]: lampe(q[0], q[1], rng.randf() * 360)
	gegner_("bettwanze", -116.0, 38.0); gegner_("bettwanze", -94.0, 13.6); gegner_("wutkissen", -120.0, 45.0); gegner_("wutkissen", -82.0, 34.0); kiste(-136.4, 20.0); kiste(-90.6, 46.8); kiste(-119.0, 9.0)
	line(Vector2(-74, 44), Vector2(-90, 40), 5); line(Vector2(-112, 40), Vector2(-104, 38), 4)

# ---------------------------------------------------------------- Treppenhaus
## Vier Tueren, die einfach so dastehen, zwei verdrehte Treppentuerme und in der Mitte das Metronom. Die Zimmer dahinter liegen tief unter der Welt
func treppenhaus() -> void:
	laterne("Treppenhaus", "Treppenhaus", g(4.2, -3.6), 0.0); laterne("Metronom", "Metronom", g(6.6, -23.6), 0.0)
	var mz := -36.5; var gr := g(0.0, mz).y; ent(Klapptreppe.new(), "Klapptreppe", Vector3(0, gr, mz)); licht("haus4", Vector3(0, gr + 24.0 + 1.3, mz))
	var R := [["Drehzimmer", Drehzimmer, "haus1", 0, -24.6, -27.4, 68.0, Vector3(-500, -300, 0)], ["Nadelzimmer", Drehzimmer, "haus2", 1, 23.4, -50.6, -62.0, Vector3(-500, -300, 200)], ["Endlostreppe", Endlostreppe, "haus3", 2, 24.6, -27.4, -68.0, Vector3(-500, -300, 400)], ["Kopfueber", Kopfueber, "haus5", 3, -23.4, -50.6, 62.0, Vector3(-400, -300, 600)]]
	for q: Array in R:
		var z: Node3D = q[1].new(); if q[2] in ["haus1", "haus2"]: s(z, {"plan": 0 if q[2] == "haus1" else 1})
		ent(s(z, {"gruppe": q[2]}), q[0], q[7]); var o := g(q[4], q[5]); ent(s(Traumtuer.new(), {"nr": q[3], "raum": q[0]}), "Traumtuer%d" % q[3], o, q[6]); var wo: Vector3 = q[7]
		var l: Vector3 = {"haus1": Vector3(-2, 6, 0), "haus2": Vector3(4, 4, 0), "haus3": Vector3(-0.6, 1.4, 0.3), "haus5": Vector3(-100.5, 1.5, 0.2)}[q[2]]; licht(q[2], wo + l, "treppe" if q[2] == "haus3" else ""); var b: Node = lvl.get_child(lvl.get_child_count() - 1); s(b, {"tuer": o + Vector3.UP * 1.6})
	voll("treppenturm0", -15.5, -14.0, 0, 0.85); voll("treppenturm1", 15.5, -14.0, 0, 0.85)
	# Moebel, die eigentlich in ein Treppenhaus gehoeren, nur viel zu gross
	voll("flur_kommode", -25.6, -15.4, 118, 1.7); glb("flur_blumen", g(-25.6, -15.4, 1.63 * 1.7), 40, 1.7); voll("flur_stuhl", -22.8, -10.6, 150, 1.5); voll("flur_schirme", 25.4, -17.0, 0, 1.7); voll("flur_stuhl", 23.0, -12.0, -140, 1.5); voll("flur_stuhl", 11.6, -56.0, 200, 1.5); voll("flur_schirme", -10.8, -56.6, 0, 1.5)
	for q: Array in [[5.6, -8.6], [-5.6, -8.6], [28.6, -43.0], [-28.6, -43.0], [7.4, -58.2], [-7.4, -58.2]]: lampe(q[0], q[1], rng.randf() * 360)
	gegner_("klingler", 0.0, -14.6); gegner_("klingler", 26.0, -35.0); gegner_("wutkissen", -26.6, -35.6); gegner_("bettwanze", -10.0, -6.0); gegner_("bettwanze", 9.6, -6.6)
	kiste(-28.0, -21.0); kiste(28.4, -22.4); line(Vector2(0, -2.4), Vector2(0, -16.0), 6); line(Vector2(-29.0, -38.4), Vector2(-21.0, -36.4), 4); line(Vector2(29.0, -38.4), Vector2(21.0, -36.4), 4)
## Mondwerft: Anton flickt Sterne, der grosse Mond haengt zwischen zwei Tuermen
func mond() -> void:
	laterne("Mondwerft", "Mondwerft", g(100.6, -43.6), 0.0); laterne("Mondgeruest", "Mondgerüst", g(108.2, -66.4), 0.3)
	var M := Vector3(104, 37, -84); glatt(glb("mondturm1", Vector3(91.3, 18, -84), 0)); glatt(glb("mondturm0", Vector3(116.7, 20, -84), 180)); belegt.append(Vector3(91.3, 3.4, -84.0)); belegt.append(Vector3(116.7, 3.4, -84.0)); ent(Mondlauf.new(), "Mondlauf", M)
	licht("mond1", M + Vector3(0, 9.0 + 1.3, -2.6)); licht("mond5", M + Vector3(0, 9.0 + 1.2, 2.4), "mondlauf")
	# Aufstieg: Kiste, zwei Gerueste, dann von Ring zu Ring
	klotzstapel(108.3, -71.6, 1)
	voll("mondgeruest0", 112.8, -71.4, 0); klotz("klotz_gelb", Vector3(114.0, 21.2, -71.9), Vector3(1.6, 1.6, 1.6), 0.8, 8); voll("mondgeruest1", 118.6, -73.2, 0); glb("mondgalgen", Vector3(119.9, 24.4, -72.4), 90)
	var r := [Vector3(117.1, 28.85, -72.4), Vector3(108.6, 32.4, -72.6), Vector3(95.6, 36.6, -71.6), Vector3(93.0, 40.8, -77.4), Vector3(96.6, 45.4, -84.0)]
	for i in r.size(): ent(s(Griffring.new(), {"model": "galgenring" if i == 0 else "mondring%d" % (i % 2), "fahrt": [Vector3.ZERO, Vector3(0, 1.6, 0), Vector3(0, 0, -2.4), Vector3.ZERO, Vector3.ZERO][i], "dauer": 4.6}), "Ring", r[i], 90 if i == 0 else 0)
	ent(s(MovingPlatform.new(), {"model": "malerbrett", "masse": Vector3(3.8, 0.2, 2.1), "runter": -0.10, "travel": Vector3(-3.0, 1.4, 0), "period": 6.4}), "Malerbrett", Vector3(102.2, 31.2, -71.4)); ringe["mond1"] = [Vector3(118.6, 24.4, -73.2)] + r
	ent(s(Mondbrett.new(), {"wege": [g(100, -96.2, 0.14), Vector3(100, 44.6, -96.2), Vector3(101.6, 46.7, -88.6)] as Array[Vector3]}), "Mondbrett", Vector3.ZERO)
	# Sternkarten und Gong
	ent(s(Sternbild.new(), {"bild_ort": Vector3(-2.0, 17.0, -9.0), "bild_abst": 7.6, "bild_gross": 0.62}), "Sternkarte", g(82.0, -79.6)); licht("mond2", g(82.0, -79.6, 1.5), "nikolaus"); belegt.append(Vector3(82.0, 7.6, -79.6))
	ent(s(Sternbild.new(), {"gruppe": "wal", "karte": "sternkarte1", "weit": 9.6, "nachts": true, "bild_ort": Vector3(5.0, 17.0, -13.0), "bild_yaw": -0.35, "bild_gross": 1.1}), "Walkarte", g(128.8, -62.6)); licht("mond3", g(128.8, -62.6, 1.5), "wal"); belegt.append(Vector3(128.8, 10.0, -62.6))
	laterne("Walkarte", "Sternkarte", g(118.0, -58.0), -1.2)
	var go := g(116.0, -49.4); ent(s(Sternregen.new(), {"mitte": Basis(Vector3.UP, deg_to_rad(-52.0)).inverse() * (g(105.6, -56.0) - go)}), "Sterngong", go, -52); licht("mond4", g(105.6, -56.0, 1.4), "regen"); belegt.append(Vector3(116.0, 1.8, -49.4))
	# Antons Werkstatt auf dem Huegel
	voll("mondwerkbank", 84.4, -62.0, 8); voll("sternkiste", 90.6, -61.2, -25); voll("mondleine", 82.6, -54.0, 62); voll("mondfernrohr", 91.6, -53.6, 130); volk("Anton", 25, "Anton", "anton", 87.2, -58.8, 20)
	voll("sternkiste", 125.0, -90.6, 40); voll("mondgeruest0", 126.0, -84.6, 80); voll("mondfernrohr", 121.6, -93.6, 160); voll("mondleine", 90.0, -97.4, -12)
	for q: Array in [[98.6, -47.4], [112.4, -44.6], [75.0, -66.4], [97.6, -66.0], [108.8, -98.8], [134.6, -76.6], [78.6, -92.0]]: lampe(q[0], q[1], rng.randf() * 360)
	gegner_("bettwanze", 94.6, -73.0); gegner_("bettwanze", 112.0, -93.4); gegner_("wutkissen", 86.0, -92.6); gegner_("klingler", 122.6, -78.6); gegner_("wutkissen", 131.6, -81.8)
	kiste(80.4, -66.8); kiste(119.6, -95.4); kiste(136.4, -72.6); line(Vector2(104.3, -41.6), Vector2(104.3, -49.6), 4); line(Vector2(73.5, -62.6), Vector2(79.5, -68.8), 4); arc(M + Vector3(-5.6, 7.6, 0), M + Vector3(5.6, 7.6, 0), 2.4, 7)
## Albtraum-Ecke: Riesenbett, schuechterne Tuer, Schultafel und der Weg ueber die Tag- und Nachtplatten
func albtraum() -> void:
	laterne("Albtraum", "Albtraum-Ecke", g(-102.6, -47.6), 0.0); laterne("TagNacht", "Tag und Nacht", g(-118.4, -97.6), PI)
	# 1 Unter dem Bett
	var be := Vector3(-124.0, 12.0, -66.0); ent(Unterbett.new(), "Unterbett", be); licht("alb1", be + Vector3(-10.9, 1.3, -0.55), "bodo"); ent(s(Volk.new(), {"form": 22, "wer": "Bodo", "rolle": "bodo", "laune": "idle"}), "Bodo", be + Vector3(-10.7, 0.03, 1.1), 90)
	for i in 5: for j in 3: belegt.append(Vector3(be.x - 10.0 + i * 5.0, 4.0, be.z - 5.0 + j * 5.0))
	# 2 Der lange Flur
	var wo := Vector3(-700, -300, 0); ent(s(Langerflur.new(), {"gruppe": "alb2"}), "Langerflur", wo); var o := g(-87.2, -59.5); ent(s(Traumtuer.new(), {"nr": 4, "raum": "Langerflur"}), "Traumtuer4", o, -56); licht("alb2", wo + Vector3(0, 1.35, -6.0), "flur"); s(lvl.get_child(lvl.get_child_count() - 1), {"tuer": o + Vector3.UP * 1.6}); belegt.append(Vector3(o.x, 3.0, o.z))
	# 3 Tag und Nacht: helle Platten gibt es bei Tag, dunkle nur unter dem Schirm
	var w: Array = [[-124.2, 14.0, -101.6]]
	# Von hell zu hell sind es immer ueber 3,3 m hinauf: das schafft auch ein Weitsprung mit Schweben nicht, die dunkle Platte dazwischen braucht es wirklich
	w.append(nplatte("tag", Vector3(-127.6, 14.9, -110.6), 15)); w.append(nplatte(STERN, Vector3(-131.4, 16.6, -118.8), 40)); w.append(nplatte("tag", Vector3(-135.9, 18.4, -126.6), 70)); w.append(nplatte(STERN, Vector3(-141.0, 20.1, -134.0), 10)); w.append(wolke(-146.6, 21.6, -141.0, 30, true))
	w.append(nplatte("tag", Vector3(-138.6, 22.5, -143.6), 0, {"travel": Vector3(0, 0, -6.0), "period": 5.2})); w.append(nplatte(STERN, Vector3(-129.6, 22.6, -148.0), 25, {"travel": Vector3(0, 3.0, 0), "period": 4.6})); w.append(nplatte("tag", Vector3(-121.8, 26.2, -148.8), 50, {"travel": Vector3(5.2, 0, -2.0), "period": 5.0, "phase": 0.5})); w.append(nplatte(STERN, Vector3(-107.8, 27.8, -151.6), 80, {"gross": 0.8})); w.append(wolke(-99.4, 29.4, -153.8, 75, true))
	for i in 7: w.append(nplatte("tag" if i % 2 == 0 else STERN, Vector3(-92.6, 30.6 + i * 1.95, -157.4), i * 33.0))
	w.append(wolke(-85.6, 42.8, -161.6, 10, true)); weg("alb3", w); licht("alb3", Vector3(-84.9, 44.1, -161.2)); ent(s(Traumtuer.new(), {"nr": 4, "heim": g(-113.4, -93.0, 0.05), "heim_yaw": 0.0}), "Heimtuer", Vector3(-86.2, 42.76, -162.6), 20)
	gegner_("albtraeumchen", -126.0, -100.0); lvl.get_child(lvl.get_child_count() - 1).position = Vector3(-122.0, 28.0, -157.0)
	# 4 Der Pruefungstraum
	var W := g(-90.0, -86.0); ent(Pruefung.new(), "Pruefung", W, -60.6); licht("alb4", W + Vector3(0, 3.1, 0), "pruefung"); var v := Basis(Vector3.UP, deg_to_rad(-60.6))
	for q: Vector3 in [Vector3.ZERO, Vector3(-4, 0, -11.4), Vector3(4, 0, -11.4), Vector3(0, 0, 12.6)]: var a := W + v * q; belegt.append(Vector3(a.x, 9.2 if q == Vector3.ZERO else 5.0, a.z))
	# Was hier sonst herumsteht
	for q: Array in [["garderobe", -111.2, -49.6, 160], ["garderobe", -96.4, -69.6, 40], ["lflur_kommode", -129.6, -51.6, 20], ["pantoffel", -108.4, -74.8, 70], ["altesocke", -113.6, -82.6, 200], ["buchstapel", -99.6, -104.0, 30], ["wollmaus", -131.4, -81.6, 0], ["blechauto", -82.0, -74.0, 250], ["teppichrolle", -105.6, -104.6, 12], ["flur_stuhl", -94.2, -50.0, -40]]:
		var n := voll(q[0], q[1], q[2], q[3], 2.0 if q[0] == "pantoffel" else 1.3 if q[0] in ["flur_stuhl", "altesocke"] else 1.0); if q[0] == "teppichrolle": n.position.y += 0.78
	for q: Array in [[-100.0, -54.4], [-113.0, -56.2], [-104.0, -66.0], [-106.4, -88.2], [-140.6, -74.0], [-116.0, -101.0], [-76.8, -70.0], [-94.4, -103.4]]: var n := glatt(glb("nachtlampe%d" % rng.randi_range(0, 2), g(q[0], q[1]), rng.randf() * 360)) as Node3D; n.rotation.z = rng.randf_range(-0.08, 0.08)
	gegner_("albtraeumchen", -106.0, -96.0); gegner_("albtraeumchen", -138.0, -58.0); gegner_("wutkissen", -112.0, -90.0); gegner_("wutkissen", -134.0, -84.0); gegner_("bettwanze", -101.0, -60.6); gegner_("klingler", -79.4, -66.0)
	kiste(-141.0, -66.0); kiste(-108.6, -106.4); kiste(-74.4, -77.0); line(Vector2(-106.6, -46.0), Vector2(-106.6, -58.0), 5); line(Vector2(-108.0, -66.0), Vector2(-111.0, -66.0), 2); line(Vector2(-101.0, -78.0), Vector2(-97.0, -81.0), 3)
## Gestricktes und Gehaekeltes, das hier waechst
## Himmelbett: hier wohnt Koenigin Daunela. Ueber die Schubladen am Fussende geht es auf die Matratze
const BETT := Vector3(0, 0, -136)
func himmelbett() -> void:
	ent(Bettor.new(), "Bettor", g(0, -59.4)); glatt(glb("himmelstreppe", Vector3.ZERO))
	var o := Vector3(BETT.x, y(0, -118) - 0.06, BETT.z); var m := o + Vector3.UP * 8.0; glatt(glb("himmelbett", o)); glatt(glb("koenigsdecke", m)); glb("baldachin", o + Vector3.UP * 24.3)
	for q: Array in [[-15.0, 17.0, 0], [15.0, 17.0, 180], [-15.0, -17.0, 0], [15.0, -17.0, 180]]: glb("vorhang", o + Vector3(q[0], 8.6, q[1]), q[2])
	for q: Array in [[0, -13.7, 3.4, 90], [0, -13.7, 11.6, 90], [0, 13.7, 3.4, 90], [0, 13.7, 11.6, 90], [0, -9.1, 15.7, 0], [1, -1.5, 15.7, 0], [1, 5.6, 15.7, 0]]: glatt(glb("bettrolle%d" % q[0], m + Vector3(q[1], -0.04, q[2]), q[3]))
	laterne("Himmelbett", "Himmelbett", g(5.0, -101.0), 0.0); laterne("Bettkante", "Bettkante", m + Vector3(12.7, 0.0, 14.9), PI)
	ent(Daunela.new(), "Daunela", m); licht("bett1", m + Vector3(-4.2, 1.5, 4.0), "daunela"); belegt.append(Vector3(BETT.x, 21.0, BETT.z)); obendrauf(o); kissenrennen()
	# Gemach: Paravent mit Morgenmantel, Kissenberg, Waermflasche, Hocker mit Strickzeug
	voll("paravent", -24.5, -113.0, 48); voll("kissenberg", 9.0, -162.5, 186); voll("waermflasche", 25.6, -141.0, 158); voll("hocker", -19.0, -104.6, 20); voll("wollknaeuel1", -14.0, -101.6, 30, 1.3); voll("wollknaeuel2", -16.6, -98.8, 200)
	for q: Array in [[11.0, -95.4], [-11.0, -95.4], [-31.0, -126.4], [30.6, -131.0], [-10.6, -164.4], [22.0, -158.0]]: lampe(q[0], q[1], rng.randf() * 360)
	gegner_("bettwanze", -12.0, -158.6); gegner_("bettwanze", 17.6, -101.0); gegner_("klingler", 27.0, -150.0); gegner_("wutkissen", -28.0, -119.0); gegner_("wutkissen", -2.0, -160.0)
	kiste(-31.5, -111.0); kiste(16.0, -165.2); kiste(0.0, -166.6); line(Vector2(0.0, -94.0), Vector2(0.0, -110.0), 6); for i in 6: var w_ := lerpf(0.5, 1.25, i / 5.0); coins([g(sin(w_) * 30.0, -136.0 - cos(w_) * 30.0, 0.75)])
## rodel1, rodel2: vom Podest neben dem Bett bis auf das grosse Kissen auf der Schafweide
func kissenrennen() -> void:
	var a := Vector3(29, 26, -119); var yw := rad_to_deg(atan2(1.02, -1.10)); var b := Basis(Vector3.UP, deg_to_rad(yw)); glatt(glb("rodeltor", a, yw)); for q: Vector3 in [Vector3(0, 0, -1.5), Vector3(0, 0, -4.5)]: var c := a + b * q; belegt.append(Vector3(c.x, 4.2, c.z))
	var k := a + b * Vector3(-2.0, 1.28, -1.9); ent(s(Volk.new(), {"form": 21, "wer": "Kuno Wecker", "rolle": "kuno_rodel"}), "KunoOben", k, yw + 150); var l := a + b * Vector3(3.4, 0, -4.6); laterne("Rodelbahn", "Kissenrennen", g(l.x, l.z), deg_to_rad(yw + 180))
	var la := g(94.6, 27.4); glatt(glb("landekissen", la, -18)); belegt.append(Vector3(la.x, 5.6, la.z)); belegt.append(Vector3(94.3, 4.6, 6.5))      # auf der Schafweide, hinter der Schanze
	var rj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://level/rodel.json")); for q: Array in rj.boecke: glb("wolkentritt1", Vector3(q[0], q[1] - 5.02, q[2]), rng.randf() * 360, 1.9)
	ent(s(Rodelbahn.new(), {"landung": la + Vector3.UP * 1.28, "aus": g(89.4, 29.0), "kuno_unten": g(88.0, 26.2), "lift": g(85.0, 33.0), "oben": a + b * Vector3(0.4, 1.34, -1.7)}), "Rodelbahn", Vector3.ZERO)
	licht("rodel1", g(89.6, 34.6, 1.3), "rodel"); licht("rodel2", g(93.0, 35.4, 1.3), "rodel_meister")
func punkt_(p: Vector3) -> Array: return [p.x, p.y, p.z, "takt"]
## bett2: Nachttisch, Laeufer, Sausekissen, Ring und Sternplatten bis aufs Dach
func obendrauf(o: Vector3) -> void:
	var n := o + Vector3(-29, 0, -10); n.y = y(n.x, n.z) - 0.05; var h := n.y + 12.06 - o.y; glatt(glb("nachttisch", n)); belegt.append(Vector3(n.x, 7.6, n.z)); belegt.append(Vector3(n.x, 4.5, n.z + 7.0)); var t := Vector3(n.x, n.y + 12.05, n.z)
	glatt(glb("tischlampe", t + Vector3(-3.0, 0, -2.5), 20)); schein(t + Vector3(-3.0, 5.8, -2.5), 0, 13.0, 2.2); glatt(glb("buecher1", t + Vector3(2.7, 0, 2.4), 6)); glatt(glb("buecher0", t + Vector3(2.9, 0, -2.2), -14)); glatt(glb("milchglas", t + Vector3(0.2, 0, -3.6), 30)); glatt(glb("keksteller", t + Vector3(-3.3, 0, 0.3))); glatt(glb("lesebrille", t + Vector3(-1.7, 0, 4.3), 0, 0.8))
	for q: Vector3 in [n + Vector3(0, 10.4, 12.0), n + Vector3(0, 16.4, 6.9)]: ent(s(Griffring.new(), {"model": "mondring0"}), "Ring", q, 0)
	laterne("Nachttisch", "Nachttisch", t + Vector3(-4.7, 0, 4.1), 0)
	var a := o + Vector3(-19.5, 20.6, -20.0); glb("gardinenstange", o + Vector3(-19.5, 26.0, 0)); ent(s(Laeufer.new(), {"unten": t + Vector3(1.9, 5.06, 2.6) - a, "oben": Vector3(-0.5, -0.04, 1.5)}), "Laeufer", a)
	ent(Sausekissen.new(), "Sausekissen", o + Vector3(-19.5, 26.0, -12.0)); var b := o + Vector3(-19.5, 20.6, 19.0); var hb := glb("haengebrett", b); hb.name = "Haengebrett"; var k := StaticBody3D.new(); k.name = "Brettkoerper"; k.position = b; k.add_to_group("glatt", true); own(k); kasten(k, Vector3(4.4, 0.42, 3.4), Vector3(0, -0.16, 0))
	ent(s(Griffring.new(), {"model": "mondring1", "fahrt": Vector3(0, 1.2, 0), "dauer": 4.0}), "Ring", o + Vector3(-9.6, 22.4, 30.2), 40); var c := wolke(-1.5, o.y + 21.4, BETT.z + 33.0, 20, true); var w: Array = [punkt_(b), punkt_(o + Vector3(-9.6, 22.4, 30.2)), c]
	for q: Array in [[4.8, 22.3, 32.6, {"gross": 0.95}], [10.6, 23.3, 30.4, {"gross": 0.9, "travel": Vector3(0, 0, -2.4), "period": 3.6}], [12.6, 24.3, 23.6, {"gross": 0.85}]]: w.append(nplatte(STERN, o + Vector3(q[0], q[1], q[2]), rng.randf() * 360, q[3]))
	weg("bett2", w + [punkt_(o + Vector3(12.5, 25.6, 16.5))]); licht("bett2", o + Vector3(0, 29.9, 3.0)); ent(s(Rueckfeder.new(), {"height": 17.0, "merke": "feder_tisch", "oben": t + Vector3(-1.0, 0, 3.0)}), "Rueckfeder", g(n.x, n.z + 10.6)); ent(s(Rueckfeder.new(), {"height": 24.0, "merke": "feder_brett", "oben": b}), "Rueckfeder2", g(b.x - 4.2, b.z + 1.0))
	glb("bettvorleger", g(-24.6, -129.6, 0.03), 12); voll("pantoffel0", -25.9, -129.8, -76); voll("pantoffel1", -23.9, -126.0, -101)
## Aus tools/knoepfe.gd: Reihen entlang der Wege, schon geprueft, dass nichts im Weg steht
func mehr_knoepfe(w: String) -> void:
	for q: Array in JSON.parse_string(FileAccess.get_file_as_string("res://level/knoepfe.json")).get(w, []): var k := Coin.new(); k.set_meta("mehr", true); ent(k, "Knopf", Vector3(q[0], q[1], q[2]))
func bewuchs() -> void:
	var W := [Boden.WIESE, Boden.SAND]; var H := ["haekelblume0", "haekelblume1", "haekelblume2", "haekelblume3"]
	for q: Array in [[Vector2(106.7, 39.4), 40.0, 1.0], [Vector2(165, 73), 15.0, 0.16], [Vector2(0, 83.5), 44.0, 0.25], [Vector2(-72, 121), 15.0, 0.10]]:
		var c: Vector2 = q[0]; var r: float = q[1]; var k: float = q[2]
		streu(["bommelbusch"], int(26 * k), c, r, W, Vector2(0.8, 1.35), 1.7, 0.0); streu(H, int(150 * k), c, r, W, Vector2(0.8, 1.3), 0.5); streu(["wollgras"], int(520 * k), c, r, W, Vector2(0.75, 1.35), 0.35)
	pflanzen()
