class_name Tonnote
extends Node3D
## Eine Note aus den Orgelpfeifen. Langsam, aber in Schwaermen. Mit der Drehung oder dem Schwimmstoss zerspringt sie, und der naechste Ton von Miras Lied klingt an
const R := 0.95
const LIED := [74, 76, 78, 76, 74, 73, 74, 78, 81, 79, 79, 78, 79, 81, 76, 78, 79, 78, 76, 74, 71, 73, 78, 81, 83, 83, 81, 78, 76, 79, 81, 83, 86, 81]
static var dran := 0
var v := Vector3.ZERO
var sek := 7.0
var _t := 0.0
var _m: Node3D
func _ready() -> void:
	add_to_group("hittable"); set_meta("kein_ziel", true); set_meta("dash_r", 1.6); _m = Ent.glb("note%d" % (randi() % 2)); add_child(_m); _m.position.y = -0.7; scale = Vector3.ONE * 0.1; rotation.y = randf() * TAU
func mitte() -> Vector3: return global_position
func _physics_process(dt: float) -> void:
	_t += dt; global_position += v * dt; rotation = Vector3(sin(_t * 3.0) * 0.25, rotation.y + dt * 1.6, sin(_t * 2.3) * 0.3); scale = Vector3.ONE * maxf(0.05, smoothstep(0.0, 0.3, _t) * smoothstep(0.0, 0.35, sek - _t))
	var p := Game.player; if _t > sek: queue_free(); return
	if _t > 0.25 and p.inv <= 0.0 and Game.state == Game.State.PLAY and global_position.distance_to(p.schwimm.mitte()) < R and not p.schwimm.dreht(): p.hurt(global_position - v, 5.0); _platz(false)
func hit(kind: String, _by: Node3D) -> void: if kind == "dash": _platz(true)
func _platz(klingt: bool) -> void:
	remove_from_group("hittable"); Fx.burst("glow", global_position, 0.6); Fx.burst("blubber", global_position, 0.8)
	if klingt: Sfx.play("okt_ton", -5, 0.0, pow(2.0, (LIED[dran % LIED.size()] - 74) / 12.0)); dran += 1
	queue_free()
