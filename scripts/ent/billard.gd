class_name Billard
extends Node3D
## Kugelfisch-Billard. Hupen plustert die fuenf Fische auf, dann rollen sie wie Kugeln, wenn Nilo sie mit dem Schwimmstoss trifft.
## Schlaff rollen sie nicht. Alle fuenf muessen in die Loecher, mit hoechstens STOESSE Stoessen. Faellt die schwarze Acht, ist Schluss.
const W := 9.93
const H := 5.43
const R := 1.05
const STOESSE := 12
const PRALL := 11.0
const BREMSE := 5.2
const TEMPO := 14.5
const LOCH := [Vector2(-10, -5.5), Vector2(0, -5.75), Vector2(10, -5.5), Vector2(-10, 5.5), Vector2(0, 5.75), Vector2(10, 5.5)]
const START := [Vector2(3.4, 0), Vector2(5.9, -1.5), Vector2(5.9, 1.5), Vector2(-4.6, 2.6), Vector2(-4.6, -2.6)]
const ACHT := Vector2(0, 0)
class Kugel_ extends Node3D:
	var nr := 0
	var b: Billard
	var o := Vector2.ZERO
	var v := Vector2.ZERO
	var drin := false
	var prall := 0.0
	var m: Node3D
	var teile := {}
	var t := 0.0
	var koerper: StaticBody3D
	func _ready() -> void:
		t = nr * 1.7; m = Ent.glb("kugelfisch%d" % nr if nr < 5 else "seeigel2"); add_child(m); koerper = StaticBody3D.new(); koerper.collision_layer = 1 | 4; koerper.collision_mask = 0; add_child(koerper); Ent.sphere(koerper, R * 0.92 if nr == 5 else 0.5)
		if nr == 5: m.scale = Vector3.ONE * 1.25; return
		for q in ["schlank", "prall", "schwanz", "flosse_l", "flosse_r", "gesicht", "schluessel", "nummer"]: teile[q] = m.find_child(q, true, false)
		set_meta("dash_r", 1.75); add_to_group("hittable"); add_to_group("hupbar"); form(0.0)
	func mitte() -> Vector3: return global_position
	func form(k: float) -> void:
		prall = k; if nr == 5: return
		teile.prall.visible = k > 0.15; teile.schlank.visible = k < 0.55; teile.prall.scale = Vector3.ONE * lerpf(0.42, 1.0, k); teile.schlank.scale = Vector3.ONE * lerpf(1.0, 1.25, k); teile.gesicht.position.z = lerpf(0.56, 0.86, k); teile.gesicht.scale = Vector3.ONE * lerpf(1.0, 1.25, k); teile.schwanz.position.z = -lerpf(0.58, 0.88, k)
		teile.schluessel.position.y = lerpf(0.38, 0.84, k); teile.flosse_l.position.x = lerpf(0.33, 0.84, k); teile.flosse_r.position.x = -teile.flosse_l.position.x; teile.nummer.visible = k > 0.5; ((koerper.get_child(0) as CollisionShape3D).shape as SphereShape3D).radius = lerpf(0.45, 0.94, k)
	func hupe(_von: Vector3, _d: float) -> void: if not drin: b.auf()
	func hit(art: String, wer: Node3D) -> void: b.stoss(self, art, wer)
var kugeln: Array[Kugel_] = []
var zahl := 0                     ## Stoesse bisher
var prall_rest := 0.0
var fertig := false
var _punkte: Array[MeshInstance3D] = []
var _wart := 0.0
var _t := 0.0
func laeuft() -> bool: return zahl > 0 and not fertig
func _ready() -> void:
	add_to_group("laeuft"); fertig = Game.geloest("billard")
	for i in 6: var k := Kugel_.new(); k.nr = i; k.b = self; add_child(k); kugeln.append(k)
	var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color(1, 1, 1, 0.75); mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; var cm := CylinderMesh.new(); cm.top_radius = 0.11; cm.bottom_radius = 0.11; cm.height = 0.02; cm.radial_segments = 14
	for i in 14: var q := MeshInstance3D.new(); q.mesh = cm; q.material_override = mt; q.visible = false; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(q); _punkte.append(q)
	_neu()
	if fertig: for i in 5: _ins_netz(kugeln[i], [0, 2, 3, 5, 1][i], true)
func _neu() -> void:
	zahl = 0; prall_rest = 0.0
	for k in kugeln:
		k.drin = false; k.o = START[k.nr] if k.nr < 5 else ACHT; k.v = Vector2.ZERO; k.scale = Vector3.ONE; k.m.rotation = Vector3(0, k.nr * 1.3, 0); k.form(0.0); k.koerper.collision_layer = 1 | 4; if k.nr < 5: k.add_to_group("hupbar"); k.add_to_group("hittable")
		k.position = Vector3(k.o.x, R, k.o.y)
func auf() -> void:
	if fertig: return
	if prall_rest <= 0.0: Sfx.at("plustern", global_position + Vector3.UP, -2, 0.05)
	prall_rest = PRALL
func rollt() -> bool: return kugeln.any(func(k: Kugel_) -> bool: return not k.drin and k.v.length() > 0.05)
func stoss(k: Kugel_, art: String, wer: Node3D) -> void:
	if fertig or k.drin or art != "dash": return
	if k.prall < 0.7: Sfx.at("gummi", k.global_position, -6, 0.1, 1.4); k.t += 2.0; Game.level.merk_text("billard_schlaff"); return
	if rollt() or _wart > 0.0: return
	var d := k.global_position - Game.player.schwimm.mitte(); var r := Vector2(d.x, d.z); if r.length() < 0.15 or absf(d.y) > 1.9: return
	k.v = r.normalized() * TEMPO; zahl += 1; prall_rest = maxf(prall_rest, 4.0); Sfx.at("gummi", k.global_position, 0, 0.03, 0.85); Game.cam.shake(0.14); Game.buzz(30, 0.7); Fx.burst("blubber", k.global_position, 1.0); Fx.hitstop(0.03); wer.velocity *= 0.35; Game.hud.zaehler(zahl, STOESSE)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or p.global_position.distance_to(global_position) > 60.0: return
	_t += dt; var o := p.schwimm.mitte() - global_position
	if not fertig:
		if zahl > 0 and _wart <= 0.0 and not rollt() and (p._dead or o.length() > 30.0): _neu()
		if rollt(): prall_rest = maxf(prall_rest, 1.2); for i in 4: _rolle(dt / 4.0)
		else: prall_rest = maxf(0.0, prall_rest - dt)
		if _wart <= 0.0 and zahl >= STOESSE and not rollt() and not fertig: _schluss("billard_voll")
	_wart = maxf(0.0, _wart - dt)
	for k in kugeln:
		k.t += dt; if k.drin: if k.nr < 5: _schwimmt(k, 0.5)
		if k.drin: continue
		var z := 1.0 if prall_rest > 0.0 else 0.0; if z == 1.0 and prall_rest < 1.5 and not rollt(): z = 0.86 + 0.08 * sin(prall_rest * 11.0)
		if k.nr < 5: k.form(move_toward(k.prall, z, dt * (5.0 if z > k.prall else 2.2))); _schwimmt(k, 1.0 - k.prall)
		k.position = Vector3(k.o.x, lerpf(0.72 + 0.10 * sin(k.t * 1.7), R, k.prall if k.nr < 5 else 1.0), k.o.y)
		if k.v.length() > 0.05: k.m.global_rotate(Vector3(k.v.y, 0, -k.v.x).normalized(), k.v.length() * dt / R)
		elif k.nr < 5: k.m.rotation = Vector3(lerp_angle(k.m.rotation.x, 0.0, 1.0 - exp(-dt * 4.0)), k.m.rotation.y, lerp_angle(k.m.rotation.z, 0.0, 1.0 - exp(-dt * 4.0)))
	if not fertig and _nah(kugeln[5], o) < R + 0.55 and p.inv <= 0.0 and not p._dead and Game.state == Game.State.PLAY: p.hurt(kugeln[5].global_position, 7.0)
	_ziele(o)
func _nah(k: Kugel_, o: Vector3) -> float: return k.position.distance_to(o) if not k.drin else 99.0
func _schwimmt(k: Kugel_, w: float) -> void: k.teile.schwanz.rotation.y = sin(k.t * 7.0) * 0.5 * w; k.teile.flosse_l.rotation.y = sin(k.t * 9.0) * 0.4 * w; k.teile.flosse_r.rotation.y = -k.teile.flosse_l.rotation.y
## Gepunktete Linie: Dorthin rollt der Fisch, wenn Nilo ihn von hier aus mitten trifft
func _ziele(o: Vector3) -> void:
	var b: Kugel_ = null; var bd := 4.6
	if not fertig and not rollt(): for k in kugeln: if k.nr < 5 and k.prall > 0.6 and _nah(k, o) < bd: b = k; bd = _nah(k, o)
	var r := Vector2.ZERO; if b: r = (b.o - Vector2(o.x, o.z)).normalized()
	for i in _punkte.size():
		var s := R + 0.45 + i * 0.75; var q := b.o + r * s if b else Vector2.ZERO
		_punkte[i].visible = b != null and absf(o.y - R) < 1.9 and absf(q.x) < W - 0.3 and absf(q.y) < H - 0.3 and not kugeln.any(func(k: Kugel_) -> bool: return k != b and not k.drin and k.o.distance_to(q) < R * 1.1); _punkte[i].position = Vector3(q.x, 0.03, q.y)
func _rolle(dt: float) -> void:
	for k in kugeln:
		if k.drin or k.v == Vector2.ZERO: continue
		k.o += k.v * dt; var l := k.v.length(); k.v = k.v / l * maxf(0.0, l - BREMSE * dt); if k.v.length() < 0.25: k.v = Vector2.ZERO
		var frei := false
		for i in 6:
			var d := k.o.distance_to(LOCH[i]); if d < 1.25: _faellt(k, i); frei = true; break
			if d < (1.72 if LOCH[i].x == 0.0 else 1.95): frei = true; k.v += (LOCH[i] - k.o).normalized() * 16.0 * dt
		if frei: continue
		if absf(k.o.x) > W - R: k.o.x = signf(k.o.x) * (W - R); if k.v.x * k.o.x > 0.0: k.v.x *= -0.80; _bande(k)
		if absf(k.o.y) > H - R: k.o.y = signf(k.o.y) * (H - R); if k.v.y * k.o.y > 0.0: k.v.y *= -0.80; _bande(k)
	for i in 6: for j in range(i + 1, 6):
		var a := kugeln[i]; var b := kugeln[j]; if a.drin or b.drin: continue
		var n := b.o - a.o; var d := n.length(); if d >= R * 2.0 or d < 0.001: continue
		n /= d; var u := (R * 2.0 - d) * 0.5; a.o -= n * u; b.o += n * u; var s := (a.v - b.v).dot(n); if s <= 0.0: continue
		a.v -= n * s * 0.96; b.v += n * s * 0.96; Sfx.at("gummi", a.global_position, clampf(-14.0 + s, -14.0, -2.0), 0.08, 1.15)
func _bande(k: Kugel_) -> void: Sfx.at("gummi", k.global_position, clampf(-16.0 + k.v.length(), -16.0, -4.0), 0.1, 0.7)
func _faellt(k: Kugel_, i: int) -> void:
	k.v = Vector2.ZERO; Sfx.at("plopp", k.global_position, 0, 0.0, 0.8); Fx.burst("blubber", k.global_position, 1.6); _ins_netz(k, i, false); if k.nr == 5: _schluss("billard_acht"); return
	var n := 0; for q in kugeln: if q.nr < 5 and q.drin: n += 1
	Sfx.play("coin", -3, 0.0, 0.8 + n * 0.1); Game.buzz(30, 0.6); if n < 5: Game.level.merk_text("billard_drin", k.nr + 1, 5 - n); return
	fertig = true; Sfx.play("bereit"); Fx.burst("konfetti", global_position + Vector3.UP * 3.0, 2.0); Game.level.merk_text("billard_fertig", zahl); Game.level.fertig("billard")
func _ins_netz(k: Kugel_, i: int, gleich: bool) -> void:
	k.drin = true; k.koerper.collision_layer = 0; if k.nr < 5: k.remove_from_group("hupbar"); k.remove_from_group("hittable")
	var l: Vector2 = LOCH[i]; var n := kugeln.filter(func(q: Kugel_) -> bool: return q != k and q.drin and Vector2(q.position.x, q.position.z).distance_to(l) < 1.6).size(); var z := Vector3(l.x + 0.3 * n, -1.75 + 0.75 * n, l.y)
	if gleich: k.position = z; k.form(0.0); return
	var t := create_tween(); t.tween_property(k, "position", Vector3(l.x, 0.5, l.y), 0.10); t.tween_property(k, "position", z, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT); if k.nr < 5: t.parallel().tween_method(k.form, k.prall, 0.0, 0.25); t.parallel().tween_property(k.m, "rotation", Vector3(0, k.nr * 1.2, 0), 0.4)
func _schluss(text: String) -> void:
	_wart = 2.2; Sfx.play("daneben", -3); Game.level.merk_text(text, kugeln.filter(func(k: Kugel_) -> bool: return k.nr < 5 and k.drin).size()); for k in kugeln: k.v = Vector2.ZERO
	await get_tree().create_timer(1.8, false).timeout; if is_inside_tree() and not fertig: _neu(); Sfx.at("plustern", global_position, -6, 0.0, 1.5); Fx.burst("blubber", global_position + Vector3.UP * 1.5, 2.5)
