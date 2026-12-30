extends "res://tools/build_zirkus.gd"
## Baut scenes/cyber.scn. Aufruf: godot --headless --fixed-fps 60 --path . res://tools/build_cyber.tscn

func umgebung() -> void:
	super(); var pm := ((lvl.get_node("Umgebung") as WorldEnvironment).environment.sky.sky_material as ShaderMaterial); pm.shader = load("res://shaders/himmel_cyber.gdshader"); pm.set_shader_parameter("noise_t", load("res://assets/textures/noise.png"))
func plan() -> void:                          ## Bodenarten und der See kommen aus dem Lageplan (blender/cyber_common.py)
	var p: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://level/cyber.json")); var k: Array = p.k; var nx := int(p.nx)
	for j in bo.d:
		for i in bo.w: var q := int((bo.x0 + i * bo.cell + 0.01 - p.x0) / 2.0); var r := int((bo.z0 + j * bo.cell + 0.01 - p.z0) / 2.0); if q >= 0 and r >= 0 and q < nx and r < int(p.nz): bo.k[j * bo.w + i] = int(k[r * nx + q])
func build() -> void:
	rng.seed = 73; lvl = Node3D.new(); lvl.name = "Cyber"; lvl.set_script(load("res://scripts/cyber.gd")); umgebung()
	var gl := glb("gelaende_cyber", Vector3.ZERO); gl.name = "Gelaende"; belegt.clear(); var ms: Array = []; for m: MeshInstance3D in gl.find_children("*", "MeshInstance3D", true, false): ms.append([m, m.position])
	bo = Boden.aus(ms, -160, -132, 172, 124); plan(); print("boden ", ResourceSaver.save(bo, "res://assets/welt/boden_cyber.res", ResourceSaver.FLAG_COMPRESS)); lvl.set("boden", load("res://assets/welt/boden_cyber.res"))
	var see := glb("glitchsee", Vector3(0, 0.9, 0)); see.name = "Meer"; for m: MeshInstance3D in see.find_children("*", "MeshInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 2.0
	ent(Nilo.new(), "Nilo", g(-90.0, 88.0, 0.05)); glb("boat", Vector3(-86, 0.3, 101), -90, 1.6).name = "Boot"
	ladebucht(); datenbank(); see(); bauteilwald(); luefterpark(); tastenfeld(); stadt(); knoepfe()
	lvl.set_meta("wege", wege); lvl.set_meta("ringe", ringe); var ps := PackedScene.new(); var er := ps.pack(lvl); print("pack ", er); print("save ", ResourceSaver.save(ps, "res://scenes/cyber.scn", ResourceSaver.FLAG_COMPRESS)); get_tree().quit()

# ---------------------------------------------------------------- Helfer
## Modell mit Bildschirmen: bilder = je Bildschirm [Feld im Bilderbogen, Takt, wie viele]
func haus(m: String, x: float, z: float, yaw := 0.0, bilder: Array = [], sc := 1.0) -> Node3D: return bau(m, g(x, z), yaw, bilder, sc)
func bau(m: String, p: Vector3, yaw := 0.0, bilder: Array = [], sc := 1.0) -> Node3D:
	var n := glb(m, p, yaw, sc); n.add_to_group("glatt", true); if not bilder.is_empty(): n.set_meta("bilder", bilder)
	return n
func neonlicht(p: Vector3, col: Color, r := 11.0, e := 2.0) -> void: var o := OmniLight3D.new(); o.name = "Neonlicht"; o.position = p; o.omni_range = r; o.light_energy = e; o.light_color = col; o.omni_attenuation = 1.2; o.light_specular = 1.5; o.distance_fade_enabled = true; o.distance_fade_begin = 48.0; o.distance_fade_length = 14.0; o.add_to_group("neonlicht", true); own(o)
const PINK := Color(1.0, 0.12, 0.50)
const TUERKIS := Color(0.10, 0.75, 1.0)
const ORANGE := Color(1.0, 0.45, 0.12)
const VIOLETT := Color(0.52, 0.18, 1.0)
const GRUEN := Color(0.15, 1.0, 0.45)

# ---------------------------------------------------------------- Electri*CITY
func stadt() -> void:
	haus("haus_elko0", 36.6, 33.4, 90, [[6, 0, 1]]); haus("haus_elko1", 46.8, 33.4, 90, [[0, 7.0, 2]]); haus("haus_ram0", 42.0, 44.0, 90)
	haus("haus_chip", 40.6, 2.4, 90, [[15, 0.4, 5]]); haus("haus_turm2", 48.4, -39.0, 90); haus("laden_1", 33.4, -33.0, 90); haus("haus_turm0", 81.0, -42.6, 0, [[5, 0, 1], [1, 6.0, 3]]); haus("laden_2", 81.0, -30.8, 0)
	haus("haus_turm1", 74.0, 2.4, -90, [[2, 8.0, 2]]); haus("haus_spielhalle", 79.0, 35.4, 180, [[24, 3.0, 4], [4, 0, 1]]); haus("haus_stecker", 48.6, -22.0, 0)
	haus("haus_serverturm", 62.0, -39.0, 0, [[8, 5.0, 3], [3, 0, 1], [11, 6.0, 2]]); haus("lifthaus", 84.0, -9.5, -90)
	neonlicht(Vector3(79, 8, 20), PINK, 14, 3.0); neonlicht(Vector3(52, 9, 33), ORANGE, 11, 2.4); neonlicht(Vector3(52, 10, 2), GRUEN, 12, 2.0); neonlicht(Vector3(66, 10, 2), PINK, 12, 2.4); neonlicht(Vector3(60, 9, -22), TUERKIS, 16, 2.6); neonlicht(Vector3(40, 8, -33), VIOLETT, 12, 2.4); neonlicht(Vector3(80, 8, -25), GRUEN, 11, 2.0); neonlicht(Vector3(44, 8, 21), VIOLETT, 11, 2.2); neonlicht(Vector3(80, 12, -9), TUERKIS, 10, 2.0)
	strasse(); hochbahn(); daecher(); fahrstuhl(); spielhalle(); tafeln(); turm()
	laterne("CitySued", "Electri*CITY, Südbrücke", g(63.4, 46.0), PI); laterne("CityNord", "Serverturm", g(56.4, -21.0), 0.0); laterne("CityWest", "Electri*CITY, Westbrücke", g(33.6, 14.6), PI * 0.5)
func passant(n: String, form: int, wer: String, rolle: String, x: float, z: float, yaw: float, gr := 1.0) -> void: volk(n, form, wer, rolle, x, z, yaw, gr)
func einheit(ab_: int, x: float, z: float, yaw: float, geht := Vector3.ZERO, text := "Alles wieder in Ordnung.\nVielen Dank für die Reparatur!") -> void: ent(s(Einheit.new(), {"ab": ab_, "weg": geht, "wer": "Einheit %d" % (ab_ + 1), "rolle": "einheit", "text": text}), "Einheit%d" % ab_, g(x, z), yaw)
func strasse() -> void:
	for i in 7:
		var z := 42.0 - 13.4 * i
		if i < 5: voll("strasse_laterne%d" % (i % 3), 54.7, z, 90); voll("strasse_laterne%d" % ((i + 1) % 3), 65.3, z - 6.0, -90)      # dahinter stehen Haeuser
		elif i == 5: voll("strasse_laterne2", 56.4, -27.6, 90); voll("strasse_laterne0", 67.6, -27.0, -90)
		neonlicht(g(56.4, z, 4.4), [PINK, TUERKIS, ORANGE][i % 3], 10.0, 2.6); neonlicht(g(63.6, z - 6.0, 4.4), [PINK, TUERKIS, ORANGE][(i + 1) % 3], 10.0, 2.6)
	for q: Array in [["auto0", 56.6, 30, 180], ["auto1", 63.6, 4, 0], ["auto2", 56.8, -12, 180], ["auto1", 38, 16.0, 90], ["auto0", 86, 18, -70], ["bank_cyber", 53.6, 23, 90], ["bank_cyber", 66.4, 17.6, -90], ["bank_cyber", 53.6, -28.2, 90], ["bank_cyber", 42, -15, 0], ["getraenke", 53.2, 27.4, 90], ["getraenke", 68.0, -20.2, 180], ["getraenke", 35.2, 12.7, 0], ["glasfaser0", 44.6, -11, 0], ["glasfaser1", 36, -12, 0], ["glasfaser2", 87.4, 6, 0], ["glasfaser0", 86.6, 14, 0], ["glasfaser1", 33, 24.6, 0], ["glasfaser2", 32.6, -44, 0], ["glasfaser1", 41, -46, 0], ["kabeltrommel", 88, -24, 40], ["kabeltrommel", 32, 47, 0], ["tafel_klein", 53.0, 14.6, 90], ["tafel_klein", 66.8, 21.6, -90], ["tafel_klein", 57.0, 48.4, 0], ["schild_pfeil", 53.6, 18.0, 90], ["schild_pfeil", 66.2, -17.4, 0]]: voll(q[0], q[1], q[2], q[3])
	for q: Vector2 in [Vector2(53.6, 18.0), Vector2(66.2, -17.4)]: kasten(glatt(ent(StaticBody3D.new(), "Pfeilmast", g(q.x, q.y))), Vector3(0.24, 2.4, 0.24), Vector3(0, 1.2, 0))
	var t := 9; for n: Node in lvl.get_children(): if str(n.name).begins_with("tafel_klein"): n.set_meta("bilder", [[t, 0, 1]]); t += 1
	for i in 5: voll("poller", 55.2 + 2.4 * i, 49.4); voll("poller", 31.2, 16.4 + 1.9 * i)
	# Neonzeichen an den Waenden
	for q: Array in [["neon_herz", 50.2, 11, 5.0, 90, 1.4], ["neon_blitz", 66.6, 12.0, -1.0, -90, 1.5], ["neon_ringe", 52.2, 10.2, 36.6, 90, 1.3]]: glb(q[0], Vector3(q[1], q[2], q[3]), q[4], q[5])
	passant("Flimmer", 16, "Frau Flimmer", "tv", 45.0, 16.0, 40, 0.95); passant("Blech", 14, "Onkel Blech", "roller", 64.0, 8.4, -90, 1.2); volk("Jojo", 11, "Jojo", "jojo", 72.6, 19.0, 160, 0.95)
	ent(s(Laden.new(), {"bude": "musikladen", "form": 12, "wer": "Herr Rausch", "hut": "kopfhoerer", "hut_y": 0.80, "topf": "pixelteile", "theke": Vector3(0.75, 1.16, 0.62), "platz": Vector3(-0.75, 0.79, -0.50), "staender": "kopfhoererstand", "lampe": Vector3(0, 3.35, 0.45), "hell": 3.4, "matte_modell": "matte_platte"}), "Laden", g(43.4, 24.2), 130)
	for q: Array in [[1, 58, 40, 0, Vector3(0, 0, -22)], [2, 47.4, 13.6, 90, Vector3(-9, 0, 0)], [3, 84, 16.2, 0, Vector3(-12, 0, 0)], [4, 36, -22, 0, Vector3(0, 0, 9)], [5, 70, -21.6, 0, Vector3(14, 0, 0)], [7, 57.4, -24.0, 20, Vector3.ZERO], [8, 66.6, -24.0, -20, Vector3.ZERO], [9, 60.0, -22.8, 0, Vector3.ZERO]]: einheit(q[0], q[1], q[2], q[3], q[4])
	einheit(6, 4.0, -30.0, 0, Vector3(0, 0, 16)); einheit(11, 124.0, 34.0, 0, Vector3(0, 0, 14)); einheit(12, -100.0, -86.0, 0, Vector3(16, 0, 0))
	for q: Array in [["popup", 60, -8], ["popup", 48, -9], ["wischer", 38, 21], ["wischer", 88, 0], ["virling", 40, -27], ["virling", 82, 18]]: fremd(q[0], g(q[1], q[2]))
	auge(g(43.0, -28.0, 4.6), 180, 0.9); auge(g(70.0, 17.0, 4.6), 0, 0.9); line(Vector2(60, 44), Vector2(60, 24), 7); line(Vector2(60, -4), Vector2(60, -16), 5); line(Vector2(34, 20), Vector2(50, 20), 5)

# ---------------------------------------------------------------- Hochbahn: einmal rund um die halbe Stadt
const GLEIS := 12.0
func hochbahn() -> void:
	var yy := GLEIS; for i in 5: glatt(glb("bahn_gleis", Vector3(70.0 + 8 * i, yy, -20))); glatt(glb("bahn_gleis", Vector3(70.0 + 8 * i, yy, 56)))
	for i in 8: glatt(glb("bahn_gleis", Vector3(112, yy, -10.0 + 8 * i), 90)); glatt(glb("bahn_gleis", Vector3(60, yy, -10.0 + 8 * i), 90))
	for q: Array in [[106, -20, 0], [112, 50, -90], [66, 56, 180], [60, -14, 90]]: glatt(glb("bahn_kurve", Vector3(q[0], yy, q[1]), q[2]))
	for q: Array in [[74, -20, 0], [90, -20, 0], [104, -20, 0], [112, -6, 90], [112, 10, 90], [112, 26, 90], [112, 42, 90], [102, 56, 0], [86, 56, 0], [70, 56, 0], [60, 42, 90], [60, 26, 90], [60, -8, 90]]: glatt(glb("bahn_pfeiler", Vector3(q[0], yy, q[1]), q[2]))
	var ek: Array[Vector3] = [Vector3(60, yy, 56), Vector3(60, yy, -20), Vector3(112, yy, -20), Vector3(112, yy, 56)]; ent(s(Hochbahn.new(), {"ecken": ek, "halt": 47.0, "tempo": 9.0, "pause": 6.0}), "Hochbahn", Vector3.ZERO)
	glatt(glb("bahnsteig", Vector3(55.8, yy + 0.4, 9.0), 90)); glatt(glb("bahn_pfeiler", Vector3(55.8, yy + 0.1, 5), 90)); glatt(glb("bahn_pfeiler", Vector3(55.8, yy + 0.1, 13), 90)); feder_neon(g(55.8, 18.6), 9.4); laterne("Bahnhof", "Hochbahn", Vector3(54.0, yy + 0.4, 4.6), PI * 0.5)
	# Schilder ueber dem Dach: unten heisst springen, oben heisst unten bleiben
	var dach := yy + 2.96; for q: Array in [[80, -20, 0, 0], [98, -20, 0, 1], [112, 4, 90, 0], [112, 18, 90, 0], [112, 31, 90, 1], [112, 40.5, 90, 0], [98, 56, 0, 0]]:
		var o := Vector3(q[0], dach + (0.16 if q[3] == 0 else 2.35), q[1]); var n := glb("bahn_schild", o, 90 - q[2] if q[2] == 0 else 0); n.set_meta("bilder", [[8 + 2 * int(q[3]), 0.55, 2]]); glatt(n); var b := StaticBody3D.new(); b.name = "Schildkoerper"; own(b, n); kasten(b, Vector3(3.2, 1.45, 0.3), Vector3(0, 0.75, -0.05))
		var e := Vector3(0, 0, 1) if q[2] == 0 else Vector3(1, 0, 0); for sx: float in [-1.0, 1.0]: var f: Vector3 = o + e * sx * 1.85; stange(Vector3(f.x, yy - 0.3, f.z), Vector3(f.x, o.y + 1.5, f.z))
	glatt(glb("bahn_tunnel", Vector3(82, yy, 56))); for x: float in [74.6, 89.4]: ent(Rolltor.new(), "Rolltor", Vector3(x, yy, 56));
	licht("bahn1", Vector3(80.0, yy + 5.75, 56))
func stange(a: Vector3, b: Vector3) -> void: seil(a, b, 0.09, "y_dunkel")

# ---------------------------------------------------------------- Ueber die Daecher
## Die Schilder drehen sich nacheinander wie eine Welle: Wer im Takt weiterspringt, kommt immer auf ein flaches.
## Flach liegen sie nur bei jeder zweiten Drehung (Umlauf = 2 x takt), der naechste Sprung landet 1,4 bis 1,6 s spaeter: Versatz rund 0,6 Umlaeufe
func klapp(x: float, yy: float, z: float, yaw := 0.0, phase := 0.0, takt := 1.7, bild := 0) -> Array: ent(s(Klappschild.new(), {"phase": phase, "takt": takt, "bild": bild}), "Klappschild", Vector3(x, yy, z), yaw); return [x, yy + 0.18, z, "takt"]
func daecher() -> void:
	var w: Array = [[51.4, 5, 41]]
	for q: Array in [[51.0, 7.0, 44.6], [51.0, 9.0, 48.8], [48.4, 11.0, 52.0], [46.0, 13.0, 53.6]]: w.append(klotz("etage", Vector3(q[0], q[1], q[2]), Vector3(3.4, 0.4, 3.4), -0.2)); saeule(Vector3(q[0], q[1] - 0.4, q[2]))
	w.append([46, 15, 49.6]); w.append(klapp(44.0, 16.9, 52.4, 90, 0.0, 1.9, 2)); w.append([42, 19, 49.4]); w.append(klapp(40.0, 20.9, 52.4, 90, 0.3, 1.9, 4)); w.append([38, 23, 49.4]); weg("dach_a", w)
	laterne("DachSued", "Dach am Südrand", Vector3(47.4, 22.0, 31.0), 0.0)
	w = [[46.6, 22, 29.6], klapp(46.0, 22.2, 24.0, 0, 0.0, 1.9, 6), klapp(44.2, 21.8, 18.4, 0, 0.6, 1.9, 8), klapp(43.0, 21.6, 12.6, 0, 0.2, 1.9, 10), [42, 21, 5.8]]; weg("dach_b", w); laterne("DachWest", "Dach vom Chiphaus", Vector3(38.6, 21.0, 5.6), PI)
	w = [[42, 21, 0], klapp(42.6, 22.0, -5.0, 0, 0.2, 1.7, 12), klapp(44.8, 23.2, -10.2, 0, 0.8, 1.7, 14), klapp(46.4, 24.3, -15.2, 0, 0.4, 1.7, 24), [47, 25, -20.6]]; weg("dach_c", w)
	w = [[54.6, 25, -20.6], klapp(59.4, 26.4, -17.4, 30, 0.0, 1.6, 16), klapp(62.4, 28.2, -12.4, 60, 0.57, 1.6, 18), klapp(61.6, 30.0, -6.8, 90, 0.14, 1.6, 20), klapp(62.4, 31.8, -1.2, 70, 0.71, 1.6, 22), [64.0, 33.6, 1.0, "Fassadenlift"], [69.4, 35, 1.6, "takt"]]; ent(s(MovingPlatform.new(), {"travel": Vector3(0, 0, 6.4), "period": 3.6, "model": "kabine", "masse": Vector3(3.2, 0.3, 3.2), "runter": -0.15, "halt": true}), "Fassadenlift", Vector3(64.0, 33.6, 1.0)+ Vector3(0, 0, -2.0)); weg("dach_d", w)
	laterne("DachOst", "Dach vom Hochhaus", Vector3(69.0, 35.0, 5.4), PI * 0.5); licht("dach1", Vector3(89.6, 36.8, -13.0)); weg("dach_e", [[78.6, 35, -1.0], [81.6, 35, -4.2], [88.8, 36.5, -5.4, "takt"], [89.6, 35.4, -11.6, "takt"]])

# ---------------------------------------------------------------- Fahrstuhlschacht. Vorn ist Westen
func fahrstuhl() -> void:
	var o := Vector3(84.0, 5.0, -9.5); var q := func(x: float, yy: float, z: float) -> Vector3: return o + Vector3(-z, yy, x)
	laterne("Schacht", "Fahrstuhlschacht", g(76.4, -14.4), -PI * 0.5)
	for k in 5:
		var x := 3.5 if k % 2 == 0 else -3.5; glatt(glb("etage", q.call(x, 5.0 * (k + 1), -1.3), -90)); var z := -3.4 if k % 2 == 0 else 0.7
		ent(s(Rasekabine.new(), {"hub": 2.5 if k == 0 else 4.9, "periode": [2.6, 2.4, 2.2, 2.0, 1.8][k], "phase": 0.3 * k}), "Rasekabine", q.call(0.0, 5.0 * k + (0.2 if k == 0 else -2.2), z), -90)
	licht("lift1", q.call(3.5, 26.2, -1.3)); neonlicht(q.call(0.0, 13.0, 1.0), ORANGE, 11, 2.0); neonlicht(q.call(0.0, 24.0, 1.0), PINK, 11, 2.0)

# ---------------------------------------------------------------- Spielhalle: vier Automaten, die Spiele selbst liegen weit unten
func spielhalle() -> void:
	var sp: Array = [[Labyrinth, "PUNKTEJAGD", "Friss alle Punkte und lauf den Virenkindern davon, springen geht hier nicht.\nMit einem großen Punkt kannst du sie kurz selbst fangen."], [Kloetzchenregen, "KLÖTZCHENREGEN", "Kletter auf den Klötzen bis zur grünen Linie.\nDie roten Felder zeigen dir, wo der nächste Klotz landet."], [Plattenwerfer, "PLATTENWERFER", "Spring über die Festplatten und kletter ganz nach oben.\nAn den Leitern drückst du einfach nach oben."], [Pixelalarm, "PIXELALARM", "Schieß alle Pixelviren ab, bevor sie unten ankommen.\nHalt {aim} gedrückt, um zu zielen."]]
	for i in 4:
		var n := "Spiel%d" % (i + 1); ent(s(sp[i][0].new(), {"gruppe": "spiel%d" % (i + 1), "titel": sp[i][1], "regel": sp[i][2]}), n, Vector3(200.0 * i, -200, 0)); var x := 71.8 + 4.8 * i; ent(s(Automat.new(), {"nr": i, "spiel": n}), "Automat%d" % i, g(x, 43.6), 180)
		licht("spiel%d" % (i + 1), g(x, 38.4, 1.1), "spiel%d" % (i + 1)); neonlicht(g(x, 41.4, 3.6), [ORANGE, TUERKIS, PINK, GRUEN][i], 6.5, 1.8)
	laterne("Spielhalle", "Spielhalle", g(67.2, 32.0), PI)

# ---------------------------------------------------------------- Werbetafeln, in die man hineinspringt
func tafeln() -> void:
	var e1: Array[Vector3] = [Vector3(68.60, 5.45, 24.0), Vector3(68.60, 5.45, 47.85), Vector3(89.40, 5.45, 47.85), Vector3(89.40, 5.45, 23.6)]
	ent(s(Pixelwand.new(), {"gruppe": "tafel1", "ecken": e1, "karte": Tafeln.T1, "wagen": [[60.0, 4.0, 2, 4.0, 0.0, 3.6]], "ausgang": Vector3(86.4, 14.6, 27.0), "ausgang_yaw": -PI * 0.5}), "Tafel1", Vector3.ZERO); licht("tafel1", Vector3(82.5, 15.5, 27.0), "tafel1")
	var e2: Array[Vector3] = [Vector3(74.1, 10.6, -35.7), Vector3(87.9, 10.6, -35.7), Vector3(87.9, 10.6, -49.5), Vector3(74.1, 10.6, -49.5)]
	ent(s(Pixelwand.new(), {"gruppe": "tafel2", "ecken": e2, "karte": Tafeln.T2, "wagen": [[36.0, 14.2, 2, 3.0, 0.0, 3.4]], "ausgang": Vector3(79.0, 29.2, -47.9), "ausgang_yaw": 0.0}), "Tafel2", Vector3.ZERO); licht("tafel2", Vector3(77.6, 30.2, -47.6), "tafel2"); feder_neon(g(83.6, -24.6), 9.0)

# ---------------------------------------------------------------- Serverturm: Firewall, Dach mit Kopirr, Antenne
func turm() -> void:
	var o := Vector3(62.0, 60.0, -39.0); ent(Turmtuer.new(), "Turmtuer", Vector3(62, 5.02, -29.4)); ent(s(Aufzug.new(), {"ziel": Vector3(65.4, 60.02, -55.0), "ziel_yaw": PI * 0.0}), "AufzugHoch", Vector3(62, 5.08, -33.6)); ent(s(Aufzug.new(), {"ziel": Vector3(62, 5.05, -26.4), "ziel_yaw": 0.0}), "AufzugRunter", Vector3(66.6, 60.02, -59.4))
	neonlicht(Vector3(62, 8.6, -32.0), TUERKIS, 7.0, 2.2); ent(Kopirr.new(), "Kopirr", o + Vector3(0, 0.02, 0)); licht("turm1", o + Vector3(0, 1.4, 3.0), "kopirr"); laterne("Turmdach", "Dach vom Serverturm", Vector3(57.6, 60.0, -55.0), 0.0)
	for q: Array in [[-11, -11, PINK], [11, -11, TUERKIS], [-11, 11, TUERKIS], [11, 11, PINK]]: neonlicht(o + Vector3(q[0], 4.5, q[1]), q[2], 15.0, 2.6)
	antenne(Vector3(62.0, 60.0, -58.0))
## Vier Koerbe am Mast, fuer jeden Abschnitt ein anderer Aufsatz
func antenne(o: Vector3) -> void:
	glatt(glb("sendemast", o)); var korb := {"a": Vector3(1.0, 10.4, -4.6), "b": Vector3(-4.6, 17.6, 2.2), "d": Vector3(5.2, 21.2, 3.4), "c": Vector3(4.4, 25.0, -3.6), "t": Vector3(-3.4, 32.4, -0.6)}
	for k: String in korb: glatt(glb("mastkorb", o + korb[k], rad_to_deg(atan2(korb[k].x, korb[k].z)))); neonlicht(o + korb[k] + Vector3(0, 2.2, 0), PINK, 5.0, 1.0)
	# 1: Klatschhand, zwei Ringe hinauf in den ersten Korb
	var r1 := [o + Vector3(8.0, 0.1, 8.0), o + Vector3(6.6, 7.0, 1.6), o + Vector3(5.4, 12.2, -5.0), o + korb.a]; ringe["mast1"] = r1; for i in [1, 2]: ent(s(Griffring.new(), {"model": "griffring"}), "Mastring", r1[i]); seil(r1[i] + Vector3.UP * 0.96, o + Vector3(0.6, r1[i].y - o.y + 2.6, 0), 0.05, "y_schwarz")
	# 2: Kugelspucker, die Scheibe faehrt drei Platten aus
	ent(s(Windscheibe.new(), {"gruppe": "mast", "zeit": 8.5}), "Windscheibe_mast", o + Vector3(-9.0, 13.4, -6.6), 90.0 * 0.62); saeule(o + Vector3(-9.0, 13.4, -6.6))
	for q: Array in [[-4.0, 12.2, -5.8], [-7.6, 13.9, -2.6], [-8.4, 15.7, 2.0]]: ent(s(Zeitkeks.new(), {"gruppe": "mast", "model": "windplatte", "masse": Vector3(3.4, 0.45, 3.4), "rest_fx": "pixel"}), "Mastplatte", o + Vector3(q[0], q[1], q[2]))
	# 3: Zeitlupen-Knopf, zwei Kabinen ausser Kontrolle
	ent(s(Rasekabine.new(), {"hub": 5.0, "periode": 3.0}), "Mastkabine0", o + Vector3(0.4, 16.8, 5.2)); ent(s(Rasekabine.new(), {"hub": 5.0, "periode": 2.6, "phase": 0.4}), "Mastkabine1", o + Vector3(8.6, 20.6, -0.6))
	# 4: noch ein Ring bis ganz nach oben
	var r2 := [o + korb.c, o + Vector3(-0.6, 34.4, -3.4), o + korb.t]; ringe["mast2"] = r2; ent(s(Griffring.new(), {"model": "griffring"}), "Mastring", r2[1]); licht("turm2", o + korb.t + Vector3(0, 1.4, 0)); lvl.set_meta("koerbe", korb)

# ---------------------------------------------------------------- Bausteine fuer die Aufgaben
func glatt(n: Node3D) -> Node3D: n.add_to_group("glatt", true); return n
## Modell mit einfachem Kasten als Koerper
func klotz(m: String, p: Vector3, masse: Vector3, runter: float, yaw := 0.0, sc := 1.0) -> Array:
	var n := glb(m, p, yaw, sc); var b := StaticBody3D.new(); b.name = "Klotz"; b.add_to_group("glatt", true); own(b, n); kasten(b, masse, Vector3(0, runter, 0)); return [p.x, p.y, p.z]
func platte(x: float, yy: float, z: float) -> Array: return klotz("glitchwuerfel", Vector3(x, yy, z), Vector3(2.6, 1.3, 2.6), -0.65)
func fl(x: float, yy: float, z: float, phase: float, periode := 4.0, da := 0.62) -> Array: ent(s(Flackerblock.new(), {"phase": phase, "periode": periode, "da": da}), "Flacker", Vector3(x, yy, z)); return [x, yy, z]
func bit(x: float, yy: float, z: float, b: int) -> Array: ent(s(ButtonPlatform.new(), {"beat": b, "model": "platte_null" if b == 0 else "platte_eins", "masse": Vector3(2.8, 0.4, 2.8)}), "Bit", Vector3(x, yy, z)); return [x, yy, z]
func fremd(art: String, p: Vector3, extra := {}) -> void: ent(s({"virling": Virling, "wischer": Wischer, "popup": Popup_}[art].new(), extra), "Gegner_" + art, p + Vector3.UP * 0.1)
func auge(p: Vector3, yaw: float, bogen := 1.1) -> void: ent(s(Laserauge.new(), {"bogen": bogen}), "Laserauge", p, yaw)
func voll(m: String, x: float, z: float, yaw := 0.0, sc := 1.0) -> Node3D: return glatt(glb(m, g(x, z), yaw, sc))
func saeule(p: Vector3) -> void: glatt(glb("windsaeule", p))

# ---------------------------------------------------------------- Ladebucht: der Fuss der Eins
func ladebucht() -> void:
	glb("anleger", Vector3(-88, 3.02, 101.6)); laterne("Bucht", "Anlegeplatz", g(-82.0, 86.0), PI); ent(s(Abreise.new(), {"raus": Vector3(1.8, 2.7, -4.5), "radius": 2.6, "hoch": 3.4}), "Abreise", Vector3(-86, 0.3, 101))
	volk("Blinkert", 9, "Wachtmeister Blinkert", "blinkert", -90.0, 78.0, 180, 1.05); volk("Klaus", 15, "Kabel-Klaus", "klaus", -98.0, 72.0, 120)
	# Container und Kram
	for q: Array in [[0, -106, 70, 0, 0], [1, -106, 72.7, 0, 0], [2, -105.6, 71.3, 0, 2.6], [1, -68, 88.6, 90, 0], [2, -65.2, 88.6, 90, 0], [0, -56, 88, 0, 0], [1, -56.4, 88.1, 4, 2.6], [2, -128, 88.6, 0, 0], [0, -110, 88.4, 10, 0]]: glatt(glb("container%d" % q[0], g(q[1], q[2], q[4]), q[3]))
	voll("gabelstapler", -76, 74, 40); for q: Array in [[-79, 71, 20], [-73.6, 77.4, 70], [-101, 86, 5]]: glb("palette", g(q[0], q[1]), q[2])
	klotz("paket0", g(-79, 71, 0.95), Vector3(1.3, 1.3, 1.3), 0.0, 20); klotz("paket1", g(-73.6, 77.4, 0.8), Vector3(1, 1, 1), 0.0, 60); klotz("paket2", g(-101, 86, 1.1), Vector3(1.6, 1.6, 1.6), 0.0, 12)
	line(Vector2(-90, 74), Vector2(-92, 66), 4); fremd("virling", g(-72, 82)); fremd("virling", g(-112, 80))
	# 1: mit der Klatschhand am Kran hinauf auf den Kistenstapel
	glatt(glb("kran", g(-61, 70), -90)); for i in 4: glatt(glb("container%d" % ((i + 1) % 3), g(-87.5, 70, 2.6 * i), 90)); ringe["kran"] = [Vector3(-66, 3.1, 78), Vector3(-70.5, 10.2, 72), Vector3(-77.0, 15.0, 70), Vector3(-87.5, 13.5, 70)]
	for i in [1, 2]: var q: Vector3 = ringe.kran[i]; ent(s(Griffring.new(), {"model": "griffring"}), "Kranring", q); seil(q + Vector3.UP * 0.96, Vector3(q.x, 18.8, 70 + (q.z - 70) * 0.2), 0.05, "y_schwarz")
	for q: Array in [[Vector3(-74.5, 9.6, 66.4), Vector3(0, 0, 6.4), 5.0, 0.0], [Vector3(-81.6, 11.8, 73.5), Vector3(0, 0, -7.0), 4.6, 0.4]]: ent(s(MovingPlatform.new(), {"travel": q[1], "period": q[2], "phase": q[3], "model": "haengekiste", "masse": Vector3(2.9, 1.6, 2.9), "runter": -0.8, "halt": true}), "Haengekiste", q[0])
	licht("bucht1", Vector3(-87.5, 14.8, 70)); arc(Vector3(-77, 14, 70), Vector3(-87, 13, 70), 1.0, 3)
	# 2: drei Foerderbaender hintereinander, jedes hoeher
	var fb := [Vector3(-122, 4.5, 80.5), Vector3(-122, 6.5, 71.2), Vector3(-122, 8.5, 61.9)]; for i in 3: ent(s(Foerderband.new(), {"tempo": [3.6, 4.2, 4.6][i], "pakete": [0.0, 0.0, 3.0][i]}), "Band", fb[i]); saeule(fb[i] - Vector3.UP * 0.6) if i == 2 else null
	glatt(glb("container1", Vector3(-122, 7.6, 55.4), 0)); glb("paketluke", Vector3(-122, 8.52, 56.9)); kasten(ent(StaticBody3D.new(), "Lukenkoerper", Vector3(-122, 8.5, 56.9)), Vector3(4.3, 2.5, 0.5), Vector3(0, 1.25, -0.05)); saeule(Vector3(-122, 7.6, 55.4)); licht("bucht2", Vector3(-122, 11.5, 55.4)); laterne("Band", "Förderbänder", g(-116.5, 86.6), PI); weg("band", [[-122, 3, 87.5], [-122, 4.5, 82.5], [-122, 6.5, 73.5, "takt"], [-122, 8.5, 64.5, "takt"], [-122, 10.2, 55.6, "takt"]])
	# 3: Eins und Null im Wechsel, um den Turm auf dem Eiland herum
	var w: Array = [[-131, 3, 90]]; w.append(bit(-134.4, 3.6, 94.6, 0)); w.append(bit(-138.0, 4.0, 98.6, 1)); w.append([-139, 4, 104]); weg("bits1", w); laterne("Eiland", "Insel im Südwesten", g(-137.0, 104.4), 0.0)
	for i in 3: glatt(glb("container%d" % i, Vector3(-142, 6.0 + 2.6 * i, 109), 90 * (i % 2)))
	w = [[-148.0, 4, 104.0]]; var n := 0; for q: Array in [[-148.2, 5.7, 108.0], [-146.8, 7.2, 112.6], [-142.0, 8.7, 114.4], [-137.2, 10.2, 112.4], [-135.8, 11.7, 107.6], [-139.0, 13.1, 103.6]]: w.append(bit(q[0], q[1], q[2], n % 2)); n += 1
	w.append([-142, 13.8, 108.4]); weg("bits2", w); licht("bucht3", Vector3(-142, 15.1, 109))

# ---------------------------------------------------------------- Datenbank: der Stamm der Eins
func regal(a: Vector2, b: Vector2, arten: Array) -> void:
	var d := b - a; var n := int(d.length() / 4.15); for i in n: var q := a + d.normalized() * (2.1 + 4.15 * i); glatt(glb("rack%d" % arten[i % arten.size()], g(q.x, q.y), rad_to_deg(atan2(-d.y, d.x))))
func ziffer(n: int, x: float, z: float, yaw: float) -> void: ent(s(Ziffernschirm.new(), {"stelle": n}), "Ziffer%d" % n, g(x, z), yaw); kasten(ent(StaticBody3D.new(), "Schirmkoerper", g(x, z), yaw), Vector3(1.8, 3.1, 0.6), Vector3(0, 1.55, 0))
func datenbank() -> void:
	laterne("Archiv", "Datenbank", g(-95.5, 57.0), PI); volk("Register", 10, "Frau Register", "register", -98.5, 51.0, 60, 1.1); fund_zeit(g(-90.0, 47.0, 0.5))
	# 1: Lasergang
	regal(Vector2(-83.9, 57.5), Vector2(-83.9, 32.2), [1]); regal(Vector2(-76.1, 57.5), Vector2(-76.1, 32.2), [1]); regal(Vector2(-84.0, 31.2), Vector2(-75.5, 31.2), [1])
	for i in 3: ent(s(Lasertor.new(), {"breit": 5.6, "phase": 0.3 * i, "takt": [0.8, 0.7, 0.6][i], "zu": 3.04}), "Lasertor%d" % i, g(-80.0, [53.0, 46.0, 39.0][i]))
	for i in 7: glatt(glb("laserdach", Vector3(-80.0, 11.44, 55.64 - 3.92 * i)))
	for i in 3: glb("lasersturz", g(-80.0, [53.0, 46.0, 39.0][i], 4.62)); neonlicht(Vector3(-80.0, 10.4, [49.5, 42.5, 35.0][i]), Color(1.0, 0.45, 0.35), 8.5, 1.7)
	licht("db1", g(-80.0, 34.0, 1.2)); line(Vector2(-80, 50), Vector2(-80, 48.8), 2); line(Vector2(-80, 43.2), Vector2(-80, 42), 2)
	# 6: falsch einsortiert. Regale stehen im Weg, gezogen wird immer genau ein Feld
	var feld := Rect2(-107, 33, 14, 16); for q: Array in [[-101, 45, 0], [-97, 39, 90]]: glatt(glb("rack2", g(q[0], q[1]), q[2]))
	for q: Array in [["a", -105, 35, -95, 47], ["m", -99, 37, -105, 43], ["z", -95, 33, -101, 41]]: ent(s(Ziehkiste.new(), {"feld": feld, "model": "kartei_" + q[0], "art": q[0]}), "Kartei_" + q[0], g(q[1], q[2])); ent(s(Druckplatte.new(), {"gruppe": "kartei", "model": "feld_" + q[0], "art": q[0]}), "Feld_" + q[0], g(q[3], q[4]))
	licht("db6", g(-106.0, 29.0, 1.2), "kartei")
	# 2: das grosse Karteiregal
	glatt(glb("karteiregal", g(-88.0, -20.0), 0)); var fuss := g(-88.0, -20.0); var bahn := [0, 1, 2, 3, 2, 1, 0, 1]; var w: Array = [[-93, 8, -13.0]]
	for k in 8:
		for c in 4:
			var h: bool = bahn[k] == c; var ort := fuss + Vector3(-4.95 + 3.3 * c, 0.35 + 2.1 * k, 0)
			if not h and ((k + c * 3) % 4 != 1 or k > 0 and bahn[k - 1] == c or k > 1 and bahn[k - 2] == c):      # nichts ueber den Stufen, sonst stoesst man sich den Kopf
				klotz("schublade_zu", ort - Vector3.UP * 0.02, Vector3(2.92, 1.82, 4.0), 0.91); continue
			ent(s(Schublade.new(), {"periode": 5.6, "offen": 2.9 if h else 1.4, "phase": fmod(1.0 - k * 0.16, 1.0) if h else fmod(k * 0.37 + c * 0.21, 1.0), "weit": 2.9}), "Schublade", ort)
			if h: w.append([-88.0 - 4.95 + 3.3 * c, 8 + 0.35 + 2.1 * k + 1.66, -16.6, "takt"])
	w.append([-89.6, 25.1, -20, "takt"]); weg("schubladen", w); licht("db2", fuss + Vector3(4.0, 18.3, 0)); 
	# 4: Tresor und die vier Bildschirme
	ent(Zahlenschloss.new(), "Tresor", g(-105.5, 4.0), 90); licht("db4", g(-105.7, 4.0, 1.3), "schloss"); ziffer(0, -76.2, 12.0, -90); ziffer(1, -108.6, 58.0, 90); ziffer(2, -75.6, -62.0, -90); ziffer(3, -131.6, -80.0, 90)
	regal(Vector2(-86, 17), Vector2(-86, 0), [0, 2, 0, 1]); regal(Vector2(-80, 17), Vector2(-80, 4), [1, 0, 2]); fremd("popup", g(-83, 8)); fremd("popup", g(-92, -4)); auge(g(-77.5, 2.0, 5.0), -60)
	# 3: der Ausreisser rennt oben seine Runden
	var pf: Array[Vector3] = []; for q: Array in [[-106, -40], [-106, -62], [-96, -62], [-96, -86], [-106, -86], [-106, -89.4], [-78, -89.4], [-78, -66], [-88, -66], [-88, -40], [-78, -40], [-78, -34], [-104, -34]]: pf.append(g(q[0], q[1], 0.02))
	ent(s(Ausreisser.new(), {"pfad": pf}), "Ausreisser", pf[0]); licht("db3", g(-92.0, -76.0, 1.3), "ausreisser"); laterne("Oben", "Oberes Archiv", g(-99.0, -31.6), PI)
	for q: Array in [[-102, -44, -102, -57], [-92, -44, -92, -57], [-84, -44, -84, -61], [-101, -66, -101, -82], [-84, -70, -84, -86], [-92.5, -70, -92.5, -72]]: regal(Vector2(q[0], q[1]), Vector2(q[2], q[3]), [0, 1, 2, 1])
	volk("Bote", 17, "Diskette Ulla", "ulla", -98.0, -64.5, 90, 0.9); fremd("wischer", g(-97, -50)); fremd("popup", g(-88, -80))
	# 5: fuenf Datenkaefer
	for q: Array in [[-78, 25], [-103, 14], [-79, -26], [-90, -54], [-119, -72]]: ent(Kaefer.new(), "Kaefer", g(q[0], q[1]))
	licht("db5", g(-94.0, 45.0, 1.2), "kaefer")
	# 7: Pressen, ganz im Nordwesten
	laterne("Pressen", "Pressen", g(-143.0, -52.0), PI); w = [[-140, 9, -71.6]]
	# Presse, Pause, zwei Pressen hintereinander, Pause, noch mal zwei. Innerhalb eines Paares laufen sie wie eine Welle
	for i in 8:
		var p := Vector3(-140, 10.4 + 1.5 * i, -76.4 - 5.2 * i); if i in [1, 4]: w.append(klotz("windplatte", p, Vector3(3.4, 0.45, 3.4), -0.22)); saeule(p - Vector3.UP * 1.2); continue
		glatt(glb("pressbett", p)); saeule(p - Vector3.UP * 0.6); w.append([p.x, p.y, p.z, "takt"]); if i == 7: weg("pressen", w); licht("db7", p + Vector3.UP * 1.2); continue
		ent(s(Presse.new(), {"takt": {0: 2.3, 2: 2.7, 3: 2.7, 5: 2.5, 6: 2.5}[i], "phase": {0: 0.0, 2: 0.5, 3: 0.04, 5: 0.6, 6: 0.12}[i]}), "Presse%d" % i, p)
	for q: Array in [[-107.6, 53.4, 0], [-86.5, 23.0, 1], [-76.3, 20.6, 2], [-108, -12, 1], [-126, -60, 0], [-114.5, -80, 2]]: voll("rack%d" % q[2], q[0], q[1], 90 * (q[2] % 2))
	line(Vector2(-92, 32), Vector2(-92, 20), 6); line(Vector2(-104, -18), Vector2(-104, -30), 5); line(Vector2(-131, -52), Vector2(-131, -62), 4)
func fund_zeit(p: Vector3) -> void: ent(s(AufsatzFund.new(), {"id": "zeit"}), "Zeitfund", p)

# ---------------------------------------------------------------- Glitch-Ecksee
func see() -> void:
	var w: Array = [[-76, 8, -8]]; var i := 0
	for q: Array in [[-70.6, 8.3, -10.0], [-66.0, 9.0, -13.4], [-62.0, 9.8, -17.6], [-62.6, 10.7, -23.0], [-66.8, 11.6, -26.6], [-66.0, 12.6, -32.0], [-61.4, 13.6, -35.4]]: w.append(fl(q[0], q[1], q[2], fposmod(1.0 - i * 0.31, 1.0), 4.4, 0.62)); i += 1
	w.append(platte(-57.0, 14.4, -39.0)); weg("flacker", w); licht("see1", Vector3(-57, 15.7, -39)); laterne("Seewest", "Westufer", g(-77.6, -4.0), PI * 0.5)
	# Trittsteine zur Seeinsel
	w = [[-45, 4, 23]]; for q: Array in [[-45, 3.6, 18.4], [-42.4, 3.2, 13.4], [-45.4, 3.0, 8.4], [-44, 3.0, 3.2], [-44, 3.2, -2.4]]: w.append(platte(q[0], q[1], q[2]))
	w.append([-44, 3, -8.6]); weg("seeinsel", w); laterne("Seeinsel", "Seeinsel", g(-36.0, -10.4), PI)
	for q: Array in [[-51, -12], [-37, -22], [-46, -18], [-51, -23.6], [-39, -13]]: fremd("virling", g(q[0], q[1]), {"bande": "kinder"})
	licht("see3", g(-45.0, -18.0, 1.3), "kinder"); fremd("wischer", g(-6, 40)); fremd("virling", g(4, 30)); auge(Vector3(-32.0, 7.2, 25.0), 180, 0.8)
	# 4: Wuerfelfall hinter der Insel
	w = [[-46, 3, -24.6]]; for q: Array in [[-46, 3.0, -30.4], [-46, 3.2, -36.0]]: w.append(platte(q[0], q[1], q[2]))
	weg("fall0", w); ent(s(Wuerfelfall.new(), {"spalten": [Vector3(-2.5, 0, 0), Vector3(2.5, 0, 0), Vector3(0, 0, -4.4)] as Array[Vector3], "hoch": 23.0, "tempo": 0.8, "abstand": 5.0}), "Wuerfelfall", Vector3(-46, 0.9, -42.0)); platte(-46, 23.4, -51.6); platte(-43.4, 23.4, -51.6); platte(-46, 23.4, -54.2); platte(-43.4, 23.4, -54.2); licht("see4", Vector3(-44.6, 24.8, -53.4))
	# 2: Pixelfloss
	ent(Pixelfloss.new(), "Floss", Vector3(-35.0, 1.25, 18.4)); laterne("Floss", "Floßanleger", g(-35.0, 25.4), PI)
	for q: Array in [[Vector3(-30, 0.7, 6), Vector3(12, 0, 0), 5.0], [Vector3(-18, 0.7, -8), Vector3(-12, 0, 0), 4.4], [Vector3(-30, 0.7, -22), Vector3(13, 0, 0), 3.8], [Vector3(-22, 0.7, -38), Vector3(0, 0, 12), 4.8], [Vector3(-33, 0.7, -36), Vector3(14, 0, 0), 4.2]]: ent(s(Saegeblock.new(), {"travel": q[1], "period": q[2]}), "Saege", q[0])
	ent(Anlegesteg.new(), "Anlegesteg", Vector3(-23.0, 2.0, -52.3)); licht("see2", Vector3(-23.0, 3.3, -52.3), "floss")
	# 5: der unsichtbare Weg
	var pl: Array[Vector3] = [Vector3(-46, 3.9, 32.0), Vector3(-43.0, 4.0, 36.6), Vector3(-46.6, 4.2, 41.0), Vector3(-44.6, 4.5, 46.2), Vector3(-39.6, 4.8, 48.6), Vector3(-34.8, 5.1, 51.4), Vector3(-29.8, 5.4, 53.6)]; w = [[-45, 4, 26.6]]; for q in pl: w.append([q.x, q.y, q.z])
	var bl: Array[Vector3] = [Vector3(-45, 4, 27)]; bl.append_array(pl); ent(s(Suchlicht.new(), {"platten": pl, "bahn": bl, "gruppe": "weg", "ende": Vector3(-24.6, 5.8, 55.4)}), "Suchlicht", g(-55.0, 39.0)); w.append(platte(-24.6, 5.8, 55.4)); weg("unsichtbar", w); licht("see5", Vector3(-24.6, 7.1, 55.4), "weg")
func feder_neon(p: Vector3, h: float) -> void: ent(s(SpringPad.new(), {"height": h, "model": "spring"}), "Feder", p)

# ---------------------------------------------------------------- Bauteilwald: der Norden der Null
func bauteilwald() -> void:
	laterne("Wald", "Bauteilwald", g(12.0, -70.0), PI); volk("Volta", 14, "Volta", "volta", 12.6, -78.0, -40)
	# 1: Leitungen
	ent(s(Leitungsfeld.new(), {"plan": "egeeteegggeteeeg", "dreh": "0120310213021302", "ein": 0, "raus": 3, "akku": g(-6.6, -90.0) - g(1.0, -90.0), "lampe": g(8.6, -81.0) - g(1.0, -90.0)}), "Leitungen", g(1.0, -90.0)); voll("akku", -6.6, -90.0, 90); licht("wald1", g(8.6, -84.6, 1.3), "strom")
	# 2: Kondensatoren schiessen ihn hoch, von Baustein zu Baustein
	var ps := [Vector3(60, 6, -70), Vector3(66, 13.0, -75), Vector3(60, 20.0, -80), Vector3(66, 27.0, -85)]
	for i in 4:
		if i > 0: glatt(glb("chip1", ps[i] + Vector3(0.0, -1.6, 0), 90 * (i % 2))); saeule(ps[i] - Vector3.UP * 1.7)
		ent(s(Abschuss.new(), {"height": 8.2, "laden": 1.4 - 0.15 * i}), "Abschuss", ps[i] + (Vector3(-1.0, 0, 0) if i > 0 else Vector3.ZERO))
	glatt(glb("chip1", Vector3(60, 32.4, -90))); saeule(Vector3(60, 32.3, -90)); licht("wald2", Vector3(60, 35.3, -90)); laterne("Kondensator", "Kondensatoren", g(55.0, -68.0), PI)
	# 3: Und, oder, nicht
	ent(Logikplatine.new(), "Logik", g(116, -80)); licht("wald3", g(116, -88.4, 1.3), "logik"); laterne("Logik", "Logikplatine", g(103.0, -72.0), PI)
	# 4: vier durchgedrehte Einheiten
	for q: Array in [[8, -66.6 - 8], [36, -70], [74, -72], [94, -70]]: fremd("wischer", g(q[0], q[1]), {"gruppe": "einheiten", "roam": 5.0})
	licht("wald4", g(48.0, -69.0, 1.3), "einheiten")
	# 5: Kabeltanz auf dem Eiland im Norden
	ent(s(Kabeltanz.new(), {"radius": 7.0}), "Kabeltanz", g(60, -119)); licht("wald5", g(60, -124.6, 1.3), "kabel"); weg("nordinsel", [[60, 6, -98.5], platte(60, 7.0, -103.0), platte(61, 8.0, -107.8), [60, 9, -113.4]]); laterne("Nord", "Insel im Norden", g(54.0, -113.4), PI)
	# Baeume und Bauteile
	for q: Array in [["led_baum1", -6, -72], ["led_baum0", 20, -68], ["led_baum3", 28, -94], ["led_baum2", 52, -94], ["led_baum1", 74, -92], ["led_baum0", 84, -70], ["led_baum3", 106, -92], ["led_baum1", 130, -70], ["led_baum2", 132, -92], ["elko_klein0", 26, -71], ["elko_klein1", 30, -88], ["elko_klein2", 24.6, -73.4], ["elko_klein1", 90, -88], ["elko_klein0", 94, -82], ["spule", 72, -80], ["transistor", 44, -72.4], ["transistor", 47.6, -94], ["quarz", 18, -92], ["quarz", 80, -66], ["stiftleiste", 100, -94], ["stiftleiste", 88, -65], ["smd0", 14, -86], ["smd2", 56, -78], ["smd1", 40, -66], ["chip2", 34, -78], ["chip0", 40, -86], ["glasfaser0", -10, -80], ["glasfaser1", 68, -66], ["glasfaser2", 98, -66], ["glasfaser0", 122, -66]]: voll(q[0], q[1], q[2], rng.randf_range(0, 360) if not str(q[0]).begins_with("chip") else 90.0)
	glatt(glb("widerstand0", g(46.6, -83, -2.0), 90)); glatt(glb("widerstand1", g(92, -70.5), 20)); fremd("virling", g(30, -80)); fremd("popup", g(76, -86)); fremd("virling", g(110, -66)); auge(g(38, -87, 4.0), 90); line(Vector2(48, -84), Vector2(58, -84), 5); line(Vector2(38, -84), Vector2(34, -90), 4)

# ---------------------------------------------------------------- Luefterpark: der Osten der Null
func luefterpark() -> void:
	laterne("Wind", "Lüfterpark", g(108.0, -16.0), PI * 0.5); volk("Wendel", 16, "Wendel", "wendel", 110.0, -10.0, -60)
	# 1: von Aufwind zu Aufwind, ueber den Wolken
	var au := [[g(128, 74), 8.0, "luefter0", 0.0], [Vector3(141.0, 8.5, 74), 9.0, "luefter0", 0.0], [Vector3(151.6, 15.5, 76), 9.0, "luefter1", 0.0], [Vector3(154.0, 23.0, 65.4), 9.0, "luefter0", 0.0]]
	for i in 4: ent(s(Aufwind.new(), {"gross": 6.0 if au[i][2] == "luefter0" else 4.0, "hoch": au[i][1], "model": au[i][2]}), "Aufwind", au[i][0]); saeule(au[i][0]) if i > 0 else null
	glatt(glb("windplatte", Vector3(146, 32.6, 57.6))); saeule(Vector3(146, 31.4, 57.6)); licht("wind1", Vector3(146, 33.9, 57.6)); 
	# 2: zwei grosse Rotoren
	ent(s(Rotor.new(), {"tempo": 0.45}), "Rotor", Vector3(124, 10.4, 12)); ent(s(Rotor.new(), {"tempo": -0.6}), "Rotor2", Vector3(126, 12.9, -3.6)); glatt(glb("bahn_pfeiler", Vector3(124, 9.8, 12))); glatt(glb("bahn_pfeiler", Vector3(126, 10.6, -3.6)))
	weg("rotor", [[117, 5, 28.6], klotz("windplatte", Vector3(117.4, 7.3, 25), Vector3(3.4, 0.45, 3.4), -0.22), klotz("windplatte", Vector3(121.8, 9.5, 23.4), Vector3(3.4, 0.45, 3.4), -0.22)]); saeule(Vector3(117.4, 6.1, 25)); saeule(Vector3(121.8, 8.3, 23.4)); licht("wind2", Vector3(126, 14.7, -3.6)); laterne("Rotor", "Rotoren", g(115.6, 27.0), PI)
	# 3: das Eiland im Osten
	for q: Array in [[Vector3(163, 12.4, -9.4), -40, "w2"], [Vector3(151.6, 19.0, -15.4), 0, "w3"]]: saeule(q[0]); ent(s(Windscheibe.new(), {"gruppe": q[2], "zeit": 7.5}), "Windscheibe_" + q[2], q[0], q[1])
	for q: Array in [["w2", 160.4, 10.9, 1.0], ["w2", 164.6, 12.7, -2.6], ["w2", 168.6, 14.4, -6.4], ["w3", 166.4, 17.2, -13.4], ["w3", 161.6, 19.0, -16.6], ["w3", 156.4, 20.8, -14.0]]: ent(s(Zeitkeks.new(), {"gruppe": q[0], "model": "windplatte", "masse": Vector3(3.4, 0.45, 3.4), "rest_fx": "pixel"}), "Ausfahrplatte", Vector3(q[1], q[2], q[3]))
	klotz("windplatte", Vector3(168.0, 15.6, -9.6), Vector3(3.4, 0.45, 3.4), -0.22); saeule(Vector3(168, 14.4, -9.6)); klotz("windplatte", Vector3(152.6, 22.2, -10.0), Vector3(3.4, 0.45, 3.4), -0.22); saeule(Vector3(152.6, 21.0, -10.0)); licht("wind3", Vector3(152.6, 23.5, -10.0)); laterne("Osten", "Insel im Osten", g(151.0, 0.0), PI)
	# 4: Ringe auf Zeit
	var ri: Array[Vector3] = [g(112, 84, 1.9), g(119.5, 88, 2.4), g(127, 84, 3.4), Vector3(120.0, 9.2, 80.0), Vector3(113, 13.6, 76.0), Vector3(108, 11.4, 69.5), Vector3(106.4, 8.4, 63.0), g(109.0, 56.0, 1.9)]
	ent(s(Ringlauf.new(), {"ringe": ri, "drehung": [90.0, 75.0, 110.0, 120.0, 0.0, 40.0, 10.0, -20.0] as Array[float], "liegend": [4] as Array[int], "zeit": 30.0}), "Ringlauf", g(105.5, 80.0)); ent(s(Aufwind.new(), {"gross": 6.0, "hoch": 10.0, "model": "luefter0"}), "Aufwind", g(113, 76)); licht("wind4", g(105.5, 84.0, 1.3), "windringe"); laterne("Ringe", "Ringstrecke", g(103.4, 88.0), PI)
	for q: Array in [["luefter2", 126, -48], ["luefter1", 108, -50], ["luefter0", 130, 44]]: glb(q[0], g(q[1], q[2]))
	for q: Array in [["windsack", 105, -28], ["windsack", 131, 24], ["windsack", 133, 92], ["heizrohr", 104, -44], ["heizrohr", 124, 50], ["heizrohr", 104, 32], ["glasfaser1", 131, -8], ["glasfaser2", 106, 50], ["kabeltrommel", 112, -28], ["kabeltrommel", 125, 28]]: voll(q[0], q[1], q[2], rng.randf_range(0, 360))
	fremd("popup", g(112, 0)); fremd("wischer", g(126, 20)); fremd("virling", g(118, -20)); fremd("virling", g(110, 46)); fremd("wischer", g(124, 90)); auge(g(120, 34, 4.4), 200); line(Vector2(108, -26), Vector2(108, -46), 5); line(Vector2(122, -18), Vector2(122, -30), 4)

# ---------------------------------------------------------------- Tastenfeld: der Sueden der Null
func tastenfeld() -> void:
	laterne("Tasten", "Tastenfeld", g(36.0, 89.0), PI); volk("Tippi", 13, "Tippi", "tippi", 27.0, 87.4, 160); ent(Tastatur.new(), "Tastatur", g(36.0, 74.0)); licht("taste1", g(36.0, 86.4, 1.3), "wort"); licht("taste2", g(30.0, 91.0, 1.3), "raetsel")
	ent(s(Tastensturm.new(), {"plan": ["opo.opo", "poo.oop", "opopooo", "opo.opo", "p.ooo.p", "oopopoo"] as Array[String]}), "Tastensturm", Vector3(50, 3.4, 103.6)); licht("taste3", g(50.0, 97.4, 1.3), "sturm"); 
	voll("riesenmaus", 86, 82, 200); voll("riesenmaus", 0, 88, 40, 0.8); for q: Array in [["taste", 72, 90], ["taste_dunkel", 76, 72], ["taste", 4, 72], ["taste_mittel", 66, 68], ["taste_dunkel", 96, 90], ["taste", 90, 68]]: klotz(q[0], g(q[1], q[2]), Vector3(4.6 if q[0] == "taste_mittel" else 2.8, 0.9, 2.8), 0.45, rng.randf_range(-20, 20))
	fremd("virling", g(80, 76)); fremd("popup", g(70, 84)); fremd("virling", g(8, 80)); line(Vector2(60, 66), Vector2(60, 78), 5); voll("glasfaser1", 98, 64, 0); voll("glasfaser2", -8, 90, 0); voll("kabeltrommel", 78, 92, 30)

# ---------------------------------------------------------------- Knoepfe: Reihen auf den Wegen, Ringe um Sehenswertes, ein paar oben auf den Daechern
func kreis(x: float, z: float, r: float, n: int) -> void: for i in n: coins([g(x + cos(TAU * i / n) * r, z + sin(TAU * i / n) * r, 0.75)])
func knoepfe() -> void:
	for q: Array in [[-82, 80, -92, 72, 5], [-104, 88, -112, 80, 4], [-70, 74, -60, 74, 4], [-90, 60, -90, 52, 4], [-104, 47, -106, 40, 3], [-92, 4, -92, -6, 4], [-106, 8, -106, 0, 3], [-82, -34, -82, -44, 4], [-100, -54, -100, -60, 3], [-122, -70, -130, -70, 4],
		[-8, 48, 2, 48, 4], [8, 22, 16, 22, 3], [8, -6, 8, -20, 5], [-4, -40, -4, -52, 4], [40, -56, 40, -50, 3], [20, -84, 28, -84, 4], [84, -78, 92, -78, 4], [110, -88, 120, -88, 4], [96, -20, 90, -20, 2],
		[108, 4, 108, 16, 5], [124, 40, 124, 48, 4], [130, 60, 130, 68, 3], [116, 92, 126, 92, 4], [82, 66, 92, 66, 4], [10, 86, 20, 92, 4], [50, 66, 42, 66, 3], [54, 90, 62, 90, 4],
		[44, -34, 44, -42, 3], [76, -23, 84, -23, 4], [72, 20, 84, 20, 5], [31, -8, 31, -14, 2]]: line(Vector2(q[0], q[1]), Vector2(q[2], q[3]), q[4])
	kreis(62, 2, 5.0, 8); kreis(-90, 47, 2.6, 6); kreis(-3, 72, 3.0, 6)
	for q: Vector3 in [Vector3(-70.6, 10.0, -10), Vector3(-62, 11.5, -17.6), Vector3(-66.8, 13.3, -26.6), Vector3(-61.4, 15.3, -35.4), Vector3(46, 23.0, 32.0), Vector3(40.0, 22.0, 2.0), Vector3(47, 26, -21.8), Vector3(73, 36, 1.6), Vector3(75.6, 36, 3.6), Vector3(75, 26, 10)]: coins([q])
