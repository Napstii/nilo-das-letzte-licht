class_name Popup_
extends Grummel
## Werbefenster auf Beinen: klappt nach vorn um. Liegt es da, kann man draufspringen, sonst kommt man nur von hinten heran.
func _init() -> void: model = "popup"; tempo = 3.4; sieht = 9.5; roam = 4.0; rest_fx = "pixel"
func _ready() -> void: super(); set_meta("pound_r", 1.0)
func vorn() -> Vector3: return Vector3(sin(_yaw), 0, cos(_yaw))
func _will(d: float, to: Vector3) -> bool: return d < 2.7 and absf(to.y) < 1.6 and _t > 0.4
func _los(_to: Vector3) -> void: _cur = ""; _play("klapp"); Sfx.at("alert", global_position, -4, 0.05, 1.3)
func _angriff(_dt: float, _to: Vector3, _d: float) -> Vector3:
	var p := Game.player
	if _t > 0.42 and _t < 0.62: var l := p.global_position - global_position - vorn() * 1.0; if Vector2(l.x, l.z).length() < 1.15 and l.y < 0.9 and l.y > -0.8: p.hurt(global_position, 7.0)
	if _t > 0.50 and _cur == "klapp" and _t < 0.54: Sfx.at("slam", global_position, -6, 0.05, 1.3); Fx.burst("land", global_position + vorn(), 0.9); Game.cam.shake(0.12)
	if _t > 0.72 and _t < 2.3: _play("liegt")
	if _t >= 2.3 and _t < 2.8: _play("auf")
	if _t >= 2.8: st = G.CHASE; _t = 0.0
	return Vector3.ZERO
func liegt() -> bool: return st == G.ANGRIFF and _t > 0.6 and _t < 2.35
func hit(kind: String, by: Node3D) -> void:
	if st == G.DEAD: return
	var d := (global_position - by.global_position); d.y = 0
	if kind == "dash" and (liegt() or d.normalized().dot(vorn()) > 0.2): _die(); return
	if kind == "dash": by.velocity = -d.normalized() * 8.0 + Vector3.UP * 4.0; Sfx.at("bounce", global_position); return
	super(kind, by)
