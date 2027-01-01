class_name Ent
## Kleine Weltobjekte. Jede Klasse baut sich aus ihrem GLB-Modell selbst auf.

## Beim Laden gleich wieder verschwinden, ohne dass vorher noch ein Bild lang gerechnet wird
static func weg(n: Node) -> void: n.set_process(false); n.set_physics_process(false); n.queue_free()
static func glb(n: String) -> Node3D: return (load("res://assets/models/%s.glb" % n) as PackedScene).instantiate()
## Alles an n loest sich auf, sobald es zwischen Kamera und Nilo steht. Die Koerper dazu gehoeren in die Gruppe "duenn", dann schiebt sich die Kamera nicht heran
static var _freie := {}
static func frei(n: Node) -> void:
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var a := m.get_active_material(i) as ShaderMaterial; if a == null or a.shader == null or not a.shader.resource_path.get_file() in ["toy.gdshader", "surf.gdshader"]: continue
			if not _freie.has(a): var b := a.duplicate() as ShaderMaterial; b.shader = load(a.shader.resource_path.replace(".gdshader", "_frei.gdshader")); _freie[a] = b
			m.set_surface_override_material(i, _freie[a])
static func sphere(p: CollisionObject3D, r: float, y := 0.0) -> void:
	var c := CollisionShape3D.new(); var s := SphereShape3D.new(); s.radius = r; c.shape = s; c.position.y = y; p.add_child(c)
static func box(p: CollisionObject3D, size: Vector3, pos := Vector3.ZERO) -> CollisionShape3D:
	var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = size; c.shape = s; c.position = pos; p.add_child(c); return c
static func cyl(p: CollisionObject3D, r: float, h: float, y: float) -> CollisionShape3D:
	var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = r; s.height = h; c.shape = s; c.position.y = y; p.add_child(c); return c
## Modell mit fester Kollision als bewegliche Plattform einhaengen: Die Formen wandern auf einen AnimatableBody3D, den man verschieben darf
static func beweglich(model: String, wo: Node3D) -> AnimatableBody3D:
	var k := AnimatableBody3D.new(); k.sync_to_physics = false; wo.add_child(k); var m := glb(model); k.add_child(m)
	for b: StaticBody3D in m.find_children("*", "StaticBody3D", true, false):
		k.collision_layer = b.collision_layer; var lage := k.global_transform.affine_inverse() * b.global_transform
		for q in b.get_children():
			if q is CollisionShape3D: var t: Transform3D = lage * q.transform; b.remove_child(q); k.add_child(q); q.transform = t
		b.queue_free()
	return k
