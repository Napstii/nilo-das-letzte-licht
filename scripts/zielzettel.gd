class_name Zielzettel
extends PanelContainer
## Zettel links oben: Was ist als Naechstes dran? Schiebt sich herein, sobald sich das Ziel aendert, und auf Knopfdruck.
var _l: Label
var _ti: Label
var _alt := ""
var _weg := 0.0
var _t := 0.0
var _k := 0.0
var _ruhe := 0.0
func bauen(h: Hud) -> void:
	var sb := StyleBoxFlat.new(); sb.bg_color = Hud.PAPER; sb.set_corner_radius_all(3); sb.content_margin_left = 22; sb.content_margin_right = 26; sb.content_margin_top = 8; sb.content_margin_bottom = 12; sb.shadow_color = Color(0, 0, 0, 0.35); sb.shadow_size = 8; sb.shadow_offset = Vector2(3, 5); sb.border_color = Color(0.62, 0.20, 0.10); sb.border_width_left = 7; add_theme_stylebox_override("panel", sb); mouse_filter = MOUSE_FILTER_IGNORE; rotation = -0.010
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", -4); v.mouse_filter = MOUSE_FILTER_IGNORE; add_child(v); _ti = h._label("Nächstes Ziel", h.f_big, 26, Color(0.62, 0.20, 0.10)); v.add_child(_ti); _l = h._label("", h.f_hand, 31, Hud.INK); _l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _l.custom_minimum_size.x = 430; v.add_child(_l); visible = false; position = Vector2(-600, 150)
func zeige(t: String, sek := 6.0, wo := "", titel := "Nächstes Ziel") -> void:
	if titel == "Nächstes Ziel": _alt = t
	_ti.text = titel; _l.text = t + ("\n" + wo if wo != "" else ""); _weg = sek; reset_size()
func _process(dt: float) -> void:
	var spielt := Game.state == Game.State.PLAY and not get_tree().paused; _ruhe = _ruhe + dt if spielt else 0.0; _t -= dt
	if _ruhe > 1.6 and _t <= 0.0:                                    # erst, wenn nach einer Szene wieder gespielt wird
		_t = 0.5; var z := Ziele.jetzt(); var t: String = z.get("text", "")
		if t != _alt: 
			_alt = t; if t != "" and not Game.level.fast: zeige(t); Sfx.play("karte", -10, 0.0, 1.2)
	_weg = maxf(0.0, _weg - dt); _k = move_toward(_k, 1.0 if _weg > 0.0 else 0.0, dt * 3.0); visible = _k > 0.0; if visible: position = Vector2(lerpf(-size.x - 30.0, 40.0, 1.0 - pow(1.0 - _k, 3.0)), 158.0)
