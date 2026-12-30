class_name Pixelalarm
extends Arena
## Pixelalarm: Reihen von Pixelviren ruecken seitwaerts und Schritt fuer Schritt nach unten vor. Schiessen mit dem Kugelspucker, ausweichen, hinter die Kloetze ducken.
const SP := 7
const RE := 4
const TIEFE := -13.0
var _v: Array[Pixelvirus] = []
var _x := 0.0
var _y := 0.0
var _dir := 1.0
var _takt := 0.0
var _bild := 0
var _schuss := 0.0
var _bolz: Array[Dictionary] = []
var _schutz: Array[Node3D] = []
var _mitte := Node3D.new()
var _alt := ""
func start_ort() -> Vector3: return to_global(Vector3(0, 0.05, 5))
func grenze() -> float: return 45.0
func _bau() -> void:
	flaeche(Vector3(24, 0.4, 12), Vector3(0, -0.2, 4), Color(0.15, 0.9, 0.5)); wand(Vector3(24, 0.4, 12), Vector3(0, -0.2, 4)); for s: float in [-1.0, 1.0]: wand(Vector3(1, 14, 14), Vector3(s * 12.5, 7, 4)); flaeche(Vector3(0.3, 1.0, 12), Vector3(s * 12.0, 0.3, 4), Color(0.2, 1.0, 0.6))
	wand(Vector3(26, 14, 1), Vector3(0, 7, 10.5)); wand(Vector3(26, 1.0, 0.6), Vector3(0, 0.5, -1.9)); var b := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(24, 0.16, 0.16); b.mesh = bm; b.position = Vector3(0, 0.3, -1.9); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(0.3, 1.7, 0.8); b.material_override = m; add_child(b)
	flaeche(Vector3(120, 70, 0.2), Vector3(0, 14, -30), Color(0.2, 0.35, 1.0), -0.25, 0.4, 3.0); flaeche(Vector3(120, 0.2, 60), Vector3(0, -7, -10), Color(0.35, 0.15, 0.9), 0.3, 0.6, 3.0)
	for q: Array in [[Vector3(-9, 6, 6), Color(0.5, 1.0, 0.8)], [Vector3(9, 6, 6), Color(0.6, 0.7, 1.0)], [Vector3(-8, 9, -8), Color(1.0, 0.4, 0.8)], [Vector3(8, 9, -8), Color(0.4, 0.8, 1.0)]]: lampe(q[0], q[1], 20.0, 3.0)
	add_child(_mitte); _mitte.position = Vector3(0, 5.0, TIEFE); _mitte.set_meta("mitte", _mitte.global_position)
func _neu() -> void:
	for q in _v: if is_instance_valid(q): q.queue_free()
	_v.clear()
	for r in RE: for s in SP: var q := Pixelvirus.new(); q.art = [0, 1, 1, 2][r]; q.spiel = self; q.set_meta("p", Vector2(s, r)); add_child(q); _v.append(q)
	_x = 0.0; _y = 0.0; _dir = 1.0; _stelle(); _klotz_neu(); _alt = Game.aufsatz; Game.aufsatz = "kugeln"; Game.changed.emit(); if Game.player.n0l1: Game.player.n0l1.stecke()
	Game.vorrat["kugeln"] = 8.0; Game.cam.boss_focus = _mitte
func _klotz_neu() -> void:
	for q in _schutz: if is_instance_valid(q): q.queue_free()
	_schutz.clear()
	for x: float in [-7.0, 0.0, 7.0]:
		for d: Array in [[-0.62, 0.0], [0.62, 0.0], [-0.62, 1.2], [0.62, 1.2]]: var b := StaticBody3D.new(); b.collision_layer = 1; b.add_to_group("glatt"); b.position = Vector3(x + d[0], 0.6 + d[1], 1.6); add_child(b); Ent.box(b, Vector3.ONE * 1.2); var m := Ent.glb("klotz3"); m.scale = Vector3.ONE * 0.6; b.add_child(m); _schutz.append(b)
func _nach_treffer() -> void:
	for q in _bolz: (q.n as Node3D).queue_free()
	_bolz.clear(); _y = maxf(0.0, _y - 2.0); _stelle(); _schuss = 1.5; _klotz_neu(); Game.vorrat["kugeln"] = 8.0
func _stelle() -> void: for q in _v: if not q.weg: var c: Vector2 = q.get_meta("p"); q.position = Vector3((c.x - (SP - 1) * 0.5) * 2.9 + _x, 10.4 - c.y * 2.2 - _y, TIEFE); q.rotation.z = 0.10 if (_bild + int(c.x)) % 2 == 0 else -0.10
func getroffen(q: Pixelvirus) -> void:
	_v.erase(q)
	if _v.is_empty(): gewonnen()
	elif _v.size() % 7 == 0 or _v.size() < 5: Game.hud.zaehler(SP * RE - _v.size(), SP * RE)
func _lauf(dt: float) -> void:
	var p := Game.player; Game.vorrat["kugeln"] = minf(8.0, float(Game.vorrat.get("kugeln", 8.0)) + dt * 1.5); if _v.is_empty(): return
	_takt -= dt
	if _takt <= 0.0:
		_takt = lerpf(0.13, 0.62, _v.size() / float(SP * RE)); _bild += 1; var r := -99.0; for q in _v: r = maxf(r, q.position.x * _dir)
		if r > 11.2: _dir = -_dir; _y += 0.75; Sfx.play("ratchet", -10, 0.0, 0.7)
		else: _x += 0.55 * _dir
		_stelle(); Sfx.play("tick", -16, 0.0, 0.5 + 0.12 * (_bild % 4)); if _v.any(func(q: Pixelvirus) -> bool: return q.position.y < 0.2): _y -= 4.0; treffer(); return
	_schuss -= dt
	if _schuss <= 0.0:
		_schuss = lerpf(0.55, 1.15, _v.size() / float(SP * RE)); var q: Pixelvirus = _v.pick_random() if randf() < 0.5 else _naechster(to_local(p.global_position).x); var n := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.28, 0.28, 0.9); n.mesh = bm; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(2.0, 0.4, 0.8); n.material_override = m
		add_child(n); n.position = q.position + Vector3(0, 0.5, 0.3); var z := to_local(p.global_position + Vector3(p.velocity.x, 0, p.velocity.z) * randf_range(0.0, 0.8)) + Vector3.UP * 0.6; var v := (z - n.position).normalized() * 10.5 * milde(); n.look_at(to_global(n.position + v)); _bolz.append({"n": n, "v": v}); Sfx.at("spiel_schuss", n.global_position, 2, 0.05, 0.8)
	for b in _bolz.duplicate():
		var n: Node3D = b.n; var a := n.global_position; n.position += (b.v as Vector3) * dt; if n.global_position.distance_to(p.global_position + Vector3.UP * 0.6) < 0.62: treffer(); return
		var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, n.global_position, 1)); if h.is_empty() and n.position.y > -3.0: continue
		if h and h.collider in _schutz: _schutz.erase(h.collider); (h.collider as Node).queue_free(); Fx.burst("pixel", h.position, 1.2); Sfx.at("pixel", h.position, -6)
		else: Fx.burst("funken", n.global_position, 0.6)
		_bolz.erase(b); n.queue_free()
func _naechster(x: float) -> Pixelvirus:
	var best: Pixelvirus = _v[0]
	for q in _v: if absf(q.position.x - x) < absf(best.position.x - x) - 0.1 or (absf(q.position.x - x) < absf(best.position.x - x) + 0.1 and q.position.y < best.position.y): best = q
	return best
func _aufraeumen() -> void:
	for q in _bolz: (q.n as Node3D).queue_free()
	_bolz.clear(); Game.cam.boss_focus = null
	for q in _v: if is_instance_valid(q): q.queue_free()
	_v.clear(); if _alt != "": Game.aufsatz = _alt; Game.changed.emit(); Game.player.n0l1.stecke()
