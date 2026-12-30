extends Node
## Sucht Modelle, durch die man hindurchlaufen kann, und unsichtbare Waende. Aufruf: godot --headless --path . res://tests/huelle.tscn -- zirkus
var sp: PhysicsDirectSpaceState3D
var tri := {}
func _ready() -> void:
	Game.no_save = true; var w := OS.get_cmdline_user_args()[0]; Game.world = w; Game.entry = "test"; Game.n0l1 = true; Game.aufsaetze = ["kugeln", "hand", "zeit"]; var l := (load(Game.WELTEN[w].scene) as PackedScene).instantiate() as Node3D; add_child(l); for i in 12: await get_tree().physics_frame
	sp = l.get_world_3d().direct_space_state; var erg := {}
	for m: Node3D in l.find_children("*", "GeometryInstance3D", true, false):
		if not m.is_visible_in_tree() or l.player.is_ancestor_of(m) or (m is GeometryInstance3D and m.material_override is ShaderMaterial and (m.material_override as ShaderMaterial).shader.resource_path.contains("grass")): continue
		if m is MeshInstance3D and m.mesh: _pruef(erg, _name(m, l), m.mesh, m.global_transform, m)
		elif m is MultiMeshInstance3D and m.multimesh and m.multimesh.mesh and m.multimesh.instance_count > 0: for i in mini(m.multimesh.instance_count, 3): _pruef(erg, "MM " + str(m.name), m.multimesh.mesh, m.global_transform * m.multimesh.get_instance_transform(i), m)
	var z: Array = erg.values().filter(func(e: Array) -> bool: return e[2] > 2 and float(e[2]) / maxf(e[1], 1.0) > 0.25); z.sort_custom(func(a: Array, b: Array) -> bool: return a[2] > b[2])
	for e: Array in z: print("%-46s Strahlen %4d  offen %4d  %3d%%  z.B. %s  Hoehe %.1f" % [e[0], e[1], e[2], 100 * e[2] / e[1], (e[3] as Vector3).snapped(Vector3.ONE * 0.1), e[4]])
	get_tree().quit()
func _name(m: Node, l: Node) -> String:
	var a: Array = []; var q := m
	while q != l and q != null: a.push_front(str(q.name).rstrip("0123456789")); q = q.get_parent()
	return "/".join(a.slice(maxi(0, a.size() - 3)))
func _pruef(erg: Dictionary, n: String, me: Mesh, x: Transform3D, _m: Node3D) -> void:
	var ab := x * me.get_aabb(); if ab.size.y < 0.45 or maxf(ab.size.x, ab.size.z) > 60.0 or maxf(ab.size.x, ab.size.z) < 0.25: return
	if not tri.has(me): tri[me] = me.generate_triangle_mesh()
	var t: TriangleMesh = tri[me]; if t == null: return
	if not erg.has(n): erg[n] = [n, 0, 0, ab.get_center(), ab.size.y]
	var e: Array = erg[n]; if e[1] > 400: return
	var inv := x.affine_inverse(); var c := ab.get_center(); var r := maxf(ab.size.x, ab.size.z) * 0.5 + 1.0
	for hy: float in [0.35, 0.9, 1.6]:
		if hy > ab.size.y: continue
		for i in 10:
			var a := TAU * i / 10.0; var von := Vector3(c.x + sin(a) * r, ab.position.y + hy, c.z + cos(a) * r); var d := Vector3(-sin(a), 0, -cos(a)); var h := t.intersect_ray(inv * von, (inv.basis * d).normalized()); if h.is_empty(): continue
			var pt: Vector3 = x * (h.position as Vector3); if pt.distance_to(von) > r * 2.0: continue
			e[1] += 1; var ph := sp.intersect_ray(PhysicsRayQueryParameters3D.create(von, pt + d * 0.4, 1 | 4))
			if ph.is_empty() and sp.intersect_ray(PhysicsRayQueryParameters3D.create(pt - d * 0.05 + Vector3.UP * 0.6, pt - d * 0.05 + Vector3.DOWN * 0.3, 1)).is_empty(): e[2] += 1; e[3] = pt
