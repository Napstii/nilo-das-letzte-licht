class_name Klingler
extends Grummel
## Wecker auf zwei Beinen. Wach klingelt jeder Sprung an ihm ab, und er rammt. Im Dunkeln schlaeft er ein, dann reicht ein Tritt.
var schlaeft := false
var _r := Vector3.FORWARD
var _kl := 0.0
var _zz := 0.0
func _init() -> void: model = "klingler"; tempo = 5.6; sieht = 11.0; rest_fx = "spark"; roam = 4.0; benommen = 1.4
func _play(n: String, sp := 1.0) -> void: super("schlaf" if schlaeft and n != "squash" else n, sp)
func _physics_process(dt: float) -> void:
	if st != G.DEAD:
		var n := Nacht.drin(global_position)
		if n and not schlaeft: schlaeft = true; st = G.DIZZY; _t = 0.0; _cur = ""; _play("schlaf"); velocity = Vector3.ZERO; Sfx.at("gaehn", global_position, -8, 0.05, 1.7)
		elif not n and schlaeft: schlaeft = false; st = G.ALERT; _t = 0.0; _play("alert"); Sfx.at("wecker", global_position, -6, 0.05)
		if schlaeft: st = G.DIZZY; _t = 0.0; _zz -= dt; if schlaeft and _zz <= 0.0: _zz = 1.1; Zz.los(global_position + Vector3(0.2, 1.3, 0.1), 0.8)
	super(dt)
func _will(d: float, to: Vector3) -> bool: return d < 7.5 and absf(to.y) < 1.4 and _t > 0.8
func _los(to: Vector3) -> void: to.y = 0; _r = to.normalized(); _play("alert"); Sfx.at("wecker", global_position, -2, 0.05)
func _angriff(dt: float, to: Vector3, _d: float) -> Vector3:
	if _t < 0.55: to.y = 0; _r = to.normalized(); _face(to, dt * 1.4); return Vector3.ZERO
	if _cur != "ramm": _play("ramm"); velocity = _r * 11.0
	if Engine.get_physics_frames() % 6 == 0: Fx.burst("dust", global_position, 0.6)
	if is_on_wall() and _t > 0.65: Sfx.at("bell", global_position, -2, 0.1, 0.7); velocity = -_r * 4.0 + Vector3.UP * 4.0; st = G.DIZZY; _t = 0.0; return Vector3.ZERO
	if _t > 1.35: st = G.DIZZY; _t = 0.3
	return _r * 10.0
func _tritt(p: Nilo) -> void:
	if schlaeft or st == G.DIZZY or stop.steht: super(p); return
	_klingel(p)
func _klingel(p: Nilo) -> void: p.bounce(3.4, "bell", "jump2"); var d := p.global_position - global_position; d.y = 0; p.velocity += (d.normalized() if d.length() > 0.05 else _r) * 4.5; Sfx.at("wecker", global_position, -3, 0.05, 1.2); st = G.ALERT; _t = 0.0; _play("alert")
func hit(kind: String, by: Node3D) -> void:
	if kind == "pound" and not schlaeft and st != G.DIZZY and by is Nilo: _klingel(by); return
	super(kind, by)
