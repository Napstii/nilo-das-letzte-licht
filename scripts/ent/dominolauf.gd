class_name Dominolauf
extends Node3D
## Oben ueber die Dominosteine rennen, waehrend hinter einem einer nach dem anderen umkippt.
@export var steine: Array = []            ## [x, z, Hoehe] in Weltkoordinaten, der Boden ist ueberall gleich hoch
@export var boden := 9.0
@export var takt := 0.64
class Stein:
	var b: AnimatableBody3D; var h := 0.0; var o := Vector3.ZERO; var r := Vector3.FORWARD; var d := 3.1; var k := 0.0; var faellt := -1.0; var klack := false
var _s: Array[Stein] = []
var _z := 0                                ## 0 steht, 1 faellt, 2 liegt, 3 stellt sich auf
var _vorn := 0
var _t := 0.0
var _ab := 0.0
func _ready() -> void:
	for i in steine.size():
		var q: Array = steine[i]; var n: Array = steine[mini(i + 1, steine.size() - 1)]; var v: Array = steine[maxi(i - 1, 0)]; var s := Stein.new(); s.o = Vector3(q[0], boden, q[1]); s.h = q[2]; var ri := Vector3(n[0] - q[0], 0, n[1] - q[1]) if i < steine.size() - 1 else Vector3(q[0] - v[0], 0, q[1] - v[1]); s.d = ri.length(); s.r = ri.normalized()
		s.b = AnimatableBody3D.new(); s.b.sync_to_physics = true; s.b.collision_layer = 1; s.b.add_to_group("glatt"); s.b.add_to_group("duenn"); add_child(s.b); var m := Ent.glb("domino%d" % int(s.h)); for c in m.find_children("*", "StaticBody3D", true, false): c.free()
		s.b.add_child(m); Ent.frei(m); Ent.box(s.b, Vector3(2.5, s.h, 0.95), Vector3(0, s.h * 0.5, 0)); _s.append(s); _setz(s)
## k 0 = steht, 1 = an den naechsten gelehnt, 2 = ganz unten
func _setz(s: Stein) -> void:
	var lehn := asin(clampf((s.d - 0.95) / s.h, 0.0, 0.95)); var w := lerpf(0.0, lehn, clampf(s.k, 0.0, 1.0)) + clampf(s.k - 1.0, 0.0, 1.0) * maxf(0.0, deg_to_rad(64.0) - lehn); var kante := s.o + s.r * 0.475; var dr := Basis(Vector3.UP.cross(s.r).normalized(), w) * Basis(Vector3.UP, atan2(s.r.x, s.r.z))
	s.b.global_transform = Transform3D(dr, kante - Basis(Vector3.UP.cross(s.r).normalized(), w) * (s.r * 0.475))
func drauf() -> int:
	var p := Game.player; if not p.is_on_floor(): return -1
	for i in _s.size(): var d := p.global_position - _s[i].b.global_position; if Vector2(d.x, d.z).length() < 1.7 and d.y > _s[i].h - 0.5: return i
	return -1
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or (_z == 0 and p.global_position.distance_to(_s[0].o) > 60.0): return
	_t += dt; var a := drauf() if _z < 2 else -1; _ab = 0.0 if a >= 0 or (_z == 1 and not p.is_on_floor()) else _ab + dt
	match _z:
		0: if a >= 0 and Game.state == Game.State.PLAY: _z = 1; _vorn = maxi(0, a - 1); _t = -0.9; _wackel(_s[_vorn])
		1:
			if _vorn < _s.size() and _t >= 0.0: _s[_vorn].faellt = 0.0; _vorn += 1; _t -= takt * (1.0 if _vorn < 10 else 0.9); if _vorn < _s.size(): _wackel(_s[_vorn])
			if _vorn >= _s.size() and _s[-1].k >= 1.0 or _ab > 3.0: _z = 2; _t = 0.0
		2: if _t > 2.2: _z = 3; _t = 0.0
		3:
			var fertig := true
			for i in _s.size(): if _s[i].k > 0.0 and _t > i * 0.05:
				fertig = false; if p.global_position.distance_to(_s[i].o) < 2.6 and p.global_position.y < boden + 1.5: p.global_position += (p.global_position - _s[i].o).normalized() * Vector3(1, 0, 1) * dt * 5.0
				_s[i].k = maxf(0.0, _s[i].k - dt * 3.0); _s[i].faellt = -1.0; _s[i].klack = false; _setz(_s[i]); if _s[i].k == 0.0 and i % 3 == 0: Sfx.at("klopf", _s[i].o, -10, 0.1, 1.1)
			if fertig or _t > 8.0: _z = 0; for s in _s: s.faellt = -1.0; s.k = 0.0; s.klack = false; _setz(s)
	if _z in [1, 2]:
		for i in _s.size():
			var s := _s[i]; if s.faellt < 0.0: continue
			s.faellt += dt; var frei := i < _s.size() - 1 and _s[i + 1].faellt > 0.0; s.k = minf(s.k + dt * (0.5 + s.faellt * 5.0), 1.0 if not frei else minf(2.0, 1.0 + _s[i + 1].k * 0.8)); _setz(s)
			if not s.klack and s.k >= 1.0: s.klack = true; Sfx.at("klopf", s.o + Vector3.UP * s.h, -1, 0.06, 0.62 - s.h * 0.03); Fx.burst("dust", s.o + s.r * 1.4 + Vector3.UP * s.h * 0.7, 0.8)
func _wackel(s: Stein) -> void:
	var m := s.b.get_child(0) as Node3D; var t := create_tween()
	for i in 3: t.tween_property(m, "rotation:x", 0.02, 0.05); t.tween_property(m, "rotation:x", -0.015, 0.05)
	t.tween_property(m, "rotation:x", 0.0, 0.05)
