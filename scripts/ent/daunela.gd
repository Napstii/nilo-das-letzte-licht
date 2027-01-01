class_name Daunela
extends AnimatableBody3D
## Koenigin Daunela im Himmelbett. Sie ist todmuede und gibt es nicht zu. In ihrer Krone steckt Miras Birne, an die kommt man nur, wenn sie einnickt.
## Ursprung = Mitte des Bettes, Oberkante der Matratze. Sie selbst sitzt bei SITZ, gekaempft wird davor.
## Runde 1 (ein Treffer): Kissen, Wellen in der Decke. Wenn sie gaehnt: Schirm auf, Sternstufen hinauf, auf die Birne stampfen.
## Runde 2 (zwei Treffer): Vier Lampen halten sie wach. Nacht dicht daneben macht sie eine Weile aus; erst wenn alle aus sind, wird sie muede. Beim zweiten Mal huepfen die Lampen am Rand entlang.
## Runde 3 (zwei Treffer): Wutanfall. Sie huepft, alles fliegt mit. Danach kreisen die Sternstufen, und im Dunkeln kommen Albtraeumchen. Zum Schluss sind auch zwei Lampen wieder da.
## Wer verliert, faengt die Runde neu an, nicht den ganzen Kampf.
signal beaten
enum K { SLEEP, WAKE, KAMPF, TOBEN, MUEDE, NICK, AUF, HURT, DEAD }
const HP := 5
const NAME_ := "DAUNELA"
const SITZ := Vector3(0, 0, -7.6)
const KRONE := Vector3(0.55, 7.55, -3.9)       ## Mitte der Trittflaeche auf der Birne, wenn sie schlaeft
const LAMPEN := [Vector3(-11.4, 0, 1.6), Vector3(11.4, 0, 1.6), Vector3(11.4, 0, 12.0), Vector3(-11.4, 0, 12.0)]
const STUFEN := [Vector3(5.0, 2.0, 2.6), Vector3(0.9, 4.0, 3.6), Vector3(-3.3, 5.9, 0.7)]
const MUEDE_SEK := 5.5
const WEIT := 14.5                     ## so nah muss Nilo mit dem Schirm sein, damit sie einnickt
var st := K.SLEEP
var hp := HP
var home := Vector3.ZERO
var freund := false
var wach_noch := 0.0
var _t := 0.0
var _n := 0
var _plan: Array = []
var _pause := 0.0
var _m: Node3D
var _a: AnimationPlayer
var _cur := ""
var _seen := false
var _tot := false
var _aus_k := false
var _weg_t := 0.0
var _krone: CollisionShape3D
var _birne: MeshInstance3D
var _schein: OmniLight3D
var _stufen: Array[Nachtplatte] = []
var _lampen: Array[Wachlampe] = []
var _kissen: Array[Dictionary] = []
var _wellen: Array[Dictionary] = []
var _traeume: Array[Albtraeumchen] = []
var _erklaert := {}
var _wind := 0.0
var _wind_r := 1.0
var _flocken: CPUParticles3D
var _ring: TorusMesh
var _fehlt := 0                        ## so oft hat er das Gaehnen verpasst
var _sb: CollisionShape3D
var _hoch := 0

func _ready() -> void:
	collision_layer = 1 | 4; sync_to_physics = false; add_to_group("glatt"); add_to_group("fluechtig"); home = global_position; _m = Ent.glb("daunela"); _m.position = SITZ; add_child(_m); _a = _m.find_child("AnimationPlayer", true, false); _birne = _m.find_child("birne", true, false)
	_sb = Ent.cyl(self, 2.35, 7.4, 3.7); _sb.position += SITZ; _krone = Ent.cyl(self, 1.25, 0.9, 0.0); _krone.position = KRONE; _krone.disabled = true
	set_meta("pound_r", 14.0); set_meta("dash_r", 0.0); set_meta("kein_ziel", true); set_meta("kopf", 8.6); set_meta("mitte", home + Vector3(0, 0, -5.0))
	_schein = OmniLight3D.new(); _schein.light_color = Color(1.0, 0.82, 0.5); _schein.light_energy = 2.0; _schein.omni_range = 9.0; _schein.light_specular = 0.1; _schein.position = SITZ + Vector3(0, 9.2, 0.6); add_child(_schein)
	_ring = TorusMesh.new(); _ring.inner_radius = 0.88; _ring.outer_radius = 1.0; _ring.rings = 36; _ring.ring_segments = 6; _play("idle")
	_flocken = CPUParticles3D.new(); var v := Ent.glb("daune"); _flocken.mesh = (v.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh; v.free(); _flocken.amount = 70; _flocken.lifetime = 3.2; _flocken.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; _flocken.emission_box_extents = Vector3(3.0, 4.0, 10.0); _flocken.spread = 12.0; _flocken.gravity = Vector3(0, -0.6, 0); _flocken.scale_amount_min = 0.8; _flocken.scale_amount_max = 1.6; _flocken.angle_max = 360.0; _flocken.angular_velocity_min = -160.0; _flocken.angular_velocity_max = 160.0; _flocken.initial_velocity_min = 8.0; _flocken.initial_velocity_max = 12.0; _flocken.emitting = false; _flocken.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _flocken.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(_flocken)
	for i in STUFEN.size():
		var s := Nachtplatte.new(); s.gruppe_an = false; s.gross = 1.0; s.bahn = _stufe.bind(i); s.position = home + STUFEN[i]; _stufen.append(s); get_parent().add_child.call_deferred(s)
	if Game.erledigt(Game.world, "bett1"): zahm()
	else: add_to_group("hittable")
## Sie liegt in den Kissen und schlaeft
func zahm() -> void: _raeum(); freund = true; st = K.DEAD; remove_from_group("hittable"); _sb.disabled = true; _birne.visible = false; _schein.light_energy = 0.0; _play("liegt")
func _play(n: String, sp := 1.0) -> void:
	if _cur != n: _cur = n; _a.play(n, 0.15, sp)
func _neu(n: String, sp := 1.0, dann := "") -> void:
	_cur = n; _a.stop(true); _a.play(n, 0.10, sp)
	if dann != "": _a.queue(dann); _cur = dann
func stufe() -> int: return 1 if hp == HP else (2 if hp >= 3 else 3)
func hart() -> bool: return hp == 3 or hp == 1
func _zu(b: K) -> void: st = b; _t = 0.0; _n = 0
func rand(q: Vector3) -> Vector3: return Vector3(clampf(q.x, home.x - 12.8, home.x + 12.8), home.y, clampf(q.z, home.z - 0.6, home.z + 14.6))
func _sag(t: String, sek := 5.0) -> void:
	Game.hint.emit(t); var kopf := t.left(14); await get_tree().create_timer(sek, false).timeout
	if Game.hud._note_raw.begins_with(kopf): Game.hint.emit("")
func _einmal(k: String, t: String, sek := 6.0) -> void:
	if not _erklaert.has(k): _erklaert[k] = true; _sag(t, sek)
func _ruf(t: String, sek := 2.8) -> void:
	if Game.hud._note_raw == "" and not Game.level.fast: _sag("@Daunela@" + t, sek)
func auf_bett(p: Vector3) -> bool: var h := p - home; return absf(h.x) < 15.0 and h.z > -16.0 and h.z < 17.2 and h.y > -1.0 and h.y < 15.0
## Wo die Sternstufen stehen: in der letzten Runde kreisen sie, sobald sie schlaeft. Die oberste kommt nach gut vier Sekunden an der Krone vorbei
func _stufe(i: int) -> Vector3:
	if stufe() < 3: return home + STUFEN[i]
	var w := _dreh + TAU * i / 3.0; return home + Vector3(0.4, [1.9, 3.9, 5.8][i], 1.0) + Vector3(sin(w) * 3.8, 0, cos(w) * 3.0)
var _dreh := 0.0

func _physics_process(dt: float) -> void:
	var p := Game.player
	if p == null or st == K.DEAD: return
	if Game.state == Game.State.CUTSCENE: _t = 0.0; return
	_t += dt; var play := Game.state == Game.State.PLAY and not p._dead
	if p._dead: _tot = true
	if p._dead and p.hp <= 0: _aus_k = true
	elif _aus_k:
		_aus_k = false; if st != K.SLEEP: _reset()
	if stufe() == 3 and st == K.NICK: _dreh += dt * (0.7 if hart() else 0.5)
	if st != K.NICK: _lauf += dt
	_kissen_lauf(dt, p); _wellen_lauf(dt, p); _sturm_lauf(dt, p)
	match st:
		K.SLEEP:
			if play and auf_bett(p.global_position) and p.global_position.z < home.z + 13.0 and p.is_on_floor(): _meet()
		K.WAKE:
			if _t > 1.2: _los()
		K.KAMPF: _kampf(dt, p)
		K.TOBEN: _toben(p)
		K.MUEDE: _muede(p)
		K.NICK: _nick(p)
		K.AUF:
			if _t > 0.9: _los()
		K.HURT: _schmerz()
	_schein.light_energy = lerpf(_schein.light_energy, 0.7 if st == K.NICK else 2.0, 1.0 - exp(-dt * 6.0))
	# Wer vom Bett faellt, darf zurueck. Bleibt er unten, schlaeft der Kampf ein und geht danach mit derselben Runde weiter
	if not play or st == K.SLEEP: return
	if auf_bett(p.global_position): _weg_t = 0.0; return
	_weg_t += dt
	if _weg_t > 9.0 or p.global_position.distance_to(home) > 46.0: _reset()

# ---------------------------------------------------------------- Ablauf
func wake() -> void: _zu(K.WAKE); _neu("wach", 1.0, "idle"); Sfx.at("daunela_wut", kopf(), 1)
func kopf() -> Vector3: return home + SITZ + Vector3(0, 6.5, 1.5)
func _meet() -> void:
	Game.cam.boss_focus = self; Game.hud.boss(true, hp, NAME_, HP)
	if _seen or Game.level.fast: Sfx.music("daunela", 0.4); wake()
	else: _seen = true; Game.level.story.boss_intro(self)
## Eine Runde faengt an (oder geht weiter, wenn sie nicht eingenickt ist)
func _los() -> void:
	_krone.disabled = true; _stufen_an(false)
	if stufe() == 2:
		if _lampen.is_empty(): _lampen_hin(4)
		else: for l in _lampen: l.schalte(true)
	if stufe() == 3: _zu(K.TOBEN); _play("huepf"); _ruf(["Ich will aber noch nicht schlafen!", "Nein, nein, nein! Ich bleib wach!"][int(hart())]); return
	_plane(); _zu(K.KAMPF); _play("idle")
func _plane() -> void:
	match hp:
		5: _plan = ["kissen3", "welle", "kissen3", "klatsch", "welle2"]
		4: _plan = ["welle", "kissen2", "klatsch", "kissen3", "sturm", "halb", "kissen2", "klatsch"]
		3: _plan = ["klatsch", "halb", "kissen3", "sturm", "welle2", "kissen2", "klatsch2", "halb"]
		2: _plan = ["klatsch", "halb", "kissen3"]
		_: _plan = ["klatsch2", "halb", "kissen4"]
	_pause = 0.7
func _kampf(dt: float, p: Nilo) -> void:
	if stufe() == 2 and not _lampen.is_empty() and _lampen.all(func(l: Wachlampe) -> bool: return not l.an and l._fall >= 1.0): _wird_muede(); return
	if hp == 1 and _plan.is_empty() and not _lampen.is_empty():
		if _lampen.all(func(l: Wachlampe) -> bool: return not l.an and l._fall >= 1.0): _wird_muede(); return
		_plan = ["klatsch", "kissen2", "halb", "kissen3"]
	_pause -= dt
	if _pause > 0.0 or not auf_bett(p.global_position): return
	if _plan.is_empty():
		if stufe() == 2: _plane(); return
		_wird_muede(); return
	var was: String = _plan.pop_front(); _hoch += 1
	match was:
		"kissen2": _werfen(2); _pause = 1.9
		"kissen3": _werfen(3); _pause = 2.1
		"kissen4": _werfen(5); _pause = 2.3
		"welle": _welle([0]); _pause = 2.5
		"welle2": _welle([0, 0]); _pause = 3.1
		"halb": _welle([1 if p.global_position.x < home.x else 2]); _pause = 2.6
		"klatsch": _klatsch(p, 1); _pause = 2.1
		"klatsch2": _klatsch(p, 2); _pause = 2.6
		"sturm": _wind = 7.0; _wind_r = -1.0 if p.global_position.x < home.x else 1.0; Sfx.at("whoosh", kopf(), 0, 0.0, 0.6); _einmal("sturm", "Festhalten! Der Federsturm schiebt dich zur Seite.", 3.5); _pause = 0.8

# ---------------------------------------------------------------- Kissen
func _werfen(n: int) -> void:
	var r := _hoch % 2 == 0; _neu("wurf_R" if r else "wurf_L", 1.15, "idle"); Sfx.at("daunela_hau", kopf(), -3, 0.08)
	await get_tree().create_timer(0.66, false).timeout
	if not st in [K.KAMPF, K.TOBEN]: return
	var p := Game.player; var z := p.global_position + Vector3(p.velocity.x, 0, p.velocity.z) * 0.75; var von := home + SITZ + Vector3(-3.0 if r else 3.0, 6.0, 3.4)
	for i in n:
		var o := z if i == 0 else z + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(3.4, 6.2); _wirf(von, rand(o), 1.05 + 0.16 * i)
	Sfx.at("throw", von, 0, 0.05, 0.7)
func _wirf(von: Vector3, nach: Vector3, dauer: float) -> void:
	var k := Ent.glb("bettkissen%d" % (randi() % 3)); add_child(k); k.top_level = true; k.global_position = von; k.reset_physics_interpolation(); var m := MeshInstance3D.new(); m.mesh = _ring; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.albedo_color = Color(0.95, 0.12, 0.22, 0.95); m.material_override = mt; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); m.top_level = true; m.global_position = nach + Vector3.UP * 0.12; m.scale = Vector3(1.75, 0.35, 1.75); m.reset_physics_interpolation()
	_kissen.append({"n": k, "r": m, "von": von, "nach": nach, "t": 0.0, "d": dauer, "w": Vector3(randf_range(-3, 3), randf_range(-3, 3), randf_range(-3, 3)), "b": maxf(3.0, 9.0 - absf(von.y - home.y) * 0.5)})
func _kissen_lauf(dt: float, p: Nilo) -> void:
	for k: Dictionary in _kissen.duplicate():
		k.t += dt; var u := minf(1.0, float(k.t) / float(k.d)); var n: Node3D = k.n; var r: MeshInstance3D = k.r; var o: Vector3 = (k.von as Vector3).lerp(k.nach, u) + Vector3.UP * 4.0 * u * (1.0 - u) * float(k.b); n.global_position = o + Vector3.UP * 0.4; n.rotation += (k.w as Vector3) * dt; r.scale = Vector3(1.75, 0.35, 1.75) * (1.0 + 0.10 * sin(float(k.t) * 9.0))
		if u < 1.0: continue
		_kissen.erase(k); n.queue_free(); r.queue_free(); Fx.burst("daunen", k.nach + Vector3.UP * 0.4, 0.9); Sfx.at("kissen", k.nach, -1, 0.08, 0.8); var d := p.global_position - (k.nach as Vector3)
		if Vector2(d.x, d.z).length() < 1.75 and d.y < 1.3 and d.y > -1.0 and Game.state == Game.State.PLAY: p.hurt(k.nach, 7.0)

# ---------------------------------------------------------------- Wellen in der Decke
func _welle(arten: Array) -> void:
	_neu("welle", 1.0, "idle"); Sfx.at("daunela_hau", kopf(), -2, 0.08, 0.9)
	if arten[0] == 0: _einmal("welle", "Da rollt eine Welle durch die Decke. Spring drüber!", 3.5)
	else: _einmal("halb", "Die hohe Welle ist zum Drüberspringen zu hoch.\nLauf schnell auf die andere Seite!", 4.0)
	await get_tree().create_timer(0.95, false).timeout
	for a: int in arten:
		if st != K.KAMPF: return
		var w := Ent.glb("deckenwelle" if a == 0 else "deckenwelle_halb"); add_child(w); w.position = Vector3([0.0, -7.2, 7.2][a], 0.0, -2.0); w.scale.y = 0.1; w.reset_physics_interpolation(); _wellen.append({"n": w, "a": a, "z": -2.0}); Sfx.at("decke", home + Vector3(0, 1, -1), 2, 0.05, 1.0 if a == 0 else 0.8); Game.cam.shake(0.25)
		await get_tree().create_timer(0.78, false).timeout
func _wellen_lauf(dt: float, p: Nilo) -> void:
	for w: Dictionary in _wellen.duplicate():
		w.z += dt * (8.6 if w.a == 0 else 7.2); var z: float = w.z; var n: Node3D = w.n; var k := smoothstep(-2.2, 0.2, z) * (1.0 - smoothstep(14.6, 16.4, z)); n.position.z = z; n.scale.y = maxf(0.05, k); n.scale.z = 0.7 + 0.3 * k
		if z > 16.4: _wellen.erase(w); n.queue_free(); continue
		var q := p.global_position - home; var seite: bool = w.a == 0 or (w.a == 1 and q.x < 0.3) or (w.a == 2 and q.x > -0.3)
		if seite and k > 0.5 and absf(q.z - z) < (0.75 if w.a == 0 else 1.0) and q.y < (0.80 if w.a == 0 else 2.25) * k and q.y > -0.6 and Game.state == Game.State.PLAY: p.hurt(Vector3(p.global_position.x, home.y, home.z + z - 1.0), 9.0)

# ---------------------------------------------------------------- Haende, Sturm
func _klatsch(p: Nilo, wie_oft: int) -> void:
	for i in wie_oft:
		var r := (p.global_position.x < home.x) if i == 0 else (p.global_position.x >= home.x); _neu("klatsch_R" if r else "klatsch_L", 1.15, "idle"); Sfx.at("daunela_hau", kopf(), -3, 0.08, 1.1)
		await get_tree().create_timer(0.68, false).timeout
		if st != K.KAMPF: return
		var o := home + Vector3(-2.9 if r else 2.9, 0.1, -1.6); Sfx.at("slam", o, 2, 0.05, 0.9); Game.cam.shake(0.45); Game.buzz(40, 0.6); Fx.burst("daunen", o + Vector3(0, 0.6, 1.0), 1.0); Schallring.los(get_parent(), o, 19.0, 9.5, Color(1.0, 0.70, 0.85)); _einmal("ring", "Wenn sie aufs Bett haut, läuft ein Ring los. Spring drüber!", 3.5)
		await get_tree().create_timer(0.75, false).timeout
func _sturm_lauf(dt: float, p: Nilo) -> void:
	_wind = maxf(0.0, _wind - dt); _flocken.emitting = _wind > 0.0
	if _wind <= 0.0: return
	var k := smoothstep(0.0, 0.8, _wind) * smoothstep(0.0, 0.8, 7.0 - _wind); _flocken.position = Vector3(-13.0 * _wind_r, 3.5, 6.0); _flocken.direction = Vector3(_wind_r, 0, 0)
	if auf_bett(p.global_position): p.sog = Vector3(_wind_r * 3.9 * k * (0.75 + 0.25 * sin(_t * 2.2)), 0, 0)

# ---------------------------------------------------------------- Lampen
func _lampen_hin(n: int) -> void:
	for i in n:
		var l := Wachlampe.new(); l.dauer = 18.0 if hp == 4 else 21.0; l.position = home + (LAMPEN[i] if n == 4 else [Vector3(-10.5, 0, 8.0), Vector3(10.5, 0, 8.0)][i]); l.geaendert.connect(_gezaehlt)
		if hp == 3: l.wandert = _lampenweg.bind(i)
		_lampen.append(l); get_parent().add_child(l)
	_einmal("lampe%d" % n, "Die Lampen halten sie wach! Mach direkt daneben den Schirm auf,\ndann gehen sie eine Weile aus. Es müssen alle %s auf einmal aus sein." % ("vier" if n == 4 else "beiden"), 7.0); _lauf = 0.0
var _lauf := 0.0
## Rund um die Arena, alle mit demselben Abstand
func _lampenweg(i: int) -> Vector3:
	var b := 22.8; var h := 10.4; var s := fposmod(_lauf * 1.7 + i * (b + h) * 0.5, 2.0 * (b + h)); var o := Vector3(-b / 2, 0, 1.6)
	if s < b: o += Vector3(s, 0, 0)
	elif s < b + h: o += Vector3(b, 0, s - b)
	elif s < 2.0 * b + h: o += Vector3(b - (s - b - h), 0, h)
	else: o += Vector3(0, 0, h - (s - 2.0 * b - h))
	return home + o
func _gezaehlt() -> void:
	if st in [K.DEAD, K.SLEEP, K.HURT] or _lampen.is_empty(): return
	var aus := _lampen.filter(func(l: Wachlampe) -> bool: return not l.an).size(); if aus > 0: Game.hud.zaehler(aus, _lampen.size())

# ---------------------------------------------------------------- Wutanfall
const HUPF := 1.2
## Ganz zum Schluss laufen noch zwei Lampen mit; wer es beim ersten Mal nicht schafft, findet sie wieder an
func _lampen_an() -> void:
	if hp != 1: return
	if _lampen.is_empty(): _lampen_hin(2)
	else: for l in _lampen: l.schalte(true)
func _toben(p: Nilo) -> void:
	var soll := 9 if hart() else 7; var n := int(_t / HUPF)
	if n > _n:
		_n = n; Sfx.at("matratze", home + SITZ, 2, 0.06); Game.cam.shake(0.45); Game.buzz(40, 0.5); Fx.burst("daunen", home + SITZ + Vector3(0, 1.0, 4.0), 1.0); _einmal("toben", "Sie hüpft auf dem Bett herum, und alles fliegt mit!\nPass auf die Kissen auf, die von oben fallen.", 5.0)
		if p.is_on_floor() and auf_bett(p.global_position) and not p._dead: p.bounce(3.1, "spring")
		if n % 3 == 1: Sfx.at("daunela_wut", kopf(), -2, 0.06)
		var z := p.global_position + Vector3(p.velocity.x, 0, p.velocity.z) * 0.9
		for i in (4 if hart() else 3):
			var o := rand(z if i == 0 else z + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(3.2, 7.0)); _wirf(o + Vector3(0, 15.0, 0), o, 1.25 + 0.12 * i); _kissen[-1].b = 0.0
	if _n >= soll and _t > soll * HUPF + 0.1:
		_plane(); _zu(K.KAMPF); _play("idle"); _pause = 1.0; _lampen_an()

# ---------------------------------------------------------------- Muede
func _wird_muede() -> void:
	_zu(K.MUEDE); _dreh = 2.15 if hart() else 3.03; _wind = 0.0; _plan.clear(); _neu("gaehn", 1.0, "gaehn"); Sfx.at("daunela_gaehn", kopf(), 3, 0.03); _stufen_an(true); wach_noch = MUEDE_SEK if _lampen.is_empty() else 99.0
	if not _erklaert.has("gaehn") or _fehlt >= 2: _erklaert["gaehn"] = true; _fehlt = 0; _sag("Sie gähnt! Lauf nah zu ihr hin und mach es dunkel: {gadget}\nSolange es Nacht ist, schläft sie.", 5.0)
	else: _ruf(["Uaaah ... Ich bin gar nicht müde!", "Das war kein Gähnen! Ich hab nur Luft geholt!", "Ich mach nur kurz die Augen zu."][randi() % 3])
func _muede(p: Nilo) -> void:
	if fmod(_t, 2.6) < 0.02 and _t > 0.5: _neu("gaehn", 1.0, "gaehn"); Sfx.at("daunela_gaehn", kopf(), 2, 0.05)
	var d := p.global_position - (home + SITZ)
	if _t > 0.5 and p.schirm.offen and Nacht.r > 6.0 and Vector2(d.x, d.z).length() < WEIT: _schlaf_ein(); return
	if not _lampen.is_empty():
		if _lampen.any(func(l: Wachlampe) -> bool: return l.an): _verpasst()
	elif _t > MUEDE_SEK: _verpasst()
func _verpasst() -> void: _fehlt += 1; _ruf("Seht ihr? Hellwach!"); _stufen_an(false); _plane(); _zu(K.KAMPF); _neu("wach", 1.0, "idle"); _pause = 1.2
func _schlaf_ein() -> void:
	_zu(K.NICK); _neu("nick", 1.0, "schlaf"); Sfx.at("daunela_schnarch", kopf(), 0, 0.04); _krone.disabled = false; for l in _lampen: l.haelt = true
	for k: Dictionary in _kissen: (k.n as Node).queue_free(); (k.r as Node).queue_free()
	_kissen.clear(); _einmal("nick", "Sie ist eingenickt! Schnell über die Sterne nach oben\nund auf die Glühbirne in ihrer Krone stampfen.", 5.0)
	if stufe() == 3: for i in (2 if hart() else 1): var a := Albtraeumchen.new(); a.tempo = 2.5; a.weit = 30.0; a.position = home + Vector3([-9.0, 9.0][i], 3.0, 10.0); get_parent().add_child(a); _traeume.append(a)
func _nick(p: Nilo) -> void:
	if fmod(_t, 3.0) < 0.02 and _t > 1.0: Sfx.at("daunela_schnarch", kopf(), 0, 0.04)
	if p.is_on_floor() and _drauf(p) and _t > 1.0: _einmal("stampf", "Jetzt spring hoch und drück in der Luft {pound}!", 3.0)
	var d := p.global_position - (home + SITZ); if not p.schirm.offen or Vector2(d.x, d.z).length() > WEIT + 3.0: _wacht_auf(p)
func _wacht_auf(p: Nilo) -> void:
	_krone.disabled = true; _stufen_an(false); _traeume_weg(); for l in _lampen: l.haelt = false; l._aus = 0.0
	_zu(K.AUF); _neu("wach", 1.0, "idle"); Sfx.at("daunela_wut", kopf(), 1, 0.05); Game.cam.shake(0.3); _ruf(["Wer hat das Licht ausgemacht?", "Ich hab nicht geschlafen! Ich hab nur nachgedacht!", "Huch! Ich war die ganze Zeit wach!"][randi() % 3]); var w := p.global_position - home - Vector3(0, 0, -4)
	if w.y > 1.0 or Vector2(w.x, w.z).length() < 4.0: p.velocity += Vector3(signf(w.x) * 3.0, 3.0, 7.0); p._lock_air = 0.25
func _stufen_an(ja: bool) -> void:
	for s in _stufen:
		s.gruppe_an = ja
		if s.is_node_ready(): s._apply()
func _drauf(p: Nilo) -> bool: var d := p.global_position - (home + KRONE + Vector3.UP * 0.45); return absf(d.y) < 0.7 and Vector2(d.x, d.z).length() < 1.8

# ---------------------------------------------------------------- Treffer
func hit(kind: String, by: Node3D) -> void:
	if st in [K.DEAD, K.SLEEP, K.WAKE, K.HURT]: return
	if kind == "pound" and by is Nilo:
		if st == K.NICK and _drauf(by as Nilo): _treffer()
		return
	if kind in ["funke", "kugel", "hand"] and st != K.NICK: _einmal("zaeh", "Das merkt sie nicht mal. Du musst warten, bis sie einnickt.", 4.0)
func _treffer() -> void:
	hp -= 1; _krone.disabled = true; _stufen_an(false); _traeume_weg(); _raeum(); _zu(K.HURT); _neu("treffer", 1.0, "idle"); Fx.hitstop(0.13); Game.cam.shake(0.7); Game.buzz(120, 1.0); Sfx.play("stomp"); Sfx.at("daunela_autsch", kopf(), 3); Game.hud.boss(true, hp, NAME_, HP); Game.hint.emit(""); Fx.burst("glow", home + KRONE + Vector3.UP * 0.6, 1.6); Fx.burst("daunen", home + KRONE, 1.4)
	var p := Game.player; p.schirm.zu(); p.bounce(2.6, "bounce", "jump2"); p.velocity += Vector3(0, 0, 8.5); p._lock_air = 0.3
	if hp > 0: Coin.spill(get_parent(), home + Vector3(0, 3.0, 2.0), 3, home.y)
func _schmerz() -> void:
	if _n == 0 and _t > 0.9:
		_n = 1
		if hp <= 0: _aus(); return
		if not hart(): Game.player.heal(1); Fx.burst("glow", Game.player.global_position + Vector3.UP, 1.2); Sfx.play("light_on", -6)
		_play("wut"); Sfx.at("daunela_wut", kopf(), 2); _ruf({4: "Licht an! Jetzt bleib ich erst recht wach!", 3: "Dann laufen die Lampen eben weg! Ätsch!", 2: "So! Jetzt ist aber Schluss mit lustig!", 1: "Ich geh nicht ins Bett! Ich bin doch schon drin!"}[hp])
	if _n == 1 and _t > 2.3: _los()
func _traeume_weg() -> void:
	for a in _traeume: if is_instance_valid(a): a.queue_free()
	_traeume.clear()
func _raeum() -> void:
	for k: Dictionary in _kissen: (k.n as Node).queue_free(); (k.r as Node).queue_free()
	for w: Dictionary in _wellen: (w.n as Node).queue_free()
	for l in _lampen: if is_instance_valid(l): Fx.burst("daunen", l.global_position + Vector3.UP, 0.8); l.queue_free()
	_kissen.clear(); _wellen.clear(); _lampen.clear(); _plan.clear(); _wind = 0.0; _krone.disabled = true; _stufen_an(false); _traeume_weg()
	for r in get_parent().get_children(): if r is Schallring: r.queue_free()
func _aus() -> void:
	Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music("", 0.6); _raeum(); st = K.DEAD; remove_from_group("hittable"); _play("gaehn"); await get_tree().create_timer(0.9, false).timeout; Coin.spill(get_parent(), home + Vector3(0, 3.0, 3.0), 16, home.y); beaten.emit()
func _reset() -> void:
	_raeum(); st = K.SLEEP; if _tot: hp = [0, 2, 2, 4, 4, 5][hp]
	_tot = false; _weg_t = 0.0; _neu("idle"); Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music(Game.level.lied)
