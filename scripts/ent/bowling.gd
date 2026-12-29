class_name Bowling
extends Node3D
## Kegelbahn entlang +x mit Rinnen links und rechts. Nilo rutscht in die Kugel (oder verpasst ihr eine Ohrfeige), sie rollt genau in die Richtung davon.
## Kugel und Kegel sind echte Koerper; ein Stehauf-Clown rutscht quer ueber die Bahn. Zwei Wuerfe je Aufstellung.
@export var gruppe := "bowling"
const START := Vector3(-7.4, 0.57, 0)
const TEMPO := 13.0
const SCHICHT := 16                  ## Kegel und Kugel unter sich, Nilo schiebt sie nicht herum
enum B {RUHE, ROLLT, SETZT, RAEUMT}
var st := B.RUHE
var geschafft := false
var _k: Ball
var _keg: Array[Kegel] = []
var _wurf := 0
var _t := 0.0
var _clown: AnimatableBody3D
var _ct := 0.0
func _ready() -> void:
	var bo := StaticBody3D.new(); bo.collision_layer = SCHICHT; bo.collision_mask = 0; add_child(bo); Ent.box(bo, Vector3(20.0, 0.4, 3.9), Vector3(0, -0.198, 0)); for s: float in [-1.0, 1.0]: Ent.box(bo, Vector3(20.6, 2.4, 0.3), Vector3(0, 0.8, s * 3.06)); var r := Ent.box(bo, Vector3(20.0, 0.3, 1.2), Vector3(0, -0.48, s * 2.45)); r.rotation.x = 0.0
	Ent.box(bo, Vector3(0.4, 4.0, 6.4), Vector3(10.3, 1.0, 0)); _k = Ball.new(); _k.wer = self; _k.position = START; add_child(_k)
	for z in 4: for i in z + 1: var g := Kegel.new(); g.position = Vector3(5.6 + z * 0.86, 0.004, (i - z * 0.5) * 1.02); add_child(g); _keg.append(g)
	var sc := Ent.glb("stehaufschiene"); sc.position = Vector3(1.6, 0, 0); add_child(sc); _clown = AnimatableBody3D.new(); _clown.sync_to_physics = true; _clown.collision_layer = 1 | SCHICHT; _clown.add_child(Ent.glb("stehauf")); Ent.cyl(_clown, 0.50, 2.0, 1.0); _clown.position = Vector3(1.6, 0, 0); add_child(_clown); _clown.add_to_group("duenn")
func stoss(d: Vector3) -> void:
	if st != B.RUHE: return
	d = global_basis.inverse() * d; d.y = 0; d = d.normalized(); if d.x < 0.80: d = Vector3(0.80, 0, signf(d.z) * 0.60)
	st = B.ROLLT; _t = 0.0; _k.los(global_basis * d * TEMPO); Sfx.at("kugel_rollt", _k.global_position, 1, 0.04); Game.cam.shake(0.2); Game.buzz(50, 0.8)
func umgefallen() -> int: return _keg.filter(func(g: Kegel) -> bool: return g.um()).size()
func _physics_process(dt: float) -> void:
	_ct += dt; _clown.position = Vector3(1.6, 0, sin(_ct * 1.75) * 1.42); (_clown.get_child(0) as Node3D).rotation.x = cos(_ct * 1.75) * 0.28; _t += dt
	match st:
		B.ROLLT:
			if _t > 0.15:                                               # erst jetzt sind sie frei beweglich
				if _keg.any(func(g: Kegel) -> bool: return g.freeze and _k.global_position.distance_to(g.global_position) < 2.6): for q in _keg: q.freeze = false
			if _k.position.x > 9.3 or _t > 4.2 or (_t > 0.8 and _k.linear_velocity.length() < 0.7): st = B.SETZT; _t = 0.0
		B.SETZT:
			if _t > 1.7: _zaehle()
func _zaehle() -> void:
	st = B.RAEUMT; _wurf += 1; var um := umgefallen(); Game.hud.zaehler(um, 10); _k.heim(START); Sfx.at("plopp", _k.global_position, 0, 0.0, 0.6)
	for g in _keg: g.freeze = true; if g.um(): g.weg()
	if um == 10 and not geschafft: geschafft = true; Fx.burst("konfetti", to_global(Vector3(6.5, 2, 0)), 1.8); Sfx.play("bereit"); Game.level.fertig(gruppe)
	if um < 10 and _wurf < 2: Game.level.kegel_text(10 - um); await get_tree().create_timer(0.5, false).timeout; st = B.RUHE; return
	if um < 10: Sfx.play("daneben", -4); Game.level.kegel_text(-1)
	_wurf = 0; await get_tree().create_timer(1.0, false).timeout; for g in _keg: g.auf()
	await get_tree().create_timer(0.6, false).timeout; st = B.RUHE
class Ball extends RigidBody3D:
	var wer: Bowling
	func _ready() -> void:
		collision_layer = 1 | Bowling.SCHICHT; collision_mask = Bowling.SCHICHT; mass = 7.0; freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC; freeze = true; continuous_cd = true; can_sleep = false; var m := PhysicsMaterial.new(); m.friction = 0.35; m.bounce = 0.05; physics_material_override = m
		add_child(Ent.glb("kegelkugel")); Ent.sphere(self, 0.56); add_to_group("hittable"); set_meta("pound_r", 0.0); set_meta("dash_r", 1.45); contact_monitor = true; max_contacts_reported = 4; body_entered.connect(func(b: Node) -> void: if b is Kegel: Sfx.at("kegel", global_position, 0, 0.1))
	func mitte() -> Vector3: return global_position
	func hit(kind: String, by: Node3D) -> void: if kind in ["dash", "hand"]: var d := global_position - by.global_position; d.y = 0; wer.stoss(d.normalized() * 1.2 + (by as Nilo).facing() if by is Nilo else d)
	func los(v: Vector3) -> void: freeze = false; linear_velocity = v; angular_velocity = Vector3.UP.cross(v) / 0.56
	func heim(p: Vector3) -> void: freeze = true; linear_velocity = Vector3.ZERO; angular_velocity = Vector3.ZERO; position = p; rotation = Vector3.ZERO; reset_physics_interpolation(); var m := get_child(0) as Node3D; m.scale = Vector3.ONE * 0.05; create_tween().tween_property(m, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
class Kegel extends RigidBody3D:
	static var _form: ConvexPolygonShape3D
	var _o: Vector3
	var _m: Node3D
	var _raus := false
	func _ready() -> void:
		_o = position; collision_layer = 1 | Bowling.SCHICHT; collision_mask = Bowling.SCHICHT; mass = 1.5; freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC; freeze = true; center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM; center_of_mass = Vector3(0, 0.56, 0); angular_damp = 0.4; var pm := PhysicsMaterial.new(); pm.friction = 0.5; pm.bounce = 0.35; physics_material_override = pm
		if _form == null:
			_form = ConvexPolygonShape3D.new(); var v: PackedVector3Array = []; for q: Array in [[0.18, 0.0], [0.33, 0.30], [0.36, 0.52], [0.30, 0.80], [0.21, 1.38], [0.09, 1.57]]: for i in 12: v.append(Vector3(cos(TAU * i / 12.0) * q[0], q[1], sin(TAU * i / 12.0) * q[0]))
			_form.points = v
		var c := CollisionShape3D.new(); c.shape = _form; add_child(c); _m = Ent.glb("kegel"); add_child(_m)
	func um() -> bool: return _raus or basis.y.normalized().y < 0.75 or Vector2(position.x - _o.x, position.z - _o.z).length() > 0.45 or position.y < -0.2
	func weg() -> void: _raus = true; collision_layer = 0; var t := create_tween(); t.tween_property(_m, "scale", Vector3.ONE * 0.02, 0.3); t.tween_callback(func() -> void: visible = false)
	func auf() -> void: _raus = false; freeze = true; linear_velocity = Vector3.ZERO; angular_velocity = Vector3.ZERO; collision_layer = 1 | Bowling.SCHICHT; visible = true; _m.scale = Vector3.ONE; transform = Transform3D(Basis.IDENTITY, _o); reset_physics_interpolation(); _m.position.y = 3.0; create_tween().tween_property(_m, "position:y", 0.0, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
