class_name Nadelritt
extends Node3D
## Riesennadel, die an einem Faden durch die Luft naeht. Wer aufspringt, reitet mit. Sie sticht durch Laken und Rahmen, Nilo muss oben drueber.
@export var bahn: Array[Vector3] = []          ## Weltpunkte
@export var tempo := 7.4
@export var warte := 3.0
var _n: AnimatableBody3D
var _c := Curve3D.new()
var _s := 0.0
var _z := 0                                    ## 0 wartet, 1 faehrt, 2 zurueck
var _t := 0.0
var _stiche: Array[Node3D] = []
const LANG := 5.0
func _ready() -> void:
	_c.bake_interval = 0.25; for i in bahn.size(): var v := (bahn[mini(i + 1, bahn.size() - 1)] - bahn[maxi(i - 1, 0)]) / 6.0; _c.add_point(bahn[i], -v, v)
	_n = AnimatableBody3D.new(); _n.sync_to_physics = true; _n.collision_layer = 1; _n.add_to_group("glatt"); add_child(_n); var m := Ent.glb("riesennadel"); m.scale = Vector3(1.55, 1.3, 1.1); _n.add_child(m); Ent.box(_n, Vector3(1.15, 0.5, 9.6), Vector3(0, 0.12, 0)); _s = LANG; _setz()
	var i := 0; var st := 0.0
	while st < lang(): var f := Ent.glb("fadenstich"); f.scale = Vector3.ONE * 0.9; add_child(f); f.global_transform = lage(st); f.visible = false; _stiche.append(f); st += 3.0; i += 1
func lang() -> float: return _c.get_baked_length()
func ort(s: float) -> Vector3: return _c.sample_baked(clampf(s, 0.0, lang()))
func lage(s: float) -> Transform3D: var a := ort(s - 0.6); var b := ort(s + 0.6); var f := (b - a).normalized() if a.distance_to(b) > 0.01 else Vector3.FORWARD; return Transform3D(Basis.looking_at(f, Vector3.UP), ort(s))
func _setz() -> void:
	var a := ort(_s - LANG); var b := ort(_s + LANG); var f := (b - a).normalized(); _n.global_transform = Transform3D(Basis.looking_at(f, Vector3.UP), (a + b) * 0.5)
func drauf() -> bool: var p := Game.player; var l := _n.global_transform.affine_inverse() * p.global_position; return absf(l.x) < 1.0 and absf(l.z) < 5.2 and l.y > 0.0 and l.y < 0.9 and p.is_on_floor()
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	match _z:
		0:
			_t = _t + dt if drauf() and Game.state == Game.State.PLAY else 0.0
			if _t > 0.6: _z = 1; _t = 0.0; Sfx.at("nadel", _n.global_position, 0, 0.0)
		1:
			var v := tempo * smoothstep(0.0, 1.2, _t) * smoothstep(-0.5, 5.0, lang() - LANG - _s); _t += dt; _s += maxf(v, 0.4) * dt; _setz()
			for i in _stiche.size(): if not _stiche[i].visible and i * 3.0 < _s - LANG - 0.5: _stiche[i].visible = true; if i % 2 == 0: Sfx.at("tick", _stiche[i].global_position, -12, 0.1, 0.7)
			if _s >= lang() - LANG - 0.05: _z = 2; _t = 0.0
		2:
			_t += dt; if _t > warte and not (drauf() and _t < 12.0):
				Fx.burst("spark", _n.global_position, 1.0); _z = 0; _t = 0.0; _s = LANG; _setz(); _n.reset_physics_interpolation(); for f in _stiche: f.visible = false
				Fx.burst("spark", _n.global_position, 1.0)
	if _z == 1 and _t > 2.0 and p.global_position.distance_to(_n.global_position) > 26.0: _z = 2; _t = warte - 0.6      # abgefallen: kommt gleich zurueck
