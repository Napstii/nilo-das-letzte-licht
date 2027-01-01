extends "res://tools/build_level.gd"
## Baut scenes/suess.scn. Aufruf: godot --headless --path . res://tools/build_suess.tscn

const TORTE := Vector3(0, 5, -78)
const BERG := Vector2(-80, -64)
var bo: Boden
var belegt: Array[Vector3] = []                 ## x, Radius, z: hier waechst nichts
var deko := {}                                  ## Modell -> Kachel -> Transforms
var stuetzen := {}
var brocken := {}                               ## Kachel -> Bonbons, Lutscherkoepfe, Kandis: [Modell, Art, Lage]
var wege := {}                                  ## Sprungstrecken, die der Test wirklich abspringt

func y(x: float, z: float, fallback := 0.0) -> float:
	var h := bo.hoehe(x, z, 99.0); if h > -50.0: return h
	for i in 60: var w := i * 2.4; var q := 0.05 * i; h = bo.hoehe(x + sin(w) * q, z + cos(w) * q, 99.0); if h > -50.0: return h      # an Klippen: naechste gueltige Stelle
	push_error("Kein Boden bei %s, %s" % [x, z]); return fallback
func glb(name: String, pos: Vector3, yaw := 0.0, sc := 1.0, p: Node = lvl) -> Node3D: belegt.append(Vector3(pos.x, 2.2 * maxf(sc, 0.8), pos.z)); return super(name, pos, yaw, sc, p)
func ent(n: Node3D, name: String, pos: Vector3, yaw := 0.0) -> Node3D:
	if not n is Coin: belegt.append(Vector3(pos.x, 1.6, pos.z))
	elif pos.y < bo.hoehe(pos.x, pos.z, 99.0) + 7.0: belegt.append(Vector3(pos.x, 0.8 if pos.y < bo.hoehe(pos.x, pos.z, 99.0) + 1.5 else 2.4, pos.z))
	return super(n, name, pos, yaw)
func s(node: Node3D, werte: Dictionary) -> Node3D:
	for k: String in werte: node.set(k, werte[k])
	return node
func licht(id: String, p: Vector3, quelle := "") -> void: ent(s(Licht.new(), {"id": id, "quelle": quelle}), "Licht_" + id, p)
func laterne(n: String, ort: String, p: Vector3, face: float) -> void: ent(s(Checkpoint.new(), {"face": face, "ort": ort}), "Laterne" + n, p)
func volk(n: String, form: int, wer: String, rolle: String, x: float, z: float, yaw: float, gr := 1.0, laune := "idle") -> void: var v := s(Volk.new(), {"form": form, "wer": wer, "rolle": rolle, "laune": laune}); v.scale = Vector3.ONE * gr; ent(v, n, g(x, z), yaw)
func feder(p: Vector3, h: float, gr := 1.0, k := 0) -> void: ent(s(SpringPad.new(), {"height": h, "model": "gelee%d" % (k % 3), "gross": gr, "laut": "gelee"}), "Gelee", p)
func broesel(p: Vector3, halt := 0.65) -> void: ent(s(BroeselKeks.new(), {"halt": halt}), "Broesel", p)
func fahrer(m: String, masse: Vector3, runter: float, p: Vector3, reise: Vector3, sek: float, phase := 0.0) -> void: ent(s(MovingPlatform.new(), {"travel": reise, "period": sek, "phase": phase, "model": m, "masse": masse, "runter": runter}), "Fahrer", p)
func beisser(x: float, z: float, gruppe := "", roam := 4.0) -> void: ent(s(Beisser.new(), {"gruppe": gruppe, "roam": roam}), "Beisserchen", g(x, z, 0.1))
func sammel(gruppe: String, m: String, art: String, gr: float, p: Vector3, yaw := 0.0) -> void: ent(s(Sammel.new(), {"gruppe": gruppe, "model": m, "art": art, "gross": gr}), "Sammel", p, yaw)
## Zuckerstange als Stuetze, damit nichts grundlos in der Luft haengt
func pfosten(p: Vector3, r := 0.17, unten := -99.0) -> void:
	var u := unten; if u < -50.0: u = bo.hoehe(p.x, p.z, 99.0); if u < -50.0 or u < -1.5: u = -1.5
	var h := p.y - u; if h < 0.5: return
	var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r * 1.15; c.height = h; c.radial_segments = 14; c.rings = 1; m.mesh = c; m.position = p - Vector3.UP * h * 0.5; m.material_override = load("res://assets/materials/s_stab.tres"); m.name = "Stab"; own(m)
	var k := Vector2i(floori(p.x / 40.0), floori(p.z / 40.0)); if not stuetzen.has(k): stuetzen[k] = []
	stuetzen[k].append([p - Vector3.UP * h, r, h])
## Trittflaeche auf Stange. art: keks, butterkeks, riegel3, waffel, makrone ...
func tritt(m: String, p: Vector3, yaw := 0.0, sc := 1.0, unten := -99.0) -> void:
	glb(m, p, yaw, sc); var d := {"keks": 0.38, "keks_gross": 0.5, "butterkeks": 0.27, "riegel3": 0.5, "riegel": 0.5, "waffel": 0.38, "makrone0": 1.0, "makrone1": 1.0, "makrone2": 1.0, "waffelsteg": 0.3}; pfosten(p - Vector3.UP * float(d.get(m, 0.2)) * sc, 0.17 * sqrt(sc), unten)
func weg(n: String, pts: Array) -> void:
	wege[n] = pts
	for i in range(1, pts.size()):
		var a: Array = pts[i - 1]; var b: Array = pts[i]; var h := Vector2(b[0] - a[0], b[2] - a[2]).length(); var dy: float = b[1] - a[1]; var art: String = b[3] if b.size() > 3 else ""
		if art == "" and (dy > 2.15 or h > 6.4 + minf(1.6, maxf(-dy, 0.0) * 0.5) - maxf(dy, 0.0) * 0.6): print("WEG %s %d: weit %.1f hoch %.1f" % [n, i, h, dy])
func st(m: String, x: float, yy: float, z: float, yaw := 0.0, sc := 1.0) -> Array: tritt(m, Vector3(x, yy, z), yaw, sc); return [x, yy, z]

# ---------------------------------------------------------------- Streuen
## Grosse Pflanzen in kleinen Feldern: die Detailstufe gilt immer fuer ein ganzes Feld
func feld(m: String) -> float: return 16.0 if m.begins_with("watte") else (26.0 if m.begins_with("lutscher") or m.begins_with("kugel") else 40.0)
const HUELLE := ["popcorn0", "popcorn1", "block0", "block1", "block2", "block3", "koffer0", "koffer1", "trommelturm"]
const NETZ := {"elefant": "netz", "seeloewe": "netz", "hantel": "netz", "zylinder": "netz", "bank": "netz", "zuckerwatte": "netz", "plakat": "netz", "einrad": "netzduenn", "keulen": "netzduenn"}          ## durchbrochene Formen: Koerper genau nach dem Netz, an duennen schaut die Kamera vorbei
func leg(m: String, p: Vector3, yaw: float, sc: float, col_r := 0.0, kipp := 0.0) -> void:
	var k := Vector2i(floori(p.x / 40.0), floori(p.z / 40.0)); var b := Basis(Vector3.UP, yaw).rotated(Vector3(cos(yaw * 3.0), 0, sin(yaw * 3.0)), kipp).scaled(Vector3.ONE * sc)
	var f := feld(m); var dk := Vector2i(floori(p.x / f), floori(p.z / f)); if not deko.has(m): deko[m] = {}
	if not deko[m].has(dk): deko[m][dk] = []
	deko[m][dk].append(Transform3D(b, p))
	var art := "huelle" if m.begins_with("drop") or m.begins_with("marsh") or m == "kandis" or m == "bonbon" or m in HUELLE else ("kopf" if m.begins_with("kugel") or m.begins_with("lutscher") else String(NETZ.get(m, "")))
	if art != "":
		if not brocken.has(k): brocken[k] = []
		brocken[k].append([m, art, Transform3D(b, p)])
	if col_r > 0.0 and art in ["", "kopf"]:
		if not stuetzen.has(k): stuetzen[k] = []
		stuetzen[k].append([p, col_r * sc, minf(5.0, (8.5 if m == "lutscher3" else (3.6 if m.begins_with("stange") else (3.0 if m.begins_with("kugel") else (2.4 if m.begins_with("windrad") else 5.0))))) * sc])
func frei(x: float, z: float, r: float) -> bool:
	for q in belegt: if Vector2(q.x - x, q.z - z).length() < q.y + r: return false
	return true
func streu(m: Array, n: int, c: Vector2, rad: float, art: Array, sc: Vector2, abst: float, col_r := 0.0, innen := 0.0) -> void:
	var da := 0; var v := 0
	while da < n and v < n * 14:
		v += 1; var w := rng.randf() * TAU; var r := lerpf(innen, rad, sqrt(rng.randf())); var x := c.x + sin(w) * r; var z := c.y + cos(w) * r; if not bo.art(x, z) in art: continue
		var h := bo.hoehe(x, z, 1.1); if h < 0.55 or bo.neigung(x, z).y < 0.80 or not frei(x, z, abst): continue
		if abst > 0.8 and (bo.art(x + abst, z) == Boden.WEG or bo.art(x - abst, z) == Boden.WEG or bo.art(x, z + abst) == Boden.WEG or bo.art(x, z - abst) == Boden.WEG): continue
		var q: float = rng.randf_range(sc.x, sc.y); leg(m[rng.randi() % m.size()], Vector3(x, h - 0.04, z), rng.randf() * TAU, q, col_r, rng.randf() * 0.10); if abst > 0.5: belegt.append(Vector3(x, abst * 0.75, z))
		da += 1
	if da < n: print("streu %s: nur %d von %d" % [m[0], da, n])
func pflanzen() -> void:
	var weit := {"watte0": 170.0, "watte1": 170.0, "lutscher3": 170.0, "lutscher1": 130.0, "lutscher0": 110.0, "streusel": 34.0, "stange_gruen": 70.0, "drop0": 60.0, "drop1": 60.0, "drop2": 60.0, "drop3": 60.0, "wollgras": 38.0, "haekelblume0": 30.0, "haekelblume1": 30.0, "haekelblume2": 30.0, "haekelblume3": 30.0, "bommelbusch": 80.0, "seestern": 40.0, "roehrenschwamm0": 55.0, "roehrenschwamm1": 55.0, "roehrenschwamm2": 55.0, "stiel0": 50.0, "stiel1": 50.0, "nadel_kraut0": 50.0, "nadel_kraut1": 50.0, "vallis0": 60.0, "vallis1": 60.0, "vallis2": 60.0, "schwert0": 60.0, "schwert1": 60.0, "schwert2": 60.0, "koralle0": 65.0, "koralle1": 65.0, "koralle2": 65.0, "riesentang0": 120.0, "riesentang1": 120.0, "riesentang2": 120.0}
	for m: String in deko:
		var src := (load("res://assets/models/%s.glb" % m) as PackedScene).instantiate()
		for k: Vector2i in deko[m]:
			for mi: MeshInstance3D in src.find_children("*", "MeshInstance3D", true, false):
				var xf := Transform3D.IDENTITY; var q: Node = mi
				while q != src and q is Node3D: xf = (q as Node3D).transform * xf; q = q.get_parent()
				var o := Vector3((k.x + 0.5) * feld(m), 0, (k.y + 0.5) * feld(m)); var f: PackedFloat32Array = []
				for t: Transform3D in deko[m][k]: var u := Transform3D(t.basis, t.origin - o) * xf; var q2 := u.basis; f.append_array([q2.x.x, q2.y.x, q2.z.x, u.origin.x, q2.x.y, q2.y.y, q2.z.y, u.origin.y, q2.x.z, q2.y.z, q2.z.z, u.origin.z])
				var n := Deko.new(); n.form = mi.mesh; n.lagen = f; n.position = o; n.name = "Deko_" + m; n.visibility_range_end = weit.get(m, 95.0) + 28.0; n.visibility_range_end_margin = 5.0
				if m.begins_with("watte"): var e := (load("res://assets/models/%s_schatten.glb" % m) as PackedScene).instantiate(); n.schatten = (e.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh; e.free()
				if m == "streusel" or m.begins_with("drop"): n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				own(n)
		src.free()
	for k: Vector2i in stuetzen:
		var b := StaticBody3D.new(); b.name = "Staemme"; b.add_to_group("duenn", true); own(b)
		for q: Array in stuetzen[k]: var c := CollisionShape3D.new(); var sh := CylinderShape3D.new(); sh.radius = q[1]; sh.height = q[2]; c.shape = sh; c.position = q[0] + Vector3.UP * float(q[2]) * 0.5; own(c, b)
	for k: Vector2i in brocken:
		for d: bool in [true, false]:                                    # Koepfe auf Stielen: die Kamera schaut daran vorbei
			var b := StaticBody3D.new(); b.name = "Koepfe" if d else "Brocken"; if d: b.add_to_group("duenn", true)
			own(b)
			for q: Array in brocken[k]: if (q[1] in ["kopf", "netzduenn"]) == d: var c := CollisionShape3D.new(); c.shape = form(q[0], q[1]); c.transform = q[2]; own(c, b)

func build() -> void:
	rng.seed = 23; lvl = Node3D.new(); lvl.name = "Suess"; lvl.set_script(load("res://scripts/suess.gd")); umgebung()
	var gl := super.glb("gelaende", Vector3.ZERO); gl.name = "Gelaende"; var ms: Array = []
	for m: MeshInstance3D in gl.find_children("*", "MeshInstance3D", true, false): ms.append([m, m.position])
	bo = Boden.aus(ms, -128, -136, 128, 120); print("boden ", ResourceSaver.save(bo, "res://assets/welt/boden_suess.res", ResourceSaver.FLAG_COMPRESS)); lvl.set("boden", load("res://assets/welt/boden_suess.res"))
	var sea := MeshInstance3D.new(); sea.name = "Meer"; var pl := PlaneMesh.new(); pl.size = Vector2(1800, 1800); pl.subdivide_depth = 24; pl.subdivide_width = 24; sea.mesh = pl; sea.position = Vector3(0, 0, -8); sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var wm := ShaderMaterial.new(); wm.shader = load("res://shaders/milch.gdshader"); wm.set_shader_parameter("wn", load("res://assets/textures/water_n.png")); wm.set_shader_parameter("shore", load("res://assets/textures/kueste_suess.png")); wm.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); sea.material_override = wm; own(sea)
	ent(Nilo.new(), "Nilo", g(1.0, 96.0, 0.05))
	strand(); dorf(); fluss(); wald(); gelee(); werk(); berg(); torte(); bewuchs(); pflanzen()
	lvl.set_meta("wege", wege); var ps := PackedScene.new(); var er := ps.pack(lvl); print("pack ", er); print("save ", ResourceSaver.save(ps, "res://scenes/suess.scn", ResourceSaver.FLAG_COMPRESS)); get_tree().quit()

func strand() -> void:
	glb("steg", Vector3(7.0, 0.42, 104.2), 0); glb("steg", Vector3(7.0, 0.42, 107.6), 0); glb("boat", Vector3(8.6, -0.12, 108.4), -90, 1.6).name = "Boot"; ent(s(Abreise.new(), {"raus": Vector3(-1.6, 1.0, -4.5), "radius": 1.5, "hoch": 1.6}), "Abreise", Vector3(9.4, 0.1, 108.4))
	volk("Kruemel", 3, "Krümel", "kruemel", -2.6, 90.5, 20, 0.62, "wave"); laterne("Strand", "Zuckerstrand", g(3.6, 89.0), PI)
	# 1 Butterkekse
	var h := y(11, 85); var a := [[8.2, y(8.2, 88), 88.0]]; a.append(st("butterkeks", 11, h + 1.5, 85, 20)); a.append(st("butterkeks", 15, h + 3.2, 82.6, -15)); a.append(st("butterkeks", 13, h + 5.0, 78.6, 30)); weg("strand1", a); licht("strand1", Vector3(13, h + 6.2, 78.6)); coins([Vector3(11, h + 2.4, 85), Vector3(15, h + 4.1, 82.6)])
	# N0L1 liegt am Weg ins Dorf, sein erster Aufsatz ein Stueck weiter auf einem Zuckerwuerfel. Dahinter stehen fuenf Scheiben zum Ausprobieren
	ent(Schrott.new(), "Schrott", g(3.4, 81.0)); belegt.append(Vector3(3.4, 3.4, 81.0)); var zw := g(-5.2, 71.6); glb("zucker", zw, 18); ent(s(AufsatzFund.new(), {"id": "kugeln"}), "Aufsatz_kugeln", zw + Vector3.UP * 1.5)
	for q: Array in [[-10.4, 66.8, 24.0, 0.0, 0.0], [-7.6, 64.6, 12.0, 0.0, 0.0], [-1.8, 65.4, -14.0, 0.0, 0.0], [-4.6, 61.6, 0.0, 0.0, 1.6], [-12.2, 63.6, 28.0, 1.35, 0.0]]:
		var ho := g(q[0], q[1], q[3]); if q[3] > 0.0: glb("zucker", g(q[0], q[1]), 30)
		belegt.append(Vector3(q[0], 1.6 + q[4], q[1])); ent(s(Zielscheibe.new(), {"fahrt": q[4]}), "Scheibe", ho, q[2])
	# 2 Buddeln
	ent(s(Buddel.new(), {"gruppe": "buddel"}), "Buddel", g(-25, 83)); licht("strand2", g(-25, 83, 1.3), "buddel"); glb("eimer", g(-27.6, 81.4, -0.1), 40, 0.7)
	# 3 Eiland im Suedwesten
	var m := [[-37.0, y(-37, 83), 83.0]]; for q: Array in [[-42.5, 84.5], [-47.8, 87.0], [-53.2, 86.0]]: glb("makrone%d" % (int(-q[0]) % 3), Vector3(q[0], 0.42, q[1]), q[0] * 20); m.append([q[0], 0.42, q[1]])
	weg("eiland3a", m); fahrer("keks_gross", Vector3(6.4, 0.5, 6.4), -0.25, Vector3(-59.5, 0.45, 87.0), Vector3(-20.0, 0, 6.0), 13.0); m = [[-85.5, 0.42, 94.5]]; glb("makrone1", Vector3(-85.5, 0.42, 94.5)); m.append(st("makrone2", -89.6, 1.7, 98.0)); m.append([-94.2, y(-95.5, 98), 98.0]); weg("eiland3b", m)
	licht("strand3", g(-103, 98, 1.3)); for w in 6: coins([g(-103 + sin(w * TAU / 6) * 3.4, 98 + cos(w * TAU / 6) * 3.4, 0.8)])
	glb("zucker", g(-105.5, 94.0), 20); glb("zucker", g(-107, 95.2), 50, 0.8)
	# 4 Kanone
	ent(s(Kanone.new(), {"ziel": Vector3(103, 5.2, 98), "hoch": 20.0}), "Kanone", g(24, 80)); ent(s(Kanone.new(), {"ziel": g(14, 90, 0.2), "hoch": 20.0}), "Kanone2", g(99.6, 95.6)); glb("zucker", g(20.6, 81.6), 15, 0.95); licht("strand4", g(106.4, 100.4, 5.3))
	var z := [[102.6, y(102.6, 98), 98.0]]; var hh := y(104, 98); glb("zucker", Vector3(105.4, hh, 97.6), 12); z.append([105.4, hh + 1.5, 97.6]); z.append(st("riegel3", 108.2, hh + 2.9, 99.2, 30)); weg("eiland4", z)
	line(Vector2(1.5, 92), Vector2(1.5, 80), 6); line(Vector2(-8, 88), Vector2(-20, 84), 6); line(Vector2(18, 86), Vector2(22, 82), 3); ent(s(HintSign.new(), {"text": "Bonbonkanone\nBenutzung auf eigene Gefahr"}), "Schild", g(21.6, 78.2), 20)
	for q: Array in [[-14, 91.5], [12, 97], [-6, 100], [-30, 87]]: glb("zucker", g(q[0], q[1], -0.35), q[0] * 31, 0.8)
	for q: Array in [[-9, 97.0], [16, 90], [-21, 88.4]]: ent(Gull.new(), "Moewe", g(q[0], q[1]), rng.randf() * 360)

func dorf() -> void:
	var b := Vector3(0, y(0, 38), 38); glb("brunnen", b); belegt.append(Vector3(0, 6, 38)); licht("dorf1", b + Vector3.UP * 5.5); glb("marsh0", g(4.4, 36.4)); var w := [[8.0, y(8, 34.6), 34.6], [4.4, b.y + 1.4, 36.4]]; w.append(st("butterkeks", 2.2, b.y + 3.0, 33.0, 30)); w.append([0.6, b.y + 3.0, 37.0]); wege["brunnen"] = w
	for q: Array in [[-12, 21, 0], [12, 20.5, 1], [-22, 29.5, 2], [21.5, 31.5, 0], [-18.5, 51, 1], [18.5, 54, 2], [-9.5, 61, 0], [10.5, 63.5, 1]]: var p := g(q[0], q[1], -0.05); glb("haus%d" % q[2], p, rad_to_deg(atan2(-q[0], 38 - q[1])), 1.0); belegt.append(Vector3(q[0], 4.6, q[1]))
	laterne("Dorf", "Lebkuchendorf", g(5.6, 28.8), PI); volk("Zimt", 1, "Frau Zimt", "zimt", 12.0, 43.0, -120); glb("tisch", g(10.6, 41.6), 60); ent(s(Schalter.new(), {}), "Kasse", g(9.6, 45.6)); licht("dorf2", g(8.0, 48.6, 1.3), "zimt"); glb("bonbon", g(10.6, 41.6, 1.35), 40, 0.45)
	var lp := g(-7.2, 53.4); ent(Laden.new(), "Laden", lp, 108); for q: Vector2 in [Vector2(0, 0), Vector2(2.2, 0.7), Vector2(-0.6, 1.9), Vector2(0.6, -1.9)]: belegt.append(Vector3(lp.x + q.x, 2.4, lp.z + q.y))
	volk("Opa", 2, "Opa Spekulatius", "opa", -9.6, 42.4, 110); licht("dorf3", g(-7.4, 46.6, 1.3), "kinder")
	for q: Array in [[14.5, 14.2, 0, "Och Mann, du hast mich gefunden!"], [-26.0, 57.0, 0, "Psst, sonst findet mich Opa!"], [26.5, 60.5, 0, "Endlich! Mir war schon richtig langweilig."]]: var v := s(Versteck.new(), {"form": 3, "wer": "Lebkuchenkind", "rolle": "kinder", "text": q[3], "laune": "sorge"}); v.scale = Vector3.ONE * 0.58; ent(v, "Kind", g(q[0], q[1]), q[0] * 9)
	glb("cupcake", g(26.5, 63.6), 0, 0.9); glb("marsh1", g(-26, 59.2), 0, 1.3); glb("zaun", g(13.2, 15.6), 20); glb("zaun", g(15.0, 15.4), 0)
	# Ueber die Daecher
	var d := g(-22, 29.5); var u := [[-12.6, y(-12.6, 32.4), 32.4]]; glb("zucker", g(-15.6, 34.2), 25); u.append([-15.6, y(-15.6, 34.2) + 1.5, 34.2]); u.append(st("riegel3", -18.8, d.y + 3.1, 36.4, 20)); u.append(st("keks", -23.2, d.y + 4.8, 36.8)); u.append(st("butterkeks", -27.4, d.y + 6.4, 33.8, 60)); u.append([-23.6, d.y + 6.4, 30.6]); weg("dach", u); licht("dorf4", d + Vector3.UP * 8.9)
	for q: Array in [[-8, 30], [8.5, 50.5], [-14, 57]]: glb("cupcake", g(q[0], q[1]), q[0] * 20, 0.6)
	for q: Array in [[6.6, 24.6, 30], [-6.8, 24.0, -30], [-15, 45.6, 80], [15.6, 47.4, 100]]: glb("zaun", g(q[0], q[1]), q[2])
	for q: Array in [[-11.6, 36.4, 100], [13.4, 36.0, 250]]: glb("tisch", g(q[0], q[1]), q[2], 0.9)
	for i in 10: coins([b + Vector3(sin(TAU * i / 10) * 6.5, 0.8, cos(TAU * i / 10) * 6.5)])
	line(Vector2(0, 70), Vector2(0, 54), 7); line(Vector2(3, 20), Vector2(0.5, 6), 6)
	for q: Array in [[-5.5, 20], [16.4, 40], [-3.0, 55.6]]: ent(s(Crate.new(), {"loot": 4}), "Kiste", g(q[0], q[1]), rng.randf_range(-20, 20))
	var k := [["Muffin", 0, "Hallo! Bist du zum ersten Mal hier?\nHerr Süßholz da drüben verkauft tolle Hüte.", 8.2, 57.6, 200], ["Tante Vanille", 1, "Oben auf dem Schokobrunnen leuchtet etwas.\nKommst du da vielleicht dran?", -3.4, 31.4, 20]]
	for q: Array in k: var v := s(Volk.new(), {"form": q[1], "wer": q[0], "text": q[2]}); ent(v, "Leute", g(q[3], q[4]), q[5])

func fluss() -> void:
	for i in 3: glb("waffelsteg", Vector3(0, 2.72, -1.4 - i * 4.35), 90)
	fahrer("keks_gross", Vector3(6.4, 0.5, 6.4), -0.25, Vector3(-17.0, 0.5, -10.0), Vector3(33.0, 0, 1.6), 15.0); licht("fluss1", Vector3(0, 1.62, -9.2)); for x: float in [-9.0, -5.0, 5.0, 9.0]: coins([Vector3(x, 1.3, -9.2)])
	# Zwanzig Sekunden
	ent(s(Schalter.new(), {"gruppe": "fluss", "zeit": 20.0}), "Fluss20", g(24.5, 4.0)); ent(s(HintSign.new(), {"text": "Stampf auf den Bonbon ({pound} in der Luft).\nDanach hast du 20 Sekunden Zeit."}), "Schild", g(21.8, 5.6), 20); var w := [[27.4, y(27.4, 1.6), 1.6]]
	for q: Array in [[30.6, 3.5, -2.6], [34.8, 4.4, -6.0], [39.6, 5.3, -4.4], [44.2, 6.2, -7.2], [49.0, 7.1, -5.4]]: ent(s(Zeitkeks.new(), {"gruppe": "fluss"}), "Zeitkeks", Vector3(q[0], q[1], q[2]), rng.randf_range(-20, 20)); w.append(q)
	w.append(st("riegel3", 53.6, 7.9, -7.2, 15)); weg("fluss20", w); licht("fluss2", Vector3(53.6, 9.2, -7.2))
	for q: Array in [[-30, 6], [34, 10], [-20, 12], [44, 14]]: ent(s(Crate.new(), {"loot": 4}), "Kiste", g(q[0], q[1]), rng.randf() * 90)
	line(Vector2(-3, -20), Vector2(-1.5, -36), 6); line(Vector2(8, -21), Vector2(40, -38), 9); line(Vector2(-10, -22), Vector2(-40, -43), 9)
	for q: Array in [[-24, -40], [14, -34], [30, -52]]: beisser(q[0], q[1])

func wald() -> void:
	laterne("Wald", "Zuckerwattewald", g(-57.0, 38.0), -PI / 2); volk("Anis", 0, "Anis", "anis", -61.5, 40.4, 60); licht("wald2", g(-63.6, 37.0, 1.3), "kirschen")
	for q: Array in [[-70.5, 47.5], [-86.0, 52.0], [-97.0, 36.0], [-78.0, 12.0], [-60.0, 20.5]]: sammel("kirschen", "kirsche", "nimm", 0.36, g(q[0], q[1], 0.05))
	# Die groesste Stange
	var c := Vector2(-85, 43); var h := y(c.x, c.y); glb("stange_gross", Vector3(c.x, h, c.y), 40, 1.25); var w := [[-80.0, y(-80, 41), 41.0]]; var n := 0
	for q: Array in [[2.0, 0.6], [3.8, 1.75], [5.6, 2.9], [7.3, 4.1], [9.0, 5.3]]: w.append(st("makrone%d" % (n % 3), c.x + sin(q[1] + PI / 3) * 3.7, h + q[0], c.y + cos(q[1] + PI / 3) * 3.7)); n += 1
	w.append(st("keks", c.x - 1.2, h + 10.8, c.y - 1.0)); weg("stange", w); licht("wald1", Vector3(c.x - 1.2, h + 12.1, c.y - 1.0)); for i in 3: coins([Vector3(w[i * 2 + 1][0], w[i * 2 + 1][1] + 0.8, w[i * 2 + 1][2])])
	# Lichtung mit vier Beissern
	belegt.append(Vector3(-89, 8.5, 26)); for q: Array in [[-86, 23], [-92, 24], [-91, 30], [-86, 29.5]]: beisser(q[0], q[1], "vier", 5.0)
	licht("wald3", g(-89, 26.5, 1.3), "vier")
	# Wackelpudding nach Westen
	var x0 := -74.6; var v: Array = [[-67.5, y(-67.5, -8.6), -8.6]]
	for i in 5: var p := Vector3(-76.4 - i * 7.2, 0.05, -9.0 + sin(i * 1.7) * 1.3); feder(p, 5.0, 1.45, i); coins([p + Vector3.UP * 4.6]); v.append([p.x, 1.4, p.z])
	wege["gelee_west"] = v; licht("wald4", g(-118.5, -8, 1.3)); feder(g(-112.6, -8.6, -0.1), 5.0, 1.2); glb("kandis", g(-122.6, -11.6), 30, 1.6)
	for i in 5: coins([g(-118.5 + sin(TAU * i / 5) * 2.8, -8 + cos(TAU * i / 5) * 2.8, 0.8)])
	line(Vector2(-24, 39.6), Vector2(-52, 35.6), 9); line(Vector2(-64, 26), Vector2(-60, 2), 7)
	for q: Array in [[-73, 38], [-80, 20], [-66, 53], [-99, 45]]: ent(s(Crate.new(), {"loot": 4}), "Kiste", g(q[0], q[1]), rng.randf() * 90)
	beisser(-70, 18); beisser(-76, 50)

func gelee() -> void:
	laterne("Gelee", "Geleehügel", g(46.0, 44.0), PI / 2); feder(g(49.6, 40.8, -0.1), 6.0, 1.25); volk("Nelke", 0, "Nelke", "nelke", 57.6, 55.0, -60)
	feder(Vector3(66.4, 6.2, 34.6), 6.4, 1.3, 1); feder(Vector3(77.4, 10.4, 45.6), 7.2, 1.3, 2); licht("gelee1", g(84.4, 36.4, 2.0)); glb("erdbeere", g(86.4, 34.4), 0, 1.2)
	wege["gelee_hoch"] = [[46.0, y(46, 41), 41.0], [49.6, y(49.6, 40.8), 40.8], [54.4, 6.2, 40.0]]
	sammel("ringe", "donuttor", "tor", 0.95, Vector3(61.4, 6.2, 47.6), 80); sammel("ringe", "donuttor", "tor", 0.95, g(84.0, 51.6), 10); sammel("ringe", "donuttor", "tor", 0.95, g(86.4, 41.0, 0.0), 30); licht("gelee2", g(78.0, 56.6, 1.3), "ringe")
	var f := g(61.0, 60.4); glb("brauseflasche", f); ent(s(Brause.new(), {"hoehe": 12.5}), "Brause", f + Vector3.UP * 3.75); glb("marsh2", f + Vector3(2.7, 0, 0.6)); glb("marsh1", f + Vector3(2.9, 0, -1.9), 0, 0.7); var o := f + Vector3(0, 15.6, -4.6); glb("keks_gross", o); glb("wolke", o + Vector3(0, -1.6, 0), 0, 1.4); glb("wolke", o + Vector3(2.4, -1.9, 1.4), 90, 1.0); licht("gelee3", o + Vector3(0, 1.3, -0.6)); wege["brause"] = [[f.x + 4.8, f.y, f.z - 0.4], [f.x + 2.7, f.y + 1.4, f.z + 0.6]]
	line(Vector2(18, 45.4), Vector2(42, 40.6), 8); for i in 7: var a := TAU * i / 7.0; coins([g(74 + sin(a) * 19.5, 44 + cos(a) * 19.5, 0.8)])
	for q: Array in [[60, 32], [72, 62], [92, 48]]: beisser(q[0], q[1])
	feder(g(95.6, 40.0, -0.1), 6.0, 1.3, 1); feder(g(56, 20, -0.1), 6.8, 1.2, 2); coins([g(56, 20, 4.0), g(56, 20, 5.2)])
	for q: Array in [[69, 55], [90, 58], [70, 30]]: ent(s(Crate.new(), {"loot": 4}), "Kiste", g(q[0], q[1]), rng.randf() * 90)

func werk() -> void:
	var c := g(82, -52); laterne("Werk", "Waffelwerk", g(62.0, -45.6), PI / 2); volk("Muskat", 1, "Muskat", "muskat", 65.6, -44.4, -70); pfosten(c + Vector3.UP * 8.3, 0.75); belegt.append(Vector3(c.x, 11.0, c.z))
	for q: Array in [[1.5, 0.42, 7.0], [3.9, -0.48, 6.6], [6.3, 0.55, 6.2]]: ent(s(Dreher.new(), {"model": "waffel", "arme": 3, "radius": q[2] - 1.6, "tempo": q[1], "masse": Vector3(3.1, 0.38, 3.1), "runter": -0.20}), "Dreher", c + Vector3.UP * q[0])
	glb("keks_gross", c + Vector3.UP * 8.6, 0, 0.75); licht("werk1", c + Vector3.UP * 9.9)
	for q: Array in [[70.5, -61, 60], [94, -60, -70], [95, -45, -110], [84, -39.5, 170]]: glb("waffelwand", g(q[0], q[1], -0.1), q[2])
	# Murmelbahn: zwei Spuren bergauf
	var a := Vector3(66.0, y(66, -73) - 0.1, -73.0); var b := Vector3(94.0, 12.2, -73.0); var d := b - a; var n := 7; var hang := rad_to_deg(asin(d.y / d.length()))
	for i in n:
		for k in 2: var p := a.lerp(b, (i + 0.5) / n) + Vector3(0, 0, -1.5 + k * 3.05); var t := glb("waffelsteg", p, 0); t.rotation = Vector3(0, 0, deg_to_rad(hang)); belegt.append(Vector3(p.x, 3.0, p.z))
		pfosten(a.lerp(b, (i + 0.5) / n) + Vector3(0, -0.5, 0), 0.3)
	glb("keks_gross", b + Vector3(3.0, 0.05, 0), 0, 1.05); pfosten(b + Vector3(3.0, -0.5, 0), 0.5); licht("werk2", b + Vector3(3.6, 1.4, 0)); belegt.append(Vector3(98, 5, -73))
	for k in 2:
		var o := Vector3(0, 0.98, -1.5 + k * 3.05); var kante := a.x - 3.0; while bo.hoehe(kante - 0.4, a.z + o.z, 99.0) > -50.0: kante -= 0.2
		for i in 5: belegt.append(Vector3(lerpf(kante, a.x, i / 4.0), 2.0, a.z + o.z))
		ent(s(Murmelbahn.new(), {"rohr": true, "weg": PackedVector3Array([b + o + Vector3(-1.2, 3.0, 0), b + o + Vector3(-2.9, -0.75, 0), a + o + Vector3(1.0, 0.35, 0), Vector3(a.x - 2.0, y(a.x - 2.0, a.z + o.z) + 0.95, a.z + o.z), Vector3(kante, y(kante, a.z + o.z) + 1.0, a.z + o.z)]), "takt": [2.9, 3.7][k], "tempo": [6.6, 7.6][k], "r": 1.0}), "Murmeln", Vector3.ZERO)
	for q: Array in [[1.2, -3.02], [1.2, 0.02], [1.2, 3.06], [2.5, -3.02], [2.5, 0.02], [2.5, 3.06]]: pfosten(b + Vector3(q[0], 4.1, q[1]), 0.12, b.y - 0.3)      # tragen die Waffelroellchen
	for i in 5: coins([a.lerp(b, 0.12 + i * 0.18) + Vector3(0, 0.9, -1.5 + (i % 2) * 3.05)])
	line(Vector2(48, -43), Vector2(60, -49), 4); for q: Array in [[74, -40], [101, -52], [88, -78]]: ent(s(Crate.new(), {"loot": 4}), "Kiste", g(q[0], q[1]), rng.randf() * 90)
	beisser(70, -52); beisser(97, -62); for q: Array in [[72, -66, 0], [101, -58, 1], [90, -33.5, 0]]: glb("cupcake", g(q[0], q[1]), 40, 1.1)

## Treppe aus Schokowuerfeln an einer Stufe: Punkte auf einem Kreis um den Berg
func stufen(n: String, w0: float, r: float, unten: float, oben: float) -> void:
	var p := func(w: float, q: float) -> Vector2: return BERG + Vector2(sin(w), cos(w)) * q
	var a: Vector2 = p.call(w0 - 0.20, r + 3.6); var l := [[a.x, y(a.x, a.y), a.y]]; var k := 0; var b: Vector2 = p.call(w0, r + 2.0); var h := y(b.x, b.y) - 0.15; oben = y(BERG.x + sin(w0 + 0.5) * (r - 2.5), BERG.y + cos(w0 + 0.5) * (r - 2.5))
	while h + 2.05 < oben:
		h += 2.0; var q: Vector2 = p.call(w0 + k * 3.3 / r, r + 2.0); var u := bo.hoehe(q.x, q.y, 99.0); var z := h - 2.0
		while z > u - 1.9: glb("schokowuerfel", Vector3(q.x, z, q.y), rad_to_deg(w0 + k * 3.3 / r)); z -= 2.0
		l.append([q.x, h, q.y]); k += 1
	var e: Vector2 = p.call(w0 + k * 3.3 / r, r - 1.6); l.append([e.x, y(e.x, e.y), e.y]); weg(n, l)
func berg() -> void:
	laterne("Berg", "Schokoberg", g(-45.0, -50.0), -2.2); volk("Ingwer", 2, "Ingwer", "ingwer", -48.4, -47.4, 40)
	stufen("berg1", 1.15, 31.0, 4.2, 9.5); stufen("berg2", 0.35, 22.5, 9.5, 15.5); stufen("berg3", -0.75, 14.0, 15.5, 21.5)
	# Krater: Kekse ueber heissem Kakao
	var o := Vector3(BERG.x, 18.3, BERG.y); var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 8.6; c.bottom_radius = 8.6; c.height = 0.4; c.radial_segments = 48; m.mesh = c; m.position = o - Vector3.UP * 0.2; m.material_override = load("res://assets/materials/s_fluss.tres"); m.name = "Kakao"; own(m); ent(s(Heiss.new(), {"radius": 7.4}), "Heiss", o); belegt.append(Vector3(o.x, 9.5, o.z))
	var w := [[o.x - 9.6, y(o.x - 9.6, o.z + 1.0), o.z + 1.0]]; for q: Array in [[-5.4, 2.4], [-1.6, 4.9], [2.8, 3.6], [4.2, -0.8]]: broesel(o + Vector3(q[0], 1.4, q[1])); w.append([o.x + q[0], o.y + 1.4, o.z + q[1]])
	w.append([o.x, o.y + 1.6, o.z - 0.6]); weg("krater", w); glb("makrone1", o + Vector3(0, 1.6, -0.6), 0, 0.8); licht("berg1", o + Vector3(0, 2.8, -0.6))
	# Lakritzschacht auf der ersten Stufe
	var q := BERG + Vector2(-24.6, 9.0); var h := y(q.x, q.y) - 0.3; for k: float in [-1.68, 1.68]: glb("lakritzwand", Vector3(q.x, h, q.y + k), 0)
	licht("berg2", Vector3(q.x, h + 8.9, q.y)); for i in 3: coins([Vector3(q.x, h + 2.4 + i * 1.8, q.y)])
	ent(s(HintSign.new(), {"text": "Spring zwischen den Wänden hin und her,\num nach oben zu kommen."}), "Schild", g(q.x + 4.0, q.y + 3.2), 30); lvl.set_meta("schacht", Vector3(q.x, h + 0.3, q.y))
	for z in [[-46, -62], [-104, -60], [-70, -88], [-52, -72]]: beisser(z[0], z[1])
	for z: Array in [[-58, -78], [-98, -84], [-104, -48]]: ent(s(Crate.new(), {"loot": 5}), "Kiste", g(z[0], z[1]), rng.randf() * 90)
	for i in 8: var v := 1.5 + i * 0.42; coins([g(BERG.x + sin(v) * 26.6, BERG.y + cos(v) * 26.6, 0.8)])

func tp(w: float, r: float, h: float) -> Vector3: return Vector3(TORTE.x + sin(w) * r, TORTE.y + h, TORTE.z + cos(w) * r)
func torte() -> void:
	for i in 4: glb("torte%d" % i, TORTE + Vector3.UP * [0.0, 7.0, 14.0, 21.5][i])
	belegt.append(Vector3(0, 33.5, -78)); laterne("Torte", "Am Fuß der Torte", g(4.6, -41.0), PI); volk("Kardamom", 0, "Kardamom", "kardamom", -5.0, -41.0, 30)
	# unten -> 12: Marshmallows und Butterkekse
	var a := [[0.0, 5.0, -41.0]]; var f := func(l: Array, m: String, w: float, r: float, h: float) -> void: var p := tp(w, r, h); tritt(m, p, rad_to_deg(w), 1.0, TORTE.y + [0.0, 7.0, 14.0, 21.5][0 if r > 31.4 else (1 if r > 23.9 else (2 if r > 16.8 else 3))]); l.append([p.x, p.y, p.z])
	var m0 := tp(0.10, 34.4, 0.0); glb("marsh0", m0, 0, 1.25); a.append([m0.x, 6.75, m0.z]); f.call(a, "butterkeks", 0.22, 34.0, 3.4); f.call(a, "butterkeks", 0.34, 33.8, 5.2); var e := tp(0.40, 29.8, 7.0); a.append([e.x, 12.0, e.z]); weg("torte1", a)
	for i in 3: var w: float = [1.35, 2.9, 4.7][i]; sammel("kerzen", "kerze", "kerze", 0.62, tp(w, 27.4, 7.0))
	licht("torte1", tp(0.18, 27.2, 8.3), "kerzen"); for i in 14: coins([tp(0.8 + i * 0.36, 27.4, 7.8)])
	# 12 -> 19: broeselnde Kekse und eine Waffel, die pendelt
	var b := [[tp(5.40, 27.4, 0).x, 12.0, tp(5.40, 27.4, 0).z]]
	for q: Array in [[5.52, 9.0], [5.67, 10.7]]: var p := tp(q[0], 26.4, q[1]); broesel(p, 0.8); b.append([p.x, p.y, p.z])
	var r0 := tp(5.84, 26.2, 12.4); tritt("riegel3", r0, 0, 1.0, 12.0); b.append([r0.x, r0.y, r0.z]); var r1 := tp(5.93, 22.0, 14.0); b.append([r1.x, 19.0, r1.z]); weg("torte2", b)
	# 19 -> 26.5: Gelee und Donuts
	var gp := tp(1.30, 20.2, 14.0); feder(gp, 6.4, 1.2, 1); var d := tp(1.62, 19.6, 18.2); tritt("donut", d, 0, 0.95, 19.0); glb("keks", d + Vector3.UP * 0.42, 0, 0.62); feder(tp(4.1, 20.2, 14.0), 6.4, 1.2, 2); var d2 := tp(4.42, 19.6, 18.2); tritt("donut2", d2, 0, 0.95, 19.0); glb("keks", d2 + Vector3.UP * 0.42, 40, 0.62); laterne("Torte3", "Torte, dritte Etage", tp(1.75, 13.6, 21.5), 1.75 + PI)
	wege["torte3"] = [[tp(1.10, 20.2, 0).x, 19.0, tp(1.10, 20.2, 0).z], [gp.x, 20.0, gp.z], [d.x, d.y + 0.9, d.z]]; for i in 8: coins([tp(1.8 + i * 0.28, 20.2, 14.8)])
	# 26.5 -> 34: Brause
	var br := tp(3.14, 13.6, 21.5); glb("brauseflasche", br, 0, 0.62); ent(s(Brause.new(), {"hoehe": 8.2, "kraft": 9.0}), "Brause", br + Vector3.UP * 2.3); glb("marsh1", tp(2.94, 13.4, 21.5), 0, 0.85); for i in 6: coins([tp(1.95 + i * 0.17, 13.6, 22.3)])
	ent(Grossbeisser.new(), "Beisser", tp(0, 0, 29.1)); licht("torte2", tp(0.0, 4.4, 30.3), "beisser_gross")
	for i in 10: var w := TAU * i / 10.0 + 0.31; glb("erdbeere" if i % 2 == 0 else "sahne", tp(w, 10.2, 28.95), rad_to_deg(w), 1.15); glb("sahne", tp(w + 0.2, 15.4, 21.4), 0, 0.8) if i != 4 and i != 5 and i != 2 else null
	for i in 16: var w := TAU * i / 16.0 + 0.1; if absf(wrapf(w - 5.65, -PI, PI)) > 0.35 and absf(wrapf(w - 0.45, -PI, PI)) > 0.22: glb("sahne", tp(w, 30.0, 6.95), 0, 1.0)
	for i in 12: var w := TAU * i / 12.0 + 0.25; if absf(wrapf(w - 5.96, -PI, PI)) > 0.3 and absf(wrapf(w - 1.6, -PI, PI)) > 0.3 and absf(wrapf(w - 4.4, -PI, PI)) > 0.3: glb("erdbeere", tp(w, 22.4, 13.95), 0, 0.8)
	# Knoepfe zum noerdlichen Eiland
	var k := [[30.0, y(29.2, -110.2), -110.6]]; var i0 := 0
	for q: Array in [[33.0, 3.4, -113.6], [31.6, 4.2, -118.2], [33.6, 5.0, -122.4]]: ent(s(ButtonPlatform.new(), {"beat": i0 % 2}), "Taktknopf", Vector3(q[0], q[1], q[2])); i0 += 1; k.append(q)
	k.append([39.6, y(40, -121.4), -121.4]); wege["takt"] = k; licht("torte3", g(45, -120, 1.3)); glb("kandis", g(48.6, -122.6), 70, 1.5); for i in 5: coins([g(45 + sin(TAU * i / 5) * 2.8, -120 + cos(TAU * i / 5) * 2.8, 0.8)])
	beisser(-22, -112); beisser(16, -44); for q: Array in [[-18, -116], [36, -82], [-37, -72]]: ent(s(Crate.new(), {"loot": 5}), "Kiste", g(q[0], q[1]), rng.randf() * 90)

func bewuchs() -> void:
	var W := [Boden.WIESE]; var S := [Boden.SAND]; var K := [Boden.SCHOKO]; belegt.append(Vector3(0, 9, 96)); belegt.append(Vector3(0, 13.5, 38))
	streu(["watte0", "watte1"], 74, Vector2(-76, 34), 36.0, W, Vector2(0.75, 1.25), 2.4, 0.30); streu(["watte0", "watte1"], 26, Vector2(-14, -14), 78.0, W, Vector2(0.7, 1.1), 3.4, 0.30, 26.0)
	streu(["lutscher0", "lutscher1", "lutscher2"], 60, Vector2(0, 40), 62.0, W, Vector2(0.75, 1.15), 2.0, 0.14, 13.0); streu(["lutscher3"], 12, Vector2(0, 30), 74.0, W, Vector2(0.8, 1.1), 3.4, 0.20, 20.0); streu(["lutscher0", "lutscher1", "lutscher2"], 40, Vector2(20, -60), 78.0, W, Vector2(0.7, 1.2), 2.2, 0.14, 30.0)
	streu(["stange", "stange_gruen"], 110, Vector2(0, -6), 118.0, W, Vector2(0.6, 1.15), 1.4, 0.13); streu(["kugelstiel0", "kugelstiel1", "kugelstiel2"], 130, Vector2(0, 0), 118.0, W, Vector2(0.45, 1.0), 1.1, 0.09)
	streu(["drop0", "drop1", "drop2", "drop3"], 90, Vector2(76, 42), 34.0, W, Vector2(0.5, 1.3), 1.0); streu(["drop0", "drop1", "drop2", "drop3"], 160, Vector2(0, 0), 122.0, W, Vector2(0.5, 1.0), 0.75)
	streu(["kandis"], 46, BERG, 38.0, K, Vector2(0.6, 1.5), 1.6, 0.6); streu(["marsh0", "marsh1", "marsh2"], 30, Vector2(0, 0), 110.0, W, Vector2(0.35, 0.8), 1.3, 0.9); streu(["streusel"], 1500, Vector2(0, -8), 122.0, W, Vector2(0.6, 1.3), 0.15); streu(["streusel"], 260, BERG, 38.0, K, Vector2(0.7, 1.4), 0.15); streu(["drop0", "drop2", "streuselhaufen"], 26, Vector2(0, 88), 40.0, S, Vector2(0.4, 0.9), 0.8)
	streu(["kandis"], 14, Vector2(0, 88), 42.0, S, Vector2(0.4, 0.8), 1.2, 0.5); streu(["bonbon"], 24, Vector2(0, -20), 110.0, W, Vector2(0.5, 1.0), 1.0)
