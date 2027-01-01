class_name Blubberhupe
extends Node3D
## Fuenfter Aufsatz: eine Ballhupe. Ein runder Schallring laeuft zwoelf Meter weit nach allen Seiten. Alles in der Gruppe "hupbar" bekommt
## hupe(von, abstand), sobald der Ring bei ihm ankommt. Oktavias Toene wirft nur zurueck, wer genau im richtigen Moment hupt (Tonring.hupe).
const WEIT := 12.0
const TEMPO := 34.0
signal gehupt
var p: Nilo
var zuletzt := -9.0                     ## Spielzeit beim letzten Hupen
var _w: Array[Dictionary] = []          ## laufende Ringe: ort, r, hat
var _netze: Array[MeshInstance3D] = []
func _init(n: Nilo) -> void: p = n
func _ready() -> void:
	for i in 3:
		var o := MeshInstance3D.new(); var k := SphereMesh.new(); k.radius = 1.0; k.height = 2.0; k.radial_segments = 40; k.rings = 20; o.mesh = k; var w := ShaderMaterial.new(); w.shader = load("res://shaders/schallwelle.gdshader"); w.render_priority = 5; o.material_override = w; o.visible = false; o.top_level = true
		o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(o); _netze.append(o)
func mitte() -> Vector3: return p.global_position + Vector3.UP * 0.72
func los() -> void:
	Game.kalt["hupe"] = float(Aufsaetze.LISTE.hupe.kalt); zuletzt = Time.get_ticks_msec() / 1000.0; Sfx.play("hupe", -4, 0.03); p.n0l1.schuss(); Game.buzz(26, 0.6); p._squash_v = 1.6; var nass: bool = p.st == Nilo.S.SWIM
	Fx.burst("blubber" if nass else "dust", p.n0l1.muendung(), 1.1 if nass else 0.4); _w.append({"ort": mitte(), "r": 0.3, "hat": {}, "nass": nass}); if _w.size() > 3: _w.pop_front()
	if p.st == Nilo.S.NORMAL and p.is_on_floor() and Vector2(p.velocity.x, p.velocity.z).length() < 1.0: p.act("schuss", 0.03); p._anim_hold = 0.20
	gehupt.emit()
func _physics_process(dt: float) -> void:
	if _w.is_empty(): return
	for w in _w:
		w.r += TEMPO * dt
		for q in get_tree().get_nodes_in_group("hupbar"):
			if w.hat.has(q.get_instance_id()): continue
			var o: Vector3 = q.mitte() if q.has_method("mitte") else q.global_position; var d := o.distance_to(w.ort) - float(q.get_meta("dick", 0.0))
			if d <= minf(w.r, WEIT): w.hat[q.get_instance_id()] = true; q.hupe(w.ort, maxf(0.0, d))
	_w = _w.filter(func(w: Dictionary) -> bool: return w.r < WEIT)
func _process(_dt: float) -> void:
	for i in _netze.size():
		var n := _netze[i]; n.visible = i < _w.size(); if not n.visible: continue
		var k := clampf(_w[i].r / WEIT, 0.0, 1.0); n.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * _w[i].r), _w[i].ort); (n.material_override as ShaderMaterial).set_shader_parameter("k", k); (n.material_override as ShaderMaterial).set_shader_parameter("nass", 1.0 if _w[i].nass else 0.0)
func einpacken() -> void: _w.clear(); for n in _netze: n.visible = false
