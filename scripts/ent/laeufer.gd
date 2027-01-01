class_name Laeufer
extends Node3D
## Haengebrett an der Gardinenstange, davor ein aufgerollter Teppichlaeufer. Alle drei Scheiben getroffen: er rollt sich bis zu den Buechern aus, und nach ein paar Sekunden von unten her wieder ein.
const BREIT := 2.9
const HALT := 5.5
const AUF := 0.75
const ZU := 1.35
@export var unten := Vector3.ZERO        ## wo das lose Ende aufliegt, vom Brett aus gesehen
@export var oben := Vector3(0, -0.04, 1.6)
var z := 0                               ## 0 eingerollt, 1 rollt aus, 2 liegt, 3 rollt ein
var t := 0.0
var _l := 1.0
var _bahn: Node3D
var _stueck: Array[Node3D] = []
var _form: Array[CollisionShape3D] = []
var _rolle: Node3D
var _franse: Node3D
var _scheiben: Array = []                ## je [Koerper, Gelenk, getroffen, Schwung]
var _dreh := 0.0
func _ready() -> void:
	var b := StaticBody3D.new(); b.collision_layer = 1; b.add_to_group("glatt"); add_child(b); b.add_child(Ent.glb("haengebrett")); Ent.box(b, Vector3(4.4, 0.42, 3.4), Vector3(0, -0.21 + 0.05, 0))
	var d := unten - oben; _l = d.length(); var v := d / _l; var q := Vector3.UP.cross(v).normalized(); _bahn = Node3D.new(); add_child(_bahn); _bahn.position = oben; _bahn.basis = Basis(q, v.cross(q), v)
	var n := int(round(_l / 0.5)); var k := _l / (n * 0.5)
	for i in n: var s := Ent.glb("laeufer_bahn"); s.scale.z = k; s.position.z = (i + 0.5) * 0.5 * k; _bahn.add_child(s); _stueck.append(s)
	var w := StaticBody3D.new(); w.collision_layer = 1; _bahn.add_child(w); var m := int(ceil(_l / 1.0))
	for i in m: _form.append(Ent.box(w, Vector3(BREIT, 0.16, _l / m + 0.02), Vector3(0, -0.08, (i + 0.5) * _l / m)))
	_rolle = Ent.glb("laeufer_rolle"); _bahn.add_child(_rolle); _franse = Ent.glb("laeufer_franse"); _franse.rotation.y = PI; _bahn.add_child(_franse)
	var h := Ent.glb("laeufer_halter"); h.position = Vector3(0, 0, -1.45); h.scale.y = 1.42; add_child(h)
	for i in 3:
		var c := Laeuferscheibe.new(); c.zu = self; c.nr = i; c.collision_layer = 4; c.position = Vector3((i - 1) * 1.28, 3.66 - 0.09 * absf(i - 1), -1.45); var g := Ent.glb("laeufer_scheibe"); g.rotation.y = PI; var u := Node3D.new(); u.add_child(g); c.add_child(u); add_child(c); _scheiben.append([c, u, false, 0.0])
	_zeig(0.0)
## k = so viel der Strecke liegt, vom Brett aus
func _zeig(k: float) -> void:
	var n := _stueck.size(); for i in n: _stueck[i].visible = (i + 0.35) / n < k
	for i in _form.size(): _form[i].disabled = (i + 0.9) / _form.size() > k
	var r := 0.16 + 0.62 * sqrt(maxf(0.0, 1.0 - k)); _rolle.scale = Vector3(1, r, r); _rolle.position = Vector3(0, r - 0.10 if k > 0.02 else r * 0.55, maxf(k * _l, 0.05)); _rolle.visible = k < 0.995; _rolle.rotation.x = _dreh; _franse.visible = k >= 0.995; _franse.position = Vector3(0, 0, _l)
	_kk = k
var _kk := 0.0
func liegt() -> bool: return z == 2 or z == 3
func treffer(nr: int) -> void:
	var s: Array = _scheiben[nr]; if s[2] or z != 0: return
	s[2] = true; (s[0] as Node3D).remove_from_group("hittable"); create_tween().tween_property(s[1], "rotation:x", -1.5, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Sfx.at("scheibe", (s[0] as Node3D).global_position, 1, 0.04, 1.0 + 0.12 * _scheiben.filter(func(q: Array) -> bool: return q[2]).size()); Fx.burst("spark", (s[0] as Laeuferscheibe).mitte(), 0.9); t = 0.0
	if _scheiben.all(func(q: Array) -> bool: return q[2]): z = 1; t = 0.0; Sfx.at("laeufer_auf", global_position, 1, 0.03)
func _hoch() -> void:
	for s: Array in _scheiben:
		if not s[2]: continue
		s[2] = false; (s[0] as Node3D).add_to_group("hittable"); create_tween().tween_property(s[1], "rotation:x", 0.0, 0.3).set_trans(Tween.TRANS_BACK)
func _physics_process(dt: float) -> void:
	t += dt; var w := Time.get_ticks_msec() * 0.001; for i in 3: if not _scheiben[i][2]: (_scheiben[i][1] as Node3D).rotation.x = 0.16 * sin(w * 2.1 + i * 1.7)
	match z:
		0: if t > 7.0 and _scheiben.any(func(q: Array) -> bool: return q[2]): _hoch(); Sfx.at("switch", global_position, -6)
		1:
			var k := minf(1.0, t / AUF); k = k * k * (3.0 - 2.0 * k) if k < 1.0 else 1.0; _dreh += dt * 9.0; _zeig(k)
			if t >= AUF: z = 2; t = 0.0; Sfx.at("laeufer_plumps", _bahn.to_global(Vector3(0, 0, _l)), 0, 0.03); Fx.burst("dust", _bahn.to_global(Vector3(0, 0.1, _l)), 1.1)
		2:
			var r := HALT - t; if r < 3.0 and fmod(r, 1.0 if r > 1.5 else 0.5) < dt: Sfx.at("tick", global_position, -4, 0.0, 1.0 if r > 1.5 else 1.3)
			_bahn.position = oben + Vector3.UP * (0.03 * sin(t * 40.0) if r < 0.8 else 0.0)
			if r <= 0.0: z = 3; t = 0.0; _bahn.position = oben; Sfx.at("laeufer_zu", global_position, 0, 0.03)
		3: _dreh -= dt * 8.0; _zeig(maxf(0.0, 1.0 - t / ZU)); if t >= ZU: z = 0; t = 0.0; _zeig(0.0); _hoch()
class Laeuferscheibe extends StaticBody3D:
	var zu: Laeufer
	var nr := 0
	func _ready() -> void: Ent.cyl(self, 0.56, 0.14, -0.68); add_to_group("hittable"); set_meta("dash_r", 0.0); set_meta("pound_r", 0.0); (get_child(get_child_count() - 1) as CollisionShape3D).rotation.x = PI / 2
	func mitte() -> Vector3: return to_global(Vector3(0, -0.68, 0.0))
	func radius() -> float: return 0.62
	func hit(kind: String, _by: Node3D) -> void: if kind in ["kugel", "funke"]: zu.treffer(nr)
