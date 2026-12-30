class_name Plattenwerfer
extends Arena
## Schraege Traeger, vier Stockwerke. Kopirr wirft oben kaputte Festplatten, die alles herunterrollen, manchmal auch eine Leiter.
const HOEHE := 5.4
const STEIG := 0.06
const LETZTER := 4
const R := 0.68
var _pl: Array[Dictionary] = []
var _kop: Node3D
var _ka: AnimationPlayer
var _wurf := 0.0
var _n := 0
var _oben := 0
var _kl := -1                          ## Stockwerk, von dem aus er gerade klettert
var _kinder: Array[Dictionary] = []
static func seite(i: int) -> float: return 1.0 if i % 2 == 0 else -1.0          ## Hier ist das Stockwerk hoch, und hier steht die Leiter
static func hoch(i: int, x: float) -> float: return 0.0 if i == 0 else i * HOEHE + STEIG * (x * seite(i) + 8.0)
static func leiter(i: int) -> float: return seite(i) * 5.6
func start_ort() -> Vector3: return to_global(Vector3(-10.5, 0.05, 0) if _oben == 0 else Vector3(seite(_oben - 1) * 5.6, hoch(_oben, seite(_oben - 1) * 5.6) + 0.05, 0))
func start_yaw() -> float: return PI * 0.5 * seite(_oben)
func grenze() -> float: return 50.0
func _bau() -> void:
	flaeche(Vector3(110, 90, 0.2), Vector3(0, 16, -9), Color(0.9, 0.15, 0.45), 0.08, 0.35, 3.0); wand(Vector3(60, 60, 1), Vector3(0, 25, -1.15)); wand(Vector3(60, 60, 1), Vector3(0, 25, 1.15)); for s: float in [-1.0, 1.0]: wand(Vector3(1, 60, 4), Vector3(s * 12.6, 25, 0))
	for i in LETZTER + 1:
		var s := seite(i); var w := atan(STEIG) * s if i > 0 else 0.0; var teile := 6 if i == 0 else 5
		for k in teile: var x := (-10.0 + 4.0 * k) if i == 0 else s * (-6.0 + 4.0 * k); var t := Ent.glb("traeger"); t.position = Vector3(x, hoch(i, x), 0); t.rotation.z = w; add_child(t)
		var mx := 0.0 if i == 0 else s * 2.0; var b := wand(Vector3(24.0 if i == 0 else 20.04, 0.8, 3.2), Vector3(mx, hoch(i, mx) - 0.4, 0)); b.rotation.z = w
		if i > 0: wand(Vector3(4.2, 0.4, 3.2), Vector3(-s * 10.05, hoch(i, -s * 8.0) - 0.2, 0)); var netz := flaeche(Vector3(4.0, 0.06, 3.0), Vector3(-s * 10.0, hoch(i, -s * 8.0) - 0.05, 0), Color(1.0, 0.3, 0.7), 0.0, 1.6, 0.5); (netz.material_override as ShaderMaterial).set_shader_parameter("grund", Color(0.05, 0.01, 0.03))
		if i < LETZTER: for k in int(ceil((hoch(i + 1, leiter(i)) - hoch(i, leiter(i))) / 2.0)): var l := Ent.glb("leiter_neon"); l.position = Vector3(leiter(i), minf(hoch(i, leiter(i)) + 2.0 * k, hoch(i + 1, leiter(i)) - 1.6), -1.25); add_child(l)
	_kop = Ent.glb("kopirr"); _kop.scale = Vector3.ONE * 0.85; _kop.position = Vector3(7.2 * seite(LETZTER), hoch(LETZTER, 7.2 * seite(LETZTER)), -0.9); add_child(_kop); _ka = _kop.find_child("AnimationPlayer", true, false); _ka.play("lach")
	for i in 5: lampe(Vector3(seite(i) * -6.0, 3.0 + HOEHE * i, 6.0), [Color(0.6, 0.8, 1.0), Color(1.0, 0.7, 0.8)][i % 2], 20.0, 4.2)
	for i: int in [2, 3]: var n := Ent.glb("virling"); n.scale = Vector3.ONE * 1.3; add_child(n); (n.find_child("AnimationPlayer", true, false) as AnimationPlayer).play("walk"); _kinder.append({"n": n, "i": i, "x": 0.0, "d": 1.0, "sb": Standbild.an(n, Vector3(0, 0.5, 0), 0.7)})
func _neu() -> void: _oben = 0; _n = 0; _nach_treffer()
func _nach_treffer() -> void:
	_kl = -1; _wurf = 0.4; for q in _pl: (q.n as Node3D).queue_free()
	_pl.clear(); Game.player._still = false
	for i in LETZTER: if i >= _oben and i > 0: _platte(i + 0, seite(i) * 2.0)          # es rollt schon etwas, sonst waere der Anfang leer
	for k in _kinder: k.x = seite(k.i) * 5.0
func _platte(i: int, x: float) -> void: var n := Ent.glb("platter"); n.scale = Vector3(R, R, R * 1.15); add_child(n); _pl.append({"n": n, "i": i, "x": x, "y": hoch(i, x) + R, "vy": 0.0, "fall": false, "w": 0.0, "lt": -1, "pr": false, "sb": Standbild.an(n, Vector3.ZERO, 0.9)})
func _kamera(dt: float) -> void: var l := to_local(Game.player.global_position); var z := to_global(Vector3(l.x * 0.25, maxf(l.y + 3.0, 5.2), 0)); kam_z = z if dt >= 1.0 or kam_z == Vector3.ZERO else kam_z.lerp(z, 1.0 - exp(-dt * 4.0)); kam_o = kam_z + Vector3(0, 1.5, 21.0); kam_fov = 44.0
func stock(l: Vector3) -> int:
	for i in range(LETZTER, 0, -1): if l.y > hoch(i, clampf(l.x, -12.0, 12.0)) - 0.6: return i
	return 0
func _lauf(dt: float) -> void:
	var p := Game.player; var l := to_local(p.global_position); if _kl >= 0: _kletter(p, l, dt)
	else:
		var i := stock(l); if p.is_on_floor(): _oben = maxi(_oben, i)
		if i == LETZTER and p.is_on_floor() and l.x * seite(LETZTER) > 3.0: _ka.play("autsch", 0.1); gewonnen(); return
		if i < LETZTER and p.is_on_floor() and absf(l.x - leiter(i)) < 0.75 and (eingabe().y < -0.45 or Game.gedrueckt("up")) and absf(eingabe().x) < 0.75: _kl = i; p.stop_all(); p.st = Nilo.S.LOCK; p._still = true; p.yaw = PI; p.act("wall", 0.1); Sfx.play("ratchet", -8)
	_wurf -= dt
	if _wurf <= 0.0: _wurf = maxf(1.15, 2.1 - 0.04 * _n) * randf_range(0.85, 1.2) / milde(); _n += 1; _ka.play("wurf", 0.1); _ka.queue("lach"); _platte(LETZTER, seite(LETZTER) * 5.4); Sfx.play("whoosh", -12)
	for q in _pl.duplicate(): if _roll(q, dt, l): return
	for k in _kinder:
		var d: float = (k.sb as Standbild).dt(dt); k.x += k.d * 2.6 * d; var n: Node3D = k.n; if absf(k.x - seite(k.i) * 1.0) > 6.0: k.d = -signf(k.x - seite(k.i) * 1.0)
		n.position = Vector3(k.x, hoch(k.i, k.x), 0); n.rotation.y = k.d * PI * 0.5; (n.find_child("AnimationPlayer", true, false) as AnimationPlayer).speed_scale = 1.0 if d > 0.0 else 0.0
		if d > 0.0 and Vector2(l.x - k.x, l.y + 0.5 - n.position.y - 0.6).length() < 0.95:
			if l.y > n.position.y + 0.75 and p.velocity.y < 0.0: p.bounce(2.6); Fx.burst("pixel", n.global_position + Vector3.UP * 0.5, 1.2); Sfx.play("squash"); k.x = seite(k.i) * 7.0; k.d = -seite(k.i)
			else: treffer(); return
func _kletter(p: Nilo, l: Vector3, dt: float) -> void:
	var ziel := hoch(_kl + 1, leiter(_kl)); var e := eingabe(); var r := -e.y if absf(e.y) > 0.3 else (1.0 if Game.gedrueckt("up") else (-1.0 if Game.gedrueckt("down") else 0.0)); l.y += r * 5.6 * dt; l.x = move_toward(l.x, leiter(_kl), dt * 4.0); l.z = move_toward(l.z, -0.25, dt * 3.0)
	if r != 0.0 and Engine.get_physics_frames() % 14 == 0: Sfx.play("step_blech0", -10, 0.1, 1.3)
	p.visual.rotation.z = sin(l.y * 5.0) * 0.12; var fuss := hoch(_kl, leiter(_kl))
	if l.y >= ziel + 0.06 or l.y < fuss or Game.frisch("jump"):
		if l.y >= ziel: _oben = maxi(_oben, _kl + 1)
		l.y = clampf(l.y, fuss + 0.05, ziel + 0.08); p.visual.rotation.z = 0.0; p._still = false; p.st = Nilo.S.NORMAL; p._anim_hold = 0.0; _kl = -1; l.z = 0.0
	p.global_position = to_global(l)
func _roll(q: Dictionary, dt: float, l: Vector3) -> bool:
	var n: Node3D = q.n; var d: float = (q.sb as Standbild).dt(dt); var i: int = q.i; var s := seite(i); var v := (5.6 + minf(1.6, _n * 0.05)) * milde()
	if q.lt >= 0:                                                          # eine Leiter hinunter
		q.y -= 6.0 * d; if q.y <= hoch(q.lt, q.x) + R: q.i = q.lt; q.lt = -1; q.y = hoch(q.i, q.x) + R; Sfx.at("kiste", n.global_position, -10, 0.1, 1.5)
	elif q.fall:
		q.vy -= 24.0 * d; q.y += q.vy * d; q.x -= s * v * 0.75 * d; q.x = clampf(q.x, -11.8, 11.8); if q.y <= hoch(i - 1, q.x) + R and q.vy < 0.0: q.i = i - 1; q.fall = false; q.vy = 0.0; q.pr = false; q.y = hoch(i - 1, q.x) + R; Sfx.at("kiste", n.global_position, -10, 0.1, 1.4)
	else:
		var alt: float = q.x; q.x -= s * v * d; q.y = hoch(i, q.x) + R; if i > 0 and q.x * s < -8.3: q.fall = true; q.vy = 0.5
		var lx := leiter(i - 1) if i > 0 else 99.0; if i > 0 and (alt - lx) * (q.x - lx) <= 0.0 and alt != q.x and stock(l) < i and randf() < 0.30: q.lt = i - 1; q.x = lx
		if i == 0 and q.x < -11.9: Fx.burst("pixel", n.global_position, 1.4); Sfx.at("pixel", n.global_position, -9); n.queue_free(); _pl.erase(q); return false
	n.position = Vector3(q.x, q.y, 0.0 if q.lt < 0 else -0.5); n.rotation.z += s * v * d / R * (1.0 if i != 0 else 1.0); var o := Vector2(l.x - q.x, l.y + 0.55 - q.y); if not q.pr and absf(o.x) < 0.35 and l.y > q.y + 0.3 and l.y < q.y + 3.2: q.pr = true; Sfx.play("spiel_punkt", -5)
	if d > 0.0 and Vector2(o.x, maxf(0.0, absf(o.y) - 0.35)).length() < R + 0.20: treffer(); return true
	return false
