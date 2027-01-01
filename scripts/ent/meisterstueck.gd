class_name Meisterstueck
extends Node3D
## Oktavias schwerstes Stueck, erst nach dem Kampf. Fuenf Notenlinien quer durch den Saal: Die Toene kommen von rechts, Nilo steht am goldenen Strich.
## Auf die richtige Linie schwimmen und hupen, wenn der Ton den Strich beruehrt. Jeder Treffer klingt: zusammen ist es "Leuchte mir heim".
## Drei Strophen. Drei Patzer, und die Strophe faengt neu an. Schiefe Toene (die Noten) darf man nicht beruehren.
enum Z { RUHE, EIN, SPIEL, PATZER, FERTIG }
const SPB := 60.0 / 108.0
const STRICH := -7.0
const WEIT := 14.0
const LINIE0 := 4.6
const ABST := 1.55
const TAKTE := [[0, 16], [16, 32], [32, 64]]                     ## Strophen, in Schlaegen
const LIED := [[0, 74], [1.5, 76], [2, 78], [4, 76], [5.5, 74], [6, 73], [8, 74], [9, 78], [10, 81], [11.5, 79], [12, 79],
	[16, 78], [17.5, 79], [18, 81], [20, 76], [21, 78], [22, 79], [24, 78], [25.5, 76], [26, 74], [27, 71], [28, 73],
	[32, 78], [33, 81], [33.5, 83], [34, 83], [36, 81], [37.5, 78], [38, 76], [40, 79], [41, 81], [42, 83], [43, 86], [44, 81],
	[48, 79], [49.5, 78], [50, 76], [52, 78], [53.5, 76], [54, 74], [56, 71], [57, 74], [58, 76], [59, 78], [60, 76]]
const SCHIEF := [[14, 2], [30, 0], [35, 3], [39, 1], [46, 3], [51, 1], [55, 1], [62, 1]]      ## Schlag, Linie
const FENSTER := 0.20
const PATZER := 3
var z := Z.RUHE
var _t := 0.0
var _zeit := 0.0                        ## Sekunden im Lied, 0 = erster Schlag
var _str := 0
var _fehl := 0
var _ok := 0
var _stumm := 0                         ## so viele Strophen lang hat niemand gehupt
var _gehupt := false
var _wand: Node3D
var _toene: Array[Dictionary] = []      ## n Knoten, mt, b Schlag, l Linie, m Ton, st: 0 kommt, 1 getroffen, 2 vorbei
var _marke: Node3D
var _linien: Array[MeshInstance3D] = []
var _lm: Array[StandardMaterial3D] = []
var _strich: MeshInstance3D
var _sm: StandardMaterial3D
var _da := 0.0
var _musik: AudioStreamPlayer
var _kb: Transform3D
var _kz := 0.0
var _nah := false
var _lampe: OmniLight3D

static func linie(ton: int) -> int: var g := {71: 0, 73: 0, 74: 1, 76: 1, 78: 2, 79: 2, 81: 3, 83: 3, 86: 4}; return g[ton]
func _ready() -> void:
	add_to_group("laeuft"); add_to_group("hittable"); set_meta("kein_ziel", true); set_meta("dash_r", 2.2); _marke = Ent.glb("okt_marke"); add_child(_marke); _marke.position = Vector3(0, 0.0, 9.0); _wand = Node3D.new(); _wand.position = Vector3(0, LINIE0 + 2 * ABST, -5.0); add_child(_wand)
	for i in 5: var m := _stab(Vector3(1.5, LINIE0 + i * ABST, -4.2), 0.045, 29.0, Color(0.75, 0.90, 1.0)); _linien.append(m); m.rotation.z = PI * 0.5; _lm.append(m.material_override)
	_strich = _stab(Vector3(STRICH, LINIE0 + 2 * ABST, -4.15), 0.07, 5 * ABST + 0.6, Color(1.0, 0.75, 0.25)); _sm = _strich.material_override; _musik = AudioStreamPlayer.new(); _musik.volume_db = -6.0; add_child(_musik); _lampe = OmniLight3D.new(); _lampe.position = Vector3(STRICH - 1.0, LINIE0 + 2 * ABST, 0.5); _lampe.light_color = Color(1.0, 0.86, 0.6); _lampe.omni_range = 9.0; _lampe.light_energy = 0.0; _lampe.visible = false; add_child(_lampe); _bild(0.0)
	if ResourceLoader.exists("res://assets/audio/mus_meister.ogg"): _musik.stream = load("res://assets/audio/mus_meister.ogg")
func _stab(o: Vector3, r: float, l: float, f: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = l; c.radial_segments = 8; c.rings = 1; m.mesh = c; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = f; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.material_override = mt; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.position = o; add_child(m); return m
func laeuft() -> bool: return z in [Z.EIN, Z.SPIEL, Z.PATZER]
func mitte() -> Vector3: return to_global(Vector3(0, 0.7, 9.0))
func chef() -> Oktavia: return get_node_or_null("../Oktavia") as Oktavia
func bereit() -> bool: var o := chef(); return o != null and o.freund and not Game.erledigt(Game.world, "orgel2")
func hit(kind: String, _by: Node3D) -> void:
	if kind != "dash" or z != Z.RUHE or Game.state != Game.State.PLAY or not (chef() and chef().freund): return
	if Game.aufsatz != "hupe": Game.level.merk_text("meister_hupe"); return
	_los()
func _hoehe(l: int) -> float: return LINIE0 + l * ABST
func _los() -> void:
	z = Z.EIN; _t = 0.0; _str = 0; _ok = 0; _fehl = 0; _stumm = 0; var p := Game.player; Sfx.play("richtig", -4); Fx.burst("glow", mitte(), 1.2); Sfx.music("", 0.8); chef()._play("ruf"); Game.hud.black(1.0, 0.25); await get_tree().create_timer(0.3, false).timeout
	if z != Z.EIN or not is_inside_tree(): return
	p.teleport(to_global(Vector3(STRICH, _hoehe(1) - Schwimmen.MITTE, -3.55)), PI * 0.5); p.st = Nilo.S.SWIM; p.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING; p.velocity = Vector3.ZERO; p.schwimm.wand = _wand; _kz = 0.0; Game.cam.fest = _kamera; Game.hud.black(0.0, 0.35)
	if not p.hupe.gehupt.is_connected(_hup): p.hupe.gehupt.connect(_hup)
	Game.level.merk_text("meister_an"); chef()._play("spiel"); _strophe(0)
## Strophe vorbereiten: einen Takt vorher anfangen, damit man sich einhoeren kann
func _strophe(n: int) -> void:
	_str = n; _fehl = 0; _gehupt = false; z = Z.SPIEL; _t = 0.0; _zeit = (float(TAKTE[n][0]) - 4.0) * SPB; _weg(); _ok = 0
	for q: Array in LIED:
		if q[0] < TAKTE[n][0]: _ok += 1
		elif q[0] >= TAKTE[n][0]: _ton(q[0], linie(q[1]), q[1])
	for q: Array in SCHIEF: if q[0] >= TAKTE[n][0]: _ton(q[0], q[1], -1)
	if _musik.stream: _musik.volume_db = -6.0; _musik.play(_zeit + 4.0 * SPB)
	_hud()
func _ton(b: float, l: int, m: int) -> void:
	var n: Node3D; var mt: ShaderMaterial = null
	if m < 0:
		n = Ent.glb("note1"); n.scale = Vector3.ONE * 0.62; var h := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2.ONE * 3.9; h.mesh = qm; var hm := ShaderMaterial.new(); hm.shader = load("res://shaders/schein.gdshader"); hm.set_shader_parameter("farbe", Color(1.0, 0.10, 0.08)); hm.set_shader_parameter("k", 1.5); h.material_override = hm; h.position = Vector3(0, 0.9, -0.3)
		n.add_child(h); for q: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false): q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else: var q := MeshInstance3D.new(); q.mesh = Tonring.netz(); mt = Tonring.stoff(Oktavia.FARBEN[l]); q.material_override = mt; q.rotation.x = PI * 0.5; q.scale = Vector3.ONE * 0.36; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n = q
	n.visible = false; add_child(n); _toene.append({"n": n, "mt": mt, "b": b, "l": l, "m": m, "st": 0, "a": 0.0})
func _weg() -> void:
	for q in _toene: (q.n as Node).queue_free()
	_toene.clear()
func _hud() -> void: Game.hud.rennen("Strophe %d von 3" % (_str + 1), ("Patzer: %d von %d" % [_fehl, PATZER]) if _fehl > 0 else "Noch kein Patzer")
## Gehupt: trifft den naechsten Ton, der am Strich ist und auf Nilos Linie liegt
func _hup() -> void:
	if z != Z.SPIEL: return
	_gehupt = true; var y := to_local(Game.player.schwimm.mitte()).y; var best := {}; var d := 9.0
	for q in _toene:
		if q.st != 0 or q.m < 0: continue
		var r := absf(float(q.b) * SPB - _zeit); if r < FENSTER and absf(y - _hoehe(q.l)) < 0.95 and r < d: d = r; best = q
	if best.is_empty(): Sfx.play("leer", -14); return
	best.st = 1; best.a = 0.0; _ok += 1; Game.kalt["hupe"] = 0.0; Sfx.play("okt_ton", -2, 0.0, pow(2.0, (int(best.m) - 74) / 12.0)); Fx.burst("glow", (best.n as Node3D).global_position, 0.7); Game.buzz(30, 0.6); _lm[best.l].albedo_color = Color(1.0, 0.85, 0.4); _hud()
func _patzer(wo: Vector3, schief: bool) -> void:
	_fehl += 1; Sfx.play("schief" if schief else "ton_frueh", -3, 0.05); Game.cam.shake(0.15); Game.buzz(70, 0.8); Fx.burst("blubber", wo, 1.0); _hud(); chef()._neu("sorge", 1.0, "spiel") if _fehl < PATZER else null
	if _fehl >= PATZER: _raus()
func _raus() -> void:
	z = Z.PATZER; _t = 0.0; _stumm = 0 if _gehupt else _stumm + 1; if _musik.playing: create_tween().tween_property(_musik, "volume_db", -40.0, 0.4)
	Sfx.at("orgel_aus", chef().mund(), -4, 0.0, 1.3); Game.level.merk_text("meister_patzer"); for q in _toene: if q.st == 0: q.st = 2
	if _stumm >= 2: _ende(false)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	_t += dt
	if z == Z.RUHE:
		var da := bereit() and p.global_position.distance_to(mitte()) < 5.0 and Game.state == Game.State.PLAY
		if da and not _nah: Game.hint.emit("Oktavias Meisterstück: Stoß mit Schwung auf die Note! {pound}")
		elif _nah and not da: if Game.hud._note_raw.begins_with("Oktavias Meister"): Game.hint.emit("")
		_nah = da; return
	if not laeuft(): return
	if Game.state != Game.State.PLAY: return
	if z != Z.EIN and (p.schwimm.wand != _wand or p._dead): _ende(false); return
	if z == Z.EIN: return
	# Am Strich festhalten, hinauf und hinunter geht es frei
	var l := to_local(p.schwimm.mitte()); p.velocity.x = (STRICH - l.x) * 9.0; if l.y > _hoehe(4) + 1.0: p.velocity.y = minf(p.velocity.y, 0.0)
	if l.y < _hoehe(0) - 1.0: p.velocity.y = maxf(p.velocity.y, 0.0)
	if z == Z.PATZER:
		if _t > 1.6: _strophe(_str)
		return
	_zeit += dt
	if _musik.playing and not Game.level.fast: var m := _musik.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency() - 4.0 * SPB; if absf(m - _zeit) < 0.6: _zeit += (m - _zeit) * minf(1.0, dt * 4.0)
	for q in _toene:
		if q.st != 0: continue
		var r := float(q.b) * SPB - _zeit
		if q.m < 0:
			if r < -0.5: q.st = 3
			elif absf(r) < 0.10 and absf(l.y - _hoehe(q.l)) < 0.80:
				q.st = 2; (q.n as Node3D).visible = false; _patzer((q.n as Node3D).global_position, true)
				if z != Z.SPIEL: return
		elif r < -FENSTER - 0.02:
			q.st = 2; q.a = 0.0; _patzer((q.n as Node3D).global_position, false); if z != Z.SPIEL: return
	var b := _zeit / SPB
	if _str < 2 and b > float(TAKTE[_str][1]) - 0.4 and _toene.all(func(q: Dictionary) -> bool: return q.st != 0 or q.b >= TAKTE[_str][1]): _str += 1; _fehl = 0; _stumm = 0; _gehupt = false; Sfx.play("richtig", -8); chef()._neu("ruf", 1.2, "spiel"); _hud()
	elif _str == 2 and b > 63.4: _ende(true)
func _ende(ja: bool) -> void:
	z = Z.FERTIG if ja else Z.RUHE; _t = 0.0; var p := Game.player; if p.hupe.gehupt.is_connected(_hup): p.hupe.gehupt.disconnect(_hup)
	if p.schwimm.wand == _wand: p.schwimm.wand = null
	if Game.cam.fest == Callable(self, "_kamera"): Game.cam.fest = Callable(); Game.cam.snap(0.0); Game.cam.pitch = -0.22
	_weg(); Game.hud.rennen("", ""); var t := create_tween(); t.tween_property(_musik, "volume_db", -50.0, 1.2); t.tween_callback(_musik.stop); Sfx.music(Game.level.lied, 2.0)
	if ja: chef()._play("jubel"); Sfx.play("richtig", -2); Game.level.fertig("meisterstueck"); get_tree().create_timer(6.0, false).timeout.connect(func() -> void: z = Z.RUHE; chef()._play("stolz"))
	else: chef()._play("stolz"); Game.level.merk_text("meister_ab")
func _process(dt: float) -> void: _bild(dt)
func _bild(dt: float) -> void:
	_da = move_toward(_da, 1.0 if laeuft() and z != Z.EIN else 0.0, dt * 2.0); var s := exp(-fposmod(_zeit / SPB, 1.0) * 4.0) if z == Z.SPIEL else 0.0
	for i in 5: _lm[i].albedo_color = _lm[i].albedo_color.lerp(Color(0.70, 0.88, 1.0), minf(1.0, dt * 3.0)); _lm[i].albedo_color.a = _da * 0.62; _linien[i].visible = _da > 0.01; _linien[i].position.y = _hoehe(i) + 0.02 * sin(_zeit * 40.0 + i) * s
	_strich.visible = _da > 0.01; _sm.albedo_color = Color(1.0, 0.75 + 0.15 * s, 0.25 + 0.3 * s, _da * (0.65 + 0.35 * s)); _lampe.visible = _da > 0.01; _lampe.light_energy = _da * 3.2
	for q in _toene:
		var n: Node3D = q.n; var r := float(q.b) * SPB - _zeit
		if q.st == 0 or q.st == 3:
			var x := STRICH + r * (WEIT - STRICH) / (4.0 * SPB); n.visible = x < WEIT + 1.5 and x > STRICH - 8.0 and z == Z.SPIEL; n.position = Vector3(x, _hoehe(q.l) - (0.55 if q.m < 0 else 0.0), -3.55); var g := smoothstep(WEIT + 1.5, WEIT - 1.5, x)
			if q.m >= 0: n.scale = Vector3.ONE * 0.36 * maxf(0.05, g); (q.mt as ShaderMaterial).set_shader_parameter("reif", 1.0 if absf(r) < FENSTER else 0.0); (q.mt as ShaderMaterial).set_shader_parameter("weg", _zeit)
			else: n.scale = Vector3.ONE * 0.62 * maxf(0.05, g); n.rotation.z = 0.35 * sin(_zeit * 6.0 + float(q.b))
		elif q.st == 1:                                                    # getroffen: fliegt in einem Bogen zu Oktavia
			q.a += dt; var k := clampf(float(q.a) / 0.7, 0.0, 1.0); n.visible = k < 1.0; n.position = Vector3(STRICH, _hoehe(q.l), -3.55).lerp(Vector3(0, 9.5, -16.0), k * k) + Vector3.UP * 4.0 * k * (1.0 - k); n.scale = Vector3.ONE * 0.36 * (1.3 - 0.8 * k); (q.mt as ShaderMaterial).set_shader_parameter("reif", 1.0)
		else: q.a += dt; n.scale *= maxf(0.0, 1.0 - dt * 9.0); n.visible = n.visible and q.a < 0.4
func _kamera() -> Array:
	_kz = move_toward(_kz, 1.0, get_process_delta_time() * 0.4); var k := smoothstep(0.0, 1.0, _kz); return [to_global(Vector3(lerpf(4.0, 1.2, k), lerpf(10.0, 8.2, k), lerpf(18.0, 14.6, k))), to_global(Vector3(1.2, 7.5, -5.0)), 46.0]
