class_name Raketenabend
extends Buehne
## Die Ketten haengen voll genug: Der Strahl trifft die Insel des Lichts, und der Leuchtturm verraet, was er in Wirklichkeit ist.
const WEIT := 600.0                                        ## so weit ist es von der Lampe bis zur Spitze der Insel
var r: Turmrakete
var insel: Lichtinsel
var _stab: MeshInstance3D
var _stab_m: ShaderMaterial
var _raumort := Level.TOWER + Vector3(0, -12, 0)
var _tuer: Node3D
var _hebel: Node3D
var _lampen: Array[OmniLight3D] = []

static func richtung() -> Vector3: return Turmrakete.STERN.normalized()
func _bei(x: float, z: float) -> Vector3: return l.boden_an(Vector3(x, 15.2, z))
## Punkt im Steuerraum: das Pult steht bei +z, die Tuer bei -z
func _q(x: float, y: float, z: float) -> Vector3: return _raumort + Vector3(-x, y, -z)
func _zieh(f: Callable, a: float, b: float, sek: float, trans := Tween.TRANS_SINE, ease_ := Tween.EASE_IN_OUT) -> void: var t := create_tween(); _tw.append(t); t.tween_method(f, a, b, maxf(sek, 0.01)).set_trans(trans).set_ease(ease_)
func _spaeter(nach: float, f: Callable, a: float, b: float, sek: float, trans := Tween.TRANS_SINE, ease_ := Tween.EASE_IN_OUT) -> void: f.call(a); var t := create_tween(); _tw.append(t); t.tween_interval(nach); t.tween_method(f, a, b, sek).set_trans(trans).set_ease(ease_)
func _staub(n: int, rad: float, k := 2.4) -> void:
	for i in n: var a := i * TAU / n; Fx.burst("land" if i % 2 else "dust", Vector3(Level.TOWER.x + sin(a) * rad, 15.2, Level.TOWER.z + cos(a) * rad), k)

# ---------------------------------------------------------------- Aufbau
func _stab_setz(k: float) -> void:
	var a := Level.TOWER + Vector3.UP * 26.7; var d := richtung(); var lang := maxf(WEIT * k, 0.1); var x := d.cross(Vector3.RIGHT).normalized(); _stab.global_transform = Transform3D(Basis(x, -d * lang, x.cross(-d)), a + d * lang * 0.5)
func _hoch_oben() -> void:
	_stab = l._beam_mesh(0.9, 4.6, 1.0); _stab_m = ShaderMaterial.new(); _stab_m.shader = load("res://shaders/beam.gdshader"); _stab_m.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); _stab_m.set_shader_parameter("along", 0.35); _stab_m.set_shader_parameter("ende", 0.0); _stab_m.set_shader_parameter("scroll", -0.05); _stab_m.set_shader_parameter("power", 0.0); _stab.material_override = _stab_m; l.add_child(_stab); _da.append(_stab); _stab_setz(0.0)
	insel = Lichtinsel.new(); l.add_child(insel); _da.append(insel); insel.global_position = Level.TOWER + Vector3.UP * 26.7 + richtung() * WEIT + Vector3.UP * 54.0
	# Sterne, an denen der Strahl vorbeisaust
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var q := QuadMesh.new(); var mt: StandardMaterial3D = Fx._mat("p_glow", true); mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; mt.billboard_keep_scale = true; mt.disable_fog = true; mt.albedo_color = Color(1.0, 0.92, 0.78); q.material = mt; mm.mesh = q; mm.instance_count = 260; var z := RandomNumberGenerator.new(); z.seed = 9; var d := richtung(); var x := d.cross(Vector3.RIGHT).normalized(); var y := x.cross(d)
	for i in 260: var a := z.randf() * TAU; var w_ := z.randf_range(16.0, 90.0); mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * z.randf_range(0.5, 1.9)), Level.TOWER + d * z.randf_range(90.0, 560.0) + (x * cos(a) + y * sin(a)) * w_))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; l.add_child(mi); _da.append(mi)
	insel.setze(0, 0.0)
func _raum() -> void:
	var m := Ent.glb("steuerraum"); _tuer = Ent.glb("steuerraum_tuer"); _hebel = Ent.glb("starthebel")
	for n: Node3D in [m, _tuer, _hebel]: l.add_child(n); _da.append(n); n.global_position = _raumort; n.rotation.y = PI
	_hebel.global_position = _q(0, 1.17, 2.79); _hebel.rotation = Vector3(0.35, PI, 0)
	for q: Array in [[Vector3(0, 3.5, -0.2), Color(1.0, 0.82, 0.58), 0.0, 7.5], [Vector3(0, 2.1, 1.7), Color(1.0, 0.72, 0.42), 0.0, 4.0], [Vector3(0, 2.1, -5.6), Color(1.0, 0.75, 0.45), 2.2, 6.5]]:
		var o := _licht(_q(q[0].x, q[0].y, q[0].z), q[1], q[2], q[3]); o.shadow_enabled = Look.plus(); _lampen.append(o)
func _bommel() -> Node3D: return l.get_node_or_null("BommelDa") as Node3D
func _hops(hoch: float, sek: float) -> void:
	var b := _bommel(); if b == null: return
	var y0: float = l.boden_an(b.position).y; _zieh(func(k: float) -> void: b.position.y = y0 + sin(k * PI) * hoch, 0.0, 1.0, sek, Tween.TRANS_LINEAR)
func _ruck(von: float, nach: float, sek: float) -> void: _zieh(func(k: float) -> void: r.zittern = k, von, nach, sek)
func _schub(von: float, nach: float, sek: float) -> void: _zieh(func(k: float) -> void: r.schub = k, von, nach, sek)
func _flosse(i: int, sek := 0.55) -> void: snd("turm_klappe", -3, 1.0 - 0.05 * i); c.kick(0.35); _zieh(func(k: float) -> void: r.aus[i] = k, 0.0, 1.0, sek, Tween.TRANS_BACK, Tween.EASE_OUT)

# ---------------------------------------------------------------- Szene
func raketenabend(h: Vector3) -> void:
	await dip(1.0, 0.4)
	r = l.raketenteile(); l.mira_da.visible = false; l.besuch_da(false); l.look.mood("nacht"); Sfx.music("memory", 1.0); var t := Level.TOWER; h = _bei(-2.0, -130.5); _weg(t, 60.0); var d := t - h; d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP); var zu := atan2(d.x, d.z); var mh := _bei(h.x + s.x * 1.25, h.z + s.z * 1.25); var mitte := (h + mh) * 0.5
	p.stage(h, zu); p.play("idle", 0.0); ashore(mh, zu); act("idle", 1.0, 0.0, 0.0); p.funke.stage(h - s * 0.95 + Vector3.UP * 1.1, 5.0, true); _hoch_oben(); insel.visible = false
	c.shot(h - d * 7.0 - s * 0.4 + Vector3.UP * 0.75, t + Vector3.UP * 7.4, h - d * 6.2 - s * 0.2 + Vector3.UP * 0.75, t + Vector3.UP * 8.8, 12.5, 60, {"fill": 0.3}); Game.hud.black(0.0, 0.6); await w(1.0)
	await say("So viele Birnen hatte der Turm noch nie.", 0.4, "mira"); await say("Und was passiert jetzt?", 0.3); await say("Gar nichts. Jetzt ist es einfach nur schön.", 0.9, "mira")
	# Er brummt
	snd("turm_brumm", -2); _ruck(0.0, 0.7, 1.5); p.act("notice", 0.1); l.light(2.2, 2.4); c.shot(mitte + d * 4.7 - s * 0.5 + Vector3.UP * 1.25, mitte + Vector3.UP * 1.26, mitte + d * 4.2 - s * 0.35 + Vector3.UP * 1.25, mitte + Vector3.UP * 1.24, 5.6, 40, {"blur": 0.08, "fill": 0.7}); await w(0.5); await say("Mira? Brummt der immer so?", 0.2); await say("Nein. Das hat er noch nie gemacht.", 0.3, "mira")
	# Der Strahl kippt nach oben
	var la := t + Vector3.UP * 26.7; var hr := richtung(); Sfx.music("lichtinsel", 0.1); _zieh(func(k: float) -> void: l.quer = k, 1.0, 0.0, 0.5); _stab_m.set_shader_parameter("power", 0.9); snd("light_on", 0, 0.8); snd("whoosh", -3, 0.55); _zieh(_stab_setz, 0.0, 1.0, 3.4, Tween.TRANS_QUAD, Tween.EASE_IN)
	c.shot(la + Vector3(6.5, -1.4, 9.5), la + Vector3(0, 0.3, 0), la + Vector3(7.5, -2.4, 10.5), la + hr * 15.0, 2.5, 56, {"hand": 0.6}); c.kick(0.3); await w(2.5)
	# hinauf, an den Sternen vorbei
	var ii := insel.global_position; var sr := hr.cross(Vector3.UP).normalized(); insel.visible = true; l.look.mood("hoch"); c.shot(la + hr * 70.0 + sr * 15.0, la + hr * 190.0, la + hr * 430.0 + sr * 20.0, la + hr * 560.0, 3.3, 62, {"hand": 0.5}); snd("sternschnuppe", -6, 0.8); await w(3.3)
	# und da ist sie: erst nur ein dunkler Umriss, dann geht eine Lampe nach der anderen an
	_stab_setz(1.0); c.shot(ii + Vector3(78, -52, 74), ii + Vector3(0, -12, 0), ii + Vector3(62, -30, 66), ii + Vector3(0, 0, 0), 8.2, 52, {"hand": 0.5}); await w(1.0); snd("licht_welle", -2, 0.8); _zieh(func(k: float) -> void: insel.setze(6, k), 0.0, 1.0, 0.9); await w(0.7)
	for i in 6:
		_zieh(insel_an.bind(i), 0.0, 1.0, 0.6); snd("perle", -5, 0.75 + 0.08 * i); await w(0.48)
	snd("licht_welle", -3); for i in 4:
		_zieh(insel_an.bind(7 + i), 0.0, 1.0, 0.7)
	await w(2.6); c.shot(ii + Vector3(31, 11, 30), ii + Vector3(0, 15, 0), ii + Vector3(17, 13, 29), ii + Vector3(0, 20, 0), 4.6, 50, {"hand": 0.5}); await w(4.4)
	# unten am Turm
	l.look.mood("nacht"); r.stern_k = 1.0; r.stern_an(); var wl := _licht(mitte + d * 2.2 + Vector3.UP * 3.2, Color(1.0, 0.78, 0.48), 2.0, 8.0); p.act("lookup", 0.0); act("see", 1.0, 0.0, 0.0)
	var hk := mitte - d * 3.1 + Vector3.UP * 0.25; r.maehen(1.9, mitte - d * 2.2, true); c.shot(hk, hk + d * 7.66 + Vector3.UP * 5.6, hk + d * 0.3, hk + d * 7.5 + Vector3.UP * 6.4, 4.4, 76, {"fill": 0.3}); await w(1.0); await say("Mira! Da oben ist eine Insel!", 0.6)
	c.shot(mitte + d * 2.5 - s * 0.5 + Vector3.UP * 1.4, mh - s * 0.1 + Vector3.UP * 1.34, mitte + d * 2.25 - s * 0.4 + Vector3.UP * 1.42, mh - s * 0.1 + Vector3.UP * 1.35, 9.6, 45, {"blur": 0.10, "fill": 0.6}); act("meet", 1.0, 3.4, 0.35); await say("Die Insel des Lichts! Von der hat meine Oma immer erzählt.", 0.3, "mira"); await say("Ich dachte, die hat sie sich ausgedacht.", 0.5, "mira")
	r.nachwachsen(); _stab.visible = false; l.look.mood("hoch"); c.shot(ii + Vector3(-34, -62, 52), ii + Vector3(0, -40, 0), ii + Vector3(-30, -78, 46), ii + Vector3(0, -72, 0), 6.0, 50, {"hand": 0.5}); await w(0.6); insel.tropfen(); await say("Da kommt alles Licht her. Jede Sternschnuppe ist ein kleines Stück davon.", 0.4, "mira")
	# Da oben fehlt schon einiges
	c.shot(ii + Vector3(40, 17, 46), ii + Vector3(0, 19, 0), ii + Vector3(34, 19, 40), ii + Vector3(0, 20, 0), 6.4, 48, {"hand": 0.5}); await w(0.9)
	for i: int in [1, 4, 8, 3, 9]:
		_zieh(insel_an.bind(i), 1.0, 0.0, 0.9); snd("flameout", -9, 0.9 - 0.04 * i); await w(0.75)
	await say("Aber da gehen gerade welche aus!", 0.4); l.look.mood("nacht")
	_stab.visible = true; c.shot(mitte + d * 2.6 - s * 0.6 + Vector3.UP * 1.75, mh + Vector3.UP * 1.92, mitte + d * 2.3 - s * 0.5 + Vector3.UP * 1.78, mh + Vector3.UP * 1.94, 8.0, 36, {"blur": 0.10, "fill": 0.6}); mira.rotation.y = zu + 0.15; act("idle", 1.0, 0.0, 0.3); await say("Dann wird das Licht da oben weniger. Und wenn das letzte ausgeht, haben wir hier unten auch keins mehr.", 0.5, "mira")
	p.yaw = zu - 0.55; c.shot(h + d * 2.3 + s * 0.55 + Vector3.UP * 1.05, h + s * 0.12 + Vector3.UP * 0.95, h + d * 2.0 + s * 0.45 + Vector3.UP * 1.05, h + s * 0.1 + Vector3.UP * 0.96, 7.8, 40, {"blur": 0.11, "fill": 0.6}); p.act("win", 0.2); await say("Dann müssen wir da hoch! Mit dem Ballonboot!", 0.2); p.play("idle", 0.3); await say("So hoch kommt kein Ballon. So hoch kommt überhaupt nichts.", 0.5, "mira")
	# Er verraet sich
	Sfx.music("", 0.3); snd("turm_brumm", 1, 1.1); _ruck(0.7, 2.0, 0.8); wl.light_energy = 0.8; p.yaw = zu; mira.rotation.y = zu; c.kick(0.5)
	c.shot(t + Vector3(-5.5, 2.6, 25.0), t + Vector3(1.0, 6.4, 0), t + Vector3(-5.0, 2.3, 22.5), t + Vector3(1.0, 6.6, 0), 7.6, 58, {"hand": 1.3}); await w(0.9); snd("steinwand", 0); r.maehen(6.5); _staub(10, 6.2); _zieh(func(k: float) -> void: r.platte_k = k, 0.0, 1.0, 1.3); await w(1.3); snd("turm_klappe", -1, 0.8); c.kick(0.6); _zieh(func(k: float) -> void: r.schlitz_k = k, 0.0, 1.0, 0.25); _staub(8, 4.6, 1.6); await w(0.6); _hops(1.3, 0.5)
	for i: int in [0, 3, 2, 1]:
		_flosse(i); await w(0.5)
	await w(0.3); snd("triebwerk_hust", -2); _staub(12, 6.6, 3.2); _schub(0.0, 0.5, 0.08); await w(0.15); _schub(0.5, 0.0, 0.3); await w(0.8); _ruck(2.0, 0.0, 0.5); await say("Hmpf?!", 0.5, "bommel")
	c.shot(mitte + d * 4.7 - s * 0.5 + Vector3.UP * 1.25, mitte + Vector3.UP * 1.26, mitte + d * 4.0 - s * 0.35 + Vector3.UP * 1.25, mitte + Vector3.UP * 1.20, 8.0, 40, {"blur": 0.08, "fill": 0.6}); p.act("schreck", 0.1); await say("Mira? Seit wann hat unser Turm Flossen?", 0.3); act("meet", 1.0, 3.4, 0.35); await say("Ich wohne da seit vierzig Jahren drin. Das wüsste ich doch!", 0.5, "mira"); await dip(1.0, 0.5)
	await _steuerraum(); await _start(h); await _danach(h)
func insel_an(k: float, i: int) -> void: insel.setze(i, k)

## Hinter dem Kuechenregal geht es weiter
func _steuerraum() -> void:
	_raum(); l.look.mood("kammer"); Sfx.music("", 0.2); p.funke.stage(_q(0.55, 1.5, -5.0), 8.0, true); p.stage(_q(-0.25, 0.0, -5.0), PI); p.play("idle", 0.0); ashore(_q(0.45, 0.0, -5.6), PI); act("idle", 1.0, 0.0, 0.0)
	c.shot(_q(0.9, 1.35, 0.4), _q(0.0, 1.15, -4.2), _q(0.6, 1.3, -0.3), _q(0.0, 1.15, -4.2), 7.6, 46, {"fill": 0.0, "hand": 0.7}); Game.hud.black(0.0, 0.4); snd("steinwand", 0); await w(0.3); _zieh(func(k: float) -> void: _tuer.rotation.y = PI + k * 0.53, 0.0, 1.0, 2.3); await w(2.5); p.act("notice", 0.1); await say("Mira, hinter deinem Küchenregal ist noch ein Zimmer!", 0.3); await say("Ach, deshalb zieht es da immer so.", 0.4, "mira")
	snd("light_on", -2); _zieh(func(k: float) -> void: _lampen[0].light_energy = 2.3 * k; _lampen[1].light_energy = 1.5 * k, 0.0, 1.0, 0.7); Sfx.music("memory", 1.2); c.shot(_q(-1.5, 2.3, -3.1), _q(0.1, 1.15, 1.6), _q(-1.1, 2.0, -2.5), _q(0.2, 1.1, 2.0), 5.0, 62, {"hand": 0.6})
	p.stage(_q(0.0, 0.0, -3.9), PI); p.play("run", 0.05, 0.9); _lauf(p, _q(0.35, 0.0, 0.5), 1.3); p.funke.stage(_q(1.0, 1.9, 0.6), 4.0); snd("nilo_happy", -5); await w(1.3); p.act("win", 0.15); ashore(_q(0.1, 0.0, -3.6), PI); await say("Ui! Guck mal, die vielen Knöpfe!", 0.6)
	# Karte und Gemaelde
	ashore(_q(0.9, 0.0, 1.35), PI); act("idle", 1.0, 0.0, 0.0); p.stage(_q(-0.4, 0.0, 0.9), PI - 0.3); p.act("lookup", 0.0); p.funke.stage(_q(-1.3, 2.0, 1.2), 6.0, true); c.shot(_q(-0.15, 2.5, 1.3), _q(0.05, 2.72, 3.7), _q(0.1, 2.55, 1.6), _q(0.0, 2.72, 3.7), 5.0, 44, {"blur": 0.02, "hand": 0.5}); await w(0.5); await say("Da ist sie. Und die Linie da, die fängt bei unserem Haus an.", 0.5, "mira")
	c.shot(_q(1.5, 2.3, 0.7), _q(3.1, 2.55, 2.08), _q(1.7, 2.35, 0.85), _q(3.1, 2.55, 2.08), 3.4, 44, {"hand": 0.5, "fill": 0.9}); await say("Ist die schön. Und da will der Turm hin?", 0.4)
	p.stage(_q(-0.1, 0.0, -0.35), -PI / 2 + 0.55); p.play("idle", 0.0); mira.rotation.y = PI / 2 + 0.25; c.shot(_q(-0.66, 1.24, 1.98), _q(0.40, 1.30, 1.36), _q(-0.58, 1.24, 1.93), _q(0.40, 1.31, 1.36), 4.6, 54, {"blur": 0.10, "fill": 0.6, "hand": 0.6}); act("meet", 1.0, 3.4, 0.0); await say("Nilo, das ist gar kein Leuchtturm. Das ist eine Rakete!", 0.5, "mira")
	p.stage(_q(-0.1, 0.0, 0.5), PI / 2 - 0.5); p.play("idle", 0.0); c.shot(_q(1.3, 1.2, -0.9), _q(-0.1, 0.98, 0.5), _q(1.1, 1.15, -0.7), _q(-0.1, 1.0, 0.5), 3.4, 40, {"blur": 0.10, "fill": 0.45, "hand": 0.6}); p.yaw = atan2(-1.0, 1.0); p.act("win", 0.1); await say("Wir wohnen in einer RAKETE?", 0.7)
	# Mira liest, Nilo ist schon auf dem Schemel
	ashore(_q(1.35, 0.0, 1.55), PI - 0.35); act("bend", 1.0, 0.0, 0.0); p.stage(_q(0.0, 0.37, 1.95), PI); p.play("idle", 0.0); p.funke.stage(_q(-0.9, 1.9, 1.3), 6.0, true); c.shot(_q(3.0, 1.75, -0.2), _q(1.1, 1.15, 1.7), _q(2.8, 1.7, -0.1), _q(0.9, 1.2, 1.8), 7.2, 46, {"blur": 0.06, "fill": 0.3, "hand": 0.6}); await w(0.3); await say("Warte, hier steht noch was. Erst voll tanken, dann starten.", 0.3, "mira"); await say("Und bis dahin auf keinen Fall den großen Hebel ...", 0.0, "mira")

## Zwoelf Meter hoch und wieder zurueck
func _start(_h: Vector3) -> void:
	var t := Level.TOWER; var g := _q(0.0, 0.37, 1.95); Sfx.music("rakete", 0.05); snd("hebel", 0); p.stage(g + Vector3.UP * 0.25, PI); p.act("haeng", 0.1); _spaeter(0.8, func(k: float) -> void: _hebel.rotation.x = lerpf(0.35, -0.95, k); p.global_position = g + Vector3.UP * (0.25 - 0.20 * k), 0.0, 1.0, 1.1, Tween.TRANS_QUAD, Tween.EASE_IN)
	c.shot(_q(1.0, 1.75, 0.9), _q(0.0, 1.45, 2.45), _q(0.95, 1.75, 1.1), _q(0.0, 1.35, 2.4), 3.0, 46, {"blur": 0.05, "fill": 0.3, "hand": 0.6}); await w(0.3); await say("Welchen Hebel?", 0.3)
	# Zuendung
	l.look.mood("nacht"); _ruck(0.0, 1.2, 1.5); snd("triebwerk", 0); _schub(0.25, 0.7, 1.2); r.hoehe = 0.02; c.shot(t + Vector3(10.5, 0.75, 12.5), t + Vector3(0, 3.4, 0), t + Vector3(12.5, 1.0, 14.5), t + Vector3(0, 4.2, 0), 2.4, 62, {"hand": 2.0}); for i in 4: _staub(8, 7.0 + i * 0.6, 3.0); c.kick(0.5); await w(0.6)
	var b := _bommel(); if b: c.shot(b.position + Vector3(2.4, 0.9, 5.4), b.position + Vector3(0, 1.6, -1.0), b.position + Vector3(2.9, 1.0, 6.2), b.position + Vector3(0, 2.0, -1.0), 2.2, 54, {"hand": 2.2, "fill": 0.4}); _hops(0.9, 0.4); c.kick(0.6)
	await w(0.5); _hops(0.9, 0.4); await say("Hmpf!", 0.1, "bommel")
	# Er hebt ab
	_schub(0.55, 1.0, 0.8); _ruck(1.2, 0.8, 1.0); _zieh(func(k: float) -> void: r.hoehe = k, 0.02, 13.0, 8.6, Tween.TRANS_SINE, Tween.EASE_IN_OUT); c.kick(0.8); c.shot(t + Vector3(3.5, 1.9, 23.0), t + Vector3(0, 7.0, 0), t + Vector3(1.5, 2.6, 31.0), t + Vector3(0, 14.5, 0), 4.2, 62, {"hand": 1.6}); await w(1.4); c.kick(0.5); await w(2.6)
	l.look.mood("kammer"); p.stage(g, PI + 0.9); p.act("freu_nass", 0.0); ashore(_q(1.25, 0.0, 1.0), PI - 1.2); act("meet", 1.0, 3.4, 0.0); _hebel.rotation.x = -0.95; c.shot(_q(0.3, 1.7, -1.7), _q(0.55, 1.35, 1.5), _q(0.4, 1.6, -1.4), _q(0.55, 1.35, 1.5), 4.6, 52, {"hand": 4.0, "fill": 0.3}); _wackeln(4.4); await say("Wir fliegen! Mira, wir fliegen!", 0.0); await say("Meine Tassen!", 0.2, "mira")
	l.look.mood("nacht"); c.shot(t + Vector3(7.5, 42.0, 9.5), t + Vector3(0, 22.0, 0), t + Vector3(9.5, 46.0, 12.0), t + Vector3(0, 26.0, 0), 2.4, 64, {"hand": 1.4}); await w(2.2)
	# und dann ist der Tank leer
	Sfx.music("", 0.1); _leise("triebwerk"); snd("triebwerk_hust", 1); c.shot(t + Vector3(13.5, 8.0, -23.5), t + Vector3(0, 19.0, 0), t + Vector3(12.0, 9.0, -21.0), t + Vector3(0, 19.0, 0), 4.4, 62, {"hand": 1.2})
	for q: Array in [[1.0, 0.42], [0.8, 0.30], [0.9, 0.78], [0.7, 0.28], [0.45, 0.5]]:
		_schub(float(q[0]), 0.05, float(q[1]) * 0.9); c.kick(0.3); await w(q[1])
	r.schub = 0.0; _ruck(0.8, 0.0, 0.3); _zieh(func(k: float) -> void: r.neig = Vector2(sin(k * TAU) * 0.035, -sin(k * TAU * 0.5) * 0.05), 0.0, 1.0, 1.1); await w(0.9)
	l.look.mood("kammer"); p.stage(g, PI + 0.9); p.act("schreck", 0.0); act("idle", 1.0, 0.0, 0.0); c.shot(_q(0.1, 1.6, -0.5), _q(0.45, 1.35, 1.6), _q(0.15, 1.6, -0.45), _q(0.45, 1.35, 1.6), 1.4, 50, {"fill": 0.35, "hand": 0.4}); await say("Oh-oh.", 0.0)
	l.look.mood("nacht"); r.neig = Vector2.ZERO; c.shot(t + Vector3(-3.0, 1.5, 20.0), t + Vector3(0.6, 13.0, 0), t + Vector3(-3.0, 1.5, 20.0), t + Vector3(0.6, 6.0, 0), 1.0, 66, {"hand": 1.0, "ease": "lin"}); _zieh(func(k: float) -> void: r.hoehe = k, 13.0, 0.0, 0.95, Tween.TRANS_QUAD, Tween.EASE_IN); snd("pfeif", -6, 0.7); await w(0.93)
	r.hoehe = 0.0; snd("turm_rumms", 2); c.kick(1.0); Game.buzz(300, 1.0); _staub(16, 6.6, 3.6); _staub(12, 9.0, 3.0); Fx.ring(Vector3(t.x, 15.2, t.z), 16.0, 0.7); l.light(0.0, 0.05); l.quer = 0.0; _hops(2.2, 0.75); _ruck(2.4, 0.0, 1.2); _zieh(func(k: float) -> void: r.neig = Vector2(0, sin(k * TAU * 2.0) * 0.03 * (1.0 - k)), 0.0, 1.0, 1.5); await w(1.7)
	# Die letzte Flosse
	var f: Node3D = r.flossen[Turmrakete.AB]; var y0: float = f.get_meta("y"); c.shot(t + Vector3(8.5, 3.4, -19.0), t + Vector3(1.0, 4.2, -3.5), t + Vector3(7.0, 2.6, -18.0), t + Vector3(-0.5, 2.2, -6.0), 3.6, 54, {"hand": 0.8, "fill": 0.3}); await w(0.5); snd("flosse_faellt", 2); _zieh(func(k: float) -> void: f.rotation.x = -(PI / 2 + 0.035) * k; f.set_meta("y", y0 + 0.34 * k), 0.0, 1.0, 1.25, Tween.TRANS_CUBIC, Tween.EASE_IN); await w(1.25)
	c.kick(0.7); for i in 5: Fx.burst("land", t + Vector3(3.5 - 1.5 * i, 0.2, -3.5 - 1.5 * i), 2.2)
	await w(1.2); if b: c.shot(b.position + Vector3(1.6, 1.0, 4.6), b.position + Vector3(0, 0.9, 0), b.position + Vector3(1.4, 1.0, 4.2), b.position + Vector3(0, 0.9, 0), 2.0, 46, {"blur": 0.06, "fill": 0.5}); Fx.burst("dust", b.position + Vector3.UP * 1.4, 2.0)
	await say("Hmpf.", 0.9, "bommel")
func _leise(n: String) -> void:
	for q: AudioStreamPlayer in Sfx._pool: if q.playing and q.stream == Sfx._s.get(n): var t := create_tween(); t.tween_property(q, "volume_db", -50.0, 0.25); t.tween_callback(q.stop)
func _wackeln(sek: float) -> void:
	var m0 := mira.position; var n0 := p.global_position; _zieh(func(k: float) -> void: var z := k * sek; mira.position = m0 + Vector3(sin(z * 7.0) * 0.03, absf(sin(z * 9.0)) * 0.05, 0); p.global_position = n0 + Vector3(sin(z * 8.0 + 1.0) * 0.02, absf(sin(z * 10.0)) * 0.04, 0), 0.0, 1.0, sek, Tween.TRANS_LINEAR)

func _danach(_h: Vector3) -> void:
	l.look.mood("kammer"); for i in 2: _lampen[i].light_energy = 0.0
	p.stage(_q(-0.45, 0.0, 0.7), 0.25); p.play("sit_floor", 0.0); p.funke.stage(_q(-1.2, 1.0, 0.7), 6.0, true); ashore(_q(0.75, 0.0, 1.45), PI - 0.1); act("bend", 1.0, 0.0, 0.0); c.shot(_q(-0.75, 1.35, -2.5), _q(0.1, 1.08, 0.9), _q(-0.65, 1.32, -2.2), _q(0.1, 1.08, 0.9), 11.5, 48, {"blur": 0.05, "fill": 0.3, "hand": 0.6}); await w(0.5); snd("light_on", -6, 0.9); _zieh(func(k: float) -> void: _lampen[0].light_energy = 1.9 * k; _lampen[1].light_energy = 1.3 * k, 0.0, 1.0, 0.5)
	await say("Der Tank ist leer. Der fährt mit Licht, steht hier. Mit ganz viel Licht.", 0.4, "mira"); await say("Aber wir sind geflogen!", 0.3); act("meet", 1.0, 3.4, 0.35); mira.rotation.y = PI / 2 - 0.85; await say("Ja. Und dann sind wir runtergefallen.", 0.8, "mira"); await dip(1.0, 0.6)
	# Am naechsten Abend wird gebaut
	_abbau(); _lampen.clear(); r.baustelle(); l.quer = 1.0; l.turmlicht(0.01); l.look.mood("abend"); Sfx.music("world", 1.2); var t := Level.TOWER
	for i in 3: snd("haemmern", -6); await w(0.34)
	var br := _bei(4.3, -136.9); var mp := _bei(2.9, -135.9); var np := _bei(1.5, -134.9); p.stage(np, 0.55); p.play("idle", 0.0); ashore(mp, atan2(br.x - mp.x, br.z - mp.z)); act("bend", 1.0, 0.0, 0.0); p.funke.stage(np + Vector3(-0.9, 1.3, 0.2), 5.0, true)
	c.shot(Vector3(-9.8, 17.1, -125.6), Vector3(-9.4, 16.9, -137.0), Vector3(-8.2, 18.3, -121.0), Vector3(-3.6, 20.0, -143.0), 5.6, 56, {"hand": 0.6}); Game.hud.black(0.0, 0.7); await w(1.6); for i in 4: snd("haemmern", -9); await w(0.42)
	await w(1.6)
	var v := Basis(Vector3.UP, 0.15); var bk := _bei(3.6, -131.2); var bz := (mp + np) * 0.5; c.shot(bk + Vector3.UP * 1.65, bz + Vector3(0.35, 1.25, 0), bk + Vector3(-0.1, 1.6, -0.4), bz + Vector3(0.35, 1.22, 0), 9.5, 50, {"blur": 0.04, "fill": 0.5}); await w(0.5); act("meet", 1.0, 3.4, 0.4); mira.rotation.y = atan2(np.x - mp.x, np.z - mp.z) + 0.25; await say("Eine Flosse ist ab, und der Tank ist leer. Das wird eine ganze Weile dauern.", 0.3, "mira"); p.act("win", 0.15); await say("Macht nichts! Ich halte den Hammer!", 0.5)
	# Ein letzter Blick hinauf
	l.look.mood("nacht", 2.6); var n := _bei(-2.0, -130.5); _weg(t, 60.0); var hin := t + richtung() * 200.0 - n; var hf := Vector3(hin.x, 0, hin.z).normalized(); var hs := hf.cross(Vector3.UP); p.stage(n, atan2(hf.x, hf.z)); p.act("lookup", 0.0); p.funke.stage(n + hs * 0.9 + Vector3.UP * 1.3, 5.0, true); mira.visible = false; r.stern_k = 1.0
	var nk := n - hf * 2.9 - hs * 0.35 + Vector3.UP * 0.25; r.maehen(1.9, n - hf * 2.0, true); c.shot(nk, nk + hf * 7.66 + Vector3.UP * 5.9, nk + hf * 0.3, nk + hf * 7.5 + Vector3.UP * 6.6, 6.4, 76, {"fill": 0.3}); await w(1.5); await say("Haltet noch ein bisschen durch da oben! Wir kommen!", 0.3); snd("bereit", -8, 0.9); _zieh(func(k: float) -> void: r.stern_k = 1.0 + sin(k * PI) * 1.3, 0.0, 1.0, 1.4); await w(1.6); await dip(1.0, 0.8); r.stern_k = 1.0; r.nachwachsen(); _abbau(); _heim()
