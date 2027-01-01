class_name Tangvorhang
extends StaticBody3D
## Zwoelf grosse Blaetter machen den Gang dicht. Sie vertragen kein Licht: Leuchten genug Quallen in der Naehe, klappen sie zur Seite.
## Die Knospen am Rand zeigen, wie viele Quallen noetig sind. z zeigt in den Gang hinein
@export var braucht := 1
@export var weite := 17.0                 ## so weit reicht eine Qualle von hinten
@export var vorn: Array[Vector3] = []     ## Orte der Quallen, die von vorn zaehlen
const R := 3.35
var auf := 0.0
var _bl: Array[Node3D] = []
var _kn: Array[StandardMaterial3D] = []
var _c: CollisionShape3D
var _t := 0.0
var _gesagt := 0.0
var _offen := false
func _ready() -> void:
	collision_layer = 1; collision_mask = 0; _c = CollisionShape3D.new(); var z := CylinderShape3D.new(); z.radius = R + 0.5; z.height = 0.9; _c.shape = z; _c.rotation.x = PI / 2; add_child(_c)
	for i in 14:
		var h := Node3D.new(); add_child(h); h.rotation.z = TAU * i / 14.0; var b := Ent.glb("tangblatt"); h.add_child(b); b.position = Vector3(0, -R, 0.16 if i % 2 else -0.16); b.scale = Vector3(1.0, 1.0 + 0.06 * sin(i * 2.3), 1.0); _bl.append(b)
	for i in braucht:
		var a := PI / 2 + (i - (braucht - 1) * 0.5) * 0.42
		for s: float in [-1.0, 1.0]:
			var h := Node3D.new(); add_child(h); h.position = Vector3(cos(a) * (R - 0.55), sin(a) * (R - 0.55), s * 0.75); h.rotation = Vector3(0, 0.0 if s > 0.0 else PI, 0); var k := Ent.glb("tangknospe"); k.rotation.x = -PI * 0.5 * 0.9 + PI; k.rotation.x = PI * 0.86; h.add_child(k)
			if _kn.size() <= i: var m := StandardMaterial3D.new(); m.albedo_color = Color(0.30, 0.34, 0.16); m.roughness = 0.25; m.emission_enabled = true; m.emission = Qualle.WARM; m.emission_energy_multiplier = 0.0; _kn.append(m)
			(k.find_child("licht", true, false) as MeshInstance3D).material_override = _kn[i]
func _lichter(hinten: bool) -> int:
	var n := 0
	for q in get_tree().get_nodes_in_group("hupbar"):
		if not q is Qualle or not q.an(): continue
		var o: Vector3 = q.global_position; if vorn.any(func(v: Vector3) -> bool: return v.distance_to(o) < 0.5) or hinten and o.distance_to(global_position) < weite: n += 1
	return n
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or p.global_position.distance_to(global_position) > 45.0: return
	_t += dt; _gesagt = maxf(0.0, _gesagt - dt); var o := global_transform.affine_inverse() * p.schwimm.mitte(); var n := _lichter(o.z > 0.0); for i in _kn.size(): _kn[i].emission_energy_multiplier = move_toward(_kn[i].emission_energy_multiplier, 2.4 if n > i else 0.0, dt * 6.0)
	var drin := absf(o.z) < 1.3 and Vector2(o.x, o.y).length() < R + 0.3; var soll := n >= (braucht if o.z < 0.0 else 1) or drin and auf > 0.4      # von hinten reicht eine, und niemand wird eingeklemmt
	if soll != _offen: _offen = soll; Sfx.at("rascheln", global_position, 0 if soll else -4, 0.05, 1.0 if soll else 0.8)
	auf = move_toward(auf, 1.0 if soll else 0.0, dt * (2.6 if soll else 1.5)); _c.disabled = auf > 0.45; var k := smoothstep(0.0, 1.0, auf)
	for i in _bl.size(): _bl[i].rotation.x = (1.45 * k + (0.05 + 0.03 * sin(_t * 1.4 + i)) * (1.0 - k)); _bl[i].rotation.z = 0.05 * sin(_t * 1.1 + i * 1.7)
	if drin and not soll and _gesagt <= 0.0: _gesagt = 9.0; Game.level.merk_text("tang_zu", n, braucht)
