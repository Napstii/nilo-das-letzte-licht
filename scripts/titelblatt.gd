class_name Titelblatt
extends Control
## Was auf dem Titelbild aufgeht: die drei Spielstaende oder die Einstellungen
var hud: Hud
var art := ""                   ## staende | einstellungen
var knoepfe: Array[Button] = [] ## die drei Zettel
var _kopf: Label
var _reihe: HBoxContainer
var _einst: Einstellungen
var _zurueck: Button
var _t := 0.0

func bauen(h: Hud) -> void:
	hud = h; set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; visible = false
	var bg := ColorRect.new(); bg.color = Color(0.04, 0.05, 0.08, 0.72); bg.set_anchors_preset(PRESET_FULL_RECT); bg.mouse_filter = MOUSE_FILTER_IGNORE; add_child(bg)
	var m := CenterContainer.new(); m.set_anchors_preset(PRESET_FULL_RECT); m.mouse_filter = MOUSE_FILTER_IGNORE; add_child(m); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 16); m.add_child(v)
	_kopf = hud._label("", hud.f_big, 66, Hud.PAPER); _kopf.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(_kopf)
	_reihe = HBoxContainer.new(); _reihe.add_theme_constant_override("separation", 40); v.add_child(_reihe)
	_einst = Einstellungen.new(); _einst.bauen(hud); v.add_child(_einst)
	_zurueck = hud._btn("Zurück", func(_b: Button) -> void: schliesse()); _zurueck.size_flags_horizontal = SIZE_SHRINK_CENTER; _zurueck.custom_minimum_size.x = 260; v.add_child(_zurueck)
func oeffne(a: String) -> void:
	art = a; for c in get_parent().get_children(): if c != self: (c as Control).visible = false
	_kopf.text = "SPIELSTÄNDE" if a == "staende" else "EINSTELLUNGEN"; _reihe.visible = a == "staende"; _einst.visible = a != "staende"; _einst.texte(); if a == "staende": _fuelle()
	visible = true; if Game.device != "touch": fokus()
func schliesse() -> void:
	if not visible: return
	visible = false; for c in get_parent().get_children(): if c != self: (c as Control).visible = true
	Sfx.play("ui", -8, 0.0, 0.85); hud.titel_knoepfe(); if Game.device != "touch": hud._grab()
func texte() -> void: _einst.texte()
func fokus() -> void:
	if art == "staende": knoepfe[maxi(Game.neuester() - 1, 0)].grab_focus()
	else: (_einst.get_child(0) as Button).grab_focus()

# ---------------------------------------------------------------- Spielstaende
func _fuelle() -> void:
	knoepfe.clear(); for c in _reihe.get_children(): _reihe.remove_child(c); c.queue_free()
	for i in range(1, Game.STAENDE + 1): _zettel(i, Game.stand_info(i))
	_t = 0.0
func _zettel(i: int, s: Dictionary) -> void:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); _reihe.add_child(v)
	var b := hud._btn("", func(_b: Button) -> void: _nimm(i)); b.custom_minimum_size = Vector2(380, 398); b.name = "stand%d" % i; v.add_child(b); knoepfe.append(b)
	var q := VBoxContainer.new(); q.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 14); q.mouse_filter = MOUSE_FILTER_IGNORE; q.add_theme_constant_override("separation", 1); b.add_child(q)
	var bild := TextureRect.new(); bild.custom_minimum_size = Vector2(352, 196); bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bild.clip_contents = true; bild.mouse_filter = MOUSE_FILTER_IGNORE; q.add_child(bild)
	if s.is_empty(): bild.draw.connect(_leer.bind(bild))
	else: var a := AtlasTexture.new(); a.atlas = load(Game.WELTEN[s.welt].karte); var g := a.atlas.get_size(); a.region = Rect2(g * Vector2(0.14, 0.16), g * Vector2(0.72, 0.68)); bild.texture = a      # ohne die Papierraender
	var k := hud._label("Spielstand %d" % i, hud.f_big, 38, Hud.INK); q.add_child(k)
	for z: String in (["Noch leer", "Neues Spiel anfangen"] if s.is_empty() else [Game.WELTEN[s.welt].name, ("1 Licht" if s.lichter == 1 else "%d Lichter" % s.lichter) + ", " + dauer(s.zeit) + " gespielt", "Zuletzt " + wann(s.wann)]): q.add_child(hud._label(z, hud.f_hand, 28, Color(0.62, 0.20, 0.10) if q.get_child_count() == 2 else Hud.INK))
	var l := hud._btn("Löschen", func(w: Button) -> void: hud._nochmal(w, "Wirklich löschen?", _loesche.bind(i))); l.name = "weg"; l.custom_minimum_size = Vector2(380, 50); l.add_theme_font_size_override("font_size", 28); v.add_child(l)
	if s.is_empty(): l.modulate.a = 0.0; l.disabled = true; l.focus_mode = FOCUS_NONE; l.mouse_filter = MOUSE_FILTER_IGNORE; l.remove_meta("menu")
## Leerer Rahmen, von Hand gestrichelt
func _leer(b: Control) -> void:
	var g := Rect2(Vector2(5, 5), b.size - Vector2(10, 10)); var e := [g.position, Vector2(g.end.x, g.position.y), g.end, Vector2(g.position.x, g.end.y)]
	for k in 4: b.draw_dashed_line(e[k], e[(k + 1) % 4], Color(0.62, 0.55, 0.43, 0.8), 4.0, 16.0, true, true)
	var c := b.size / 2; b.draw_line(c - Vector2(26, 0), c + Vector2(26, 0), Color(0.62, 0.55, 0.43), 7.0, true); b.draw_line(c - Vector2(0, 26), c + Vector2(0, 26), Color(0.62, 0.55, 0.43), 7.0, true)
static func dauer(sek: float) -> String: var m := int(sek / 60.0); return "%d Min." % m if m < 60 else "%d Std. %d Min." % [m / 60, m % 60]
static func wann(unix: int) -> String:
	var b: int = Time.get_time_zone_from_system().bias * 60; var t := unix + b; var tage := floori((Time.get_unix_time_from_system() + b) / 86400.0) - floori(t / 86400.0); var d := Time.get_datetime_dict_from_unix_time(t)
	if tage == 0: return "heute, %d:%02d Uhr" % [d.hour, d.minute]
	return "gestern, %d:%02d Uhr" % [d.hour, d.minute] if tage == 1 else "am %d.%d.%d" % [d.day, d.month, d.year]
func _nimm(i: int) -> void:
	if _t < 0.25: return                        # der Klick, der das Blatt geoeffnet hat, waehlt noch nichts aus
	hud.starte(i)
func _loesche(i: int) -> void:
	Game.loesche_stand(i); Sfx.play("tick", -2, 0.0, 0.7); _fuelle.call_deferred(); if Game.device != "touch": (func() -> void: knoepfe[i - 1].grab_focus()).call_deferred()
func _process(dt: float) -> void: _t += dt
func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or hud.testmenue.visible: return
	if e.is_action_pressed("pause") or e.is_action_pressed("ui_cancel"): get_viewport().set_input_as_handled(); schliesse()
