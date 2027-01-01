class_name Muraene
extends Node3D
## Springteufel im Rohr: Sie schnellt heraus, wenn jemand vor der Oeffnung vorbeikommt. Schlag auf den Kopf, dann ist eine Weile Ruhe. Blickt nach +z
@export var art := 0
@export var lang := 5.0
@export var rohr := true
enum M { LAUERT, ZITTERT, VOR, HAELT, ZURUECK, BENOMMEN }
var st := M.LAUERT
var aus := 0.0                         ## so weit steckt der Kopf draussen
var _z := 0.0
var _k: Node3D
var _ki: Node3D
var _h: Node3D
var _t := 0.0
var stop: Standbild
func _ready() -> void:
	if rohr: add_child(Ent.glb("muraenenrohr"))
	var g := Ent.glb("muraene%d" % art); add_child(g); _k = g.find_child("kopf", true, false); _ki = g.find_child("kiefer", true, false); _h = g.find_child("hals", true, false); _ki.reparent(_k); add_to_group("hittable"); stop = Standbild.an(self, Vector3.ZERO, 0.8); _t = position.x; _lage()
func mitte() -> Vector3: return to_global(Vector3(0, 0, aus))
func _lage() -> void: _k.position.z = aus - 0.35; _h.position.z = -1.4; _h.scale.z = maxf(0.05, aus + 0.85); stop.position = Vector3(0, 0, aus)
func _physics_process(d: float) -> void:
	var p := Game.player; if p == null or p.global_position.distance_to(global_position) > 45.0: return
	var dt := stop.dt(d); if dt <= 0.0: return
	_t += dt; _z += dt; var q := to_local(p.schwimm.mitte()); var kann := Game.state == Game.State.PLAY and not p._dead and p.schutz == Vector3.INF; var ma := 0.08 + 0.06 * sin(_t * 2.0)
	match st:
		M.LAUERT: aus = lerpf(aus, 0.10 + 0.08 * sin(_t * 1.7), minf(1.0, dt * 5.0)); if _z > 0.6 and kann and q.z > 0.4 and q.z < lang + 1.0 and Vector2(q.x, q.y).length() < 1.5: st = M.ZITTERT; _z = 0.0; Sfx.at("alert", global_position, -4, 0.0, 0.6)
		M.ZITTERT: aus = 0.35 + 0.05 * sin(_t * 60.0); ma = 0.55; if _z > 0.48: st = M.VOR; _z = 0.0; Sfx.at("schnapp", global_position, 0, 0.05); Fx.burst("blubber", mitte(), 1.4)
		M.VOR: aus = move_toward(aus, lang, dt * 17.0); ma = 0.75; if aus >= lang - 0.05: st = M.HAELT; _z = 0.0
		M.HAELT: ma = 0.05; if _z > 0.42: st = M.ZURUECK; _z = 0.0
		M.ZURUECK: aus = move_toward(aus, 0.1, dt * 5.5); if aus <= 0.15: st = M.LAUERT; _z = -0.4
		M.BENOMMEN: aus = move_toward(aus, -0.55, dt * 6.0); ma = 0.3; if _z > 6.0: st = M.LAUERT; _z = 0.0
	_ki.rotation.x = lerpf(_ki.rotation.x, ma, minf(1.0, dt * 18.0)); _k.rotation.z = (0.25 * sin(_t * 9.0) if st == M.BENOMMEN else 0.0); _lage()
	if kann and st in [M.VOR, M.HAELT, M.ZURUECK] and Vector2(q.x, q.y).length() < 0.78 and q.z > 0.1 and q.z < aus + 1.05: p.hurt(to_global(Vector3(0, 0, q.z - 0.6)), 9.0)
func hit(kind: String, _by: Node3D) -> void:
	if st in [M.LAUERT, M.BENOMMEN] and kind != "kugel": return
	stop.frei(); st = M.BENOMMEN; _z = 0.0; Sfx.at("gummi", mitte(), 0, 0.05, 0.7); Fx.burst("spark", mitte()); Game.cam.shake(0.15); Coin.spill(get_parent(), mitte(), 1, global_position.y - 1.0)
