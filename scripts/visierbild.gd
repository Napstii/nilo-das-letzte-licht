class_name Visierbild
extends Control
## Fadenkreuz beim Zielen. Schwachstellen bekommen einen Ring, der zeigt, wie viele Kugeln noch fehlen.
const TUERKIS := Color(0.36, 0.95, 0.84)
const ROT := Color(1.0, 0.44, 0.36)
var _k := 0.0
var _stoss := 0.0
var _treff := 0.0
var _auf := 0.0
var _t := 0.0
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
func schuss() -> void: _stoss = 1.0
func treffer() -> void: _treff = 1.0
func _process(dt: float) -> void:
	var p := Game.player; if p == null: return
	_t += dt; _k = move_toward(_k, 1.0 if p.zielt else 0.0, dt * 7.0); _stoss = maxf(0.0, _stoss - dt * 6.0); _treff = maxf(0.0, _treff - dt * 3.6); _auf = move_toward(_auf, 1.0 if p.visier_ziel else 0.0, dt * 9.0); visible = _k > 0.0 or _treff > 0.0; if visible: queue_redraw()
func _ring(o: Vector2, r: float, n: int, voll: int, c: Color, dick: float) -> void:
	var w := TAU / n; for i in n: draw_arc(o, r, -PI / 2 + i * w + 0.12, -PI / 2 + (i + 1) * w - 0.12, 18, c if i >= voll else Color(1.0, 0.55, 0.72, c.a), dick, true)
func _draw() -> void:
	var o := size * 0.5; var a := smoothstep(0.0, 1.0, _k); var leer := Aufsaetze.rest(Game.aufsatz) < 1.0 if Game.aufsatz != "" else true; var hell := Hud.PAPER.lerp(ROT, _auf); if leer: hell = Color(0.62, 0.60, 0.60)
	var cam := Game.cam; var mass := size / get_viewport().get_visible_rect().size
	if a > 0.0: for q: Node3D in get_tree().get_nodes_in_group("schwach"):
		if not q.offen() or cam.is_position_behind(q.mitte()): continue
		var s := cam.unproject_position(q.mitte()) * mass; var r := clampf((cam.unproject_position(q.mitte() + cam.global_basis.x * q.radius()) * mass).distance_to(s), 16.0, 120.0) + 9.0 + 3.0 * sin(_t * 7.0); var drauf := Game.player.visier_ziel == q
		_ring(s, r, q.noetig, q.hat, Color(Hud.INK, 0.55 * a), 9.0); _ring(s, r, q.noetig, q.hat, Color(ROT if drauf else TUERKIS, a), 5.0)
	if a > 0.0:
		var r := lerpf(46.0, lerpf(25.0, 17.0, _auf), a) + 13.0 * _stoss
		for d: Array in [[Hud.INK, 0.6, 9.0], [hell, 1.0, 4.5]]:
			for i in 4: var w := i * PI / 2 + PI / 4 + _auf * PI / 4; draw_arc(o, r, w - 0.42, w + 0.42, 10, Color(d[0], d[1] * a), d[2], true)
			draw_circle(o, 2.6 if d[2] < 6.0 else 4.8, Color(d[0], d[1] * a), true, -1, true)
	if _treff > 0.0:                                                      # kurzes Kreuz: hat gesessen
		var e := 1.0 - _treff; var r := 16.0 + 15.0 * sqrt(e); for d: Array in [[Hud.INK, 0.6, 10.0], [Color.WHITE, 1.0, 5.0]]: for i in 4: var v := Vector2.RIGHT.rotated(PI / 4 + i * PI / 2); draw_line(o + v * r, o + v * (r + 13.0 * _treff), Color(d[0], d[1] * minf(1.0, _treff * 2.0)), d[2], true)
