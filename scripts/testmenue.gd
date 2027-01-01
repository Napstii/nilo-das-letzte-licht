class_name Testmenue
extends Control
## Verstecktes Menue zum Ausprobieren: springt an jede Stelle der Geschichte und stellt Lichter, Merker und Aufsaetze passend ein.
## Oeffnen: siebenmal schnell auf die Versionsnummer tippen (Titelbild oder Pause), F9 oder am Controller L1, R1 und linker Stick zusammen.
## Gespielt wird dabei auf einem eigenen Teststand, der richtige Spielstand bleibt unberuehrt.

## t: Text; bis: so weit ist die Geschichte (siehe _bis); ohne: Merker, die noch fehlen; dazu: Merker extra; licht: Lichter in dieser Welt; mit: Bosslichter, die dabei sind; auf: Aufsaetze; lampe: hier geht es los
const ETAPPEN := {
	"insel": [
		{"t": "Ganz von vorn, mit Vorspann", "bis": 0, "wie": "neu"},
		{"t": "Übungsgelände, ohne Vorspann", "bis": 0},
		{"t": "Am Leuchtturm, kurz vor Bommel", "bis": 0, "dazu": ["feder", "bruecke"], "lampe": "Laterne6"},
		{"t": "Zuhause, vor dem Süßen Paradies", "bis": 1},
		{"t": "Szene: Heimkehr aus dem Süßen Paradies", "bis": 2, "ohne": ["zehn", "hilferuf", "gezeigt"], "wie": "heim", "von": "suess"},
		{"t": "Szene: Heimkehr aus dem Zirkus", "bis": 3, "ohne": ["zirkus_fertig", "gezeigt_zirkus"], "wie": "heim", "von": "zirkus"},
		{"t": "Zuhause, mit Ballons vor der Wolke", "bis": 4},
		{"t": "Szene: Heimkehr von der Bin-Bin-Insel, zwei Besucher", "bis": 5, "ohne": ["bin_fertig", "besucher", "gezeigt_cyber"], "wie": "heim", "von": "cyber"},
		{"t": "Zuhause, freie Wahl zwischen den zwei neuen Welten", "bis": 5},
		{"t": "Szene: Heimkehr aus dem Schlummerland", "bis": 6, "ohne": ["gezeigt_traum"], "wie": "heim", "von": "traum"},
		{"t": "Szene: Heimkehr mit allem Licht, die Rakete", "bis": 7, "ohne": ["rakete", "gezeigt_aqua"], "wie": "heim", "von": "aqua"},
		{"t": "Zuhause, Geschichte durchgespielt", "bis": 7}],
	"suess": [
		{"t": "Ankunft mit Szene", "bis": 1, "licht": 0, "wie": "reise"},
		{"t": "Mit N0L1 und Kugelspucker im Dorf", "bis": 1, "dazu": ["suess_da"], "auf": ["kugeln"], "licht": 3, "lampe": "LaterneDorf"},
		{"t": "Kurz vor dem Beißer", "bis": 1, "dazu": ["suess_da"], "auf": ["kugeln"], "licht": 8, "lampe": "LaterneTorte3"},
		{"t": "Zehn Lichter, vor der Heimfahrt", "bis": 1, "dazu": ["suess_da"], "auf": ["kugeln"], "licht": 10, "lampe": "LaterneStrand"},
		{"t": "Später, Geschichte durchgespielt", "bis": 7, "licht": 10, "lampe": "LaterneDorf"}],
	"zirkus": [
		{"t": "Ankunft mit Szene", "bis": 2, "licht": 0, "wie": "reise"},
		{"t": "Mit Klatschhand auf dem Festplatz", "bis": 2, "dazu": ["zirkus_da"], "auf": ["hand"], "licht": 3, "lampe": "LaternePlatz"},
		{"t": "Acht Lichter, kurz vor Kasimir", "bis": 2, "dazu": ["zirkus_da"], "auf": ["hand"], "licht": 8, "lampe": "LaterneZelt"},
		{"t": "Zwölf Lichter, vor der Vorstellung", "bis": 2, "dazu": ["zirkus_da"], "auf": ["hand"], "licht": 12, "mit": ["zelt1"], "lampe": "LaternePlatz"},
		{"t": "Nach der Vorstellung, vor der Heimfahrt", "bis": 2, "dazu": ["zirkus_da", "show"], "auf": ["hand"], "licht": 12, "mit": ["zelt1"], "lampe": "LaterneStrand"},
		{"t": "Später, Geschichte durchgespielt", "bis": 7, "licht": 12, "mit": ["zelt1"], "lampe": "LaternePlatz"}],
	"cyber": [
		{"t": "Ankunft mit Szene", "bis": 4, "licht": 0, "wie": "reise"},
		{"t": "In der Datenbank, vor dem Zeitlupen-Knopf", "bis": 4, "dazu": ["cyber_da"], "licht": 0, "lampe": "LaterneArchiv"},
		{"t": "Mit Zeitlupen-Knopf in Electri*CITY", "bis": 4, "dazu": ["cyber_da"], "auf": ["zeit"], "licht": 5, "lampe": "LaterneCitySued"},
		{"t": "Zehn Lichter, vor der Firewall", "bis": 4, "dazu": ["cyber_da"], "auf": ["zeit"], "licht": 10, "lampe": "LaterneCityNord"},
		{"t": "Kurz vor Kopirr", "bis": 4, "dazu": ["cyber_da", "firewall"], "auf": ["zeit"], "licht": 10, "lampe": "LaterneTurmdach"},
		{"t": "Sechzehn Lichter, vor der Eröffnung", "bis": 4, "dazu": ["cyber_da", "firewall"], "auf": ["zeit"], "licht": 16, "mit": ["turm1"], "lampe": "LaterneSpielhalle"},
		{"t": "Später, Geschichte durchgespielt", "bis": 7, "licht": 16, "mit": ["turm1"], "lampe": "LaterneCitySued"}],
	"traum": [
		{"t": "Ankunft mit Szene", "bis": 5, "licht": 0, "wie": "reise"},
		{"t": "Auf dem Marktplatz, vor dem Nachtschirm", "bis": 5, "dazu": ["traum_da"], "licht": 0, "lampe": "LaterneAnkunft"},
		{"t": "Mit Nachtschirm, fünf Lichter", "bis": 5, "dazu": ["traum_da"], "auf": ["schirm"], "licht": 5, "lampe": "LaterneAnkunft"},
		{"t": "Vierzehn Lichter, vor der Himmelstreppe", "bis": 5, "dazu": ["traum_da"], "auf": ["schirm"], "licht": 14, "lampe": "LaterneTreppenhaus"},
		{"t": "Kurz vor Königin Daunela", "bis": 5, "dazu": ["traum_da", "bettor"], "auf": ["schirm"], "licht": 14, "lampe": "LaterneHimmelbett"},
		{"t": "Neunzehn Lichter, kurz vor der guten Nacht", "bis": 5, "dazu": ["traum_da", "bettor"], "auf": ["schirm"], "licht": 19, "mit": ["bett1"], "lampe": "LaterneAnkunft"},
		{"t": "Später, Geschichte durchgespielt", "bis": 7, "licht": 20, "mit": ["bett1"], "lampe": "LaterneAnkunft"}],
	"aqua": [
		{"t": "Ankunft mit Szene", "bis": 5, "licht": 0, "wie": "reise"},
		{"t": "Im Kiesgarten, vor der Blubberhupe", "bis": 5, "dazu": ["aqua_da"], "licht": 0, "lampe": "LaterneKiesgarten"},
		{"t": "Mit Blubberhupe, fünf Lichter", "bis": 5, "dazu": ["aqua_da"], "auf": ["hupe"], "licht": 5, "lampe": "LaterneKiesgarten"},
		{"t": "Vierzehn Lichter, vor dem großen Rad", "bis": 5, "dazu": ["aqua_da"], "auf": ["hupe"], "licht": 14, "lampe": "LaterneFiltertor"},
		{"t": "Kurz vor Oktavia", "bis": 5, "dazu": ["aqua_da", "rad"], "auf": ["hupe"], "licht": 15, "mit": ["filter1"], "lampe": "LaterneOrgelsaal"},
		{"t": "Neunzehn Lichter, bevor die Pumpen laufen", "bis": 5, "dazu": ["aqua_da", "rad"], "auf": ["hupe"], "licht": 19, "mit": ["filter1", "orgel1"], "lampe": "LaterneAnkunft"},
		{"t": "Später, Geschichte durchgespielt", "bis": 7, "licht": 20, "mit": ["filter1", "orgel1"], "lampe": "LaterneKiesgarten"}],
}
const BOSS := {"suess": ["torte2"], "zirkus": ["zelt1", "zelt3"], "cyber": ["turm1", "turm2"], "traum": ["bett1", "bett2", "rodel1", "rodel2"], "aqua": ["filter1", "filter2", "filter3", "filter4", "filter5", "orgel1", "orgel2"]}      ## zaehlen erst mit, wenn es ausdruecklich dazugehoert oder alle anderen schon da sind
var hud: Hud
var _welt := "cyber"
var _nr := 0
var _n := 0
var _reiter: Array[Button] = []
var _liste: VBoxContainer
var _los: Button
var _licht: Label
var _wahl: Array[Button] = []
var _lichtzeile: HBoxContainer
var _schalter: Array = []              ## [Button, Text, Callable: an?]
var _stand: Label
var _letzter: Button
var _eigener: Button
var _lade: ColorRect
var _tipps := 0
var _zeit := 0
var _pausiert := false                 ## Pause kam vom Testmenue, nicht vom Spieler
var _springt := false

# ---------------------------------------------------------------- Spielstand zusammensetzen
## So viele Lichter einer Welt in der Reihenfolge der Liste, Bosslichter zuletzt
static func lichter(w: String, n: int, mit: Array = []) -> Array:
	var r: Array = mit.duplicate(); var spaet: Array = BOSS.get(w, [])
	for i: Dictionary in Lichter.alle(w): if not i.id in r and not i.id in spaet: r.append(i.id)
	for i: String in spaet: if not i in r: r.append(i)
	return r.slice(0, n)
static func _hat(a: String) -> void: Game.n0l1 = true; if not a in Game.aufsaetze: Game.aufsaetze.append(a); Game.aufsatz = a
## Alles, was bis dahin passiert ist: 1 Leuchtturm brennt, 2 Suesses Paradies, 3 Zirkus, 4 Fernrohr gefunden, 5 Bin-Bin-Insel und die zwei Besucher, 6 Schlummerland, 7 Aquarialand und Rakete
static func _bis(k: int) -> void:
	if k >= 1: Game.intro_done = true; Game.flags.merge({"feder": true, "bruecke": true}); Game.items.fill(true); Game.last_lamp["insel"] = "Laterne6"; Game.lamps["insel"] = ["Laterne1", "Laterne2", "Laterne3", "Laterne4", "Laterne5", "Laterne6"]
	if k >= 2: _hat("kugeln"); Game.lights["suess"] = lichter("suess", 10); Game.flags.merge({"suess_da": true, "zehn": true, "hilferuf": true, "gezeigt": 10})
	if k >= 3: _hat("hand"); Game.lights["zirkus"] = lichter("zirkus", 12, ["zelt1"]); Game.flags.merge({"zirkus_da": true, "show": true, "zirkus_fertig": true, "gezeigt_zirkus": 12})
	if k >= 4: Game.flags["fernrohr"] = true
	if k >= 5: _hat("zeit"); Game.lights["cyber"] = lichter("cyber", 16, ["turm1"]); Game.flags.merge({"cyber_da": true, "bin5": true, "bin10": true, "firewall": true, "bin_fest": true, "bin_fertig": true, "besucher": true, "gezeigt_cyber": 16})
	if k >= 6: _hat("schirm"); Game.lights["traum"] = lichter("traum", 20, ["bett1"]); Game.flags.merge({"traum_da": true, "traum6": true, "traum12": true, "bettor": true, "traum_fest": true, "gezeigt_traum": 20})
	if k >= 7: _hat("hupe"); Game.lights["aqua"] = lichter("aqua", 20, ["filter1", "orgel1"]); Game.flags.merge({"aqua_da": true, "aqua6": true, "aqua12": true, "rad": true, "aqua_fest": true, "gezeigt_aqua": 20, "rakete": true})
## Stellt Game auf eine Etappe ein und sagt, wie die Welt beginnen soll. n: Lichter in dieser Welt, -1 = wie vorgesehen
static func stelle(w: String, nr: int, n := -1) -> String:
	var e: Dictionary = ETAPPEN[w][nr]; var alle := Game.alle_aufsaetze; Game.reset_run(); Game.world = w; Game.buttons = 150; _bis(e.bis)
	for f: String in e.get("dazu", []): Game.flags[f] = true
	for f: String in e.get("ohne", []): Game.flags.erase(f)
	for a: String in e.get("auf", []): _hat(a)
	if Lichter.zahl(w) > 0: Game.lights[w] = lichter(w, n if n >= 0 else int(e.licht), e.get("mit", []))
	if w == "cyber": var k := Game.light_count(w); if k >= 5: Game.flags["bin5"] = true
	if w == "cyber" and Game.light_count(w) >= 10: Game.flags["bin10"] = true
	for q: Array in [["traum", 6, "traum6"], ["traum", 12, "traum12"], ["aqua", 6, "aqua6"], ["aqua", 12, "aqua12"]]: if w == q[0] and Game.light_count(w) >= q[1]: Game.flags[q[2]] = true
	if e.bis >= 5: for q: Array in [["suess", "gezeigt"], ["zirkus", "gezeigt_zirkus"], ["cyber", "gezeigt_cyber"], ["traum", "gezeigt_traum"], ["aqua", "gezeigt_aqua"]]: if Game.flags.has(q[1]): Game.flags[q[1]] = Game.light_count(q[0])
	if alle: for a: String in Aufsaetze.LISTE: _hat(a)
	if e.bis >= 2: Game.flags["rot_erklaert"] = true
	if Game.alle_roten: for q: String in RoteOrte.ORTE: Game.rote[q] = range(RoteOrte.SOLL)
	if e.get("lampe", "") != "": Game.last_lamp[w] = e.lampe
	Game.kam_von = e.get("von", ""); return e.get("wie", "weiter")

# ---------------------------------------------------------------- Aufbau
func bauen(h: Hud) -> void:
	hud = h; set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; visible = false; process_mode = PROCESS_MODE_ALWAYS
	var bg := ColorRect.new(); bg.color = Color(0.04, 0.05, 0.08, 0.97); bg.set_anchors_preset(PRESET_FULL_RECT); bg.mouse_filter = MOUSE_FILTER_IGNORE; add_child(bg)
	var m := MarginContainer.new(); m.set_anchors_preset(PRESET_FULL_RECT); for s: String in ["left", "right"]: m.add_theme_constant_override("margin_" + s, 56)
	m.add_theme_constant_override("margin_top", 20); m.add_theme_constant_override("margin_bottom", 20); m.mouse_filter = MOUSE_FILTER_IGNORE; add_child(m); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); m.add_child(v)
	var kopf := HBoxContainer.new(); kopf.add_theme_constant_override("separation", 18); v.add_child(kopf); var t := hud._label("Testmenü", hud.f_big, 46, Hud.PAPER); kopf.add_child(t)
	_stand = hud._label("", hud.f_hand, 25, Color(1.0, 0.82, 0.5)); _stand.size_flags_horizontal = SIZE_EXPAND_FILL; _stand.size_flags_vertical = SIZE_SHRINK_CENTER; _stand.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; kopf.add_child(_stand); kopf.add_child(_knopf("Schließen", 170, schliesse))
	var r := HBoxContainer.new(); r.add_theme_constant_override("separation", 10); v.add_child(r)
	for w: String in ["insel", "suess", "zirkus", "cyber", "traum", "aqua"]: var b := _knopf(Game.WELTEN[w].name, 0, _zeig_welt.bind(w)); b.size_flags_horizontal = SIZE_EXPAND_FILL; b.set_meta("welt", w); r.add_child(b); _reiter.append(b)
	var mitte := HBoxContainer.new(); mitte.add_theme_constant_override("separation", 28); mitte.size_flags_vertical = SIZE_EXPAND_FILL; v.add_child(mitte)
	var sc := ScrollContainer.new(); sc.size_flags_horizontal = SIZE_EXPAND_FILL; sc.size_flags_stretch_ratio = 1.5; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.follow_focus = true; mitte.add_child(sc)
	_liste = VBoxContainer.new(); _liste.size_flags_horizontal = SIZE_EXPAND_FILL; _liste.add_theme_constant_override("separation", 7); sc.add_child(_liste)
	var re := VBoxContainer.new(); re.size_flags_horizontal = SIZE_EXPAND_FILL; re.add_theme_constant_override("separation", 8); mitte.add_child(re)
	_lichtzeile = HBoxContainer.new(); _lichtzeile.add_theme_constant_override("separation", 10); re.add_child(_lichtzeile); _lichtzeile.add_child(_knopf("−", 70, _lichter_um.bind(-1))); _licht = hud._label("", hud.f_hand, 29, Hud.PAPER); _licht.size_flags_horizontal = SIZE_EXPAND_FILL; _licht.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _licht.size_flags_vertical = SIZE_SHRINK_CENTER; _lichtzeile.add_child(_licht); _lichtzeile.add_child(_knopf("+", 70, _lichter_um.bind(1)))
	_schalt(re, "Alle Laternen an", func() -> bool: return Game.alle_lampen, func() -> void: Game.alle_lampen = not Game.alle_lampen)
	_schalt(re, "Alle Aufsätze", func() -> bool: return Game.alle_aufsaetze, func() -> void: Game.alle_aufsaetze = not Game.alle_aufsaetze)
	_schalt(re, "Alle roten Münzen", func() -> bool: return Game.alle_roten, func() -> void: Game.alle_roten = not Game.alle_roten)
	_schalt(re, "Unverwundbar", func() -> bool: return Game.unverwundbar, func() -> void: Game.unverwundbar = not Game.unverwundbar)
	_los = _knopf("Los!", 0, _springe); _los.custom_minimum_size.y = 62; re.add_child(_los); var ab := Control.new(); ab.size_flags_vertical = SIZE_EXPAND_FILL; re.add_child(ab)
	_letzter = _knopf("Letzten Teststand weiterspielen", 0, _weiter); re.add_child(_letzter); _eigener = _knopf("Zurück zum eigenen Spielstand", 0, _heim); re.add_child(_eigener)
	_lade = ColorRect.new(); _lade.color = Color(0.012, 0.014, 0.022); _lade.set_anchors_preset(PRESET_FULL_RECT); _lade.visible = false; add_child(_lade); var l := hud._label("Einen Moment …", hud.f_hand, 40, Hud.PAPER); l.set_anchors_preset(PRESET_FULL_RECT); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; _lade.add_child(l)
func _knopf(t: String, breit: float, cb: Callable) -> Button:
	var b := hud._btn(t, func(_b: Button) -> void: cb.call()); b.custom_minimum_size = Vector2(breit, 50); b.add_theme_font_size_override("font_size", 28); return b
func _schalt(wo: Control, t: String, an: Callable, um: Callable) -> void:
	var b := _knopf(t, 0, func() -> void:
		um.call(); _zeig())
	wo.add_child(b); _schalter.append([b, t, an])
static func _faerbe(b: Button, an: bool) -> void:
	var s := (b.get_theme_stylebox("normal") as StyleBoxFlat); s.bg_color = Color(1.0, 0.72, 0.36) if an else Hud.PAPER
func _zeig_welt(w: String) -> void:
	_welt = w; _nr = 0; _wahl.clear(); for c in _liste.get_children(): _liste.remove_child(c); c.queue_free()
	for i in (ETAPPEN[w] as Array).size(): var b := _knopf(ETAPPEN[w][i].t, 0, _waehle.bind(i)); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.text = "  " + b.text; _liste.add_child(b); _wahl.append(b)
	_waehle(0)
func _waehle(i: int) -> void: _nr = i; _n = ETAPPEN[_welt][i].get("licht", 0); _zeig()
func _lichter_um(d: int) -> void: _n = clampi(_n + d, (ETAPPEN[_welt][_nr].get("mit", []) as Array).size(), Lichter.zahl(_welt)); _zeig()
func _zeig() -> void:
	for b in _reiter: _faerbe(b, b.get_meta("welt") == _welt)
	for i in _wahl.size(): _faerbe(_wahl[i], i == _nr)
	for q: Array in _schalter: var an: bool = q[2].call(); q[0].text = q[1] + (": ja" if an else ": nein"); _faerbe(q[0], an)
	_lichtzeile.modulate.a = 1.0 if Lichter.zahl(_welt) > 0 else 0.0; _licht.text = "%d von %d Lichtern" % [_n, Lichter.zahl(_welt)]
	_letzter.visible = FileAccess.file_exists(Game.teststand); _eigener.visible = Game.test; _stand.text = "Du spielst gerade auf dem Teststand. Dein eigener Spielstand bleibt, wie er ist." if Game.test else "Hier spielst du auf einem Teststand. Dein eigener Spielstand bleibt, wie er ist."

# ---------------------------------------------------------------- Auf und zu
func darf() -> bool:
	if hud.karte.visible or hud.laden.visible or hud._fahrt.visible or hud.blatt.visible: return false
	return Game.state in [Game.State.PLAY, Game.State.PAUSE] or (Game.state == Game.State.TITLE and hud._title.visible)
func oeffne() -> void:
	if visible or _springt or not darf(): return
	_pausiert = Game.state == Game.State.PLAY; if _pausiert: hud.toggle_pause()
	var w := Game.world if Game.state != Game.State.TITLE else _welt; visible = true; _zeig_welt(w); Sfx.play("karte", -5); hud.refresh_texts(); if Game.device != "touch": _wahl[0].grab_focus()
func schliesse() -> void:
	if not visible or _springt: return
	visible = false; Sfx.play("karte", -8, 0.0, 1.25)
	if Game.state == Game.State.PAUSE and _pausiert: hud.toggle_pause()
	elif Game.device != "touch": hud._grab()
## Versionsnummer: siebenmal in vier Sekunden
func tipp() -> void:
	var t := Time.get_ticks_msec(); if t - _zeit > 4000: _tipps = 0; _zeit = t
	_tipps += 1; if _tipps >= 7: _tipps = 0; oeffne()
func _input(e: InputEvent) -> void:
	var auf: bool = e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F9
	if e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_LEFT_STICK]: auf = [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_LEFT_STICK].all(func(q: JoyButton) -> bool: return q == e.button_index or Input.is_joy_button_pressed(e.device, q))
	if auf:
		get_viewport().set_input_as_handled()
		if visible: schliesse()
		else: oeffne()
		return
	if not visible: return
	if e.is_action_pressed("pause") or e.is_action_pressed("ui_cancel"): get_viewport().set_input_as_handled(); schliesse()
	elif (e.is_action_pressed("ui_down") or e.is_action_pressed("ui_up")) and get_viewport().gui_get_focus_owner() == null: _wahl[_nr].grab_focus(); get_viewport().set_input_as_handled()

# ---------------------------------------------------------------- Springen
## Ab hier zaehlt nur noch der Teststand. Was bis eben gespielt wurde, wird vorher im eigenen gesichert
static func umschalten() -> void:
	if Game.test: return
	if Game.state in [Game.State.PLAY, Game.State.PAUSE] and Game.intro_done: Game.save_game()
	Game.test = true; Game.save_path = Game.teststand
func _springe() -> void: umschalten(); var wie := stelle(_welt, _nr, _n if Lichter.zahl(_welt) > 0 else -1); _ab(wie, true)
func _weiter() -> void: umschalten(); Game.reset_run(); Game.load_game(); Game.kam_von = ""; _ab("weiter", false)
static func ende() -> void: Game.test = false; Game.unverwundbar = false; Game.alle_lampen = false; Game.alle_aufsaetze = false; Game.alle_roten = false; Game.save_path = Game.eigener
func _heim() -> void: ende(); Game.reset_run(); Game.load_game(); _ab("", false)
func _ab(wie: String, sichern: bool) -> void:
	if _springt: return
	_springt = true; _lade.visible = true; if sichern: Game.save_game()
	await get_tree().process_frame; await get_tree().process_frame; Game.sprung(Game.world if wie != "" else "insel", wie)
