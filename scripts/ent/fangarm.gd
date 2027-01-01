class_name Fangarm
extends Node3D
## Einer von Oktavias Armen, kommt aus einem Rohr im Boden. Die Haltung rechnet das Skript: zehn Knochen, jeder ein Stueck weiter gebeugt.
## Erst blubbert es aus dem Rohr, dann kommt er, holt aus und haut im Takt dorthin, wo Nilo gerade ist. Danach klebt er kurz fest.
enum Z { WEG, BLUBBER, RAUS, WIEGT, HOL, SCHLAG, KLEBT, HOCH, PUTZ, RUNTER }
const N := 10
const LANG := 13.0
const BEUG := [0.40, 0.33, 0.19, 0.08, 0.02, -0.01, -0.01, -0.02, 0.01, 0.01]
signal geputzt(a: Fangarm)
var z := Z.WEG
var takt := 0.5                        ## Sekunden pro Schlag
var bleibt := 1                        ## so oft haut er, bevor er geht
var fest_ziel := Vector3.INF           ## immer hierhin statt auf Nilo
var horn := Vector3.ZERO               ## diesen Trichter putzt er frei
var horn_nr := -1
var _t := 0.0
var _hub := -15.0
var _x: PackedFloat32Array = []        ## Beugung nach vorn je Knochen, und zur Seite
var _s: PackedFloat32Array = []
var _sk: Skeleton3D
var _ruhe: Array[Quaternion] = []
var _idx: PackedInt32Array = []
var _m: Node3D
var _bl: CPUParticles3D
var _hat := false
var _e := 0.0
var _zeit := 0.0
var _pts: PackedVector3Array = []

func _ready() -> void:
	set_meta("kein_ziel", true); set_meta("dash_r", 1.9); _m = Ent.glb("okt_arm"); add_child(_m); _sk = _m.find_children("*", "Skeleton3D", true, false)[0]; var a := _m.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if a: a.stop(); a.active = false
	for i in N: var b := _sk.find_bone("c%d" % i); _idx.append(b); _ruhe.append(_sk.get_bone_rest(b).basis.get_rotation_quaternion()); _x.append(0.0); _s.append(0.0); _pts.append(Vector3.ZERO)
	for q: MeshInstance3D in _m.find_children("*", "MeshInstance3D", true, false): q.custom_aabb = AABB(Vector3(-13, -16, -13), Vector3(26, 32, 26))
	_bl = CPUParticles3D.new(); _bl.emitting = false; _bl.amount = 60 if Look.plus() else 30; _bl.lifetime = 1.5; _bl.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; _bl.emission_sphere_radius = 1.0; _bl.direction = Vector3.UP; _bl.spread = 14.0; _bl.gravity = Vector3.UP * 2.0; _bl.initial_velocity_min = 3.0; _bl.initial_velocity_max = 6.0; _bl.scale_amount_min = 0.6; _bl.scale_amount_max = 2.0; var q := QuadMesh.new(); q.size = Vector2.ONE * 0.24; q.material = Fx._mat("p_blase", false); _bl.mesh = q; _bl.color = Color(1.0, 0.75, 0.95, 0.9); _bl.position.y = 0.6; add_child(_bl); _setz()
func frei() -> bool: return z == Z.WEG
## vorlauf: Schlaege, die es vorher blubbert. Mit Blubbern + 2 + 2 + 1 Schlaegen haut er auf den naechsten Schlag
func komm(vorlauf := 2.0, oft := 1) -> void: bleibt = oft; _blub_t = vorlauf; horn_nr = -1; _geh(Z.BLUBBER); Sfx.at("rohr_blubbern", global_position, -2, 0.05)
func putz(wo: Vector3, nr: int) -> void: horn = wo; horn_nr = nr; _blub_t = 2.0; _geh(Z.BLUBBER); Sfx.at("rohr_blubbern", global_position, -2, 0.05)
var _blub_t := 2.0
func geh_weg() -> void:
	if not z in [Z.WEG, Z.RUNTER]: _geh(Z.RUNTER if z != Z.BLUBBER else Z.WEG)
func _geh(n: Z) -> void:
	z = n; _t = 0.0; _hat = false; _bl.emitting = n == Z.BLUBBER
	if n in [Z.KLEBT, Z.PUTZ]: add_to_group("hittable"); add_to_group("hupbar")
	else: remove_from_group("hittable"); remove_from_group("hupbar")
func sofort_weg() -> void: _geh(Z.WEG); _hub = -15.0; _setz()
func _ziel() -> Vector3: return fest_ziel if fest_ziel != Vector3.INF else Game.player.schwimm.mitte()
func _schau(wo: Vector3, k: float) -> void: var d := wo - global_position; rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), k)
## Wie weit er sich beugen muss, damit die Spitze dorthin zeigt: 90 Grad liegt er flach auf dem Boden
func _nach(wo: Vector3) -> float: var d := wo - global_position; return clampf(PI * 0.5 - atan2(d.y - 2.3, maxf(0.5, Vector2(d.x, d.z).length() - 1.0)), 0.10, 1.62)
func _wieg(t: float, k := 1.0) -> void:
	for i in N: _sx[i] = (deg_to_rad(3.0 + 3.4 * sin(t * PI - i * 0.55)) * (0.4 + i * 0.11) - 0.04) * k; _ss[i] = deg_to_rad(4.4 * sin(t * PI - i * 0.6 + 1.3)) * (0.4 + i * 0.11) * k
var _sx: PackedFloat32Array = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
var _ss: PackedFloat32Array = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
func _physics_process(dt: float) -> void:
	if z == Z.WEG: return
	_t += dt; _zeit += dt; var s := _t / takt; var weich := 7.0
	match z:
		Z.BLUBBER:
			_schau(_ziel() if horn_nr < 0 else horn, 1.0)
			if s >= _blub_t: _geh(Z.RAUS); Sfx.at("arm_raus", global_position, 0, 0.05); Fx.burst("blubber", global_position + Vector3.UP, 2.0)
		Z.RAUS:
			_wieg(_zeit, 1.0); _hub = lerpf(-15.0, 0.0, 1.0 - pow(1.0 - clampf(s / 2.0, 0.0, 1.0), 3.0)); weich = 12.0
			if s >= 2.0: _geh(Z.WIEGT if horn_nr < 0 else Z.PUTZ)
		Z.WIEGT:
			_wieg(_zeit); _schau(_ziel(), 1.0 - exp(-dt * 7.0))
			if s >= 2.0: _geh(Z.HOL); Sfx.at("arm_hol", global_position + Vector3.UP * 6.0, -1, 0.05)
		Z.HOL:
			_schau(_ziel(), (1.0 - exp(-dt * 6.0)) * (1.0 if s < 0.5 else 0.0)); if s < 0.5: _e = _nach(_ziel())
			for i in N: _sx[i] = deg_to_rad(-13.0 + i * 1.2); _ss[i] = 0.0
			weich = 9.0; if s >= 0.72: _geh(Z.SCHLAG)
		Z.SCHLAG:
			for i in N: _sx[i] = _e * BEUG[i]
			weich = 17.0; _trifft(0.55)
			if s >= 0.28 and not _bumm: _bumm = true; Sfx.at("arm_schlag", _pts[7], 2, 0.05); Fx.burst("blubber", _pts[8], 1.8); Game.cam.shake(0.30 if _e > 1.3 else 0.12); Game.buzz(25, 0.4)
			if s >= 0.55: _bumm = false; _geh(Z.KLEBT)
		Z.KLEBT:
			for i in N: _sx[i] = _e * BEUG[i] + (deg_to_rad(5.0 * sin(_zeit * 26.0)) if i > 6 else 0.0)
			if s >= 2.0: bleibt -= 1; _geh(Z.HOCH if bleibt > 0 else Z.RUNTER)
		Z.HOCH:
			_wieg(_zeit); weich = 6.0; if s >= 1.0: _geh(Z.HOL); Sfx.at("arm_hol", global_position + Vector3.UP * 6.0, -1, 0.05)
		Z.PUTZ:
			_schau(horn, 1.0 - exp(-dt * 6.0)); _e = _nach(horn)
			for i in N: _sx[i] = _e * BEUG[i] + deg_to_rad(4.0 * sin(_zeit * 11.0)) * (1.0 if i > 5 else 0.0); _ss[i] = deg_to_rad(5.0 * cos(_zeit * 11.0)) * (1.0 if i > 5 else 0.0)
			weich = 4.0
			if int(s * 2.0) != int((s - dt / takt) * 2.0) and s > 1.0: Sfx.at("quietsch", horn, -8, 0.1); Fx.burst("blubber", horn, 0.7)
			if s >= 8.0: geputzt.emit(self); _geh(Z.RUNTER)
		Z.RUNTER:
			_wieg(_zeit, 0.8); weich = 6.0; _hub = lerpf(0.0, -15.0, pow(clampf(s / 2.0, 0.0, 1.0), 2.0))
			if s >= 2.0: _geh(Z.WEG); _hub = -15.0
	var k := 1.0 - exp(-dt * weich)
	for i in N: _x[i] = lerpf(_x[i], _sx[i], k); _s[i] = lerpf(_s[i], _ss[i], k)
	_setz()
	# Ruhig daneben: er schiebt Nilo sanft zur Seite, statt durch ihn hindurchzugehen
	if z != Z.SCHLAG and z != Z.BLUBBER:
		var p := Game.player; var m := p.schwimm.mitte(); var n := _naechster(m); var d := m - (n[0] as Vector3); var r: float = n[1] + 0.5
		if d.length() < r and d.length() > 0.02 and p.st == Nilo.S.SWIM: p.sog += d.normalized() * (r - d.length()) * 14.0
var _bumm := false
func _setz() -> void:
	_m.position.y = _hub; _m.visible = _hub > -14.9 and z != Z.WEG
	for i in N: _sk.set_bone_pose_rotation(_idx[i], _ruhe[i] * Quaternion(Vector3.RIGHT, _x[i]) * Quaternion(Vector3.BACK, _s[i]))
	if not is_inside_tree(): return
	for i in N: _pts[i] = _sk.global_transform * _sk.get_bone_global_pose(_idx[i]).origin
static func dicke(i: float) -> float: return lerpf(0.98, 0.22, pow(clampf(i / 10.0, 0.0, 1.0), 1.1))
## Naechste Stelle auf dem Arm: [Ort, halbe Dicke dort]
func _naechster(m: Vector3) -> Array:
	var b := 1e9; var o := Vector3.ZERO; var r := 0.0; var spitz := _pts[N - 1] * 2.0 - _pts[N - 2]
	for i in N:
		var e := _pts[i + 1] if i < N - 1 else spitz; var q := Geometry3D.get_closest_point_to_segment(m, _pts[i], e); var l := q.distance_to(m)
		if l < b: b = l; o = q; r = dicke(i + 0.5)
	return [o, r]
func mitte() -> Vector3: return _naechster(Game.player.schwimm.mitte())[0]
func _trifft(mehr: float) -> void:
	if _hat: return
	var p := Game.player; var m := p.schwimm.mitte(); var n := _naechster(m)
	if m.distance_to(n[0]) < float(n[1]) + mehr and p.inv <= 0.0 and Game.state == Game.State.PLAY: _hat = true; p.hurt(n[0], 8.0)
func hit(kind: String, by: Node3D) -> void: if kind == "dash" and by is Nilo: _autsch()
func hupe(_von: Vector3, d: float) -> void: if z == Z.PUTZ and d < 9.0: _autsch()
func _autsch() -> void:
	if not z in [Z.KLEBT, Z.PUTZ]: return
	var o := mitte(); Fx.burst("glow", o, 0.9); Fx.burst("blubber", o, 1.4); Sfx.at("arm_autsch", o, 1, 0.06); Fx.hitstop(0.04); Game.cam.shake(0.2); _geh(Z.RUNTER)
