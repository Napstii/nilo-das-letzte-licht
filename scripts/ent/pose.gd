class_name Pose
extends Node3D
## Schwimmpose an der Angelschnur, hoch in der Luft. Man kann darauf stehen, aber nicht lange: Erst zupft es, dann beisst etwas an und sie saust hinunter.
@export var leine := Vector3.ZERO
@export var form := 0
@export var hin := Vector3.ZERO           ## pendelt so weit
@export var sek := 4.0
@export var phase := 0.0
@export var halt := 1.3
const TIEF := 7.0
var _k: AnimatableBody3D
var _s: Leine
var _t := 0.0
var _last := 0.0
var _y := 0.0
var _v := 0.0
var _weg := 0.0
func _ready() -> void:
	_k = Ent.beweglich("pose%d" % form, self); _s = Leine.neu(); add_child(_s); _t = phase * sek; _stell()
func oben() -> Vector3: return _k.global_position
func _stell() -> void:
	var w := sin(_t * TAU / sek); var z := smoothstep(0.35, 1.0, _last / halt) if _weg <= 0.0 else 0.0
	_k.position = hin * w + Vector3(0, _y + 0.07 * sin(_t * 1.7) - z * 0.16 * absf(sin(_t * 9.0)), 0); _k.rotation = Vector3(cos(_t * TAU / sek) * hin.z * -0.03 + sin(_t * 1.1) * 0.02, 0, cos(_t * TAU / sek) * hin.x * 0.03)
	if leine != Vector3.ZERO: _s.zieh(leine, _k.global_transform * Vector3(0, 2.7, 0))
func steht() -> bool: var p := Game.player; var d := p.global_position - _k.global_position; return p.is_on_floor() and Vector2(d.x, d.z).length() < 2.0 and absf(d.y) < 0.5
func _physics_process(dt: float) -> void:
	_t += dt; var p := Game.player; if p == null: return
	var da := steht()
	if _weg > 0.0:
		_weg -= dt; if _weg > 0.9: _v = move_toward(_v, 9.0, dt * 26.0); _y = maxf(_y - _v * dt, -TIEF)
		elif not da: _y = move_toward(_y, 0.0, dt * 6.0); _weg = 0.01 if _y < 0.0 else 0.0
		else: _weg = 0.5
	elif da:
		if _last == 0.0: Sfx.at("plopp", _k.global_position, -8, 0.06, 0.8)
		if _last < halt * 0.45 and _last + dt >= halt * 0.45: Sfx.at("ratchet", _k.global_position, -6, 0.05, 1.5); Game.buzz(20, 0.4)
		_last += dt; if _last > halt: _weg = 2.0; _v = 0.0; _last = 0.0; Sfx.at("rutsch", _k.global_position, -4, 0.05, 1.2); Game.buzz(50, 0.8)
	else: _last = maxf(0.0, _last - dt * 2.0)
	_stell()
