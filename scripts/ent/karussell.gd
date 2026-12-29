class_name Karussell
extends AnimatableBody3D
## Kettenlos, aber mit Pferden: dreht sich, sobald genug Lampen brennen. Vier Pferde sind ausgebuext und kommen einzeln zurueck.
@export var tempo := 0.42
var laeuft := false
var da := 2                      ## so viele Pferde stehen schon drauf
var _w := 0.0
var _t := 0.0
var _pf: Array[Node3D] = []
func _ready() -> void:
	sync_to_physics = true; collision_layer = 1; add_child(Ent.glb("karussell")); Ent.cyl(self, 5.55, 0.5, 0.25); Ent.cyl(self, 1.15, 5.0, 2.5); var prof := [[6.0, 4.85], [4.6, 5.5], [2.4, 6.5], [0.8, 7.6], [0.5, 8.3]]
	for i in 4:
		var v: PackedVector3Array = []; for q: Array in [prof[i], prof[i + 1]]: for j in 20: v.append(Vector3(cos(TAU * j / 20.0) * q[0], q[1], sin(TAU * j / 20.0) * q[0]))
		for j in 20: v.append(Vector3(cos(TAU * j / 20.0) * prof[i + 1][0], prof[i][1] - 0.05, sin(TAU * j / 20.0) * prof[i + 1][0]))
		var s := ConvexPolygonShape3D.new(); s.points = v; var c := CollisionShape3D.new(); c.shape = s; add_child(c)
	for i in 6: var a := TAU * i / 6.0; var h := Node3D.new(); h.rotation.y = -a; add_child(h); var p := Ent.glb("pferd"); p.position = Vector3(3.8, 1.75, 0); p.scale = Vector3.ONE * 0.95; h.add_child(p); _pf.append(p); p.visible = i % 3 == 0
	_pf = [_pf[0], _pf[3], _pf[1], _pf[4], _pf[2], _pf[5]]
func pferd() -> void:
	if da >= 6: return
	var p := _pf[da]; da += 1; p.visible = true; p.scale = Vector3.ONE * 0.02; create_tween().tween_property(p, "scale", Vector3.ONE * 0.95, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func alle() -> void: for i in _pf.size(): _pf[i].visible = true; da = 6
func _physics_process(dt: float) -> void:
	_w = move_toward(_w, tempo if laeuft else 0.0, dt * 0.12); if _w <= 0.0: return
	_t += dt * _w; rotation.y = fmod(_t, TAU); for i in _pf.size(): _pf[i].position.y = 1.75 + 0.32 * sin(_t * 5.0 + i * 1.9) * minf(1.0, _w / tempo)
