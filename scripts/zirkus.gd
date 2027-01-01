class_name Zirkus
extends Welt
## Zirkus Absurdio: liegt erst im Dunkeln und wacht mit jedem gefundenen Licht ein Stueck weiter auf.

const VORHANG := 8                ## so viele Lichter braucht der Vorhang
const NOETIG := 12
## ab so vielen Lichtern: [Knoten, was dann passiert]
const STUFEN := {1: ["Eingang", ""], 3: ["Karussell", "Das Karussell dreht sich wieder!"], 6: ["Riesenrad", "Das Riesenrad fährt wieder!\nDu kannst jetzt in die Gondeln steigen."], 8: ["Vorhang", "Am großen Zelt gehen die Lampen an.\nJetzt kannst du den Vorhang aufziehen."]}
var halme: Halme
var wach := 0.0
var fest_da := false              ## die grosse Vorstellung laeuft oder ist gelaufen
var _ziel := 0.0
var _lampen: Array = []           ## [MeshInstance3D, ab, Helligkeit, Versatz]
var _schein: Array = []           ## [OmniLight3D, ab, Staerke, Helligkeit]
var _stufe := 0
var _zu := false                  ## Lampen gerade in Bewegung
var _lt := 0.0
@onready var karussell := $Karussell as Karussell
@onready var rad := $Riesenrad as Riesenrad
@onready var schaukel := $Schaukel as Schiffschaukel
@onready var vorhang := $Vorhang as Vorhang
@onready var quaste := $Quaste as Quaste
@onready var kasimir := $Kasimir as Kasimir

func _ready() -> void:
	lied = "zirkus"; tagzeit = "zirkus"; grund("zirkus"); start_yaw = PI; _boat_y = -0.12; boat_at(Vector3(8.6, -0.12, 108.4), -PI / 2)
	halme = Halme.new(); halme.boden = boden; halme.mesh = _first_mesh(Ent.glb("tuft")); var gm := ShaderMaterial.new(); gm.shader = load("res://shaders/grass.gdshader"); gm.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); gm.set_shader_parameter("root", Color(0.07, 0.17, 0.16)); gm.set_shader_parameter("tip_a", Color(0.18, 0.46, 0.40)); gm.set_shader_parameter("tip_b", Color(0.52, 0.62, 0.36)); halme.mat = gm; var ld := get_node_or_null("Laden") as Laden
	if ld: halme.kahl = [Vector3(ld.global_position.x, 3.2, ld.global_position.z), Vector3(ld.matte().x, 1.35, ld.matte().z)]
	add_child(halme); set_quality(Game.quality); _sammle(); var n := Game.light_count(welt); stand(n, 0.0)
	story = StoryZirkus.new(); add_child(story); story.setup(self); kasimir.beaten.connect(_geschafft); quaste.gezogen.connect(_vorhang); for i in 4: if _hat("platz6"): karussell.pferd()
	if _hat("zelt1"): vorhang.auf(0.0); quaste.zu = true
	fest_da = Game.flags.has("show")
	if fast: Game.state = Game.State.PLAY; Game.cam.make_current(); Game.hud.iris_in(0.1); Sfx.music(lied); return
	Game.hud.black(1.0, 0.0); await get_tree().process_frame
	if Game.entry in ["reise", "weiter"] and not Game.flags.has("zirkus_da"): story.ankunft()
	elif Game.entry == "test": Game.hud.black(0.0, 0.0); Game.state = Game.State.PLAY; Game.cam.make_current()
	else: story.landen("", "zirkus")
func set_quality(q: int) -> void:
	super(q); if halme == null: return
	var p := Look.plus(); halme.dichte = ([4.0, 8.0, 13.0, 16.0] if p else [1.5, 3.0, 5.0, 5.0])[q]; halme.weit = ([28.0, 38.0, 50.0, 60.0] if p else [16.0, 22.0, 28.0, 28.0])[q]; halme.neu()
	for l: Array in _schein: (l[0] as OmniLight3D).shadow_enabled = p and q > 1 and l[0].has_meta("schatten")
func _process(dt: float) -> void:
	beat_time += dt; schaukeln(); if Game.state == Game.State.PLAY and player: Sfx.intensity(Vector2(player.velocity.x, player.velocity.z).length() > 2.5)
	if _zu: _glimm(dt)

# ---------------------------------------------------------------- Der Zirkus wacht auf
static func wachheit(n: int) -> float: return 0.0 if n <= 0 else (0.10 + 0.72 * minf(n, 12.0) / 12.0 + 0.18 * clampf((n - 12.0) / 18.0, 0.0, 1.0))
## Alle Lampenketten mit der Zahl Lichter, ab der sie brennen. Steht an ihrem Haus nichts, geht es nach und nach vom Tor nach hinten
func _sammle() -> void:
	for m: MeshInstance3D in find_children("lampen*", "MeshInstance3D", true, false):
		var ab := -1; var q: Node = m
		while q != self and q != null:
			if q.has_meta("ab"): ab = q.get_meta("ab"); break
			q = q.get_parent()
		if ab < 0: ab = clampi(int(1.0 + m.global_position.distance_to(Vector3(0, 3, 66)) / 13.0), 1, 12)
		_lampen.append([m, ab, 0.0, fposmod(m.global_position.x * 0.37 + m.global_position.z * 0.21, 1.0)]); m.set_instance_shader_parameter("an", 0.0)
	for o: OmniLight3D in get_tree().get_nodes_in_group("schein"): _schein.append([o, int(o.get_meta("ab")), o.light_energy, 0.0]); o.light_energy = 0.0; o.visible = false
## n Lichter gefunden: so sieht der Zirkus dann aus
func stand(n: int, sek: float) -> void:
	_stufe = n; _ziel = wachheit(n); _zu = true; _lt = 0.0; look.misch("zirkus_dunkel", "zirkus", _ziel, sek); Sfx.wach(lied, clampf((n - 2) / 8.0, 0.0, 1.0))
	if sek <= 0.0: wach = _ziel; RenderingServer.global_shader_parameter_set("wach", wach); for i in 60: _glimm(0.1)
	karussell.laeuft = n >= 3; rad.laeuft = n >= 6; schaukel.laeuft = n >= 6
func _glimm(dt: float) -> void:
	_lt += dt; wach = move_toward(wach, _ziel, dt * 0.12); RenderingServer.global_shader_parameter_set("wach", wach); var fertig_ := is_equal_approx(wach, _ziel)
	for q: Array in _lampen:
		var z := 1.0 if _stufe >= q[1] else 0.0; if q[2] == z: continue
		if _lt < q[3] * 1.4: fertig_ = false; continue
		q[2] = move_toward(q[2], z, dt * 1.6); var k: float = q[2]; if k > 0.0 and k < 1.0: k *= 0.35 if fmod(_lt * 13.0 + q[3] * 9.0, 2.0) < 0.7 else 1.0; fertig_ = false      # flackert beim Angehen
		(q[0] as MeshInstance3D).set_instance_shader_parameter("an", k)
	for q: Array in _schein:
		var z := 1.0 if _stufe >= q[1] else 0.0; if q[3] == z: continue
		q[3] = move_toward(q[3], z, dt * 0.9); (q[0] as OmniLight3D).light_energy = q[2] * q[3]; (q[0] as OmniLight3D).visible = q[3] > 0.0; fertig_ = false
	if fertig_: _zu = false
func licht_gefunden(b: Licht, mesh: Node3D) -> void: super(b, mesh); stand(Game.light_count(welt), 0.0 if fast else 4.0)
func nach_licht(n: int) -> void:
	var s: StoryZirkus = story
	if n in [3, 6, 8] and not Game.flags.has("wach%d" % n):
		Game.flags["wach%d" % n] = true; Game.save_game(); await get_tree().create_timer(0.7).timeout; if Game.state != Game.State.PLAY: return
		await s.erwacht(get_node(STUFEN[n][0] as String) as Node3D, n, STUFEN[n][1])
	elif n >= NOETIG and bereit_fuer_show():
		await get_tree().create_timer(1.2).timeout; if Game.state == Game.State.PLAY: s.show()
	elif n == NOETIG: await get_tree().create_timer(0.9).timeout; Game.hint.emit("Zwölf Lichter! Das reicht für die Vorstellung.\nHol jetzt nur noch das Licht aus der Manege." if kasimir.freund else "Zwölf Lichter! Das reicht für die Vorstellung.\nJetzt muss nur noch Kasimir aus der Manege." if vorhang.offen else "Zwölf Lichter! Das reicht für die Vorstellung.\nJetzt musst du nur noch ins große Zelt."); await get_tree().create_timer(6.5).timeout; if Game.hud._note_raw.begins_with("Zwölf Lichter"): Game.hint.emit("")
func bereit_fuer_show() -> bool: return not Game.flags.has("show") and Game.has_light(welt, "zelt1") and Game.light_count(welt) >= NOETIG
func licht_zahl() -> String: var n := Game.light_count(welt); return "%d von %d für die Vorstellung" % [n, NOETIG] if n <= NOETIG else "%d von %d" % [n, Lichter.zahl(welt)]

# ---------------------------------------------------------------- Attraktionen
func zeitlauf(gruppe: String, zeit: float) -> void:
	Game.hud.uhr(zeit); var n := get_tree().get_nodes_in_group("z_" + gruppe); for i in n.size(): (n[i] as Zeitkeks).an(zeit, 0.15 + i * 0.12)
func zaehl(gruppe: String) -> void:
	if gruppe == "pferde": karussell.pferd()
	super(gruppe)
func _merk(t: String, sek := 4.0) -> void:
	if t == "": return
	Game.hint.emit(t); await get_tree().create_timer(sek).timeout; if Game.hud._note_raw == t: Game.hint.emit("")
func lukas_ergebnis(k: float) -> void:
	var b := $Bruno as Volk; if k >= 1.0: b.sag("Die Glocke! Du hast ja richtig Kraft!"); b.jubel(); return
	b.sag("Fast! Da fehlt nur noch ein kleines Stück." if k > 0.75 else "Das war noch nichts.\nSpring mal da oben vom Podest runter und stampf dann.")
func orgel_text(t: String) -> void:
	if t == "": Game.hint.emit("")
	else: _merk(t, 5.0)
func tuer_text() -> void: _merk("Das war die falsche Tür.\nLies dir die drei Schilder noch mal durch.")
func kegel_text(rest: int) -> void: _merk("Noch %s. Du hast noch einen Wurf." % ("ein Kegel" if rest == 1 else "%d Kegel" % rest) if rest > 0 else "Schade! Ich stelle die Kegel wieder auf,\ndann kannst du es noch mal versuchen.")
func farben_text(n: int) -> void: _merk("Schade! Du musst auf der Farbe stehen, die der Würfel zeigt.\nHau auf die Trommel, dann geht es von vorne los." if n < 3 else "So weit warst du schon! Probier es gleich noch mal.\nAb der vierten Runde dreht sich die Scheibe.", 5.0)
func feuer_text(n: int, soll: int) -> void: _merk("Die Zeit ist um. Du hast %d von %d Reifen geschafft.\nSchlag wieder auf den Gong, dann kannst du es noch mal versuchen." % [n, soll], 5.0)
func _vorhang() -> void:
	if Game.light_count(welt) >= VORHANG: vorhang.auf(); quaste.zu = true; return
	vorhang.wackel(); Sfx.play("daneben", -8); var f := VORHANG - Game.light_count(welt); _merk("Der Vorhang klemmt, und drinnen ist es stockdunkel.\nFinde erst noch %s." % ("ein Licht" if f == 1 else "%d Lichter" % f), 5.0); await get_tree().create_timer(1.6).timeout; quaste.wieder()
func _geschafft() -> void:
	if fast: fertig("kasimir"); kasimir.zahm(); Sfx.music(lied)
	else: story.boss_down(kasimir)
func nass(_p: Vector3) -> String: return "splash"

# ---------------------------------------------------------------- Gespraeche
## Aufgabe erledigt; das Licht darf noch daliegen
func _hat(id: String) -> bool: return Game.erledigt(welt, id)
func rede(v: Volk) -> String:
	var n := Game.light_count(welt); var da := Game.flags.has("show")
	match v.rolle:
		"firlefanz":
			if da and not Game.flags.has("zirkus_fertig"): return "Vergiss die Karten nicht!\nDein Boot liegt noch am Strand."
			if da: return "Die Leute reden immer noch von gestern Abend!\nKomm wieder, wann du willst. Für dich ist der Eintritt frei."
			if not "hand" in Game.aufsaetze: return "Das Ding liegt da vorne auf dem Podest.\nNimm es ruhig, ich kann damit nichts anfangen."
			if bereit_fuer_show(): (story as StoryZirkus).show(); return ""
			if _hat("zelt1") and not Game.has_light(welt, "zelt1"): return "Kasimir ist wieder friedlich, toll gemacht!\nIn der Manege liegt noch ein Licht. Nimm es ruhig mit."
			if _hat("zelt1"): return "Kasimir übt schon für heute Abend!\nJetzt brauchen wir nur noch %s." % _fehlt(NOETIG - n)
			if n >= VORHANG: return "Am Zelt ist wieder Licht!\nZieh an der Quaste neben dem Vorhang, dann geht er auf.\nIch bleibe lieber hier draußen."
			if n == 0: return "Schau dich ruhig überall um.\nBei den Buden und am Kartenberg habe ich neulich\netwas leuchten sehen."
			return "Es wird schon heller hier, siehst du das?\nBring mir noch %s, dann geht am Zelt das Licht an." % _fehlt(VORHANG - n)
		"bruno": return "Hau den Lukas! Stampf auf die Platte,\ndann saust die Scheibe nach oben.\nJe höher du abspringst, desto besser." if not _hat("platz1") else "Ich habe drei Tage geübt, bis ich die Glocke getroffen habe.\nUnd du schaffst das einfach so!"
		"tilli":
			if not _hat("platz3"): return "Magst du Enten angeln?\nWenn du mit der Hand alle fünf rausholst, bekommst du einen Preis.\nZwei davon tauchen gern mal unter."
			if not _hat("platz2"): return "Drüben an der Bude stehen Dosen.\nDie schießt man am besten mit Kaugummi ab,\ndann klebt wenigstens nichts am Boden."
			return "Du hast mir beide Preise abgenommen!\nMorgen denke ich mir was Schwereres aus."
		"mimi":
			if not _hat("trapez3"): return "Hallo! Traust du dich aufs Seil?\nDie Sandsäcke schwingen quer rüber.\nWarte kurz, bis einer vorbei ist, und geh dann los."
			if not _hat("trapez1"): return "Das mit dem Seil war gut!\nVersuch es doch mal an den Ringen da drüben.\nDamit kommst du über die ganze Schlucht."
			return "Du kletterst ja besser als ich!\nHast du das irgendwo gelernt?"
		"laden":
			if Kleider.von(welt).all(func(k: String) -> bool: return k in Game.kleider): return "Du hast mir alles abgekauft!\nJetzt muss ich erst mal wieder nähen."
			return "Hallo, mein Lieber! Ich nähe hier die Kostüme.\nStell dich auf die Matte, dann suchen wir dir was aus."
		"pferdejunge":
			var k := offen("pferde"); if not _hat("platz6") and k < 4: return "Danke, das ging ja schnell!\nJetzt %s." % ("fehlt nur noch ein Pferd" if k == 1 else "fehlen noch %s Pferde" % wort(k))
			return "Mir sind vier Pferde vom Karussell weggelaufen!\nWenn du eins siehst, tipp es an,\ndann läuft es von allein zurück." if not _hat("platz6") else "Alle sechs Pferde sind wieder da. Danke!\nJetzt binde ich sie besser fest."
		"kasimir": return "Na, bist du gekommen, um mir zuzugucken?\nIch jongliere jetzt mit vier Bällen!"
	return v.text
func _fehlt(k: int) -> String: return "ein Licht" if k <= 1 else "%d Lichter" % k
