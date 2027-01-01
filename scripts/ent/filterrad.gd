class_name Filterrad
extends Node3D
## Das grosse Rad vor dem Filterwerk. Mit genug Lichtern zieht der Sog Nilo flach davor: Mit {pound} stoesst er von hinten in die Schaufeln und bringt es in Schwung.
## Je schneller es laeuft, desto mehr Blaetter der Klappe gehen auf; wird es langsamer, fallen sie wieder zu. Erst bei vollem Schwung rasten alle acht ein
const R := 9.15
const VOLL := 0.86                      ## rad/s
const SCH := 1.35                       ## Radkranz vor der Scheibe
const TIEF := 3.1                       ## Mitte der Schaufeln davor
const ANGEL := 6.27
@export var gruppe := "rad"
var w := 0.0
var offen := false
var dran := false
var _rad: Node3D
var _sch: Array[Schaufel] = []
var _bl: Array[Node3D] = []
var _auf: Array[float] = []
var _n := 0
var _weg := 0.0
var _zu := 0.0
var _kk := 0.0
var _kv := Vector3.ZERO
var _kl := Vector3.ZERO
var _kc := Vector2.ZERO
var _ton := 0.0
class Schaufel extends AnimatableBody3D:
	var r: Filterrad
	var i := 0
	func mitte() -> Vector3: return global_position
	func hit(art: String, _by: Node3D) -> void: r.stoss(self, art)
func laeuft() -> bool: return dran
func _ready() -> void:
	add_to_group("laeuft"); var m := Ent.glb("torrahmen"); add_child(m); _rad = Node3D.new(); add_child(_rad); _rad.add_child(Ent.glb("torrad")); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for i in 8:
		var a := TAU * i / 8.0; var s := Schaufel.new(); s.r = self; s.i = i; s.sync_to_physics = false; s.collision_layer = 1 | 4; s.add_to_group("duenn"); s.add_to_group("hittable"); s.set_meta("dash_r", 1.9); s.position = Vector3(cos(a) * R, sin(a) * R, TIEF); s.rotation.z = a; _rad.add_child(s); Ent.box(s, Vector3(2.0, 0.16, 2.1), Vector3(0, -0.98, 0)); _sch.append(s)
		var p := Node3D.new(); add_child(p); p.position = Vector3(cos(a) * ANGEL, sin(a) * ANGEL, -0.1); p.rotation.z = a - PI / 2; var g := Node3D.new(); p.add_child(g); var b := Ent.glb("torblatt"); b.position.y = 0.55; g.add_child(b); _bl.append(g); _auf.append(0.0)
	if Game.flags.has("rad"): offen = true; w = 0.35; for i in 8: _auf[i] = 1.0; _bl[i].rotation.x = 1.57
func _stark() -> bool: return Game.light_count("aqua") >= Aqua.TOR
## Stoss in eine Schaufel. Nur von hinten bringt er Schwung, von vorn bremst er
func stoss(s: Schaufel, art: String) -> void:
	if offen or Game.state != Game.State.PLAY: return
	var p := Game.player; var l := to_local(s.global_position); var t := Vector3(l.y, -l.x, 0).normalized(); Fx.burst("blubber", s.global_position, 0.8)
	if not _stark(): if _zu <= 0.0: _zu = 3.5; Sfx.at("knarz", s.global_position, 0, 0.05, 0.8); Game.cam.shake(0.12); Game.level.merk_text("rad_zu", Aqua.TOR - Game.light_count("aqua")); return
	if art != "dash": if _zu <= 0.0: _zu = 3.0; Sfx.at("gummi", s.global_position, -6, 0.05); Game.level.merk_text("rad_stoss"); return
	if not dran: _fest(p)
	var v := (global_basis.inverse() * p.velocity).dot(t) - w * R; if v < 1.0: if v < -6.0: w = maxf(0.0, w - 0.10); Sfx.at("gummi", s.global_position, -3, 0.05, 0.8); Game.level.merk_text("rad_falsch"); return
	w = minf(w + v * 0.0125, VOLL * 1.08); Sfx.at("stomp", s.global_position, -4, 0.05, 0.75 + w * 0.5); Sfx.at("zahnrad", global_position, -4, 0.05, 0.7 + w * 0.6); Game.buzz(35, 0.6); Game.cam.shake(0.08)
## Der Sog haelt Nilo in der Ebene der Schaufeln
func _fest(p: Nilo) -> void:
	dran = true; _weg = 0.0; p.schwimm.wand = self; p.schwimm.wand_ab = TIEF; _kk = 0.0; var c := Game.cam.global_transform; _kv = c.origin; _kl = c.origin - c.basis.z * 12.0; var l := to_local(p.global_position); _kc = Vector2(l.x, l.y) * 0.3; Game.cam.fest = _kamera; Game.level.merk_text("rad_los")
func _los_(sagen: bool) -> void:
	dran = false; if Game.player.schwimm.wand == self: Game.player.schwimm.wand = null
	Game.player.schwimm.wand_ab = 1.45
	if Game.cam.fest == Callable(self, "_kamera"): Game.cam.fest = Callable(); Game.cam.snap(global_rotation.y); Game.cam.pitch = -0.22
	if sagen: Game.level.merk_text("rad_weg")
func _kamera() -> Array:
	var dt := get_process_delta_time(); var l := to_local(Game.player.global_position); _kk = minf(1.0, _kk + dt / 1.0); _kc = _kc.lerp(Vector2(l.x, l.y) * 0.22, 1.0 - exp(-dt * 2.5)); var e := smoothstep(0.0, 1.0, _kk)
	return [_kv.lerp(to_global(Vector3(_kc.x * 1.6, _kc.y * 1.6 + 2.2, 26.0)), e), _kl.lerp(to_global(Vector3(_kc.x, _kc.y + 1.1, 0)), e), 54.0]
func _physics_process(dt: float) -> void:
	_zu -= dt; var p := Game.player; if p == null or p.global_position.distance_to(global_position) > 130.0: return
	if not offen:
		w = maxf(0.0, w - (0.045 + 0.060 * w) * dt * (1.0 if dran else 4.0))
		if dran:
			var l := to_local(p.global_position); _weg = _weg + dt if Vector2(l.x, l.y).length() > 13.5 else 0.0
			if p._dead or p.st != Nilo.S.SWIM and p.st != Nilo.S.HURT or _weg > 0.5: _los_(not p._dead)
			elif w >= VOLL: _auf_(p)
	_rad.rotation.z -= w * dt; _ton += w * dt; if _ton > TAU / 16.0: _ton = 0.0; Sfx.at("tick", global_position, -14 if offen else -6, 0.05, 0.6)
	var n := 8 if offen else mini(7, int(w / VOLL * 8.0)); if n != _n: if not offen: Sfx.at("slam", global_position, -9 if n > _n else -6, 0.05, 1.3 if n > _n else 0.9); _n = n; if dran and not offen: Game.hud.zaehler(n, 8)
	for i in 8:
		var z := 1.0 if i < n else 0.0; if _auf[i] == z: continue
		_auf[i] = move_toward(_auf[i], z, dt * (3.4 if z > 0.0 else 2.2)); _bl[i].rotation.x = 1.57 * smoothstep(0.0, 1.0, _auf[i])
func _auf_(p: Nilo) -> void:
	offen = true; Game.flags["rad"] = true; Game.hud.zaehler(8, 8); Sfx.play("bereit"); Sfx.at("slam", global_position, 0, 0.0, 0.7); Game.cam.shake(0.4); Game.buzz(140, 1.0); Fx.burst("blubber", to_global(Vector3(0, 0, 1)), 4.0); Fx.burst("konfetti", p.global_position + Vector3.UP, 1.8)
	create_tween().tween_property(self, "w", 0.35, 3.0); await get_tree().create_timer(1.6, false).timeout; if not is_inside_tree(): return
	_los_(false); if not Game.geloest(gruppe): Game.level.fertig(gruppe)
	Game.save_game(); var s: StoryAqua = Game.level.story; await s.rad(self)
