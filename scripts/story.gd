class_name Story
extends Regie
## Titel, Vorspann, Fundstuecke, Bommel, Finale, der Morgen danach und das Zuhause am Leuchtturm.

const KEY_LIE := Vector3(0, 0.74, -0.26)
const KEY_LOW := Vector3(0, 0.74, -0.46)
var ending_started := false
func gal(a: float, r: float, up := 0.0) -> Vector3: return Level.TOWER + Vector3(sin(a) * r, 24.25 + up, cos(a) * r)

# ---------------------------------------------------------------- Titel und Vorspann
func title() -> void:
	Game.state = Game.State.TITLE; p.stage(p.global_position, PI); p.act("sleep"); p.glow_k = 0.0; p.funke.visible = false; l.look.mood("abend"); l.light(1.0, 0.1); Sfx.music("title"); Game.hud.title(true); Game.hud.black(1.0, 0.0); Game.hud.black(0.0, 1.6)
	c.shot(Vector3(38, 25, -98), Vector3(13, 30, -145), Vector3(28, 33, -88), Vector3(13, 31, -145), 45.0, 42.0, {"hand": 0.6}); await get_tree().create_timer(0.8).timeout
	if not Game.has_save: await Game.hud.tapped; await _titel_weg(); await intro(); return
	var was: String = await Game.hud.gewaehlt; await _titel_weg()
	if was == "neu": Game.neu(); Game.player = null; get_tree().reload_current_scene(); return
	if Game.world != "insel": Game.travel(Game.world, "weiter"); return
	l.light(0.0, 0.01); weiter()
## Weiterspielen auf der Insel. Fehlt noch eine Szene mit Mira (beendet, bevor sie lief, oder ein aelterer Spielstand), kommt sie jetzt
func weiter() -> void:
	if Game.intro_done and ((Game.light_count("suess") >= Lichter.noetig("suess") and not Game.flags.has("zehn")) or (Game.flags.has("show") and not Game.flags.has("zirkus_fertig"))): heimkehr()
	else: landen("tag", "world")
func _titel_weg() -> void: Sfx.play("ui"); Game.hud.title(false); Game.hud.black(1.0, 0.7); await get_tree().create_timer(0.75).timeout
func von_vorn() -> void: Game.hud.black(1.0, 0.0); await get_tree().create_timer(0.3).timeout; await intro()

func intro() -> void:
	begin(); p.funke.visible = false; l.look.mood("abend"); l.light(1.0, 0.01); var home := l.start
	# Abend auf der Galerie: Mira zieht Nilo auf
	var a := 0.62; var n := gal(a, 3.35); var t := tang(a); var o := out(a); p.stage(n, a + PI / 2); p.glow_k = 0.8; p.act("wound"); ashore(n - t * 0.98, a + PI / 2); act("wind", 1.0, 0.0, 0.0); clicks(1.42, 0.62, 7)
	c.shot(n + o * 11.0 + t * 7.0 + Vector3.UP * 3.4, n + Vector3.UP * 1.3, n + o * 4.6 + t * 3.2 + Vector3.UP * 1.5, n + Vector3.UP * 1.0 - t * 0.35, 4.6, 40, {"fov1": 36, "blur": 0.04}); Game.hud.black(0.0, 0.8); await w(0.7); await say("Das ist Mira. Sie macht jeden Abend das Licht im Leuchtturm an.", 0.1)
	c.shot(n + t * 2.0 + o * 1.35 + Vector3.UP * 1.05, n + Vector3.UP * 1.12 - t * 0.30, n + t * 1.75 + o * 1.05 + Vector3.UP * 1.08, n + Vector3.UP * 1.16 - t * 0.30, 5.0, 42, {"blur": 0.10}); await say("Und danach zieht sie mich auf, damit ich nicht stehen bleibe.", 0.5)
	# Mira faehrt hinaus
	var b := Vector3(24, -0.12, -112); var by := 1.15; var f := Vector3(sin(by), 0, cos(by)); var bs := f.cross(Vector3.UP); boat(b, by, true, true); l.lantern(0.8, 0.07); act("row", 1.0, 0.0, 0.0); var bt := create_tween(); bt.tween_method(func(k: float) -> void: l.boat_at(b + f * k * 6.0, by), 0.0, 1.0, 9.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	c.shot(b - f * 4.6 - bs * 2.6 + Vector3.UP * 1.7, b + f * 0.6 + Vector3.UP * 1.45, b - f * 3.4 - bs * 2.4 + Vector3.UP * 1.9, b + f * 5.4 + Vector3.UP * 1.65, 6.6, 36, {"blur": 0.06, "hand": 1.6}); await w(0.4); await say("Vor zwei Tagen ist sie mit dem Boot rausgefahren.", 0.0); act("wave", 1.0, 0.0, 0.35); await w(0.2); await say("Sie wollte zum Abendessen zurück sein, aber sie ist nicht gekommen.", 0.6)
	# Die Lampe geht aus
	mira.visible = false; l.look.mood("nacht"); p.visual.visible = false; c.shot(Vector3(16, 43.0, -127), Level.TOWER + Vector3(0, 26.3, 0), Vector3(12, 42.0, -130), Level.TOWER + Vector3(0, 26.4, 0), 7.0, 36); await w(1.4)
	for e: float in [0.25, 0.9, 0.1, 0.55, 0.05, 0.3, 0.0]: l.light(e, 0.06); snd("tick", -6, 0.7); await w(0.05 + randf() * 0.18)
	snd("flameout", -4, 0.8); Sfx.music("", 0.6); await w(0.5); await say("Und heute Nacht ist auch noch das Licht ausgegangen.", 0.7); l.light(0.0, 0.01); await dip(1.0, 0.7)
	# Morgen am Strand: Funke zieht ihn wieder auf
	if bt: bt.kill()
	l.boat_at(Vector3(92, -0.12, -188), 1.05); l.look.mood("tag"); p.visual.visible = true; p.stage(home, PI); p.stage(p.floor_point(), PI); p.act("sleep"); p.glow_k = 0.0; var h := p.global_position; l.lantern(0.0); var fk := p.funke; fk.visible = true; fk.stage(h + Vector3(1.6, 1.5, 3.2), 9.0, true)
	c.shot(h + Vector3(2.9, 0.42, 1.5), h + Vector3(0, 0.36, -0.1), h + Vector3(2.3, 0.50, 1.0), h + Vector3(0, 0.42, -0.1), 5.6, 34, {"blur": 0.09}); await w(0.4); await dip(0.0, 1.2); await w(0.5); snd("funke", -6); fk.stage(h + Vector3(-0.5, 1.15, 0.6), 2.4); await w(1.1); fk.stage(h + Vector3(0.15, 0.95, -0.3), 5.0); await w(0.5)
	fk.stage(h + p.off(KEY_LIE), 10.0); await w(0.45); p.act("wound_lie", 0.05); clicks(0.16, 0.46, 5); fk.spin(2.4); glow(0.35, 2.2); await w(1.5)
	c.shot(h + Vector3(-1.05, 0.30, -1.75), h + Vector3(0.05, 0.34, -0.62), h + Vector3(-0.95, 0.42, -2.0), h + Vector3(0.0, 0.50, -0.55), 4.4, 38, {"blur": 0.12}); await w(1.0); p.act("wake", 0.1); fk.stage(h + Vector3(0.75, 1.0, -0.2), 4.0); glow(1.0, 1.0); snd("nilo_sad", -8); await w(2.5)
	c.shot(h + Vector3(-1.9, 0.75, -2.7), h + Vector3(0, 0.62, 0), h + Vector3(-1.5, 0.95, -2.5), h + Vector3(0, 0.82, 0), 4.8, 38, {"blur": 0.08}); Sfx.music("world", 2.5); await w(1.35); snd("shake", -5); await w(0.75); await say("Huch, bin ich etwa eingeschlafen?", 0.3); await w(0.3)
	p.act("lookup", 0.2); c.shot(h + Vector3(0.95, 1.05, 2.5), h + Vector3(-0.4, 2.0, -10), h + Vector3(0.85, 1.12, 3.1), h + Vector3(-0.6, 3.1, -14), 4.6, 46); await w(0.8); await say("Oh nein, das Licht ist ja immer noch aus! So findet Mira nicht nach Hause.", 0.2)
	c.shot(h + Vector3(-0.75, 0.86, -2.15), h + Vector3(0.05, 0.92, 0), h + Vector3(-0.6, 0.94, -1.85), h + Vector3(0.04, 0.96, 0), 2.6, 38, {"blur": 0.12}); snd("nilo_happy", -5); await say("Komm, Funke! Wir machen das Licht wieder an.", 0.2)
	fk.release(); p.stage(home, PI); p.glow_k = 1.0; p.visual.visible = true; fk.visible = true; l.light(0.0, 0.01); l.look.mood("tag"); Sfx.music("world", 0.5); Game.cam.snap(0.0); p.play("idle", 0.3); finish(1.5); Game.changed.emit()

# ---------------------------------------------------------------- Miras Sachen
func collect_item(i: int, mesh: Node3D) -> void:
	Game.items[i] = true; Game.changed.emit()
	if l.fast: mesh.queue_free(); return
	begin(); _calm(true); Sfx.play("shard"); Game.buzz(60, 0.6); p.inv = 0; var g := p.floor_point(); var yaw: float = Game.cam.yaw + 0.45; p.stage(g, yaw); var b := Basis(Vector3.UP, yaw); p.act("pickup", 0.12)
	mesh.scale = Vector3.ONE * 0.46; var from := mesh.global_position; var to := g + b * Vector3(0, 0.27, 0.62); Fx.burst("glow", from, 1.2); var t := create_tween(); t.tween_method(func(k: float) -> void: mesh.global_position = from.lerp(to, k) + Vector3.UP * sin(k * PI) * 0.35, 0.0, 1.0, 0.5)
	c.shot(g + b * Vector3(1.7, 0.95, 3.4), g + Vector3.UP * 0.62, g + b * Vector3(1.1, 1.0, 2.7), g + Vector3.UP * 0.78, 2.1, 40, {"blur": 0.06}); await w(0.74); t.kill(); p.hold(mesh, i); await w(1.2); Sfx.music("memory", 0.8)
	c.shot(g + b * Vector3(0.62, 1.02, 1.85), g + b * Vector3(0, 0.84, 0.15), g + b * Vector3(0.40, 1.0, 1.6), g + b * Vector3(0, 0.84, 0.15), 3.0, 38, {"blur": 0.13}); Game.hud.say(Game.ITEM_NAMES[i], "titel"); await w(1.9)
	var tx: Array = Game.ITEM_TEXTS[i]
	Game.hud.memory(i); await w(0.9); for q in tx.size() - 1: await say(tx[q], 0.4)
	p.act("pickup", 0.0, 3.5); Game.hud.memory_off(); c.shot(g + b * Vector3(-0.8, 0.9, 2.0), g + Vector3.UP * 0.84, g + b * Vector3(-0.55, 0.92, 1.75), g + Vector3.UP * 0.86, 4.5, 38, {"blur": 0.13}); await w(0.5); await say(tx[-1], 0.6)
	mesh.queue_free(); p.heal(3); Sfx.music("world", 1.5); Game.cam.snap(Game.cam.yaw); p.play("idle", 0.3); _calm(false); finish(1.0)
## Waehrend einer Erinnerung halten sich die Grummel aus dem Bild heraus.
func _calm(on: bool) -> void:
	for n in get_tree().get_nodes_in_group("hittable"):
		if n is Grummel: n.visible = not on; n.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT; if not on: n.calm()

func bridge() -> void:
	begin(); p.stage(p.floor_point(), p.yaw); p.play("idle", 0.2); c.shot(Vector3(13, 13.0, -87.5), Vector3(5, 10.6, -92), Vector3(8.5, 14.6, -85), Vector3(-12, 12, -95), 2.9, 48, {"blur": 0.03}); await w(3.1); finish(0.9)

# ---------------------------------------------------------------- Bommel
func boss_intro(b: Bommel) -> void:
	begin(); p.stage(p.floor_point(), p.yaw); p.play("idle", 0.2); var o := b.global_position; var d := p.global_position - o; d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP); Sfx.music("", 0.3); p.yaw = atan2(-d.x, -d.z)
	c.shot(o + d * 6.4 + s * 1.2 + Vector3.UP * 0.6, o + Vector3.UP * 1.2, o + d * 5.2 + s * 0.8 + Vector3.UP * 0.7, o + Vector3.UP * 1.7, 1.7, 40, {"blur": 0.05}); await w(1.2); b.wake(); snd("alert", -2, 0.55); await w(0.5)
	snd("roar"); c.shot(o + d * 4.6 - s * 0.7 + Vector3.UP * 0.5, o + Vector3.UP * 2.0, o + d * 5.6 - s * 0.9 + Vector3.UP * 0.4, o + Vector3.UP * 2.2, 2.4, 46, {"ease": "out", "roll0": -3.0, "roll1": 2.0}); c.kick(0.9); Game.buzz(200, 0.8); Game.hud.card("BOMMEL", "Miras alter Türstopper"); Sfx.music("boss", 0.3); await w(2.5); finish(0.7)
func boss_down() -> void:
	begin(); p.stage(p.floor_point(), PI); p.act("win", 0.15); snd("nilo_happy", -4); var g := p.global_position; c.shot(g + Vector3(-1.3, 0.9, -3.0), g + Vector3.UP * 0.8, g + Vector3(-0.9, 1.0, -2.6), g + Vector3.UP * 0.85, 2.2, 40, {"blur": 0.08}); await w(2.1); Sfx.music("world", 2.0)
	c.shot(Level.TOWER + Vector3(4.6, 2.2, 13.5), Level.TOWER + Vector3(0, 2.2, 4), Level.TOWER + Vector3(4.0, 2.6, 12.5), Level.TOWER + Vector3(0, 2.4, 4), 2.6, 44); await say("Mist, die Tür ist abgeschlossen.", 0.3)
	l.make_lift(); c.shot(Vector3(6, 18.6, -121), Level.TOWER + Vector3(0, 5, 5), Vector3(10, 22, -117), Level.TOWER + Vector3(0, 19, 0), 3.6, 50, {"blur": 0.02}); await w(0.5); await say("Aber da drüben weht der Wind nach oben. Vielleicht komme ich damit hoch!", 0.4); p.play("idle", 0.2); finish(1.1)

# ---------------------------------------------------------------- Finale
func ending() -> void:
	if ending_started: return
	ending_started = true; begin(); Sfx.music("", 0.8); await dip(1.0, 0.45); var fk := p.funke; l.look.mood("abend"); var a := 0.42; var n := gal(a, 3.75); var o := out(a); var t := tang(a); p.stage(n, a + PI); p.act("offer"); fk.stage(n + Vector3(0.6, 1.5, 0.2), 9.0, true); var lamp := Level.TOWER + Vector3(0, 26.7, 0)
	c.shot(n - o * 0.5 + t * 2.7 + Vector3.UP * 0.55, n + Vector3.UP * 1.45 - o * 1.3, n - o * 0.4 + t * 2.3 + Vector3.UP * 0.6, n + Vector3.UP * 1.6 - o * 1.3, 2.2, 56, {"fill": 0.35}); Game.hud.black(0.0, 0.6); await w(1.0); fk.stage(n - o * 0.42 + Vector3.UP * 0.72, 6.0); await w(0.9)
	c.shot(gal(a + 0.20, 2.25, 0.95), n + Vector3.UP * 0.86, gal(a + 0.10, 2.35, 0.98), n + Vector3.UP * 0.88, 2.6, 46, {"blur": 0.12}); await say("Das macht sonst immer Mira. Hoffentlich klappt es!", -0.6)
	c.shot(n + o * 0.1 - t * 1.6 + Vector3.UP * 0.40, lamp + Vector3.DOWN * 0.9 + o * 1.0, n + o * 0.05 - t * 1.9 + Vector3.UP * 0.35, lamp + Vector3.DOWN * 0.5 + o * 0.6, 2.6, 60, {"fill": 0.3}); await w(0.25); snd("throw"); fk.stage(lamp + o * 0.9, 5.0); await w(0.75); fk.stage(lamp, 9.0); await w(0.25)
	fk.visible = false; snd("light_on"); Fx.burst("glow", lamp + o * 0.9, 3.0); l.light(1.0, 1.2); Game.hud.flash(Color(1.0, 0.86, 0.60), 0.5); Game.buzz(150, 0.8); Sfx.music("finale", 0.4); await w(1.3)
	l.look.mood("nacht", 6.0); c.shot(Vector3(8, 41, -128), Level.TOWER + Vector3(0, 26.5, 0), Vector3(50, 33, -84), Level.TOWER + Vector3(0, 20, 0), 7.5, 46, {"fov1": 40}); await w(7.2)
	# Draussen auf dem Meer
	l.look.mood("nacht"); var bp := Vector3(74, -0.12, -172); var by := atan2(-78.0, 27.0); var f := Vector3(sin(by), 0, cos(by)); var s := f.cross(Vector3.UP); boat(bp, by); l.lantern(1.0, 0.07); act("idle", 1.0, 0.0, 0.0); var bt := create_tween(); bt.tween_method(func(k: float) -> void: l.boat_at(bp + f * k * 3.2, by), 0.0, 1.0, 8.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	c.shot(bp + f * 5.6 + s * 1.9 + Vector3.UP * 1.5, bp + Vector3.UP * 1.8, bp + f * 6.6 + s * 1.5 + Vector3.UP * 1.6, bp + f * 2.6 + Vector3.UP * 1.9, 5.8, 36, {"blur": 0.07, "hand": 1.8, "fill": 0.5}); await w(1.7); act("see", 1.15, 0.0, 0.3); l.sweep(bp + f * 5.0 + Vector3.UP * 4.0 + s, 1.1); await w(3.9)
	# Nilo wartet
	var ae := atan2(78.0, -27.0); var k0 := gal(ae, 3.70); var oe := out(ae); var te := tang(ae); var box: Node3D = l.seat(k0 - oe * 0.16, ae); p.stage(k0 + Vector3.UP * 0.36, ae); p.act("sit", 0.0); l.lantern(1.0); c.shot(k0 + oe * 1.9 + te * 1.4 + Vector3.UP * 1.95, k0 + Vector3.UP * 0.92, k0 + oe * 1.6 + te * 1.2 + Vector3.UP * 1.85, k0 + Vector3.UP * 0.95, 5.0, 40, {"blur": 0.12, "fill": 0.45}); await w(0.6); await say("Jetzt sieht Mira das Licht bestimmt und kommt nach Hause.", 0.8)
	p.act("notice", 0.35); c.shot(k0 - oe * 1.9 + te * 0.75 + Vector3.UP * 1.45, k0 + oe * 30 + Vector3.UP * -7.6, k0 - oe * 1.6 + te * 0.68 + Vector3.UP * 1.42, k0 + oe * 30 + Vector3.UP * -8.0, 4.4, 42, {"fill": 0.4}); await w(1.35); l.lantern(2.4); snd("coin", -12, 0.5); await w(0.3); snd("nilo_happy", -3); await w(0.3); await say("Da ist ein Boot! Das ist Mira!", 0.1)
	c.shot(k0 + oe * 1.9 - te * 1.0 + Vector3.UP * 1.95, k0 + Vector3.UP * 0.92, k0 + oe * 1.55 - te * 0.85 + Vector3.UP * 1.75, k0 + Vector3.UP * 0.86, 7.5, 40, {"blur": 0.12, "fill": 0.45}); await w(1.6)
	# Die Feder laeuft ab
	p.act("rundown_sit", 0.4, 4.1); Sfx.music("", 2.6); glow(0.0, 3.2); for d: float in [0.18, 0.22, 0.28, 0.36, 0.46, 0.60, 0.78]: snd("tick", -5, 1.1 - d * 0.55); await w(d)
	snd("flameout", -8, 0.7); await w(0.9); await dip(1.0, 1.0); await w(0.7)
	# Mira ist da
	box.queue_free(); bt.kill(); boat(Vector3(9, -0.12, -118), 2.6, false); var a2 := 0.95; var m := gal(a2, 3.35); var tm := tang(a2); var om := out(a2); ashore(m - tm * 0.98, a2 + PI / 2); act("wind", 2.06, 0.80, 0.0); _ma.pause(); p.stage(m, a2 + PI / 2); p.act("rewind", 0.0); p.anim.pause()
	for i in 3: snd("ratchet", -3, 0.9 + i * 0.04); await w(0.62)
	c.shot(m + tm * 1.95 + om * 0.4 + Vector3.UP * 0.62, m + Vector3.UP * 0.78, m + tm * 1.7 + om * 0.3 + Vector3.UP * 0.85, m + Vector3.UP * 0.98, 3.0, 40, {"blur": 0.13, "fill": 0.5}); Game.hud.black(0.0, 0.5); p.anim.play(); _ma.play(); clicks(0.2, 0.3, 4, -3.0); glow(1.0, 1.6); await w(1.45); act("bend", 1.0, 0.0, 0.4); snd("nilo_happy", -8); await w(1.15)
	Sfx.music("memory", 1.2); p.act("greet", 0.2); var y0 := p.yaw; var yt := create_tween(); yt.tween_method(func(k: float) -> void: p.yaw = y0 + PI * k, 0.0, 1.0, 0.55).set_trans(Tween.TRANS_SINE); act("meet", 1.0, 1.0, 0.4); mira.position -= tm * 0.35
	c.shot(m + tm * 1.45 + om * 1.02 + Vector3.UP * 1.05, m - tm * 0.95 + Vector3.UP * 1.45, m + tm * 1.3 + om * 1.02 + Vector3.UP * 1.08, m - tm * 1.0 + Vector3.UP * 1.6, 3.4, 46, {"blur": 0.05, "fill": 0.6}); await w(0.5); await say("Hallo, Kleiner. Kennen wir uns?", 0.0, "mira")
	p.act("greet", 0.3, 2.5, 0.8); c.shot(m - tm * 1.55 + om * 0.75 + Vector3.UP * 1.25, m + Vector3.UP * 0.95, m - tm * 1.35 + om * 0.65 + Vector3.UP * 1.22, m + Vector3.UP * 0.96, 2.4, 38, {"blur": 0.13, "fill": 0.5}); await w(1.5)
	act("meet", 1.0, 3.6, 0.2); c.shot(m + tm * 0.95 + om * 0.80 + Vector3.UP * 1.12, m - tm * 0.85 + Vector3.UP * 1.36, m + tm * 0.72 + om * 0.68 + Vector3.UP * 1.12, m - tm * 0.85 + Vector3.UP * 1.37, 3.6, 38, {"blur": 0.13, "fill": 0.6}); await w(0.8); await say("Nilo! Du bist ja mein Nilo!", 0.9, "mira")
	p.act("win", 0.15); snd("nilo_happy", -2); act("bend", 1.0, 0.0, 0.5); c.shot(m + om * 4.2 + tm * 0.6 + Vector3.UP * 1.5, m - tm * 0.5 + Vector3.UP * 1.05, m + om * 24 + tm * 12 + Vector3.UP * 8.0, Level.TOWER + Vector3(0, 22.0, 0), 8.0, 42, {"hand": 0.7}); Sfx.music("title", 2.0); await w(2.3); p.play("wave", 0.3); await w(3.4); await dip(1.0, 1.4); await w(0.5)
	await morgen()

# ---------------------------------------------------------------- Der Morgen danach
## Hoehe des Hofs und feste Marken fuer die Szenen am Kran
func _hof(x: float, z: float) -> Vector3: return l.boden_an(Vector3(x, 15.2, z))
func morgen() -> void:
	Game.intro_done = true; Game.last_lamp["insel"] = "Laterne6"; Game.save_game(); l.zuhause(); l.mira_da.visible = false; l.look.mood("tag"); l.light(0.0, 0.01); Sfx.music("memory", 1.0); l.boat_at(Level.LIEGEPLATZ, PI / 2); l.lantern(0.0)
	# Oben an der Lampe: Funke ist am Ende
	var a := 0.62; var n := gal(a, 3.45); var o := out(a); var t := tang(a); var fk := p.funke; p.release(); p.stage(n, a + PI); p.act("idle"); p.glow_k = 0.55; fk.visible = true; fk.stage(n + o * -0.55 + Vector3.UP * 0.55, 6.0, true); var mb := -t * 0.70 + o * 0.70; ashore(n + t * 1.15 - o * 0.1, atan2(mb.x, mb.z)); act("idle", 1.0, 0.0, 0.0)
	c.shot(n + o * 3.5 - t * 1.1 + Vector3.UP * 1.9, n + t * 0.5 + Vector3.UP * 1.10, n + o * 3.0 - t * 0.8 + Vector3.UP * 1.8, n + t * 0.5 + Vector3.UP * 1.14, 5.4, 46, {"blur": 0.06, "fill": 0.5}); Game.hud.black(0.0, 1.0); snd("funke", -10, 0.7); await w(1.3); await say("Funke, was hast du denn? Geht es dir nicht gut?", 0.2); fk.stage(n - o * 0.5 + Vector3.UP * 0.30, 2.0); snd("flameout", -14, 1.2)
	c.shot(n + t * 0.1 + o * 1.35 + Vector3.UP * 1.62, n + t * 1.15 + Vector3.UP * 1.72, n + t * 0.05 + o * 1.15 + Vector3.UP * 1.62, n + t * 1.15 + Vector3.UP * 1.74, 9.4, 40, {"blur": 0.12, "fill": 0.55}); await w(0.4); await say("Er ist ganz erschöpft. Die Lampe ist viel zu groß für ihn.", 0.5, "mira"); await say("Wenn er das jede Nacht machen muss, geht er uns noch aus.", 0.4, "mira")
	# Die leere Kette
	mira.visible = false; p.visual.visible = false; fk.visible = false; var k0: Vector3 = l.kette.ort(5); var k1: Vector3 = l.kette.ort(15); c.shot(k0 + Vector3(-1.8, 0.4, 5.0), k0 + Vector3(1.5, -0.2, 0), k1 + Vector3(-1.5, -0.2, 5.4), k1 + Vector3(1.5, -0.2, 0), 15.0, 42, {"blur": 0.05}); await w(0.8); await say("Früher hing hier eine große Lichterkette, die hat man schon von Weitem gesehen.", 0.3, "mira"); await say("Aber dann kam ein Sturm und hat alle Birnen weggeweht.", 0.7, "mira"); await say("Wann war das noch mal? Ich weiß es gar nicht mehr.", 0.6, "mira")
	# Unten am Kran
	var h := _hof(12.2, -132.2); var mh := _hof(10.6, -133.2); var d := (mh - h); d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP); p.visual.visible = true; fk.visible = true; p.stage(h, atan2(d.x, d.z)); p.act("idle"); p.glow_k = 1.0; fk.stage(h - d * 0.5 + s * 0.6 + Vector3.UP * 1.35, 4.0, true); ashore(mh, atan2(-d.x, -d.z)); act("idle", 1.0, 1.0, 0.0); Sfx.music("world", 2.0)
	c.shot(h - d * 2.4 + s * 1.5 + Vector3.UP * 1.45, mh + Vector3.UP * 1.28, h - d * 2.2 + s * 1.3 + Vector3.UP * 1.4, mh + Vector3.UP * 1.32, 8.4, 44, {"blur": 0.08}); await w(0.5); await say("Dann gehe ich die Birnen suchen!", 0.3); await say("Das sind aber vierundzwanzig Stück, Nilo. Schaffst du das denn?", 0.4, "mira")
	c.shot(mh - d * 0.2 + s * 0.9 + Vector3.UP * 1.25, h + Vector3.UP * 0.92, mh - d * 0.45 + s * 0.8 + Vector3.UP * 1.2, h + Vector3.UP * 0.95, 3.6, 38, {"blur": 0.12}); p.act("win", 0.2); await w(0.2); await say("Klar schaffe ich das!", 0.6)
	act("meet", 1.0, 3.4, 0.35); c.shot(h + d * 0.2 + s * 0.8 + Vector3.UP * 1.15, mh + Vector3.UP * 1.36, h + d * 0.4 + s * 0.75 + Vector3.UP * 1.15, mh + Vector3.UP * 1.38, 14.6, 38, {"blur": 0.12}); p.play("idle", 0.3); await w(0.3); await say("Zehn würden für den Anfang schon reichen.", 0.3, "mira"); await say("Hier, nimm meine Karte mit. Ich hab dir alles eingezeichnet.", 0.3, "mira"); snd("karte", -4); await say("Fahr am besten zuerst ins Süße Paradies. Mit dem Eimer lasse ich dich zum Boot runter.", 0.4, "mira")
	c.shot(h - d * 1.9 - s * 1.7 + Vector3.UP * 1.1, (h + mh) * 0.5 + Vector3.UP * 0.95, h - d * 1.7 - s * 1.5 + Vector3.UP * 1.08, (h + mh) * 0.5 + Vector3.UP * 0.97, 7.0, 42, {"blur": 0.07}); await say("Und pass gut auf dich auf, ja?", 0.4, "mira"); await say("Mach ich! Bis bald, Mira!", 0.4); await say("Bis bald, mein Kleiner.", 0.7, "mira")
	_daheim(h, atan2(-d.x, -d.z)); finish(1.2); l.ended = true; await get_tree().create_timer(0.7).timeout; Game.hint.emit("Spring in den Eimer am Kran,\num loszufahren."); await get_tree().create_timer(8.0).timeout; if Game.hud._note_raw.begins_with("Spring in den Eimer"): Game.hint.emit("")
## Aufraeumen nach einer Szene im Hof: Nilo steht am Boden, Mira auf ihrem Platz
func _daheim(h: Vector3, y: float) -> void:
	p.release(); p.stage(h, y); p.play("idle", 0.2); p.glow_k = 1.0; p.visual.visible = true; p.funke.visible = true; p.funke.release(); p.heal(3); p.checkpoint = l.boden_an(Level.HOF); p.checkpoint_yaw = PI / 2; mira.visible = false; l.mira_da.visible = true; l.look.mood("tag"); l.light(0.0, 0.01); l.lantern(0.0); l.boat_at(Level.LIEGEPLATZ, PI / 2); Game.cam.snap(y + PI); Sfx.music("world", 1.0)

## Nilo wird im Eimer hinuntergelassen, dann rudert das Boot los
func abfahrt(w_: String) -> void:
	begin(); var e := l.get_node("Eimer") as Node3D; var o := e.position; var b := o + Vector3.UP * 0.12; p.funke.visible = true; p.stage(b, PI / 2); p.act("look"); p.funke.stage(b + Vector3(0.3, 1.5, 0.5), 5.0, true); l.mira_da.visible = false; var k := _hof(13.7, -132.6); ashore(k, atan2(1.3, -0.8)); act("wind", 1.0, 0.0, 0.0)
	c.shot(o + Vector3(4.6, 1.7, 3.4), o + Vector3(-1.6, 1.0, 0), o + Vector3(5.4, -0.6, 4.4), o + Vector3(-0.4, -2.2, 0), 3.4, 50, {"blur": 0.05}); await w(0.5); clicks(0.0, 0.42, 6, -6.0); var sl := MeshInstance3D.new(); var sm := CylinderMesh.new(); sm.top_radius = 0.026; sm.bottom_radius = 0.026; sl.mesh = sm; sl.material_override = load("res://assets/materials/t_thread.tres"); e.add_child(sl); var t := create_tween(); t.tween_method(func(q: float) -> void: sm.height = q + 0.6; sl.position.y = 4.5 + sm.height * 0.5; e.position = o + Vector3.DOWN * q; p.global_position = b + Vector3.DOWN * q, 0.0, 6.0, 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN); await w(1.1); await say("Halt dich gut fest!", 0.2, "mira"); await w(0.4); t.kill(); mira.visible = false; await super(w_)

# ---------------------------------------------------------------- Heimkommen
func heimkehr() -> void:
	var neu := Game.light_count("suess"); var alt: int = Game.flags.get("gezeigt", 0); var neu2 := Game.light_count("zirkus"); var alt2: int = Game.flags.get("gezeigt_zirkus", 0); begin(); Game.hud.black(1.0, 0.0); l.look.mood("tag"); l.light(0.0, 0.01); Sfx.music("world", 1.0); p.funke.visible = true; p.glow_k = 1.0; l.kette.zeige(alt); l.kette2.zeige(alt2)
	var a := Vector3(64, -0.12, -112); var z := Vector3(30, -0.12, -131); var bt := im_boot(a, z, 9.0); var f := (z - a).normalized(); var s := f.cross(Vector3.UP); p.funke.stage(a + f * 2.0 + Vector3.UP * 1.7, 3.0, true)
	c.shot(a - f * 6.8 + s * 2.4 + Vector3.UP * 2.7, a + f * 10 + Vector3.UP * 3.4, a + f * 6.0 + s * 3.2 + Vector3.UP * 2.6, a + f * 34 + Vector3.UP * 9.5, 4.4, 50, {"blur": 0.02, "hand": 1.4}); Game.hud.black(0.0, 0.8); await w(4.2); if bt: bt.kill()
	var h: Vector3 = l.boden_an(Level.HOF); p.stage(h, 2.4); p.act("idle"); p.funke.stage(h + Vector3(0.6, 1.4, 0.4), 6.0, true); l.boat_at(Level.LIEGEPLATZ, PI / 2); l.lantern(0.0)
	if neu >= Lichter.noetig("suess") and not Game.flags.has("zehn"): await zehn(h, alt, neu); return
	if neu > alt: await _einschrauben(h, l.kette, alt, neu)
	Game.flags["gezeigt"] = neu
	if Game.flags.has("show") and not Game.flags.has("zirkus_fertig"): await zirkusabend(h, alt2, neu2); return
	if neu2 > alt2: await _einschrauben(h, l.kette2, alt2, neu2)
	Game.flags["gezeigt_zirkus"] = neu2; Game.save_game(); _daheim(h, 2.4); finish(1.0)
## Neue Birnen leuchten eine nach der anderen auf
func _einschrauben(h: Vector3, k: Kette, alt: int, neu: int) -> void:
	var m := k.ort((alt + neu) / 2); var o := h + Vector3(-4.0, 1.4, 5.0); var o2 := h + Vector3(-3.2, 1.9, 4.4)
	if k == l.kette2: o = _hof(-7.0, -123.6) + Vector3.UP * 1.4; o2 = _hof(-7.6, -124.2) + Vector3.UP * 1.9
	c.shot(o, m + Vector3(0, -0.4, 0), o2, m, 3.2 + (neu - alt) * 0.16, 52, {"blur": 0.02}); await w(0.7)
	for i in range(alt + 1, neu + 1): k.zeige(i); snd("coin", -6, 0.7 + i * 0.03); if not _all: Fx.burst("glow", k.ort(i - 1) + Vector3.DOWN * 0.4, 0.8); await w(0.16)
	k.zeige(neu); await w(1.6)
func zehn(h: Vector3, alt: int, neu: int) -> void:
	l.mira_da.visible = false; l.look.mood("abend"); var mh := _hof(8.4, -136.2); var d := mh - h; d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP); p.stage(h, atan2(d.x, d.z)); p.act("offer"); ashore(mh, atan2(-d.x, -d.z)); act("bend", 1.0, 0.0, 0.0); Sfx.music("memory", 1.0)
	c.shot(h - d * 2.2 + s * 1.5 + Vector3.UP * 1.4, mh + Vector3.UP * 1.0, h - d * 1.8 + s * 1.2 + Vector3.UP * 1.35, mh + Vector3.UP * 1.05, 7.4, 42, {"blur": 0.09, "fill": 0.4}); await w(0.7); await say("Du hast ja schon %s Birnen gefunden!" % ("zehn" if neu == 10 else str(neu)), 0.3, "mira"); await say("Komm, wir schrauben sie gleich rein.", 0.4, "mira")
	await _einschrauben(h, l.kette, alt, neu)
	l.look.mood("nacht", 3.0); act("idle", 1.0, 0.0, 0.4); p.play("idle", 0.3); mira.rotation.y = 0.5; p.yaw = 0.5; c.shot(h + Vector3(0.6, 1.0, 5.2), (h + mh) * 0.5 + Vector3.UP * 1.5, h + Vector3(0.2, 1.2, 4.4), (h + mh) * 0.5 + Vector3.UP * 1.7, 5.6, 44, {"blur": 0.05, "fill": 0.6}); await w(1.4); await say("Ist das schön! So hell war es hier schon lange nicht mehr.", 1.0, "mira")
	# Da draussen ruft jemand um Hilfe: dreimal kurz, dreimal lang, dreimal kurz
	var fern := Vector3(-150, 19, 70); var g := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(28, 28); g.mesh = q; var mt: StandardMaterial3D = Fx._mat("p_glow", true); mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; mt.disable_fog = true; mt.albedo_color = Color(0, 0, 0); g.material_override = mt; l.add_child(g); g.position = fern
	var r := (fern - h); r.y = 0; r = r.normalized(); var rs := r.cross(Vector3.UP); p.stage(h, atan2(r.x, r.z)); p.act("notice", 0.1); p.funke.stage(h - rs * 1.0 - r * 0.6 + Vector3.UP * 0.5, 6.0, true); ashore(h + rs * 1.25 - r * 0.2, atan2(r.x, r.z)); act("see", 1.0, 0.0, 0.0)
	c.shot(h - r * 5.2 - rs * 0.1 + Vector3.UP * 1.75, h + r * 40 + Vector3.UP * 0.6, h - r * 4.4 + Vector3.UP * 1.75, h + r * 40 + Vector3.UP * 1.4, 17.0, 44, {"fill": 0.35}); await w(1.2); _blinken(mt); await w(1.6)
	await say("Mira, guck mal! Da hinten blinkt was!", 2.6); await say("Dreimal kurz, dreimal lang, dreimal kurz. Da ruft jemand um Hilfe!", 0.4, "mira"); _blinken(mt); await say("Was ist denn da hinten?", 0.3)
	p.funke.stage(h - rs * 0.8 + r * 0.7 + Vector3.UP * 0.7, 6.0, true); c.shot(h + r * 3.5 + rs * 1.3 + Vector3.UP * 1.5, h + rs * 0.6 + Vector3.UP * 1.25, h + r * 3.1 + rs * 1.2 + Vector3.UP * 1.45, h + rs * 0.6 + Vector3.UP * 1.27, 14.0, 44, {"blur": 0.07, "fill": 1.5}); act("idle", 1.0, 0.0, 0.4); await say("Der Zirkus Absurdio! Da war ich als Kind ganz oft. Aber da ist schon seit Wochen kein Licht mehr.", 0.3, "mira")
	p.act("win", 0.2); snd("nilo_happy", -5); await say("Dann fahre ich hin und schaue, was da los ist!", 0.3); act("bend", 1.0, 0.0, 0.4); snd("karte", -4); await say("Warte, ich zeichne ihn dir noch auf die Karte. So, jetzt findest du hin.", 0.8, "mira")
	await dip(1.0, 0.7); g.queue_free(); Game.flags["gezeigt"] = neu; Game.flags["zehn"] = true; Game.flags["hilferuf"] = true; Game.save_game(); l.kette2_an(true); Game.changed.emit(); _daheim(h, 2.4); Game.hud.black(0.0, 0.6); finish(0.0)
func _blinken(mt: StandardMaterial3D) -> void:
	var an := Color(1.9, 1.35, 0.75); var t := create_tween()
	for i in 9: var lang := i >= 3 and i < 6; t.tween_property(mt, "albedo_color", an, 0.06); t.tween_interval(0.50 if lang else 0.13); t.tween_property(mt, "albedo_color", Color(0, 0, 0), 0.10); t.tween_interval(0.42 if i in [2, 5] else 0.14)

# ---------------------------------------------------------------- Zurueck aus dem Zirkus
## Zwei Eintrittskarten fuer die erste Reihe, und draussen haengt eine Wolke, die sich nicht bewegt
func zirkusabend(h: Vector3, alt: int, neu: int) -> void:
	l.mira_da.visible = false; l.look.mood("abend"); var mh := _hof(8.4, -136.2); var d := mh - h; d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP); p.stage(h, atan2(d.x, d.z)); p.act("win"); ashore(mh, atan2(-d.x, -d.z)); act("idle", 1.0, 0.0, 0.0); p.funke.stage(h - s * 0.9 + Vector3.UP * 1.3, 5.0, true)
	var ka := karten()
	c.shot(h - d * 2.2 + s * 1.5 + Vector3.UP * 1.4, mh + Vector3.UP * 1.18, h - d * 2.0 + s * 1.3 + Vector3.UP * 1.38, mh + Vector3.UP * 1.2, 7.6, 46, {"blur": 0.09, "fill": 0.4}); snd("nilo_happy", -3); p.act("offer", 0.3, 1.2, 0.55); await w(0.6); await say("Mira, guck mal, was ich mitgebracht habe! Zwei Karten für die erste Reihe!", 0.3); act("bend", 1.0, 0.0, 0.5); await say("Vom Zirkus Absurdio? Dann haben die wieder Licht?", 0.3, "mira")
	c.shot(mh + s * 0.8 + Vector3.UP * 1.3, h + Vector3.UP * 0.92, mh - d * 0.3 + s * 0.7 + Vector3.UP * 1.25, h + Vector3.UP * 0.95, 6.2, 40, {"blur": 0.12, "fill": 0.45}); await say("Ja, und es war total voll! Kasimir hat mit vier Bällen jongliert.", 0.4)
	c.shot(h - d * 0.35 + s * 0.95 + Vector3.UP * 1.25, mh + Vector3.UP * 1.36, h - d * 0.1 + s * 0.85 + Vector3.UP * 1.25, mh + Vector3.UP * 1.38, 6.6, 38, {"blur": 0.12, "fill": 0.5}); act("meet", 1.0, 3.4, 0.35); await say("Kasimir, der Springteufel? Den gibt es noch? Vor dem hatte ich als Kind immer Angst!", 0.4, "mira")
	c.shot(h - d * 1.9 - s * 1.7 + Vector3.UP * 1.1, (h + mh) * 0.5 + Vector3.UP * 0.95, h - d * 1.7 - s * 1.5 + Vector3.UP * 1.08, (h + mh) * 0.5 + Vector3.UP * 0.97, 9.0, 42, {"blur": 0.07, "fill": 0.45}); p.funke.stage(h - d * 0.7 + s * 0.9 + Vector3.UP * 1.2, 5.0, true); p.act("achseln", 0.2); await say("Brauchst du nicht. Der ist eigentlich total nett, der wollte nur auch mal mitmachen.", 0.4); act("idle", 1.0, 0.0, 0.4); await say("Dann gehen wir da zusammen hin. Aber erst schrauben wir die Birnen rein!", 0.4, "mira")
	ka.queue_free(); if neu > alt: await _einschrauben(h, l.kette2, alt, neu)
	# Die Wolke
	l.look.mood("nacht", 0.01); var fern := Vector3(-128, 0, 92); var r := (fern - h); r.y = 0; r = r.normalized(); var rs := r.cross(Vector3.UP); var wo := _wolke(h + r * 205.0 + rs * 26.0); p.stage(h, atan2(r.x, r.z)); p.act("idle"); p.funke.stage(h - rs * 1.0 - r * 0.6 + Vector3.UP * 0.5, 6.0, true); ashore(h + rs * 1.25 - r * 0.2, atan2(r.x, r.z)); act("see", 1.0, 0.0, 0.0)
	c.shot(h - r * 5.2 - rs * 0.1 + Vector3.UP * 1.75, h + r * 40 + Vector3.UP * 1.0, h - r * 4.2 + Vector3.UP * 1.8, h + r * 40 + rs * 1.6 + Vector3.UP * 2.6, 13.0, 44, {"fill": 0.35}); await w(1.4); await say("Siehst du die dicke Wolke da hinten? Die hängt da jetzt schon den dritten Tag.", 0.5, "mira"); p.act("notice", 0.3); await say("Und die anderen fliegen alle weiter. Komisch! Ob da was drin ist?", 0.6)
	p.funke.stage(h - rs * 0.8 + r * 0.7 + Vector3.UP * 0.7, 6.0, true); c.shot(h + r * 3.5 + rs * 1.3 + Vector3.UP * 1.5, h + rs * 0.6 + Vector3.UP * 1.25, h + r * 3.1 + rs * 1.2 + Vector3.UP * 1.45, h + rs * 0.6 + Vector3.UP * 1.27, 12.0, 44, {"blur": 0.07, "fill": 1.5}); act("idle", 1.0, 0.0, 0.4); await say("Ich hole morgen mal das Fernrohr vom Dachboden, dann schauen wir nach.", 0.2, "mira"); await say("Jetzt gibt es erst mal Kakao. Willst du mir den Zirkus noch ganz genau erzählen?", 0.3, "mira"); p.act("win", 0.2); snd("nilo_happy", -4); await say("Au ja! Also, zuerst war da der Direktor mit seiner Lampe.", 0.9)
	await dip(1.0, 0.9); wo.queue_free(); Game.flags["gezeigt_zirkus"] = neu; Game.flags["zirkus_fertig"] = true; Game.save_game(); Game.changed.emit(); _daheim(h, 2.4); Game.hud.black(0.0, 0.7); finish(0.0)
func _wolke(o: Vector3) -> Node3D:
	var n := Node3D.new(); l.add_child(n); n.position = o; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(0.80, 0.82, 0.88); mt.roughness = 1.0; mt.rim_enabled = true; mt.rim = 0.6
	for q: Array in [[0, 26, 0, 9.0], [-17, 22, 4, 6.6], [17, 23, -3, 7.2], [-7, 34, -2, 6.4], [9, 35, 2, 5.6], [-30, 19, 0, 4.4], [30, 19, 3, 4.6]]: var k := Ent.glb("wolke"); k.scale = Vector3.ONE * float(q[3]); k.position = Vector3(q[0], q[1], q[2]); k.rotation.y = q[0] * 0.3; n.add_child(k); for m: Node in k.find_children("*", "GeometryInstance3D", true, false): (m as GeometryInstance3D).material_override = mt; (m as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n
