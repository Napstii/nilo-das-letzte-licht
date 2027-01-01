class_name Brummbert
extends Node3D
## Brummbert, der Brummkreisel. Schlaeft auf seinem Teppich, bis ihm jemand auf den Knopf springt. Er saust auf Nilo los; kracht er in einen Klotzturm, wird ihm schwindlig,
## und dann sitzt der Knopf so tief, dass man draufspringen kann. Dreimal, und er gibt Ruhe. Jede Runde ist anders.
const RING := 9.6
const GR := 0.80
const TUERME := 5
enum Z { SCHLAF, AUF, LAUERN, SAUSEN, WIRR, AUTSCH, ZU_ENDE }
class Turm:
	var o := Vector3.ZERO; var k: Array[Node3D] = []; var koerper: StaticBody3D; var steht := true; var baut := false; var t := 0.0
var z := Z.SCHLAF
var leben := 3
var _m: Node3D
var _dreh: Array[Node3D] = []
var _pos := Vector3.ZERO
var _v := Vector3.ZERO
var _t := 0.0
var _spin := 0.0
var _w := 0.0
var _kipp := 0.0
var _kr := 0.0
var _gier := 0.0
var _mal := 0
var _angeschlagen := 0               ## so oft ist er in dieser Runde schon gegen einen Turm gekracht
var _tuerme: Array[Turm] = []
var _kinder: Array = []                 ## [Netz, Ort, Tempo, Zeit]
var _wellen: Array = []                 ## [Ort, Radius]
var _boese: Node3D
var _wirr: Node3D
var _pfeil: MeshInstance3D
var _kopf: Node3D
var _steht := Vector3.ZERO
var _koerper: AnimatableBody3D
func _ready() -> void:
	add_child(Ent.glb("spielteppich")); _m = Node3D.new(); add_child(_m); var g := Ent.glb("brummbert"); g.scale = Vector3.ONE * GR; _m.add_child(g); _boese = g.find_child("augen_boese", true, false); _wirr = g.find_child("augen_wirr", true, false); _kopf = g.find_child("kopf", true, false); _dreh = [g]
	_koerper = AnimatableBody3D.new(); _koerper.sync_to_physics = false; _koerper.collision_layer = 1; _koerper.add_to_group("glatt"); _koerper.add_to_group("duenn"); _m.add_child(_koerper); Ent.cyl(_koerper, 1.22, 1.9, 1.25)
	for i in TUERME:
		var t := Turm.new(); var a := TAU * (i + 0.5) / TUERME; t.o = Vector3(sin(a) * 7.2, 0.09, cos(a) * 7.2); t.koerper = StaticBody3D.new(); t.koerper.collision_layer = 1; t.koerper.add_to_group("duenn"); t.koerper.position = t.o; add_child(t.koerper); Ent.box(t.koerper, Vector3(1.3, 3.6, 1.3), Vector3(0, 1.8, 0))
		for j in 3: var k := Ent.glb("klotz_" + ["rot", "blau", "gelb", "gruen"][(i + j) % 4]); k.scale = Vector3.ONE * 0.76; add_child(k); Ent.frei(k); t.k.append(k)
		_tuerme.append(t); _stell(t)
	_pfeil = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.5, 1.0); q.orientation = PlaneMesh.FACE_Y; _pfeil.mesh = q; var sm := StandardMaterial3D.new(); sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; sm.albedo_color = Color(1.0, 0.35, 0.2, 0.34); _pfeil.material_override = sm; _pfeil.visible = false; add_child(_pfeil)
	if Game.erledigt("traum", "kind5"): z = Z.ZU_ENDE
	_schlafen()
func _schlafen() -> void: _pos = Vector3.ZERO; _v = Vector3.ZERO; _w = 0.0; _kipp = 0.98; _gier = 0.5; _wirr.visible = false; _boese.visible = true; _boese.scale = Vector3(1, 0.22, 1); _boese.position.y = 1.38; _lage()
func _stell(t: Turm) -> void:
	t.steht = true; t.koerper.process_mode = Node.PROCESS_MODE_INHERIT; (t.koerper.get_child(0) as CollisionShape3D).disabled = false
	for j in 3: t.k[j].position = t.o + Vector3(0, j * 1.216, 0); t.k[j].rotation = Vector3(0, hash(t.o.x + j) % 7 * 0.05 - 0.15, 0)
func _lage() -> void:
	_kr += get_physics_process_delta_time() * _w; var wank := _kipp; var ach := Vector3(cos(_gier), 0, -sin(_gier)); var h := 0.09 + sin(minf(wank, 1.0)) * 0.72 * GR
	_m.transform = Transform3D(Basis(ach, wank) * Basis(Vector3.UP, _kr if _w > 0.5 else _gier), _pos + Vector3.UP * h)
func _schritt(s: Z) -> void:
	z = s; _t = 0.0
	if s == Z.LAUERN and _tuerme.filter(func(t: Turm) -> bool: return t.steht).size() < (2 if leben < 3 and _angeschlagen == 0 else 1): for t in _tuerme: if not t.steht: _aufbau(t)      # danebengesprungen und kein Turm mehr uebrig
func kopf() -> Vector3: return _kopf.to_global(Vector3(0, 3.5, 0))
func laeuft() -> bool: return z in [Z.AUF, Z.LAUERN, Z.SAUSEN, Z.WIRR, Z.AUTSCH]
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or global_position.distance_to(p.global_position) > 80.0: return
	_t += dt; var l := to_local(p.global_position)
	if laeuft() and (p._dead or l.length() > RING + 7.0): _ende(false); return
	for t in _tuerme: if not t.steht: t.t += dt
	match z:
		Z.SCHLAF, Z.ZU_ENDE:
			_kipp = 0.98 + sin(Time.get_ticks_msec() * 0.0016) * 0.03; _lage(); if int(_t / 1.6) != int((_t - dt) / 1.6) and l.length() < 24.0: Zz.los(to_global(_pos + Vector3(0, 2.0, 0)))
			if z == Z.SCHLAF and _huepft(p): p.bounce(3.2); _schritt(Z.AUF); Sfx.at("alert", kopf(), 0, 0.0, 0.6); _boese.scale = Vector3.ONE; _boese.position.y = 0.0; Game.level.merk_text("brumm_los"); leben = 3; _mal = 0; _angeschlagen = 0; Game.hud.zaehler(0, 3); Game.cam.boss_focus = self; set_meta("mitte", to_global(Vector3(0, 1.5, 0)))
		Z.AUF: _w = lerpf(0.0, 26.0, smoothstep(0.4, 1.8, _t)); _kipp = lerpf(0.98, 0.06, smoothstep(0.2, 1.3, _t)); _lage(); if _t > 2.0: _schritt(Z.LAUERN)
		Z.LAUERN:
			# Kreist langsam, dann zielt er: der rote Streifen zeigt die Bahn
			_w = 24.0 + (3 - leben) * 5.0; _kipp = lerpf(_kipp, 0.07 + sin(_t * 9.0) * (0.03 if _angeschlagen == 0 else 0.13), 1.0 - exp(-dt * 7.0)); var warte := 1.5 - (3 - leben) * 0.25 - (0.55 if _mal > 0 else 0.0); var zu := (l - _pos) * Vector3(1, 0, 1); _v = _v.move_toward(Vector3(-zu.normalized().z, 0, zu.normalized().x) * 2.2, dt * 14.0); _pos += _v * dt; _innen()
			if _t > warte - 0.75:
				if not _pfeil.visible: _steht = zu.normalized(); _pfeil.visible = true; Sfx.at("ratchet", to_global(_pos), -2, 0.0, 0.8)
				if _t < warte - 0.30: _steht = _steht.slerp(zu.normalized(), 1.0 - exp(-dt * 6.0)) if zu.length() > 0.5 and _steht.length() > 0.5 else _steht
				var la := RING * 1.5; _pfeil.scale = Vector3(1, 1, la); _pfeil.position = _pos + _steht * la * 0.5 + Vector3.UP * 0.12; _pfeil.rotation.y = atan2(_steht.x, _steht.z); _v = Vector3.ZERO
			if _t > warte: _pfeil.visible = false; _v = _steht * (13.5 + (3 - leben) * 1.8); _mal += 1; _schritt(Z.SAUSEN); Sfx.at("whoosh", to_global(_pos), 0, 0.05, 0.7)
			_lage(); _beruehrt(p, l)
		Z.SAUSEN:
			_pos += _v * dt; _gier = atan2(_v.x, _v.z); _kipp = 0.22; _lage(); _beruehrt(p, l)
			for t in _tuerme:
				if t.steht and Vector2(t.o.x - _pos.x, t.o.z - _pos.z).length() < 1.75: _kracht(t); return
			if Vector2(_pos.x, _pos.z).length() > RING:
				_innen(); Sfx.at("klopf", to_global(_pos), 0, 0.05, 0.6); Game.cam.shake(0.12); _v = Vector3.ZERO; if leben == 1: _wellen.append([_pos * Vector3(1, 0, 1), 0.8]); Fx.ring(to_global(_pos + Vector3.UP * 0.2), 9.0, 0.75, Color(1, 0.6, 0.3, 0.8))
				if leben <= 2 and _mal % 2 == 1: _mal += 1; _schritt(Z.LAUERN); _t = 0.55                # ab Runde zwei gleich noch einmal
				else: _mal = 0; _schritt(Z.LAUERN)
		Z.WIRR:
			_w = maxf(0.0, _w - dt * 30.0); _kipp = 0.72 + sin(_t * 3.4) * 0.10; _gier += dt * 1.7; _lage(); if _w < 0.6: _wirr.visible = true; _boese.visible = false
			if int(_t * 2.0) != int((_t - dt) * 2.0): Fx.burst("spark", kopf() + Vector3.UP * 0.3, 0.5)
			if _t > 0.25 and _huepft(p): _getroffen(p)
			elif _t > 4.6 - (3 - leben) * 0.5: _wirr.visible = false; _boese.visible = true; _mal = 0; _schritt(Z.LAUERN); Sfx.at("alert", to_global(_pos), -3, 0.0, 0.7)
		Z.AUTSCH:
			_kipp = lerpf(_kipp, 0.0, 1.0 - exp(-dt * 8.0)); _w = minf(30.0, _w + dt * 24.0); _lage(); if _t > 1.3: _mal = 0; _schritt(Z.LAUERN)
	_kleine(dt, p, l); _ringe(dt, p, l)
func _innen() -> void:
	var d := Vector2(_pos.x, _pos.z); if d.length() > RING: d = d.normalized() * RING; _pos = Vector3(d.x, 0, d.y)
	if z != Z.LAUERN: return
	for t in _tuerme: if t.steht: var q := _pos - t.o; q.y = 0; if q.length() < 2.2: _pos = Vector3(t.o.x, 0, t.o.z) + q.normalized() * 2.2
func _huepft(p: Nilo) -> bool: var k := p.global_position - kopf(); return p.velocity.y < 0.5 and not p.is_on_floor() and Vector2(k.x, k.z).length() < 1.15 and k.y > -0.9 and k.y < 0.9
func _beruehrt(p: Nilo, l: Vector3) -> void:
	var d := l - _pos; if Vector2(d.x, d.z).length() < 1.55 and d.y < 2.5 and d.y > -0.5: p.hurt(to_global(_pos), 10.0)
func _kracht(t: Turm) -> void:
	t.steht = false; t.t = 0.0; (t.koerper.get_child(0) as CollisionShape3D).set_deferred("disabled", true); Sfx.at("crate", to_global(t.o), 0, 0.05, 0.7); Sfx.at("klapper", to_global(t.o), 0); Game.cam.shake(0.3); Game.buzz(70, 0.8); Fx.burst("dust", to_global(t.o + Vector3.UP), 1.5)
	for j in 3:
		var k := t.k[j]; var r := (_v.normalized() + Vector3(randf_range(-0.7, 0.7), 0, randf_range(-0.7, 0.7))).normalized(); var ziel := t.o + r * randf_range(1.6, 3.4) + Vector3.UP * 0.02; var ho := k.position.y + 1.6; var von := k.position; var dr := Vector3(roundf(randf_range(-1, 1)) * PI / 2, randf() * TAU, 0)
		if absf(dr.x) > 0.1: ziel.y += 0.61; ziel -= r * 0.0
		var tw := create_tween().set_parallel(); tw.tween_method(func(s: float) -> void: var q := von.lerp(ziel, s); q.y = lerpf(von.y, ziel.y, s) + 4.0 * (ho - von.y) * s * (1.0 - s); k.position = q, 0.0, 1.0, 0.7 + j * 0.08); tw.tween_property(k, "rotation", dr, 0.7 + j * 0.08)
	_v = Vector3.ZERO; _mal = 0; _angeschlagen += 1
	if leben < 3 and _angeschlagen < 2: _schritt(Z.LAUERN); _t = -0.7; _kipp = 0.4; Fx.burst("spark", kopf(), 0.9); Game.level.merk_text("brumm_wackelt"); return        # ab Runde zwei braucht es zwei Tuerme
	_angeschlagen = 0; _schritt(Z.WIRR)
func _getroffen(p: Nilo) -> void:
	leben -= 1; p.bounce(3.4); Sfx.at("stomp", kopf(), 2, 0.0, 0.8); Sfx.at("roar", kopf(), -4, 0.05, 1.6); Fx.burst("konfetti", kopf(), 0.8); Fx.hitstop(0.08); Game.hud.zaehler(3 - leben, 3); _wirr.visible = false; _boese.visible = true
	if leben <= 0: _ende(true); return
	_schritt(Z.AUTSCH); Game.level.merk_text("brumm_treffer", leben)
	for t in _tuerme: if not t.steht: _aufbau(t)
	if leben == 2: for i in 3: _kind(i)
	if leben == 1: for i in 2: _kind(i)
func _aufbau(t: Turm) -> void:
	if t.baut: return
	t.baut = true
	for j in 3: var tw := create_tween(); tw.tween_property(t.k[j], "scale", Vector3.ONE * 0.05, 0.2); tw.tween_callback(func() -> void: if j == 0: _stell(t); t.baut = false; Sfx.at("plopp", to_global(t.o), -5); _platz_da(t)
		); tw.tween_property(t.k[j], "scale", Vector3.ONE * 0.76, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
## Steht Nilo genau dort, wo der Turm wieder waechst, huepft er zur Seite
func _platz_da(t: Turm) -> void:
	var p := Game.player; var d := to_local(p.global_position) - t.o; if absf(d.x) > 1.05 or absf(d.z) > 1.05 or d.y > 3.6: return
	var r := (-t.o * Vector3(1, 0, 1)).normalized() * 1.5; p.global_position = to_global(t.o + Vector3(r.x, maxf(d.y, 0.1), r.z)); p.bounce(1.2)
func _kind(i: int) -> void: var n := Ent.glb("brummkind"); add_child(n); n.position = _pos + Vector3.UP * 0.1; _kinder.append([n, n.position, Vector3(sin(i * 2.1 + _kr), 0, cos(i * 2.1 + _kr)) * 4.0, 0.0])
func _kleine(dt: float, p: Nilo, l: Vector3) -> void:
	for q: Array in _kinder.duplicate():
		var n: Node3D = q[0]; q[3] += dt; var zu: Vector3 = (l - q[1]) * Vector3(1, 0, 1); q[2] = (q[2] as Vector3).move_toward(zu.normalized() * 4.6, dt * 6.0); q[1] += q[2] * dt; var r := Vector2(q[1].x, q[1].z); if r.length() > RING + 0.4: r = r.normalized() * (RING + 0.4); q[1] = Vector3(r.x, q[1].y, r.y); q[2] = -q[2] * 0.5
		n.position = q[1]; n.rotation = Vector3(sin(q[3] * 5.0) * 0.14, n.rotation.y + dt * 17.0, cos(q[3] * 5.0) * 0.14); var d := l - (q[1] as Vector3)
		if Vector2(d.x, d.z).length() < 0.85 and q[3] > 0.6:
			if d.y > 0.55 and p.velocity.y < 0.5: p.bounce(2.4); Sfx.at("stomp", n.global_position); Fx.burst("spark", n.global_position, 0.8); _kinder.erase(q); n.queue_free()
			elif d.y < 0.9 and p.st == Nilo.S.DASH: Sfx.at("klopf", n.global_position); Fx.burst("spark", n.global_position, 0.8); _kinder.erase(q); n.queue_free()
			elif d.y < 0.9: p.hurt(n.global_position, 6.0); q[2] = -zu.normalized() * 5.0
func _ringe(dt: float, p: Nilo, l: Vector3) -> void:
	for w: Array in _wellen.duplicate():
		w[1] += dt * 11.0; var d := l - (w[0] as Vector3); if absf(Vector2(d.x, d.z).length() - w[1]) < 0.55 and d.y < 0.55: p.hurt(to_global(w[0]), 6.0)
		if w[1] > 11.0: _wellen.erase(w)
func _ende(sieg: bool) -> void:
	for q: Array in _kinder: Fx.burst("spark", (q[0] as Node3D).global_position, 0.8); (q[0] as Node).queue_free()
	_kinder.clear(); _wellen.clear(); _pfeil.visible = false; if Game.cam.boss_focus == self: Game.cam.boss_focus = null
	for t in _tuerme: if not t.steht: _aufbau(t)
	z = Z.ZU_ENDE if sieg else Z.SCHLAF; _t = 0.0; leben = 3; var wo := _pos; _schlafen()
	if sieg: Sfx.play("bereit"); Fx.burst("konfetti", to_global(wo + Vector3.UP * 2.0), 1.6); Game.level.fertig("brumm"); Game.level.merk_text("brumm_sieg")
	else: Game.level.merk_text("brumm_weg")
