class_name Kugel
extends MeshInstance3D
## Kaugummikugel aus dem Kugelspucker. Mit Ziel fliegt sie genau hin, ohne Ziel im flachen Bogen, prallt ab und kullert aus.
const TEMPO := 25.0
const R := 0.09
const WEIT := 20.0
const FARBEN := ["l_himbeer", "z_zitrone", "z_minze", "r_weiss", "r_orange"]
static var _form: SphereMesh
var v := Vector3.ZERO
var ziel: Node3D
var by: Nilo
var _t := 0.0
var _prall := 0
var _weg := false

static func los(von: Vector3, dir: Vector3, z: Node3D, n: Nilo, farbe: int) -> void:
	if _form == null: _form = SphereMesh.new(); _form.radius = R; _form.height = R * 2.0; _form.radial_segments = 16; _form.rings = 8
	var k := Kugel.new(); k.mesh = _form; k.material_override = load("res://assets/materials/%s.tres" % FARBEN[farbe % FARBEN.size()]); k.by = n; k.ziel = z; n.get_parent().add_child(k); k.global_position = von; k.reset_physics_interpolation()
	k.v = ((punkt(z) - von).normalized() if z else (dir + Vector3.UP * 0.07).normalized()) * TEMPO
static func punkt(n: Node3D) -> Vector3: return n.maul() if n is Grossbeisser else (n.mitte() if n.has_method("mitte") else n.global_position + Vector3.UP * (0.0 if n is Knacknuss else 0.5))
## Lohnt es sich, darauf zu schiessen? Was nur auf Stampfer oder die Flamme hoert, zaehlt nicht mit
static func taugt(n: Node3D) -> bool:
	if n is Grossbeisser: return n.offen()
	if n is Knacknuss: return n.boss.klebt()
	return not (n is Buddel or n is Schalter or n is Sammel or n is Bommel)
## Zielhilfe: das naechste lohnende Ziel im Kegel vor ihm, das nicht hinter einer Wand steckt
static func sucht(n: Nilo, von: Vector3, dir: Vector3) -> Node3D:
	var best: Node3D = null; var wert := 1e9
	for q: Node3D in n.get_tree().get_nodes_in_group("hittable"):
		if not taugt(q): continue
		var d := punkt(q) - von; var fl := Vector3(d.x, 0, d.z); var l := fl.length(); if l > WEIT or l < 0.2 or absf(d.y) > maxf(2.0, l * 0.75): continue
		var gerade := (fl / l).dot(dir); if gerade < (0.80 if q is Grossbeisser else 0.88) and not (l < 2.0 and gerade > 0.4): continue
		var w := l * (1.0 + (1.0 - gerade) * 9.0); if w >= wert: continue
		var h := n.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(von, punkt(q), 1)); if h and h.collider != q and not h.collider is Knacknuss: continue
		best = q; wert = w
	return best

func _physics_process(dt: float) -> void:
	if _weg: return
	_t += dt; var a := global_position
	if ziel != null and is_instance_valid(ziel) and ziel.is_in_group("hittable") and taugt(ziel):
		var z := punkt(ziel); global_position = a.move_toward(z, TEMPO * dt); v = (z - a).normalized() * TEMPO; if global_position.distance_to(z) < 0.30: _treffer(ziel)
		return
	ziel = null; v.y -= (7.0 if _prall == 0 else 26.0) * dt; var b := a + v * dt
	for q: Node in get_tree().get_nodes_in_group("hittable"):              # die Scheibe selbst hat keinen Koerper, nur ihr Bein
		if q is Zielscheibe and Geometry3D.get_closest_point_to_segment(q.mitte(), a, b).distance_to(q.mitte()) < 0.5: _treffer(q); return
	var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b + v.normalized() * R, 1 | 4))
	if h:
		if _prall == 0 and h.collider.has_method("hit"): _treffer(h.collider); return
		_prall += 1; if _prall < 4: Sfx.at("bounce", a, -13 - _prall * 3, 0.1, 2.3)
		global_position = h.position + h.normal * R; v = v.bounce(h.normal) * Vector3(0.5, 0.42, 0.5); if v.length() < 1.2: v = Vector3.ZERO
	else: global_position = b
	if _t > 1.7 or global_position.y < -0.4: _ende()
func _treffer(n: Node3D) -> void: Sfx.at("klatsch", global_position, -5, 0.12); Fx.burst("gummi", global_position, 1.0); n.hit("kugel", by); _weg = true; queue_free()
func _ende() -> void: _weg = true; var t := create_tween(); t.tween_property(self, "scale", Vector3.ONE * 0.01, 0.2); t.tween_callback(queue_free)
