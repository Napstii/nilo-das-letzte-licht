class_name Ladenbild
extends Control
## Der Zettel im Laden: was es gibt, was es kostet. Nilo probiert an, was gerade ausgewaehlt ist.
signal zu
var hud: Hud
var _laden: Laden
var _zettel: PanelContainer
var _wer: Label
var _sagt: Label
var _liste: VBoxContainer
var _knoepfe: Label
var _wahl := ""

func bauen(h: Hud) -> void:
	hud = h; set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = false
	_zettel = PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = Hud.PAPER; sb.set_corner_radius_all(3); sb.set_content_margin_all(26); sb.shadow_color = Color(0, 0, 0, 0.4); sb.shadow_size = 12; sb.shadow_offset = Vector2(4, 6); _zettel.add_theme_stylebox_override("panel", sb)
	_zettel.set_anchors_preset(PRESET_CENTER_RIGHT); _zettel.grow_vertical = GROW_DIRECTION_BOTH; _zettel.offset_left = -640; _zettel.offset_right = -70; _zettel.rotation = 0.012; add_child(_zettel)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); _zettel.add_child(v); _wer = hud._label("", hud.f_big, 52, Hud.INK); v.add_child(_wer)
	_sagt = hud._label("", hud.f_hand, 32, Karte.ROT); _sagt.custom_minimum_size = Vector2(510, 92); _sagt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(_sagt)
	_liste = VBoxContainer.new(); _liste.add_theme_constant_override("separation", 10); v.add_child(_liste); _knoepfe = hud._label("", hud.f_hand, 32, Hud.INK); v.add_child(_knoepfe)
func oeffne(l: Laden) -> void:
	_laden = l; _wer.text = l.wer; _wahl = ""; visible = true; _zettel.modulate.a = 0.0; _fuelle(); sag("Schau dich ruhig um.\nDu kannst alles anprobieren."); var t := create_tween(); t.tween_interval(0.35); t.tween_property(_zettel, "modulate:a", 1.0, 0.25); Sfx.play("karte", -6)
	await get_tree().process_frame; if Game.device != "touch" and visible: (_liste.get_child(0) as Button).grab_focus()
func schliesse() -> void: if visible: visible = false; Game.entprelle(); Sfx.play("karte", -8, 0.0, 1.25); Game.save_game(); zu.emit()
func sag(t: String) -> void:
	_sagt.text = t; if _laden: _laden.volk._rede = clampf(t.length() * 0.05, 1.0, 3.0)
	for i in 4: get_tree().create_timer(i * 0.12).timeout.connect(func() -> void: Sfx.play("blip", -13, 0.12, 0.62))
## Das Extra-Leben: in jedem Laden einmal, gegen rote Muenzen
const LEBEN := "leben"
const LEBEN_SAGT := {
	"suess": {"dazu": "Damit hältst du einen Treffer mehr aus.\nAber dafür nehme ich nur rote Münzen.", "gekauft": "Bitte schön! Pass gut auf dich auf,\nda draußen ist einiges los.", "schon": "Das war mein einziges Glas.\nIn anderen Läden gibt es bestimmt auch welche."},
	"zirkus": {"dazu": "Eine Ersatzflamme, falls dir eine ausgeht.\nDie kostet hundert rote Münzen.", "gekauft": "So, sitzt wie angenäht!\nJetzt wirft dich so schnell nichts mehr um.", "schon": "Mehr als eine hatte ich nicht.\nAber schön, dass sie dir so gut passt!"},
	"cyber": {"dazu": "Die Flamme ist noch von Hand angezündet!\nIch gebe sie nur gegen rote Münzen her.", "gekauft": "Die passt ja perfekt in deine Laterne!\nLass sie bloß nicht ausgehen.", "schon": "Die eine war alles, was ich hatte.\nPlatten hätte ich noch, magst du Platten?"},
	"traum": {"dazu": "Das ist ein Nachtlicht, das nie ausgeht, Schätzchen.\nKostet hundert von den roten Münzen.", "gekauft": "So, und jetzt schön festhalten.\nDamit musst du dich vor nichts mehr fürchten.", "schon": "Ich hatte nur das eine, Schätzchen.\nAber ein Kissen findet sich hier immer!"},
	"aqua": {"dazu": "Eine Flamme, die unter Wasser brennt. Frag nicht, wie.\nHundert rote Münzen, dann gehört sie dir.", "gekauft": "So! Und jetzt nicht gleich wieder auspusten lassen.\nHier unten zieht es nämlich.", "schon": "War ein Einzelstück, lag in einer Flaschenpost.\nWenn noch eine angeschwemmt wird, sag ich Bescheid."}}
func _zeilentext(id: String) -> String:
	if id == LEBEN: return "Extra-Leben\n" + ("Hast du schon." if Game.world in Game.herzen else "%d rote Münzen" % RoteOrte.PREIS)
	var w: Dictionary = Kleider.WAREN[id]; if id not in Game.kleider: return "%s\n%d Knöpfe" % [w.name, w.preis]
	return "%s\n%s" % [w.name, ("Trägst du. Ausziehen?" if Game.traegt(id) else "Gehört dir. Anziehen?")]
func _fuelle() -> void:
	for c in _liste.get_children(): _liste.remove_child(c); c.queue_free()
	for id: String in Kleider.von(Game.world):
		var b := hud._btn(_zeilentext(id), func(_b: Button) -> void: _nimm(id)); b.set_meta("id", id); _stil(b, 92); var hin := func() -> void: if Game.device != "touch": _probier(id)
		b.focus_entered.connect(hin); b.mouse_entered.connect(hin); _liste.add_child(b)
	var e := hud._btn(_zeilentext(LEBEN), func(_b: Button) -> void: _leben()); e.set_meta("id", LEBEN); _stil(e, 92); var zu_e := func() -> void: if Game.device != "touch": _zeig_leben()
	e.focus_entered.connect(zu_e); e.mouse_entered.connect(zu_e); _liste.add_child(e); e.draw.connect(func() -> void: if Game.world not in Game.herzen: Karte.muenze(e, Vector2(e.size.x - 52, e.size.y * 0.5), 1.5))
	var f := hud._btn("Fertig", func(_b: Button) -> void: schliesse()); _stil(f, 58); f.focus_entered.connect(func() -> void: _probier("")); _liste.add_child(f); _stand()
func _stil(b: Button, h: float) -> void:
	b.remove_meta("menu"); b.focus_mode = FOCUS_ALL if Game.device != "touch" else FOCUS_NONE; b.custom_minimum_size = Vector2(510, h); b.add_theme_font_size_override("font_size", 32); b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var s := (b.get_theme_stylebox("normal") as StyleBoxFlat).duplicate() as StyleBoxFlat; s.bg_color = Color(0.86, 0.80, 0.67); s.shadow_size = 0; s.content_margin_left = 16; b.add_theme_stylebox_override("normal", s)
	for k in ["focus", "hover", "pressed"]: var q := s.duplicate() as StyleBoxFlat; q.bg_color = Color(1.0, 0.82, 0.5); b.add_theme_stylebox_override(k, q)
func _stand() -> void:
	var r := Game.rote_kasse(); _knoepfe.text = "Du hast %s und %s." % ["einen Knopf" if Game.buttons == 1 else "%d Knöpfe" % Game.buttons, "eine rote Münze" if r == 1 else ("keine rote Münze" if r == 0 else "%d rote Münzen" % r)]
	for b in _liste.get_children(): if b.has_meta("id"): (b as Button).text = _zeilentext(b.get_meta("id")); (b.get_theme_stylebox("normal") as StyleBoxFlat).bg_color = Color(1.0, 0.82, 0.5) if b.get_meta("id") == _wahl else Color(0.86, 0.80, 0.67)
## Anprobe: Nilo traegt das Ausgewaehlte zu dem, was er sonst anhat
func _probier(id: String) -> void:
	if id == _wahl or not visible: return
	_wahl = id; var p := Game.player; var h := Game.hut; var f := Game.farbe
	if id != "" and Kleider.WAREN[id].art == "hut": h = id
	elif id != "": f = id
	p.anziehen(h, f); _stand(); if id == "": sag("Möchtest du schon gehen?"); return
	sag(Kleider.WAREN[id].dazu); p._squash_v = 3.5; Sfx.play("whoosh", -9, 0.05, 1.5); Fx.burst("spark", p.global_position + Vector3.UP * (1.3 if Kleider.WAREN[id].art == "hut" else 0.6), 0.6); _dreh()
func _zeig_leben() -> void:
	if _wahl == LEBEN or not visible: return
	_wahl = LEBEN; Game.player.anziehen(Game.hut, Game.farbe); _stand(); sag(LEBEN_SAGT[Game.world]["schon" if Game.world in Game.herzen else "dazu"])
func _leben() -> void:
	if Game.device == "touch" and _wahl != LEBEN: _zeig_leben(); return
	var s: Dictionary = LEBEN_SAGT[Game.world]; _wahl = LEBEN; if Game.world in Game.herzen: sag(s.schon); _stand(); return
	if not Game.kauf_leben(Game.world):
		Sfx.play("tick", -2, 0.0, 0.7); var f := RoteOrte.PREIS - Game.rote_kasse()
		sag(("Da fehlt dir noch eine rote Münze." if f == 1 else "Da fehlen dir noch %d rote Münzen." % f) + "\nSchau dich draußen mal um."); _stand(); return
	var p := Game.player; _stand(); sag(s.gekauft); Sfx.play("kauf", -4); _laden.gib_glas(); _laden.volk.jubel(2.4)
	get_tree().create_timer(0.8).timeout.connect(func() -> void: if visible: Fx.burst("konfetti", p.global_position + Vector3.UP * 1.6, 0.6); p.act("win", 0.12))
	get_tree().create_timer(2.4).timeout.connect(func() -> void: if visible: p.act("idle", 0.3))
var _tw: Tween
func _dreh() -> void:
	var p := Game.player; var f := _laden.global_basis.z; var y := atan2(f.x, f.z) + 0.25; if _tw: _tw.kill()
	_tw = create_tween(); _tw.tween_method(func(k: float) -> void: if p.st == Nilo.S.LOCK: p.yaw = y + k * TAU, 0.0, 1.0, 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
func _nimm(id: String) -> void:
	if Game.device == "touch" and _wahl != id: _probier(id); return
	var p := Game.player
	if id in Game.kleider: Game.trage(id); _wahl = id; p._squash_v = 3.0; sag("Gut, dann ohne." if not Game.traegt(id) else "Sieht gut aus!"); _stand(); return
	var w: Dictionary = Kleider.WAREN[id]
	if not Game.pay(w.preis): Sfx.play("tick", -2, 0.0, 0.7); var f: int = w.preis - Game.buttons; sag(("Da fehlt dir leider noch ein Knopf." if f == 1 else "Da fehlen dir leider noch %d Knöpfe." % f) + "\nKomm einfach später wieder."); return
	Game.kleider.append(id); if not Game.traegt(id): Game.trage(id)
	_wahl = id; _stand(); sag(w.gekauft); Sfx.play("kauf", -4); Sfx.play("coin", -2, 0.0, 0.7); Fx.burst("konfetti", p.global_position + Vector3.UP * 1.6, 0.6); p.act("win", 0.12); _laden.volk.jubel(2.0); Game.save_game()
	get_tree().create_timer(1.5).timeout.connect(func() -> void: if visible: p.act("idle", 0.3))
func _input(e: InputEvent) -> void: if visible and (e.is_action_pressed("pause") or e.is_action_pressed("ui_cancel") or e.is_action_pressed("map")): get_viewport().set_input_as_handled(); schliesse()
