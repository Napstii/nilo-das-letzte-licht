class_name Karte
extends Control
## Miras Karte: zeigt die Welt, wo Nilo steht, was noch fehlt, und bringt ihn zu Laternen oder in andere Welten.

signal zu
var hud: Hud
var modus := "welt"            ## welt oder reise
var _bild: TextureRect
var _marken: Control
var _kopf: Label
var _rest: Label
var _ziel_l: Label
var _birnen: Control
var _reiter: HBoxContainer
var _liste: VBoxContainer
var _scroll: ScrollContainer
var _fuss: PadText
var _tab := "lichter"
var _tabs: Array[Button] = []
var _t := 0.0
var _vorab := ""
var _hin := {}                 ## Welt -> 3x3-Abbildung x/z -> Bild (0..1)
var _frisch := ""              ## Tipp gerade gekauft: Marke blinkt
var _geht := false
var _ziel: Checkpoint          ## anvisierte Laterne: wird auf der Karte gezeigt
var _ziel_t := 0.0
var schrank: Schrank
var _sk: Button
var _ziel_ort := Ziele.WEIT   ## naechstes Ziel, als Faehnchen auf der Karte
var _licht := ""               ## anvisierter Tipp

func bauen(h: Hud) -> void:
	hud = h; set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; visible = false; process_mode = Node.PROCESS_MODE_ALWAYS
	var js: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/welt/karte.json")) if FileAccess.file_exists("res://assets/welt/karte.json") else {}; if js is Dictionary: _hin = js
	var pfad: String = Game.WELTEN[Game.world].karte; if ResourceLoader.exists(pfad): ResourceLoader.load_threaded_request(pfad); _vorab = pfad      # nebenher laden, damit die Karte sofort aufgeht
	var tisch := TextureRect.new(); tisch.texture = load("res://assets/textures/wood_a.png"); tisch.stretch_mode = TextureRect.STRETCH_TILE; tisch.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED; tisch.set_anchors_preset(PRESET_FULL_RECT); tisch.modulate = Color(0.34, 0.27, 0.25); tisch.mouse_filter = MOUSE_FILTER_IGNORE; add_child(tisch)
	_bild = TextureRect.new(); _bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _bild.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; _bild.set_anchors_preset(PRESET_FULL_RECT); _bild.offset_right = -500; _bild.offset_left = 20; _bild.offset_top = 12; _bild.offset_bottom = -12; _bild.mouse_filter = MOUSE_FILTER_IGNORE; add_child(_bild)
	_marken = Control.new(); _marken.set_anchors_preset(PRESET_FULL_RECT); _marken.mouse_filter = MOUSE_FILTER_IGNORE; _marken.draw.connect(_male); add_child(_marken)
	var z := PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = Hud.PAPER; sb.set_corner_radius_all(3); sb.content_margin_left = 24; sb.content_margin_right = 20; sb.content_margin_top = 14; sb.content_margin_bottom = 14; sb.shadow_color = Color(0, 0, 0, 0.4); sb.shadow_size = 12; sb.shadow_offset = Vector2(4, 6); z.add_theme_stylebox_override("panel", sb); z.set_anchors_preset(PRESET_RIGHT_WIDE); z.offset_left = -486; z.offset_right = -26; z.offset_top = 22; z.offset_bottom = -66; add_child(z)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); z.add_child(v)
	_kopf = hud._label("", hud.f_big, 46, Hud.INK); v.add_child(_kopf); _rest = hud._label("", hud.f_hand, 30, Color(0.62, 0.20, 0.10)); _rest.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _rest.custom_minimum_size.x = 390; v.add_child(_rest); _rest.draw.connect(_male_rote)
	_ziel_l = hud._label("", hud.f_hand, 27, Hud.INK); _ziel_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _ziel_l.custom_minimum_size.x = 390; v.add_child(_ziel_l); v.move_child(_ziel_l, 1)
	_birnen = Control.new(); _birnen.custom_minimum_size = Vector2(400, 62); _birnen.draw.connect(_male_birnen); _birnen.mouse_filter = MOUSE_FILTER_IGNORE; v.add_child(_birnen)
	_reiter = HBoxContainer.new(); _reiter.add_theme_constant_override("separation", 8); v.add_child(_reiter)
	for q: Array in [["lichter", "Lichter"], ["laternen", "Laternen"]]: var b := hud._btn(q[1], func(_b: Button) -> void: _tab = q[0]; _fuelle(true)); b.custom_minimum_size = Vector2(150, 42); b.add_theme_font_size_override("font_size", 28); b.focus_mode = FOCUS_NONE; b.set_meta("menu", false); b.remove_meta("menu"); b.set_meta("tab", q[0]); _reiter.add_child(b); _tabs.append(b)
	_scroll = ScrollContainer.new(); _scroll.size_flags_vertical = SIZE_EXPAND_FILL; _scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; _scroll.follow_focus = true; v.add_child(_scroll); _liste = VBoxContainer.new(); _liste.size_flags_horizontal = SIZE_EXPAND_FILL; _liste.add_theme_constant_override("separation", 5); _scroll.add_child(_liste)
	_fuss = PadText.new().setup(hud.f_hand, 28, Hud.PAPER, HORIZONTAL_ALIGNMENT_RIGHT); _fuss.set_anchors_preset(PRESET_BOTTOM_RIGHT); _fuss.offset_left = -520; _fuss.offset_right = -30; _fuss.offset_top = -52; _fuss.offset_bottom = -10; hud._outline(_fuss, 10); add_child(_fuss)
	var x := hud._btn("Zu", func(_b: Button) -> void: schliesse()); x.custom_minimum_size = Vector2(86, 46); x.focus_mode = FOCUS_NONE; x.remove_meta("menu"); x.position = Vector2(24, 18); x.name = "zu"; add_child(x)
	_sk = hud._btn("Kleiderschrank", func(_b: Button) -> void: schrank.oeffne()); _sk.custom_minimum_size = Vector2(264, 60); _sk.focus_mode = FOCUS_NONE; _sk.remove_meta("menu"); _sk.add_theme_font_size_override("font_size", 30); _sk.alignment = HORIZONTAL_ALIGNMENT_RIGHT; _sk.set_anchors_preset(PRESET_BOTTOM_LEFT); _sk.offset_left = 24; _sk.offset_right = 288; _sk.offset_top = -80; _sk.offset_bottom = -20; _sk.rotation = -0.012; add_child(_sk)
	for k in ["normal", "hover", "pressed", "focus"]: (_sk.get_theme_stylebox(k) as StyleBoxFlat).content_margin_right = 20
	_sk.draw.connect(func() -> void: huetlein(_sk, Vector2(38, 32), 1.5))
	schrank = Schrank.new(); add_child(schrank); schrank.bauen(self)
## Kleiner gezeichneter Hut: Laden auf der Karte, Kleiderschrank
static func huetlein(c: CanvasItem, q: Vector2, s := 1.0) -> void:
	c.draw_rect(Rect2(q + Vector2(-6.5, -9) * s, Vector2(13, 13) * s), Hud.INK); c.draw_line(q + Vector2(-11, 5) * s, q + Vector2(11, 5) * s, Hud.INK, 4.0 * s, true); c.draw_line(q + Vector2(-6.5, 1) * s, q + Vector2(6.5, 1) * s, Color(0.86, 0.42, 0.50), 3.0 * s)

func oeffne(m := "welt") -> void:
	if visible: return
	modus = m; _frisch = ""; _ziel = null; _licht = ""; _geht = false; hud.pad.release_all(); hud.note(""); get_tree().paused = true; Game.state = Game.State.PAUSE; Sfx.hover(false); Sfx.play("karte", -3); visible = true; modulate.a = 0.0; var tw := create_tween(); tw.tween_property(self, "modulate:a", 1.0, 0.18); tw.tween_callback(func() -> void: if visible: get_viewport().disable_3d = true)      # der Tisch deckt alles zu, die Welt dahinter muss niemand zeichnen
	var pfad: String = Game.WELTEN[Game.world].karte; _bild.texture = (ResourceLoader.load_threaded_get(pfad) if _vorab == pfad else load(pfad)) if ResourceLoader.exists(pfad) else null; _vorab = ""
	if Lichter.zahl(Game.world) == 0: _tab = "laternen"
	_fuelle(true)
func schliesse() -> void:
	if not visible or _geht: return
	visible = false; get_viewport().disable_3d = false; get_tree().paused = false; Game.state = Game.State.PLAY; Game.entprelle(); Sfx.play("karte", -8, 0.0, 1.25); zu.emit()
func _zeile(t: String, cb: Callable, an := true) -> Button:
	var b := hud._btn(t, cb); b.custom_minimum_size = Vector2(0, 50); b.add_theme_font_size_override("font_size", 26); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; var s := (b.get_theme_stylebox("normal") as StyleBoxFlat).duplicate() as StyleBoxFlat; s.bg_color = Color(0.86, 0.80, 0.67) if an else Color(0.93, 0.89, 0.79); s.shadow_size = 0; s.content_margin_left = 14; s.content_margin_right = 10; s.content_margin_top = 5; s.content_margin_bottom = 6; b.add_theme_stylebox_override("normal", s)
	for k in ["focus", "hover", "pressed"]: var h := s.duplicate() as StyleBoxFlat; h.bg_color = Color(1.0, 0.82, 0.5); b.add_theme_stylebox_override(k, h)
	_liste.add_child(b); return b
## Kleine Bildchen rechts in der Zeile: diese Aufsaetze braucht man dafuer
## und ganz rechts bei gekauften Tipps das Fragezeichen: gefuellt = steht auf der Minimap
func _braucht(b: Button, mit: String, hat: bool, id := "") -> void:
	var pin := id != ""; if mit == "" and not pin: return
	var q: Array = [] if mit == "" else (Aufsaetze.alle(Game.world) if mit == "alle" else [mit]); if pin: q.append("")
	for k in ["normal", "hover", "pressed", "focus"]: (b.get_theme_stylebox(k) as StyleBoxFlat).content_margin_right = 14 + 36 * q.size()
	b.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; b.draw.connect(func() -> void:
		if pin:
			var m := Vector2(b.size.x - 24, b.size.y / 2); var an: bool = Game.world + ":" + id in Game.gemerkt; b.draw_circle(m, 15.5, Hud.INK if an else Color(Hud.INK, 0.55), true, -1, true); b.draw_circle(m, 13.0, Color(0.90, 0.24, 0.12) if an else Color(0.93, 0.89, 0.79), true, -1, true)
			var g := hud.f_big.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x; b.draw_string(hud.f_big, m + Vector2(-g / 2, 8.5), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Hud.PAPER if an else Color(Hud.INK, 0.55))
		for i in q.size() - (1 if pin else 0): var o := Vector2(b.size.x - 24 - 36 * (q.size() - 1 - i), b.size.y / 2); b.draw_circle(o, 16.5, Color(Hud.INK, 0.35 if hat else 0.9), true, -1, true); b.draw_circle(o, 14.0, Color(0.16, 0.42, 0.42, 0.45 if hat else 1.0), true, -1, true); b.draw_texture_rect(Aufsaetze.bild(q[i]), Rect2(o - Vector2(13, 13), Vector2(26, 26)), false, Color(1, 1, 1, 0.45 if hat else 1.0)))
func _gegend(t: String) -> void: var l := hud._label(t, hud.f_big, 26, Color(0.62, 0.20, 0.10)); _liste.add_child(l)
const TIPP := 10
func _fuelle(neu := false) -> void:
	for c in _liste.get_children(): _liste.remove_child(c); c.queue_free()
	var w := Game.world; var reise := modus == "reise"; var n := Lichter.zahl(w); var f := Game.light_count(w)
	_reiter.visible = not reise and n > 0; _birnen.visible = not reise and n > 0; _kopf.text = "Reisekarte" if reise else Game.WELTEN[w].name
	var zi := Ziele.jetzt(); _ziel_l.text = "Nächstes Ziel: " + Ziele.lang() if not zi.is_empty() else ""; _ziel_l.visible = not reise and _ziel_l.text != ""; _ziel_ort = zi.get("ort", Ziele.WEIT); _birnen.custom_minimum_size.y = ceili(n / 12.0) * 31
	for b in _tabs: (b.get_theme_stylebox("normal") as StyleBoxFlat).bg_color = Color(1.0, 0.82, 0.5) if b.get_meta("tab") == _tab else Color(0.84, 0.78, 0.65)
	if reise:
		_rest.text = "Wohin möchtest du fahren?"
		if w != "insel": _zeile("Miras Inseln\nNach Hause zum Leuchtturm", func(_b: Button) -> void: _reise("insel"))
		if w != "suess": _zeile("Süßes Paradies\n%d von %d Lichtern" % [Game.light_count("suess"), Lichter.zahl("suess")], func(_b: Button) -> void: _reise("suess"))
		if w != "zirkus" and Game.flags.has("zehn"): _zeile("Zirkus Absurdio\n" + ("%d von %d Lichtern" % [Game.light_count("zirkus"), Lichter.zahl("zirkus")] if Game.flags.has("zirkus_da") else "Von da kam das Blinken."), func(_b: Button) -> void: _reise("zirkus"))
		if w != "cyber" and Game.flags.has("fernrohr"): _zeile("Bin-Bin-Insel\n%d von %d Lichtern" % [Game.light_count("cyber"), Lichter.zahl("cyber")] if Game.flags.has("cyber_da") else "Die dicke Wolke\nMit den Ballons nach oben", func(_b: Button) -> void: _reise("cyber"))
		for q: Array in [["traum", "Schlummerland", "Da will Nummer 48 endlich schlafen"], ["aqua", "Aquarialand", "Da wird das Wasser trüb"]]: if w != q[0] and Game.flags.has("besucher"): _zeile("%s\n" % q[1] + ("%d von %d Lichtern" % [Game.light_count(q[0]), Lichter.zahl(q[0])] if Game.flags.has(q[0] + "_da") else q[2]), func(_b: Button) -> void: _reise(q[0]))
	elif _tab == "lichter":
		_rest.text = _wie_viele(f, n); var g := ""
		for i: Dictionary in Lichter.alle(w):
			if i.g != g: g = i.g; _gegend("%s   %d/%d" % [g, _z(w, g, true), _z(w, g, false)])
			var hat := Game.has_light(w, i.id); var tipp: bool = Game.hat_tipp(w, i.id); var b := _zeile(("✓  " if hat else "") + (i.name if hat else (_tipptext(i) if tipp else "?   Tipp für %d Knöpfe" % TIPP)), _tipp.bind(i), not hat); b.set_meta("g", g); b.set_meta("id", i.id); _braucht(b, i.get("mit", ""), hat, i.id if tipp and not hat else ""); var hin := func() -> void: _licht = i.id; _ziel = null
			b.focus_entered.connect(hin); b.mouse_entered.connect(hin)
	else:
		if n == 0: _rest.text = "%d von 5 Fundstücken" % Game.item_count()
		else: _rest.text = "Tipp eine Laterne an, um sie auf der Karte zu sehen.\nTipp noch mal, um hinzureisen." if Game.device == "touch" else "Wähl eine Laterne aus, um dorthin zu reisen."
		var hier := 0
		for q: Checkpoint in Game.level.laternen():
			if not q.lit: continue
			var b := _zeile(q.ort if q.ort != "" else str(q.name), func(_b: Button) -> void: _waehle(q)); b.set_meta("lampe", q); hier += 1
			var hin := func() -> void: if Game.device != "touch": _visier(q)
			b.focus_entered.connect(hin); b.mouse_entered.connect(hin)
		if hier == 0: _liste.add_child(hud._label("Du hast noch keine Laterne angezündet.", hud.f_hand, 26, Hud.INK))
	_texte(); _marken.queue_redraw(); _birnen.queue_redraw(); if neu: _scroll.scroll_vertical = 0; _fokus.call_deferred()
func _wie_viele(f: int, n: int) -> String:
	return "Alle %d gefunden!" % n if f >= n else "%d von %d gefunden" % [f, n]
## Laterne anvisieren: Finger und Maus zeigen erst, wohin es geht
func _visier(q: Checkpoint) -> void:
	_licht = ""; if q == _ziel: return
	_ziel = q; _ziel_t = _t; Sfx.play("tick", -14, 0.0, 1.3)
	for b in _liste.get_children(): if b is Button and b.has_meta("lampe"): (b.get_theme_stylebox("normal") as StyleBoxFlat).bg_color = Color(1.0, 0.82, 0.5) if b.get_meta("lampe") == q else Color(0.86, 0.80, 0.67)
func _waehle(q: Checkpoint) -> void:
	if Game.device == "touch" and _ziel != q: _visier(q); return
	_zur(q)
func _z(w: String, g: String, nur: bool) -> int: return Lichter.alle(w).filter(func(i: Dictionary) -> bool: return i.g == g and (not nur or Game.has_light(w, i.id))).size()
func _texte() -> void:
	if schrank.visible: schrank._texte(); return
	_sk.visible = Game.intro_done or not Game.kleider.is_empty()
	var t := "Knöpfe: %d" % Game.buttons; _rest.queue_redraw()
	if Game.device == "key": t += ("     Q / E  Reiter" if _reiter.visible else "") + ("     K  Schrank" if _sk.visible else "") + "     M  Zu"
	elif Game.device == "pad": t += ("     {lt} {rt}  Reiter" if _reiter.visible else "") + ("     {top}  Schrank" if _sk.visible else "") + "     {back}  Zu"
	_fuss.put(t); (get_node("zu") as Button).visible = Game.device == "touch" or Game.desktop() and Game.device == "key"
func _fokus() -> void:
	if not visible or Game.device == "touch": return
	for c in _liste.get_children(): if c is Button and c.focus_mode != FOCUS_NONE: c.grab_focus(); return
func _tipptext(i: Dictionary) -> String: return i.tipp + ("\nSteht auf der Minimap" if Game.world + ":" + i.id in Game.gemerkt else "\nAuf der Minimap zeigen")
func _tipp(b: Button, i: Dictionary) -> void:
	if Game.has_light(Game.world, i.id): _frisch = i.id; return
	if Game.hat_tipp(Game.world, i.id):
		var an := Game.merk_tipp(Game.world, i.id); Sfx.play("tick", -4, 0.0, 1.3 if an else 0.9); Game.save_game(); b.text = _tipptext(i); b.queue_redraw()
	else:
		if not Game.pay(TIPP): Sfx.play("tick", 0, 0.0, 0.7); b.text = "?   Dir fehlt noch ein Knopf" if TIPP - Game.buttons == 1 else "?   Dir fehlen noch %d Knöpfe" % (TIPP - Game.buttons); return
		Game.tips.append(Game.world + ":" + i.id); Game.merk_tipp(Game.world, i.id); Game.save_game(); b.text = _tipptext(i)
		for c: Dictionary in b.draw.get_connections(): b.draw.disconnect(c.callable)
		_braucht(b, i.get("mit", ""), false, i.id); b.queue_redraw(); Sfx.play("coin", -2, 0.0, 0.75); _texte()
	_frisch = i.id; _marken.queue_redraw()
func _zur(q: Checkpoint) -> void:
	if _geht: return
	_geht = true; await hud.iris_out(0.3); _geht = false; schliesse(); var p := Game.player; p.checkpoint = q.platz(); p.checkpoint_yaw = q.face; Game.last_lamp[Game.world] = str(q.name); p.teleport(q.platz() + Vector3.UP * 0.05, q.face); p.schutz = q.platz(); p.st = Nilo.S.NORMAL; p._still = false; Game.cam.snap(q.face + PI); hud.iris_in(0.5); Sfx.play("checkpoint", -8)
func _reise(w: String) -> void:
	if _geht: return
	_geht = true; visible = false; get_viewport().disable_3d = false; get_tree().paused = false; Game.state = Game.State.CUTSCENE; zu.emit(); Game.level.story.abfahrt(w)
func _input(e: InputEvent) -> void:
	if schrank.visible: return
	if e.is_action_pressed("map") and not e.is_echo():
		if visible: schliesse(); get_viewport().set_input_as_handled()
		elif Game.state == Game.State.PLAY and not get_tree().paused and not Game.player._dead: oeffne(); get_viewport().set_input_as_handled()
		return
	if not visible: return
	if _sk.visible and not _geht and ((e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_Y) or (e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_K)): schrank.oeffne(); get_viewport().set_input_as_handled(); return
	if e.is_action_pressed("pause") or e.is_action_pressed("ui_cancel"): get_viewport().set_input_as_handled(); schliesse(); return
	if _reiter.visible and ((e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]) or (e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_Q, KEY_E])): _tab = "laternen" if _tab == "lichter" else "lichter"; Sfx.play("ui", -8); _fuelle(true); get_viewport().set_input_as_handled()
	elif (e.is_action_pressed("ui_down") or e.is_action_pressed("ui_up")) and get_viewport().gui_get_focus_owner() == null: _fokus()
func _process(dt: float) -> void: if visible and not schrank.visible: _t += dt; _marken.queue_redraw()

# ---------------------------------------------------------------- Zeichnen
## Weltkoordinate -> Bildpunkt auf dem Schirm
func punkt(p: Vector3) -> Vector2:
	var m: Array = _hin.get(Game.world, []); if m.size() < 9 or _bild.texture == null: return Vector2(-999, -999)
	var x := p.x; var z := p.z; var w: float = m[6] * x + m[7] * z + m[8]; var u := Vector2((m[0] * x + m[1] * z + m[2]) / w, (m[3] * x + m[4] * z + m[5]) / w); var s := _bild.texture.get_size(); var k := minf(_bild.size.x / s.x, _bild.size.y / s.y); return _bild.position + (_bild.size - s * k) / 2 + u * s * k
## Rechts neben der Zahl der Lichter: rote Muenzen dieser Welt. Nicht auf der Reisekarte und nicht ueber dem Satz zu den Laternen
func rote_text() -> String: return "" if modus == "reise" or not _rest.text.contains("funden") and not _rest.text.contains("Fundst") else "%d / %d" % [Game.rote_zahl(Game.world), RoteOrte.SOLL]
func _male_rote() -> void:
	var t := rote_text(); if t == "": return
	var f := _rest.get_theme_font("font"); var b := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x; var x := _rest.size.x - b - 4.0; muenze(_rest, Vector2(x - 24.0, 21.0), 0.82); _rest.draw_string(f, Vector2(x, f.get_ascent(30)), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(0.62, 0.20, 0.10))
static func muenze(c: CanvasItem, p: Vector2, s := 1.0) -> void:
	c.draw_circle(p, 18.0 * s, Hud.INK, true, -1, true); c.draw_circle(p, 15.5 * s, Color(0.93, 0.64, 0.22), true, -1, true); c.draw_circle(p, 11.5 * s, Color(0.80, 0.08, 0.06), true, -1, true)
	var f: PackedVector2Array = []; for i in 14: var a := TAU * i / 14.0; var u := maxf(cos(a), 0.0); f.append(p + Vector2(sin(a) * 5.0 * (1.0 - 0.6 * u), 1.6 - cos(a) * (8.6 if cos(a) > 0 else 4.6)) * s)
	c.draw_colored_polygon(f, Color(1.0, 0.80, 0.36))
static func birne(c: CanvasItem, p: Vector2, s: float, an: bool) -> void:
	c.draw_circle(p, 9.5 * s, Hud.INK, true, -1, true); c.draw_rect(Rect2(p + Vector2(-5.5, -17) * s, Vector2(11, 10) * s), Hud.INK); if an: c.draw_circle(p, 13 * s, Color(1.0, 0.75, 0.3, 0.30), true, -1, true)
	c.draw_circle(p, 7.2 * s, Color(1.0, 0.78, 0.32) if an else Color(0.62, 0.58, 0.52), true, -1, true); c.draw_circle(p + Vector2(-2, -2) * s, 2.4 * s, Color(1, 0.97, 0.85) if an else Color(0.75, 0.72, 0.66), true, -1, true); c.draw_rect(Rect2(p + Vector2(-3.6, -15) * s, Vector2(7.2, 7) * s), Color(0.72, 0.52, 0.22) if an else Color(0.48, 0.45, 0.42))
func _male_birnen() -> void:
	var n := Lichter.zahl(Game.world); var f := Game.light_count(Game.world); var q := 12
	for r in ceili(n / float(q)): _birnen.draw_line(Vector2(4, 9 + r * 31), Vector2(392, 9 + r * 31), Hud.INK, 1.6, true)
	for i in n: birne(_birnen, Vector2(16 + (i % q) * 33, 22 + (i / q) * 31), 0.82, i < f)
	var no := Lichter.noetig(Game.world); if f >= no: return
	var z := 16.0 + (no - 0.5) * 33; _birnen.draw_line(Vector2(z, -1), Vector2(z, 38), ROT, 3.0, true); _birnen.draw_colored_polygon(PackedVector2Array([Vector2(z, -2), Vector2(z + 13, 4), Vector2(z, 10)]), ROT)      # bis zum Faehnchen reicht es
func _schrift(p: Vector2, t: String, s: int, c: Color) -> void: var b := hud.f_hand.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x; _marken.draw_string_outline(hud.f_hand, p - Vector2(b / 2, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, 8, Hud.PAPER); _marken.draw_string(hud.f_hand, p - Vector2(b / 2, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, c)
const ROT := Color(0.72, 0.12, 0.06)
func _kringel(p: Vector2, r: float, k: float) -> void:
	var q: PackedVector2Array = []; for i in 44: var w := i / 43.0 * (TAU + 0.4) * k - 1.1; q.append(p + Vector2(cos(w), sin(w) * 0.92) * (r + 2.0 * sin(w * 2.0) + i * 0.10))
	if k > 0.05: _marken.draw_polyline(q, ROT, 4.5, true)
## Strich vom Standort bis zur Laterne, Kringel drum, Name dran
func _male_ziel(von: Vector2) -> void:
	var p := punkt(_ziel.global_position); var k := smoothstep(0.0, 0.32, _t - _ziel_t); var w := p - von; var l := w.length(); var m := (von + p) / 2 + w.orthogonal() * 0.13 * (1.0 if w.x > 0 else -1.0)
	if l > 60.0:
		var n := int(l / 13.0); for i in range(3, int(n * k) - 1, 2): var a := i / float(n); var b := (i + 1.2) / float(n); _marken.draw_line(von.lerp(m, a).lerp(m.lerp(p, a), a), von.lerp(m, b).lerp(m.lerp(p, b), b), ROT, 4.5, true)
	var c := p + Vector2(0, -21); var s := 1.35 + 0.12 * sin((_t - _ziel_t) * 5.0); _marken.draw_circle(c, 30, Color(1.0, 0.72, 0.28, 0.30 + 0.12 * sin(_t * 5.0)), true, -1, true)
	_marken.draw_line(p, c, Hud.INK, 5.0, true); _marken.draw_circle(c, 9 * s, Hud.INK, true, -1, true); _marken.draw_circle(c, 6 * s, Color(1.0, 0.78, 0.36), true, -1, true); _kringel(c, 27.0, k)
	var b_ := hud.f_big.get_string_size(_ziel.ort, HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x; var o := Vector2(clampf(c.x, b_ / 2 + 24, _bild.position.x + _bild.size.x - b_ / 2 - 8), c.y - 46.0 if c.y > 110.0 else c.y + 72.0) - Vector2(b_ / 2, 0)
	_marken.draw_string_outline(hud.f_big, o, _ziel.ort, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, 12, Hud.PAPER); _marken.draw_string(hud.f_big, o, _ziel.ort, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, ROT)
## Rotes Faehnchen: hier geht es weiter
func _faehnchen(p: Vector2) -> void:
	var h := 4.0 * absf(sin(_t * 2.6)); var o := p + Vector2(0, -h); _marken.draw_circle(p, 6, Color(0, 0, 0, 0.35), true, -1, true); _marken.draw_line(o, o + Vector2(0, -46), Hud.INK, 7.0, true); _marken.draw_line(o, o + Vector2(0, -46), Hud.PAPER, 3.0, true)
	var f := PackedVector2Array([o + Vector2(2, -46), o + Vector2(34, -35 + 2.0 * sin(_t * 5.0)), o + Vector2(2, -23)]); var z := f.duplicate(); z.append(f[0]); z.append(f[1]); _marken.draw_polyline(z, Hud.INK, 6.0, true); _marken.draw_colored_polygon(f, Color(0.90, 0.30, 0.16))
func _male() -> void:
	if Game.level == null: return
	for q: Vector3 in RoteOrte.letzte(): muenze(_marken, punkt(q), 0.72)
	for q: Checkpoint in Game.level.laternen():
		var p := punkt(q.global_position); if not q.lit: continue
		_marken.draw_line(p, p + Vector2(0, -16), Hud.INK, 4.0, true); _marken.draw_circle(p + Vector2(0, -21), 9, Hud.INK, true, -1, true); _marken.draw_circle(p + Vector2(0, -21), 6, Color(1.0, 0.70, 0.28), true, -1, true)
	for b: Node in Game.level.lichter():
		var l := b as Licht; var hat := Game.has_light(Game.world, l.id); var p := punkt(l.ort()); if hat: birne(_marken, p, 1.0, true)
		elif Game.world + ":" + l.id in Game.gemerkt: var r := 19.0 + (3.0 * sin(_t * 6.0) if _frisch == l.id else 0.0); _marken.draw_circle(p, r + 3.0, Hud.INK, true, -1, true); _marken.draw_circle(p, r, Color(0.90, 0.24, 0.12), true, -1, true); _marken.draw_string(hud.f_big, p + Vector2(-7, 11), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Hud.PAPER)
		elif Game.hat_tipp(Game.world, l.id): var r := 20.0 + (4.0 * sin(_t * 6.0) if _frisch == l.id else 0.0); _marken.draw_arc(p, r, 0.3, TAU + 0.1, 40, Color(0.72, 0.12, 0.06), 4.0, true); _marken.draw_string(hud.f_big, p + Vector2(-7, 11), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color(0.72, 0.12, 0.06))
	if _licht != "" and _licht != _frisch:
		for b: Node in Game.level.lichter(): if (b as Licht).id == _licht and (Game.hat_tipp(Game.world, _licht) or Game.has_light(Game.world, _licht)): _kringel(punkt((b as Licht).ort()), 27.0, 1.0)
	for f: Vector3 in Game.level.fundorte: birne(_marken, punkt(f), 1.0, true)
	var n := Game.player; if n == null: return
	var ld := Game.level.get_node_or_null("Laden") as Node3D
	if ld:                                                             # kleiner Hut: hier gibt es was zum Anziehen
		var q := punkt(ld.global_position) + Vector2(0, -12); _marken.draw_circle(q, 17, Hud.PAPER, true, -1, true); _marken.draw_arc(q, 17, 0, TAU, 32, Hud.INK, 3.0, true); huetlein(_marken, q)
	if _ziel_ort != Ziele.WEIT and _ziel == null: _faehnchen(punkt(_ziel_ort))
	if _ziel and is_instance_valid(_ziel): _male_ziel(punkt(n.global_position))
	var no: Vector3 = Game.level.karten_ort(); var o := punkt(no) + Vector2(0, -4.0 + 3.0 * sin(_t * 4.0)); var v := punkt(no + n.facing() * 3.0) - punkt(no); var d := v.normalized() if v.length() > 0.01 else Vector2.DOWN; var s := d.orthogonal()
	_marken.draw_colored_polygon(PackedVector2Array([o + d * 34, o + d * 14 + s * 15, o + d * 14 - s * 15]), Hud.INK); _marken.draw_colored_polygon(PackedVector2Array([o + d * 29, o + d * 14 + s * 10, o + d * 14 - s * 10]), Color(0.90, 0.36, 0.14))      # Laternenkopf mit Blickrichtung
	_marken.draw_circle(o, 20, Hud.INK, true, -1, true); _marken.draw_circle(o, 16.5, Color(1.0, 0.86, 0.58), true, -1, true); _marken.draw_circle(o + Vector2(-5.5, 0), 3.2, Hud.INK, true, -1, true); _marken.draw_circle(o + Vector2(5.5, 0), 3.2, Hud.INK, true, -1, true); _marken.draw_colored_polygon(PackedVector2Array([o + Vector2(-15, -9), o + Vector2(15, -9), o + Vector2(6, -22), o + Vector2(-6, -22)]), Color(0.70, 0.50, 0.20)); _schrift(o + Vector2(0, -34), "Du bist hier", 26, Hud.INK)
