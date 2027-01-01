class_name Weideschaf
extends Node3D
## Schaf auf der Weide: laeuft herum, schaut, und wenn es dunkel wird, schlaeft es ein. Auf dem Ruecken federt man.
@export var dunkel := false
var _m: Node3D
var _a: AnimationPlayer
var _o := Vector3.ZERO
var _z := Vector3.ZERO
var _t := 0.0
var _st := ""
var _zz := 0.0
var _ruhe := 0.0
const GR := 1.3
func _ready() -> void:
	_m = Ent.glb("schaf_schwarz" if dunkel else "schaf"); _m.scale = Vector3.ONE * GR; add_child(_m); _a = _m.find_child("AnimationPlayer", true, false); _o = position; _z = position; _t = randf_range(0.5, 4.0); var k := hash(position)
	for i in 7: var q := _m.find_child(["muetze", "brille", "schleife", "socke1", "socke2", "socke3", "socke4"][i], true, false) as Node3D; if q: q.visible = (k >> mini(i, 3)) % 3 == 0
	_an("idle"); _a.advance(randf() * 2.0)
func _an(a: String) -> void: if a != _st: _st = a; _a.play(a, 0.3)
func _process(dt: float) -> void:
	var p := Game.player; if p == null: return
	var d := p.global_position - global_position; if d.length() > 70.0: return
	_ruhe -= dt
	if Nacht.drin(global_position, 0.0) or Game.level.get("abend") > 1.5:
		_an("schlaf"); _zz -= dt; if _zz <= 0.0 and d.length() < 24.0: _zz = 1.6; Zz.los(global_position + Vector3.UP * 1.9)
		return
	if Vector2(d.x, d.z).length() < 0.95 and d.y > 0.9 and d.y < 2.1 and p.velocity.y < -0.5 and _ruhe <= 0.0: _ruhe = 0.3; p.bounce(3.0); Sfx.at("maeh", global_position, -6, 0.15, 1.2); _m.scale = Vector3(1.25, 0.75, 1.25) * GR; create_tween().tween_property(_m, "scale", Vector3.ONE * GR, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_t -= dt; var w := (_z - position) * Vector3(1, 0, 1)
	if w.length() > 0.2:
		_an("walk"); position += w.normalized() * 1.1 * dt; rotation.y = lerp_angle(rotation.y, atan2(w.x, w.z), 1.0 - exp(-dt * 4.0)); var y: float = Game.level.boden.hoehe(position.x, position.z, 1.5); if y > -50.0: position.y = y
		if _t < -9.0: _z = position
		return
	_an("idle"); if _t > 0.0: return
	_t = randf_range(2.5, 8.0); if randf() < 0.25 and d.length() < 22.0: Sfx.at("maeh", global_position, -14, 0.2)
	var q := _o + Vector3(randf_range(-4, 4), 0, randf_range(-4, 4)); var h: float = Game.level.boden.hoehe(q.x, q.z, 1.5); var bo: Boden = Game.level.boden
	if h > -50.0 and absf(h - position.y) < 1.2 and not bo.besetzt(q.x, q.z) and not bo.besetzt((q.x + position.x) * 0.5, (q.z + position.z) * 0.5): _z = Vector3(q.x, h, q.z)
