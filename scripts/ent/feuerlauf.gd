class_name Feuerlauf
extends Node3D
## Gong schlagen, dann der Reihe nach durch alle Feuerreifen, bevor die Zeit um ist. Es brennt immer nur der naechste.
@export var gruppe := "feuer"
@export var zeit := 30.0
@export var reifen: Array[Dictionary] = []          ## pos, yaw (Grad), fahrt, dauer
@export var gong := Transform3D.IDENTITY
const R := 1.95
const GROSS := 0.92
var geschafft := false
var laeuft := false
var dran := 0
var _r: Array[Node3D] = []
var _rest := 0.0
var _t := 0.0
var _alt := 0.0
var _licht: OmniLight3D
func _ready() -> void:
	for q in reifen: var n := Node3D.new(); n.position = q.pos; n.rotation.y = deg_to_rad(q.yaw); var m := Ent.glb("feuerreifen"); m.scale = Vector3.ONE * GROSS; n.add_child(m); add_child(n); _r.append(n); _brenn(n, false)
	var g := Gong.new(); g.wer = self; g.transform = gong; g.name = "Gong"; add_child(g); _licht = OmniLight3D.new(); _licht.light_color = Color(1.0, 0.55, 0.2); _licht.omni_range = 9.0; _licht.light_energy = 2.2; _licht.visible = false; add_child(_licht)
func _brenn(n: Node3D, an: bool) -> void: (n.find_child("flammen", true, false) as Node3D).visible = an
func mitte(i: int) -> Vector3: return _r[i].global_position + Vector3.UP * 2.6 * GROSS
func los() -> void:
	if laeuft: return
	laeuft = true; dran = 0; _rest = zeit; Game.hud.uhr(zeit); Game.hud.zaehler(0, _r.size()); _naechster()
func _naechster() -> void:
	for i in _r.size(): _brenn(_r[i], i == dran)
	_licht.visible = true; _alt = 0.0; Sfx.at("funke", mitte(dran), 2); Fx.burst("spark", mitte(dran), 1.2)
func _physics_process(dt: float) -> void:
	_t += dt; for i in _r.size(): var q: Dictionary = reifen[i]; if q.get("fahrt", Vector3.ZERO) != Vector3.ZERO: _r[i].position = q.pos + q.fahrt * sin(_t * TAU / q.get("dauer", 4.0))
	if not laeuft: return
	var v := _rest; _rest -= dt; if fmod(v, 1.0 if _rest > 5.0 else 0.5) < dt: Sfx.play("tick", -8 if _rest > 5.0 else -4, 0.0, 1.0 if _rest > 5.0 else 1.25)
	_licht.global_position = mitte(dran); var p := Game.player; var l := _r[dran].global_transform.affine_inverse() * (p.global_position + Vector3.UP * 0.55); l.y -= 2.6 * GROSS
	if _alt != 0.0 and signf(l.z) != signf(_alt) and absf(l.z - _alt) < 1.5 and Vector2(l.x, l.y).length() < R:
		Sfx.play("whoosh", -3); Sfx.play("coin", -2, 0.0, 0.7 + dran * 0.05); Game.buzz(25, 0.5); _brenn(_r[dran], false); dran += 1; Game.hud.zaehler(dran, _r.size())
		if dran >= _r.size(): laeuft = false; geschafft = true; _licht.visible = false; Game.hud.uhr(0.0); Sfx.play("bereit"); Fx.burst("konfetti", p.global_position + Vector3.UP, 1.6); Game.level.fertig(gruppe); return
		_naechster(); return
	_alt = l.z
	if _rest <= 0.0 or p.global_position.distance_to(mitte(dran)) > 90.0: laeuft = false; _licht.visible = false; Game.hud.uhr(0.0); for n in _r: _brenn(n, false)
	if not laeuft and _rest <= 0.0: Sfx.play("daneben", -4); Game.level.feuer_text(dran, _r.size())
class Gong extends StaticBody3D:
	var wer: Feuerlauf
	var _g: Node3D
	var _w := 0.0
	func _ready() -> void:
		collision_layer = 1; add_to_group("hittable"); set_meta("pound_r", 1.6); set_meta("dash_r", 1.4); var m := Ent.glb("startgong"); add_child(m); _g = m.get_node("sw"); for s: float in [-1.0, 1.0]: var c := Ent.cyl(self, 0.20, 2.7, 1.35); c.position.x = s
		Ent.box(self, Vector3(1.6, 1.6, 0.2), Vector3(0, 1.42, 0))
	func mitte() -> Vector3: return global_position + Vector3.UP * 1.42
	func radius() -> float: return 0.8
	func hit(_kind: String, _by: Node3D) -> void: if _w <= 0.3: _w = 1.6; Sfx.at("glocke", mitte(), 3, 0.0, 0.5); Game.cam.shake(0.15); wer.los()
	func _process(dt: float) -> void: _w = maxf(0.0, _w - dt); _g.rotation.x = sin(_w * 22.0) * 0.10 * _w
