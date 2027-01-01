class_name Kugel
extends MeshInstance3D
## Kaugummikugel aus dem Kugelspucker. Mit Ziel fliegt sie genau hin, ohne Ziel im flachen Bogen, prallt ab und kullert aus. Gezielte fliegen schneller und geradeaus.
const TEMPO := 25.0
const R := 0.09
const GEZIELT := 36.0
const WEIT := 20.0
const FARBEN := ["l_himbeer", "z_zitrone", "z_minze", "r_weiss", "r_orange"]
static var _form: SphereMesh
var v := Vector3.ZERO
var ziel: Node3D
var by: Nilo
var _t := 0.0
var _prall := 0
var _weg := false
var _gez := false
var _tempo := TEMPO

static func los(von: Vector3, dir: Vector3, z: Node3D, n: Nilo, farbe: int, gezielt := false) -> void:
	if _form == null: _form = SphereMesh.new(); _form.radius = R; _form.height = R * 2.0; _form.radial_segments = 16; _form.rings = 8
	var k := Kugel.new(); k.mesh = _form; k.material_override = load("res://assets/materials/%s.tres" % FARBEN[farbe % FARBEN.size()]); k.by = n; k.ziel = z; n.get_parent().add_child(k); k.global_position = von; k.reset_physics_interpolation()
	k._gez = gezielt; k._tempo = GEZIELT if gezielt else TEMPO; k.v = ((punkt(z) - von).normalized() if z else (dir if gezielt else dir + Vector3.UP * 0.07).normalized()) * k._tempo
static func punkt(n: Node3D) -> Vector3: return n.mitte() if n.has_method("mitte") else n.global_position + Vector3.UP * 0.5
## Lohnt es sich, darauf zu schiessen? Was nur auf Stampfer oder die Flamme hoert, zaehlt nicht mit
static func taugt(n: Node3D) -> bool:
	if n is Schwachstelle: return n.offen()
	return n.is_in_group("hittable") and not n.has_meta("kein_ziel") and not (n is Buddel or n is Schalter or n is Sammel or n is Bommel or n is Grossbeisser)
## Alles, was beim Zielen zaehlt. Schwachstellen trifft man nur so, die Hilfe aus der Huefte sucht sie nicht
static func alle(t: SceneTree) -> Array: return (t.get_nodes_in_group("hittable") + t.get_nodes_in_group("schwach")).filter(taugt)
static func dicke(n: Node3D) -> float: return n.radius() if n.has_method("radius") else 0.45
static func frei(n: Nilo, von: Vector3, q: Node3D) -> bool:
	var h := n.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(von, punkt(q), 1)); return h.is_empty() or h.collider == q or h.position.distance_to(punkt(q)) < dicke(q)
## Was liegt unter dem Fadenkreuz? Stick und Daumen duerfen etwas weiter daneben liegen als die Maus
static func visier(n: Nilo, o: Vector3, f: Vector3) -> Node3D:
	var best: Node3D = null; var wert := 1.0; var gnade: float = {"key": 0.008, "pad": 0.030}.get(Game.device, 0.040)
	for q: Node3D in alle(n.get_tree()):
		var d := punkt(q) - o; var l := d.length(); if l > WEIT + 8.0 or d.dot(f) < 1.0: continue
		var a := d.angle_to(f) / (atan(dicke(q) / l) + gnade); if a < wert and frei(n, o + f * 2.0, q): best = q; wert = a
	return best
## Zielhilfe: das naechste lohnende Ziel im Kegel vor ihm, das nicht hinter einer Wand steckt
static func sucht(n: Nilo, von: Vector3, dir: Vector3) -> Node3D:
	var best: Node3D = null; var wert := 1e9
	for q: Node3D in n.get_tree().get_nodes_in_group("hittable"):
		if not taugt(q): continue
		var d := punkt(q) - von
		if dir.y != 0.0:                                                       # im Wasser zaehlt auch die Hoehe
			var g := d.normalized().dot(dir); var w3 := d.length() * (1.0 + (1.0 - g) * 40.0); if d.length() < WEIT and g > 0.88 and w3 < wert and frei(n, von, q): best = q; wert = w3
			continue
		var fl := Vector3(d.x, 0, d.z); var l := fl.length(); if l > WEIT or l < 0.2 or absf(d.y) > maxf(2.0, l * 0.75): continue
		var gerade := (fl / l).dot(dir); if gerade < 0.88 and not (l < 2.0 and gerade > 0.4): continue
		var w := l * (1.0 + (1.0 - gerade) * 9.0); if w >= wert: continue
		if not frei(n, von, q): continue
		best = q; wert = w
	return best

func _physics_process(dt: float) -> void:
	if _weg: return
	_t += dt; var a := global_position
	if ziel != null and is_instance_valid(ziel) and taugt(ziel):
		var z := punkt(ziel); global_position = a.move_toward(z, _tempo * dt); v = (z - a).normalized() * _tempo; if global_position.distance_to(z) < 0.30: _treffer(ziel)
		return
	ziel = null; v.y -= (26.0 if _prall > 0 else (0.0 if _gez and _t < 0.9 else 7.0)) * dt; var b := a + v * dt
	for q: Node3D in alle(get_tree()):                                     # Scheiben und Schwachstellen haben keinen Koerper, nur eine Mitte und einen Halbmesser
		if q.has_method("radius") and Geometry3D.get_closest_point_to_segment(q.mitte(), a, b).distance_to(q.mitte()) < q.radius(): _treffer(q); return
	for q: Schwachstelle in get_tree().get_nodes_in_group("schwach"):      # von der Schutzbrille prallt sie ab
		if q.zu and q.is_visible_in_tree() and v.dot(q.mitte() - a) > 0.0 and Geometry3D.get_closest_point_to_segment(q.mitte(), a, b).distance_to(q.mitte()) < q.radius(): q.prallt.emit(); Fx.burst("spark", a, 0.8); _prall += 1; global_position = a; v = v.bounce((a - q.mitte()).normalized()) * 0.35; return
	var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b + v.normalized() * R, 1 | 4))
	if h:
		if _prall == 0 and h.collider.has_method("hit"): _treffer(h.collider); return
		_prall += 1; if _prall < 4: Sfx.at("bounce", a, -13 - _prall * 3, 0.1, 2.3)
		global_position = h.position + h.normal * R; v = v.bounce(h.normal) * Vector3(0.5, 0.42, 0.5); if v.length() < 1.2: v = Vector3.ZERO
	else: global_position = b
	if _t > 1.7 or (global_position.y < -0.4 and global_position.y > -60.0): _ende()
func _treffer(n: Node3D) -> void:
	Sfx.at("klatsch", global_position, -5, 0.12); Fx.burst("gummi", global_position, 1.0); n.hit("kugel", by); if n is Schwachstelle or n is Zielscheibe or n is Grummel: Game.hud.visier.treffer()
	_weg = true; queue_free()
func _ende() -> void: _weg = true; var t := create_tween(); t.tween_property(self, "scale", Vector3.ONE * 0.01, 0.2); t.tween_callback(queue_free)
