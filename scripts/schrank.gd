class_name Schrank
extends Control
## Kleiderschrank, geht ueber die Karte auf: Huete und Bemalungen ansehen, an- und ausziehen. Neue Stuecke aus Kleider.WAREN erscheinen von selbst.
const FAECHER := [["hut", "Hüte"], ["farbe", "Bemalungen"]]
const REIHE := 4
const GOLD := Color(1.0, 0.82, 0.5)
var karte: Karte
var _rahmen: SubViewportContainer
var _vp: SubViewport
var _nilo: Node3D
var _zeug: Array[Node3D] = []
var _dreh := 0.3
var _schwung := 0.0
var _t := 0.0
var _name: Label
var _text: Label
var _scroll: ScrollContainer
var _regal: VBoxContainer
var _karten: Array[Button] = []
var _fuss: PadText
var _zurueck: Button

func bauen(k: Karte) -> void:
	karte = k; var hud := k.hud; set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_STOP; visible = false
	_rahmen = SubViewportContainer.new(); _rahmen.stretch = true; _rahmen.set_anchors_preset(PRESET_FULL_RECT); _rahmen.mouse_filter = MOUSE_FILTER_IGNORE; add_child(_rahmen)
	var z := PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = Hud.PAPER; sb.set_corner_radius_all(3); sb.content_margin_left = 28; sb.content_margin_right = 24; sb.content_margin_top = 16; sb.content_margin_bottom = 16; sb.shadow_color = Color(0, 0, 0, 0.45); sb.shadow_size = 14; sb.shadow_offset = Vector2(4, 6); z.add_theme_stylebox_override("panel", sb); z.set_anchors_preset(PRESET_RIGHT_WIDE); z.offset_left = -726; z.offset_right = -36; z.offset_top = 26; z.offset_bottom = -66; add_child(z)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); z.add_child(v); v.add_child(hud._label("Kleiderschrank", hud.f_big, 50, Hud.INK))
	_scroll = ScrollContainer.new(); _scroll.size_flags_vertical = SIZE_EXPAND_FILL; _scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; _scroll.follow_focus = true; v.add_child(_scroll)
	_regal = VBoxContainer.new(); _regal.size_flags_horizontal = SIZE_EXPAND_FILL; _regal.add_theme_constant_override("separation", 8); _scroll.add_child(_regal)
	_name = hud._label("", hud.f_big, 32, Hud.INK); v.add_child(_name); _text = hud._label("", hud.f_hand, 27, Karte.ROT); _text.custom_minimum_size = Vector2(620, 74); _text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(_text)
	_fuss = PadText.new().setup(hud.f_hand, 28, Hud.PAPER, HORIZONTAL_ALIGNMENT_RIGHT); _fuss.set_anchors_preset(PRESET_BOTTOM_RIGHT); _fuss.offset_left = -900; _fuss.offset_right = -40; _fuss.offset_top = -52; _fuss.offset_bottom = -10; hud._outline(_fuss, 10); add_child(_fuss)
	_zurueck = hud._btn("Zurück", func(_b: Button) -> void: schliesse()); _zurueck.custom_minimum_size = Vector2(130, 50); _zurueck.focus_mode = FOCUS_NONE; _zurueck.remove_meta("menu"); _zurueck.position = Vector2(24, 18); add_child(_zurueck)

func oeffne() -> void:
	if visible: return
	for c in karte.get_children(): if c != self: (c as Control).visible = false
	visible = true; _dreh = 0.3; _schwung = 0.0; _t = 0.0; _buehne(); _faecher(); _sag(""); _texte(); Sfx.play("karte", -5, 0.0, 0.85); modulate.a = 0.0; create_tween().tween_property(self, "modulate:a", 1.0, 0.2)
	await get_tree().process_frame; if visible and Game.device != "touch" and not _karten.is_empty(): _karten[0].grab_focus()
func schliesse() -> void:
	if not visible: return
	visible = false; Game.save_game(); _raeum(); Sfx.play("karte", -8, 0.0, 1.1)
	for c in karte.get_children(): if c != self: (c as Control).visible = true
	karte._fuelle()
func _raeum() -> void:
	_zeug.clear(); _nilo = null; _karten.clear(); if _vp: _rahmen.remove_child(_vp); _vp.queue_free(); _vp = null
	for c in _regal.get_children(): _regal.remove_child(c); c.queue_free()

# ---------------------------------------------------------------- Ansicht
func _licht(vp: Node, d: Vector3, c: Color, e: float, schatten := false) -> void:
	var l := DirectionalLight3D.new(); l.light_color = c; l.light_energy = e; l.light_specular = 0.35; l.shadow_enabled = schatten; l.directional_shadow_max_distance = 12.0; l.shadow_blur = 1.6; vp.add_child(l); l.basis = Basis.looking_at(-d.normalized())
func _buehne() -> void:
	_vp = SubViewport.new(); _vp.own_world_3d = true; _vp.msaa_3d = Viewport.MSAA_4X if Look.plus() else Viewport.MSAA_2X; _vp.handle_input_locally = false; _rahmen.add_child(_vp)
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.05, 0.035, 0.04); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(1.0, 0.84, 0.72); e.ambient_light_energy = 0.42; e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.tonemap_exposure = 1.15; e.glow_enabled = true; e.glow_intensity = 0.5; e.glow_bloom = 0.03
	var um := Game.level.get_node_or_null("Umgebung") as WorldEnvironment
	if um and um.environment.sky: e.sky = um.environment.sky; e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY        # Blech und Messing brauchen etwas zum Spiegeln
	if Look.plus(): e.ssao_enabled = true; e.ssao_intensity = 1.6
	we.environment = e; _vp.add_child(we); _licht(_vp, Vector3(-0.7, 0.9, 1.0), Color(1.0, 0.86, 0.68), 1.25, true); _licht(_vp, Vector3(1.0, 0.3, 0.6), Color(0.62, 0.74, 1.0), 0.28)
	_vp.add_child(Ent.glb("kleiderschrank")); _nilo = Ent.glb("nilo"); _nilo.position.y = 0.42; _vp.add_child(_nilo); var a := _nilo.find_child("AnimationPlayer", true, false) as AnimationPlayer; if a: a.play("idle")
	var g := OmniLight3D.new(); g.position = Vector3(0, 0.95, 0.25); g.light_color = Color(1.0, 0.66, 0.32); g.omni_range = 3.4; g.light_energy = 0.8; _nilo.add_child(g)
	var c := Camera3D.new(); c.fov = 31; _vp.add_child(c); c.look_at_from_position(Vector3(0.95, 1.75, 5.1), Vector3(0.95, 1.22, 0)); c.current = true; _zeug = Kleider.anlegen(_nilo, Game.hut, Game.farbe, _zeug)
## Bildchen eines Stuecks: einmal gerendert, reicht fuer immer
func _bild(id: String) -> SubViewportContainer:
	var r := SubViewportContainer.new(); r.stretch = true; r.mouse_filter = MOUSE_FILTER_IGNORE; r.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 6)
	var vp := SubViewport.new(); vp.own_world_3d = true; vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE; r.add_child(vp)
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_CLEAR_COLOR; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(1.0, 0.92, 0.86); e.ambient_light_energy = 0.75; we.environment = e; vp.add_child(we); _licht(vp, Vector3(-0.7, 0.9, 1.0), Color(1.0, 0.92, 0.82), 1.7); _licht(vp, Vector3(1.0, 0.5, -0.5), Color(0.8, 0.88, 1.0), 1.2)
	var m := Ent.glb(Kleider.schau(id)); vp.add_child(m); var b := AABB(); var erst := true
	for q: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false): var k := (m.global_transform.affine_inverse() * q.global_transform) * q.get_aabb() if q.is_inside_tree() else q.transform * q.get_aabb(); b = k if erst else b.merge(k); erst = false
	var c := Camera3D.new(); c.fov = 24; vp.add_child(c); var s := b.size.length() * 0.5; c.look_at_from_position(b.get_center() + Vector3(0.30, 0.34, 1.0).normalized() * s / sin(deg_to_rad(12.0)) * 0.92, b.get_center()); c.current = true; return r
func _faecher() -> void:
	for f: Array in FAECHER:
		_regal.add_child(karte.hud._label(f[1], karte.hud.f_big, 34, Color(0.62, 0.20, 0.10))); var g := GridContainer.new(); g.columns = REIHE; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 12); _regal.add_child(g); var ids := Kleider.alle(f[0])
		for id: String in ids:
			var b := karte.hud._btn("", func(_b: Button) -> void: _nimm(id)); b.remove_meta("menu"); b.focus_mode = FOCUS_NONE if Game.device == "touch" else FOCUS_ALL; b.custom_minimum_size = Vector2(146, 146); b.set_meta("id", id); b.add_child(_bild(id)); if id not in Game.kleider: (b.get_child(0) as Control).modulate = Color(0.16, 0.13, 0.13, 0.55)      # noch nicht gekauft: nur der Umriss
			var o := Control.new(); o.set_anchors_and_offsets_preset(PRESET_FULL_RECT); o.mouse_filter = MOUSE_FILTER_IGNORE; o.draw.connect(_rand.bind(o, b, id)); b.add_child(o); var hin := func() -> void: _sag(id)
			b.focus_entered.connect(hin); b.mouse_entered.connect(hin); b.focus_entered.connect(o.queue_redraw); b.focus_exited.connect(o.queue_redraw); g.add_child(b); _karten.append(b)
		for i in (REIHE - ids.size() % REIHE) % REIHE:                      # freie Haken, da passt noch was hin
			var l := Control.new(); l.custom_minimum_size = Vector2(146, 146); l.mouse_filter = MOUSE_FILTER_IGNORE; l.draw.connect(func() -> void: for q in 22: l.draw_arc(Vector2(73, 73), 40, q * TAU / 22, (q + 0.55) * TAU / 22, 4, Color(0.62, 0.55, 0.43, 0.7), 2.5, true)); g.add_child(l)
	_farben(); for i in 6: await get_tree().process_frame
	for b in _karten: if is_instance_valid(b): (b.get_child(0).get_child(0) as SubViewport).render_target_update_mode = SubViewport.UPDATE_DISABLED      # steht still, einmal malen reicht
func _rand(o: Control, b: Button, id: String) -> void:
	if Game.traegt(id):                                                     # Haekchen von Hand
		var q := Vector2(122, 24); o.draw_circle(q, 17, Karte.ROT, true, -1, true); o.draw_polyline(PackedVector2Array([q + Vector2(-8, 0), q + Vector2(-2, 7), q + Vector2(9, -8)]), Hud.PAPER, 4.5, true)
	if id not in Game.kleider: o.draw_string(karte.hud.f_big, Vector2(0, 92), "?", HORIZONTAL_ALIGNMENT_CENTER, 146, 58, Hud.PAPER)
	if b.has_focus(): o.draw_rect(Rect2(1, 1, 144, 144), Hud.INK, false, 3.5)
func _farben() -> void:
	for b in _karten:
		for k in ["normal", "hover", "focus", "pressed"]: var s := b.get_theme_stylebox(k) as StyleBoxFlat; s.shadow_size = 0; s.bg_color = GOLD if Game.traegt(b.get_meta("id")) else (Color(0.86, 0.80, 0.67) if k == "normal" else Color(0.91, 0.84, 0.68))
		(b.get_child(1) as Control).queue_redraw()
func _sag(id: String) -> void:
	if id == "": _name.text = ""; _text.text = "Antippen zum An- und Ausziehen." if Game.device == "touch" else ("Noch hängt hier nichts von dir." if Game.kleider.is_empty() else ""); return
	var w: Dictionary = Kleider.WAREN[id]; if id not in Game.kleider: _name.text = "???"; _text.text = "%s: %s für %d Knöpfe." % [Game.WELTEN[w.welt].name, w.wo, w.preis]; return
	_name.text = w.name + ("  (an)" if Game.traegt(id) else ""); _text.text = w.dazu
func _nimm(id: String) -> void:
	_sag(id); if id not in Game.kleider: Sfx.play("tick", -2, 0.0, 0.7); return
	Game.trage(id); _zeug = Kleider.anlegen(_nilo, Game.hut, Game.farbe, _zeug); _farben(); _sag(id); Sfx.play("whoosh", -9, 0.05, 1.5 if Game.traegt(id) else 1.1); Game.save_game(); _schwung += TAU * 3.2      # genau eine Drehung, dann schaut er wieder her
	var t := create_tween(); t.tween_property(_nilo, "scale", Vector3(1.10, 0.88, 1.10), 0.07); t.tween_property(_nilo, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
func _texte() -> void:
	_zurueck.visible = Game.device != "pad"; for b in _karten: b.focus_mode = FOCUS_NONE if Game.device == "touch" else FOCUS_ALL
	_fuss.put("Wischen: Nilo drehen" if Game.device == "touch" else ("Klick  An / Aus     Maus ziehen  Drehen     M  Zurück zur Karte" if Game.device == "key" else "{ok}  An / Aus     {rs}  Drehen     {back}  Zurück zur Karte"))
func _process(dt: float) -> void:
	if not visible or _nilo == null: return
	if Game.device == "pad": var x := Input.get_joy_axis(Game.pad_id, JOY_AXIS_RIGHT_X); if absf(x) > 0.2: _schwung = x * 4.0
	_t += dt; _dreh += _schwung * dt; _schwung *= exp(-dt * 3.2); _nilo.rotation.y = _dreh + sin(_t * 0.6) * 0.12
func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenDrag: _schwung = clampf(e.velocity.x * 0.008, -14, 14)
	elif e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT and Game.device != "touch": _dreh += e.relative.x * 0.010; _schwung = 0.0
func _input(e: InputEvent) -> void:
	if not visible: return
	if e.is_action_pressed("pause") or e.is_action_pressed("ui_cancel") or (e.is_action_pressed("map") and not e.is_echo()): get_viewport().set_input_as_handled(); schliesse()
	elif (e.is_action_pressed("ui_down") or e.is_action_pressed("ui_up") or e.is_action_pressed("ui_left") or e.is_action_pressed("ui_right")) and get_viewport().gui_get_focus_owner() == null and not _karten.is_empty(): _karten[0].grab_focus()
