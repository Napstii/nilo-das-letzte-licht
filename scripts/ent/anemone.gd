class_name Anemone
extends Node3D
## Brennt bei Beruehrung. Beim Hupen zieht sie sich drei Sekunden ein. Danach ist sie sauer und hoert eine Weile gar nicht hin. y zeigt von der Wand weg
@export var art := 0
@export var gross := 1.0
const EIN := 3.0
const TAUB := 2.4
enum A { OFFEN, WEG, SAUER }
var st := A.OFFEN
var _z := 0.0
var _k := 0.0                    ## 1 = eingezogen
var _ar: Node3D
var _fu: Node3D
var _t := 0.0
func _ready() -> void:
	var m := Ent.glb("anemone_g%d" % art); m.scale = Vector3.ONE * gross; add_child(m); Ent.frei(m); _ar = m.find_child("arme", true, false); _fu = m.find_child("fuss", true, false); _t = fmod(absf(position.x * 2.1 + position.y * 3.3 + position.z), 7.0); add_to_group("hupbar")
func mitte() -> Vector3: return global_position + global_basis.y * 0.8 * gross
func hupe(_von: Vector3, _d: float) -> void:
	if st == A.OFFEN: st = A.WEG; _z = 0.0; Sfx.at("anemone", global_position, -7, 0.12)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or p.global_position.distance_to(global_position) > 32.0: return
	_t += dt; _z += dt; var ziel := 1.0 if st == A.WEG else 0.0
	if st == A.WEG and _z > EIN: st = A.SAUER; _z = 0.0
	elif st == A.SAUER and _z > TAUB: st = A.OFFEN
	if st == A.WEG and _z > EIN - 0.7: ziel = 0.90 + 0.05 * sin(_z * 24.0)           # gleich kommt sie wieder
	_k = move_toward(_k, ziel, dt * (6.0 if ziel > _k else 2.2)); var w := 0.10 if st != A.SAUER else 0.20; var v := 1.6 if st != A.SAUER else 6.0
	_ar.scale = Vector3(lerpf(1.0, 0.46, _k), lerpf(1.0 + w * 0.5 * sin(_t * v), 0.10, _k), lerpf(1.0, 0.46, _k)); _ar.rotation = Vector3(w * sin(_t * v * 0.8), 0, w * cos(_t * v * 0.7)) * (1.0 - _k); _fu.scale = Vector3(1.0 + 0.12 * _k, 1.0 - 0.18 * _k, 1.0 + 0.12 * _k)
	if _k > 0.45 or p._dead or p.inv > 0.0 or Game.state != Game.State.PLAY: return
	var u := global_basis.y; var q := Geometry3D.get_closest_point_to_segment(p.schwimm.mitte(), global_position + u * 0.9 * gross, global_position + u * 2.2 * gross)
	if q.distance_to(p.schwimm.mitte()) < 0.95 * gross + 0.30: p.hurt(global_position, 7.0); Sfx.at("zisch", q, -6, 0.1, 1.4)
