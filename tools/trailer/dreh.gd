extends "res://tests/bot.gd"
## Dreht die Einstellungen fuer den Trailer. Jede Einstellung ist eine Funktion, der erste Buchstabe sagt die Welt (i Insel, s Suesses Paradies, z Zirkus, c Bin-Bin-Insel).
## Gespeichert wird Bild fuer Bild als rohe RGB-Daten, dazu <name>.ton: Zeitpunkt, Datei, Lautstaerke und Tonhoehe jedes Geraeuschs. Aufruf ueber tools/trailer/dreh.sh
const NACH := 0.2                      ## so viel laenger als gebraucht, damit der Schnitt Luft hat
var out := ""
var tag := ""
var n := 0
var _f_: FileAccess
var _ton: FileAccess
var _ti := 0
var mass := ""
var c: Cine
var fahrt: Tween                       ## Nilo sitzt im fahrenden Boot
var s_: Node                           ## die Geschichte der Welt mit ihren Helfern

func _ready() -> void:
	Game.auto_quality = false; Game.no_save = true; var a := OS.get_cmdline_user_args(); out = a[1]
	Game.quality = int(OS.get_environment("Q")) if OS.has_environment("Q") else 2
	await _lade(a[0]); for t in a[0].split(","): tag = t; await _dreh()
	get_tree().quit()
func _lade(t: String) -> void:
	seed(7); var w: String = {"s": "suess", "z": "zirkus", "c": "cyber"}.get(t[0], "insel"); Game.world = w; Game.entry = "test"; Game.intro_done = not "i12" in t
	Game.n0l1 = w != "insel"; Game.aufsaetze.assign({"suess": ["kugeln"], "zirkus": ["kugeln", "hand"], "cyber": ["kugeln", "hand", "zeit"]}.get(w, [])); Game.aufsatz = {"suess": "kugeln", "zirkus": "hand", "cyber": "zeit"}.get(w, "")
	RenderingServer.render_loop_enabled = false
	l = (load(Game.WELTEN[w].scene) as PackedScene).instantiate(); add_child(l); p = l.player; s_ = l.story; c = s_.c; Game.hud.visible = false; Game.unverwundbar = true
	await bilder(6); Game.hud.black(0.0, 0.0); for q in l.find_children("*", "Area3D", true, false): if q is RoteMuenze: q.queue_free()
	if Game.n0l1: p.mit_n0l1(); p.n0l1.setze(Game.aufsatz)
	p.hand._marke.mesh = null; p.zeit._marke.mesh = null                 # keine Zielkreise im Film
	p.inv = 0.0; Game.hud.process_mode = Node.PROCESS_MODE_DISABLED; schal = p.find_children("*", "Scarf", true, false)[0]; _zeichne(false)
## Mehrere Einstellungen drehen nacheinander in derselben Welt
func _dreh() -> void:
	if fahrt: fahrt.kill(); l.ballons(false); l.boat.position = Vector3(0, -80, 0)
	seed(7); n = 0; _f_ = null; Engine.time_scale = 1.0; for q in ["jump", "aim", "gadget", "pound"]: Input.action_release(q)
	stop(); p.visual.visible = true; p.release(); p.glow_k = 1.0; p.funke.visible = true; p.st = Nilo.S.NORMAL; _ton = FileAccess.open(out + "/" + tag + ".ton", FileAccess.WRITE); await call(tag)
	if _f_: _f_.close()
	_ton.close(); print("DREH ", tag, " bilder=", n, " mass=", mass)
## Ohne Bild steht auch der Schal still: sein Netz neu hochzuladen kostet hier sonst so viel wie das Zeichnen selbst
var schal: Node
func _zeichne(an: bool) -> void: RenderingServer.render_loop_enabled = an; if schal: schal.set_process(an)
func bilder(k: int) -> void: for i in k: await get_tree().process_frame
func fps() -> int: return int(OS.get_environment("FPS"))
## vor: so viele Bilder werden gezeichnet, aber nicht gespeichert (Nebel und Licht muessen sich erst einschwingen). VOR=k zeichnet zur Vorschau nur jedes k-te Bild
func film(sek: float, vor := 10) -> void:
	var j := int(OS.get_environment("VOR")) if OS.has_environment("VOR") else 1; _zeichne(true)
	for i in (vor if j == 1 else mini(vor, 4)): await RenderingServer.frame_post_draw
	if _f_ == null: _f_ = FileAccess.open(out + "/" + tag + ".rgb", FileAccess.WRITE)
	_ti = Sfx._i; var t0 := Time.get_ticks_msec(); var k := roundi(sek * fps())
	for i in k:
		if i % j == 0:
			var tt := Time.get_ticks_msec(); _zeichne(true); await RenderingServer.frame_post_draw; if OS.has_environment("ZEIT"): print("  Bild ", i, " ", Time.get_ticks_msec() - tt, " seit Start ", Time.get_ticks_msec())
			var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); mass = "%dx%d" % [im.get_width(), im.get_height()]; _f_.store_buffer(im.get_data())
		else: _zeichne(false); await get_tree().process_frame
		while _ti != Sfx._i: var q: AudioStreamPlayer = Sfx._pool[_ti]; _ton.store_line("%.3f %s %.1f %.3f" % [n / float(fps()), q.stream.resource_path.get_file(), q.volume_db, q.pitch_scale]); _ti = (_ti + 1) % Sfx._pool.size()
		n += 1
	_zeichne(false); print("DREH ", tag, " ", k, " Bilder, je ", (Time.get_ticks_msec() - t0) / maxi(k, 1), " ms")
func warte(sek: float) -> void: await bilder(roundi(sek * fps()))
func szene() -> void: Game.state = Game.State.CUTSCENE; s_.mira.visible = false; for q in get_tree().get_nodes_in_group("hittable"): if q is Grummel: q.queue_free()
func spiel() -> void: Game.state = Game.State.PLAY; Game.set_device("pad"); p.funke.release()
## Muenzen, die der Kamera im Weg schweben
func _ohne_muenzen(o: Vector3, r: float) -> void: for q in l.find_children("*", "Area3D", true, false): if q is Coin and (q as Node3D).global_position.distance_to(o) < r: q.queue_free()
## Kamera, die Nilo begleitet: Orte sind relativ zu ihm
func mit(a: Vector3, la: Vector3, b: Vector3, lb: Vector3, sek: float, fv := 46.0, o := {}) -> void: o["on"] = p; c.shot(a, la, b, lb, sek, fv, o)

## Kamera suchen: WO="x,y,z>tx,ty,tz>fov;..." macht je ein Standbild, MOOD die Stimmung
func iwo() -> void: await _wo("insel")
func swo() -> void: await _wo("suess")
func zwo() -> void: _hell(); await _wo("zirkus")
func cwo() -> void: _strom(); await _wo("cyber")
func _wo(m: String) -> void:
	szene(); l.look.mood(OS.get_environment("MOOD") if OS.has_environment("MOOD") else m); if tag[0] == "i": l.zuhause(); l.mira_da.visible = false; l.kette2_an(true); l.kette3_an(true); l.light(1.0, 0.01)
	await warte(0.3); for q in OS.get_environment("WO").split(";"): var e := q.split(">"); var a := e[0].split_floats(","); var b := e[1].split_floats(","); c.shot(Vector3(a[0], a[1], a[2]), Vector3(b[0], b[1], b[2]), Vector3(a[0], a[1], a[2]), Vector3(b[0], b[1], b[2]), 1.0, float(e[2]), {"hand": 0.0}); await film(1.0 / fps(), 5)

# ---------------------------------------------------------------- Miras Inseln: Abend, die Lampe geht aus
func i01() -> void:
	szene(); l.look.mood("abend"); l.light(1.0, 0.01); p.visual.visible = false; p.funke.visible = false; await warte(0.5)
	c.shot(Vector3(6, 3.0, -246), Vector3(4, 17, -145), Vector3(34, 13.0, -214), Vector3(4, 23, -145), 5.1, 40, {"hand": 0.6, "ease": "io"}); await film(4.84 + NACH)
func i02() -> void:
	szene(); l.look.mood("abend"); l.light(1.0, 0.01); p.funke.visible = false; var a := 0.62; var m: Vector3 = s_.gal(a, 3.35); var t: Vector3 = s_.tang(a); var o: Vector3 = s_.out(a); p.stage(m, a + PI / 2); p.glow_k = 0.8; p.act("wound"); s_.ashore(m - t * 1.09, a + PI / 2); s_.mira.global_basis = Basis(Vector3.UP.cross(-t).normalized(), 0.13) * s_.mira.global_basis; s_.act("wind", 1.0, 0.0, 0.0); s_.clicks(1.42, 0.62, 7); await warte(1.0)
	c.shot(m + o * 2.7 + t * 0.9 + Vector3.UP * 2.05, m + Vector3.UP * 1.02 - t * 0.42, m + o * 2.2 + t * 0.35 + Vector3.UP * 1.95, m + Vector3.UP * 1.08 - t * 0.44, 3.8, 42, {"blur": 0.08}); await film(3.64 + NACH)
func i03() -> void:
	szene(); l.look.mood("abend"); l.light(1.0, 0.01); p.visual.visible = false; p.funke.visible = false; var b := Vector3(24, -0.34, -112); var by := 1.15; var f := Vector3(sin(by), 0, cos(by)); var bs := f.cross(Vector3.UP); s_.boat(b, by, true, true); l.lantern(0.8, 0.07); s_.act("row", 1.0, 0.0, 0.0)
	var bt := create_tween(); bt.tween_method(func(k: float) -> void: l.boat_at(b + f * k * 5.0, by), 0.0, 1.0, 7.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); await warte(0.6)
	c.shot(b - f * 4.4 - bs * 2.6 + Vector3.UP * 1.7, b + f * 1.0 + Vector3.UP * 1.5, b - f * 3.6 - bs * 2.4 + Vector3.UP * 1.85, b + f * 4.4 + Vector3.UP * 1.65, 4.0, 38, {"blur": 0.05, "hand": 1.4}); get_tree().create_timer(1.2).timeout.connect(func() -> void: s_.act("wave", 1.0, 0.0, 0.35)); await film(3.64 + NACH)
func i04() -> void:
	szene(); l.look.mood("nacht"); l.light(1.0, 0.01); p.visual.visible = false; p.funke.visible = false; await warte(0.5)
	var q := (Level.TOWER - Vector3(17, 0, -126)).normalized().cross(Vector3.UP) * -9.0; q.y = 0; c.shot(Vector3(17, 42.6, -126), Level.TOWER + Vector3(0, 26.2, 0) + q, Vector3(21, 41.0, -120), Level.TOWER + Vector3(0, 25.6, 0) + q, 5.1, 38, {"hand": 0.7}); _aus(0.55); await film(4.88 + NACH)
func _aus(ab: float) -> void:
	await warte(ab); for e: Array in [[0.30, 0.16], [0.9, 0.22], [0.12, 0.10], [0.6, 0.20], [0.08, 0.12], [0.35, 0.17], [0.0, 0.1]]: l.light(e[0], 0.05); Sfx.play("tick", -6, 0.0, 0.7); await warte(e[1])
	Sfx.play("flameout", -4, 0.0, 0.8)
func i05() -> void:
	szene(); l.look.mood("nacht"); p.stage(l.start, PI); p.stage(p.floor_point(), PI); p.act("sleep"); p.glow_k = 0.0; var h := p.global_position; l.lantern(0.0); var fk := p.funke; fk.stage(h + p.off(s_.KEY_LIE) + Vector3(0.1, 0.3, 0.1), 9.0, true); await warte(1.0); fk.stage(h + p.off(s_.KEY_LIE), 10.0); await warte(0.3)
	p.act("wound_lie", 0.05); s_.clicks(0.02, 0.5, 5); fk.spin(2.4); s_.glow(0.35, 2.0); c.shot(h + Vector3(2.3, 0.46, 1.1), h + Vector3(0, 0.42, -0.1), h + Vector3(1.9, 0.54, 0.8), h + Vector3(0, 0.46, -0.1), 2.1, 36, {"blur": 0.09, "fill": 0.35}); await film(1.9)
	fk.stage(h + Vector3(0.75, 1.0, -0.2), 4.0); p.act("wake", 0.05); s_.glow(1.0, 1.2); await warte(2.1); c.shot(h + Vector3(-1.05, 0.34, -1.85), h + Vector3(0.05, 0.38, -0.60), h + Vector3(-0.95, 0.46, -2.0), h + Vector3(0.0, 0.52, -0.55), 2.0, 38, {"blur": 0.12, "fill": 0.5}); await film(1.7 + NACH, 4)

# ---------------------------------------------------------------- Aufbruch
func i06() -> void:
	l.look.mood("insel"); await put(0.3, 2.0, 11.0); spiel(); mit(Vector3(-1.5, 0.75, 3.0), Vector3(0.6, 1.5, -4), Vector3(-1.1, 0.9, 2.6), Vector3(0.6, 1.9, -4), 2.3, 50, {"hand": 1.5}); go(0.5, -9.0, 0.3); await warte(0.35); await film(2.143 + NACH)
func i07() -> void:
	l.look.mood("insel"); await put(0.2, 2.2, -11.4); spiel(); mit(Vector3(4.6, 0.9, -1.6), Vector3(0, 0.7, -0.6), Vector3(4.0, 1.15, -2.4), Vector3(0, 0.75, -0.2), 2.3, 46); await warte(0.2); leap(-0.6, -19.6, true); await film(2.143 + NACH)
func i08() -> void:
	szene(); l.look.mood("insel"); l.light(0.0, 0.01); var a: Vector3 = Level.LIEGEPLATZ; a.y = -0.28; l.boat_at(a, PI / 2); var f := Vector3(1, 0, 0); var s := f.cross(Vector3.UP); fahrt = s_.im_boot(a + f * 26.0, a + f * 38.0, 6.0); p.funke.stage(a + f * 28.0 + Vector3.UP * 1.7, 4.0, true); await warte(1.0)
	c.shot(a + f * 37.5 - s * 8.0 + Vector3.UP * 1.3, a + f * 4.0 + s * 2.0 + Vector3.UP * 11.0, a + f * 41.5 - s * 8.6 + Vector3.UP * 1.6, a + f * 4.0 + s * 2.0 + Vector3.UP * 12.0, 2.3, 50, {"hand": 1.4}); await film(2.143 + NACH)
func s01() -> void:
	szene(); l.look.mood("suess"); var f := Vector3(0, 0, -1); var o := Vector3(9, -0.12, 176); p.play("sit", 0.0); fahrt = s_.im_boot(o, o + f * 40.0, 17.0); p.funke.stage(o + Vector3(0, 1.4, -1.5), 4.0, true); await warte(1.2); o += f * 2.8
	c.shot(o + Vector3(2.7, 1.75, 3.2), o + Vector3(-1.0, 1.6, -10), o + Vector3(2.3, 2.0, 0.2), o + Vector3(-2.4, 4.4, -40), 2.4, 44, {"blur": 0.02, "hand": 1.4}); await film(2.143 + NACH)

# ---------------------------------------------------------------- Suesses Paradies
func s02() -> void: szene(); l.look.mood("suess"); await warte(0.4); c.shot(Vector3(1.5, 3.4, 67), Vector3(0, 6, 30), Vector3(-5, 11.5, 56), Vector3(1, 11, 0), 3.5, 52, {"ease": "io"}); await film(3.215 + NACH)
func s03() -> void: l.look.mood("suess"); await put(-9, 6.0, 40.0); spiel(); go(5.5, 21.0, 0.4); await warte(0.35); mit(Vector3(-3.6, 1.0, 2.6), Vector3(0.8, 0.9, -0.8), Vector3(-2.6, 1.9, 4.4), Vector3(0.6, 1.5, -2.0), 2.4, 52, {"hand": 1.4}); await film(2.143 + NACH)
func s04() -> void:
	var k := l.get_node("Kanone") as Node3D; var o := k.global_position; await put(o.x, o.y + 4.4, o.z); spiel(); if k._t < 0.0: k._rein(p)
	c.shot(o + Vector3(-4.6, 1.6, 4.4), o + Vector3.UP * 3.0, o + Vector3(-4.0, 1.9, 4.0), o + Vector3.UP * 3.4, 1.0, 50); await warte(0.36); await film(0.40); mit(Vector3(-3.4, 1.8, 1.2), Vector3(0.6, 0.75, 0), Vector3(-3.0, 0.8, 2.6), Vector3(0.8, 0.45, 0), 1.9, 54, {"hand": 1.6}); await film(1.743 + NACH, 0)
func s05() -> void:
	szene(); var b := l.get_node("Beisser") as Grossbeisser; b._seen = true; var o := b.global_position; await put(o.x, o.y + 0.4, o.z + 6.0); szene(); b.set_physics_process(true); var d := Vector3.BACK; var s := d.cross(Vector3.UP); await warte(0.4); b.wake(); await warte(0.1)
	c.shot(o + d * 4.8 - s * 0.7 + Vector3.UP * 0.6, o + Vector3.UP * 2.1, o + d * 5.8 - s * 0.9 + Vector3.UP * 0.5, o + Vector3.UP * 2.2, 1.3, 46, {"ease": "out", "roll0": -3.0, "roll1": 2.0}); c.kick(0.9); Sfx.play("roar", 0.0, 0.0, 1.35); await film(1.072 + NACH)
func _beissen(art: int, hp: int) -> Grossbeisser:
	var b := l.get_node("Beisser") as Grossbeisser; b._seen = true; var o := b.global_position; await put(o.x + 1.0, o.y + 0.3, o.z + 6.6); spiel(); await warte(0.4); b.hp = hp; b._brille(b.stufe() == 2); b._plan.clear(); b._zu(art); return b
func s06() -> void:
	var b: Grossbeisser = await _beissen(9, 3); b._neu("alert", 0.8)
	b._yaw = 0.35; p.global_position = b.global_position + b.vorn() * 6.4 + Vector3.UP * 0.1; var o := b.global_position; var d := b.vorn(); var s := d.cross(Vector3.UP); p.yaw = atan2(-d.x, -d.z); _halte(b); await warte(0.75); print("  Beisser ", b.B.keys()[b.st], " ", b.global_position, " Nilo ", p.global_position)
	c.shot(o + d * 9.6 + s * 1.9 + Vector3.UP * 1.9, o + d * 2.6 + Vector3.UP * 1.5, o + d * 8.9 + s * 2.6 + Vector3.UP * 1.6, o + d * 2.8 + Vector3.UP * 1.5, 2.0, 54, {"hand": 1.8}); c.kick(0.3); await film(1.818 + NACH)
func _halte(b: Grossbeisser) -> void:
	var mein := tag; for i in 300:
		if tag != mein: return
		var d := p.global_position - b.global_position; d.y = 0; if d.length() > 6.3: stop()
		else: steer(p.global_position.x + d.x, p.global_position.z + d.z)
		await _f(1)
func s07() -> void:
	var w: Array = l.get_meta("wege").gelee_west; await put(w[0][0], w[0][1] + 0.1, w[0][2]); spiel(); _gelee(w); await _bis(func() -> bool: return p.global_position.x < w[1][0] - 1.5, 300)
	print("  Gelee ", w, " Nilo ", p.global_position); mit(Vector3(-4.4, 1.6, 3.8), Vector3(0.4, 0.2, 0), Vector3(-3.6, 0.6, 4.6), Vector3(0.4, 0.2, 0), 1.2, 54); await film(0.909 + NACH)
func _gelee(w: Array) -> void:
	var mein := tag
	for q in 90:
		steer(-76.4, -9.0); await _f(1); if p.global_position.x < -71.9: break
	press("jump"); for q in 16: steer(-76.4, -9.0); await _f(1)
	rel("jump"); var i := 1; for t in 900:
		if tag != mein: return
		var z: Array = w[i] if i < w.size() else [-113.8, 5.0, -6.0]; steer(z[0], z[2], clampf(Vector2(z[0] - p.global_position.x, z[2] - p.global_position.z).length() / 1.2, 0.0, 1.0)); var vy := p.velocity.y; await _f(1); if p.velocity.y > vy + 8.0 and i < w.size(): i += 1
func s08() -> void:
	var b: Grossbeisser = await _beissen(13, 1); b._kippt(); await warte(0.9); p.global_position = b.global_position + Vector3(0.0, 4.6, 0.2); p.velocity = Vector3.ZERO; await _f(2); print("  Beisser ", b.B.keys()[b.st], " ", b._t, " ", b._cur); var o := b.global_position; c.shot(o + Vector3(4.9, 1.0, 6.2), o + Vector3.UP * 2.8, o + Vector3(5.2, 1.0, 6.6), o + Vector3.UP * 1.6, 1.1, 50); press("pound"); await _f(2); rel("pound"); await film(0.909 + NACH, 2)

# ---------------------------------------------------------------- Zirkus Absurdio
func _hell(k := 14) -> void:
	Game.lights = {"zirkus": []}; for i in k: Game.lights.zirkus.append(Lichter.alle("zirkus")[i].id)
	l.stand(k, 0.0)
func z01() -> void: szene(); _hell(); await warte(1.0); c.shot(Vector3(3.6, 3.2, 85), Vector3(3.0, 8.4, 40), Vector3(2.4, 4.6, 71), Vector3(2.0, 10.4, 40), 3.5, 50, {"ease": "io"}); await film(3.215 + NACH)
func z02() -> void:
	_hell(); szene(); var m: Vector3 = s_.MITTE; l.fest_da = true; l.vorhang.auf(0.0); l.kasimir.set_physics_process(false); l.kasimir.global_position = m + Vector3(0, -60, 0); s_._publikum(); p.stage(m + Vector3(13, 0.92, 7), 0.0); p.visual.visible = false; p.funke.visible = false
	var f: Volk = l.get_node("Firlefanz"); f.set_process(false); f.global_position = m + Vector3(0.6, 0, 0.6); f._m.rotation.y = 0.2; f.play("jubel"); var pf: Array[Node3D] = []; for i in 5: pf.append(s_._gast("pferd", m, 0.0, 1.15))
	var mi: Node3D = s_._gast("volk6", m, 0.0, 0.95, "wave"); s_._dunkel(false); s_._licht(m + Vector3.UP * 0.5, 34.0, 10.0); var los := create_tween(); los.tween_method(s_._reiten.bind(pf, mi), 0.0, 9.0, 9.0); s_._alle("jubel"); s_._konfetti(3); await warte(1.0); s_._konfetti(2)
	c.shot(m + Vector3(5.6, 4.2, 9.6), m + Vector3(0, 1.4, 0), m + Vector3(1.6, 2.2, 8.4), m + Vector3(0, 1.9, -1), 2.4, 50); await film(2.143 + NACH)
func z03() -> void:
	_hell(); var w: Array = l.get_meta("ringe")["trapez1"]; p.inv = 0.0; _ringe("trapez1", w); await _bis(func() -> bool: return p.st == Nilo.S.ZUG or p.global_position.y > w[0].y + 1.2, 600)
	spiel(); mit(Vector3(4.6, 0.4, 4.4), Vector3(0.4, 1.0, -0.6), Vector3(5.0, 1.0, 3.4), Vector3(0.6, 0.9, -0.6), 2.4, 52, {"hand": 1.5}); await film(2.143 + NACH)
func _kas() -> Kasimir:
	_hell(); l.vorhang.auf(0.0); var b: Kasimir = l.kasimir; b._seen = true; var o := b.home; await put(o.x, o.y + 0.3, o.z + 8.0); return b
func z04() -> void:
	var b := await _kas(); szene(); b._raeum(); b._zu(Kasimir.K.SLEEP); b._neu("zu"); var o := b.global_position; var d := Vector3.BACK; var s := d.cross(Vector3.UP); b._yaw = 0.0; b._m.rotation.y = 0.0; p.stage(o + d * 7.4, PI); s_._licht(o + Vector3.UP * 5.6, 16.0, 11.0, true, s_.SEITLICH); await warte(0.6)
	c.shot(o + d * 9.0 - s * 1.6 + Vector3.UP * 1.0, o + Vector3.UP * 2.0, o + d * 11.0 - s * 2.0 + Vector3.UP * 1.0, o + Vector3.UP * 4.6, 0.95, 56, {"ease": "out", "roll0": -3.0, "roll1": 1.0}); b.wake(); Sfx.play("lach", 2); c.kick(1.0); p.act("schreck", 0.05); await film(1.072 + NACH, 2)
func z05() -> void:
	var b := await _kas(); spiel(); var o := b.home; b._weiter(); _tanzt(o); s_._licht(o + Vector3.UP * 4.6, 16.0, 9.0, true, s_.SEITLICH); await warte(1.15)
	c.shot(o + Vector3(-3.6, 1.3, 11.6), o + Vector3(0, 3.5, 0), o + Vector3(-1.4, 1.5, 12.6), o + Vector3(0, 3.6, 0), 2.0, 54, {"hand": 1.6}); await film(1.818 + NACH)
## Vor dem Boss hin und her laufen und ueber die Kugeln springen
func _tanzt(o: Vector3) -> void:
	var mein := tag; for i in 400:
		if tag != mein: return
		steer(o.x + (4.0 if i % 110 < 55 else -4.0), o.z + 7.0); if i % 50 == 20: press("jump")
		if i % 50 == 34: rel("jump")
		await _f(1)
func _rund(o: Vector3, r: float) -> void:
	var mein := tag; for i in 400:
		if tag != mein: return
		var a := atan2(p.global_position.x - o.x, p.global_position.z - o.z) + 0.35; steer(o.x + sin(a) * r, o.z + cos(a) * r); if i % 50 == 20: press("jump")
		if i % 50 == 34: rel("jump")
		await _f(1)
func z06() -> void:
	_hell(); var g: Node3D = l.rad.gondel(2); await put(g.global_position.x, g.global_position.y + 0.3, g.global_position.z); print("  Rad ", l.rad.global_position, " Gondeln ", range(6).map(func(i: int) -> Vector3: return l.rad.gondel(i).global_position.round())); await warte(0.4)
	spiel(); p.play("idle"); mit(Vector3(-4.2, 1.9, 4.6), Vector3(0.6, 0.5, 0), Vector3(-3.6, 1.5, 5.2), Vector3(0.8, 0.6, 0), 1.2, 60); await film(0.909 + NACH)
func z07() -> void:
	var b := await _kas(); spiel(); var o := b.home; stop(); b._zu(Kasimir.K.AUSHOL); b._neu("lach"); await _bis(func() -> bool: return b.st == Kasimir.K.FEST, 400)
	stop(); print("  Zustand ", Kasimir.K.keys()[b.st]); await warte(0.3); var d := (p.global_position - b.global_position); d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP); var q := b.global_position; _greif(b.nase); c.shot(q + d * 6.0 + s * 7.6 + Vector3.UP * 1.5, q + d * 2.6 + Vector3.UP * 2.6, q + d * 6.4 + s * 8.0 + Vector3.UP * 1.5, q + d * 2.8 + Vector3.UP * 2.5, 1.1, 56); await film(0.909 + NACH)

# ---------------------------------------------------------------- Bin-Bin-Insel
func _strom(k := 30) -> void: Game.lights["cyber"] = Lichter.alle("cyber").slice(0, k).map(func(i: Dictionary) -> String: return i.id); l.stand(k, 0.0)
func c01() -> void:
	szene(); _strom(); l.ballons(true); var o := Vector3(-34, 25, 216); var z := Vector3(-60, 13, 134); var f := (z - o).normalized(); fahrt = s_.im_boot(o, z, 21.0); p.funke.stage(o + f * 3.0 + Vector3.UP * 1.9, 3.0, true); await warte(1.0)
	c.shot(Vector3(28, 27, 44), Vector3(70, 21, 0), Vector3(50, 25, 50), Vector3(66, 27, -14), 3.5, 52, {"ease": "io"}); await film(3.215 + NACH)
func c02() -> void:
	_strom(); var b := l.get_node("Hochbahn") as Hochbahn; await _bis(func() -> bool: return b._steht > 4.0, 6000); var w := b._w[1]; await put(w.global_position.x, w.global_position.y + 3.1, w.global_position.z); spiel(); _aufdach(b); await _bis(func() -> bool: return b._steht <= 0.0, 900); await warte(1.6); print("  Nilo ", p.global_position, " Wagen ", w.global_position)
	mit(Vector3(-2.6, 1.3, 4.6), Vector3(0.6, 0.9, -4), Vector3(-2.2, 0.9, 4.0), Vector3(1.0, 1.4, -4), 2.4, 56, {"hand": 1.6}); await film(2.143 + NACH)
func _aufdach(b: Hochbahn) -> void:
	var mein := tag; for t in 1500:
		if tag != mein: return
		var w := b._w[1]; var d := steer(w.global_position.x, w.global_position.z, 0.6); if d < 0.5: stop()
		await _f(1)
func c03() -> void:
	szene(); _strom(); s_.eroeffnung(); await warte(1.0); Game.hud.black(0.0, 0.0); p.visual.visible = false; c.shot(Vector3(58, 6.4, 41), Vector3(65, 11, -10), Vector3(60.5, 8.2, 36), Vector3(65, 17, -14), 2.4, 56); await film(2.143 + NACH)
func c04() -> void:
	szene(); var b: Kopirr = l.kopirr; b._seen = true; b.set_physics_process(false); var o := b.home; b.global_position = o; b._yaw = 0.0; b._m.rotation.y = 0.0; p.stage(o + Vector3(0, 0, 7.4), PI); p.funke.stage(o + Vector3(-1.1, 1.5, 7.7), 5.0, true); await warte(0.3); b._neu("wurf", 1.0, "lach"); await warte(0.4)
	c.shot(o + Vector3(1.0, 1.7, 9.8), o + Vector3.UP * 1.8, o + Vector3(0.4, 2.4, 12.0), o + Vector3.UP * 1.6, 1.2, 46, {"ease": "out"}); _viele(o); await film(1.072 + NACH)
func _viele(o: Vector3) -> void:
	for i in 6: var q := o + Vector3([-3.6, 3.6, -6.6, 6.6, -9.2, 9.2][i], 0, [-0.6, -0.6, 0.6, 0.6, 2.4, 2.4][i]); s_._puff(q + Vector3.UP * 1.4, 1.5); s_._gast("kopirr", q, -q.x * 0.0, 0.8, "lach"); await warte(0.12)
func c05() -> void:
	_strom(); await put(47.4, 22.2, 29.0, PI); spiel(); go(46.4, 20.0, 0.2); press("jump"); await warte(0.45); mit(Vector3(1.6, -0.5, -3.4), Vector3(0, 0.7, 0), Vector3(-2.6, 0.1, -2.6), Vector3(0, 0.6, 0), 0.75, 48, {"ease": "lin"}); var t := create_tween().set_ignore_time_scale(true); Engine.time_scale = 0.3; await film(2.143 + NACH); t.kill(); Engine.time_scale = 1.0
func c06() -> void:
	_strom(); await put(58.6, 8.0, 30.0, PI); _ohne_muenzen(Vector3(58, 5, 20), 26.0); spiel(); go(57.6, -4.0, 0.4); await warte(0.5)
	mit(Vector3(-1.0, 0.7, -3.7), Vector3(0, 0.75, 0), Vector3(-0.7, 0.9, -3.2), Vector3(0, 0.75, 0), 1.2, 50, {"hand": 1.6}); await film(0.909 + NACH)
func _kop(hp: int) -> Kopirr: _strom(); l.fast = true; var k: Kopirr = l.kopirr; k._seen = true; k.hp = hp; await put(66, 60.1, -30, 0.0); spiel(); return k
func c07() -> void:
	var k := await _kop(4); await _bis(func() -> bool: return k.st == Kopirr.K.SCHLANGE and k._schl.size() > 6 and k._schl[6].n.visible, 1500)
	print("  Zustand ", Kopirr.K.keys()[k.st], " ", k._t, " ", k._schl.size()); var o := k.home; _rund(o, 9.0); await warte(0.5); var q := (k._schl[0].n as Node3D).global_position; var d := q - (k._schl[2].n as Node3D).global_position; d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP)
	c.shot(q + d * 10.5 + s * 5.6 + Vector3.UP * 2.4, q + d * 0.6 + Vector3.UP * 2.0, q + d * 9.6 + s * 5.4 + Vector3.UP * 1.7, q + d * 1.6 - s * 1.0 + Vector3.UP * 2.3, 2.0, 50, {"hand": 1.6}); await film(1.818 + NACH)
func c08() -> void:
	var k := await _kop(2); await warte(0.3); k._raeum(); k._vier_an(); await _bis(func() -> bool: return k.st == Kopirr.K.VIER and k._n == 1, 900)
	var o := k.global_position; var r := (k.home - o); r.y = 0; r = r.normalized(); await put(o.x + r.x * 4.0, o.y + 0.2, o.z + r.z * 4.0); await _zeit(o + Vector3.UP); print("  steht ", k._sb.steht, " ", o, " oben ", k._oben)
	p.global_position = o + Vector3.UP * (k._oben + 3.4); p.velocity = Vector3.ZERO; await _f(1); var s := r.cross(Vector3.UP); c.shot(o + r * 5.2 + s * 2.6 + Vector3.UP * 0.9, o + Vector3.UP * 3.2, o + r * 5.8 + s * 2.8 + Vector3.UP * 1.0, o + Vector3.UP * 2.3, 1.1, 62); press("pound"); await _f(2); rel("pound"); await film(0.909 + NACH, 2)

# ---------------------------------------------------------------- Sturm auf der Insel
func i10() -> void:
	l.look.mood("insel"); await put(19.4, 11.2, -82.0); spiel(); _wandauf(); await warte(0.7); mit(Vector3(1.2, 1.2, 5.6), Vector3(0, 0.6, 0), Vector3(0.6, -0.4, 5.2), Vector3(0, 0.9, 0), 1.1, 50); await film(0.909 + NACH)
func _wandauf() -> void:
	press("jump"); await _f(2); var side := -1.0
	for i in 420:
		steer(p.global_position.x + side * 3, -81.6); if p.st == Nilo.S.WALL: rel("jump"); await _f(2); press("jump"); await _f(1); side = -side; await _f(10)
		if p.global_position.y > 16.7: break
		await _f(1)
	rel("jump")
func i11() -> void:
	l.look.mood("insel"); await put(0.3, 2.0, 9.0); _ohne_muenzen(Vector3(0, 2, 0), 16.0); spiel(); go(0.5, -9.0, 0.3); await warte(0.56); mit(Vector3(1.5, 0.35, -3.9), Vector3(0, 0.8, 0), Vector3(0.9, 0.2, -3.3), Vector3(0, 0.9, 0), 1.1, 50, {"hand": 1.4}); _huepf(0.15); await film(0.909 + NACH)
func _huepf(ab: float) -> void: await warte(ab); press("jump"); await warte(0.5); rel("jump")
func i12() -> void:
	l.look.mood("insel"); await put(-5, 15.6, -127.0); spiel(); var b := l.get_node("Bommel") as Bommel; b._seen = true; b.wake(); await _bis(func() -> bool: return b.st == Bommel.B.AIR, 1200)
	var o := b.home; print("  Bommel ", o, " Nilo ", p.global_position, " ", Bommel.B.keys()[b.st]); _rund(o, 6.0); _ohne_muenzen(o, 14.0); c.shot(o + Vector3(-6.6, 1.5, 9.6), o + Vector3(0, 3.4, 0), o + Vector3(-5.0, 1.5, 10.2), o + Vector3(0, 1.8, 0), 2.0, 56, {"hand": 1.8}); await film(1.818 + NACH, 2)

# ---------------------------------------------------------------- Das Licht geht wieder an
func _oben() -> Array:
	szene(); l.look.mood("nacht"); l.light(0.0, 0.01); var a := 0.42; var m: Vector3 = s_.gal(a, 3.75); var o: Vector3 = s_.out(a); p.stage(m, a + PI); p.act("offer"); p.funke.stage(m - o * 0.44 + Vector3.UP * 0.62, 9.0, true); return [m, o, s_.tang(a), a]
func i13() -> void:
	var q := _oben(); var m: Vector3 = q[0]; var a: float = q[3]; await warte(1.4); c.shot(s_.gal(a + 0.24, 2.15, 0.95), m + Vector3.UP * 0.88, s_.gal(a + 0.08, 2.35, 0.98), m + Vector3.UP * 0.92, 3.6, 46, {"blur": 0.12, "fill": 0.25}); await film(3.333 + NACH)
func i14() -> void:
	var q := _oben(); var m: Vector3 = q[0]; var o: Vector3 = q[1]; var t: Vector3 = q[2]; var lamp := Level.TOWER + Vector3(0, 26.7, 0); await warte(1.4)
	c.shot(m + o * 0.1 - t * 1.9 + Vector3.UP * 0.55, m - o * 0.7 + Vector3.UP * 1.1, m - t * 2.2 + Vector3.UP * 0.5, lamp + Vector3.DOWN * 0.7 + o * 1.9, 2.7, 60, {"fill": 0.3}); _hinauf(lamp, o); await film(3.333 + NACH)
func _hinauf(lamp: Vector3, o: Vector3) -> void: await warte(0.6); Sfx.play("throw", -6); p.act("lookup", 0.25); p.funke.stage(lamp + o * 0.9, 2.2); await warte(1.9); p.funke.stage(lamp, 7.0)
func i15() -> void:
	szene(); l.look.mood("nacht"); l.zuhause(); l.mira_da.visible = false; l.kette2_an(true); l.kette3_an(true); l.light(0.0, 0.01); p.visual.visible = false; p.funke.visible = false; await warte(0.8); c.shot(Vector3(9, 41.5, -129), Level.TOWER + Vector3(0, 26.4, 0), Vector3(-62, 28, -94), Level.TOWER + Vector3(0, 15, 0), 8.6, 46, {"fov1": 42, "ease": "io"}); l.light(1.0, 0.9); Sfx.play("light_on"); await film(8.182 + NACH, 0)
func i16() -> void:
	szene(); l.look.mood("nacht"); l.light(1.0, 0.01); p.visual.visible = false; p.funke.visible = false; var bp := Vector3(74, -0.12, -172); var by := atan2(-78.0, 27.0); var f := Vector3(sin(by), 0, cos(by)); var s := f.cross(Vector3.UP); s_.boat(bp, by); l.lantern(1.0, 0.07); s_.act("idle", 1.0, 0.0, 0.0); var bt := create_tween(); bt.tween_method(func(k: float) -> void: l.boat_at(bp + f * k * 3.2, by), 0.0, 1.0, 8.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); await warte(0.8)
	c.shot(bp + f * 5.8 + s * 2.6 + Vector3.UP * 1.5, bp + f * 0.8 + Vector3.UP * 1.8, bp + f * 5.6 + s * 2.1 + Vector3.UP * 1.6, bp + f * 2.2 + Vector3.UP * 1.9, 5.8, 34, {"blur": 0.07, "hand": 1.6, "fill": 0.5}); _sieht(bp + f * 5.0 + Vector3.UP * 4.0 + s); await film(5.455 + NACH)
func _sieht(wo: Vector3) -> void: await warte(1.0); s_.act("see", 1.15, 0.0, 0.3); l.sweep(wo, 1.1)
func i17() -> void:
	szene(); l.look.mood("nacht"); l.light(1.0, 0.01); var ae := atan2(78.0, -27.0); var k0: Vector3 = s_.gal(ae, 3.70); var oe: Vector3 = s_.out(ae); var te: Vector3 = s_.tang(ae); l.seat(k0 - oe * 0.16, ae); p.stage(k0 + Vector3.UP * 0.36, ae); p.act("sit", 0.0); p.funke.stage(k0 - te * 0.62 + Vector3.UP * 1.0, 5.0, true); s_.boat(Vector3(56, -0.12, -168), atan2(-78.0, 27.0)); l.lantern(0.7); await warte(0.8)
	c.shot(k0 - oe * 1.25 + te * 1.35 + Vector3.UP * 1.45, k0 + oe * 30 - te * 10 + Vector3.UP * -5.0, k0 - oe * 1.05 + te * 1.15 + Vector3.UP * 1.42, k0 + oe * 30 - te * 9 + Vector3.UP * -5.4, 3.0, 44, {"fill": 0.4}); await film(2.727 + NACH)
func i18() -> void:
	szene(); l.look.mood("nacht"); l.zuhause(); l.mira_da.visible = false; l.kette2_an(true); l.kette3_an(true); l.light(1.0, 0.01); p.visual.visible = false; p.funke.visible = false; l.beat_time = -3.0; await warte(0.8); c.shot(Vector3(80, 21, -150), Vector3(-2, 31, -172), Vector3(90, 21, -150), Vector3(-2, 35, -178), 7.4, 42, {"hand": 0.5, "ease": "out"}); await film(6.6 + NACH)
