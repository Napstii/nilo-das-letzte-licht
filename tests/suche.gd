extends "res://tests/bot.gd"
## Sucht Fehler im Aufbau: ufer (Nilo haengt, ohne zu stehen), koerper (Modelle ohne Kollision), knoepfe (Muenzen in Koerpern).
## Aufruf: godot --headless --path . --fixed-fps 60 res://tests/suche.tscn -- <teil> <welt> [x0 x1 z0 z1 schritt]
var DRUCK := int(OS.get_environment("DRUCK")) if OS.has_environment("DRUCK") else 90
func _ready() -> void:
	RenderingServer.render_loop_enabled = false; seed(1); Game.no_save = true; var a := OS.get_cmdline_user_args(); Game.world = a[1]; Game.entry = "test"
	l = (load(Game.WELTEN[Game.world].scene) as PackedScene).instantiate(); add_child(l); p = l.player
	for g in get_tree().get_nodes_in_group("hittable"): if g is Grummel: g.queue_free()
	await _f(30); await call(a[0], a.slice(2)); get_tree().quit()
## Laesst Nilo auf ein Raster fallen und in vier Richtungen draengeln. Mehrere Koerper zugleich, damit es schnell geht
func ufer(a: PackedStringArray) -> void:
	var c := a.slice(0, 5); var x0 := float(c[0]); var x1 := float(c[1]); var z0 := float(c[2]); var z1 := float(c[3]); var s := float(c[4]); var b: Boden = l.boden; var n := 0; var alle: Array = []; var orte: Array = []; var x := x0
	while x <= x1:
		var z := z0
		while z <= z1:
			var h := b.hoehe(x, z, 99.0); if h > -50.0 and h < 90.0: orte.append(Vector3(x, h, z))
			z += s
		x += s
	p.set_physics_process(false); p.global_position = Vector3(0, 200, 0); print("Orte ", orte.size())
	for o: Vector3 in orte:
		for r in 5:
			var k := CharacterBody3D.new(); k.collision_layer = 0; k.collision_mask = 5; k.floor_snap_length = 0.35; k.floor_max_angle = deg_to_rad(52); var cs := CollisionShape3D.new(); var cap := CapsuleShape3D.new(); cap.radius = 0.3; cap.height = 1.2; cs.shape = cap; cs.position.y = 0.6; k.add_child(cs); l.add_child(k); k.global_position = o + Vector3.UP * 2.0; var d := Vector3.ZERO if r == 0 else Vector3.FORWARD.rotated(Vector3.UP, r * PI / 2); alle.append({"k": k, "d": d, "h": 0, "y": 0.0, "o": o})
	for i in 240:
		await get_tree().physics_frame
		for q: Dictionary in alle:
			var k: CharacterBody3D = q.k; var v: Vector3 = q.d * (5.0 if i < DRUCK else 0.0); k.velocity = Vector3(v.x, (-1.0 if k.is_on_floor() else maxf(k.velocity.y - 40.0 / 60.0, -24.0)), v.z); k.move_and_slide()
			if k.is_on_floor() or k.global_position.y < -0.55: q.h = 0; q.y = k.global_position.y      # nass gilt als ertrunken
			elif q.y - k.global_position.y > 0.3: q.h = 0; q.y = k.global_position.y
			else: q.h += 1
	var schon: Array = []
	for q: Dictionary in alle: if q.h > 20: var pp: Vector3 = q.k.global_position; if not schon.any(func(e: Vector3) -> bool: return e.distance_to(pp) < 1.0): schon.append(pp); print("HAENGT ", pp.snapped(Vector3.ONE * 0.1), " Wand ", q.k.get_wall_normal().snapped(Vector3.ONE * 0.01), " an ", _wer(q.k)); n += 1
	print("HAENGER ", schon.size())
func _wer(k: CharacterBody3D) -> String:
	var r := []; for i in k.get_slide_collision_count(): var c := k.get_slide_collision(i).get_collider() as Node; if c: r.append(str(c.get_parent().name) + "/" + str(c.name) + " " + str(k.get_slide_collision(i).get_normal().snapped(Vector3.ONE * 0.01)))
	return str(r)
func _bild(n: Node3D) -> AABB:
	var a := AABB(); var erst := true
	for m: Node in n.find_children("*", "MeshInstance3D", true, false):
		var g := m as MeshInstance3D; if g.mesh == null: continue
		var b := g.global_transform * g.mesh.get_aabb(); a = b if erst else a.merge(b); erst = false
	return a
## Modelle, durch die man hindurchlaufen kann: sichtbar, groesser als ein Schuh, aber nichts Festes darin
func koerper(_a: PackedStringArray) -> void:
	var sp := p.get_world_3d().direct_space_state; var z := {}
	for n: Node in l.find_children("*", "Node3D", true, false):
		if n.scene_file_path == "" or not n.scene_file_path.ends_with(".glb"): continue
		var par := n.get_parent(); if par is Fernsicht or par is Nilo or n.is_ancestor_of(p) or p.is_ancestor_of(n): continue
		var b := _bild(n as Node3D); if b.size.length() < 0.7: continue
		var q := PhysicsShapeQueryParameters3D.new(); var s := BoxShape3D.new(); s.size = b.size * 1.0; q.shape = s; q.transform.origin = b.get_center(); q.collision_mask = 5; q.exclude = [p.get_rid()]; var fest := false
		for h: Dictionary in sp.intersect_shape(q, 2048): var c: Node = h.collider; if c == n or n.is_ancestor_of(c) or par == c or (par != l and par.is_ancestor_of(c)) or c.is_in_group("duenn"): fest = true
		for c: Node in n.find_children("*", "StaticBody3D", true, false):       # eigener Koerper im Modell: von oben nachfuehlen
			var y0 := b.end.y + 0.3; var hh := sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(b.get_center().x, y0, b.get_center().z), Vector3(b.get_center().x, b.position.y, b.get_center().z), 5)); if hh and hh.collider == c: fest = true
			elif not fest: print("  Strahl ", n.name, " trifft ", hh.get("collider"), " aus ", (c as CollisionObject3D).collision_layer)
		var k: String = n.scene_file_path.get_file().get_basename() + ("" if par == l else " in " + (str(par.get_script().get_global_name()) if par.get_script() else par.get_class()))
		if not z.has(k): z[k] = [0, 0, b.size.snapped(Vector3.ONE * 0.1)]
		z[k][0 if fest else 1] += 1
	for k: String in z: if z[k][1] > 0: print("OHNE ", k, "  fest ", z[k][0], "  lose ", z[k][1], "  Groesse ", z[k][2])
	for d: Node in l.find_children("*", "", true, false):
		if not d is Deko: continue
		var e := d as Deko; var lose := 0; var n := e.lagen.size() / 12
		for i in n:
			var o := e.position + Vector3(e.lagen[i * 12 + 3], e.lagen[i * 12 + 7], e.lagen[i * 12 + 11]); var q := PhysicsShapeQueryParameters3D.new(); var s := SphereShape3D.new(); s.radius = 0.08; q.shape = s; q.transform.origin = o + Vector3.UP * 0.35; q.collision_mask = 1; q.collide_with_areas = false
			if sp.intersect_shape(q, 4).is_empty(): lose += 1
		var k: String = "deko " + str(e.name).rstrip("0123456789_"); if not z.has(k): z[k] = [0, 0]
		z[k][0] += n - lose; z[k][1] += lose
	for k: String in z: if k.begins_with("deko") and z[k][1] > 0: print("OHNE ", k, "  fest ", z[k][0], "  lose ", z[k][1])
## Muenzen, Lichter und Laternen, die in etwas Festem stecken
func knoepfe(_a: PackedStringArray) -> void:
	var sp := p.get_world_3d().direct_space_state; var n := 0
	for c: Node in l.find_children("*", "Area3D", true, false):
		if not (c is Coin or c is Licht or c is MemoryItem or c is Sammel): continue
		if c is Sammel and c.art != "nimm": continue
		var o := (c as Node3D).global_position; var q := PhysicsShapeQueryParameters3D.new(); var s := SphereShape3D.new(); s.radius = 0.36 if c is Coin else 0.42; q.shape = s; q.transform.origin = o + (Vector3.UP * 0.5 if c is Sammel else Vector3.ZERO); q.collision_mask = 5; var t := sp.intersect_shape(q, 4)
		if t.is_empty():                                                # ganz im Inneren beruehrt es keine Flaeche: von allen Seiten verdeckt?
			var zu := 0; for d: Vector3 in [Vector3.UP, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]: zu += int(not sp.intersect_ray(PhysicsRayQueryParameters3D.create(o + d * 2.6, o, 1)).is_empty())
			if zu == 5: n += 1; print("INNEN ", c.name, " ", o.snapped(Vector3.ONE * 0.1))
		if not t.is_empty(): n += 1; print("STECKT ", c.name, " ", o.snapped(Vector3.ONE * 0.1), " in ", t.map(func(h: Dictionary) -> String: return str(h.collider.get_parent().name) + "/" + str(h.collider.name)))
	n += _sichtbar(); print("STECKEN ", n)
## Dasselbe am sichtbaren Netz: kurze Striche vom Knopf aus, die etwas schneiden
func _sichtbar() -> int:
	var ziele: Array = []; var netze := {}; var n := 0; var ks: Array = []
	for c: Node in l.find_children("*", "Area3D", true, false): if c is Coin: ks.append(c)
	for m: MeshInstance3D in l.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null or not m.is_visible_in_tree() or p.is_ancestor_of(m): continue
		var o := m.get_parent(); var weg := false
		while o != l and o != null: weg = weg or o is Coin or o is Fernsicht or o is Area3D; o = o.get_parent()
		if not weg and not m.name in ["Meer"]: ziele.append([m.mesh, m.global_transform, str(l.get_path_to(m))])
	for d: Node in l.find_children("*", "", true, false):
		if d is Deko: for i in (d as Deko).multimesh.instance_count: ziele.append([d.multimesh.mesh, d.global_transform * d.multimesh.get_instance_transform(i), d.name])
	for z: Array in ziele:
		var me: Mesh = z[0]; var xf: Transform3D = z[1]; var bb := (xf * me.get_aabb()).grow(0.4); var inv := xf.affine_inverse()
		for c: Coin in ks:
			if not bb.has_point(c.global_position): continue
			if not netze.has(me): netze[me] = me.generate_triangle_mesh()
			if netze[me] == null: continue
			for r: Vector3 in [Vector3.UP, Vector3.DOWN, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
				var a := inv * c.global_position; var h: Dictionary = netze[me].intersect_segment(a, inv * (c.global_position + r * 0.3))
				if h: n += 1; print("SCHNEIDET ", c.name, " ", c.global_position.snapped(Vector3.ONE * 0.1), " ", z[2]); break
	return n

## Hoehenkarte: x0 x1 z0 z1 schritt [von_y]
func hoehe(a: PackedStringArray) -> void:
	var s := float(a[4]); var z := float(a[2]); var oben := float(a[5]) if a.size() > 5 else 80.0; var kopf := "      z\\x"; var x := float(a[0]); while x <= float(a[1]): kopf += "%7.1f" % x; x += s
	print(kopf)
	while z <= float(a[3]):
		var t := "%9.1f" % z; x = float(a[0])
		while x <= float(a[1]): var h := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, oben, z), Vector3(x, -5, z), 1)); t += "%7.1f" % h.position.y if h else "      ."; x += s
		print(t); z += s
