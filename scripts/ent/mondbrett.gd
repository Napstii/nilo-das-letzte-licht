class_name Mondbrett
extends AnimatableBody3D
## Malerbrett an vier Luftballons. Wartet oben auf dem Mond und faehrt mit Nilo hinunter. Ab dann kommt es, wenn er an der anderen Station steht.
@export var wege: Array[Vector3] = []      ## Stationen und Ecken von unten nach oben, Weltkoordinaten
const TEMPO := 7.0
var _c := Curve3D.new()
var _s := 0.0
var _v := 0.0
var _ziel := 0.0
var _t := 0.0
var _u := 0.0
var _frei := false
func _ready() -> void:
	add_to_group("mondbrett"); add_to_group("fahrend"); sync_to_physics = true; collision_layer = 1; var m := Ent.glb("malerbrett")
	for b: Node in m.find_children("*", "StaticBody3D", true, false): b.free()
	add_child(m); var f := CollisionShape3D.new(); var k := ConvexPolygonShape3D.new(); var e := PackedVector3Array(); for sx: float in [-1.0, 1.0]: for sz: float in [-1.0, 1.0]: e.append_array([Vector3(1.9 * sx, 0, 1.05 * sz), Vector3(2.2 * sx, -0.2, 1.35 * sz)])
	k.points = e; f.shape = k; add_child(f)      # die Kante laeuft schraeg aus, man geht einfach drauf
	_c.bake_interval = 0.2
	for i in wege.size(): var a := (wege[i] - wege[maxi(i - 1, 0)]); var b := (wege[mini(i + 1, wege.size() - 1)] - wege[i]); var r := minf(2.2, minf(a.length(), b.length()) * 0.5) if i > 0 and i < wege.size() - 1 else 0.0; var t := (a.normalized() + b.normalized()).normalized() * r; _c.add_point(wege[i], -t, t)
	_frei = Game.erledigt("traum", "mond1") or Game.has_light("traum", "mond1"); _s = 0.0 if _frei else _c.get_baked_length(); _ziel = _s; position = _c.sample_baked(_s)
func lang() -> float: return _c.get_baked_length()
func drauf() -> bool: var d := to_local(Game.player.global_position); return absf(d.x) < 2.0 and absf(d.z) < 1.2 and d.y > -0.25 and d.y < 0.5 and Game.player.is_on_floor()
func nach_unten() -> void: _ziel = 0.0; _frei = true
func _physics_process(dt: float) -> void:
	_u += dt; var p := Game.player; if p == null: return
	if Game.state == Game.State.PLAY and is_equal_approx(_s, _ziel) and not p._dead:
		if drauf():
			_t += dt; if _t > 0.55: _t = 0.0; _frei = true; _ziel = lang() if _s < 1.0 else 0.0; Sfx.at("crate", global_position, -8, 0.05, 1.2); Game.buzz(20, 0.4)
		elif _frei:
			var hier := p.global_position.distance_to(global_position); var dort := p.global_position.distance_to(_c.sample_baked(lang() - _s)); _t = _t + dt if dort < 16.0 and dort < hier and p.is_on_floor() and not _rollt() else 0.0; if _t > 1.2: _t = 0.0; _ziel = lang() - _s
		else: _t = 0.0
	var rest := absf(_ziel - _s); if rest > 0.0: _v = minf(move_toward(_v, TEMPO, dt * 5.0), maxf(0.3, sqrt(rest * 2.0 * 4.0))); _s = move_toward(_s, _ziel, _v * dt)
	else: _v = 0.0
	position = _c.sample_baked(_s) + Vector3.UP * 0.07 * sin(_u * 1.7) * smoothstep(0.0, 1.5, _s)       # unten liegt es auf, da hebt es niemanden ueber die Kante
func _rollt() -> bool: return get_tree().get_nodes_in_group("mondlauf").any(func(m: Mondlauf) -> bool: return m.laeuft)
