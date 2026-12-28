class_name Hud
extends CanvasLayer
## Anzeige, Untertitel, Erinnerungsbilder, Blenden, Titel, Pause und Abspann.

signal tapped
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
var _sym: Button
var _back := false
var _end: Control
var _boss_ui: Control
var _boss_hp := 0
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
	var pb := Button.new(); pb.text = "II"; pb.flat = true; pb.focus_mode = Control.FOCUS_NONE; pb.add_theme_font_override("font", f_big); pb.add_theme_font_size_override("font_size", 44); pb.add_theme_color_override("font_color", PAPER); pb.add_theme_constant_override("outline_size", 10); pb.add_theme_color_override("font_outline_color", INK); pb.set_anchors_preset(Control.PRESET_TOP_RIGHT); pb.offset_left = -120; pb.offset_right = -30; pb.offset_top = 20; pb.offset_bottom = 90; pb.pressed.connect(toggle_pause); _play_ui.add_child(pb)
	_boss_ui = Control.new(); _boss_ui.set_anchors_preset(Control.PRESET_CENTER_TOP); _boss_ui.draw.connect(_draw_boss); _boss_ui.visible = false; _play_ui.add_child(_boss_ui)
	# Notizzettel fuer Hinweise
	_note = PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = PAPER; sb.set_corner_radius_all(3); sb.content_margin_left = 30; sb.content_margin_right = 30; sb.content_margin_top = 16; sb.content_margin_bottom = 18; sb.shadow_color = Color(0, 0, 0, 0.35); sb.shadow_size = 9; sb.shadow_offset = Vector2(3, 5); _note.add_theme_stylebox_override("panel", sb)
	_note_l = PadText.new().setup(f_hand, 33, INK, HORIZONTAL_ALIGNMENT_CENTER); _note.add_child(_note_l); _note.rotation = -0.012; _note.mouse_filter = Control.MOUSE_FILTER_IGNORE; _note.modulate.a = 0; root.add_child(_note)
	_mem = TextureRect.new(); _mem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _mem.stretch_mode = TextureRect.STRETCH_SCALE; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/memory.gdshader"); sm.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); _mem.material = sm; _mem.visible = false; _mem.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(_mem)
	for i in 2: var b := ColorRect.new(); b.color = Color(0.02, 0.022, 0.03); b.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.set_anchors_preset(Control.PRESET_TOP_WIDE if i == 0 else Control.PRESET_BOTTOM_WIDE); root.add_child(b); _bars.append(b)
	_sub = _label("", f_hand, 40, PAPER); _sub.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); _sub.offset_top = -80; _sub.offset_bottom = -6; _sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; _outline(_sub, 12); root.add_child(_sub)
	_skip = PadText.new().setup(f_hand, 26, Color(PAPER, 0.75), HORIZONTAL_ALIGNMENT_RIGHT); _skip.set_anchors_preset(Control.PRESET_TOP_RIGHT); _skip.offset_left = -520; _skip.offset_top = 18; _skip.offset_right = -36; _skip.visible = false; root.add_child(_skip)
	_iris = ColorRect.new(); _iris.set_anchors_preset(Control.PRESET_FULL_RECT); _iris.mouse_filter = Control.MOUSE_FILTER_IGNORE; var im := ShaderMaterial.new(); im.shader = load("res://shaders/iris.gdshader"); im.set_shader_parameter("open", 1.0); _iris.material = im; root.add_child(_iris)
	_black = ColorRect.new(); _black.color = Color(0.012, 0.014, 0.022); _black.modulate.a = 0.0; _black.set_anchors_preset(Control.PRESET_FULL_RECT); _black.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(_black)
	_make_title(); _make_pause(); _make_end()
	Game.changed.connect(_refresh); Game.hint.connect(note); _refresh(); refresh_texts()

func refresh_texts() -> void:
	if _legend == null: return
	(_title.get_node("tap") as PadText).put(Game.tx(TAP)); if _skip.visible: _skip.put(Game.tx(SKIP))
	if _note.modulate.a > 0.5: _note_l.put(Game.tx(_note_raw)); _note.reset_size(); _note.position.x = (root.size.x - _note.size.x) / 2
	var touch := Game.device == "touch"; _legend.visible = not touch; _foot.visible = Game.device == "pad"; _foot.put("{ok} Auswählen     {back} Zurück")
	for i in LEGEND.size(): _legend_l[i].add_theme_font_size_override("normal_font_size", 38 if Game.device == "pad" else 30); _legend_l[i].put(Game.tx("|" + LEGEND[i][0]))
	_sym.visible = Game.device == "pad" or Input.get_connected_joypads().size() > 0; _sym.text = _sym_text()
	for b: Button in root.find_children("*", "Button", true, false): if b.has_meta("menu"): b.focus_mode = Control.FOCUS_NONE if touch else Control.FOCUS_ALL
	if Game.device == "pad": _grab()
const TAP := "Tippen, um zu starten|Leertaste drücken|{ok} drücken"
const SKIP := "Nochmal tippen zum Überspringen|Nochmal klicken zum Überspringen|Nochmal {ok} zum Überspringen"
const LEGEND := [["WASD|{ls}", "Laufen"], ["Maus|{rs}", "Umschauen"], ["Leertaste|{jump}", "Springen, in der Luft schweben"], ["Linksklick|{throw}", "Funke werfen"], ["Rechtsklick|{pound}", "Rutschen, in der Luft stampfen"], ["Esc|{pause}", "Pause"]]
func _sym_text() -> String: return "Tastensymbole: " + (Pads.NAMES[Game.pad_pick] if Game.pad_pick != "" else "Automatisch (%s)" % Pads.NAMES[Game.pad_kind])
## Gamepad und Pfeiltasten brauchen immer einen ausgewaehlten Knopf
func _grab() -> void:
	var f := root.get_viewport().gui_get_focus_owner(); if f and f.is_visible_in_tree(): return
	if _pause.visible: _first.grab_focus()
	elif _end.visible: for b: Button in _end.find_children("*", "Button", true, false): b.grab_focus()
func pad_lost() -> void: _lost.text = "Der Controller ist weg. " + ("Mit Tastatur und Maus geht es auch weiter." if Game.desktop() else "Tippen geht aber auch."); _lost.visible = true
func _full() -> Control: var c := Control.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; return c
func _label(t: String, f: Font, s: int, c: Color) -> Label: var l := Label.new(); l.text = t; l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", s); l.add_theme_color_override("font_color", c); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; return l
func _outline(l: Control, n: int) -> void: l.add_theme_constant_override("outline_size", n); l.add_theme_color_override("font_outline_color", Color(INK, 0.85))

func _process(dt: float) -> void:
	_pulse = maxf(0, _pulse - dt * 4.0); _count.scale = Vector2.ONE * (1.0 + _pulse * 0.25); _status.queue_redraw()
	_play_ui.modulate.a = move_toward(_play_ui.modulate.a, 1.0 if Game.state == Game.State.PLAY and not (Game.player and Game.player._dead) else 0.0, dt * 4.0); _play_ui.visible = _play_ui.modulate.a > 0.01
	for m: ShaderMaterial in [_iris.material, _lens]: m.set_shader_parameter("aspect", root.size.x / maxf(root.size.y, 1.0))
	if _title.visible: (_title.get_node("tap") as PadText).modulate.a = 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.004)
func _unhandled_input(e: InputEvent) -> void:
	if (e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.pressed and Game.desktop()) or ((e.is_action_pressed("jump") or e.is_action_pressed("ui_accept")) and not e.is_echo()): tapped.emit()
	if e.is_action_pressed("pause") and Game.state in [Game.State.PLAY, Game.State.PAUSE]: toggle_pause()
	elif get_tree().paused and (e.is_action_pressed("ui_down") or e.is_action_pressed("ui_up")): _grab()
	if e is InputEventJoypadButton and e.is_action("ui_cancel"):      # erst beim Loslassen, sonst rutscht Nilo sofort los
		if not e.pressed and _back and get_tree().paused: toggle_pause()
		_back = e.pressed and get_tree().paused
func _notification(w: int) -> void:
	if w == NOTIFICATION_WM_GO_BACK_REQUEST or w == NOTIFICATION_APPLICATION_PAUSED:
		if Game.state == Game.State.PLAY: toggle_pause()

# ---------------------------------------------------------------- Spielanzeige
func _refresh() -> void: if _count.text != str(Game.buttons): _pulse = 1.0; _count.text = str(Game.buttons)
func _draw_status() -> void:
	var hp := Game.player.hp if Game.player else 3; var t := Time.get_ticks_msec() * 0.001
	for i in 3:                                                    # Flammen = Lebensenergie
		var c := Vector2(20 + i * 50, 26); var on := i < hp
		for k in 2:
			var s := (1.0 if k == 0 else 0.55); var p: PackedVector2Array = []
			for j in 20: var a := TAU * j / 20.0; var up := maxf(cos(a), 0.0); p.append(c + Vector2(sin(a) * 15.0 * (1.0 - 0.45 * up) + (sin(t * 7 + i) * 3.0 * up if on else 0.0), -cos(a) * (27.0 if cos(a) > 0 else 16.0)) * s + Vector2(0, 7 * (1 - s)))
			draw_poly(_status, p, (Color(0.95, 0.45, 0.12) if k == 0 else Color(1.0, 0.85, 0.45)) if on else Color(0.1, 0.1, 0.13, 0.6 if k == 0 else 0.0))
	var b := Vector2(182, 26); _status.draw_circle(b, 23, INK, true, -1, true); _status.draw_circle(b, 20, Color(0.95, 0.66, 0.2), true, -1, true); _status.draw_arc(b, 14.5, 0, TAU, 32, Color(0.6, 0.36, 0.08), 2.5, true)
	for q in 4: _status.draw_circle(b + Vector2(5, 5).rotated(q * PI / 2), 2.8, INK, true, -1, true)
	for i in 5: var p := Vector2(12 + i * 36, 82); _status.draw_circle(p, 13, Color(INK, 0.55), true, -1, true); if Game.items[i]: _status.draw_circle(p, 10, [Color(0.75, 0.16, 0.1), Color(0.75, 0.16, 0.1), Color(0.16, 0.36, 0.56), PAPER, Color(0.85, 0.5, 0.12)][i], true, -1, true)
func draw_poly(c: Control, p: PackedVector2Array, col: Color) -> void: if col.a > 0.01: c.draw_colored_polygon(p, col)
func boss(on: bool, hp: int) -> void: _boss_hp = hp; _boss_ui.visible = on; _boss_ui.queue_redraw()
func _draw_boss() -> void:
	var w := f_big.get_string_size("BOMMEL", HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x; _boss_ui.draw_string_outline(f_big, Vector2(-w / 2, 62), "BOMMEL", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, 10, INK); _boss_ui.draw_string(f_big, Vector2(-w / 2, 62), "BOMMEL", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, PAPER)
	for i in 3: var c := Vector2((i - 1) * 46, 92); _boss_ui.draw_circle(c, 17, INK, true, -1, true); _boss_ui.draw_circle(c, 13, Color(0.75, 0.13, 0.08) if i < _boss_hp else Color(0.3, 0.3, 0.32), true, -1, true)
func note(t: String) -> void:
	if _nt: _nt.kill()
	if t == "": _note_raw = ""; _nt = create_tween(); _nt.tween_property(_note, "modulate:a", 0.0, 0.25); return
	_note_raw = t; _note_l.put(Game.tx(t)); _note.reset_size(); await get_tree().process_frame
	if _note_raw != t: return                       # inzwischen weitergelaufen
	_nt = create_tween().set_parallel(); var y := root.size.y - _note.size.y - 44; _note.position = Vector2((root.size.x - _note.size.x) / 2, y + 24); _nt.tween_property(_note, "modulate:a", 1.0, 0.2); _nt.tween_property(_note, "position:y", y, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# ---------------------------------------------------------------- Kino
func bars(on: bool, slow := false) -> void:
	note(""); var t := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT if slow else Tween.EASE_OUT); var h := 82.0 if on else 0.0; t.tween_property(_bars[0], "offset_bottom", h, 1.2 if slow else 0.6); t.tween_property(_bars[1], "offset_top", -h, 1.2 if slow else 0.6); _skip.visible = false; if not on: say("")
func skip_hint() -> void: _skip.put(Game.tx(SKIP)); _skip.visible = true; _skip.modulate.a = 1.0; var t := create_tween(); t.tween_interval(1.8); t.tween_property(_skip, "modulate:a", 0.0, 0.6)
## Untertitel. who: nilo, mira oder titel (Name eines Fundstuecks)
func say(t: String, who := "nilo") -> void:
	if _st: _st.kill()
	_st = create_tween()
	if t == "": _st.tween_property(_sub, "modulate:a", 0.0, 0.22); return
	_sub.text = t; _sub.modulate.a = 0.0; _sub.add_theme_color_override("font_color", Color(1.0, 0.80, 0.50) if who == "titel" else (Color(0.80, 0.90, 1.0) if who == "mira" else PAPER)); _st.tween_property(_sub, "modulate:a", 1.0, 0.25)
	if who == "titel": return
	for i in clampi(t.length() / 7, 1, 7): get_tree().create_timer(i * 0.105 + randf() * 0.03).timeout.connect(func() -> void: if _sub.text == t: Sfx.play("blip", -13, 0.16, 1.15 if who == "nilo" else 0.62))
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
	_title = _full(); root.add_child(_title); var a := _label("NILO", f_big, 230, PAPER); a.position = Vector2(96, 150); _outline(a, 26); _title.add_child(a)
	var b := _label("Das letzte Licht", f_hand, 62, Color(1.0, 0.78, 0.42)); b.position = Vector2(112, 388); _outline(b, 14); _title.add_child(b)
	var c := PadText.new().setup(f_hand, 38, PAPER); c.put(Game.tx(TAP)); c.name = "tap"; c.position = Vector2(114, 520); _outline(c, 12); _title.add_child(c)
	var v := _label("Prototyp " + Game.VERSION, f_hand, 24, Color(PAPER, 0.7)); v.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); v.offset_left = -190; v.offset_top = -52; _outline(v, 8); _title.add_child(v); _title.visible = false
func title(on: bool) -> void: var t := create_tween(); _title.visible = true; _title.modulate.a = 0.0 if on else 1.0; t.tween_property(_title, "modulate:a", 1.0 if on else 0.0, 0.7); if not on: t.tween_callback(func() -> void: _title.visible = false)
func _btn(t: String, cb: Callable) -> Button:
	var b := Button.new(); b.text = t; b.set_meta("menu", true); b.focus_mode = Control.FOCUS_NONE if Game.device == "touch" else Control.FOCUS_ALL; b.custom_minimum_size = Vector2(520, 56 if Game.desktop() else 66); b.add_theme_font_override("font", f_hand); b.add_theme_font_size_override("font_size", 34); var s := StyleBoxFlat.new(); s.bg_color = PAPER; s.set_corner_radius_all(4); s.shadow_size = 4; s.shadow_offset = Vector2(2, 3); s.shadow_color = Color(0, 0, 0, 0.4); var h := s.duplicate(); h.bg_color = Color(1.0, 0.82, 0.5)
	b.add_theme_stylebox_override("normal", s); b.add_theme_stylebox_override("focus", h); b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", h); for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(k, INK)
	b.pressed.connect(func() -> void: Sfx.play("ui", -6); cb.call(b)); return b
func _make_pause() -> void:
	_pause = ColorRect.new(); _pause.color = Color(0.04, 0.05, 0.08, 0.72); _pause.set_anchors_preset(Control.PRESET_FULL_RECT); _pause.visible = false; root.add_child(_pause); var v := VBoxContainer.new(); v.set_anchors_preset(Control.PRESET_CENTER); v.grow_horizontal = Control.GROW_DIRECTION_BOTH; v.grow_vertical = Control.GROW_DIRECTION_BOTH; v.add_theme_constant_override("separation", 9); _pause.add_child(v); _menu = v
	var h := _label("PAUSE", f_big, 74, PAPER); h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(h); _lost = _label("", f_hand, 28, Color(1.0, 0.78, 0.42)); _lost.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _lost.visible = false; v.add_child(_lost); _first = _btn("Weiter", func(_b: Button) -> void: toggle_pause()); v.add_child(_first)
	var q := func() -> String: return "Grafik: " + ("Automatisch" if Game.auto_quality else ["Niedrig", "Mittel", "Hoch", "Ultra"][Game.quality])
	v.add_child(_btn(q.call(), func(b: Button) -> void:
		if Game.auto_quality: Game.auto_quality = false; Game.quality = 0
		elif Game.quality < Game.q_max(): Game.quality += 1
		else: Game.auto_quality = true
		Game.apply_quality(); b.text = q.call(); Game.save_settings()))
	v.add_child(_btn("Kamera-Tempo: %d %%" % roundi(Game.sens * 100), func(b: Button) -> void: Game.sens = 0.6 if Game.sens > 1.7 else Game.sens + 0.2; b.text = "Kamera-Tempo: %d %%" % roundi(Game.sens * 100); Game.save_settings()))
	v.add_child(_btn("Kamera hoch/runter: " + ("umgekehrt" if Game.invert_y else "normal"), func(b: Button) -> void: Game.invert_y = not Game.invert_y; b.text = "Kamera hoch/runter: " + ("umgekehrt" if Game.invert_y else "normal"); Game.save_settings()))
	if Game.desktop(): v.add_child(_btn("Vollbild: " + ("an" if Game.fullscreen else "aus"), func(b: Button) -> void: Game.set_fullscreen(not Game.fullscreen); b.text = "Vollbild: " + ("an" if Game.fullscreen else "aus"); Game.save_settings()))
	v.add_child(_btn("Vibration: " + ("an" if Game.haptics else "aus"), func(b: Button) -> void: Game.haptics = not Game.haptics; b.text = "Vibration: " + ("an" if Game.haptics else "aus"); Game.save_settings()))
	_sym = _btn("", func(_b: Button) -> void: Game.pad_pick = {"": "xbox", "xbox": "ps", "ps": "nintendo", "nintendo": ""}[Game.pad_pick]; Game.pick_pad(); _sym.text = _sym_text(); Game.save_settings()); v.add_child(_sym)
	v.add_child(_btn("Neu anfangen", func(_b: Button) -> void: _restart()))
	if Game.desktop(): v.add_child(_btn("Spiel beenden", func(_b: Button) -> void: get_tree().quit()))
	# Steuerung neben dem Menue
	_legend = PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = PAPER; sb.set_corner_radius_all(3); sb.set_content_margin_all(24); sb.shadow_color = Color(0, 0, 0, 0.35); sb.shadow_size = 9; sb.shadow_offset = Vector2(3, 5); _legend.add_theme_stylebox_override("panel", sb); _legend.set_anchors_preset(Control.PRESET_CENTER); _legend.offset_left = 306; _legend.grow_vertical = Control.GROW_DIRECTION_BOTH; _legend.rotation = 0.012; _pause.add_child(_legend)
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 18); g.add_theme_constant_override("v_separation", 12); _legend.add_child(g)
	for w: Array in LEGEND: var k := PadText.new().setup(f_hand, 30, Color(0.62, 0.20, 0.10), HORIZONTAL_ALIGNMENT_CENTER); k.size_flags_vertical = Control.SIZE_SHRINK_CENTER; _legend_l.append(k); g.add_child(k); var x := _label(w[1], f_hand, 28, INK); g.add_child(x)
	_foot = PadText.new().setup(f_hand, 30, PAPER, HORIZONTAL_ALIGNMENT_CENTER); _foot.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); _foot.grow_horizontal = Control.GROW_DIRECTION_BEGIN; _foot.grow_vertical = Control.GROW_DIRECTION_BEGIN; _foot.offset_right = -40; _foot.offset_bottom = -26; _foot.offset_left = -40; _foot.offset_top = -26; _outline(_foot, 10); _pause.add_child(_foot)
func toggle_pause() -> void:
	var on := not get_tree().paused; if on: pad.release_all()
	_lost.visible = false; get_tree().paused = on; _pause.visible = on; Game.state = Game.State.PAUSE if on else Game.State.PLAY; Sfx.hover(false); if on: refresh_texts(); _back = false; if Game.device == "pad": _first.grab_focus()
var _first: Button
func _restart() -> void: get_tree().paused = false; Engine.time_scale = 1.0; Sfx.music("", 0.3); Game.reset_run(); Game.buttons_total = 0; Game.state = Game.State.TITLE; get_tree().reload_current_scene()
func _make_end() -> void:
	_end = _full(); _end.visible = false; root.add_child(_end); var v := VBoxContainer.new(); v.name = "v"; v.set_anchors_preset(Control.PRESET_CENTER); v.grow_horizontal = Control.GROW_DIRECTION_BOTH; v.grow_vertical = Control.GROW_DIRECTION_BOTH; v.add_theme_constant_override("separation", 14); _end.add_child(v)
func ending_card() -> void:
	if _end.visible: return
	var v := _end.get_node("v"); var a := _label("Fortsetzung folgt", f_big, 88, PAPER); _outline(a, 18); v.add_child(a); var m := int(Game.play_time) / 60; var s := int(Game.play_time) % 60
	var b := _label("%d von %d Knöpfen   ·   %d von 5 Fundstücken   ·   %d:%02d Minuten" % [mini(Game.buttons, Game.buttons_total), Game.buttons_total, Game.item_count(), m, s], f_hand, 36, PAPER); _outline(b, 12); v.add_child(b)
	if Game.item_count() < 5: var c := _label("Ein paar von Miras Sachen liegen noch auf den Inseln.", f_hand, 32, Color(1.0, 0.78, 0.42)); _outline(c, 10); v.add_child(c)
	for l in v.get_children(): (l as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var bt := _btn("Noch mal spielen", func(_b: Button) -> void: _restart()); bt.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(bt); _end.visible = true; _end.modulate.a = 0; create_tween().tween_property(_end, "modulate:a", 1.0, 1.2); if Game.device == "pad": bt.grab_focus()
