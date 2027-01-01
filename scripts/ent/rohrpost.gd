class_name Rohrpost
extends Node3D
## Mit der Kapsel durch die Glasroehren. An jeder Weiche zeigt ein gelber Pfeil, wohin es geht: weiter oder in den Abzweig mit der roten Klappe. {throw} stellt die naechste Weiche um.
## Manche stehen schon richtig, manche springen von selbst hin und her. punkte: die richtige Strecke, abzweig: die falschen Stuecke, weichen: Meter ab Anfang
@export var gruppe := "rohrpost"
@export var punkte: PackedVector3Array = []
@export var abzweig: Array = []
@export var weichen: PackedFloat32Array = []
enum Z { WARTET, FAHRT, FALSCH, RAUS }
const V0 := 9.0
const V1 := 15.5
## Anfangsstellung (true: richtig) und Sekunden, in denen sie von selbst umspringt (0: bleibt)
const ART := [[false, 0.0], [true, 0.0], [false, 0.0], [false, 1.5], [true, 0.0], [false, 0.0], [true, 1.1], [false, 0.9]]
var z := Z.WARTET
var s := 0.0
var v := 0.0
var laenge := 0.0
var _st: Stroemung
var _neb: Array[Stroemung] = []
var _pf: Array[Node3D] = []
var _gut: Array[bool] = []
var _uhr: Array[float] = []
var _k: Node3D
var _li: SpotLight3D
var _t := 0.0
var _ab := 0                             ## Weiche, an der er falsch abbog
var _zu := 0.0
var _kp := Vector3.ZERO
var _kl := Vector3.ZERO
var _kk := 0.0
var _hoer := 0.0
func laeuft() -> bool: return z != Z.WARTET
func _linie(p: PackedVector3Array) -> Stroemung: var x := Stroemung.new(); x.punkte = p; x.sichtbar = false; x.zieht = false; add_child(x); return x
func _ready() -> void:
	add_to_group("laeuft"); _st = _linie(punkte); laenge = _st.laenge; _k = Ent.glb("kapsel"); add_child(_k)
	_li = SpotLight3D.new(); _li.light_color = Color(1.0, 0.86, 0.62); _li.light_energy = 5.0; _li.spot_range = 30.0; _li.spot_angle = 46.0; _li.spot_attenuation = 0.7; _li.rotation.y = PI; _li.position = Vector3(0, 1.9, 0.6); _k.add_child(_li); var o := OmniLight3D.new(); o.light_color = Color(1.0, 0.80, 0.52); o.light_energy = 1.6; o.omni_range = 9.0; o.position = Vector3(0, 0.6, -1.2); _k.add_child(o)
	for a: Array in abzweig: _neb.append(_linie(PackedVector3Array(a)))
	for i in weichen.size(): var n := Ent.glb("weichenpfeil"); n.scale = Vector3.ONE * 1.25; add_child(n); _pf.append(n); _gut.append(ART[i][0]); _uhr.append(0.0)
	_heim()
func rahmen(st: Stroemung, m: float) -> Transform3D:
	var d := (st.ort(m + 0.8) - st.ort(m - 0.8)).normalized(); var x := d.cross(Vector3.UP).normalized(); var o := st.ort(m); if m < 0.0: o += d * m
	return Transform3D(Basis(x, x.cross(d), -d), o)
func bahnhof() -> Vector3: return rahmen(_st, 0.0).origin - rahmen(_st, 0.0).basis.z * -3.2
func _setz() -> void:
	var f := rahmen(_st, s) if z != Z.FALSCH else rahmen(_neb[_ab], s - weichen[_ab]); _k.global_transform = Transform3D(Basis(-f.basis.x, f.basis.y, -f.basis.z), f.origin)
func _heim() -> void: z = Z.WARTET; s = -3.2; v = 0.0; _kk = 0.0; _setz(); for i in _gut.size(): _gut[i] = ART[i][0]; _uhr[i] = 0.0
## Richtung, in die der Pfeil zeigen muss: dorthin, wo man sieben Meter weiter landet
func _ziel(i: int) -> Basis:
	var o := _st.ort(weichen[i]); var d := ((_st.ort(weichen[i] + 7.0) if _gut[i] else _neb[i].ort(7.0)) - o).normalized(); var hin := (Game.cam.global_position - _pf[i].global_position) if Game.cam else Vector3.UP; var x := d.cross(hin).normalized(); return Basis(x, x.cross(d).normalized(), -d).orthonormalized() if x.length() > 0.5 else Basis()
func dran() -> int:
	for i in weichen.size(): if s < weichen[i] - 0.6: return i
	return -1
func _physics_process(dt: float) -> void:
	_t += dt; _zu -= dt; var p := Game.player; if p == null or p.global_position.distance_to(global_position) > 110.0: return
	for i in _pf.size():
		var f := rahmen(_st, weichen[i]); _pf[i].global_position = f.origin + f.basis.y * 3.15; var b := _pf[i].global_basis.orthonormalized().slerp(_ziel(i), 1.0 - exp(-dt * 16.0)); var g := 1.55 * (1.0 + (0.22 * absf(sin(_t * 5.0)) if z == Z.FAHRT and dran() == i else 0.0)); _pf[i].visible = z in [Z.WARTET, Z.RAUS] or s < weichen[i] + 2.0; _pf[i].global_basis = b.scaled_local(Vector3.ONE * g)
		if z != Z.FALSCH and ART[i][1] > 0.0 and not (z == Z.FAHRT and s > weichen[i] - 5.0):
			_uhr[i] += dt; if _uhr[i] > ART[i][1]: _uhr[i] = 0.0; _gut[i] = not _gut[i]; Sfx.at("tick", _pf[i].global_position, -10, 0.0, 1.5)
	if Game.state != Game.State.PLAY: return
	match z:
		Z.WARTET:
			if not p._dead and _zu <= 0.0 and p.st == Nilo.S.SWIM and p.schwimm.mitte().distance_to(_k.global_position) < 1.9: _los(p)
		Z.FAHRT: _fahren(dt, p)
		Z.FALSCH:
			s += v * dt; _setz(); _sitz(p); if s - weichen[_ab] > _neb[_ab].laenge - 0.4: _spuck(p)
func _los(p: Nilo) -> void:
	z = Z.FAHRT; s = -3.2; v = 0.0; _kk = 0.0; var c := Game.cam.global_transform; _kp = c.origin; _kl = c.origin - c.basis.z * 10.0; p.stop_all(); p.stage(p.global_position, p.yaw); p.play("sit", 0.1); Game.cam.fest = _kamera; Sfx.at("plopp", _k.global_position, 0, 0.0, 0.7); Sfx.play("flut", -4, 0.0, 1.5); Game.level.merk_text("post_los")
func _sitz(p: Nilo) -> void:
	var f := _k.global_transform; p.global_position = f * Vector3(0, -0.92, -0.05); p.yaw = atan2(f.basis.z.x, f.basis.z.z); p.visual.transform = Transform3D(f.basis, Vector3.ZERO)
func _fahren(dt: float, p: Nilo) -> void:
	if p._dead or p.st != Nilo.S.LOCK: _frei(p); _heim(); return
	v = move_toward(v, lerpf(V0, V1, clampf(s / laenge, 0.0, 1.0)), dt * 7.0); var s0 := s; s += v * dt; _setz(); _sitz(p); var i := dran()
	_hoer -= dt; if _hoer <= 0.0: _hoer = 3.4 / maxf(v, 2.0); Sfx.play("klapper", -20, 0.1, 0.7)
	if Game.frisch("throw") or Game.frisch("jump"):
		if i >= 0: _gut[i] = not _gut[i]; _uhr[i] = 0.0; Sfx.play("switch", -2, 0.0, 1.15 if _gut[i] else 0.95); Game.buzz(25, 0.5); Fx.burst("spark", _pf[i].global_position, 0.8)
	for j in weichen.size():
		if s0 < weichen[j] and s >= weichen[j]:
			if _gut[j]: Sfx.play("richtig", -6, 0.0, 0.9 + j * 0.05); Game.hud.zaehler(j + 1, weichen.size())
			else: z = Z.FALSCH; _ab = j; Sfx.play("falsch", -3)
	if s > laenge + 0.4: _da(p)
func _frei(p: Nilo) -> void:
	p.release(); p.visual.transform = Transform3D(Basis(Vector3.UP, p.yaw), Vector3.ZERO); if Game.cam.fest == Callable(self, "_kamera"): Game.cam.fest = Callable(); Game.cam.snap(p.yaw + PI)
func _spuck(p: Nilo) -> void:
	z = Z.RAUS; var f := _k.global_transform; _frei(p); p.velocity = f.basis.z * 14.0; p.inv = 1.0; Sfx.play("plopp", 2, 0.0, 0.6); Sfx.play("whoosh", -2); Fx.burst("blubber", p.global_position, 2.5); Game.cam.shake(0.25); Game.buzz(90, 0.9); Game.level.merk_text("post_falsch", _ab + 1, weichen.size()); _zurueck()
func _zurueck() -> void:
	var t := create_tween(); t.tween_property(_k, "scale", Vector3.ONE * 0.01, 0.25); await t.finished; await get_tree().create_timer(0.3, false).timeout; if not is_inside_tree(): return
	_k.scale = Vector3.ONE; _heim(); _zu = 1.0; Fx.burst("blubber", _k.global_position, 1.2); Sfx.at("plopp", _k.global_position, -4)
func _da(p: Nilo) -> void:
	z = Z.RAUS; var f := _k.global_transform; _frei(p); p.velocity = f.basis.z * 9.0; Sfx.play("plopp", 2, 0.0, 0.8); Sfx.play("bereit"); Fx.burst("konfetti", p.global_position + Vector3.UP, 1.8); Game.level.merk_text("post_da"); if not Game.geloest(gruppe): Game.level.fertig(gruppe)
	_zurueck()
## In der Roehre, ein Stueck hinter der Kapsel und ueber ihr: dort steht nie etwas im Weg, und durchs Glas sieht man die naechsten Pfeile kommen
func _auf(m: float) -> Vector3: return _neb[_ab].ort(m - weichen[_ab]) if z == Z.FALSCH and m > weichen[_ab] else rahmen(_st, m).origin
func _kamera() -> Array:
	var dt := get_process_delta_time(); var i := Engine.get_physics_interpolation_fraction(); var m := s - v * (1.0 - i) / Engine.physics_ticks_per_second; var wo := _auf(m - 6.2) + Vector3.UP * 1.05; var hin := _auf(m + 9.0) + Vector3.UP * 1.5
	_kk = minf(1.0, _kk + dt / 0.9); var e := smoothstep(0.0, 1.0, _kk); _kl = _kl.lerp(hin, 1.0 - exp(-dt * 7.0)); return [_kp.lerp(wo, e), _kl, lerpf(58.0, 76.0, e)]
