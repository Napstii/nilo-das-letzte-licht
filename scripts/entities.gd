class_name Ent
## Kleine Weltobjekte. Jede Klasse baut sich aus ihrem GLB-Modell selbst auf.

## Beim Laden gleich wieder verschwinden, ohne dass vorher noch ein Bild lang gerechnet wird
static func weg(n: Node) -> void: n.set_process(false); n.set_physics_process(false); n.queue_free()
static func glb(n: String) -> Node3D: return (load("res://assets/models/%s.glb" % n) as PackedScene).instantiate()
static func sphere(p: CollisionObject3D, r: float, y := 0.0) -> void:
	var c := CollisionShape3D.new(); var s := SphereShape3D.new(); s.radius = r; c.shape = s; c.position.y = y; p.add_child(c)
static func box(p: CollisionObject3D, size: Vector3, pos := Vector3.ZERO) -> CollisionShape3D:
	var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = size; c.shape = s; c.position = pos; p.add_child(c); return c
static func cyl(p: CollisionObject3D, r: float, h: float, y: float) -> CollisionShape3D:
	var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = r; s.height = h; c.shape = s; c.position.y = y; p.add_child(c); return c
