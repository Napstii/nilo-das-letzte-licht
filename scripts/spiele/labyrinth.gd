class_name Labyrinth
extends Arena
## Punktejagd: alle Punkte fressen, vier Virenkindern ausweichen. Mit den grossen Punkten dreht sich der Spiess um.
const PLAN := ["###################", "#O.......#.......O#", "#.##.###.#.###.##.#", "#.................#", "#.##.#.#####.#.##.#", "#....#...#...#....#", "####.###.#.###.####", "   #.#.......#.#   ", "####.#.##-##.#.####", "T......#   #......T", "####.#.#####.#.####", "   #.#.......#.#   ", "####.#.#####.#.####", "#........#........#", "#.##.###.#.###.##.#", "#O.#.....S.....#.O#", "##.#.#.#####.#.#.##", "#....#...#...#....#", "#.######.#.######.#", "#.................#", "###################"]
const M := 2.0
const B := 19
const FARBE := [Color(1.6, 0.25, 0.3), Color(0.3, 1.3, 1.6), Color(1.6, 0.7, 0.15), Color(1.3, 0.4, 1.5)]
var _mm: MultiMesh
var _punkte := {}                     ## Zelle -> Nummer
var _da := {}
var _gross := {}                      ## Zelle -> Knoten
var _k: Array[Dictionary] = []
var _hat := 0
var _angst := 0.0
var _serie := 0
var _t := 0.0
var _anim := 0.0
func ort(c: Vector2i) -> Vector3: return Vector3((c.x - 9) * M, 0, (c.y - 10) * M)
func zelle(p: Vector3) -> Vector2i: return Vector2i(roundi(p.x / M) + 9, roundi(p.z / M) + 10)
static func frei(c: Vector2i, kind := false) -> bool: return c.y >= 0 and c.y < PLAN.size() and c.x >= 0 and c.x < B and (PLAN[c.y][c.x] != "#" and (kind or PLAN[c.y][c.x] != "-"))
func start_ort() -> Vector3: return to_global(ort(Vector2i(9, 15)) + Vector3.UP * 0.05)
func grenze() -> float: return 34.0
func _bau() -> void:
	flaeche(Vector3(44, 0.4, 48), Vector3(0, -0.2, 0), Color(0.12, 0.16, 0.75), 0.0, 0.35); wand(Vector3(44, 0.4, 48), Vector3(0, -0.2, 0)); var xf: Array[Transform3D] = []
	for y in PLAN.size(): for x in B: if PLAN[y][x] == "#": xf.append(Transform3D(Basis(), ort(Vector2i(x, y))))
	var w := BoxMesh.new(); w.size = Vector3(M, 1.5, M); var wm := StandardMaterial3D.new(); wm.albedo_color = Color(0.045, 0.055, 0.22); wm.roughness = 0.35; wm.metallic = 0.3; w.material = wm; for i in xf.size(): xf[i].origin.y = 0.75
	_viele(w, xf); xf = []; var ka := BoxMesh.new(); ka.size = Vector3(M, 0.09, 0.09); var km := StandardMaterial3D.new(); km.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; km.albedo_color = Color(0.25, 0.75, 2.2); ka.material = km
	for y in PLAN.size(): for x in B: if PLAN[y][x] == "#": for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]: var z := Vector2i(x, y) + d; if z.x >= 0 and z.x < B and z.y >= 0 and z.y < PLAN.size() and PLAN[z.y][z.x] != "#": xf.append(Transform3D(Basis(Vector3.UP, PI * 0.5 if d.x != 0 else 0.0), ort(Vector2i(x, y)) + Vector3(d.x, 0, d.y) * (M * 0.5 - 0.06) + Vector3.UP * 1.52))
	_viele(ka, xf)
	for y in PLAN.size():                                                                     # Waende je Zeile zusammengefasst, oben offen, aber zu hoch zum Drueberspringen
		var x := 0
		while x < B:
			if PLAN[y][x] != "#": x += 1; continue
			var e := x
			while e + 1 < B and PLAN[y][e + 1] == "#": e += 1
			wand(Vector3((e - x + 1) * M, 9, M), (ort(Vector2i(x, y)) + ort(Vector2i(e, y))) * 0.5 + Vector3.UP * 4.5); x = e + 1
	wand(Vector3(M, 9, 0.3), ort(Vector2i(9, 8)) + Vector3.UP * 4.5); var tor := MeshInstance3D.new(); var tb := BoxMesh.new(); tb.size = Vector3(M, 0.12, 0.2); tor.mesh = tb; tor.position = ort(Vector2i(9, 8)) + Vector3.UP * 1.0; var tm := StandardMaterial3D.new(); tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; tm.albedo_color = Color(1.5, 0.4, 1.0); tor.material_override = tm; add_child(tor)
	_mm = MultiMesh.new(); _mm.transform_format = MultiMesh.TRANSFORM_3D; _mm.mesh = Welt.netz_von("punkt"); var pk: Array[Vector2i] = []
	for y in PLAN.size(): for x in B: if PLAN[y][x] in [".", "T"]: pk.append(Vector2i(x, y))
	_mm.instance_count = pk.size(); for i in pk.size(): _punkte[pk[i]] = i
	var pm := MultiMeshInstance3D.new(); pm.multimesh = _mm; add_child(pm)
	for y in PLAN.size(): for x in B: if PLAN[y][x] == "O": var n := Ent.glb("punkt_gross"); n.position = ort(Vector2i(x, y)) + Vector3.UP * 0.7; add_child(n); _gross[Vector2i(x, y)] = n
	for i in 4:
		var n := Node3D.new(); add_child(n); var m := Ent.glb("virling"); m.scale = Vector3.ONE * 1.75; n.add_child(m); var r := MeshInstance3D.new(); var q := TorusMesh.new(); q.inner_radius = 0.62; q.outer_radius = 0.74; r.mesh = q; r.scale.y = 0.4; r.position.y = 0.08; var rm := StandardMaterial3D.new(); rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; rm.albedo_color = FARBE[i]; r.material_override = rm; n.add_child(r)
		var o := OmniLight3D.new(); o.light_color = FARBE[i].clamp(); o.omni_range = 4.5; o.light_energy = 3.5; o.position = Vector3(0, 2.0, 0.8); n.add_child(o); var an: AnimationPlayer = m.find_child("AnimationPlayer", true, false); an.play("walk"); _k.append({"n": n, "m": m, "a": an, "r": rm, "c": Vector2i(9, 9), "z": Vector2i(9, 9), "u": 1.0, "d": Vector2i(0, -1), "warte": 0.0, "blass": false, "i": i})
	for q: Array in [[Vector3(-12, 7, -12), Color(0.4, 0.4, 1.0)], [Vector3(12, 7, -12), Color(1.0, 0.3, 0.7)], [Vector3(-12, 7, 12), Color(0.2, 0.9, 1.0)], [Vector3(12, 7, 12), Color(0.6, 0.3, 1.0)], [Vector3(0, 7, 0), Color(0.7, 0.7, 1.0)]]: lampe(q[0], q[1], 22.0, 3.6)
func _viele(m: Mesh, xf: Array[Transform3D]) -> void:
	var mi := MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = m; mm.instance_count = xf.size(); mi.multimesh = mm; add_child(mi)
	for i in xf.size(): mm.set_instance_transform(i, xf[i])
func _neu() -> void:
	_hat = 0; _da = _punkte.duplicate(); for c: Vector2i in _punkte: _mm.set_instance_transform(_punkte[c], Transform3D(Basis(), ort(c) + Vector3.UP * 0.55))
	for c: Vector2i in _gross: (_gross[c] as Node3D).visible = true
	_nach_treffer()
func _nach_treffer() -> void:
	_angst = 0.0; for i in 4: var k := _k[i]; k.c = Vector2i(8 + i % 3, 9); k.z = k.c; k.u = 1.0; k.warte = 0.3 + 2.6 * i; k.blass = false; k.d = Vector2i(0, -1); (k.n as Node3D).position = ort(k.c); _farbe(k)
func _farbe(k: Dictionary) -> void: (k.r as StandardMaterial3D).albedo_color = Color(0.4, 0.5, 2.0) if k.blass else FARBE[k.i]; (k.a as AnimationPlayer).play("dizzy" if k.blass else "walk", 0.1)
func springt() -> bool: return false
func soll() -> int: return _punkte.size()
func _kamera(dt: float) -> void: var l := to_local(Game.player.global_position); var z := to_global(Vector3(clampf(l.x, -8.0, 8.0), 0, clampf(l.z, -13.0, 12.0))); kam_z = z if dt >= 1.0 or kam_z == Vector3.ZERO else kam_z.lerp(z, 1.0 - exp(-dt * 6.0)); kam_o = kam_z + Vector3(0, 18.5, 9.5); kam_fov = 46.0
func _lauf(dt: float) -> void:
	var p := Game.player; var l := to_local(p.global_position); var c := zelle(l); _t += dt
	if absf(l.x) > 18.9: p.global_position = to_global(Vector3(-signf(l.x) * 18.7, l.y, l.z)); p.reset_physics_interpolation(); Sfx.play("whoosh", -8); return
	if _da.has(c) and l.y < 1.6 and Vector2(l.x - ort(c).x, l.z - ort(c).z).length() < 0.85: _mm.set_instance_transform(_da[c], Transform3D(Basis().scaled(Vector3.ONE * 0.001), ort(c))); _da.erase(c); _hat += 1; Sfx.play("spiel_punkt", -6, 0.0, 1.0 if _hat % 2 == 0 else 1.12); if _hat % 25 == 0 or soll() - _hat < 10: Game.hud.zaehler(_hat, soll())
	if _hat >= soll(): gewonnen(); return
	if _gross.has(c) and (_gross[c] as Node3D).visible and l.y < 1.6: (_gross[c] as Node3D).visible = false; _angst = 7.5; _serie = 0; Sfx.play("spiel_reihe"); Game.hud.flash(Color(0.4, 0.4, 1.0), 0.35); for k in _k: if k.warte <= 0.0: k.blass = true; k.d = -k.d; _farbe(k)
	for q: Node3D in _gross.values(): q.rotation.y += dt * 2.5
	if _angst > 0.0: _angst -= dt; if _angst <= 0.0: for k in _k: if k.blass: k.blass = false; _farbe(k)
	for k in _k: _kind(k, dt, l, c)
## Ein Virenkind: geht von Zelle zu Zelle und entscheidet an jeder neu. Jedes jagt anders
func _kind(k: Dictionary, dt: float, pl: Vector3, pc: Vector2i) -> void:
	var n: Node3D = k.n; if k.warte > 0.0: k.warte -= dt; n.position.y = absf(sin(_t * 5.0 + k.i)) * 0.25; return
	var v := 3.2 if k.blass else (4.5 + 0.9 * _hat / float(soll())) * milde(); k.u += v * dt / M
	if k.u >= 1.0:
		k.u = fmod(k.u, 1.0) if k.u < 2.0 else 0.0; k.c = k.z; var best := 1e9; var wahl: Vector2i = -k.d; var ziel := _ziel(k, pc)
		for d: Vector2i in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 0)]:
			var z: Vector2i = k.c + d; if d == -k.d or not frei(z, k.c.y in [8, 9] and k.c.x in [8, 9, 10] and d.y < 1): continue
			var w := Vector2(z - ziel).length_squared() + (randf() * 60.0 if k.blass else 0.0); if w < best: best = w; wahl = d
		if not frei(k.c + wahl, true): wahl = -wahl
		k.d = wahl; k.z = k.c + wahl; if k.z.x < 0 or k.z.x >= B: k.c = Vector2i(B - 1 if k.z.x < 0 else 0, k.c.y); k.z = k.c + wahl
	n.position = ort(k.c).lerp(ort(k.z), clampf(k.u, 0.0, 1.0)) + Vector3.UP * absf(sin(_t * 9.0 + k.i)) * 0.16; (k.m as Node3D).rotation.y = lerp_angle((k.m as Node3D).rotation.y, atan2(float(k.d.x), float(k.d.y)), 1.0 - exp(-dt * 12.0)); n.visible = not k.blass or _angst > 2.0 or fmod(_angst, 0.3) > 0.1
	if Vector2(n.position.x - pl.x, n.position.z - pl.z).length() > 0.95 or pl.y > 1.7: return
	if k.blass: _serie += 1; k.blass = false; k.warte = 3.5; k.c = Vector2i(9, 9); k.z = k.c; k.u = 1.0; k.d = Vector2i(0, -1); Fx.burst("pixel", n.global_position + Vector3.UP * 0.7, 1.6); n.position = ort(k.c); n.visible = true; _farbe(k); Sfx.play("coin", 0, 0.0, 0.8 + 0.2 * _serie); Sfx.play("pixel", -4); Game.cam.shake(0.15); return
	treffer()
func _ziel(k: Dictionary, pc: Vector2i) -> Vector2i:
	if k.c.y == 9 and k.c.x in [8, 9, 10] or k.c == Vector2i(9, 8): return Vector2i(9, 7)
	var ecke: Vector2i = [Vector2i(17, 1), Vector2i(1, 1), Vector2i(17, 19), Vector2i(1, 19)][k.i]; if fmod(_t + k.i * 3.0, 26.0) < 5.0: return ecke              # ab und zu lassen sie kurz locker
	var f := Game.player.facing(); var v := Vector2i(roundi(f.x), roundi(f.z))
	match int(k.i):
		0: return pc
		1: return pc + v * 4
		2: return pc + v * 2 + (pc + v * 2 - (_k[0].c as Vector2i))
	return pc if Vector2(pc - k.c).length() > 6.0 else ecke
