class_name Ladebild
extends Control
## Miras Seekarte: Solange die naechste Welt laedt, faehrt das Boot die gestrichelte Linie entlang.

const HEIM := "insel"
## Wege auf dem Papier (Einheiten der Karte, y nach unten), dieselben wie in blender/karte_see_papier.py
const WEGE := {"zirkus": [Vector2(-45, 22), Vector2(-30, 18), Vector2(-22, 4), Vector2(-16, -6), Vector2(-9, -14)], "zirkus_suess": [Vector2(38, 9), Vector2(26, 8), Vector2(12, 0), Vector2(2, -8), Vector2(-5, -13)], "cyber": [Vector2(-45, 22), Vector2(-37, 31), Vector2(-24, 36), Vector2(-10, 35)], "cyber_suess": [Vector2(38, 9), Vector2(36, 17), Vector2(31, 23), Vector2(24, 27)], "cyber_zirkus": [Vector2(-5, -13), Vector2(-3, -2), Vector2(3, 10), Vector2(7, 22)], "suess": [Vector2(-45, 22), Vector2(-24, 32), Vector2(2, 25), Vector2(16, 6), Vector2(30, 6), Vector2(38, 9)],
	"traum": [Vector2(-45, 22), Vector2(-37, 33), Vector2(-34, 46), Vector2(-32, 62)], "traum_suess": [Vector2(38, 9), Vector2(34, 20), Vector2(32, 36), Vector2(24, 52), Vector2(0, 60), Vector2(-32, 62)], "traum_zirkus": [Vector2(-5, -13), Vector2(-14, 4), Vector2(-20, 24), Vector2(-27, 44), Vector2(-32, 62)], "traum_cyber": [Vector2(-10, 35), Vector2(-20, 42), Vector2(-28, 52), Vector2(-32, 62)], "aqua": [Vector2(-45, 22), Vector2(-36, 36), Vector2(-18, 50), Vector2(6, 57), Vector2(27, 66)], "aqua_suess": [Vector2(38, 9), Vector2(34, 20), Vector2(32, 34), Vector2(30, 50), Vector2(27, 66)], "aqua_zirkus": [Vector2(-5, -13), Vector2(-14, 4), Vector2(-19, 24), Vector2(-13, 46), Vector2(6, 57), Vector2(27, 66)], "aqua_cyber": [Vector2(20, 45), Vector2(23, 53), Vector2(27, 66)], "aqua_traum": [Vector2(-32, 62), Vector2(-14, 61), Vector2(6, 61), Vector2(27, 66)]}
const ZETTEL := [
	"Zünde unterwegs die Laternen an.\nDann kannst du von dort weitermachen.",
	"Wenn der Boden unter dir wackelt,\nspring schnell weiter.",
	"Wirf Funke auf Klingeln und Kerzen.\nEr kommt immer zu dir zurück.",
	"Weißt du nicht weiter?\nDann frag Funke, der zeigt dir den Weg.",
	"Auf der Karte steht immer,\nwas du als Nächstes machen kannst.",
	"Halt den Sprungknopf gedrückt,\ndann schwebst du noch ein Stück.",
	"Auf der Karte siehst du auch,\nwelchen Aufsatz du für ein Licht brauchst.",
	"Manche Aufgaben brauchen einen Aufsatz\naus einer anderen Welt. Nimm alle mit!"]
## Zettel, die nur vor einer bestimmten Welt liegen
const NUR := {"insel": ["Du kannst nicht schwimmen.\nPass am Wasser also gut auf."], "suess": ["Du kannst nicht schwimmen.\nPass am Wasser also gut auf."], "zirkus": ["Du kannst nicht schwimmen.\nPass am Wasser also gut auf."],
	"traum": ["Der Boden ist da oben aus Kissen.\nRunterfallen kannst du trotzdem.", "Manche Brücken gibt es nur nachts.\nZum Glück kannst du es Nacht werden lassen."], "aqua": ["Im Aquarium kannst du schwimmen,\nsolange du magst. Luft brauchst du keine.", "Mit dem Schwimmstoß kommst du\ndurch fast jede Strömung."]}
var _karte: TextureRect
var _boot: Texture2D
var _m: Array = []
var _w: PackedVector2Array = []          ## Weg in feinen Schritten
var _k := 0.0
var _ziel := 0.0
var _t := 0.0
var _z := ""
var _flug := false                       ## mit den Ballons am Boot
func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP; set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var tisch := TextureRect.new(); tisch.texture = load("res://assets/textures/wood_a.png"); tisch.stretch_mode = TextureRect.STRETCH_TILE; tisch.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED; tisch.set_anchors_preset(PRESET_FULL_RECT); tisch.modulate = Color(0.34, 0.27, 0.25); add_child(tisch)
	_karte = TextureRect.new(); _karte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _karte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; _karte.set_anchors_preset(PRESET_FULL_RECT); _karte.offset_left = 24; _karte.offset_right = -24; _karte.offset_top = 10; _karte.offset_bottom = -10; add_child(_karte)
	var o := Control.new(); o.set_anchors_preset(PRESET_FULL_RECT); o.draw.connect(_male.bind(o)); add_child(o)
func zeige(von: String, nach: String) -> void:
	_karte.texture = load("res://assets/welt/karte_%s.webp" % _blatt()); _boot = load("res://assets/welt/boot.webp"); var js: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/welt/karte.json")); _m = js.get(_blatt(), js.get("see", [])) if js is Dictionary else []
	var quer := von != HEIM and nach != HEIM; var p: Array = WEGE.get(nach + "_" + von, WEGE.get(von + "_" + nach, WEGE.suess)) if quer else WEGE.get(nach if nach != HEIM else von, WEGE.suess); _w = _fein(p); if nach == HEIM or (quer and WEGE.has(von + "_" + nach)): _w.reverse()
	_flug = Regie.fliegt(von, nach)
	_k = 0.0; _ziel = 0.0; _t = 0.0; _z = _zettel(nach); visible = true
	while is_instance_valid(self) and visible: var dt := get_process_delta_time(); _t += dt; _k = move_toward(_k, _ziel, dt * 0.55); (get_child(2) as Control).queue_redraw(); await get_tree().process_frame
static func _blatt() -> String: return "see4" if Game.flags.has("besucher") else "see3" if Game.flags.has("fernrohr") else "see2" if Game.flags.has("zehn") else "see"
static func _zettel(nach: String) -> String:
	var o := ZETTEL.duplicate(); o.append_array(NUR.get(nach, [])); o.append_array(NUR.get(nach, [])); if Lichter.noetig(nach) > 0: o.append("%d Birnen reichen für den Leuchtturm.\nDu darfst aber gern mehr mitbringen." % Lichter.noetig(nach))
	return o.pick_random()
func fortschritt(k: float) -> void: _ziel = maxf(_ziel, k)
func da() -> bool: return _k > 0.995
static func _fein(p: Array) -> PackedVector2Array:
	var o: PackedVector2Array = []; for i in p.size() - 1: for j in 24: o.append((p[i] as Vector2).cubic_interpolate(p[i + 1], p[maxi(i - 1, 0)], p[mini(i + 2, p.size() - 1)], j / 24.0))
	o.append(p[-1]); return o
func _punkt(v: Vector2) -> Vector2:
	if _m.size() < 9: return Vector2(-999, -999)
	var w: float = _m[6] * v.x + _m[7] * v.y + _m[8]; var u := Vector2((_m[0] * v.x + _m[1] * v.y + _m[2]) / w, (_m[3] * v.x + _m[4] * v.y + _m[5]) / w); var s := _karte.texture.get_size(); var q := minf(_karte.size.x / s.x, _karte.size.y / s.y); return _karte.position + (_karte.size - s * q) / 2 + u * s * q
func _male(o: Control) -> void:
	if _w.is_empty() or _karte.texture == null: return
	var rot := Color(0.62, 0.20, 0.10); var n := _w.size() - 1; var f := _k * n; var g := _karte.size.x / 1550.0
	for i in range(0, n, 3):                                             # Rotstift, der hinter dem Boot herlaeuft; voraus nur ganz blass
		var a := _punkt(_w[i]); var b := _punkt(_w[mini(i + 2, n)]); o.draw_line(a, b, rot if i < f else Color(0.35, 0.24, 0.18, 0.28), (5.0 if i < f else 3.0) * g, true)
	var z := _punkt(_w[n]); var kr: PackedVector2Array = []; for i in 40: var w := i / 39.0 * (TAU + 0.35) * smoothstep(0.0, 0.7, _t) - 1.2; kr.append(z + Vector2(cos(w), sin(w) * 0.8) * (26.0 + 3.0 * sin(w * 2.0 + 1.0) + i * 0.12) * g)
	if _t > 0.05: o.draw_polyline(kr, rot, 4.0 * g, true)
	var i0 := mini(int(f), n - 1); var p := _punkt(_w[i0].lerp(_w[i0 + 1], f - i0)); var v := _punkt(_w[mini(i0 + 2, n)]) - _punkt(_w[maxi(i0 - 1, 0)]); var s := Vector2(_boot.get_size()) * 0.50 * g; var re := v.x >= 0.0
	o.draw_set_transform(p + Vector2(0, -8.0 * g + sin(_t * 3.4) * 2.5 * g), clampf(v.y / maxf(absf(v.x), 1.0), -0.4, 0.4) * 0.5 * (1.0 if re else -1.0) + sin(_t * 2.6) * 0.06, Vector2(1.0 if re else -1.0, 1.0)); if _flug: _ballons(o, g)
	o.draw_texture_rect(_boot, Rect2(-s / 2, s), false); o.draw_set_transform(Vector2.ZERO)
	# Zettel von Mira
	var hand: Font = Game.hud.f_hand; var zl := _z.split("\n"); var br := 0.0; for q in zl: br = maxf(br, hand.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x)
	var r := Rect2(-br / 2 - 28, -62, br + 56, 124); var e := smoothstep(0.15, 0.55, _t); var vier := _blatt() == "see4"      # auf der grossen Seekarte ist nur oben rechts Platz, unten liegen die beiden neuen Welten
	o.draw_set_transform(Vector2(size.x - br / 2 - 40.0, 73.0 - (1.0 - e) * 210.0) if vier else Vector2(size.x * (0.22 if _flug else 0.5), size.y - 88.0 + (1.0 - e) * 190.0), 0.016 if vier else -0.022)
	o.draw_rect(Rect2(r.position + Vector2(5, 8), r.size), Color(0, 0, 0, 0.32)); o.draw_rect(r, Hud.PAPER); o.draw_rect(Rect2(-46, -76, 92, 28), Color(0.86, 0.74, 0.46, 0.75))
	for i in zl.size(): o.draw_string(hand, Vector2(-br / 2, -14 + i * 38), zl[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Hud.INK)
	o.draw_string(hand, Vector2(br / 2 - 40, 54), "Mira", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, rot); o.draw_set_transform(Vector2.ZERO)
func _ballons(o: Control, g: float) -> void:
	for b: Array in [[Vector2(-20, -74), Color(0.86, 0.22, 0.18)], [Vector2(16, -80), Color(0.20, 0.42, 0.74)], [Vector2(-2, -100), Color(0.95, 0.68, 0.18)]]:
		var q: Vector2 = (b[0] + Vector2(sin(_t * 1.7 + b[0].x) * 2.5, 0)) * g; o.draw_line(Vector2(b[0].x * 0.5, -8) * g, q + Vector2(0, 14) * g, Color(0.35, 0.24, 0.18), 1.6 * g, true)
		o.draw_circle(q, 16.0 * g, Color(0.28, 0.18, 0.14), true, -1, true); o.draw_circle(q, 14.0 * g, b[1], true, -1, true); o.draw_circle(q + Vector2(-5, -5) * g, 3.6 * g, Color(1, 1, 1, 0.55), true, -1, true)
