class_name Wasserball
extends Node3D
## Wasserball gegen drei Zwicks: Nilo greift das Tor im Osten (+x) an und haelt sein eigenes im Westen sauber. Wer zuerst drei Tore hat, gewinnt.
## Ball wegschieben, mit dem Schwimmstoss schiessen, mit Drehung, Kugelspucker oder Hupe wegschlagen. Auch die Zwicks lassen sich umhauen.
const HX := 15.0                          ## halbes Feld
const HZ := 9.0
const TOR := 2.75                         ## halbe Torbreite
const BR := 1.0
const SIEG := 3
enum S { RUHE, ANPFIFF, SPIEL, TOR_, ENDE }
class Ball extends Node3D:
	var feld: Wasserball
	func mitte() -> Vector3: return global_position
	func radius() -> float: return BR
	func hit(art: String, by: Variant = null) -> void: feld.schlag(art, by)
	func hupe(von: Vector3, d: float) -> void: var v := global_position - von; v.y = 0.0; feld.stoss(v.normalized() * lerpf(17.0, 7.0, d / 12.0) + Vector3.UP * 4.0)
class Zwick extends Node3D:
	var feld: Wasserball; var a: AnimationPlayer; var nr := 0; var v := Vector3.ZERO; var hin := Vector3.ZERO; var weg := 0.0; var kalt := 0.0; var jetzt := ""; var yaw := -PI / 2; var faul := 0.0
	func mitte() -> Vector3: return global_position + Vector3.UP * 0.5
	func radius() -> float: return 0.9
	func spiel(n: String, sp := 1.0) -> void: if n != jetzt: jetzt = n; a.play(n, 0.12, sp)
	func hit(_art: String, by: Variant = null) -> void: aus(global_position - (by.global_position if by is Node3D else global_position - Vector3.RIGHT), 1.9)
	func hupe(von: Vector3, d: float) -> void: if d < 7.0: aus(global_position - von, 1.5)
	func aus(r: Vector3, sek: float) -> void:
		if weg > 0.0: return
		r.y = 0.0; weg = sek; v = r.normalized() * 8.0; jetzt = ""; spiel("dizzy"); Sfx.at("dizzy", global_position, -6, 0.06); Sfx.at("klapper", global_position, -4, 0.06); Fx.burst("splash", global_position, 0.8)
var st := S.RUHE
var tore: Array[int] = [0, 0]                        ## Nilo, Zwicks
var ball: Ball
var bv := Vector3.ZERO
var zw: Array[Zwick] = []
var _t := 0.0
var _weit := 0.0
var _hang := 0.0                          ## liegt der Ball in einer Ecke fest, wirft Quack ihn neu ein
var _alt := Vector3.ZERO
var _kopf := 0.0
var _r := RandomNumberGenerator.new()
func _ready() -> void:
	_r.seed = 4; add_to_group("laeuft")
	for s in [-1, 1]: var g := Ent.glb("wassertor"); add_child(g); g.position = Vector3(s * HX, 0, 0); g.rotation.y = -s * PI / 2
	for s in [-1, 1]:
		for i in 8: var l := Ent.glb("schwimmleine"); add_child(l); l.position = Vector3(-14 + i * 4.0, 0, s * (HZ + 0.6)); l.scale.x = 1.0
		for i in 2:
			for q in [-1, 1]: var l := Ent.glb("schwimmleine"); add_child(l); l.rotation.y = PI / 2; l.position = Vector3(s * (HX + 0.9), 0, q * (5.3 + i * 3.1)); l.scale.x = 0.78
	ball = Ball.new(); ball.feld = self; add_child(ball); ball.add_child(Ent.glb("wasserball")); ball.add_to_group("hittable"); ball.add_to_group("hupbar"); ball.set_meta("dash_r", 1.9); ball.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for i in 3:
		var z := Zwick.new(); z.feld = self; z.nr = i; add_child(z); var m := Ent.glb("zwickkrabbe"); m.name = "m"; z.add_child(m); m.position.y = -0.42; m.scale = Vector3.ONE * 1.1; var k := Ent.glb("krabbenring"); k.scale = Vector3.ONE * 1.25; z.add_child(k); k.position.y = 0.02
		z.a = m.find_child("AnimationPlayer", true, false); z.a.playback_default_blend_time = 0.15; z.add_to_group("hittable"); z.add_to_group("hupbar"); z.set_meta("dash_r", 1.4); z.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; z.faul = i * 0.37; zw.append(z); Ent.frei(z)
	_anstoss()
func laeuft() -> bool: return st != S.RUHE
func _heim(i: int) -> Vector3: return [Vector3(HX - 1.2, 0, 0), Vector3(6.5, 0, -3.6), Vector3(6.5, 0, 3.6)][i]
func _anstoss() -> void:
	ball.position = Vector3(0, 0.3, 0); bv = Vector3.ZERO; _hang = 0.0
	for z in zw: z.position = _heim(z.nr); z.v = Vector3.ZERO; z.weg = 0.0; z.kalt = 0.8 + z.nr * 0.3; z.yaw = -PI / 2; z.jetzt = ""; z.spiel("paddel")
func innen(p: Nilo) -> bool: var l := to_local(p.global_position); return absf(l.x) < HX + 1.0 and absf(l.z) < HZ + 0.8 and l.y > -4.0
func stoss(v: Vector3) -> void:
	if st == S.ANPFIFF or st == S.TOR_ or st == S.ENDE: return
	bv = v; Sfx.at("bounce", ball.global_position, -6, 0.08, 0.8); Fx.burst("splash", ball.global_position, 0.6); if st == S.RUHE: _los()
func schlag(art: String, by: Variant) -> void:
	var p := Game.player; var n := ball.global_position - p.schwimm.mitte(); n.y = 0.0; n = n.normalized(); var f := Basis(Vector3.UP, p.yaw) * Vector3.BACK
	match art:
		"kugel": var w: Vector3 = ball.global_position - (by.global_position if by is Node3D else p.global_position); w.y = 0.0; stoss(bv * 0.5 + (w.normalized() if w.length() > 0.1 else f) * 7.5 + Vector3.UP * 1.5)
		"funke": stoss(n * 8.0 + Vector3.UP * 3.0)
		_:
			if p.schwimm.schnell(): var v := p.velocity; v.y = 0.0; stoss((v.normalized() * 0.65 + n * 0.55).normalized() * 17.0 + Vector3.UP * 3.5); p.velocity *= 0.45; Game.cam.shake(0.15); Game.buzz(40, 0.8)
			else: stoss(n * 11.0 + Vector3.UP * 5.0); Game.buzz(25, 0.5)
func _los() -> void: st = S.SPIEL; tore = [0, 0]; _weit = 0.0; Sfx.play("pfeif", -2); _anzeige(); Game.level.merk_text("ball_los")
func _anzeige() -> void: Game.hud.rennen("%d : %d" % tore, "Du gegen die Zwicks, bis %d" % SIEG)
func _physics_process(dt: float) -> void:
	_t += dt; var p := Game.player; if p == null or p.global_position.distance_to(global_position) > 130.0: return
	if p._dead and st in [S.SPIEL, S.ANPFIFF, S.TOR_]: abbruch(""); return
	match st:
		S.SPIEL:
			_weit = 0.0 if innen(p) else _weit + dt; if _weit > 5.0 or p.global_position.distance_to(global_position) > 45.0: abbruch("ball_weg"); return
			_hang = _hang + dt if ball.position.distance_to(_alt) < 1.2 else 0.0; if _hang == 0.0: _alt = ball.position
			if _hang > 7.0: Sfx.play("pfeif", -4); _anstoss()
	_ball(dt, p)
	for z in zw: _zwick(z, dt, p)
func _ball(dt: float, p: Nilo) -> void:
	_kopf -= dt; var b := ball.position; var nass := b.y < 0.55
	if nass: var f := exp(-dt * 0.85); bv.x *= f; bv.z *= f; bv.y += ((0.30 + 0.05 * sin(_t * 1.6)) - b.y) * 30.0 * dt; bv.y *= exp(-dt * 4.5)
	else: bv.y -= 17.0 * dt
	# Nilo schiebt ihn vor sich her, ein Delfinsprung dagegen ist ein Kopfball
	var d := ball.global_position - p.schwimm.mitte(); var n := d.length(); if n < BR + 0.55 and _kopf <= 0.0 and st in [S.RUHE, S.SPIEL] and not p._dead and not p.schwimm.schnell():
		var q := d / maxf(n, 0.01); var nahe := p.velocity.dot(q) - bv.dot(q)
		if nahe > 0.3: var k := q; k.y = clampf(k.y, 0.0, 0.5) if p.st != Nilo.S.SWIM else 0.0; bv += k.normalized() * nahe * (1.25 if p.st == Nilo.S.SWIM else 1.7); _kopf = 0.12; if nahe > 5.0: Sfx.at("bounce", ball.global_position, -10, 0.08, 0.8)
		if st == S.RUHE and nahe > 0.3: _los()
		b += Vector3(q.x, 0, q.z) * (BR + 0.55 - n) * 0.5
	b += bv * dt
	if absf(b.z) > HZ - BR and signf(bv.z) == signf(b.z): bv.z *= -0.72; b.z = signf(b.z) * (HZ - BR); Sfx.at("bounce", ball.global_position, -12, 0.08, 0.7)
	if absf(b.x) > HX - 0.3:
		var drin := absf(b.z) < TOR - 0.35 and b.y < 2.3; if drin and st == S.SPIEL and absf(b.x) > HX + 0.3: ball.position = b; _tor(0 if b.x > 0.0 else 1); return
		if not drin and absf(b.x) < HX + 0.6 and absf(b.x) > HX - BR and signf(bv.x) == signf(b.x): bv.x *= -0.72; b.x = signf(b.x) * (HX - BR); Sfx.at("bounce", ball.global_position, -12, 0.08, 0.7)
		elif absf(b.x) > HX + 0.9: b.x = signf(b.x) * (HX + 0.9); bv *= 0.3
	if absf(b.x) > HX - 0.2 and absf(b.z) > TOR - BR + 0.1: b.z = clampf(b.z, -TOR + BR - 0.1, TOR - BR + 0.1) if absf(b.x) > HX + 0.1 else b.z
	var w := b - ball.position; ball.position = b; var l := Vector2(w.x, w.z).length(); if l > 0.0005: ball.global_basis = (Basis(Vector3(w.z, 0, -w.x).normalized(), l / BR * 0.7) * ball.global_basis).orthonormalized()
	if st == S.SPIEL and p.st == Nilo.S.SWIM and fmod(_t, 0.35) < dt and bv.length() > 3.0 and nass: Fx.ring(ball.global_position * Vector3(1, 0, 1) + Vector3.UP * global_position.y, 1.5, 0.6, Color(0.9, 0.97, 1.0, 0.5))
func _zwick(z: Zwick, dt: float, p: Nilo) -> void:
	z.kalt -= dt; z.faul -= dt; var b := ball.position; var tempo := 5.4 + 0.5 * tore[0]
	if z.weg > 0.0:
		z.weg -= dt; z.v *= exp(-dt * 3.0)
		if z.weg <= 0.0: z.spiel("paddel")
	else:
		var ich := z.position; var vor: Zwick = zw[1] if zw[1].weg <= 0.0 and (zw[2].weg > 0.0 or zw[1].position.distance_to(b) < zw[2].position.distance_to(b) + 0.5) else zw[2]
		if st != S.SPIEL: z.hin = _heim(z.nr); tempo = 4.0
		elif z.faul <= 0.0:
			z.faul = 0.28; var q := b + bv * 0.35
			if z.nr == 0: z.hin = Vector3(HX - 1.3, 0, clampf(q.z, -TOR + 0.6, TOR - 0.6)) if b.x < HX - 5.5 or bv.x > 4.0 else q + Vector3(0.9, 0, 0)
			elif z == vor:
				z.hin = q + (q - Vector3(-HX, 0, 0)).normalized() * 1.25 * Vector3(1, 0, 1)
				if ich.x < q.x - 0.4: z.hin = q + Vector3(1.6, 0, 1.9 * (1.0 if ich.z > q.z else -1.0))                  # erst aussen herum hinter den Ball
			else: z.hin = Vector3(clampf(lerpf(q.x, HX, 0.45), -3.0, HX - 2.5), 0, clampf(-q.z * 0.5, -5.0, 5.0))
		if z.nr == 0: tempo = 4.0 + 0.4 * tore[0]
		var d := z.hin - ich; d.y = 0.0; z.v = z.v.lerp(d.limit_length(1.0) * tempo, 1.0 - exp(-dt * 4.5)); var nah := (b - ich) * Vector3(1, 0, 1)
		if st == S.SPIEL and z.kalt <= 0.0 and nah.length() < BR + 1.15 and b.y < 1.9: _wirf(z, nah, p)
	for o in zw: if o != z: var w := (z.position - o.position) * Vector3(1, 0, 1); var k := w.length(); if k < 1.9 and k > 0.01: z.position += w / k * (1.9 - k) * 0.5
	z.position += z.v * dt; z.position.x = clampf(z.position.x, -HX + 1.0, HX - 0.9); z.position.z = clampf(z.position.z, -HZ + 1.0, HZ - 1.0); z.position.y = 0.06 * sin(_t * 1.9 + z.nr * 2.0)
	var hin := b - z.position; if st == S.RUHE: hin = p.global_position - z.global_position if p.global_position.distance_to(z.global_position) < 25.0 else Vector3.LEFT
	z.yaw = lerp_angle(z.yaw, atan2(hin.x, hin.z), 1.0 - exp(-dt * 7.0)); z.rotation = Vector3(0.05 * sin(_t * 2.3 + z.nr), z.yaw + (_t * 9.0 if z.weg > 0.8 else 0.0), 0.05 * sin(_t * 1.7 + z.nr))
func _wirf(z: Zwick, nah: Vector3, _p: Nilo) -> void:
	z.kalt = _r.randf_range(1.8, 2.6); z.jetzt = ""; z.spiel("wurf", 1.5); z.a.queue("paddel"); var ziel := Vector3(-HX, 0, _r.randf_range(-TOR - 1.4, TOR + 1.4)); var d := (ziel - ball.position) * Vector3(1, 0, 1); var v := d.normalized()
	if z.nr == 0: v = Vector3(-1, 0, _r.randf_range(-0.8, 0.8)).normalized()
	elif nah.dot(v) < 0.1: v = (v + nah.normalized() * 0.9).normalized()                         # steht er falsch herum, geht der Ball eben dorthin
	bv = v * clampf(6.5 + d.length() * 0.33, 8.0, 12.5) + Vector3.UP * _r.randf_range(2.0, 5.0); Sfx.at("bounce", ball.global_position, -6, 0.08, 0.9); Sfx.at("schnapp", z.global_position, -8, 0.08); Fx.burst("splash", ball.global_position, 0.6)
func _tor(wer: int) -> void:
	st = S.TOR_; tore[wer] += 1; bv *= 0.2; _anzeige(); Sfx.play("pfeif", -2); Sfx.play("bereit" if wer == 0 else "daneben", -3); Fx.burst("konfetti" if wer == 0 else "splash", ball.global_position + Vector3.UP, 1.6); Game.buzz(60, 0.8)
	for z in zw: if z.weg <= 0.0: z.jetzt = ""; z.spiel("jubel" if wer == 1 else "alert")
	if tore[wer] >= SIEG: _ende(wer == 0); return
	await get_tree().create_timer(1.7, false).timeout; if not is_inside_tree() or st != S.TOR_: return
	_anstoss(); st = S.SPIEL; Sfx.play("pfeif", -4)
func _ende(gut: bool) -> void:
	st = S.ENDE; if gut: (Game.level.fertig("wasserball") if not Game.geloest("wasserball") else null); Fx.burst("konfetti", Game.player.global_position + Vector3.UP, 2.0)
	Game.level.merk_text("ball_sieg" if gut else "ball_verloren", tore[0], tore[1]); await get_tree().create_timer(3.2, false).timeout; if is_inside_tree() and st == S.ENDE: abbruch("")
func abbruch(t: String) -> void: st = S.RUHE; Game.hud.rennen("", ""); tore = [0, 0]; _anstoss(); if t != "": Game.level.merk_text(t)
