extends Node
## Sucht Plaetze fuer Wegglaeser, Baumglaeser und Leuchtpilze und schreibt scripts/inselnacht_orte.gd. Aufruf: godot --headless --path . res://tools/inselnacht.tscn
## Nach jedem Umbau von Miras Inseln neu laufen lassen: Die Plaetze meiden alles, was dort steht.
func _ready() -> void:
	seed(3); Game.no_save = true; Game.world = "insel"; Game.entry = "test"; Game.intro_done = true; for q in ["feder", "bruecke", "zehn", "fernrohr"]: Game.flags[q] = true
	var l: Level = (load("res://scenes/level_01.tscn") as PackedScene).instantiate(); add_child(l); for i in 12: await get_tree().physics_frame
	for a in l.find_children("Inselnacht*", "", true, false): a.free()
	await get_tree().physics_frame; var b := l.boden; var raum := l.get_world_3d().direct_space_state; var r := RandomNumberGenerator.new(); r.seed = 21; var meiden: Array[Vector3] = [l.player.global_position]
	for n: Node in l.find_children("*", "Node3D", true, false): if n is Coin or n is Checkpoint or n is MemoryItem or n is HintSign or n is ButtonPlatform or n is MovingPlatform or n is Abreise or n is SpringPad or n is Schalter or n is Crate: meiden.append(n.global_position)
	var platz := func(p: Vector3, rad: float, hoch: float, abst: float) -> bool:
		var f := PhysicsShapeQueryParameters3D.new(); var s := SphereShape3D.new(); s.radius = rad; f.shape = s; f.collision_mask = 0xFFFF; f.collide_with_areas = false
		for y in [hoch * 0.5 + 0.1, hoch]: f.transform = Transform3D(Basis(), p + Vector3.UP * maxf(y, rad + 0.12)); if not raum.intersect_shape(f, 1).is_empty(): return false
		for q in meiden: if Vector2(q.x - p.x, q.z - p.z).length() < abst and absf(q.y - p.y) < 3.0: return false
		return b.neigung(p.x, p.z).y > 0.93
	var weg: Array[Vector4] = []; var kand: Array[Vector4] = []
	for j in range(2, b.d - 2):
		for i in range(2, b.w - 2):
			var x := b.x0 + i * b.cell; var z := b.z0 + j * b.cell; if b.art(x, z) != Boden.WIESE: continue
			var zum := Vector2.ZERO; for a in 12: var w := a * TAU / 12.0; if b.art(x + sin(w) * 0.8, z + cos(w) * 0.8) == Boden.WEG: zum += Vector2(sin(w), cos(w))
			if zum.length() < 0.8: continue
			var h := b.hoehe(x, z); if h > -50.0: kand.append(Vector4(x, h, z, atan2(zum.x, zum.y)))
	for i in kand.size(): var j := r.randi_range(i, kand.size() - 1); var t := kand[i]; kand[i] = kand[j]; kand[j] = t
	for q in kand:
		var p := Vector3(q.x, q.y, q.z); var nah := false
		for v in weg: if Vector3(v.x, v.y, v.z).distance_to(p) < 5.4: nah = true
		if not nah and platz.call(p, 0.42, 0.95, 1.5): weg.append(q)
	var baum: Array[Vector4] = []; var pilz: Array[Vector4] = []
	for n: Node in l.get_children():
		if not (n is Node3D and String(n.scene_file_path).contains("/tree")): continue
		var t := n as Node3D; var ecken: Array[Vector3] = []
		for m: MeshInstance3D in t.find_children("*", "MeshInstance3D", true, false):
			for s in m.mesh.get_surface_count(): if m.mesh.surface_get_material(s).resource_path.ends_with("m_leaf.tres"): for v: Vector3 in m.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]: ecken.append(m.global_transform * v)
		var o := t.global_position; var start := r.randf() * TAU
		for k in 3:
			var w := start + k * TAU / 3.0 + r.randf_range(-0.3, 0.3); var best := Vector3.INF; var gut := INF
			for v in ecken:
				var d := Vector2(v.x - o.x, v.z - o.z); if d.length() < 0.75 or d.length() > 1.5 or absf(wrapf(atan2(d.x, d.y) - w, -PI, PI)) > 0.35 or v.y - o.y < 1.9: continue
				if v.y < gut: gut = v.y; best = v
			if gut < INF: baum.append(Vector4(best.x, best.y + 0.10, best.z, r.randf() * TAU))
	for n: Node in l.get_children():
		var pf := String(n.scene_file_path); if not (n is Node3D and (pf.contains("/tree") or pf.contains("/rock") or pf.contains("ruin_"))): continue
		var o := (n as Node3D).global_position
		for k in 14:
			var w := r.randf() * TAU; var d := r.randf_range(0.55, 0.95) if pf.contains("/tree") else r.randf_range(1.0, 2.4); var x := o.x + sin(w) * d; var z := o.z + cos(w) * d; var h := b.hoehe(x, z)
			if h < -50.0 or absf(h - o.y) > 1.5 or b.art(x, z) != Boden.WIESE: continue
			var p := Vector3(x, h, z); var nah := false
			for v in pilz: if Vector3(v.x, v.y, v.z).distance_to(p) < 3.2: nah = true
			if not nah and platz.call(p, 0.26, 0.40, 1.2): pilz.append(Vector4(x, h - 0.02, z, r.randf() * TAU)); break
	var f := FileAccess.open("res://scripts/inselnacht_orte.gd", FileAccess.WRITE); f.store_string("class_name InselnachtOrte\n## Von tools/inselnacht.gd geschrieben: x, y, z, Drehung\n")
	for a: Array in [["WEG", weg], ["BAUM", baum], ["PILZ", pilz]]: f.store_string("const %s: Array[Vector4] = [%s]\n" % [a[0], ", ".join((a[1] as Array).map(func(q: Vector4) -> String: return "Vector4(%.2f, %.2f, %.2f, %.2f)" % [q.x, q.y, q.z, q.w]))]); print(a[0], " ", a[1].size())
	f.close(); get_tree().quit()
