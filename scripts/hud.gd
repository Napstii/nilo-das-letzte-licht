class_name Hud
extends CanvasLayer
## Anzeige, Untertitel, Erinnerungsbilder, Blenden, Titel, Pause und Abspann.

signal tapped
signal gewaehlt(was: String)
const PAPER := Color(0.93, 0.89, 0.79)
const INK := Color(0.13, 0.12, 0.14)
var f_big: Font = load("res://assets/fonts/Londrina.ttf")
var f_hand: Font = load("res://assets/fonts/PatrickHand.ttf")
var root: Control
var pad: TouchPad
var _play_ui: Control
var _count: Label
var _status: Control
var _note: PanelContainer
var _note_l: PadText
var _bars: Array[ColorRect] = []
var _sub: Label
var _iris: ColorRect
var _mem: TextureRect
var _skip: PadText
var _title: Control
var _pause: Control
var _menu: VBoxContainer
var _lost: Label
var _legend: Control
var _legend_l: Array[PadText] = []
var _foot: PadText
var _einst: Einstellungen
var blatt: Titelblatt
var _back := false
var zielzettel: Zielzettel
var mini: Minikarte
var _ziel_l: Label
var laden: Ladenbild
var _boss_ui: Control
var _boss_hp := 0
var _boss_max := 3
var _boss_name := "BOMMEL"
var karte: Karte
var gadget: Gadgetbild
var visier: Visierbild
var _note_wer: Label
var _zahl: Label
var _uhr: Label
var _uhr_t := 0.0
var _renn: Label
var _zt: Tween
var _fund: Control
var _fahrt: Ladebild
var _wahl: VBoxContainer
var _pulse := 0.0
var _lens: ShaderMaterial
var _black: ColorRect
var _bt: Tween
var _st: Tween
var _card: Control
var _note_raw := ""
var _nt: Tween

func _ready() -> void:
	Game.hud = self; layer = 10; process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new(); root.set_anchors_preset(Control.PRESET_FULL_RECT); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root)
	var lr := ColorRect.new(); lr.set_anchors_preset(Control.PRESET_FULL_RECT); lr.mouse_filter = Control.MOUSE_FILTER_IGNORE; _lens = ShaderMaterial.new(); _lens.shader = load("res://shaders/lens.gdshader"); _lens.set_shader_parameter("dark", 0.0); lr.material = _lens; root.add_child(lr)
	pad = TouchPad.new(); root.add_child(pad)
	_play_ui = _full(); root.add_child(_play_ui)
	_status = Control.new(); _status.draw.connect(_draw_status); _status.position = Vector2(46, 34); _status.mouse_filter = Control.MOUSE_FILTER_IGNORE; _play_ui.add_child(_status)
	_count = _label("0", f_big, 46, PAPER); _count.position = Vector2(262, 28); _outline(_count, 10); _play_ui.add_child(_count)
	gadget = Gadgetbild.new(); _play_ui.add_child(gadget); visier = Visierbild.new(); _play_ui.add_child(visier)
	var pb := Button.new(); pb.text = "II"; pb.flat = true; pb.focus_mode = Control.FOCUS_NONE; pb.add_theme_font_override("font", f_big); pb.add_theme_font_size_override("font_size", 44); pb.add_theme_color_override("font_color", PAPER); pb.add_theme_constant_override("outline_size", 10); pb.add_theme_color_override("font_outline_color", INK); pb.set_anchors_preset(Control.PRESET_TOP_RIGHT); pb.offset_left = -120; pb.offset_right = -30; pb.offset_top = 20; pb.offset_bottom = 90; pb.pressed.connect(toggle_pause); _play_ui.add_child(pb)
	var kb := Button.new(); kb.name = "kartenknopf"; kb.flat = true; kb.focus_mode = Control.FOCUS_NONE; kb.set_anchors_preset(Control.PRESET_TOP_RIGHT); kb.offset_left = -214; kb.offset_right = -126; kb.offset_top = 18; kb.offset_bottom = 92; kb.pressed.connect(func() -> void: karte.oeffne()); kb.draw.connect(_draw_kartenknopf.bind(kb)); _play_ui.add_child(kb)
	var zb := Button.new(); zb.name = "zielknopf"; zb.flat = true; zb.focus_mode = Control.FOCUS_NONE; zb.set_anchors_preset(Control.PRESET_TOP_RIGHT); zb.offset_left = -304; zb.offset_right = -220; zb.offset_top = 18; zb.offset_bottom = 92; zb.pressed.connect(Game.zeig_ziel); zb.draw.connect(_draw_zielknopf.bind(zb)); _play_ui.add_child(zb)
	mini = Minikarte.new(); mini.bauen(self); _play_ui.add_child(mini)
	zielzettel = Zielzettel.new(); zielzettel.bauen(self); _play_ui.add_child(zielzettel)
	_zahl = _label("", f_big, 74, PAPER); _zahl.set_anchors_preset(Control.PRESET_CENTER_TOP); _zahl.offset_left = -300; _zahl.offset_right = 300; _zahl.offset_top = 128; _zahl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _outline(_zahl, 16); _zahl.modulate.a = 0.0; _play_ui.add_child(_zahl)
	_uhr = _label("", f_big, 60, PAPER); _uhr.set_anchors_preset(Control.PRESET_CENTER_TOP); _uhr.offset_left = -200; _uhr.offset_right = 200; _uhr.offset_top = 36; _uhr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _outline(_uhr, 14); _uhr.visible = false; _play_ui.add_child(_uhr)
	_boss_ui = Control.new(); _boss_ui.set_anchors_preset(Control.PRESET_CENTER_TOP); _boss_ui.draw.connect(_draw_boss); _boss_ui.visible = false; _play_ui.add_child(_boss_ui)
	# Notizzettel fuer Hinweise
	_note = PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = PAPER; sb.set_corner_radius_all(3); sb.content_margin_left = 30; sb.content_margin_right = 30; sb.content_margin_top = 16; sb.content_margin_bottom = 18; sb.shadow_color = Color(0, 0, 0, 0.35); sb.shadow_size = 9; sb.shadow_offset = Vector2(3, 5); _note.add_theme_stylebox_override("panel", sb)
	var nv := VBoxContainer.new(); nv.add_theme_constant_override("separation", 0); _note.add_child(nv); _note_wer = _label("", f_big, 29, Color(0.62, 0.20, 0.10)); _note_wer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _note_wer.visible = false; nv.add_child(_note_wer); _note_l = PadText.new().setup(f_hand, 33, INK, HORIZONTAL_ALIGNMENT_CENTER); nv.add_child(_note_l); _note.rotation = -0.012; _note.mouse_filter = Control.MOUSE_FILTER_IGNORE; _note.modulate.a = 0; root.add_child(_note)
	_mem = TextureRect.new(); _mem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _mem.stretch_mode = TextureRect.STRETCH_SCALE; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/memory.gdshader"); sm.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); _mem.material = sm; _mem.visible = false; _mem.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(_mem)
	for i in 2: var b := ColorRect.new(); b.color = Color(0.02, 0.022, 0.03); b.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.set_anchors_preset(Control.PRESET_TOP_WIDE if i == 0 else Control.PRESET_BOTTOM_WIDE); root.add_child(b); _bars.append(b)
	_sub = _label("", f_hand, 40, PAPER); _sub.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); _sub.offset_top = -80; _sub.offset_bottom = -6; _sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; _outline(_sub, 12); root.add_child(_sub)
	_skip = PadText.new().setup(f_hand, 26, Color(PAPER, 0.75), HORIZONTAL_ALIGNMENT_RIGHT); _skip.set_anchors_preset(Control.PRESET_TOP_RIGHT); _skip.offset_left = -520; _skip.offset_top = 18; _skip.offset_right = -36; _skip.visible = false; root.add_child(_skip)
	_sicher = _label("Gespeichert", f_hand, 28, PAPER); _sicher.position = Vector2(270, 97); _outline(_sicher, 9); _sicher.modulate.a = 0.0; _sicher.draw.connect(_draw_sicher); root.add_child(_sicher); Game.gespeichert.connect(_zeig_sicher)
	_fund = _full(); _fund.visible = false; root.add_child(_fund); karte = Karte.new(); root.add_child(karte); karte.bauen(self)
	_iris = ColorRect.new(); _iris.set_anchors_preset(Control.PRESET_FULL_RECT); _iris.mouse_filter = Control.MOUSE_FILTER_IGNORE; var im := ShaderMaterial.new(); im.shader = load("res://shaders/iris.gdshader"); im.set_shader_parameter("open", 1.0); _iris.material = im; root.add_child(_iris)
	_black = ColorRect.new(); _black.color = Color(0.012, 0.014, 0.022); _black.modulate.a = 0.0; _black.set_anchors_preset(Control.PRESET_FULL_RECT); _black.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(_black)
	laden = Ladenbild.new(); root.add_child(laden); laden.bauen(self); _make_fahrt(); testmenue = Testmenue.new(); _make_title(); _make_pause(); root.add_child(testmenue); testmenue.bauen(self)
	if Game.test: var tl := _label("Teststand", f_hand, 24, Color(PAPER, 0.75)); tl.set_anchors_preset(Control.PRESET_TOP_RIGHT); tl.offset_left = -180; tl.offset_right = -46; tl.offset_top = 314; tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; _outline(tl, 8); _play_ui.add_child(tl)
	Game.changed.connect(_refresh); Game.hint.connect(note); _refresh(); refresh_texts()

## Kleine Laterne mit "Gespeichert", oben links neben der Lichteranzeige
var _sicher: Label
var _sicher_tw: Tween
func _zeig_sicher() -> void:
	if not Game.state in [Game.State.PLAY, Game.State.CUTSCENE] or _title.visible: return
	if _sicher_tw: _sicher_tw.kill()
	_sicher_tw = create_tween(); _sicher_tw.tween_property(_sicher, "modulate:a", 1.0, 0.25); _sicher_tw.tween_interval(1.5); _sicher_tw.tween_property(_sicher, "modulate:a", 0.0, 0.5)
func _draw_sicher() -> void:
	var o := Vector2(-20, 19); _sicher.draw_arc(o + Vector2(0, -11), 5.0, PI, TAU, 8, INK, 5.0, true); _sicher.draw_rect(Rect2(o + Vector2(-10, -10), Vector2(20, 23)), INK); _sicher.draw_rect(Rect2(o + Vector2(-7, -6), Vector2(14, 15)), Color(1.0, 0.76, 0.32)); _sicher.draw_circle(o + Vector2(0, 2), 3.6, Color(1.0, 0.97, 0.85), true, -1, true)
func refresh_texts() -> void:
	if _legend == null: return
	if _skip.visible: _skip.put(Game.tx(SKIP))
	if _note.modulate.a > 0.5: _note_put(_note_raw); _note.reset_size(); _note.position.x = (root.size.x - _note.size.x) / 2
	var touch := Game.device == "touch"; _legend.visible = not touch; _foot.visible = Game.device == "pad"; _foot.put("{ok} Auswählen     {back} Zurück")
	for i in LEGEND.size(): _legend_l[i].add_theme_font_size_override("normal_font_size", 38 if Game.device == "pad" else 30); _legend_l[i].put(Game.tx("|" + LEGEND[i][0]))
	_einst.texte(); blatt.texte()
	for b: Button in root.find_children("*", "Button", true, false): if b.has_meta("menu"): b.focus_mode = Control.FOCUS_NONE if touch else Control.FOCUS_ALL
	if karte and karte.visible: karte._texte()
	if Game.device == "pad": _grab()
const SKIP := "Nochmal tippen zum Überspringen|Nochmal klicken zum Überspringen|Nochmal {ok} zum Überspringen"
const LEGEND := [["WASD|{ls}", "Laufen"], ["Maus|{rs}", "Umschauen"], ["Leertaste|{jump}", "Springen, in der Luft schweben"], ["Linksklick|{throw}", "Funke werfen"], ["Umschalt|{pound}", "Rutschen, in der Luft stampfen"], ["Rechtsklick|{aim}", "Zielen (halten)"], ["Links oder R|{gadget}", "Schießen"], ["Mausrad|{wechsel}", "Aufsatz wechseln"], ["M|{map}", "Karte"], ["G|{ziel}", "Funke zeigt den Weg"], ["Esc|{pause}", "Pause"]]
func _sym_text() -> String: return "Tastensymbole: " + (Pads.NAMES[Game.pad_pick] if Game.pad_pick != "" else "Automatisch (%s)" % Pads.NAMES[Game.pad_kind])
## Gamepad und Pfeiltasten brauchen immer einen ausgewaehlten Knopf
func _grab() -> void:
	var f := root.get_viewport().gui_get_focus_owner(); if f and f.is_visible_in_tree(): return
	if _pause.visible: _first.grab_focus()
	elif _title.visible and blatt.visible: blatt.fokus()
	elif _title.visible: (_wahl.get_child(0) as Button).grab_focus()
func pad_lost() -> void: _lost.text = "Der Controller wurde getrennt. " + ("Du kannst mit Tastatur und Maus weiterspielen." if Game.desktop() else "Du kannst auch per Touch weiterspielen."); _lost.visible = true
func _full() -> Control: var c := Control.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; return c
func _label(t: String, f: Font, s: int, c: Color) -> Label: var l := Label.new(); l.text = t; l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", s); l.add_theme_color_override("font_color", c); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; return l
func _outline(l: Control, n: int) -> void: l.add_theme_constant_override("outline_size", n); l.add_theme_color_override("font_outline_color", Color(INK, 0.85))

func _process(dt: float) -> void:
	_pulse = maxf(0, _pulse - dt * 4.0); _rot_puls = maxf(0, _rot_puls - dt * 4.0); _count.scale = Vector2.ONE * (1.0 + _pulse * 0.25); _status.queue_redraw()
	if _uhr_t > 0.0 and Game.state == Game.State.PLAY: _uhr_t -= dt; _uhr.visible = _uhr_t > 0.0; _uhr.text = str(ceili(_uhr_t)); _uhr.add_theme_color_override("font_color", PAPER if _uhr_t > 5.0 else Color(1.0, 0.45, 0.25))
	_play_ui.modulate.a = move_toward(_play_ui.modulate.a, 1.0 if Game.state == Game.State.PLAY and not (Game.player and Game.player._dead) else 0.0, dt * 4.0); _play_ui.visible = _play_ui.modulate.a > 0.01
	for m: ShaderMaterial in [_iris.material, _lens]: m.set_shader_parameter("aspect", root.size.x / maxf(root.size.y, 1.0))
func _unhandled_input(e: InputEvent) -> void:
	if testmenue.visible or (e is InputEventScreenTouch and _title.visible and (_title.get_node("version") as Control).get_global_rect().has_point(e.position)): return
	if (e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.pressed and Game.desktop()) or ((e.is_action_pressed("jump") or e.is_action_pressed("ui_accept")) and not e.is_echo()): tapped.emit()
	if e.is_action_pressed("pause") and Game.state in [Game.State.PLAY, Game.State.PAUSE]: toggle_pause()
	elif (get_tree().paused or _title.visible) and (e.is_action_pressed("ui_down") or e.is_action_pressed("ui_up")): _grab()
	if e is InputEventJoypadButton and e.is_action("ui_cancel"):      # erst beim Loslassen, sonst rutscht Nilo sofort los
		if not e.pressed and _back and Game.state == Game.State.PAUSE: toggle_pause()
		_back = e.pressed and Game.state == Game.State.PAUSE
func _notification(w: int) -> void:
	if w == NOTIFICATION_WM_GO_BACK_REQUEST and blatt and blatt.is_visible_in_tree(): blatt.schliesse(); return
	if w == NOTIFICATION_WM_GO_BACK_REQUEST or w == NOTIFICATION_APPLICATION_PAUSED:
		if Game.state == Game.State.PLAY: toggle_pause()

# ---------------------------------------------------------------- Spielanzeige
var _rot_puls := 0.0
var _rot_alt := -1
func _refresh() -> void:
	var r := Game.rote_zahl(Game.world); if r > _rot_alt and _rot_alt >= 0: _rot_puls = 1.0
	_rot_alt = r; if _count.text != str(Game.buttons): _pulse = 1.0; _count.text = str(Game.buttons)
func _draw_status() -> void:
	var hp := Game.player.hp if Game.player else 3; var voll := Game.hp_max(); var t := Time.get_ticks_msec() * 0.001
	for i in voll:                                                 # Flammen = Lebensenergie
		var c := Vector2(20 + i * 50, 26); var on := i < hp
		for k in 2:
			var s := (1.0 if k == 0 else 0.55); var p: PackedVector2Array = []
			for j in 20: var a := TAU * j / 20.0; var up := maxf(cos(a), 0.0); p.append(c + Vector2(sin(a) * 15.0 * (1.0 - 0.45 * up) + (sin(t * 7 + i) * 3.0 * up if on else 0.0), -cos(a) * (27.0 if cos(a) > 0 else 16.0)) * s + Vector2(0, 7 * (1 - s)))
			draw_poly(_status, p, (Color(0.95, 0.45, 0.12) if k == 0 else Color(1.0, 0.85, 0.45)) if on else Color(0.1, 0.1, 0.13, 0.6 if k == 0 else 0.0))
	var b := Vector2(182 + (voll - 3) * 50, 26); _count.position.x = 262 + (voll - 3) * 50
	_status.draw_circle(b, 23, INK, true, -1, true); _status.draw_circle(b, 20, Color(0.95, 0.66, 0.2), true, -1, true); _status.draw_arc(b, 14.5, 0, TAU, 32, Color(0.6, 0.36, 0.08), 2.5, true)
	for q in 4: _status.draw_circle(b + Vector2(5, 5).rotated(q * PI / 2), 2.8, INK, true, -1, true)
	var rx := 190.0 if Lichter.zahl(Game.world) > 0 else 214.0; var rn := Game.rote_zahl(Game.world); var rt := "%d / %d" % [rn, RoteOrte.SOLL]; Karte.muenze(_status, Vector2(rx, 86), 1.0 + _rot_puls * 0.3); _status.draw_string_outline(f_big, Vector2(rx + 24, 98), rt, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, 10, Color(INK, 0.85)); _status.draw_string(f_big, Vector2(rx + 24, 98), rt, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, PAPER)
	if Lichter.zahl(Game.world) > 0:
		Karte.birne(_status, Vector2(16, 88), 1.35, true); var tx := Lichter.stand(Game.world); _status.draw_string_outline(f_big, Vector2(42, 98), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, 10, Color(INK, 0.85)); _status.draw_string(f_big, Vector2(42, 98), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, PAPER); return
	for i in 5: var p := Vector2(12 + i * 36, 82); _status.draw_circle(p, 13, Color(INK, 0.55), true, -1, true); if Game.items[i]: _status.draw_circle(p, 10, [Color(0.75, 0.16, 0.1), Color(0.75, 0.16, 0.1), Color(0.16, 0.36, 0.56), PAPER, Color(0.85, 0.5, 0.12)][i], true, -1, true)
func draw_poly(c: Control, p: PackedVector2Array, col: Color) -> void: if col.a > 0.01: c.draw_colored_polygon(p, col)
func _draw_kartenknopf(b: Button) -> void:
	var o := b.size / 2; var k := Color(1.0, 0.86, 0.6) if b.is_hovered() else PAPER; var a := PackedVector2Array([o + Vector2(-25, -14), o + Vector2(-9, -20), o + Vector2(8, -14), o + Vector2(25, -20), o + Vector2(25, 15), o + Vector2(8, 21), o + Vector2(-9, 15), o + Vector2(-25, 21)])
	var z := a.duplicate(); z.append(a[0]); b.draw_polyline(z, Color(INK, 0.85), 12.0, true); b.draw_colored_polygon(a, k); for i: int in [1, 2]: b.draw_line(a[i], a[7 - i], Color(INK, 0.55), 2.0, true)
	b.draw_polyline(PackedVector2Array([o + Vector2(-19, 8), o + Vector2(-12, 1), o + Vector2(-4, 6), o + Vector2(3, -2)]), Color(0.62, 0.20, 0.10), 3.0, true); b.draw_line(o + Vector2(11, -9), o + Vector2(19, -1), Color(0.62, 0.20, 0.10), 3.5, true); b.draw_line(o + Vector2(19, -10), o + Vector2(11, 0), Color(0.62, 0.20, 0.10), 3.5, true)
func _draw_zielknopf(b: Button) -> void:
	var o := b.size / 2 + Vector2(-4, 0); var k := Color(1.0, 0.86, 0.6) if b.is_hovered() else PAPER; b.draw_line(o + Vector2(-13, -22), o + Vector2(-13, 23), Color(INK, 0.85), 14.0, true); var f := PackedVector2Array([o + Vector2(-11, -21), o + Vector2(22, -9), o + Vector2(-11, 4)]); var z := f.duplicate(); z.append(f[0]); z.append(f[1]); b.draw_polyline(z, Color(INK, 0.85), 11.0, true)
	b.draw_line(o + Vector2(-13, -20), o + Vector2(-13, 21), k, 6.0, true); b.draw_colored_polygon(f, Color(0.90, 0.36, 0.20) if not b.is_hovered() else Color(1.0, 0.55, 0.3))
## Zwischenstand einer Aufgabe, z. B. "3 von 5"
var unsinn: Array[String] = []        ## abgewiesene Zwischenstaende, der Test meldet jeden als Fehler
func zaehler(n: int, soll: int) -> void:
	if soll <= 0 or n < 0 or n > soll: unsinn.append("%d von %d" % [n, soll]); push_error("Zaehler mit sinnlosen Zahlen: %d von %d" % [n, soll]); return
	if _zt: _zt.kill()
	_zahl.text = "%d von %d" % [n, soll]; _zahl.modulate.a = 1.0; _zahl.pivot_offset = Vector2(300, 40); _zahl.scale = Vector2.ONE * 1.35; _zt = create_tween(); _zt.tween_property(_zahl, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); _zt.tween_interval(1.1); _zt.tween_property(_zahl, "modulate:a", 0.0, 0.4)
## Rennen: grosse Zeit oben, darunter eine kleine Zeile. Leer = weg
func rennen(oben: String, unten: String) -> void:
	if _renn == null: _renn = _label("", f_big, 30, PAPER); _renn.set_anchors_preset(Control.PRESET_CENTER_TOP); _renn.offset_left = -300; _renn.offset_right = 300; _renn.offset_top = 112; _renn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _outline(_renn, 10); _play_ui.add_child(_renn)
	_uhr_t = 0.0; _uhr.visible = oben != ""; _uhr.text = oben; _uhr.add_theme_color_override("font_color", PAPER); _renn.visible = unten != ""; _renn.text = unten
func uhr(sek: float) -> void: _uhr_t = sek; _uhr.visible = sek > 0.0
func lichtkarte(name_: String, zahl: String) -> void:
	for x in _fund.get_children(): x.queue_free()
	_fund.visible = true; _fund.modulate.a = 1.0; var u := _label("Lichtenergie", f_hand, 40, Color(1.0, 0.78, 0.42)); var a := _label(name_, f_big, 96, PAPER); var b := _label(zahl, f_hand, 40, PAPER)
	var v := VBoxContainer.new(); v.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); v.offset_left = 110; v.offset_right = 960; v.offset_top = -470; v.offset_bottom = -130; v.alignment = BoxContainer.ALIGNMENT_END; v.add_theme_constant_override("separation", -6); _fund.add_child(v)
	for q: Array in [[u, 12], [a, 20], [b, 12]]: var x: Label = q[0]; _outline(x, q[1]); x.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; v.add_child(x)
	a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; a.add_theme_constant_override("line_spacing", -22); v.pivot_offset = Vector2(0, 340); v.scale = Vector2.ONE * 0.5; create_tween().tween_property(v, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func lichtkarte_weg() -> void: var t := create_tween(); t.tween_property(_fund, "modulate:a", 0.0, 0.3); t.tween_callback(func() -> void: _fund.visible = false)
func boss(on: bool, hp: int, name_ := "BOMMEL", voll := 3) -> void: _boss_max = voll; _boss_name = name_; _boss_hp = hp; _boss_ui.visible = on; _boss_ui.queue_redraw()
func _draw_boss() -> void:
	var w := f_big.get_string_size(_boss_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x; _boss_ui.draw_string_outline(f_big, Vector2(-w / 2, 62), _boss_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, 10, INK); _boss_ui.draw_string(f_big, Vector2(-w / 2, 62), _boss_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, PAPER)
	for i in _boss_max: var c := Vector2((i - (_boss_max - 1) / 2.0) * 46, 92); _boss_ui.draw_circle(c, 17, INK, true, -1, true); _boss_ui.draw_circle(c, 13, Color(0.75, 0.13, 0.08) if i < _boss_hp else Color(0.3, 0.3, 0.32), true, -1, true)
func _note_put(t: String) -> void:
	var a := t.split("@", true, 2) if t.begins_with("@") else PackedStringArray(); _note_wer.visible = a.size() == 3; if a.size() == 3: _note_wer.text = a[1]; t = a[2]
	_note_l.put(Game.tx(t))
func note(t: String) -> void:
	if _nt: _nt.kill()
	if t == "": _note_raw = ""; _nt = create_tween(); _nt.tween_property(_note, "modulate:a", 0.0, 0.25); return
	_note_raw = t; _note_put(t); _note.reset_size(); await get_tree().process_frame
	if _note_raw != t: return                       # inzwischen weitergelaufen
	_nt = create_tween().set_parallel(); var y := root.size.y - _note.size.y - 44; _note.position = Vector2((root.size.x - _note.size.x) / 2, y + 24); _nt.tween_property(_note, "modulate:a", 1.0, 0.2); _nt.tween_property(_note, "position:y", y, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# ---------------------------------------------------------------- Kino
func bars(on: bool, slow := false) -> void:
	note(""); var t := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT if slow else Tween.EASE_OUT); var h := 82.0 if on else 0.0; t.tween_property(_bars[0], "offset_bottom", h, 1.2 if slow else 0.6); t.tween_property(_bars[1], "offset_top", -h, 1.2 if slow else 0.6); _skip.visible = false; if not on: say("")
func skip_hint() -> void: _skip.put(Game.tx(SKIP)); _skip.visible = true; _skip.modulate.a = 1.0; var t := create_tween(); t.tween_interval(1.8); t.tween_property(_skip, "modulate:a", 0.0, 0.6)
## Untertitel. who: nilo, mira, kruemel oder titel (Name eines Fundstuecks)
func say(t: String, who := "nilo") -> void:
	if _st: _st.kill()
	_st = create_tween()
	if t == "": _st.tween_property(_sub, "modulate:a", 0.0, 0.22); return
	_sub.text = t; _sub.modulate.a = 0.0; _sub.add_theme_color_override("font_color", Color(1.0, 0.80, 0.50) if who == "titel" else (Color(0.80, 0.90, 1.0) if who == "mira" else ({"kruemel": Color(1.0, 0.76, 0.74), "n0l1": Color(0.62, 0.96, 0.88), "firlefanz": Color(1.0, 0.86, 0.46), "kasimir": Color(1.0, 0.66, 0.50), "mimi": Color(1.0, 0.78, 0.94), "blinkert": Color(0.74, 0.92, 1.0), "kopirr": Color(1.0, 0.60, 0.92), "register": Color(0.80, 0.95, 0.72), "jojo": Color(1.0, 0.78, 0.50), "ulla": Color(0.84, 0.80, 1.0), "nummer": Color(0.96, 0.92, 0.80), "koernchen": Color(1.0, 0.86, 0.56), "plumeau": Color(1.0, 0.80, 0.86), "kuno": Color(1.0, 0.70, 0.62), "bodo": Color(0.76, 0.84, 1.0), "lotte": Color(1.0, 0.76, 0.66), "lina": Color(0.70, 0.94, 0.84), "anton": Color(0.92, 0.80, 0.62), "daunela": Color(1.0, 0.72, 0.84), "wache": Color(1.0, 0.72, 0.64), "wache2": Color(1.0, 0.82, 0.60), "gluck": Color(1.0, 0.74, 0.50), "tonkrug": Color(1.0, 0.80, 0.62), "turbo": Color(0.72, 1.0, 0.62), "quack": Color(1.0, 0.92, 0.48), "perla": Color(1.0, 0.76, 0.88), "sardinen": Color(0.78, 0.92, 1.0), "post": Color(0.86, 0.84, 1.0), "kurt": Color(0.98, 0.84, 0.56), "fritz": Color(1.0, 0.72, 0.68), "pips": Color(1.0, 0.80, 0.56), "oktavia": Color(0.86, 0.72, 1.0)}.get(who, PAPER) as Color))); _st.tween_property(_sub, "modulate:a", 1.0, 0.25)
	if who == "titel": return
	for i in clampi(t.length() / 7, 1, 7): get_tree().create_timer(i * 0.105 + randf() * 0.03).timeout.connect(func() -> void: if _sub.text == t: Sfx.play("blip2" if who == "n0l1" else "blip", -11 if who == "n0l1" else -13, 0.16, {"mira": 0.62, "kruemel": 1.45, "firlefanz": 0.80, "kasimir": 0.50, "mimi": 1.35, "blinkert": 0.72, "kopirr": 1.60, "register": 0.95, "jojo": 1.70, "ulla": 1.30, "nummer": 0.82, "koernchen": 1.05, "plumeau": 0.74, "kuno": 1.34, "bodo": 0.48, "lotte": 1.42, "lina": 1.30, "anton": 0.58, "daunela": 0.88, "wache": 0.66, "wache2": 0.60, "gluck": 1.36, "tonkrug": 1.02, "turbo": 0.90, "quack": 0.98, "perla": 1.12, "sardinen": 1.52, "post": 0.70, "kurt": 0.84, "fritz": 1.28, "pips": 1.64, "oktavia": 0.66}.get(who, 1.15)))
func black(k: float, sec: float) -> void:
	if _bt: _bt.kill()
	if sec <= 0.0: _black.modulate.a = k; return
	_bt = create_tween().set_ignore_time_scale(true); _bt.tween_property(_black, "modulate:a", k, sec).set_trans(Tween.TRANS_SINE)
## Dunkler Kreis um Nilo, waehrend die Feder ablaeuft
func focus(k: float, sec: float) -> void: var t := create_tween().set_ignore_time_scale(true); t.tween_property(_lens, "shader_parameter/dark", k, maxf(sec, 0.001)).set_trans(Tween.TRANS_SINE)
func hit_pulse() -> void: flash(Color(1.0, 0.30, 0.10), 0.35)
func flash(c: Color, sec: float) -> void: create_tween().tween_method(func(k: float) -> void: _lens.set_shader_parameter("pulse", Color(c, k)), 0.9, 0.0, sec)
## Namenstafel fuer den Boss
func card(a: String, b: String) -> void:
	if _card: _card.queue_free()
	_card = _full(); root.add_child(_card); root.move_child(_card, _black.get_index() - 1); var x := _label(a, f_big, 150, PAPER); _outline(x, 22); x.position = Vector2(100, root.size.y - 350); _card.add_child(x); var y := _label(b, f_hand, 46, Color(1.0, 0.78, 0.42)); _outline(y, 12); y.position = Vector2(108, root.size.y - 186); _card.add_child(y)
	_card.modulate.a = 0.0; _card.position.x = -60; var cd := _card; var t := create_tween(); t.set_parallel(); t.tween_property(cd, "modulate:a", 1.0, 0.18); t.tween_property(cd, "position:x", 0.0, 0.5).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT); t.chain().tween_interval(1.35); t.chain().tween_property(cd, "modulate:a", 0.0, 0.3); t.chain().tween_callback(func() -> void: if is_instance_valid(cd): cd.queue_free(); if _card == cd: _card = null)
func memory(i: int) -> void:
	_mem.texture = load("res://assets/memories/memory_%d.jpg" % (i + 1)); var h := root.size.y - 2 * 82 - 34; _mem.size = Vector2(h * 16.0 / 9.0, h); _mem.position = (root.size - _mem.size) / 2; _mem.pivot_offset = _mem.size / 2; _mem.rotation = [-0.018, 0.014, -0.010, 0.016, -0.014][i]; _mem.visible = true
	var m := _mem.material as ShaderMaterial; m.set_shader_parameter("reveal", 0.0); m.set_shader_parameter("zoom", 1.0); var t := create_tween().set_parallel(); t.tween_property(m, "shader_parameter/reveal", 1.0, 1.1); t.tween_property(m, "shader_parameter/zoom", 1.09, 14.0)
func memory_off() -> void: var t := create_tween(); t.tween_property(_mem.material, "shader_parameter/reveal", 0.0, 0.5); t.tween_callback(func() -> void: _mem.visible = false)
func iris_out(sec := 0.45) -> void: var t := create_tween(); t.tween_property(_iris.material, "shader_parameter/open", 0.0, sec).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN); await t.finished
func iris_in(sec := 0.6) -> void: create_tween().tween_property(_iris.material, "shader_parameter/open", 1.0, maxf(sec, 0.001)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

# ---------------------------------------------------------------- Titel, Pause, Ende
func _make_title() -> void:
	_title = _full(); root.add_child(_title); var a := _label("NILO", f_big, 230, PAPER); a.position = Vector2(96, 64); _outline(a, 26); _title.add_child(a)
	var b := _label("Das letzte Licht", f_hand, 62, Color(1.0, 0.78, 0.42)); b.position = Vector2(112, 302); _outline(b, 14); _title.add_child(b)
	_wahl = VBoxContainer.new(); _wahl.position = Vector2(114, 404); _wahl.add_theme_constant_override("separation", 10); _title.add_child(_wahl); _wahl.add_child(_btn("", func(_b: Button) -> void: starte(maxi(Game.neuester(), 1))))
	_wahl.add_child(_btn("Spielstände", func(_b: Button) -> void: blatt.oeffne("staende"))); _wahl.add_child(_btn("Einstellungen", func(_b: Button) -> void: blatt.oeffne("einstellungen")))
	if Game.desktop(): _wahl.add_child(_btn("Spiel beenden", func(_b: Button) -> void: get_tree().quit()))
	for wb: Button in _wahl.get_children(): wb.custom_minimum_size.x = 440
	_title.add_child(_version()); blatt = Titelblatt.new(); _title.add_child(blatt); blatt.bauen(self); _title.visible = false
## Oben steht der Stand, an dem zuletzt gespielt wurde
func titel_knoepfe() -> void:
	var n := Game.neuester(); (_wahl.get_child(0) as Button).text = "Neues Spiel" if n == 0 else "Weiterspielen (Spielstand %d)" % n
## Diesen Stand spielen; ist er leer, faengt dort ein neues Spiel an. Einmal gedrueckt reicht
func starte(i: int) -> void:
	if _gestartet or Game.state != Game.State.TITLE: return
	_gestartet = true; Game.waehle_stand(i); gewaehlt.emit("weiter" if Game.has_save else "neu")
var _gestartet := false
## Versionsnummer unten rechts. Wer oft genug darauf tippt, kommt ins Testmenue
func _version() -> Button:
	var b := Button.new(); b.name = "version"; b.text = "Version " + Game.VERSION; b.flat = true; b.focus_mode = Control.FOCUS_NONE; b.alignment = HORIZONTAL_ALIGNMENT_RIGHT; b.add_theme_font_override("font", f_hand); b.add_theme_font_size_override("font_size", 24); for k: String in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(k, Color(PAPER, 0.7))
	for k: String in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, StyleBoxEmpty.new())
	_outline(b, 8); b.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); b.offset_left = -250; b.offset_right = -36; b.offset_top = -76; b.offset_bottom = -10; b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS; b.pressed.connect(func() -> void: testmenue.tipp()); return b
func _nochmal(b: Button, frage: String, cb: Callable) -> void:
	if b.has_meta("ja"): b.remove_meta("ja"); cb.call(); return
	var alt := b.text; b.set_meta("ja", true); b.text = frage; await get_tree().create_timer(4.0).timeout
	if is_instance_valid(b) and b.has_meta("ja"): b.remove_meta("ja"); b.text = alt
func title(on: bool) -> void:
	var t := create_tween(); if on: _gestartet = false; titel_knoepfe(); if Game.device != "touch": _grab.call_deferred()
	_title.visible = true; _title.modulate.a = 0.0 if on else 1.0; t.tween_property(_title, "modulate:a", 1.0 if on else 0.0, 0.7); if not on: t.tween_callback(func() -> void: _title.visible = false)
func _btn(t: String, cb: Callable) -> Button:
	var b := Button.new(); b.text = t; b.set_meta("menu", true); b.focus_mode = Control.FOCUS_NONE if Game.device == "touch" else Control.FOCUS_ALL; b.custom_minimum_size = Vector2(520, 56 if Game.desktop() else 66); b.add_theme_font_override("font", f_hand); b.add_theme_font_size_override("font_size", 34); var s := StyleBoxFlat.new(); s.bg_color = PAPER; s.set_corner_radius_all(4); s.shadow_size = 4; s.shadow_offset = Vector2(2, 3); s.shadow_color = Color(0, 0, 0, 0.4); var h := s.duplicate(); h.bg_color = Color(1.0, 0.82, 0.5)
	b.add_theme_stylebox_override("normal", s); b.add_theme_stylebox_override("focus", h); b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", h); for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(k, INK)
	b.pressed.connect(func() -> void: Sfx.play("ui", -6); cb.call(b)); return b
func _make_pause() -> void:
	_pause = ColorRect.new(); _pause.color = Color(0.04, 0.05, 0.08, 0.72); _pause.set_anchors_preset(Control.PRESET_FULL_RECT); _pause.visible = false; root.add_child(_pause); var v := VBoxContainer.new(); v.set_anchors_preset(Control.PRESET_CENTER); v.grow_horizontal = Control.GROW_DIRECTION_BOTH; v.grow_vertical = Control.GROW_DIRECTION_BOTH; v.add_theme_constant_override("separation", 9); _pause.add_child(v); _menu = v
	var h := _label("PAUSE", f_big, 74, PAPER); h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(h); _ziel_l = _label("", f_hand, 31, Color(1.0, 0.82, 0.5)); _ziel_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _ziel_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _ziel_l.custom_minimum_size.x = 520; v.add_child(_ziel_l); _lost = _label("", f_hand, 28, Color(1.0, 0.78, 0.42)); _lost.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _lost.visible = false; v.add_child(_lost); _first = _btn("Weiter", func(_b: Button) -> void: toggle_pause()); v.add_child(_first)
	_einst = Einstellungen.new(); _einst.bauen(self); v.add_child(_einst)
	v.add_child(_btn("Zum Titelbild", func(_b: Button) -> void: zum_titel()))
	if Game.desktop(): v.add_child(_btn("Spiel beenden", func(_b: Button) -> void: get_tree().quit()))
	# Steuerung neben dem Menue
	_legend = PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = PAPER; sb.set_corner_radius_all(3); sb.set_content_margin_all(24); sb.shadow_color = Color(0, 0, 0, 0.35); sb.shadow_size = 9; sb.shadow_offset = Vector2(3, 5); _legend.add_theme_stylebox_override("panel", sb); _legend.set_anchors_preset(Control.PRESET_CENTER); _legend.offset_left = 282; _legend.grow_vertical = Control.GROW_DIRECTION_BOTH; _legend.rotation = 0.012; _pause.add_child(_legend)
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 18); g.add_theme_constant_override("v_separation", 12); _legend.add_child(g)
	for w: Array in LEGEND: var k := PadText.new().setup(f_hand, 30, Color(0.62, 0.20, 0.10), HORIZONTAL_ALIGNMENT_CENTER); k.size_flags_vertical = Control.SIZE_SHRINK_CENTER; _legend_l.append(k); g.add_child(k); var x := _label(w[1], f_hand, 28, INK); g.add_child(x)
	_foot = PadText.new().setup(f_hand, 30, PAPER, HORIZONTAL_ALIGNMENT_CENTER); _foot.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); _foot.grow_horizontal = Control.GROW_DIRECTION_BEGIN; _foot.grow_vertical = Control.GROW_DIRECTION_BEGIN; _foot.offset_right = -40; _foot.offset_bottom = -26; _foot.offset_left = -40; _foot.offset_top = -26; _outline(_foot, 10); _pause.add_child(_foot); var ve := _version(); ve.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); ve.offset_left = 36; ve.offset_right = 250; ve.offset_top = -76; ve.offset_bottom = -10; ve.alignment = HORIZONTAL_ALIGNMENT_LEFT; _pause.add_child(ve)
func toggle_pause() -> void:
	var on := not get_tree().paused; if on: pad.release_all(); _ziel_l.text = Ziele.lang(); _ziel_l.visible = _ziel_l.text != ""
	_lost.visible = false; get_tree().paused = on; _pause.visible = on; Game.state = Game.State.PAUSE if on else Game.State.PLAY; Sfx.hover(false); Game.entprelle(); if on: refresh_texts()
	_back = false; if Game.device == "pad": _first.grab_focus()
var _first: Button
var testmenue: Testmenue
## Zurueck zum Titelbild. Gespeichert wird vorher, auch auf dem Teststand; der endet hier
func zum_titel() -> void:
	if Game.intro_done: Game.save_game()
	black(1.0, 0.0); await get_tree().process_frame; await get_tree().process_frame; Testmenue.ende(); Game.waehle_stand(Game.stand); Game.sprung("insel", "")
func _make_fahrt() -> void: _fahrt = Ladebild.new(); _fahrt.visible = false; root.add_child(_fahrt)
