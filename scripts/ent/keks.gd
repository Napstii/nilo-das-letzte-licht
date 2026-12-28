class_name BroeselKeks
extends AnimatableBody3D
## Keks, der kurz nach dem Betreten zerbroeselt und spaeter wiederkommt.
@export var halt := 0.65
@export var wieder := 3.2
var _c: CollisionShape3D
var _t := -1.0
var _weg := false
var _g: Node3D                       ## die ganze Platte
var _b: Array[Node3D] = []           ## neun Brocken
var _o: Array[Vector3] = []          ## ihre Lage im heilen Keks
var _v: Array[Vector3] = []
var _d: Array[Vector3] = []          ## Drehung
var _los: Array[float] = []          ## wann welcher Brocken faellt
func _ready() -> void:
	sync_to_physics = false; collision_layer = 1; _g = Ent.glb("keks")
	for b: StaticBody3D in _g.find_children("*", "StaticBody3D", true, false): b.free()
	add_child(_g); _c = Ent.cyl(self, 1.68, 0.42, -0.21); _g.rotation.y = position.x * 1.7; var m := Ent.glb("keks_bruch"); m.rotation = _g.rotation; add_child(m)
	for q in m.get_children(): if q is Node3D: _b.append(q); _o.append((q as Node3D).position); _v.append(Vector3.ZERO); _d.append(Vector3.ZERO); _los.append(0.0); (q as Node3D).visible = false
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	if _t == -INF: return
	if _t < 0.0:
		var d := p.global_position - global_position; if p.is_on_floor() and Vector2(d.x, d.z).length() < 1.75 and absf(d.y) < 0.35: _knacks(p.global_position)
		return
	_t += dt
	if not _weg:                                                         # Risse gehen auf, jeder Brocken wackelt fuer sich, der unter Nilos Fuss am meisten
		var k := clampf(_t / halt, 0.0, 1.0)
		for i in _b.size(): var o := _o[i]; var nah := clampf(1.3 - _b[i].global_position.distance_to(p.global_position), 0.0, 1.0); var q := _t * (46.0 + i * 5.0); _b[i].position = o + Vector3(o.x, 0, o.z) * 0.045 * k * k + Vector3(0, -0.05 * nah - 0.05 * k * float(i % 3) + sin(q) * 0.012 * k, 0); _b[i].rotation = Vector3(sin(q) * 0.030, 0, cos(q * 0.8) * 0.030) * (0.25 + k)
		if _t > halt: _brich(p)
		return
	var alle := _t > wieder
	for i in _b.size():
		if _t < _los[i] or alle: continue
		_v[i].y -= 22.0 * dt; _b[i].position += _v[i] * dt; _b[i].rotation += _d[i] * dt; _b[i].scale = Vector3.ONE * clampf((_los[i] + 1.5 - _t) * 2.5, 0.001, 1.0)
	if alle: _zurueck()
## Betreten: es knackt, aus der Platte werden Brocken mit feinen Rissen
func _knacks(von: Vector3) -> void:
	_t = 0.0; _g.visible = false; Sfx.at("keks", global_position, -4); Fx.burst("kruemel", von, 0.35)
	for i in _b.size(): _b[i].visible = true; _b[i].scale = Vector3.ONE; _b[i].position = _o[i]; _b[i].rotation = Vector3.ZERO
func _brich(p: Nilo) -> void:
	_weg = true; _t = 0.0; _c.disabled = true; Sfx.at("keks", global_position, 0, 0.1, 0.8); Sfx.at("crate", global_position, -9, 0.1, 1.3); Fx.burst("kruemel", global_position + Vector3.DOWN * 0.2, 1.0); Fx.burst("dust", global_position + Vector3.DOWN * 0.4, 1.2)
	for i in _b.size():                                                  # erst der Brocken unter ihm, dann die Nachbarn
		var weit := _b[i].global_position.distance_to(p.global_position); var o := Vector3(_o[i].x, 0, _o[i].z); _los[i] = clampf(weit * 0.075, 0.0, 0.28); _v[i] = o * randf_range(0.5, 1.1) + Vector3(0, randf_range(-1.2, 0.8), 0); _d[i] = Vector3(o.z, 0, -o.x) * randf_range(1.2, 3.2) + Vector3(randf_range(-1.6, 1.6), randf_range(-2.0, 2.0), randf_range(-1.6, 1.6))
## Die Brocken kommen von unten zurueck und fuegen sich ineinander, erst dann traegt er wieder
func _zurueck() -> void:
	_t = -INF; var tw := create_tween().set_parallel(); Sfx.at("keks", global_position, -14, 0.1, 1.5)
	for i in _b.size():
		var s := i * 0.035; _b[i].position = _o[i] * 1.9 + Vector3(0, -2.6, 0); _b[i].rotation = _d[i] * 0.5; _b[i].scale = Vector3.ONE * 0.01
		tw.tween_property(_b[i], "position", _o[i], 0.5).set_delay(s).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_property(_b[i], "rotation", Vector3.ZERO, 0.5).set_delay(s).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); tw.tween_property(_b[i], "scale", Vector3.ONE, 0.3).set_delay(s)
	tw.chain().tween_callback(func() -> void: _heil())
func _heil() -> void:
	_weg = false; _t = -1.0; _c.disabled = false; _g.visible = true; for q in _b: q.visible = false
	Sfx.at("tick", global_position, -14, 0.1, 0.7); Fx.burst("kruemel", global_position, 0.25)
