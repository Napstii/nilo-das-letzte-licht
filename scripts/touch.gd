class_name TouchPad
extends Control
## Touch-Steuerung: schwebender Stick links, Kamera ziehen rechts, drei Aktionsknoepfe.

const R := 78.0
var _stick := -1
var _so := Vector2.ZERO
var _sp := Vector2.ZERO
var _cam := -1
var _btn := {"jump": {"id": -1, "r": 74.0, "o": Vector2(-150, -140), "c": Color(0.93, 0.69, 0.22)}, "throw": {"id": -1, "r": 56.0, "o": Vector2(-300, -96), "c": Color(0.89, 0.42, 0.16)}, "pound": {"id": -1, "r": 56.0, "o": Vector2(-116, -298), "c": Color(0.17, 0.45, 0.52)}}
var _seen := false

func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; visible = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile") or "--touch" in OS.get_cmdline_user_args()
func _pos(b: String) -> Vector2: return size + _btn[b].o
func release_all() -> void:
	_stick = -1; _cam = -1; Game.move_touch = Vector2.ZERO
	for b: String in _btn: if _btn[b].id >= 0: _btn[b].id = -1; Input.action_release(b)
	queue_redraw()
func _input(e: InputEvent) -> void:
	if not visible or Game.state != Game.State.PLAY or get_tree().paused:
		if _stick >= 0 or _cam >= 0: release_all()
		return
	if e is InputEventScreenTouch:
		var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * e.position
		if e.pressed:
			for b: String in _btn: if p.distance_to(_pos(b)) < _btn[b].r * 1.28 and _btn[b].id < 0: _btn[b].id = e.index; Input.action_press(b); queue_redraw(); return
			if p.x < size.x * 0.45 and p.y > 90 and _stick < 0: _stick = e.index; _so = p; _sp = p
			elif p.x >= size.x * 0.45 and p.y > 90 and _cam < 0: _cam = e.index
		else:
			if e.index == _stick: _stick = -1; Game.move_touch = Vector2.ZERO
			if e.index == _cam: _cam = -1
			for b: String in _btn: if _btn[b].id == e.index: _btn[b].id = -1; Input.action_release(b)
		queue_redraw()
	elif e is InputEventScreenDrag:
		if e.index == _stick:
			_sp = get_global_transform_with_canvas().affine_inverse() * e.position; var d := _sp - _so
			if d.length() > R * 1.35: _so = _sp - d.normalized() * R * 1.35      # Stick wandert mit dem Daumen
			d = _sp - _so; var l := clampf((d.length() / R - 0.12) / 0.80, 0, 1); Game.move_touch = d.normalized() * l; queue_redraw()
		elif e.index == _cam: Game.cam.drag(e.relative)
func _process(_dt: float) -> void: modulate.a = move_toward(modulate.a, 1.0 if Game.state == Game.State.PLAY else 0.0, 0.08)
func _draw() -> void:
	var o := _so if _stick >= 0 else Vector2(210, size.y - 180); var k := 0.85 if _stick >= 0 else 0.4
	draw_circle(o, R + 16, Color(0.05, 0.06, 0.08, 0.26 * k), true, -1, true); draw_arc(o, R + 16, 0, TAU, 56, Color(1, 0.95, 0.85, 0.45 * k), 3.0, true)
	var n := o + (_sp - _so).limit_length(R) if _stick >= 0 else o; draw_circle(n, 36, Color(0.96, 0.92, 0.82, 0.75 * k), true, -1, true); for a in 4: draw_circle(n + Vector2(9, 9).rotated(a * PI / 2), 4, Color(0.2, 0.18, 0.16, 0.7 * k))   # Stick = Mantelknopf
	for b: String in _btn:
		var d: Dictionary = _btn[b]; var p := _pos(b); var on: bool = d.id >= 0; var r: float = d.r * (0.92 if on else 1.0); var c: Color = d.c
		draw_circle(p + Vector2(0, 5), r, Color(0, 0, 0, 0.25), true, -1, true); draw_circle(p, r, Color(c, 0.88 if on else 0.62), true, -1, true); draw_arc(p, r - 5, 0, TAU, 56, Color(1, 0.97, 0.9, 0.55), 3.0, true); var w := Color(1, 0.98, 0.93, 0.95)
		match b:
			"jump": draw_polyline([p + Vector2(-22, 10), p + Vector2(0, -14), p + Vector2(22, 10)], w, 8, true); draw_polyline([p + Vector2(-22, 28), p + Vector2(0, 4), p + Vector2(22, 28)], Color(w, 0.5), 6, true)
			"throw":
				var f: PackedVector2Array = []; for i in 16: var a := TAU * i / 16.0; f.append(p + Vector2(sin(a) * 15.0 * (1.0 if cos(a) < 0.2 else 0.72), -cos(a) * (25.0 if cos(a) > 0 else 16.0) + 4))
				draw_colored_polygon(f, w)
			"pound": draw_polyline([p + Vector2(-17, -12), p + Vector2(0, 6), p + Vector2(17, -12)], w, 7, true); draw_line(p + Vector2(-20, 18), p + Vector2(20, 18), w, 7, true)
