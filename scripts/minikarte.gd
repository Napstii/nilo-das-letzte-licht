class_name Minikarte
extends Control
## Kleine runde Karte oben rechts: Nilo in der Mitte, dazu Laternen, Laden, Boot, gemerkte Tipps und nach Funkes Hilfe das naechste Ziel.
## Was ausserhalb liegt, sitzt am Rand und zeigt mit einem Pfeil dorthin. Sie dreht sich mit der Kamera; in den Einstellungen geht auch "Norden oben" oder "aus".
const R := 88.0                    ## Radius des Glases
const WEITE := 34.0                ## Meter bis zum Rand
const ROT := Color(0.90, 0.24, 0.12)
var hud: Hud
var _glas: ColorRect
var _m: ShaderMaterial
var _oben: Control
var _lage := {}
var _welt := ""
var _t := 0.0
var _hilfe := 0.0                  ## so lange steht das Ziel noch da
var _hilfe_ort := Ziele.WEIT
var _pruef := 0.0
var _rechts := Vector2.RIGHT
var _vor := Vector2.UP
var _mitte := Vector2.ZERO
var _da := 0.0
func bauen(h: Hud) -> void:
	hud = h; name = "Minikarte"; mouse_filter = MOUSE_FILTER_IGNORE; set_anchors_preset(PRESET_TOP_RIGHT); offset_left = -238; offset_right = -18; offset_top = 92; offset_bottom = 312
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/welt/mini.json")); if j is Dictionary: _lage = j
	var o := Vector2(110, 110); _glas = ColorRect.new(); _glas.size = Vector2(R, R) * 2.0; _glas.position = o - Vector2(R, R); _glas.mouse_filter = MOUSE_FILTER_IGNORE; _m = ShaderMaterial.new(); _m.shader = load("res://shaders/minikarte.gdshader"); _glas.material = _m; add_child(_glas)
	var r := TextureRect.new(); r.texture = load("res://assets/textures/minirahmen.png"); r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.size = Vector2(R, R) / 0.40; r.position = o - r.size / 2; r.mouse_filter = MOUSE_FILTER_IGNORE; add_child(r)
	_oben = Control.new(); _oben.position = o; _oben.mouse_filter = MOUSE_FILTER_IGNORE; _oben.draw.connect(_male); add_child(_oben)
	var b := Button.new(); b.flat = true; b.focus_mode = FOCUS_NONE; b.position = o - Vector2(R, R); b.size = Vector2(R, R) * 2.0; b.pressed.connect(func() -> void: hud.karte.oeffne()); for k in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(k, StyleBoxEmpty.new())
	add_child(b)
## Funkes Hilfe: ort steht eine Weile auf der Karte, auch wenn er weit weg ist
func hilfe(ort: Vector3) -> void: _hilfe = 40.0 if ort != Ziele.WEIT else 0.0; _hilfe_ort = ort; _t = 0.0
func zu_sehen() -> bool:
	var p := Game.player; if Game.mini == 2 or p == null or not is_instance_valid(p) or not _lage.has(Game.world) or Game.cam == null or Game.cam.fest.is_valid(): return false
	var l: Array = _lage[Game.world]; var q := p.global_position; return q.x > l[0] - 30.0 and q.z > l[1] - 30.0 and q.x < l[0] + l[2] + 30.0 and q.z < l[1] + l[3] + 30.0
func _process(dt: float) -> void:
	_da = move_toward(_da, 1.0 if zu_sehen() else 0.0, dt * 4.0); modulate.a = _da; visible = _da > 0.01; if not visible: return
	if _welt != Game.world: _welt = Game.world; var l: Array = _lage[_welt]; _m.set_shader_parameter("plan", load("res://assets/welt/mini_%s.webp" % _welt)); _m.set_shader_parameter("lage", Vector4(l[0], l[1], l[2], l[3])); _hilfe = 0.0
	if Game.player == null or not is_instance_valid(Game.player) or Game.state != Game.State.PLAY: return
	_t += dt; _hilfe = maxf(0.0, _hilfe - dt); var p := Game.player.global_position; _mitte = Vector2(p.x, p.z)
	if _hilfe > 0.0 and Vector2(_hilfe_ort.x - p.x, _hilfe_ort.z - p.z).length() < 3.0 and absf(_hilfe_ort.y - p.y) < 4.0: _hilfe = 0.0
	if Game.mini == 0:
		var v := -Game.cam.global_basis.z; var f := Vector2(v.x, v.z); if f.length() < 0.2: f = Vector2(Game.cam.global_basis.y.x, Game.cam.global_basis.y.z)      # Blick fast senkrecht
		if f.length() > 0.01: _vor = f.normalized()
	else: _vor = Vector2(0, -1)
	_rechts = Vector2(-_vor.y, _vor.x); _m.set_shader_parameter("mitte", _mitte); _m.set_shader_parameter("rechts", _rechts); _m.set_shader_parameter("vor", _vor); _m.set_shader_parameter("weite", WEITE); _oben.queue_redraw()
## Weltpunkt -> Punkt auf dem Glas, von der Mitte aus
func punkt(q: Vector3) -> Vector2: var d := Vector2(q.x, q.z) - _mitte; return Vector2(d.dot(_rechts), -d.dot(_vor)) * R / WEITE
func _male() -> void:
	if Game.level == null or not is_instance_valid(Game.level) or Game.player == null or not is_instance_valid(Game.player): return
	var l := Game.level as Welt; if l == null: return
	for q: Checkpoint in l.laternen(): if q.lit: _laterne(punkt(q.global_position))
	var ld := l.get_node_or_null("Laden") as Node3D; if ld: _hut(punkt(ld.global_position))
	var bo := l.get_node_or_null("Abreise") as Node3D; if bo: _boot(punkt(bo.global_position))
	for q: Vector3 in RoteOrte.letzte(): if _drin(punkt(q)): Karte.muenze(_oben, punkt(q), 0.5)
	for b: Licht in l.lichter(): if Game.gemerkt.has(Game.world + ":" + b.id) and not Game.has_light(Game.world, b.id): _marke(b.global_position, "?")
	if _hilfe > 0.0: _marke(_hilfe_ort, "!")
	_norden(); _nilo()
func _drin(p: Vector2, rand := 9.0) -> bool: return p.length() < R - rand
func _laterne(p: Vector2) -> void:
	if not _drin(p): return
	_oben.draw_circle(p, 6.5, Hud.INK, true, -1, true); _oben.draw_circle(p, 4.3, Color(1.0, 0.74, 0.30), true, -1, true)
func _hut(p: Vector2) -> void: if _drin(p, 12.0): _oben.draw_circle(p, 11, Hud.INK, true, -1, true); _oben.draw_circle(p, 9.4, Hud.PAPER, true, -1, true); Karte.huetlein(_oben, p + Vector2(0, 0.5), 0.58)
func _boot(p: Vector2) -> void:
	if not _drin(p, 12.0): return
	_oben.draw_circle(p, 11, Hud.INK, true, -1, true); _oben.draw_circle(p, 9.4, Hud.PAPER, true, -1, true); _oben.draw_colored_polygon(PackedVector2Array([p + Vector2(-6.5, 1.5), p + Vector2(6.5, 1.5), p + Vector2(4, 5.5), p + Vector2(-4, 5.5)]), Hud.INK); _oben.draw_line(p + Vector2(0, 1.5), p + Vector2(0, -6), Hud.INK, 1.6, true); _oben.draw_colored_polygon(PackedVector2Array([p + Vector2(1, -6), p + Vector2(5.5, 0), p + Vector2(1, 0)]), Color(0.72, 0.20, 0.12))
## Tipp oder Ziel: im Bild ein Knopf mit Zeichen und kleinem Pfeil fuer hoeher/tiefer, sonst am Rand mit Pfeil nach aussen
func _marke(ort: Vector3, z: String) -> void:
	var p := punkt(ort); var weit := not _drin(p, 15.0); var s := 1.0 + (0.10 * sin(_t * 5.0) if z == "!" or not weit else 0.0); var c := ROT if z == "?" else Color(1.0, 0.70, 0.16); var i := Hud.PAPER if z == "?" else Hud.INK
	if weit:
		var d := p.normalized(); p = d * (R - 13.0); var n := d.orthogonal(); var sp := d * (R + 5.0); _oben.draw_colored_polygon(PackedVector2Array([sp + d * 3.0, p + d * 4.0 + n * 11.0, p + d * 4.0 - n * 11.0]), Hud.INK); _oben.draw_colored_polygon(PackedVector2Array([sp, p + d * 4.0 + n * 8.0, p + d * 4.0 - n * 8.0]), c)
	_oben.draw_circle(p, 12.5 * s, Hud.INK, true, -1, true); _oben.draw_circle(p, 10.2 * s, c, true, -1, true); var g := hud.f_big.get_string_size(z, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x; _oben.draw_string(hud.f_big, p + Vector2(-g / 2, 6.8), z, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, i)
	var h := ort.y - Game.player.global_position.y; if weit or absf(h) < 4.0: return
	var u := -signf(h); var o := p + Vector2(0, 19.0 * u); _oben.draw_colored_polygon(PackedVector2Array([o + Vector2(0, 7 * u), o + Vector2(8, -3 * u), o + Vector2(-8, -3 * u)]), Hud.INK); _oben.draw_colored_polygon(PackedVector2Array([o + Vector2(0, 4.2 * u), o + Vector2(5, -1.6 * u), o + Vector2(-5, -1.6 * u)]), Hud.PAPER)
func _norden() -> void:
	var d := Vector2(-_rechts.y, _vor.y).normalized(); var p := d * (R + 12.0); _oben.draw_circle(p, 10.5, Hud.INK, true, -1, true); _oben.draw_circle(p, 8.8, Hud.PAPER, true, -1, true); var g := hud.f_big.get_string_size("N", HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x; _oben.draw_string(hud.f_big, p + Vector2(-g / 2, 5.3), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.62, 0.20, 0.10))
## Nilo: sein Laternenkopf von oben mit einem Pfeil dahin, wohin er schaut
func _nilo() -> void:
	var f := Game.player.facing(); var a := Vector2(f.x, f.z); var d := Vector2(a.dot(_rechts), -a.dot(_vor)); d = d.normalized() if d.length() > 0.01 else Vector2.UP; var s := d.orthogonal()
	_oben.draw_colored_polygon(PackedVector2Array([d * 19, d * 5 + s * 10.5, d * 5 - s * 10.5]), Hud.INK); _oben.draw_colored_polygon(PackedVector2Array([d * 15.5, d * 5 + s * 7.2, d * 5 - s * 7.2]), Color(1.0, 0.45, 0.16)); _oben.draw_circle(Vector2.ZERO, 10, Hud.INK, true, -1, true); _oben.draw_circle(Vector2.ZERO, 7.8, Color(1.0, 0.88, 0.60), true, -1, true); _oben.draw_circle(Vector2.ZERO, 3.4, Color(0.70, 0.46, 0.16), true, -1, true)
