class_name Dosenwand
extends Node3D
## Dosenwerfen: zehn Dosen stehen in zwei Stapeln auf dem Brett, zwei fahren oben auf einem Schlitten hin und her. Was faellt, zaehlt, egal ob getroffen oder mitgerissen.
## Der Ursprung liegt auf der Oberseite des Brettes. Die Uhr laeuft ab dem ersten Treffer.
@export var gruppe := "dosen"
@export var zeit := 14.0
const H := 0.60
const RD := 0.245
const GR := 0.85
const SCHICHT := 32
var geschafft := false
var _d: Array[Dose] = []
var _rest := 0.0
var _schl: AnimatableBody3D
var _t := 0.0
var _n := 0
func _ready() -> void:
	var b := StaticBody3D.new(); b.collision_layer = SCHICHT; b.collision_mask = 0; add_child(b); Ent.box(b, Vector3(4.8, 0.3, 1.06), Vector3(0, -0.15, 0)); Ent.box(b, Vector3(12.0, 0.3, 9.0), Vector3(0, -1.42, 1.5)); Ent.box(b, Vector3(5.6, 5.0, 0.3), Vector3(0, 1.4, -1.33))      # Brett, Boden, Rueckwand
	for x: float in [-1.22, 1.22]: for r: Array in [[0, 3], [1, 2]]: for i: int in r[1]: _dose(Vector3(x + (i - (r[1] - 1) * 0.5) * 0.545, r[0] * H, 0), false)
	_schl = AnimatableBody3D.new(); _schl.sync_to_physics = true; _schl.collision_layer = SCHICHT; _schl.collision_mask = 0; Ent.box(_schl, Vector3(1.3, 0.08, 0.5), Vector3(0, -0.04, 0)); var m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(1.3, 0.08, 0.5); m.mesh = bm; m.position.y = -0.04; m.material_override = load("res://assets/materials/c_gelb.tres"); _schl.add_child(m); add_child(_schl)
	var st := MeshInstance3D.new(); var sm := CylinderMesh.new(); sm.top_radius = 0.035; sm.bottom_radius = 0.035; sm.height = 5.0; st.mesh = sm; st.rotation.z = PI / 2; st.position = Vector3(0, 1.32, -0.12); st.material_override = load("res://assets/materials/m_gold.tres"); add_child(st); _fahr()
	for i in 2: _dose(Vector3((i - 0.5) * 0.62, 0, 0), true)
func _fahr() -> void: _schl.position = Vector3(sin(_t * 1.5) * 1.55, 1.42, 0)
func _dose(o: Vector3, oben: bool) -> void: var d := Dose.new(); d.wand = self; d.oben = oben; d.o = o; d.position = o + (_schl.position if oben else Vector3.ZERO); add_child(d); _d.append(d)
func los(oben: bool) -> void:
	for q in _d: if q.oben == oben and q.freeze and not q.weg: q.freeze = false; q.sleeping = false; if oben: q.linear_velocity = global_basis * Vector3(cos(_t * 1.5) * 2.3, 0, 0)
	if _rest <= 0.0 and not geschafft: _rest = zeit; Game.level.zeitlauf(gruppe, zeit)
func _physics_process(dt: float) -> void:
	_t += dt; _fahr(); for q in _d: if q.oben and q.freeze and not q.weg: q.position = _schl.position + q.o
	var n := 0; for q in _d: if q.pruef(): n += 1
	if n != _n:
		if n > _n and _rest > 0.0: Game.hud.zaehler(n, _d.size())
		_n = n
	if n == _d.size() and not geschafft: geschafft = true; _rest = 0.0; Game.hud.uhr(0.0); Fx.burst("konfetti", global_position + Vector3.UP * 1.5, 1.5); Sfx.play("bereit"); Game.level.fertig(gruppe); return
	if _rest <= 0.0: return
	_rest -= dt; if _rest <= 0.0: Sfx.play("daneben", -4); for q in _d: q.auf()
class Dose extends RigidBody3D:
	var wand: Dosenwand
	var oben := false
	var weg := false
	var o: Vector3
	var _m: Node3D
	var _ton := 0.0
	func _ready() -> void:
		collision_layer = 4 | Dosenwand.SCHICHT; collision_mask = Dosenwand.SCHICHT; mass = 0.35; freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC; freeze = true; var pm := PhysicsMaterial.new(); pm.friction = 0.45; pm.bounce = 0.25; physics_material_override = pm; add_to_group("hittable"); set_meta("pound_r", 0.0); set_meta("dash_r", 0.0)
		_m = Ent.glb("dose"); _m.scale = Vector3.ONE * Dosenwand.GR; add_child(_m); Ent.cyl(self, Dosenwand.RD, Dosenwand.H, Dosenwand.H * 0.5); contact_monitor = true; max_contacts_reported = 3
		body_entered.connect(func(_b: Node) -> void: if linear_velocity.length() > 1.2 and _ton <= 0.0: _ton = 0.12; Sfx.at("dose", global_position, -9 + minf(6.0, linear_velocity.length()), 0.14))
	func mitte() -> Vector3: return to_global(Vector3(0, Dosenwand.H * 0.5, 0))
	func radius() -> float: return 0.34
	func hit(kind: String, by: Node3D) -> void:
		if weg or kind == "pound": return
		wand.los(oben); var d := (mitte() - (by.global_position + Vector3.UP * 0.9)).normalized() if by else Vector3.FORWARD; apply_impulse((d * 8.5 + Vector3.UP * 2.2) * mass, Vector3(randf_range(-0.05, 0.05), Dosenwand.H * 0.62, 0)); for q in wand._d: if q != self and not q.freeze and not q.weg: var w := q.mitte() - mitte(); if w.length() < 0.8: q.apply_impulse((w.normalized() * 1.1 + d * 1.5) * q.mass, Vector3(0, Dosenwand.H * 0.7, 0))      # der Nachbar bekommt seinen Teil ab
		Sfx.at("dose", global_position, 0, 0.1)
	## Umgekippt, heruntergefallen oder weit verrutscht?
	func pruef() -> bool:
		_ton -= 0.016; if weg: return true
		if freeze: return false
		var st := wand._schl.position + o if oben else o
		if position.y < st.y - 0.35 or basis.y.y < 0.55 or Vector2(position.x - o.x, position.z - o.z).length() > 0.55 and not oben: weg = true; remove_from_group("hittable")
		return weg
	func auf() -> void:
		freeze = true; weg = false; linear_velocity = Vector3.ZERO; angular_velocity = Vector3.ZERO; if not is_in_group("hittable"): add_to_group("hittable")
		transform = Transform3D(Basis.IDENTITY, o + (wand._schl.position if oben else Vector3.ZERO)); reset_physics_interpolation(); _m.scale = Vector3.ONE * 0.05; create_tween().tween_property(_m, "scale", Vector3.ONE * Dosenwand.GR, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
