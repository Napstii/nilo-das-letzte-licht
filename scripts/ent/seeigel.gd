class_name Seeigel
extends Node3D
## Gummi-Seeigel: sticht bei Beruehrung und laesst sich nicht besiegen, nur umschwimmen (oder kurz anhalten).
## art: steht, pendelt (an einer Perlkette), laeuft (zwischen hier und hin), kreist (um die Achse des Knotens)
@export var art := "steht"
@export var hin := Vector3.ZERO           ## laeuft: Ziel relativ zum Anfang
@export var lang := 3.0                   ## pendelt: Kette, kreist: Radius
@export var winkel := 0.9
@export var sek := 3.0
@export var phase := 0.0
@export var gross := 1.0
@export var form := 0
const R := 0.72
var _m: Node3D
var _arm: Node3D
var _t := 0.0
var stop: Standbild
func _ready() -> void:
	_m = Ent.glb("seeigel%d" % form); _m.scale = Vector3.ONE * gross; _arm = Node3D.new(); add_child(_arm); _arm.add_child(_m); _t = phase * sek; stop = Standbild.an(self, Vector3.ZERO, R * gross)
	if art == "pendelt":
		for i in ceili(lang): var k := Ent.glb("perlkette"); k.position.y = -i; k.scale.y = minf(1.0, lang - i); _arm.add_child(k)
		_m.position.y = -lang - 0.3 * gross
	elif art == "kreist": _m.position.x = lang
	else: _m.rotation.y = phase * TAU
	_setz(0.0)
func mitte() -> Vector3: return _m.global_position
func _setz(dt: float) -> void:
	match art:
		"pendelt": _arm.rotation.z = winkel * sin(TAU * _t / sek); _m.rotation.y += dt * 0.6
		"kreist": _arm.rotation.y = TAU * _t / sek; _m.rotation.y -= dt * 2.0
		"laeuft": var u := 0.5 - 0.5 * cos(TAU * _t / sek); _arm.position = hin * u; if hin.length() > 0.1: _m.rotate((hin.normalized().cross(Vector3.DOWN) + Vector3(0.001, 0, 0)).normalized(), dt * 2.6 * signf(sin(TAU * _t / sek)))
		_: _m.position.y = 0.04 * sin(_t * 1.6)
	stop.position = to_local(_m.global_position)
func _physics_process(d: float) -> void:
	var p := Game.player; if p == null or p.global_position.distance_to(global_position) > 55.0: return
	var dt := stop.dt(d); _t += dt; if dt > 0.0: _setz(dt)
	if stop.steht or p._dead or Game.state != Game.State.PLAY: return
	if p.schwimm.mitte().distance_to(_m.global_position) < R * gross + 0.34: p.hurt(_m.global_position, 8.0)
