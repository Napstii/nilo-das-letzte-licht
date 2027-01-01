class_name Taucheranzug
extends Node3D
## Der hohle Riesentaucher atmet: Beim Einatmen zieht die Stroemung nach oben, beim Ausatmen blaest sie alles wieder hinunter.
## Wer sich dann nicht in eine Tasche oder einen Aermel rettet, landet wieder im Stiefel
const EIN := 2.2
const AUS := 3.0
const PAUSE := 0.7
var zu: Array[PackedVector3Array] = [[Vector3(3, 2.6, 0), Vector3(3, 7, 0), Vector3(2.1, 10.6, 0)], [Vector3(0, 11.0, 0), Vector3(0, 14.4, 0), Vector3(0, 16.4, 0)]]
var _st: Array[Stroemung] = []
var _b: Array[CPUParticles3D] = []
var _z := 0.0
var _ph := 0
var atem := 0.0                       ## -1 bis 1, nach oben positiv
func _ready() -> void:
	add_child(Ent.glb("taucher")); add_to_group("finster")
	for i in zu.size():
		var s := Stroemung.new(); var w: PackedVector3Array = []; for q in zu[i]: w.append(global_transform * q)
		s.punkte = w; s.radius = 2.1 if i == 0 else 3.3; s.kraft = 0.0; s.sammelt = 0.0; s.sichtbar = false; add_child(s); _st.append(s)
## Innen scheint nur wenig Licht herein
func finster(o: Vector3) -> bool:
	var q := to_local(o); if q.y < 0.5 or q.y > 18.5 or absf(q.x) > 7.6 or absf(q.z) > 4.5: return false
	return Vector2(q.x, q.z).length() < 3.4 and q.y > 9.5 or absf(absf(q.x) - 3.0) < 1.9 and absf(q.z) < 1.9 and q.y < 11.0 or absf(q.y - 14.4) < 1.3 and absf(q.x) < 5.0 and absf(q.z) < 1.3
func drin(o: Vector3) -> bool: return finster(o) or to_local(o).distance_to(Vector3(0, 21.1, 0)) < 3.3
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or p.global_position.distance_to(global_position) > 70.0: return
	_z += dt; var l: float = [EIN, PAUSE, AUS, PAUSE][_ph]; if _z > l: _ph = (_ph + 1) % 4; _z = 0.0; if _ph % 2 == 0: _ton(p)
	var ziel: float = [1.0, 0.0, -1.0, 0.0][_ph]; atem = move_toward(atem, ziel, dt * 3.2); for s in _st: s.kraft = 3.5 * atem if atem > 0.0 else 14.0 * atem
	if drin(p.schwimm.mitte()) and atem != 0.0 and fmod(_z, 0.12) < dt: var a := randf() * TAU; Fx.burst("blubber", to_global(_streu(a, p)), 0.35)
func _streu(a: float, p: Nilo) -> Vector3: var q := to_local(p.schwimm.mitte()); return q + Vector3(cos(a) * 1.3, signf(atem) * -2.2, sin(a) * 1.3)
func _ton(p: Nilo) -> void:
	if p.schwimm.mitte().distance_to(to_global(Vector3(0, 12, 0))) > 22.0: return
	Sfx.at("atem_ein" if _ph == 0 else "atem_aus", to_global(Vector3(0, 15, 0)), 2 if drin(p.schwimm.mitte()) else -8, 0.03); if _ph == 2: Fx.burst("blubber", to_global(Vector3(2.2, 24.2, -3.6)), 3.0)
