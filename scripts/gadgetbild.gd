class_name Gadgetbild
extends Control
## Unten rechts: welcher Aufsatz sitzt, wann er wieder bereit ist, womit man ihn ausloest und wechselt. Auf dem Handy uebernimmt das der Knopf selbst.
const R := 58.0
var _zeig := 0.0                  ## so lange stehen Name und Auswahl noch da
var _puls := 0.0
var _ruck := 0.0
var _alt := 1.0
var _rest := 0.0
var _was := ""
var f_big: Font = load("res://assets/fonts/Londrina.ttf")
var f_hand: Font = load("res://assets/fonts/PatrickHand.ttf")
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
func zeige(sek := 2.0) -> void: _zeig = sek; _puls = 1.0
func ruckel() -> void: _ruck = 1.0
func _process(dt: float) -> void:
	_zeig = maxf(0.0, _zeig - dt); _puls = maxf(0.0, _puls - dt * 3.5); _ruck = maxf(0.0, _ruck - dt * 3.2); var k := Aufsaetze.bereit(Game.aufsatz)
	if k >= 1.0 and _alt < 1.0 and _was == Game.aufsatz: _puls = 1.0; Sfx.play("bereit", -10, 0.0)
	var v := Aufsaetze.rest(Game.aufsatz) if Game.aufsatz != "" else 0.0
	if floorf(v) > floorf(_rest) and _was == Game.aufsatz: Sfx.play("nachschub", -17, 0.03, 0.85 + 0.06 * floorf(v))
	_rest = v; _alt = k; _was = Game.aufsatz; visible = Game.n0l1; if visible: queue_redraw()
func ort() -> Vector2: return size + (Game.hud.pad._btn.gadget.o if Game.device == "touch" else Vector2(-112, -112))
func puls() -> float: return 1.0 + 0.16 * sin(_puls * PI) if _puls > 0.0 else 1.0
func versatz() -> Vector2: return Vector2(sin(_ruck * 32.0) * 9.0 * _ruck, 0)
func _draw() -> void:
	var o := ort() + versatz(); var pad := Game.device == "pad"; var mehr := Game.aufsaetze.size() > 1
	if Game.device != "touch":
		Aufsaetze.plakette(self, Game.aufsatz, o, R * puls(), Color(0.14, 0.50, 0.52)); if Game.aufsatz != "": _taste(o + Vector2(44, 46), "gadget", pad); if Game.player and Game.player.kann_zielen(): _taste(o + Vector2(-48, 46), "aim", pad)
		_taste(o + Vector2(-104, 4), "wechsel", pad, 1.0 if mehr else 0.38)
		for sx: float in [-1.0, 1.0]: var q := o + Vector2(-104 + sx * 38, 4); draw_colored_polygon(PackedVector2Array([q + Vector2(sx * 9, 0), q + Vector2(-sx * 4, -10), q + Vector2(-sx * 4, 10)]), Color(Hud.PAPER, 0.95 if mehr else 0.32))
	var a := clampf(_zeig * 3.0, 0.0, 1.0); if a <= 0.0 or Game.aufsatz == "": return
	var n := Game.aufsaetze.size(); var y := -R - (52.0 if Game.device != "touch" else 168.0)
	if n > 1: for i in n: var g := Game.aufsaetze[i] as String; var an := g == Game.aufsatz; Aufsaetze.plakette(self, g, Vector2(size.x - 60.0 - (n - 1 - i) * 82.0, o.y + y - 34.0), 38.0 if an else 29.0, Color(0.16, 0.52, 0.52) if an else Color(0.12, 0.16, 0.20), an, a if an else a * 0.75)
	var t: String = Aufsaetze.LISTE[Game.aufsatz].name; var w := f_big.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x; var q := Vector2(size.x - w - 34.0, o.y + y + 34.0)
	draw_string_outline(f_big, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, 12, Color(Hud.INK, 0.85 * a)); draw_string(f_big, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color(Hud.PAPER, a))
func _taste(o: Vector2, was: String, pad: bool, a := 1.0) -> void:
	if pad: var g := Pads.glyph(was, Game.pad_kind); draw_texture_rect(g, Rect2(o - Vector2(23, 23), Vector2(46, 46)), false, Color(1, 1, 1, a)); return
	if was in ["wechsel", "aim"]:                                         # Maus: Rad oder rechte Taste
		var b := StyleBoxFlat.new(); b.bg_color = Color(Hud.PAPER, a); b.set_corner_radius_all(15); b.border_color = Color(Hud.INK, a); b.set_border_width_all(3); draw_style_box(b, Rect2(o - Vector2(16, 23), Vector2(32, 46))); if was == "wechsel": draw_line(o + Vector2(0, -14), o + Vector2(0, -3), Color(Hud.INK, a), 6.0, true); return
		var k := StyleBoxFlat.new(); k.bg_color = Color(0.86, 0.36, 0.24, a); k.corner_radius_top_right = 11; draw_style_box(k, Rect2(o + Vector2(1, -20), Vector2(12, 19))); draw_line(o + Vector2(0, -21), o + Vector2(0, -1), Color(Hud.INK, a), 3.0); draw_line(o + Vector2(-14, -1), o + Vector2(14, -1), Color(Hud.INK, a), 3.0); return
	var s := StyleBoxFlat.new(); s.bg_color = Color(Hud.PAPER, a); s.set_corner_radius_all(7); s.border_color = Color(Hud.INK, a); s.set_border_width_all(3); s.border_width_bottom = 6; draw_style_box(s, Rect2(o - Vector2(19, 20), Vector2(38, 40))); draw_string(f_big, o + Vector2(-7.5, 8), "R", HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color(Hud.INK, a))
