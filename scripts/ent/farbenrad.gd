class_name Farbenrad
extends Node3D
## Sechs Felder rund um eine Saeule. Der Wuerfel oben zeigt eine Farbe; wer dann nicht auf dem richtigen Feld steht, faellt ins Saegemehl.
@export var gruppe := "farben"
@export var hoch := 2.2
enum F {RUHE, WUERFELT, ZEIGT, FAELLT, HEBT}
const ZEITEN := [2.7, 2.3, 2.0, 1.75, 1.6, 1.45, 1.35]
const AUSSEN := 6.4
const INNEN := 1.62
var st := F.RUHE
var runde := 0
var ziel := 0
var geschafft := false
var _t := 0.0
var _w := 0.0                      ## Drehung der Scheibe
var _wv := 0.0
var _f: Array[AnimatableBody3D] = []
var _tief: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _wu: Array[Node3D] = []
var _halter: Node3D
var _bild := 0
func _ready() -> void:
	add_child(Ent.glb("farbkranz")); var s := Ent.glb("farbsaeule"); s.position.y = hoch; add_child(s); var u := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 1.2; cm.bottom_radius = 1.45; cm.height = hoch; u.mesh = cm; u.position.y = hoch * 0.5 - 0.3; u.material_override = load("res://assets/materials/c_violett.tres"); add_child(u)
	var b := Mitte.new(); b.wer = self; b.position.y = hoch; add_child(b)
	_halter = Node3D.new(); _halter.position.y = hoch + 4.31; add_child(_halter); for i in 6: var q := Ent.glb("farbwuerfel%d" % i); q.visible = i == 0; _halter.add_child(q); _wu.append(q)
	for i in 6:
		var k := AnimatableBody3D.new(); k.sync_to_physics = false; k.collision_layer = 1; k.name = "Feld%d" % i; var m := Ent.glb("farbfeld%d" % i); for x: Node in m.find_children("*", "StaticBody3D", true, false): x.free()
		k.add_child(m); var v: PackedVector3Array = []; for y: float in [0.0, -0.42]: v.append_array([Vector3(cos(PI / 6) * INNEN, y, sin(PI / 6) * INNEN), Vector3(cos(PI / 6) * INNEN, y, -sin(PI / 6) * INNEN)]); for a in 7: var w := (a / 6.0 - 0.5) * PI / 3.0; v.append(Vector3(cos(w) * AUSSEN, y, sin(w) * AUSSEN))
		var c := CollisionShape3D.new(); var sh := ConvexPolygonShape3D.new(); sh.points = v; c.shape = sh; k.add_child(c); add_child(k); _f.append(k)
	_stell()
func _stell() -> void: for i in 6: _f[i].position = Vector3(0, hoch - _tief[i], 0); _f[i].rotation.y = _w + i * PI / 3.0
## Mitte des Feldes i in der Welt
func feld(i: int) -> Vector3: return to_global(_f[i].position + Basis(Vector3.UP, _w + i * PI / 3.0) * Vector3(4.2, 0, 0))
func wo(p: Vector3) -> int: var q := to_local(p); return posmod(roundi((atan2(-q.z, q.x) - _w) / (PI / 3.0)), 6)
func los() -> void:
	if st != F.RUHE: return
	runde = 0; Sfx.at("trommel", global_position, 2, 0.0, 0.7); Game.cam.shake(0.2); _naechste()
func _naechste() -> void:
	st = F.WUERFELT; _t = 0.0; var alt := ziel; var da := wo(Game.player.global_position); while ziel == alt or ziel == da or (runde >= 4 and mini(posmod(ziel - da, 6), posmod(da - ziel, 6)) > 2): ziel = randi() % 6
	_wv = [0.0, 0.0, 0.0, 0.22, -0.26, 0.32, -0.36][runde]
func _zeig(i: int) -> void: for k in 6: _wu[k].visible = k == i
func _physics_process(dt: float) -> void:
	if st == F.RUHE: _w = lerp_angle(_w, roundf(_w / (PI / 3.0)) * PI / 3.0, minf(1.0, dt * 2.0)); _stell(); return
	_t += dt; _w = fmod(_w + _wv * dt, TAU); var p := Game.player; var q := to_local(p.global_position)
	match st:
		F.WUERFELT:
			var n := int(_t * 14.0); if n != _bild: _bild = n; _zeig(n % 6); Sfx.at("klopf", _halter.global_position, -10, 0.05, 1.5)
			_halter.rotation.y += dt * 14.0 * (1.0 - _t / 0.95); if _t > 0.95: st = F.ZEIGT; _t = 0.0; _zeig(ziel); _halter.rotation.y = 0.0; _halter.scale = Vector3.ONE * 1.3; create_tween().tween_property(_halter, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Sfx.play("glocke", -6, 0.0, 1.0 + 0.06 * runde); Game.hud.zaehler(runde + 1, ZEITEN.size())
		F.ZEIGT:
			var z: float = ZEITEN[runde]; var v := maxf(0.0, _t - z * 0.45); for i in 6: if i != ziel: _tief[i] = absf(sin(v * 38.0 + i)) * 0.035 * minf(1.0, v * 5.0)
			if fmod(_t, z / 4.0) < dt: Sfx.at("tick", _halter.global_position, -4, 0.0, 1.0 + _t / z * 0.5)
			if _t > z: st = F.FAELLT; _t = 0.0; Sfx.at("kiste", global_position, 0, 0.05, 0.8); Game.cam.shake(0.25)
		F.FAELLT:
			for i in 6: if i != ziel: _tief[i] = minf(hoch - 0.62, 18.0 * _t * _t)
			if _t > 2.1: st = F.HEBT; _t = 0.0; Sfx.at("ratchet", global_position, -4, 0.0, 0.8)
		F.HEBT:
			for i in 6: if i != ziel: _tief[i] = (hoch - 0.62) * (1.0 - smoothstep(0.0, 0.9, _t))
			if _t > 1.0:
				for i in 6: _tief[i] = 0.0
				runde += 1; if runde >= ZEITEN.size(): _ende(true)
				else: _naechste()
	_stell()
	if st in [F.FAELLT, F.HEBT, F.ZEIGT, F.WUERFELT] and (q.y < hoch - 0.9 or Vector2(q.x, q.z).length() > AUSSEN + 1.2 or p._dead): _ende(false)
func _ende(gut: bool) -> void:
	st = F.RUHE; _wv = 0.0; for i in 6: if _tief[i] > 0.0: create_tween().tween_method(func(x: float) -> void: _tief[i] = x, _tief[i], 0.0, 0.8).set_delay(0.9)
	if gut: geschafft = true; Fx.burst("konfetti", global_position + Vector3.UP * (hoch + 3.0), 2.0); Sfx.play("bereit"); Game.level.fertig(gruppe)
	elif to_local(Game.player.global_position).length() < 40.0: Sfx.play("daneben", -4); Game.level.farben_text(runde)
class Mitte extends StaticBody3D:
	var wer: Farbenrad
	func _ready() -> void: collision_layer = 1; add_to_group("hittable"); add_to_group("duenn"); set_meta("pound_r", 2.9); set_meta("dash_r", 2.2); Ent.cyl(self, 1.50, 6.5, 2.75)
	func mitte() -> Vector3: return global_position + Vector3.UP * 0.7
	func radius() -> float: return 1.5
	func hit(_kind: String, _by: Node3D) -> void: wer.los()
