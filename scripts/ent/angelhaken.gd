class_name Angelhaken
extends Node3D
## Angelhaken zum Dranhaengen: Wer ihn zu fassen bekommt, wird hochgezogen. Oben zappelt die Schnur kurz, dann laesst sie wieder nach.
## Ursprung: der Bogen des Hakens. leine: Spitze der Angel, in der Welt. Ist das Licht 'id' geholt, zieht er 'ganz' Meter weit.
@export var hoch := 6.5
@export var ganz := 0.0
@export var id := ""
@export var leine := Vector3.ZERO
@export var pendel := 0.0                 ## so weit schwingt er quer, Meter
@export var tempo := 4.2
const GRIFF := 1.29                       ## der Ring seiner Laterne ueber den Fuessen: Daran haengt er
const OBEN := 2.4                         ## so lange haelt die Schnur oben
enum H { FREI, ZIEHT, OBEN_, NACH, ZURUECK }
var st := H.FREI
var _m: Node3D
var _s: Leine
var _y := 0.0
var _t := 0.0
var _zu := 0.0
var _p: Nilo
var _v := 0.0
func _ready() -> void:
	_m = Ent.glb("angelhaken"); _m.position.y = -0.05; add_child(_m); _s = Leine.neu(); add_child(_s); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_to_group("haken"); _stell()
func ziel() -> float: return ganz if ganz > 0.0 and id != "" and Game.erledigt("aqua", id) else hoch
func bogen() -> Vector3: return _m.global_position
func _stell() -> void:
	var w := _t * 1.25; _m.position = Vector3(sin(_t * 0.7) * 0.05, _y - 0.05, sin(w) * pendel) if st != H.OBEN_ else Vector3(sin(_t * 9.0) * 0.04, _y - 0.05 + sin(_t * 13.0) * 0.03, sin(w) * pendel); _m.rotation = Vector3(-cos(w) * pendel * 0.10, sin(_t * 0.4) * 0.5, 0)
	if leine != Vector3.ZERO: _s.zieh(leine, _m.global_transform * Vector3(-0.5, 2.08, 0))
func _physics_process(dt: float) -> void:
	_t += dt; _zu -= dt; var p := Game.player; if p == null: return
	if _p and (not is_instance_valid(_p) or _p._dead or _p.st != Nilo.S.LOCK or Game.state == Game.State.TITLE): _p = null
	match st:
		H.FREI:
			var d := p.global_position + Vector3.UP * (GRIFF - 0.15) - bogen(); if _zu <= 0.0 and not p._dead and p.st in [Nilo.S.NORMAL, Nilo.S.WALL] and not p.is_on_floor() and Vector2(d.x, d.z).length() < 1.0 and d.y > -0.75 and d.y < 0.9 and Game.state == Game.State.PLAY: _greif(p)
		H.ZIEHT:
			_v = move_toward(_v, tempo, dt * 9.0); _y = minf(_y + _v * dt, ziel()); if fmod(_t, 0.16) < dt: Sfx.at("ratchet", global_position + Vector3.UP * _y, -12, 0.06, 1.3)
			if _y >= ziel(): st = H.OBEN_; _zu = OBEN + (2.0 if ziel() == ganz else 0.0); Sfx.at("seil", bogen(), -6, 0.05)
			if _p == null: st = H.ZURUECK
		H.OBEN_:
			if _p == null: st = H.ZURUECK
			elif _zu <= 0.0: _lass(Vector3.ZERO); st = H.ZURUECK; Sfx.at("seil", bogen(), -2, 0.05, 1.3)
		H.ZURUECK: _y = move_toward(_y, 0.0, dt * 9.0); if _y <= 0.0: st = H.FREI; _zu = 0.25
	_stell(); if _p: _halte(dt)
func _greif(p: Nilo) -> void:
	_p = p; st = H.ZIEHT; _v = 0.0; p.stop_all(); p.st = Nilo.S.LOCK; p.play("haeng", 0.12); p._anim_hold = 0.0; Sfx.play("klammer", -4, 0.05); Sfx.play("seil", -5); Game.buzz(30, 0.6); p.funke.bounce_ready = true
	if not Game.hat_tipp("aqua", "haken"): Game.merk_tipp("aqua", "haken"); Game.level.merk_text("haken")
func _halte(dt: float) -> void:
	var p := _p; var o := bogen() - Vector3.UP * GRIFF; p.global_position = p.global_position.lerp(o, 1.0 - exp(-dt * 26.0)); p.velocity = Vector3.ZERO; if p._anim != "haeng": p.play("haeng", 0.15)
	var i := Game.move_input(); if i.length() > 0.2: var d := Basis(Vector3.UP, Game.cam.yaw) * Vector3(i.x, 0, i.y); p.yaw = lerp_angle(p.yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 7.0))
	var b := Basis(Vector3.UP, p.yaw) * Basis(Vector3.RIGHT, sin(_t * 2.3) * 0.13 - _v * 0.012) * Basis(Vector3.BACK, sin(_t * 1.7) * 0.10); var c := Vector3(0, GRIFF, 0); p.visual.transform = Transform3D(b, c - b * c)
	if Game.state != Game.State.PLAY: return
	if Game.frisch("jump"):
		var d := Basis(Vector3.UP, Game.cam.yaw) * Vector3(i.x, 0, i.y); _lass(d.limit_length(1.0)); return
	if Game.frisch("pound"): _lass(Vector3.ZERO, false)
func _lass(d: Vector3, hopp := true) -> void:
	var p := _p; _p = null; _zu = 0.5; st = H.ZURUECK; p.visual.transform = Transform3D(Basis(Vector3.UP, p.yaw), Vector3.ZERO); p.release(); if not hopp: return
	p._jump(Nilo.H1, "jump", "jump"); p._cuttable = false; p._hover = Nilo.HOVER; p._walls = 0; p.velocity = Vector3(d.x, 0, d.z) * Nilo.RUN + Vector3.UP * Nilo.v0(Nilo.H1)
