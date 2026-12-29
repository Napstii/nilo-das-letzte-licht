class_name Bowling
extends Node3D
## Kegelbahn entlang +x. Nilo rutscht in die Kugel (oder verpasst ihr eine Ohrfeige), sie rollt in seine Richtung. Zwei Wuerfe je Aufstellung.
@export var gruppe := "bowling"
const START := Vector3(-7.2, 0.78, 0)
var _k: Node3D
var _keg: Array = []
var _v := Vector3.ZERO
var _rollt := false
var _wurf := 0
var geschafft := false
var _t := 0.0
func _ready() -> void:
	_k = Ball.new(); _k.wer = self; _k.position = START; add_child(_k)
	for r in 4: for i in r + 1: var g := Ent.glb("kegel"); g.position = Vector3(6.2 + r * 0.95, 0.0, (i - r * 0.5) * 1.02); add_child(g); _keg.append({"n": g, "o": g.position, "um": false, "t": -1.0, "d": Vector3.RIGHT})
func stoss(d: Vector3) -> void:
	if _rollt: return
	d = global_basis.inverse() * d; d.y = 0; d = d.normalized(); if d.x < 0.55: d = Vector3(0.8, 0, signf(d.z) * 0.6)
	_v = d * 14.0; _rollt = true; _t = 0.0; Sfx.at("kugel_rollt", _k.global_position, 1, 0.04); Game.cam.shake(0.2); Game.buzz(50, 0.8)
func _physics_process(dt: float) -> void:
	for g: Dictionary in _keg:
		if g.t < 0.0: continue
		g.t += dt; var n: Node3D = g.n; var k := minf(g.t / 0.35, 1.0); n.basis = Basis(Vector3.UP.cross(g.d).normalized(), k * PI * 0.5); n.position = g.o + g.d * minf(g.t * 5.0, 1.4) + Vector3.UP * (sin(k * PI) * 0.35 + 0.32 * k); if g.t > 1.0 and n.visible: n.visible = false
		if k > 0.35 and not g.get("weiter", false):
			g.weiter = true; for q: Dictionary in _keg: if not q.um and (q.o - g.o).length() < 1.35 and (q.o - g.o).normalized().dot(g.d) > 0.55: _um(q, ((q.o - g.o).normalized() + g.d).normalized())
	if not _rollt: return
	_t += dt; _k.position += _v * dt; _k.rotate(Vector3.UP.cross(_v).normalized(), _v.length() * dt / 0.75); if absf(_k.position.z) > 1.75 and signf(_v.z) == signf(_k.position.z): _v.z = -_v.z * 0.8; Sfx.at("bounce", _k.global_position, -6, 0.1, 0.8)
	for g: Dictionary in _keg: var q: Vector3 = g.o - Vector3(_k.position.x, 0, _k.position.z); if not g.um and q.length() < 1.12: _um(g, (q.normalized() + _v.normalized() * 0.8).normalized())
	if _k.position.x > 10.0 or _t > 3.0: _ende()
func _um(g: Dictionary, d: Vector3) -> void: g.um = true; g.t = 0.0; g.d = d; g.weiter = false; Sfx.at("kegel", to_global(g.o), 0, 0.1)
func _ende() -> void:
	_rollt = false; _wurf += 1; await get_tree().create_timer(0.9).timeout; var um := _keg.filter(func(g: Dictionary) -> bool: return g.um).size(); Game.hud.zaehler(um, 10); _k.position = START; _k.scale = Vector3.ONE * 0.05; create_tween().tween_property(_k, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Sfx.at("plopp", _k.global_position, 0, 0.0, 0.6)
	if um == 10:
		_wurf = 0; if not geschafft: geschafft = true; Fx.burst("konfetti", to_global(Vector3(7, 2, 0)), 1.8); Sfx.play("bereit"); Game.level.fertig(gruppe)
	elif _wurf < 2: Game.level.kegel_text(10 - um); return
	else: _wurf = 0; Sfx.play("daneben", -4); Game.level.kegel_text(-1)
	await get_tree().create_timer(0.8).timeout; for g: Dictionary in _keg: g.um = false; g.t = -1.0; var n: Node3D = g.n; n.visible = true; n.basis = Basis.IDENTITY; n.position = g.o + Vector3.UP * 3.0; create_tween().tween_property(n, "position", g.o, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
class Ball extends AnimatableBody3D:
	var wer: Bowling
	func _ready() -> void: sync_to_physics = false; collision_layer = 1; add_child(Ent.glb("kegelkugel")); Ent.sphere(self, 0.74); add_to_group("hittable"); set_meta("pound_r", 0.0); set_meta("dash_r", 1.55)
	func mitte() -> Vector3: return global_position
	func hit(kind: String, by: Node3D) -> void: if kind in ["dash", "hand"]: var d := global_position - by.global_position; wer.stoss((d.normalized() + (by as Nilo).facing() * 1.5) if by is Nilo else d)
