class_name Pruefung
extends Node3D
## Der Pruefungstraum: Eine Schultafel stellt neun Fragen ueber Nilos eigene Reise. Die Antworten stehen auf Federn in einer Wanne voll Tinte, und wenn die Zeit um ist, versinken die falschen.
## Ursprung = Mitte der Wanne am Boden, die Tafel steht bei -z, die Schulbank bei +z.
const SOLL := 9
const FEHLER := 3
const ZEIT := [11.0, 9.0, 8.5, 8.5, 8.0, 8.0, 8.0, 9.0, 8.0]
const TAFEL := 1.7                          ## Groesse der Tafel
const OBEN := 1.62                          ## Oberkante der Antwortfelder
const TIEF := -1.6
const BANK := Vector3(0, 0, 12.2)
const ORTE3 := [Vector3(-4.2, 0, -0.6), Vector3(0, 0, 2.3), Vector3(4.2, 0, -0.6)]
const ORTE4 := [Vector3(-3.5, 0, -2.7), Vector3(3.5, 0, -2.7), Vector3(-3.5, 0, 2.9), Vector3(3.5, 0, 2.9)]
enum Z { RUHE, FRAGE, AUS, ENDE }
class Frage:
	var t := ""; var r := ""; var f: Array = []
class Schwamm:
	var n: Node3D; var s: Node3D; var von := Vector3.ZERO; var nach := Vector3.ZERO; var t := -1.0
var z := Z.RUHE
var nr := 0                                ## laufende Frage, ab 0
var fehler := 0
var frage: Frage
var antwort: Array = []                    ## Texte A bis D
var richtig := 0
var _letzt := -1                           ## Feld der vorigen richtigen Antwort
var _uhr := 0.0
var _t := 0.0
var _ruhe := 0.0
var _felder: Array[AnimatableBody3D] = []
var _hoch: Array[float] = [0, 0, 0, 0]     ## 1 = oben, 0 = in der Tinte
var _will: Array[float] = [0, 0, 0, 0]
var _fv: Array[float] = [0, 0, 0, 0]
var _platz: Array = [0, 1, 2, 3]
var _ort: Array = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var _dreh := 0.0
var _vier := false
var _erklaert := 0.0
var _liste: Array = []
var _tafel: Node3D
var _bild: Kreidebild
var _mat: ShaderMaterial
var _vp: SubViewport
var _sch: Array[Schwamm] = []
var _schw := 0.0
var _zu := false
var _tausch := 0.0
var _kam := 0.0
var _hand: Node3D
# ---------------------------------------------------------------- was an der Tafel steht
class Kreidebild:
	extends Control
	var frage := ""; var aw: Array = []; var k := 0.0; var zeit := 0.0; var fehler := 0; var nr := 0; var laune := 0.0; var mund := 0.0; var auge := Vector2.ZERO; var haken := -1; var falsch := -1; var gross := ""; var lid := 0.0
	var f: Font = load("res://assets/fonts/CaveatBrush.ttf")
	const W := Color(0.95, 0.94, 0.88); const R := Color(0.98, 0.56, 0.50); const G := Color(0.66, 0.92, 0.62); const Y := Color(0.99, 0.87, 0.52); const B := Color(0.60, 0.80, 0.98)
	func strich(p: PackedVector2Array, c: Color, d: float) -> void: draw_polyline(p, c, d, true); draw_circle(p[0], d * 0.5, c, true, -1, true); draw_circle(p[-1], d * 0.5, c, true, -1, true)
	func bogen(o: Vector2, r: Vector2, a: float, b: float, c: Color, d: float, n := 26) -> void:
		var p := PackedVector2Array(); for i in n + 1: var w := lerpf(a, b, float(i) / n); p.append(o + Vector2(cos(w), sin(w)) * r * (1.0 + 0.012 * sin(w * 7.0 + o.x)))
		strich(p, c, d)
	func satz(t: String, o: Vector2, gr: int, c: Color, breit := -1.0) -> void: draw_string(f, o, t, HORIZONTAL_ALIGNMENT_LEFT if breit < 0.0 else HORIZONTAL_ALIGNMENT_CENTER, breit, gr, c)
	func _draw() -> void:
		# Gesicht: runde Brille, strenger Dutt, und der Mund redet mit
		var o := Vector2(512, 118); bogen(o + Vector2(0, -10), Vector2(150, 112), -PI * 0.98, -PI * 0.02, W, 9.0, 34); bogen(o + Vector2(0, -126), Vector2(38, 26), 0.25, TAU - 0.35, W, 9.0); strich(PackedVector2Array([o + Vector2(-46, -132), o + Vector2(48, -112)]), Y, 10.0)
		for s: float in [-1.0, 1.0]:
			var e := o + Vector2(s * 58, -6); bogen(e, Vector2(44, 42), 0.1, TAU + 0.16, W, 9.0, 32); var h := 1.0 - lid
			if lid > 0.8 or laune > 1.5: bogen(e + Vector2(0, 12), Vector2(20, 18), PI * 1.08, PI * 1.92, W, 10.0)
			else: draw_circle(e + auge * 17.0, 11.0 * (0.4 + 0.6 * h), W, true, -1, true)
			strich(PackedVector2Array([e + Vector2(-s * 34, -62 + 22.0 * maxf(0.0, -laune)), e + Vector2(s * 30, -62 - 6.0 * maxf(0.0, -laune) - 8.0 * maxf(0.0, laune))]), W, 11.0)
		strich(PackedVector2Array([o + Vector2(-15, -12), o + Vector2(15, -12)]), W, 9.0); strich(PackedVector2Array([o + Vector2(-4, 14), o + Vector2(8, 32), o + Vector2(-4, 36)]), W, 8.0)
		if mund > 0.08: bogen(o + Vector2(0, 66), Vector2(30, 5.0 + 15.0 * mund), 0.0, TAU, W, 9.0)
		elif laune >= 0.5: bogen(o + Vector2(0, 50), Vector2(44, 24), 0.25, PI - 0.25, W, 10.0)
		elif laune <= -0.5: bogen(o + Vector2(0, 80), Vector2(38, 18), PI + 0.35, TAU - 0.35, W, 10.0)
		else: strich(PackedVector2Array([o + Vector2(-26, 66), o + Vector2(0, 68), o + Vector2(26, 64)]), W, 10.0)
		# links die Nummer, rechts die Fehler als rote Kreuze
		if nr > 0: satz("Frage %d" % nr, Vector2(44, 84), 62, Y); satz("von %d" % Pruefung.SOLL, Vector2(70, 136), 46, W)
		if nr > 0 or fehler > 0:
			satz("Fehler", Vector2(808, 78), 50, W)
			for i in Pruefung.FEHLER:
				var q := Vector2(826 + i * 54, 116); if i < fehler: strich(PackedVector2Array([q + Vector2(-16, -18), q + Vector2(17, 17)]), R, 9.0); strich(PackedVector2Array([q + Vector2(17, -16), q + Vector2(-15, 18)]), R, 9.0)
				else: bogen(q, Vector2(17, 17), 0.0, TAU, Color(W, 0.45), 4.0)
		if gross != "":
			var zl := gross.split("\n"); for i in zl.size(): satz(zl[i], Vector2(0, 330 + i * 92), 84, Y, 1024)
			return
		if frage == "": return
		var z_ := frage.split("\n"); var rest := int(k * 40.0); var fg := 90; for t in z_: fg = mini(fg, passt(t, 950.0, 90))
		for i in z_.size(): satz(z_[i].left(maxi(rest, 0)), Vector2(40, (284 if z_.size() > 1 else 320) + i * 78), fg, W); rest -= z_[i].length()
		if k > 0.9:
			var drei := aw.size() == 3; var br := 262.0 if drei else 420.0; var gr := 80; for t: String in aw: gr = mini(gr, passt(t, br, 80))
			for i in aw.size():
				var q := Vector2(40 + 330 * i, 488) if drei else Vector2(44 + 492 * (i % 2), 446 + 82 * (i / 2)); var c: Color = [R, B, G, Y][i]; var a := 0.35 if haken >= 0 and haken != i else 1.0; satz("ABCD"[i], q, 84, Color(c, a)); satz(aw[i], q + Vector2(56, 0), gr, Color(W, a))
				if haken == i: strich(PackedVector2Array([q + Vector2(-30, -24), q + Vector2(-14, -2), q + Vector2(20, -66)]), G, 11.0)
				if falsch == i: strich(PackedVector2Array([q + Vector2(-10, -22), q + Vector2(240, -28)]), R, 9.0)
		if zeit > 0.0: strich(PackedVector2Array([Vector2(40, 566), Vector2(44 + 940 * zeit, 568)]), R if zeit < 0.3 else B, 11.0)
	## Schriftgroesse, mit der ein Satz in die Breite passt
	func passt(t: String, breit: float, gr: int) -> int: var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x; return gr if w <= breit else int(gr * breit / w)
# ---------------------------------------------------------------- Aufbau
func _ready() -> void:
	add_child(Ent.glb("tintenwanne")); var m := MeshInstance3D.new(); var d := CylinderMesh.new(); d.top_radius = 7.66; d.bottom_radius = 7.66; d.height = 0.02; d.radial_segments = 64; m.mesh = d; var tm := ShaderMaterial.new(); tm.shader = load("res://shaders/tinte.gdshader"); tm.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); m.material_override = tm; m.position.y = 0.60; add_child(m)
	_tafel = Ent.glb("schultafel"); _tafel.scale = Vector3.ONE * TAFEL; _tafel.position = Vector3(0, 0, -11.4); add_child(_tafel); var b := Ent.glb("schulbank"); b.position = BANK; add_child(b); for m2: Node3D in [_tafel, b]: for k: StaticBody3D in m2.find_children("*", "StaticBody3D", true, false): k.add_to_group("glatt")
	_vp = SubViewport.new(); _vp.size = Vector2i(1024, 586); _vp.transparent_bg = true; _vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; _vp.disable_3d = true; add_child(_vp); _bild = Kreidebild.new(); _bild.size = Vector2(1024, 586); _vp.add_child(_bild)
	var q := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(8.3, 4.75); q.mesh = qm; _mat = ShaderMaterial.new(); _mat.shader = load("res://shaders/kreide.gdshader"); _mat.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); _mat.set_shader_parameter("bild", _vp.get_texture()); q.material_override = _mat; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.position = Vector3(0, 4.6, 0.14); _tafel.add_child(q)
	for i in 4:
		var a := AnimatableBody3D.new(); a.sync_to_physics = true; a.collision_layer = 1; a.add_to_group("glatt"); a.add_to_group("fluechtig"); a.position = Vector3(0, TIEF, 0); var g := Ent.glb("antwort%d" % i); g.scale = Vector3(1.15, 1.0, 1.15); a.add_child(g); var c := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(3.34, 0.5, 3.34); c.shape = bx; c.position.y = -0.25; a.add_child(c); add_child(a); _felder.append(a)
	for i in 3:
		var s := Schwamm.new(); s.n = Ent.glb("tafelschwamm"); s.n.visible = false; add_child(s.n); s.s = MeshInstance3D.new(); var sm := CylinderMesh.new(); sm.top_radius = 1.0; sm.bottom_radius = 1.0; sm.height = 0.02; (s.s as MeshInstance3D).mesh = sm; (s.s as MeshInstance3D).material_override = load("res://assets/materials/d_schatten.tres"); s.s.visible = false; add_child(s.s); _sch.append(s)
	_grund()
func _malen() -> void: _bild.queue_redraw(); _vp.render_target_update_mode = SubViewport.UPDATE_ONCE
## Ruhezustand: Entweder wartet die Tafel auf einen Schueler, oder die Eins steht schon da
func _grund() -> void:
	z = Z.ENDE if Game.geloest("pruefung") else Z.RUHE; _bild.frage = ""; _bild.nr = 0; _bild.fehler = 0; _bild.haken = -1; _bild.falsch = -1; _bild.zeit = 0.0; _bild.mund = 0.0; _mat.set_shader_parameter("spiegel", 0.0); nr = 0; fehler = 0; _letzt = -1; _dreh = 0.0
	if z == Z.ENDE: _bild.laune = 2.0; _bild.gross = "Eine Eins!\nMit Sternchen!"; for i in 4: _will[i] = 1.0; _platz[i] = i; _ort[i] = ORTE4[i]
	else: _bild.laune = 0.0; _bild.gross = "Heute: Test\nBitte hinsetzen."; for i in 4: _will[i] = 0.0
	_malen()
# ---------------------------------------------------------------- Die Fragen
static func fr(t: String, r: Variant, f: Array) -> Frage: var q := Frage.new(); q.t = t; q.r = str(r); q.f = f.map(func(x: Variant) -> String: return str(x)); return q
static func um(n: int, mind := 0) -> Array:
	var a: Array = []
	for d: int in [1, -1, 2, -2, 3, 4]: if n + d >= mind and a.size() < 3: a.append(n + d)
	return a
static func auf_dem_kopf() -> String: return Kleider.WAREN[Game.hut].name if Kleider.WAREN.has(Game.hut) else "Gar nichts"
static func leicht() -> Array: return [
	fr("Wer hat dich gebaut?", "Mira", ["Funke", "Anton", "Oma Plumeau"]),
	fr("Welche Nummer hat das Schaf,\ndas einfach nicht einschläft?", 48, [47, 84, 18]),
	fr("Wie viele Kaugummis passen\nin den Kugelspucker?", Aufsaetze.LISTE.kugeln.vorrat, [6, 10, 12]),
	fr("Wie heißt der Direktor\nvom Zirkus Absurdio?", "Firlefanz", ["Fridolin", "Kardamom", "Blinkert"]),
	fr("Wo hast du die Klatschhand\ngefunden?", "Im Zirkus", ["Im Wasser", "Zu Hause", "Im Bett"]),
	fr("Wie heißt der große Bär\nim Kinderzimmer?", "Brummbert", ["Brombert", "Brunobert", "Norbert"])]
func mittel() -> Array: return [
	fr("Wie viele Sekunden ist es\nunter dem Nachtschirm dunkel?", int(Nachtschirm.DAUER), [4, 5, 10]),
	fr("Wie viele Sekunden hält der\nZeitlupen-Knopf etwas an?", int(Standbild.DAUER), [3, 6, 10]),
	fr("Was hast du gerade\nauf dem Kopf?", auf_dem_kopf(), ["Gar nichts", "Einen Kochtopf", "Ein Kissen", "Clownshut mit Bommeln"].filter(func(x: String) -> bool: return x != auf_dem_kopf()).slice(0, 3)),
	fr("Bei wem gibt es hier\ndie lange Schlafmütze?", "Oma Plumeau", ["Frau Flicken", "Herr Rausch", "Kuno Wecker"]),
	fr("Wie viele Lichter hast du\nim Schlummerland schon?", Game.light_count("traum"), um(Game.light_count("traum"))),
	fr("Was ist schwerer, ein Kilo\nFedern oder ein Kilo Steine?", "Beides gleich", ["Die Federn", "Die Steine", "Das Kilo"])]
func schwer() -> Array:
	var a: Array = [fr("Die wievielte Frage\nist das gerade?", nr + 1, [nr, nr + 2, nr + 3]), fr("Drei Schafe, zwei mit Mütze.\nWie viele Beine sind das?", 12, [6, 8, 14]), fr("Welche Farbe hat das Feld\nmit dem C?", "Grün", ["Rot", "Blau", "Gelb"]), fr("Wie viele Knöpfe hast du\ngerade dabei?", Game.buttons, um(Game.buttons))]
	a.append(fr("Wie viele Fehler hast du\nbis jetzt gemacht?", fehler, [0, 1, 2, 3].filter(func(x: int) -> bool: return x != fehler)))
	if _letzt >= 0: a.append(fr("Welcher Buchstabe war gerade\neben richtig?", "Das %s" % "ABCD"[_letzt], [0, 1, 2, 3].filter(func(x: int) -> bool: return x != _letzt).map(func(x: int) -> String: return "Das %s" % "ABCD"[x])))
	return a
## naechste Frage, keine zweimal in einem Durchgang
func _naechste() -> void:
	var pool: Array = leicht() if nr < 3 else (mittel() if nr < 6 else schwer()); pool = pool.filter(func(q: Frage) -> bool: return not q.t in _liste); frage = pool[randi() % pool.size()]; _liste.append(frage.t); var n := 3 if nr < 3 else 4
	antwort = frage.f.slice(0, n - 1); richtig = randi() % n; antwort.insert(richtig, frage.r); z = Z.FRAGE; _uhr = ZEIT[nr]; _bild.k = 0.0; _bild.frage = frage.t; _bild.aw = antwort; _bild.nr = nr + 1; _bild.gross = ""; _bild.haken = -1; _bild.falsch = -1; _bild.laune = 0.0; _schw = 2.4
	_mat.set_shader_parameter("spiegel", 1.0 if nr == 7 else 0.0); _vier = nr >= 3; _platz = [0, 1, 2, 3]; if nr >= 4: _platz.shuffle()
	_tausch = 3.2 if nr == 8 else -1.0
	for i in 4: _will[i] = 1.0 if i < n else 0.0; if _hoch[i] < 0.05: _ort[i] = _stelle(i)
	Sfx.at("kreide", _tafel.global_position, -6, 0.05)
func _stelle(i: int) -> Vector3:
	if not _vier: return ORTE3[mini(_platz[i], 2)]
	return (ORTE4[_platz[i]] as Vector3).rotated(Vector3.UP, _dreh)
# ---------------------------------------------------------------- Ablauf
func los() -> void:
	z = Z.FRAGE; nr = 0; fehler = 0; _letzt = -1; _liste = []; _dreh = 0.0; _bild.fehler = 0; Sfx.at("gong", _tafel.global_position, -3, 0.0, 1.3); Game.cam.fest = kamera; _kam = 0.0; Game.hint.emit(""); _naechste()
## Wer steht wo? -1 = auf keinem Feld
func feld(q: Vector3) -> int:
	for i in 4: var d := q - _felder[i].position; if _hoch[i] > 0.5 and absf(d.x) < 1.85 and absf(d.z) < 1.85 and d.y > -0.4 and d.y < 3.2: return i
	return -1
func _pruefen(f: int) -> void:
	z = Z.AUS; _ruhe = 2.1; _bild.k = 3.0; _bild.haken = richtig; _bild.zeit = 0.0; for i in 4: _will[i] = 1.0 if i == richtig else 0.0
	if f == richtig: _bild.laune = 1.0; Sfx.play("richtig", -2); Fx.burst("spark", _felder[richtig].global_position + Vector3.UP * 0.6, 1.0); _ruhe = 1.3
	else: fehler += 1; _bild.falsch = f; _bild.laune = -1.0; _bild.fehler = fehler; Sfx.play("falsch", -2)
	_letzt = richtig; nr += 1; _malen()
func _fertig() -> void:
	var fe := fehler; z = Z.ENDE; Game.cam.fest = Callable(); Game.cam.snap(global_rotation.y); Game.hud.uhr(0.0); _grund(); Sfx.play("bereit"); Fx.burst("konfetti", _tafel.global_position + global_basis.z * 2.0 + Vector3.UP * 5.0, 1.6); Game.level.merk_text("test_eins", fe); Game.level.fertig("pruefung")
func _abbruch(text := "") -> void:
	Game.hud.uhr(0.0); Game.cam.fest = Callable(); for s in _sch: s.t = -1.0; s.n.visible = false; s.s.visible = false
	_grund(); if text != "": Game.level.merk_text(text)
## Drei Fehler: durchgefallen, zurueck auf die Bank
func _durch(p: Nilo) -> void:
	_zu = true; _bild.gross = "Sechs.\nSetzen!"; _bild.frage = ""; _bild.laune = -1.0; _malen(); await get_tree().create_timer(1.1, false).timeout
	p.stop_all(); p.st = Nilo.S.LOCK; await Game.hud.iris_out(0.3); _abbruch(); var y := global_rotation.y; p.teleport(to_global(BANK + Vector3(0, 0.1, 5.0)), y + PI); p.st = Nilo.S.NORMAL; Game.cam.snap(y); Game.level.merk_text("test_durch"); await Game.hud.iris_in(0.3); _zu = false
func kamera() -> Array:
	var k := smoothstep(0.0, 1.0, _kam); var q := to_local(Game.player.global_position); var o := Vector3(clampf(q.x, -6, 6) * 0.22, 9.4, 15.2); return [to_global(o), to_global(Vector3(o.x * 0.4, lerpf(2.0, 3.9, k), -6.5)), 52.0]
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	_t += dt; var q := to_local(p.global_position); var w := Vector2(q.x, q.z).length(); if w > 60.0: return
	_felder_an(dt); if _zu: return
	if z != Z.RUHE and z != Z.ENDE:
		if p._dead: _abbruch(); return
		if w > 17.5: _abbruch("test_weg"); return
	# Tinte: wirft ihn in hohem Bogen wieder hinaus
	if w < 7.5 and q.y < 0.70 and q.y > -2.0 and p.velocity.y <= 0.5 and Game.state == Game.State.PLAY and not p._dead:
		p.bounce(3.6, "bounce", "jump2"); Sfx.at("splash", p.global_position, -2, 0.08, 0.75); Fx.burst("tinte", p.global_position + Vector3.UP * 0.4, 1.4)
		if z in [Z.RUHE, Z.ENDE] and _will[0] < 0.5: p.velocity += global_basis * Vector3(q.x, 0, q.z).normalized() * 5.0      # ohne Felder kommt er sonst nicht hinaus
	if Game.state != Game.State.PLAY: return
	_gesicht(dt, q); _kam = minf(1.0, _kam + dt * 1.2)
	match z:
		Z.RUHE:
			_erklaert -= dt; if w < 19.0 and q.z > 9.0 and q.y < 3.0 and _erklaert <= 0.0: _erklaert = 25.0; Game.level.merk_text("test_los")
			if absf(q.x - BANK.x) < 1.6 and absf(q.z - BANK.z - 1.0) < 2.2 and q.y > 0.75 and q.y < 2.3 and p.is_on_floor() and p.st == Nilo.S.NORMAL: los()
		Z.FRAGE:
			_bild.k = minf(3.0, _bild.k + dt * 2.2); _uhr -= dt; _bild.zeit = clampf(_uhr / ZEIT[nr], 0.0, 1.0); _vp.render_target_update_mode = SubViewport.UPDATE_ONCE; _bild.queue_redraw(); _schwaemme(dt, p, q)
			var n := ceili(_uhr); if n <= 3 and n < ceili(_uhr + dt) and n > 0: Sfx.play("tick", -5, 0.0, 1.0)
			if nr >= 5: _dreh += dt * (0.34 if nr % 2 == 1 else -0.34)
			if _tausch > 0.0: _tausch -= dt; if _tausch <= 0.0: _tausch = 1.9 if _uhr > 3.4 else -1.0; var a := randi() % 4; var b := (a + 1 + randi() % 3) % 4; var c: int = _platz[a]; _platz[a] = _platz[b]; _platz[b] = c; Sfx.at("whoosh", global_position, -7, 0.05, 1.2)
			var f := feld(q); if f >= 0 and p.st == Nilo.S.POUND_LAND and _uhr < ZEIT[nr] - 0.8: _pruefen(f)      # stampfen heisst: abgeben
			elif _uhr <= 0.0: _pruefen(f)
		Z.AUS:
			_ruhe -= dt; _schwaemme(dt, p, q)
			if _ruhe <= 0.0:
				if fehler >= FEHLER: _durch(p)
				elif nr >= SOLL: _fertig()
				else: _naechste()
func _felder_an(dt: float) -> void:
	for i in 4:
		_fv[i] += ((_will[i] - _hoch[i]) * 150.0 - _fv[i] * (13.0 if _will[i] > 0.5 else 24.0)) * dt; _hoch[i] = maxf(0.0, _hoch[i] + _fv[i] * dt); if z != Z.ENDE and z != Z.RUHE: _ort[i] = (_ort[i] as Vector3).lerp(_stelle(i), 1.0 - exp(-dt * 4.0))
		var o: Vector3 = _ort[i]; _felder[i].position = Vector3(o.x, lerpf(TIEF, OBEN, _hoch[i]) + sin(_t * 1.7 + i * 1.6) * 0.05 * _hoch[i], o.z)
func _gesicht(dt: float, q: Vector3) -> void:
	var a := Vector2(clampf(q.x / 7.0, -1, 1), clampf(0.5 + q.z / 14.0, 0.1, 0.9)); var l := 1.0 if fmod(_t, 4.1) < 0.14 else 0.0; var m := absf(sin(_t * 11.0)) if z == Z.FRAGE and _bild.k < 1.3 else 0.0
	if a.distance_to(_bild.auge) > 0.06 or l != _bild.lid or absf(m - _bild.mund) > 0.1: _bild.auge = a; _bild.lid = l; _bild.mund = m; if z != Z.FRAGE: _malen()
## Ab Frage vier wirft sie mit nassen Schwaemmen nach ihm
func _schwaemme(dt: float, p: Nilo, q: Vector3) -> void:
	if nr >= 3 and z == Z.FRAGE and w_(q) < 8.5:
		_schw -= dt
		if _schw <= 0.0:
			_schw = 3.0 if nr < 6 else 2.2; for s in _sch: if s.t < 0.0: s.t = 0.0; s.von = Vector3(2.6 * (1 if randf() < 0.5 else -1), 5.4, -10.6); s.nach = Vector3(q.x, OBEN + 0.3, q.z) + to_local(global_position + Vector3(p.velocity.x, 0, p.velocity.z)) * 0.45; s.n.visible = true; s.s.visible = true; Sfx.at("wurf", to_global(s.von), -3, 0.1); break
	for s in _sch:
		if s.t < 0.0: continue
		s.t += dt / 1.15; var k := s.t; s.n.position = s.von.lerp(s.nach, k) + Vector3.UP * 4.2 * 4.0 * k * (1.0 - k) * 0.6; s.n.rotation = Vector3(_t * 7.0, _t * 3.0, 0.0); s.s.position = Vector3(s.nach.x, OBEN + 0.05, s.nach.z); s.s.scale = Vector3(1, 1, 1) * lerpf(0.35, 1.0, k)
		var d := q + Vector3.UP * 0.6 - s.n.position; if d.length() < 1.15 and Game.state == Game.State.PLAY and not p._dead: k = 1.0; var st := Vector3(d.x, 0, d.z).normalized() if Vector2(d.x, d.z).length() > 0.15 else Vector3.BACK; p.bounce(1.4, "bounce", "hurt"); p.velocity += global_basis * st * 8.0; p._lock_air = 0.3; Game.cam.shake(0.3); Game.buzz(60, 0.8); Sfx.play("hurt", -6)      # kein Herz weg, aber er fliegt vom Feld
		if k >= 1.0: s.t = -1.0; s.n.visible = false; s.s.visible = false; Fx.burst("splash", to_global(s.n.position), 0.7); Sfx.at("plopp", to_global(s.n.position), -2, 0.1, 0.7)
func w_(q: Vector3) -> float: return Vector2(q.x, q.z).length()
