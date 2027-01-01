extends "res://tools/build_traum.gd"
## Baut scenes/aqua.scn. Aufruf: godot --headless --fixed-fps 60 --path . res://tools/build_aqua.tscn
const WASSER := 40.0
const RAND := 47.0

func umgebung() -> void:
	super(); var pm := ((lvl.get_node("Umgebung") as WorldEnvironment).environment.sky.sky_material as ShaderMaterial); pm.shader = load("res://shaders/sky.gdshader"); pm.set_shader_parameter("pano", load("res://assets/textures/sky.hdr"))
func build() -> void:
	rng.seed = 117; lvl = Node3D.new(); lvl.name = "Aqua"; lvl.set_script(load("res://scripts/aqua.gd")); umgebung()
	var ms: Array = []; var gl := glb("gelaende_aqua", Vector3.ZERO); gl.name = "Gelaende"
	for m: MeshInstance3D in gl.find_children("*", "MeshInstance3D", true, false): ms.append([m, m.position])
	belegt.clear(); bo = Boden.aus(ms, -101, -81, 101, 81); print("boden ", ResourceSaver.save(bo, "res://assets/welt/boden_aqua.res", ResourceSaver.FLAG_COMPRESS)); lvl.set("boden", load("res://assets/welt/boden_aqua.res"))
	becken()
	futterinsel(); kiesgarten(); rennstrecke(); schloss(); oberflaeche(); wald(); taucher(); filterwerk(); orgelsaal(); bewuchs(); pflanzen(); mehr_knoepfe("aqua")
	ent(Nilo.new(), "Nilo", Vector3(2.0, WASSER + 0.75, 63.0)); glb("boat", Vector3(6.5, 39.85, 70.0), 0, 1.6).name = "Boot"
	lvl.set_meta("wege", wege); lvl.set_meta("ringe", ringe); var ps := PackedScene.new(); var er := ps.pack(lvl); print("pack ", er); print("save ", ResourceSaver.save(ps, "res://scenes/aqua.scn", ResourceSaver.FLAG_COMPRESS)); get_tree().quit()
func tier(art: String, p: Vector3, yaw := 0.0, extra := {}) -> void: ent(s({"kugelfisch": Kugelfisch, "seeigel": Seeigel, "muraene": Muraene, "krabbe": Zwickkrabbe, "laternenfisch": Laternenfisch, "muschel": Muschel, "schwarm": Schwarm, "blasen": Blasen, "stroemung": Stroemung, "krake": Tarnkrake}[art].new(), extra), {"kugelfisch": "Kugelfisch", "krabbe": "Zwickkrabbe"}.get(art, art.capitalize()), p, yaw)
## Hoehe auf der Futterinsel
func fi(x: float, z: float, up := 0.0) -> Vector3: return Vector3(x, WASSER + 0.62 + up, z)
func futterinsel() -> void:
	glb("futterinsel", Vector3(0, WASSER, 60)); glb("futterdose", fi(-7.2, 64.5), 24, 1.9); glatt(glb("hochsitz", fi(8.0, 54.5), -118)); glb("regeltafel", fi(-4.6, 52.6), 200)
	laterne("Ankunft", "Futterinsel", fi(-1.6, 66.2), PI); volk("Quack", 29, "Bademeister Quack", "quack", 0, 0, 0); var q := lvl.get_node("Quack") as Node3D; q.position = fi(4.6, 55.4); q.rotation.y = deg_to_rad(200)
	volk("Gluck", 26, "Herr Gluck", "gluck", 0, 0, 0); q = lvl.get_node("Gluck"); q.position = fi(-2.8, 56.0); q.rotation.y = deg_to_rad(160)
	ent(s(Abreise.new(), {"raus": Vector3(1.5, WASSER + 0.7, 66.5), "radius": 2.2, "hoch": 3.0}), "Abreise", Vector3(5.6, WASSER + 0.4, 68.4))
	coins([fi(-4, 60, 0.7), fi(-5, 62, 0.7), fi(5, 60, 0.7), fi(6.2, 62, 0.7)]); for i in 5: coins([Vector3(0, 38.2 - i * 1.9, 41.0 - i * 2.2)])
const GASSE := [[-27.5, 35.5, 0, 200], [-37.0, 29.6, 1, 10], [-46.5, 34.6, 2, 170], [-56.5, 36.0, 0, -20], [-66.5, 43.6, 1, 190], [-76.0, 38.8, 2, 15]]
func kiesgarten() -> void:
	# ---- Dorf
	laterne("Kiesgarten", "Kiesgarten", g(-2.5, 33.5), PI); glatt(glb("rathaus", g(2, 15.5), 0)); glatt(glb("topfhaus0", g(-13.5, 19.0), 58)); glatt(glb("topfhaus1", g(16.5, 21.5), -62)); glatt(glb("topfhaus2", g(-14.5, 32.0), 112)); glatt(glb("kokoshaus", g(17.0, 33.5), -128))
	volk("Tonkrug", 27, "Frau Tonkrug-Schmidt", "tonkrug", 4.8, 24.2, 20); volk("Posthorn", 32, "Frau Windung", "post", -8.6, 27.4, 120); volk("Fritz", 34, "Putzer-Fritz", "fritz", 11.8, 29.6, -110); volk("Kurt", 33, "Kurt", "kurt", -5.5, 21.5, 40)
	for i in 14: var w := TAU * i / 14.0; coins([g(2 + sin(w) * 9.5, 26 + cos(w) * 7.0, 0.8)])
	# ---- Laden im Spielzeug-U-Boot
	ent(s(Laden.new(), {"bude": "uboot", "form": 30, "wer": "Perla", "hut": "taucherhelm", "hut_y": 1.14, "topf": "schuppeneimer", "theke": Vector3(0.9, 1.73, 1.45), "platz": Vector3(-0.6, 1.19, 0.0), "staender": "helmstaender", "lampe": Vector3(0, 3.5, 0.5), "hell": 3.0, "matte_modell": "matte_aqua"}), "Laden", g(32.0, 46.5), -150)
	# ---- Die alte Truhe mit der Blubberhupe
	glb("truhe_alt", g(-33, 51.6), 176).name = "TruheAlt"; ent(s(AufsatzFund.new(), {"id": "hupe"}), "Fund", g(-33, 50.0, 1.35)); laterne("AlteTruhe", "Alte Truhe", g(-27.6, 48.2), 0.6)
	# ---- Muschelgasse
	for i in GASSE.size(): var m: Array = GASSE[i]; tier("muschel", g(m[0], m[1], -0.05), m[3], {"art": m[2], "gruppe": "muscheln", "sek": [5.0, 4.4, 4.0, 3.6, 3.4, 3.2][i]})
	laterne("Gasse", "Muschelgasse", g(-22.5, 40.8), -2.0); licht("kies1", g(-82.0, 40.0, 1.6), "muscheln"); tier("krabbe", g(-32, 32.5, 0.1)); tier("krabbe", g(-60.5, 40, 0.1)); tier("krabbe", g(-71, 41.5, 0.1)); tier("muraene", g(-51.5, 29.6, 1.2), 0, {"lang": 5.5}); tier("muraene", g(-62.0, 47.2, 1.2), 180, {"art": 1, "lang": 5.5})
	for q in [[-24, 38], [-30, 33], [-41, 31.5], [-50, 33.5], [-60, 39], [-71, 41.5], [-79, 40.3]]: coins([g(q[0], q[1], 1.0), g(q[0] - 1.6, q[1], 1.0)])
	# ---- Oelsardinen, suedoestlich
	ent(Sardinen.new(), "Sardinen", g(66.0, 61.0), 18); glatt(glb("sardinendose", g(66.0, 61.0), 18)); volk("Oelsardinen", 31, "Die Ölsardinen", "sardinen", 58.6, 64.6, 120); licht("kies2", g(66.0, 61.0, 5.4), "sardinen"); laterne("Start", "Rennstrecke", g(50.5, 64.5), 2.4)
	# ---- Unter dem Kies
	for q in [[-78, 62, 20], [-48, 67, 190]]: glatt(glb("brunnenrohr", g(q[0], q[1]), q[2]))
	laterne("Brunnen", "Brunnen im Kies", g(-71.5, 58.0), 0.8); bodenfilter()
	# ---- Vulkan: Aufzug zur Oberflaeche
	glatt(glb("vulkan", g(6, -14))); var vo := g(6, -14, 8.0); tier("blasen", vo, 0, {"radius": 1.7, "hoch": WASSER - vo.y, "trage": 11.0, "zahl": 190, "gross": 0.24, "tempo": 7.0, "spritzt": true, "wurf": 15.5})
	# ---- Kugelfische, Schwaerme, Blubbersteine
	for q in [[-22, 12.0, 24, 0], [28, 10.5, 20, 1], [38, 13, 32, 2], [-46, 9.5, 45, 3], [-4, 15, 2, 4], [22, 17, 2, 0], [20, 9.5, 58, 1]]: tier("kugelfisch", Vector3(q[0], q[1], q[2]), 0, {"art": q[3]})
	for q in [[12, 17, 32, 0, 30], [-30, 15, 22, 1, 26], [40, 14, 50, 2, 24], [-62, 15, 55, 3, 26], [-8, 24, -24, 0, 34], [20, 26, -30, 2, 30]]: tier("schwarm", Vector3(q[0], q[1], q[2]), 0, {"art": q[3], "zahl": q[4], "weit": Vector3(5.5, 1.8, 4.5)})
	for q in [[-9.5, 14.0], [21.5, 28.0], [37.5, 38.0], [-41, 47.5], [47, 60.5], [-66, 53]]: glb("luftstein", g(q[0], q[1]), q[0] * 20); tier("blasen", g(q[0], q[1], 0.5), 0, {"radius": 0.5, "hoch": WASSER - 0.5 - y(q[0], q[1]), "zahl": 46, "gross": 0.11, "tempo": 3.6, "weich": 55.0})
## Gaenge unter dem Kies: Zelle (0, 0, 0) liegt unter dem westlichen Steigrohr, Zellmass 5 x 4,6 x 5
const KF := Vector3(-78, -4.0, 62)
func kf(i: float, j: float, k := 0.0, up := 0.0) -> Vector3: return KF + Vector3(i * 5.0, k * 4.6 + up, -j * 5.0)
func igel(art: String, p: Vector3, extra := {}, dreh := Vector3.ZERO) -> void: tier("seeigel", p, 0, {"art": art}.merged(extra, true)); (lvl.get_child(-1) as Node3D).rotation = dreh
## Kajuetenlampe an Wand oder Decke (dreh in Grad, ohne Drehung schaut sie nach +z), dazu ihr Licht
func lampe_(p: Vector3, dreh: Vector3, farbe: int, r := 9.0, e := 1.8) -> void:
	var l := glb("lampe_" + ["gruen", "blau", "warm"][farbe], p); l.rotation = dreh * PI / 180.0; neonlicht(p + Basis.from_euler(dreh * PI / 180.0) * Vector3(0, 0, 0.75), [Color(0.35, 0.95, 0.55), Color(0.35, 0.85, 1.0), Color(1.0, 0.78, 0.45)][farbe], r, e)
func bodenfilter() -> void:
	glatt(glb("bodenfilter", KF)); laterne("Filterboden", "Unter dem Kies", kf(2.0, 2.0, 0, -2.3) + Vector3(0, 0, -1.5), 1.2); licht("kies5", kf(3.5, 0, -1, 0.2))
	# Westlicher Gang: pendelnder Igel, rollender Igel, kreisende an der Ecke. Oestlicher Gang: zwei Muraenen und ein Pendel
	igel("pendelt", kf(1, 1, 0, 2.0), {"lang": 2.3, "sek": 2.6, "winkel": 1.0}); igel("laeuft", kf(1, 2, 0, -1.3) + Vector3(-1.0, 0, 0), {"hin": Vector3(5.4, 0, 0), "sek": 3.4}); igel("laeuft", kf(1, 2, 0, 1.2) + Vector3(4.4, 0, 0), {"hin": Vector3(-5.4, 0, 0), "sek": 3.4, "form": 1})
	igel("pendelt", kf(5, 1.5, 0, 2.0), {"lang": 2.3, "sek": 2.4, "winkel": 1.0, "form": 1}); tier("muraene", kf(6, 1, 0, 0.2) + Vector3(2.4, 0, 0), -90, {"lang": 4.0, "art": 1}); tier("muraene", kf(4, 2, 0, -0.3) + Vector3(0, 0, -2.4), 0, {"lang": 3.8})
	igel("kreist", kf(3, 2, 0, 0), {"lang": 1.55, "sek": 3.2}); igel("kreist", kf(3, 1, -0.5, 0), {"lang": 1.45, "sek": 3.6, "form": 1}); igel("kreist", kf(3, 1, -0.5, 0), {"lang": 1.45, "sek": 3.6, "phase": 0.5})
	# Kammer: ein Kaefig aus drei Ringen dreht sich um das Licht
	var m := kf(3.5, 0, -1, 0.2)
	for i in 4: igel("kreist", m, {"lang": 2.5, "sek": 5.2, "phase": i / 4.0})
	for i in 3: igel("kreist", m, {"lang": 2.5, "sek": 6.4, "phase": i / 3.0, "form": 1, "gross": 0.9}, Vector3(PI / 2, 0, 0))
	for q in [[2, 0], [4, 1], [2, -1], [4, -1]]: igel("steht", kf(q[0], q[1], -1, -1.7) + Vector3(0.8, 0, 0.6), {"form": int(q[0]) % 2})
	for q in [[0, 0, 0], [1, 0, 0], [1, 1, -0.3], [2, 2, 0], [5, 2, 0], [6, 0, 0], [-1, 0, 0], [-1, -1, 0], [7, 0, 0]]: coins([kf(q[0], q[1], q[2], -0.8), kf(q[0] + 0.25, q[1], q[2], -0.8)])
	for q in [[0, 0, 0, 1], [1, 2, 0, 0], [3, 2, 0, 1], [6, 0, 0, 1], [5, 1.5, 0, 0], [3, 1, -1, 1], [3.5, -0.6, -1, 2], [7, 0, 0, 0], [-1, -1, 0, 0]]: lampe_(kf(q[0], q[1], q[2], 2.02), Vector3(90, 0, 0), q[3], 8.5, 1.9)
const RINGE := [[40, 8.5, 58], [18, 9.5, 52], [-8, 11.0, 50], [-33, 13.0, 44], [-53, 17.0, 30], [-60, 20.5, 13], [-54, 26.0, -10], [-30, 27.5, -14], [-8, 24.0, -12], [12, 22.5, -18], [32, 25.0, -34], [56, 30.0, -32], [82, 27.0, -14], [84, 20.0, 12], [72, 14.0, 34]]
func rennstrecke() -> void:
	var r: Array[Vector3] = []; for q in RINGE: r.append(Vector3(q[0], q[1], q[2]))
	glatt(glb("startbogen", g(56, 56), 90)); ent(s(Rennen.new(), {"ringe": r, "start": g(56, 56, 3.4), "blick": -PI / 2, "stroeme": [Vector2i(1, 3), Vector2i(6, 8), Vector2i(9, 10), Vector2i(11, 13)] as Array[Vector2i]}), "Rennen", Vector3.ZERO); licht("kies3", g(51.0, 56, 3.4), "turbo"); licht("kies4", g(48.5, 57.5, 3.4), "turbo_schnell")
# ---------------------------------------------------------------- Plastikschloss, Mitte (-62, 7, -12)
const TURM := Vector3(-78, 7.1, -34)
const TURM_W := 20.0
func tp(a: float, q: float, u: float) -> Vector3: return TURM + Basis(Vector3.UP, deg_to_rad(TURM_W)) * Vector3(sin(a) * q, u, cos(a) * q)
func kugel_(a: float, q: float, u: float, r: float, bahn := Vector3.ZERO, sek := 5.0, ph := 0.0, nach := "") -> void:      # bahn: x = im Kreis, y = hoch, z = nach aussen
	var b := Basis(Vector3.UP, deg_to_rad(TURM_W) + a) * bahn; ent(s(Wasserkugel.new(), {"radius": r, "bahn": b, "sek": sek, "phase": ph, "nach": nach}), "Kugel", tp(a, q, u))
func schloss() -> void:
	for n: String in ["burg_sued", "burg_ost", "burg_nord", "burg_west"]: glatt(glb(n, Vector3(-62, 7, -12)))
	glatt(glb("torhaus", Vector3(-60, 7, 14))); laterne("Schlosstor", "Plastikschloss", g(-55.0, 20.5), 2.8)
	# ---- Hof: Hauklotz
	ent(Hauklotz.new(), "Hauklotz", Vector3(-61, 7.05, -5), 20); licht("burg4", Vector3(-61, 9.8, -5), "hauklotz")
	# ---- der trockene Turm
	glatt(glb("hauptturm", TURM, TURM_W)); glatt(glb("turm_innen", TURM, TURM_W)); ent(s(Trockenraum.new(), {"halb": Vector3(11.35, 29.5, 11.35), "rund": true, "stand": 3.0}), "Turmwasser", TURM)
	laterne("Turm", "Der trockene Turm", tp(0.05, 9.9, 3.6), deg_to_rad(TURM_W) + 1.4); laterne("Turmmitte", "Turm, halbe Höhe", tp(3.72, 9.9, 17.0), deg_to_rad(TURM_W) + 4.6)
	kugel_(1.10, 7.0, 6.6, 2.1); kugel_(1.85, 7.2, 9.2, 1.9); kugel_(2.60, 7.2, 11.6, 1.8, Vector3(0, 2.6, 0), 4.2); kugel_(3.35, 6.2, 13.4, 1.7, Vector3(3.2, 0, 0), 4.6); kugel_(4.15, 7.2, 15.4, 1.7)
	licht("burg2", tp(3.2, 9.8, 18.5)); kugel_(0.0, 0.0, 9.6, 2.3, Vector3(0, 14.4, 0), 13.0, 0.0, "burg2")
	kugel_(4.60, 7.0, 19.6, 1.45, Vector3(0, 2.6, 0), 3.8); kugel_(5.30, 7.0, 21.6, 1.35, Vector3(3.4, 0, 0), 4.0, 0.3); kugel_(6.00, 7.0, 23.6, 1.30, Vector3(0, 3.2, 0), 3.4, 0.6); kugel_(6.62, 6.4, 25.0, 1.25, Vector3(0, 0, 4.0), 3.2, 0.2); licht("burg3", tp(0.9, 9.8, 27.5))
	for q in [[1.9, 5.5, 2], [3.9, 7.0, 1], [5.6, 6.0, 2], [0.6, 12.5, 1], [2.6, 15.0, 2], [5.0, 13.0, 1], [1.6, 20.5, 2], [4.2, 22.0, 1], [6.0, 27.0, 2], [3.0, 27.0, 1]]: lampe_(tp(q[0], 11.12, q[1]), Vector3(0, TURM_W + rad_to_deg(q[0]) + 180.0, 0), q[2], 12.0, 2.2)
	for q in [[0.35, 4.6], [0.5, 4.6], [3.05, 18.0], [3.5, 18.0]]: coins([tp(q[0], 9.6, q[1])])
	# ---- Flutkammern
	var o := Vector3(-43, 7.1, -38); glatt(glb("flutbau", o)); ent(Flutkammern.new(), "Flutkammern", o); licht("burg1", o + Vector3(-5.0, 16.9, -10.1)); ent(s(Ausweg.new(), {"id": "burg1", "haut": true}), "Ausweg", o + Vector3(-7.35, 16.44, -10.0), -90)
	laterne("Flut", "Die Flutkammern", g(-55.5, -29.5), 2.0); laterne("Flutoben", "Flutkammern, oben", o + Vector3(-5.2, 8.6, -3.6), 1.57)
	igel("pendelt", o + Vector3(3.9, 11.0, -0.5), {"lang": 4.6, "sek": 2.8, "winkel": 0.55}, Vector3(0, PI / 2, 0)); igel("laeuft", o + Vector3(8.9, 7.4, -4.0), {"hin": Vector3(0, 0, 7.0), "sek": 2.6, "form": 1}); igel("steht", o + Vector3(2.6, 0.75, -2.6), {}); igel("steht", o + Vector3(10.6, 0.75, 1.8), {"form": 1})
	igel("laeuft", o + Vector3(-1.4, 9.4, -13.0), {"hin": Vector3(0, 0, 5.8), "sek": 2.4}); igel("kreist", o + Vector3(8.0, 11.0, -10.1), {"lang": 2.6, "sek": 3.4, "form": 1}); igel("kreist", o + Vector3(8.0, 13.2, -10.1), {"lang": 2.6, "sek": -3.0}); igel("steht", o + Vector3(-3.2, 0.75, -7.6), {"form": 1})
	for q in [[-13.0, 7.0, 1.5, 90, 2], [-8.5, 7.5, -5.0, 0, 1], [0.0, 9.6, 4.0, 180, 2], [4.0, 6.5, -5.0, 0, 1], [9.4, 5.5, 4.0, 180, 2], [12.0, 9.8, -1.0, -90, 2], [12.0, 6.0, -10.1, -90, 1], [8.0, 17.6, -14.0, 0, 2], [0.8, 6.0, -14.0, 0, 1], [0.8, 17.6, -6.2, 180, 2], [-3.8, 17.8, -14.0, 0, 2], [-6.0, 7.0, -10.1, 90, 1]]: lampe_(o + Vector3(q[0], q[1], q[2]), Vector3(0, q[3], 0), q[4], 11.0, 2.2)
	coins([o + Vector3(-9, 1, 0), o + Vector3(-7, 1, -2), o + Vector3(-5.2, 9.4, 0), o + Vector3(0.4, 1, 1.5), o + Vector3(5, 1, 0), o + Vector3(10.8, 9.4, 2), o + Vector3(8, 4, -10), o + Vector3(8, 8, -10), o + Vector3(1.8, 2, -10), o + Vector3(1.8, 5, -10)])
	# ---- Glockenwand
	var w := Vector3(-78.8, 7, 9.5); glatt(glb("glockenwand", w, -48.7)); var u := w + Basis(Vector3.UP, deg_to_rad(-48.7)) * Vector3(0, 0, 13.0); ent(s(Glockenspiel.new(), {"uhr": Vector3(0, g(u.x, u.z).y - 7.0 - 0.06, 13.0)}), "Glockenspiel", w, -48.7); licht("burg5", g(u.x, u.z, 3.4), "glocken"); laterne("Glockenwand", "Die Glockenwand", g(u.x + 4.6, u.z + 4.0), -2.0)
	# ---- Zahnradschacht
	var t := Vector3(-40, 7.1, 14); glatt(glb("zahnturm", t)); laterne("Zahnrad", "Der Zahnradschacht", g(-35.6, 24.6), 2.6); licht("burg6", t + Vector3(2.7, 24.4, 0.6)); ent(s(Ausweg.new(), {"id": "burg6"}), "Ausweg", t + Vector3(0, 25.4, -6.62), 180)
	ent(s(Zahnradpaar.new(), {"tempo": 0.9, "luecke": 80.0, "modell": 0}), "Zahnradpaar", t + Vector3.UP * 6.4); ent(s(Zahnradpaar.new(), {"tempo": -1.15, "luecke": 80.0, "modell": 0}), "Zahnradpaar", t + Vector3.UP * 13.2); ent(s(Zahnradpaar.new(), {"tempo": 1.25, "luecke": 62.0, "modell": 2}), "Zahnradpaar", t + Vector3.UP * 19.8)
	igel("kreist", t + Vector3.UP * 9.9, {"lang": 3.0, "sek": 4.4}); igel("kreist", t + Vector3.UP * 16.6, {"lang": 3.0, "sek": -3.8, "form": 1}); igel("kreist", t + Vector3.UP * 16.6, {"lang": 3.0, "sek": -3.8, "phase": 0.5})
	for q in [[0.9, 3.6, 2], [3.8, 9.8, 1], [1.4, 11.0, 2], [5.2, 16.6, 1], [2.6, 18.0, 2], [4.4, 23.6, 2], [1.2, 24.4, 2]]: lampe_(t + Vector3(sin(q[0]) * 4.96, q[1], cos(q[0]) * 4.96), Vector3(0, rad_to_deg(q[0]) + 180.0, 0), q[2], 9.0, 2.2)
const BALKEN := 59.5
## Angel an der Suedkante des Lampenbalkens; gibt die Rutenspitze zurueck
func angel(x: float, art: int) -> Vector3: glb("angel%d" % art, Vector3(x, BALKEN, -13.0), 0); return Vector3(x, BALKEN + [4.34, 3.94, 3.94][art], -13.0 + [9.26, 5.26, 3.26][art])
func haken(x: float, art: int, h: float, hoch: float, extra := {}) -> void: var t := angel(x, art); extra["hoch"] = hoch; extra["leine"] = t; ent(s(Angelhaken.new(), extra), "Haken", Vector3(x + 0.5, h, t.z))
func pose_(x: float, art: int, h: float, form: int, halt: float, hin := Vector3.ZERO, sek := 4.0) -> void: var t := angel(x, art); ent(s(Pose.new(), {"leine": t, "form": form, "halt": halt, "hin": hin, "sek": sek}), "Pose", Vector3(x, h, t.z))
func oberflaeche() -> void:
	# ---- Delfinrunde
	var b: Array[Vector3] = [Vector3(-20, 44, -125), Vector3(-34, 34, -172), Vector3(-24, 16, 133), Vector3(-6, 8, 93), Vector3(12, 14, 58), Vector3(26, 28, 45)]; ent(s(Reifenlauf.new(), {"bojen": b}), "Reifenlauf", Vector3(0, WASSER, 0)); licht("ober1", Vector3(30, WASSER + 1.0, 32), "reifen")
	# ---- Angeln: im Zickzack an der Suedkante hinauf
	haken(-47.0, 1, 42.5, 6.6, {"ganz": 18.6, "id": "ober2"}); pose_(-53.5, 0, 49.4, 0, 1.5); pose_(-60.0, 1, 51.3, 1, 1.3, Vector3(1.8, 0, 0), 4.2); haken(-67.0, 0, 53.6, 4.0, {"pendel": 1.2}); pose_(-73.5, 1, 57.5, 2, 1.1); pose_(-80.0, 0, 58.7, 0, 1.0, Vector3(0, 0, 1.8), 3.6)
	var t := angel(-87.5, 2); ent(s(Haengeding.new(), {"model": "stiefel_gross", "leine": t, "oese": 2.66}), "Stiefel", Vector3(-87.5, BALKEN - 0.1, t.z)); licht("ober2", Vector3(-87.5, BALKEN - 0.6, t.z))
	glb("klapphocker", Vector3(-92.5, BALKEN, -17.0), 20); glb("wurmdose", Vector3(-90.2, BALKEN, -15.9), -30); glb("schild_angeln", Vector3(-44.2, BALKEN, -25.0), 35); laterne("Lampenbalken", "Auf dem Lampenbalken", Vector3(-50.0, BALKEN, -22.0), PI / 2)
	for i in 6: coins([Vector3(-84 + i * 5.2, BALKEN + 0.8, -20)])
	# ---- Heisse Roehren
	ent(Heissroehren.new(), "Heissroehren", Vector3(0, 56.0, -20)); licht("ober4", Vector3(52, BALKEN + 1.1, -20)); for i in 3: for k in [0, 2, 3, 5]: coins([Vector3((i - 1) * 29.4 - 12.25 + 4.9 * k, 60.3, -20 + [-1.6, 1.6, 0.0][(i + k) % 3])])
	for i in 7: coins([Vector3(60 + i * 5.5, BALKEN + 0.8, -20 + sin(i * 1.3) * 3.5)])
	# ---- Wasserball
	ent(Wasserball.new(), "Wasserball", Vector3(70, WASSER, 30)); licht("ober3", Vector3(70, WASSER + 1.0, 24.5), "wasserball")
var W_: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/aqua_wege.json"))
func bahn_(n: String) -> Array[Vector3]:
	var r: Array[Vector3] = []; for q: Array in W_[n]: r.append(Vector3(q[0], q[1], q[2]))
	return r
func wald() -> void:
	glb("tangtunnel", Vector3.ZERO); glatt(glb("rutsche", Vector3.ZERO)); glb("grotte", Vector3.ZERO); glatt(glb("billardtisch", TISCH))
	# ---- Tangtunnel: dunkel, Blaetter gehen nur bei Licht auf
	var T := bahn_("tang"); var TA := bahn_("tang_a"); var TB := bahn_("tang_b"); laterne("Tang", "Plastikwald", g(28.5, -23.5), 2.1); laterne("Tangkammer", "Im Tangtunnel", Vector3(38, 12.35, -4), 0.0)
	var qu: Array[Vector3] = []
	for q: Array in [[0, 8.0, 0.0, 1.3, 1.0], [1, 29.0, 1.2, 0.9, 0.9], [0, 47.5, 0.0, 1.4, 1.1], [1, 73.5, -0.9, 1.2, 1.0]]: var f := auf_(T, q[1]); ent(s(Qualle.new(), {"art": q[0], "gross": q[4]}), "Qualle", f.origin + f.basis.x * q[2] + f.basis.y * q[3]); qu.append(f.origin + f.basis.x * q[2] + f.basis.y * q[3])
	ent(s(Qualle.new(), {"art": 1}), "Qualle", TB[2] + Vector3(0, 0.9, 0)); qu.append(TB[2] + Vector3(0, 0.9, 0)); ent(s(Qualle.new(), {"art": 0, "gross": 1.2}), "Qualle", T[12] + Vector3(0, 2.6, 0))
	for q: Array in [[20.0, [0]], [40.5, [1]], [68.5, [2, 4]], [86.0, [3]]]: auf_ent(s(Tangvorhang.new(), {"braucht": q[1].size(), "vorn": auswahl_(qu, q[1])}), "Tangvorhang", T, q[0])
	for q: Array in [[25.0, 0.0, 2.6], [34.5, 0.5, 3.0], [57.0, 0.0, 3.4], [77.5, 0.0, 2.4], [81.5, 0.5, 2.4]]: auf_ent(s(Seeigel.new(), {"art": "kreist", "lang": 1.55, "sek": q[2], "phase": q[1], "form": 1}), "Seeigel", T, q[0], true)
	tier("laternenfisch", TA[2]); tier("laternenfisch", auf_(T, 62.0).origin + Vector3(0, 1.0, 0)); coins([TA[1], TA[1] + Vector3(-1.2, 0.2, -1.6), TB[1], TB[1] + Vector3(-1.6, 0, 0.9), TB[1] + Vector3(-3.0, -0.3, 1.8)])
	licht("wald1", T[12] + Vector3(1.2, -1.2, 0.6)); tier("stroemung", Vector3.ZERO, 0, {"punkte": punkte_(bahn_("tang_e"), 0.45), "radius": 2.3, "kraft": 13.0, "sammelt": 2.0})
	# ---- Stroemungsrutsche
	var RU := bahn_("rutsche"); var ru := Rutsche.new(); ru.punkte = PackedVector3Array(RU); ru.kreuze = [58.0, 104.0, 141.0, 186.0, 221.0]; ent(ru, "Rutsche", Vector3.ZERO); licht("wald2", RU[19] + Vector3(1.6, 0.4, -4.5), "rutsche"); licht("wald3", RU[19] + Vector3(-1.8, 0.4, -4.5), "perlen")
	for q: Array in [[34, -0.4], [47, -2.7], [76, -1.57], [90, -0.3], [91, -2.8], [117, -1.1], [126, -2.1], [158, -1.57], [165, -0.2], [172, -2.9], [203, -1.0], [207, -2.2], [236, -1.57]]: var f := auf_(RU, q[0]); ent(s(Seeigel.new(), {"form": int(q[0]) % 2, "gross": 0.95}), "Seeigel", f.origin + (f.basis.x * cos(q[1]) + f.basis.y * sin(q[1])) * 2.15)
	laterne("Rutsche", "Strömungsrutsche", g(89.5, 31.5), -2.4)
	# ---- Anemonengrotte
	for q: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://tools/aqua_anemonen.json")):
		var n := Vector3(q.n[0], q.n[1], q.n[2]); var h := Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT; var x := h.cross(n).normalized(); var a := s(Anemone.new(), {"art": int(q.g) % 2, "gross": clampf(float(q.d) / 2.75, 1.0, 1.42)}); a.basis = Basis(x, n, x.cross(n)); var b := a.basis; ent(a, "Anemone", Vector3(q.p[0], q.p[1], q.p[2]) - n * 0.1); a.basis = b
	var GR := bahn_("grotte"); licht("wald4", GR[7] + Vector3(0, -0.6, 0)); laterne("Grotte", "Anemonengrotte", g(78.0, -13.5), 2.6); tier("stroemung", Vector3.ZERO, 0, {"punkte": punkte_(bahn_("grotte_e"), 0.35), "radius": 2.2, "kraft": 13.0, "sammelt": 2.0})
	tier("stroemung", Vector3.ZERO, 0, {"punkte": PackedVector3Array([Vector3(95.0, 9, 52), Vector3(95.2, 24, 53.5), Vector3(94.5, 33, 54.5), Vector3(93.2, 34.5, 52.5)]), "radius": 2.4, "kraft": 11.0})
	# ---- Fuenf kleine Kraken, ueber das ganze Becken verteilt und als Deko verkleidet
	for q: Array in [[0, "kiesel0", 1.5, 1.35, 23.0, 12.0, 40], [1, "hirn0", 1.15, 1.6, -27.0, -38.0, 110], [2, "amphore", 1.1, 2.0, -89.0, 24.0, 250], [3, "koralle1", 0.8, 1.5, 88.0, -62.0, 20], [4, "roehrenschwamm1", 1.0, 3.2, 36.0, 68.0, 160]]: tier("krake", g(q[4], q[5]), q[6], {"nr": q[0], "tarnung": q[1], "gross": q[2], "hoch": q[3]})
	licht("kies6", g(8.0, 21.0, 2.4), "kraken")
	# ---- Billard
	ent(Billard.new(), "Billard", TISCH); licht("wald5", TISCH + Vector3(0, 2.6, 0), "billard")
func auswahl_(a: Array[Vector3], n: Array) -> Array[Vector3]:
	var r: Array[Vector3] = []; for i: int in n: r.append(a[i])
	return r
const TAUCH := Vector3(58, 3.4, -50)
const TRUHE := Vector3(22, 3.6, -60)
func taucher() -> void:
	# ---- Hohler Taucher: atmet, innen kreisen Igel, im Helm liegt das Licht
	ent(Taucheranzug.new(), "Taucheranzug", TAUCH); ent(Bullauge.new(), "Bullauge", TAUCH + Vector3(0, 21.1, 3.10)); licht("taucher1", TAUCH + Vector3(0, 21.0, 0.3)); laterne("Taucher", "Der große Taucher", TAUCH + Vector3(8.6, 0, 2.0), 0.6)
	for q: Array in [[3.0, 5.0, 0.0, 1.05, 2.3, 0.0], [2.5, 9.0, 0.0, 1.10, 2.6, 0.5], [0.0, 12.3, 0.0, 2.0, 3.0, 0.0], [0.0, 12.3, 0.0, 2.0, 3.0, 0.5], [0.0, 17.2, 0.0, 1.15, 2.2, 0.3]]: igel("kreist", TAUCH + Vector3(q[0], q[1], q[2]), {"lang": q[3], "sek": q[4], "phase": q[5], "form": 1, "gross": 0.85})
	tier("muraene", TAUCH + Vector3(-3.0, 3.0, 0), 0, {"lang": 3.0, "art": 0}); coins([TAUCH + Vector3(-2.7, 8.6, 0), TAUCH + Vector3(-3.0, 7.0, 0), TAUCH + Vector3(-3.0, 5.6, 0), TAUCH + Vector3(-5.6, 13.1, 0.3), TAUCH + Vector3(-4.3, 14.5, 0), TAUCH + Vector3(5.6, 13.1, 0.3)])
	lampe_(TAUCH + Vector3(0, 11.2, -2.9), Vector3(0, 0, 0), 2, 8.0, 1.3)
	# ---- Schatztruhe
	ent(Schatztruhe.new(), "Schatztruhe", TRUHE); licht("truhe1", TRUHE + Vector3(0, 2.6, 0.4), "juwelen"); laterne("Truhe", "Die Schatztruhe", g(33.0, -55.0), 0.3); tier("laternenfisch", TRUHE + Vector3(-1.0, 4.6, 0.5)); igel("kreist", TRUHE + Vector3(0, 5.2, 0), {"lang": 3.4, "sek": 4.2, "form": 0})
	# ---- Perlenschnur
	var ps := Perlenschnur.new(); ps.punkte = PackedVector3Array([Vector3(58, 24.5, -43.5), Vector3(65, 20, -38), Vector3(67.3, 11.5, -28), Vector3(68, 12, -10), Vector3(70, 17, 7), Vector3(69, 16.5, 22), Vector3(65, 12.5, 36), Vector3(59, 13, 46), Vector3(48, 12, 50), Vector3(34, 11, 54), Vector3(20, 9, 47), Vector3(4, 9, 34), Vector3(-7, 11, 16), Vector3(-21, 13, 14), Vector3(-30, 14, 27), Vector3(-44, 13, 31), Vector3(-55, 11, 28), Vector3(-60, 9.3, 22), Vector3(-60, 9.3, 14), Vector3(-60, 10, 5), Vector3(-56, 16, -8), Vector3(-38, 19, -14), Vector3(-22, 14, -32), Vector3(-9, 9, -56), Vector3(6, 10, -60), Vector3(22, 18, -58), Vector3(38, 13, -45), Vector3(50, 17, -40), Vector3(58, 23, -41)]); ent(ps, "Perlenschnur", Vector3.ZERO); licht("taucher2", Vector3(54.0, 25.5, -42.0), "schnur")
	# ---- Schrubb an der Ostscheibe
	ent(Schrubb.new(), "Schrubb", Vector3(99.96, 26, -47), -90); licht("putz1", Vector3(93.5, 26, -47), "schrubb"); laterne("Ostscheibe", "Die Ostscheibe", g(90, -58), -PI / 2)
	# ---- Der alte Wels: Bett und Rundreise durchs ganze Becken
	var w := Welsritt.new(); var bett := Vector3(77, 4.42, -66); w.punkte = PackedVector3Array([bett, Vector3(67, 8, -69), Vector3(50, 13, -71), Vector3(34, 19, -70), Vector3(18, 22, -69), Vector3(0, 19, -67), Vector3(-18, 18, -66), Vector3(-40, 22, -67), Vector3(-62, 23, -67), Vector3(-86, 22, -61), Vector3(-94, 21, -42), Vector3(-93.5, 19, -18), Vector3(-90, 17, 2), Vector3(-88, 17, 12), Vector3(-76, 15, 36), Vector3(-52, 18, 48), Vector3(-26, 17, 54), Vector3(0, 18, 50), Vector3(20, 18, 38), Vector3(30, 22, 20), Vector3(32, 26, -2), Vector3(38, 27, -22), Vector3(36, 24, -44), Vector3(42, 18, -62), Vector3(58, 13, -71), Vector3(72, 10, -69)]); ent(w, "Wels", bett, -90); licht("wels1", bett + Vector3(-1.0, 4.2, 0), "wels")
## Hinter der Nordwand: Halle x -60..40, y 0..30, z -134..-84.2; dahinter der Orgelsaal, im Westen der Wartungsschacht
## Im Werk soll sich der Raum spiegeln und nicht der Himmel. farbe und hell: das Grundlicht im Raum
func spiegel_(m: Vector3, gr: Vector3, farbe: Color, hell: float) -> void:
	var r := ReflectionProbe.new(); r.name = "Raumspiegel"; r.position = m; r.size = gr; r.box_projection = true; r.interior = true; r.intensity = 0.8; r.max_distance = 90.0; r.blend_distance = 0.5; r.ambient_mode = ReflectionProbe.AMBIENT_COLOR; r.ambient_color = farbe; r.ambient_color_energy = hell; own(r)
func orgelsaal() -> void:
	var o := Vector3(-10, 0, -168); glatt(glb("orgelsaal", o)); glatt(glb("okt_orgel", o)); spiegel_(o + Vector3(0, 14.5, 0), Vector3(57, 33, 57), Color(0.52, 0.52, 0.62), 3.7)
	ent(Oktavia.new(), "Oktavia", o); ent(Meisterstueck.new(), "Meisterstueck", o); licht("orgel1", o + Vector3(0, 5.5, -5.0), "oktavia"); licht("orgel2", o + Vector3(0, 7.0, -2.5), "meisterstueck")
	schein(o + Vector3(0, 22.6, 0), 0, 44.0, 16.0, Color(1.0, 0.80, 0.54)); schein(o + Vector3(0, 11.0, -11.5), 0, 22.0, 16.0, Color(1.0, 0.56, 0.72)); schein(o + Vector3(19, 9.0, 4), 0, 24.0, 8.0, Color(0.30, 0.85, 0.92)); schein(o + Vector3(-19, 9.0, 4), 0, 24.0, 8.0, Color(0.30, 0.85, 0.92)); schein(o + Vector3(0, 14.5, 30.0), 0, 11.0, 4.0, Color(1.0, 0.80, 0.52))
	laterne("Orgelsaal", "Vor dem Orgelsaal", o + Vector3(0, 7.35, 30.2), PI)
func filterwerk() -> void:
	ent(Filterrad.new(), "Filterrad", Vector3(-10, 11, -80)); licht("filter1", Vector3(-10, 11, -83.5), "rad"); laterne("Filtertor", "Vor dem großen Rad", g(-22.5, -66.0), 0.4)
	spiegel_(Vector3(-10, 15, -109.1), Vector3(101, 31, 50.5), Color(0.40, 0.54, 0.60), 4.0)
	glatt(glb("filterhalle", Vector3.ZERO)); laterne("Filterhalle", "Filterwerk", Vector3(-3.5, 0, -88.5), PI)
	glatt(glb("pumpenpult", Vector3(-12.5, 0, -86.2), 180)).name = "Pumpenpult"; glb("pumpenhebel", Vector3(-12.5 - 0.52, 1.145, -86.2 - 0.188), 180).name = "Pumpenhebel"
	# ---- Schwamm
	glatt(glb("filterschwamm", Vector3.ZERO)); var sg := Schwammgang.new(); sg.weg = PackedVector3Array(bahn_("schwamm")); ent(sg, "Schwammgang", Vector3.ZERO); var w := bahn_("schwamm"); licht("filter2", w[-1]); laterne("Schwamm", "Der große Schwamm", Vector3(-19.5, 0, -104.5), -0.6)
	# ---- Das lange Rohr
	glatt(glb("langrohr", Vector3.ZERO)); var gs := Gegenstrom.new(); gs.punkte = PackedVector3Array(bahn_("rohr")); ent(gs, "Gegenstrom", Vector3.ZERO); licht("filter3", Vector3(-54.5, 26, -94)); laterne("Langrohr", "Das lange Rohr", Vector3(22.5, 0, -87.5), 0.9)
	var ab := Stroemung.new(); ab.punkte = PackedVector3Array([Vector3(-54.5, 24.4, -94), Vector3(-54.5, 20.5, -94), Vector3(-54.5, 15.5, -94)]); ab.radius = 1.9; ab.kraft = 16.0; ent(ab, "Auslass", Vector3(-54.5, 24, -94))
	# ---- Rohrpost
	glatt(glb("rohrpost", Vector3.ZERO)); var rp := Rohrpost.new(); rp.punkte = PackedVector3Array(bahn_("post")); rp.weichen = PackedFloat32Array(W_["weichen"]); var nb: Array = []
	for q: Array in W_["stummel"]: var z: PackedVector3Array = []; for v: Array in q: z.append(Vector3(v[0], v[1], v[2])); nb.append(z)
	rp.abzweig = nb; ent(rp, "Rohrpost", Vector3(4, 10, -102)); licht("filter4", Vector3(1.0, 17.5, -109.0), "rohrpost"); laterne("Rohrpost", "Die Rohrpost", Vector3(20.5, 0, -96.5), 0.4)
	# ---- Wartungsschacht
	glatt(glb("schacht", Vector3.ZERO)); ent(Wartung.new(), "Wartung", Vector3(-69, 0, -93)); licht("filter5", Vector3(-78.8, 32.8, -93)); laterne("Wartung", "Der Wartungsschacht", Vector3(-57.2, 0, -97.4), PI / 2)
	# ---- Maschinen und was dazwischen wohnt
	for q: Array in [[-3, -126.5, 180], [12, -127.0, 180], [31, -104, -90]]: glatt(glb("pumpe", Vector3(q[0], 0, q[1]), q[2]))
	for q: Array in [[-22.0, -128.5], [-27.5, -128.5], [-16.5, -128.5]]: glatt(glb("patrone", Vector3(q[0], 0, q[1])))
	for q: Array in [[-20, 9, -133.35, 0, 2], [10, 9, -133.35, 0, 2], [-59.35, 9.5, -109, 90, 0], [39.35, 9.5, -109, -90, 0], [10, 9.5, -84.85, 180, 2], [-30, 9.5, -84.85, 180, 2]]: lampe_(Vector3(q[0], q[1], q[2]), Vector3(0, q[3], 0), q[4], 24.0, 2.6)
	for q: Array in [[-25.5, 5.6, -133.85, 0], [-31.5, 5.6, -133.85, 0], [6.0, 6.2, -133.85, 0], [39.85, 6.0, -98.5, -90], [39.85, 6.0, -117, -90], [-59.85, 6.0, -101, 90]]: glb("manometer", Vector3(q[0], q[1], q[2]), q[3], 1.3)
	for q: Array in [[20.0, 5.2, -132.7, 0], [-44.0, 6.0, -132.55, 0], [-28.0, 5.4, -85.45, 180], [39.2, 5.6, -132.35, 0]]: glb("handrad", Vector3(q[0], q[1], q[2]), q[3], 1.0)
	tier("kugelfisch", Vector3(-10, 8, -110), 0, {"art": 1}); tier("kugelfisch", Vector3(30, 20, -100), 0, {"art": 3}); tier("laternenfisch", Vector3(-22, 20, -92)); tier("laternenfisch", Vector3(2, 6, -122)); tier("krabbe", Vector3(10, 0.05, -106)); tier("krabbe", Vector3(-12, 0.05, -122))
	igel("kreist", Vector3(-10, 12, -124), {"lang": 5.4, "sek": 5.0, "form": 0}); igel("kreist", Vector3(-10, 12, -124), {"lang": 5.4, "sek": 5.0, "phase": 0.5, "form": 0})
	for m: float in [22.0, 40.0, 63.0]: var t := auf_(w, m); tier("laternenfisch", t.origin, 0)
	coins([Vector3(-10, 11, -90), Vector3(-10, 11.2, -96), Vector3(-10, 11.4, -104), Vector3(-10, 11.6, -112), Vector3(-10, 11.8, -120), Vector3(-10, 12, -128)])
	for q: Array in W_["schwamm_t"]: var e: Array = q[-1]; coins([Vector3(e[0], e[1], e[2]), Vector3(e[0], e[1] + 0.7, e[2])])
## Plastikpflanzen, Korallen und Steine auf dem Kies, mit Abstand zu Glas, Wegen und allem, was schon dasteht
func pflanz(m: Array, n: int, r: Rect2, sc: Vector2, abst: float, tiefer := 0.05) -> void:
	var da := 0; var v := 0
	while da < n and v < n * 30:
		v += 1; var x := rng.randf_range(r.position.x, r.end.x); var z := rng.randf_range(r.position.y, r.end.y); if absf(x) > 95.0 or absf(z) > 75.0 or bo.art(x, z) == Boden.WEG or bo.art(x, z) == Boden.NICHTS: continue
		var h := bo.hoehe(x, z, 30.0); if h < 0.5 or bo.neigung(x, z).y < 0.86 or not frei(x, z, abst): continue
		if [Vector2(abst, 0), Vector2(-abst, 0), Vector2(0, abst), Vector2(0, -abst)].any(func(q: Vector2) -> bool: return bo.art(x + q.x, z + q.y) == Boden.WEG): continue
		leg(m[rng.randi() % m.size()], Vector3(x, h - tiefer, z), rng.randf() * TAU, rng.randf_range(sc.x, sc.y), 0.0, rng.randf() * 0.07); belegt.append(Vector3(x, abst, z)); da += 1
	if da < n * 0.6: print("pflanz %s: nur %d von %d" % [m[0], da, n])
func bewuchs() -> void:
	for n: String in ["tang", "tang_a", "grotte"]: for q in Stroemung.fein(PackedVector3Array(bahn_(n)), 3.0): if q.y < 12.0: belegt.append(Vector3(q.x, 5.6, q.z))
	for q in Stroemung.fein(PackedVector3Array(bahn_("rutsche")), 3.0): if q.y < 13.0: belegt.append(Vector3(q.x, 3.6, q.z))
	for i in 9: for k in 5: belegt.append(Vector3(TISCH.x - 12 + i * 3.0, 2.2, TISCH.z - 7 + k * 3.5))
	for q: Array in [[-62, -12, 33], [-60, 14, 8], [6, -14, 9], [22, -60, 10], [77, -66, 8.5], [90, -58, 3], [56, 56, 5], [66, 61, 5], [-78, 62, 4], [-48, 67, 4], [58, -50, 15], [22, -60, 11], [-10, -66, 11], [-10, -78, 9], [32, 44, 8], [85, 27, 4]]: belegt.append(Vector3(q[0], q[2], q[1]))
	var G := Rect2(-96, -76, 192, 152); var W := Rect2(26, -36, 70, 90); var N := Rect2(-96, -76, 192, 34)
	pflanz(["riesentang0", "riesentang1"], 13, W, Vector2(0.85, 1.1), 3.2, 0.1); pflanz(["riesentang0", "riesentang1", "riesentang2"], 15, N, Vector2(0.8, 1.05), 3.2, 0.1); pflanz(["riesentang0"], 8, Rect2(-96, 20, 70, 55), Vector2(0.7, 1.0), 3.0, 0.1)
	pflanz(["wurzel0", "wurzel1"], 9, G, Vector2(0.8, 1.2), 3.6, 0.2); pflanz(["koralle0", "koralle1", "koralle2"], 26, G, Vector2(0.7, 1.25), 2.2); pflanz(["hirn0", "hirn1"], 24, G, Vector2(0.6, 1.2), 1.9, 0.1); pflanz(["faecher0", "faecher1"], 30, G, Vector2(0.7, 1.3), 1.9)
	pflanz(["vallis0", "vallis1", "vallis2"], 46, W, Vector2(0.8, 1.4), 1.5); pflanz(["vallis0", "vallis1", "vallis2"], 50, G, Vector2(0.7, 1.3), 1.6); pflanz(["schwert0", "schwert1", "schwert2"], 34, W, Vector2(0.8, 1.4), 1.7); pflanz(["schwert0", "schwert1", "schwert2"], 40, G, Vector2(0.7, 1.3), 1.7)
	pflanz(["stiel0", "stiel1"], 24, G, Vector2(0.7, 1.15), 1.3); pflanz(["nadel_kraut0", "nadel_kraut1"], 30, G, Vector2(0.7, 1.2), 1.2); pflanz(["roehrenschwamm0", "roehrenschwamm1", "roehrenschwamm2"], 36, G, Vector2(0.7, 1.3), 1.4); pflanz(["kiesel0", "kiesel1", "kiesel2", "kiesel3"], 44, G, Vector2(0.4, 1.1), 1.8, 0.1); pflanz(["seestern"], 26, G, Vector2(0.5, 1.0), 1.1, 0.02)
const TISCH := Vector3(69, 8.2, -3.5)
## Stelle nach m Metern auf einer Linie, -z zeigt voraus
func auf_(bahn: Array[Vector3], m: float) -> Transform3D:
	var f := Stroemung.fein(PackedVector3Array(bahn)); var i := 0
	while i < f.size() - 2 and m > f[i].distance_to(f[i + 1]): m -= f[i].distance_to(f[i + 1]); i += 1
	var d := (f[i + 1] - f[i]).normalized(); var x := d.cross(Vector3.UP).normalized(); return Transform3D(Basis(x, x.cross(d), -d), f[i] + d * m)
func auf_ent(n: Node3D, name_: String, bahn: Array[Vector3], m: float, achse := false) -> void:      # achse: y des Dings zeigt den Gang entlang, sonst z voraus
	var f := auf_(bahn, m); ent(n, name_, f.origin); n.basis = f.basis * Basis(Vector3.RIGHT, PI / 2) if achse else Basis(-f.basis.x, f.basis.y, -f.basis.z)
## Linie ab einem Anteil ihrer ersten Strecke
func punkte_(a: Array[Vector3], k: float) -> PackedVector3Array: var r := PackedVector3Array(a); r[0] = a[0].lerp(a[1], k); return r
func becken() -> void:
	for n: String in ["becken_glas", "becken_rahmen", "becken_rueckwand"]: glb(n, Vector3.ZERO).name = n.capitalize().replace(" ", "")
	for i in 7: glb("lampenbalken" if absi(i - 3) > 1 else "lampenbalken_offen", Vector3((i - 3) * 29.4, 56.0, -20.0))
	for s in [-1, 1]: glb("lampenbein", Vector3(s * 101.2, RAND, -20.0))
	var q := PlaneMesh.new(); q.size = Vector2(200, 160); q.subdivide_width = 9; q.subdivide_depth = 7; var m := MeshInstance3D.new(); m.mesh = q; m.position = Vector3(0, WASSER, 0); m.material_override = load("res://assets/materials/a_spiegel.tres"); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.name = "Wasserspiegel"; own(m)
	var sea := MeshInstance3D.new(); sea.name = "Meer"; var pl := PlaneMesh.new(); pl.size = Vector2(1800, 1800); pl.subdivide_depth = 24; pl.subdivide_width = 24; sea.mesh = pl; sea.position = Vector3(0, -1, 0); sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var wm := ShaderMaterial.new(); wm.shader = load("res://shaders/water.gdshader"); wm.set_shader_parameter("wn", load("res://assets/textures/water_n.png")); wm.set_shader_parameter("shore", load("res://assets/textures/kueste_aqua.png")); wm.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); wm.set_shader_parameter("mitte", Vector2(0, 0)); sea.material_override = wm; own(sea)
