class_name PadText
extends RichTextLabel
## Textzeile, in der Platzhalter wie {jump} als Controller-Symbol erscheinen. Der Text kommt fertig aus Game.tx().

var _raw := ""
func setup(f: Font, px: int, col: Color, align := HORIZONTAL_ALIGNMENT_LEFT) -> PadText:
	add_theme_font_override("normal_font", f); add_theme_font_size_override("normal_font_size", px); add_theme_color_override("default_color", col)
	mouse_filter = MOUSE_FILTER_IGNORE; bbcode_enabled = false; fit_content = true; scroll_active = false; autowrap_mode = TextServer.AUTOWRAP_OFF; clip_contents = false; horizontal_alignment = align; return self
func put(t: String) -> void:
	_raw = t; clear(); var h := int(get_theme_font_size("normal_font_size") * 1.18); var at := 0
	while true:
		var i := t.find("{", at); var j := t.find("}", i)
		if i < 0 or j < 0: break
		var g := Pads.glyph(t.substr(i + 1, j - i - 1), Game.pad_kind)
		add_text(t.substr(at, i - at)); at = j + 1
		if g: add_image(g, h, h, Color.WHITE, INLINE_ALIGNMENT_CENTER)
	add_text(t.substr(at))
func raw() -> String: return _raw
