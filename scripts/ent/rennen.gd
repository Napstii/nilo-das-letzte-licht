class_name Rennen
extends Node3D
## Wettschwimmen gegen Turbo: Unter dem Bogen stehen bleiben, dann zaehlt er an. Beide muessen der Reihe nach durch alle Ringe.
## Zweite Runde: Turbo zieht sich ganz auf und nimmt auch die Stroemungen. stroeme: [Anfangsring, Endring]
@export var ringe: Array[Vector3] = []          ## Welt
@export var stroeme: Array[Vector2i] = []
@export var start := Vector3.ZERO               ## Mitte unter dem Bogen, Welt
@export var blick := PI
enum Z { WARTET, ZAEHLT, LAEUFT, ZIEL }
const R := 2.5
const TEMPO := [10.0, 13.0]
var st := Z.WARTET
var runde := 0
var dran := 0
var ts := 0.0                                   ## so weit ist Turbo
var zeit := 0.0
var _c := Curve3D.new()
var _am: Array[float] = []                      ## Strecke bis zu jedem Ring
var _r: Array[Node3D] = []
var _netz: Array = []
var _tu: Node3D
var _ta: AnimationPlayer
var _t := 0.0
var _still := 0.0
var _alt := Vector3.ZERO
var _str: Array[Stroemung] = []
var _pfeil := 0.0
var _gerade := false
func laeuft() -> bool: return st == Z.ZAEHLT or st == Z.LAEUFT
func _ready() -> void:
	add_to_group("laeuft"); _c.bake_interval = 0.5; var q: Array[Vector3] = [start]; q.append_array(ringe); q.append(start + Vector3.UP * 0.4)
	for i in q.size(): var v := (q[mini(i + 1, q.size() - 1)] - q[maxi(i - 1, 0)]) / 6.0; _c.add_point(q[i], -v, v)
	for i in ringe.size():
		var n := Ent.glb("rennring"); add_child(n); var d := (q[i + 2] - q[i]).normalized(); n.global_transform = Transform3D(Basis.looking_at(-d, Vector3.UP), ringe[i]); _r.append(n); _netz.append(n.find_child("neon_pfeile", true, false)); _am.append(_c.get_closest_offset(ringe[i]))
	_tu = Ent.glb("volk28"); add_child(_tu); _ta = _tu.find_child("AnimationPlayer", true, false); _heim()
	for s in stroeme:
		var x := Stroemung.new(); var pk: PackedVector3Array = []; var a := _am[s.x] + 2.0; var b := _am[s.y] - 1.0; var n := maxi(3, int((b - a) / 7.0)); for i in n + 1: pk.append(_c.sample_baked(lerpf(a, b, i / float(n))))
		x.punkte = pk; x.kraft = 6.5; x.radius = 3.0; x.sammelt = 0.7; x.an = false; x.k = 0.0; add_child(x); _str.append(x)
	_zeig()
func laenge() -> float: return _c.get_baked_length()
func geschafft(i: int) -> bool: return Game.erledigt("aqua", ["kies3", "kies4"][i])
func _heim() -> void: _tu.global_position = start + Basis(Vector3.UP, blick) * Vector3(3.0, -1.5, 0.5); _tu.rotation = Vector3(0, blick + 0.5, 0); _ta.play("idle"); ts = 0.0
func _zeig() -> void:
	for i in _r.size(): _r[i].visible = st in [Z.ZAEHLT, Z.LAEUFT] and i >= dran and i < dran + 4; (_netz[i] as MeshInstance3D).set_instance_shader_parameter("an", 1.25 if i == dran else 0.25)
	for s in _str: s.setze(runde == 1 and st in [Z.ZAEHLT, Z.LAEUFT])
func bei_start() -> bool: var p := Game.player; return p != null and p.schwimm.mitte().distance_to(start) < 3.6
func _physics_process(dt: float) -> void:
	_t += dt; var p := Game.player; if p == null: return
	match st:
		Z.WARTET:
			if not bei_start(): _gerade = false
			var ok := bei_start() and not _gerade and p.velocity.length() < 2.0 and Game.state == Game.State.PLAY and not p._dead and p.st in [Nilo.S.SWIM, Nilo.S.NORMAL]; _still = _still + dt if ok else 0.0
			if _still > 0.9: _los(p)
		Z.ZAEHLT: _zaehlt(p, dt)
		Z.LAEUFT: _rennt(p, dt)
func _los(p: Nilo) -> void:
	st = Z.ZAEHLT; _still = 0.0; runde = 1 if geschafft(0) else 0; dran = 0; zeit = 0.0; ts = 0.0; p.stop_all(); p.st = Nilo.S.LOCK; p.velocity = Vector3.ZERO; _alt = p.global_position; _t = 0.0; _zeig(); _ta.play("aufziehen"); Sfx.at("aufziehen", _tu.global_position, -3, 0.0)
func _zaehlt(p: Nilo, dt: float) -> void:
	var o := start + Basis(Vector3.UP, blick) * Vector3(-1.6, -Schwimmen.MITTE, 0); p.global_position = p.global_position.lerp(o, 1.0 - exp(-dt * 7.0)); p.yaw = lerp_angle(p.yaw, blick, 1.0 - exp(-dt * 9.0)); p.visual.rotation = Vector3(0, p.yaw, 0); p.play("schwimm_ruhe", 0.2); if _t < 0.1: Game.cam.snap(blick + PI)
	var n := int(_t / 0.75); var v := int((_t - dt) / 0.75); if n != v or _t <= dt: if n < 3: Sfx.play("tick", 0, 0.0, 0.9); Game.hud.rennen(str(3 - n), "")
	if p._dead or Game.state == Game.State.TITLE: abbruch(""); return
	if _t < 2.25: return
	st = Z.LAEUFT; _ta.play("schwimm", 0.1, 1.5); Sfx.play("pfeif", -2); Game.hud.rennen("Los!", ""); if p.st == Nilo.S.LOCK: p.release()
	_zeig()
func _ring_durch(p: Nilo) -> bool:
	var i := _r[dran].global_transform.affine_inverse(); var a := i * _alt; var b := i * p.schwimm.mitte(); if signf(a.z) == signf(b.z) or a.distance_to(b) > 4.0: return Vector2(b.x, b.y).length() < R * 0.8 and absf(b.z) < 0.3
	var k := a.z / (a.z - b.z); var q := a.lerp(b, k); return Vector2(q.x, q.y).length() < R
func _rennt(p: Nilo, dt: float) -> void:
	zeit += dt; var rest: float = (_am[dran] if dran < ringe.size() else laenge()) - 0.0; var hier := _c.get_closest_offset(p.schwimm.mitte()) if dran > 0 else 0.0
	if dran > 0: hier = clampf(hier, _am[dran - 1] - 2.0, rest)
	# Turbo schwimmt sein Tempo, laesst sich aber nicht beliebig abhaengen und wartet auch nicht ewig
	var v: float = TEMPO[runde]; var vor := ts - hier; if vor > 22.0: v *= 0.86
	elif vor < -16.0: v *= 1.06
	v *= smoothstep(0.0, 0.8, zeit + 0.25); ts = minf(ts + v * dt, laenge()); var o := _c.sample_baked(ts); var f := (_c.sample_baked(minf(ts + 1.2, laenge() + 0.01)) - _c.sample_baked(maxf(ts - 0.4, 0.0))).normalized(); var s := Basis.looking_at(-f, Vector3.UP); _tu.global_transform = Transform3D(_tu.global_basis.orthonormalized().slerp(s, minf(1.0, dt * 6.0)), o + s * Vector3(0.9, -0.6 + 0.1 * sin(_t * 3.0), 0)); if fmod(_t, 0.25) < dt: Fx.burst("blubber", _tu.global_position, 0.6)
	if dran < ringe.size():
		_r[dran].scale = Vector3.ONE * (1.0 + 0.04 * sin(_t * 7.0))
		if _ring_durch(p):
			Sfx.play("whoosh", -5); Sfx.play("coin", -2, 0.0, 0.7 + dran * 0.04); Game.buzz(20, 0.4); Fx.ring(_r[dran].global_position, 2.8, 0.4, Color(0.5, 0.95, 1.0)); dran += 1; _pfeil = 0.0; _zeig()
		elif hier >= rest - 0.5 and p.schwimm.mitte().distance_to(ringe[dran]) < 14.0: _pfeil += dt; if _pfeil > 1.0: _pfeil = -3.0; Game.level.merk_text("ring_fehlt")
	elif p.schwimm.mitte().distance_to(start) < 4.6: _sieg(p); return
	_alt = p.schwimm.mitte(); var m := roundi(absf(ts - hier)); Game.hud.rennen(Traum.zeit_text(zeit), ("Ring %d von %d, " % [dran + 1, ringe.size()] if dran < ringe.size() else "Ins Ziel, ") + ("Turbo ist %d Meter %s" % [maxi(2, m), "vor dir" if ts > hier else "hinter dir"] if m > 1 else "ihr seid gleichauf"))
	if ts >= laenge() - 0.1: _verloren(); return
	if p._dead or p.schwimm.mitte().distance_to(ringe[mini(dran, ringe.size() - 1)]) > 85.0: abbruch("turbo_weg")
func _sieg(p: Nilo) -> void:
	st = Z.ZIEL; Sfx.play("bereit"); Fx.burst("konfetti", p.global_position + Vector3.UP, 1.8); Game.hud.rennen(Traum.zeit_text(zeit), "Gewonnen!"); var i := runde; _gerade = true; var neu := not geschafft(i); _zeig(); Game.level.fertig(["turbo", "turbo_schnell"][i])
	while is_inside_tree() and ts < laenge() - 0.2: await get_tree().physics_frame; ts = minf(ts + 11.0 * get_physics_process_delta_time(), laenge()); _tu.global_position = _c.sample_baked(ts) + Vector3(0, -0.6, 0)
	if not is_inside_tree(): return
	_heim(); _ta.play("sorge"); Game.level.merk_text("turbo_sieg", i, int(neu)); await get_tree().create_timer(3.0, false).timeout; _aus()
func _verloren() -> void:
	st = Z.ZIEL; _gerade = true; Sfx.play("daneben", -3); Game.hud.rennen(Traum.zeit_text(zeit), "Turbo war schneller"); _heim(); _ta.play("jubel"); _zeig(); Game.level.merk_text("turbo_verloren", runde, ringe.size() - dran); await get_tree().create_timer(3.0, false).timeout; _aus()
func _aus() -> void:
	if not is_inside_tree(): return
	Game.hud.rennen("", ""); dran = 0; st = Z.WARTET; _heim(); _zeig()
func abbruch(t: String) -> void:
	var p := Game.player; if p.st == Nilo.S.LOCK and not p._dead: p.release()
	st = Z.WARTET; _gerade = true; dran = 0; Game.hud.rennen("", ""); _heim(); _zeig(); if t != "": Game.level.merk_text(t)
