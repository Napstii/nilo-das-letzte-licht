class_name Story
extends Raketenabend
## Titel, Vorspann, Fundstuecke, Bommel, Finale, der Morgen danach und das Zuhause am Leuchtturm.

const KEY_LIE := Vector3(0, 0.74, -0.26)
const KEY_LOW := Vector3(0, 0.74, -0.46)
var ending_started := false
func gal(a: float, r: float, up := 0.0) -> Vector3: return Level.TOWER + Vector3(sin(a) * r, 24.25 + up, cos(a) * r)

# ---------------------------------------------------------------- Titel und Vorspann
func title() -> void:
	Game.state = Game.State.TITLE; p.stage(p.global_position, PI); p.act("sleep"); p.glow_k = 0.0; p.funke.visible = false; l.look.mood("abend"); l.light(1.0, 0.1); Sfx.music("title"); Game.hud.title(true); Game.hud.black(1.0, 0.0); Game.hud.black(0.0, 1.6)
	c.shot(Vector3(38, 25, -98), Vector3(13, 30, -145), Vector3(28, 33, -88), Vector3(13, 31, -145), 45.0, 42.0, {"hand": 0.6}); await get_tree().create_timer(0.8).timeout
	var da := Game.stand if Game.has_save else 0                   # die Insel steht schon so da, wie es zu diesem Stand passt
	var was: String = await Game.hud.gewaehlt; await _titel_weg()
	if was == "neu":
		if da == 0: await intro(); return
		Game.neu(); Game.sprung("insel", "neu"); return
	var w := Game.world; if w != "insel": Game.world = "insel"; Game.travel(w, "weiter"); return
	if da != Game.stand: Game.sprung("insel", "weiter"); return
	l.light(0.0, 0.01); weiter()
## Weiterspielen auf der Insel. Fehlt noch eine Szene mit Mira (beendet, bevor sie lief, oder ein aelterer Spielstand), kommt sie jetzt
func weiter() -> void:
	if Game.intro_done and ((Game.light_count("suess") >= Lichter.noetig("suess") and not Game.flags.has("zehn")) or (Game.flags.has("show") and not Game.flags.has("zirkus_fertig")) or (Game.flags.has("bin_fest") and not Game.flags.has("besucher")) or _rakete_dran() or ["traum", "aqua"].any(func(q: String) -> bool: return Game.flags.has(q + "_fest") and int(Game.flags.get("gezeigt_" + q, 0)) < Lichter.noetig(q))): heimkehr()
	elif Game.flags.has("zirkus_fertig") and not Game.flags.has("fernrohr"): begin(); Game.hud.black(1.0, 0.0); fernrohr(l.boden_an(Level.HOF))
	else: landen("insel", "world")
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
	l.boat_at(Vector3(92, -0.12, -188), 1.05); l.look.mood("insel"); p.visual.visible = true; p.stage(home, PI); p.stage(p.floor_point(), PI); p.act("sleep"); p.glow_k = 0.0; var h := p.global_position; l.lantern(0.0); var fk := p.funke; fk.visible = true; fk.stage(h + Vector3(1.6, 1.5, 3.2), 9.0, true)
	c.shot(h + Vector3(2.9, 0.42, 1.5), h + Vector3(0, 0.36, -0.1), h + Vector3(2.3, 0.50, 1.0), h + Vector3(0, 0.42, -0.1), 5.6, 34, {"blur": 0.09}); await w(0.4); await dip(0.0, 1.2); await w(0.5); snd("funke", -6); fk.stage(h + Vector3(-0.5, 1.15, 0.6), 2.4); await w(1.1); fk.stage(h + Vector3(0.15, 0.95, -0.3), 5.0); await w(0.5)
	fk.stage(h + p.off(KEY_LIE), 10.0); await w(0.45); p.act("wound_lie", 0.05); clicks(0.16, 0.46, 5); fk.spin(2.4); glow(0.35, 2.2); await w(1.5)
	c.shot(h + Vector3(-1.05, 0.30, -1.75), h + Vector3(0.05, 0.34, -0.62), h + Vector3(-0.95, 0.42, -2.0), h + Vector3(0.0, 0.50, -0.55), 4.4, 38, {"blur": 0.12}); await w(1.0); p.act("wake", 0.1); fk.stage(h + Vector3(0.75, 1.0, -0.2), 4.0); glow(1.0, 1.0); snd("nilo_sad", -8); await w(2.5)
	c.shot(h + Vector3(-1.9, 0.75, -2.7), h + Vector3(0, 0.62, 0), h + Vector3(-1.5, 0.95, -2.5), h + Vector3(0, 0.82, 0), 4.8, 38, {"blur": 0.08}); Sfx.music("world", 2.5); await w(1.35); snd("shake", -5); await w(0.75); await say("Huch, bin ich etwa eingeschlafen?", 0.3); await w(0.3)
	p.act("lookup", 0.2); c.shot(h + Vector3(0.95, 1.05, 2.5), h + Vector3(-0.4, 2.0, -10), h + Vector3(0.85, 1.12, 3.1), h + Vector3(-0.6, 3.1, -14), 4.6, 46); await w(0.8); await say("Oh nein, das Licht ist ja immer noch aus! So findet Mira nicht nach Hause.", 0.2)
	c.shot(h + Vector3(-0.75, 0.86, -2.15), h + Vector3(0.05, 0.92, 0), h + Vector3(-0.6, 0.94, -1.85), h + Vector3(0.04, 0.96, 0), 2.6, 38, {"blur": 0.12}); snd("nilo_happy", -5); await say("Komm, Funke! Wir machen das Licht wieder an.", 0.2)
	fk.release(); p.stage(home, PI); p.glow_k = 1.0; p.visual.visible = true; fk.visible = true; l.light(0.0, 0.01); l.look.mood("insel"); Sfx.music("world", 0.5); Game.cam.snap(0.0); p.play("idle", 0.3); finish(1.5); Game.changed.emit()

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
	Game.intro_done = true; Game.last_lamp["insel"] = "Laterne6"; Game.save_game(); l.zuhause(); l.mira_da.visible = false; l.look.mood("insel"); l.light(0.0, 0.01); Sfx.music("memory", 1.0); l.boot_heim(); l.lantern(0.0)
	# Oben an der Lampe: Funke ist am Ende
	var a := 0.62; var n := gal(a, 3.45); var o := out(a); var t := tang(a); var fk := p.funke; p.release(); p.stage(n, a + PI); p.act("idle"); p.glow_k = 0.55; fk.visible = true; fk.stage(n + o * -0.55 + Vector3.UP * 0.55, 6.0, true); var mb := -t * 0.70 + o * 0.70; ashore(n + t * 1.15 - o * 0.1, atan2(mb.x, mb.z)); act("idle", 1.0, 0.0, 0.0)
	c.shot(n + o * 3.5 - t * 1.1 + Vector3.UP * 1.9, n + t * 0.5 + Vector3.UP * 1.10, n + o * 3.0 - t * 0.8 + Vector3.UP * 1.8, n + t * 0.5 + Vector3.UP * 1.14, 5.4, 46, {"blur": 0.06, "fill": 0.5}); Game.hud.black(0.0, 1.0); snd("funke", -10, 0.7); await w(1.3); await say("Funke, was hast du denn? Geht es dir nicht gut?", 0.2); fk.stage(n - o * 0.5 + Vector3.UP * 0.30, 2.0); snd("flameout", -14, 1.2)
	c.shot(n + t * 0.1 + o * 1.35 + Vector3.UP * 1.62, n + t * 1.15 + Vector3.UP * 1.72, n + t * 0.05 + o * 1.15 + Vector3.UP * 1.62, n + t * 1.15 + Vector3.UP * 1.74, 9.4, 40, {"blur": 0.12, "fill": 0.55}); await w(0.4); await say("Er ist ganz erschöpft. Die Lampe ist viel zu groß für ihn.", 0.5, "mira"); await say("Wenn er das jede Nacht machen muss, geht er uns noch aus.", 0.4, "mira")
	# Die leere Kette
	mira.visible = false; p.visual.visible = false; fk.visible = false; var k0: Vector3 = l.kette.ort(5); var k1: Vector3 = l.kette.ort(15); c.shot(k0 + Vector3(-1.8, 0.4, 5.0), k0 + Vector3(1.5, -0.2, 0), k1 + Vector3(-1.5, -0.2, 5.4), k1 + Vector3(1.5, -0.2, 0), 15.0, 42, {"blur": 0.05}); await w(0.8); await say("Früher hing hier eine große Lichterkette, die hat man schon von Weitem gesehen.", 0.3, "mira"); await say("Aber dann kam ein Sturm und hat alle Birnen weggeweht.", 0.7, "mira"); await say("Wann war das noch mal? Ich weiß es gar nicht mehr.", 0.6, "mira")
	# Unten am Kran
	var h := _hof(12.2, -132.2); var mh := _hof(10.6, -133.2); var d := (mh - h); d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP); p.visual.visible = true; fk.visible = true; p.stage(h, atan2(d.x, d.z)); p.act("idle"); p.glow_k = 1.0; fk.stage(h + d * 0.1 - s * 0.8 + Vector3.UP * 1.25, 4.0, true); ashore(mh, atan2(-d.x, -d.z)); act("idle", 1.0, 1.0, 0.0); Sfx.music("world", 2.0)
	c.shot(h - d * 2.4 + s * 1.5 + Vector3.UP * 1.45, mh + Vector3.UP * 1.28, h - d * 2.2 + s * 1.3 + Vector3.UP * 1.4, mh + Vector3.UP * 1.32, 8.4, 44, {"blur": 0.08}); await w(0.5); await say("Dann gehe ich die Birnen suchen!", 0.3); await say("Das sind aber vierundzwanzig Stück, Nilo. Schaffst du das denn?", 0.4, "mira")
	c.shot(mh - d * 0.2 + s * 0.9 + Vector3.UP * 1.25, h + Vector3.UP * 0.92, mh - d * 0.45 + s * 0.8 + Vector3.UP * 1.2, h + Vector3.UP * 0.95, 3.6, 38, {"blur": 0.12}); p.act("win", 0.2); await w(0.2); await say("Klar schaffe ich das!", 0.6)
	act("meet", 1.0, 3.4, 0.35); c.shot(h + d * 0.2 + s * 0.8 + Vector3.UP * 1.15, mh + Vector3.UP * 1.36, h + d * 0.4 + s * 0.75 + Vector3.UP * 1.15, mh + Vector3.UP * 1.38, 14.6, 38, {"blur": 0.12}); p.play("idle", 0.3); await w(0.3); await say("Zehn würden für den Anfang schon reichen.", 0.3, "mira"); await say("Hier, nimm meine Karte mit. Ich hab dir alles eingezeichnet.", 0.3, "mira"); snd("karte", -4); await say("Fahr am besten zuerst ins Süße Paradies. Mit dem Eimer lasse ich dich zum Boot runter.", 0.4, "mira")
	c.shot(h - d * 1.9 - s * 1.7 + Vector3.UP * 1.1, (h + mh) * 0.5 + Vector3.UP * 0.95, h - d * 1.7 - s * 1.5 + Vector3.UP * 1.08, (h + mh) * 0.5 + Vector3.UP * 0.97, 7.0, 42, {"blur": 0.07}); await say("Und pass gut auf dich auf, ja?", 0.4, "mira"); await say("Mach ich! Bis bald, Mira!", 0.4); await say("Bis bald, mein Kleiner.", 0.7, "mira")
	_daheim(h, atan2(-d.x, -d.z)); finish(1.2); l.ended = true; await get_tree().create_timer(0.7).timeout; Game.hint.emit("Spring in den Eimer am Kran,\num loszufahren."); await get_tree().create_timer(8.0).timeout; if Game.hud._note_raw.begins_with("Spring in den Eimer"): Game.hint.emit("")
## Aufraeumen nach einer Szene im Hof: Nilo steht am Boden, Mira auf ihrem Platz
func _daheim(h: Vector3, y: float) -> void:
	p.release(); p.stage(h, y); p.play("idle", 0.2); p.glow_k = 1.0; p.visual.visible = true; p.funke.visible = true; p.funke.release(); p.heal(3); p.checkpoint = l.boden_an(Level.HOF); p.checkpoint_yaw = PI / 2; mira.visible = false; l.mira_da.visible = true; l.look.mood("insel"); l.turmlicht(0.01); l.lantern(0.0); l.boot_heim(); Game.cam.snap(y + PI); Sfx.music("world", 1.0)

## Nilo wird im Eimer hinuntergelassen, dann rudert das Boot los
func abfahrt(w_: String) -> void:
	begin(); var e := l.get_node("Eimer") as Node3D; var o := e.position; var b := o + Vector3.UP * 0.12; p.funke.visible = true; p.stage(b, PI / 2); p.act("look"); p.funke.stage(b + Vector3(0.3, 1.5, 0.5), 5.0, true); l.mira_da.visible = false; var k := _hof(13.7, -132.6); ashore(k, atan2(1.3, -0.8)); act("wind", 1.0, 0.0, 0.0)
	c.shot(o + Vector3(4.6, 1.7, 3.4), o + Vector3(-1.6, 1.0, 0), o + Vector3(5.4, -0.6, 4.4), o + Vector3(-0.4, -2.2, 0), 3.4, 50, {"blur": 0.05}); await w(0.5); clicks(0.0, 0.42, 6, -6.0); var sl := MeshInstance3D.new(); var sm := CylinderMesh.new(); sm.top_radius = 0.026; sm.bottom_radius = 0.026; sl.mesh = sm; sl.material_override = load("res://assets/materials/t_thread.tres"); e.add_child(sl); var t := create_tween(); t.tween_method(func(q: float) -> void: sm.height = q + 0.6; sl.position.y = 4.5 + sm.height * 0.5; e.position = o + Vector3.DOWN * q; p.global_position = b + Vector3.DOWN * q, 0.0, 6.0, 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN); await w(1.1); await say("Halt dich gut fest!", 0.2, "mira"); await w(0.4); t.kill(); mira.visible = false; await super(w_)

# ---------------------------------------------------------------- Heimkommen
func heimkehr() -> void:
	var neu := Game.light_count("suess"); var alt: int = Game.flags.get("gezeigt", 0); var neu2 := Game.light_count("zirkus"); var alt2: int = Game.flags.get("gezeigt_zirkus", 0); var neu3 := Game.light_count("cyber"); var alt3: int = Game.flags.get("gezeigt_cyber", 0); var flug := Game.kam_von != "" and fliegt(Game.kam_von, "insel"); Game.kam_von = ""; begin(); l.ballons(flug); if _rakete_dran(): l.raketenteile()
	l.kette3.zeige(alt3); Game.hud.black(1.0, 0.0); l.look.mood("insel"); l.turmlicht(0.01); Sfx.music("world", 1.0); p.funke.visible = true; p.glow_k = 1.0; l.kette.zeige(alt); l.kette2.zeige(alt2); l.kette4.zeige(Game.flags.get("gezeigt_traum", 0)); l.kette5.zeige(Game.flags.get("gezeigt_aqua", 0))
	var a := Vector3(64, 15.0 if flug else -0.12, -112); var z := Vector3(30, -0.12, -131); var bt := im_boot(a, z, 9.0); var f := (z - a).normalized(); var s := f.cross(Vector3.UP); p.funke.stage(a + f * 2.0 + Vector3.UP * 1.7, 3.0, true)
	c.shot(a - f * 6.8 + s * 2.4 + Vector3.UP * 2.7, a + f * 10 + Vector3.UP * 3.4, a + f * 6.0 + s * 3.2 + Vector3.UP * 2.6, a + f * 34 + Vector3.UP * 9.5, 4.4, 50, {"blur": 0.02, "hand": 1.4}); Game.hud.black(0.0, 0.8); await w(4.2); if bt: bt.kill()
	var h: Vector3 = l.boden_an(Level.HOF); p.stage(h, 2.4); p.act("idle"); p.funke.stage(h + Vector3(0.6, 1.4, 0.4), 6.0, true); l.boot_heim(); l.ballons(Game.flags.has("fernrohr")); l.lantern(0.0)
	if neu >= Lichter.noetig("suess") and not Game.flags.has("zehn"): await zehn(h, alt, neu); return
	if neu > alt: await _einschrauben(h, l.kette, alt, neu)
	Game.flags["gezeigt"] = neu
	if Game.flags.has("show") and not Game.flags.has("zirkus_fertig"): await zirkusabend(h, alt2, neu2); return
	if neu2 > alt2: await _einschrauben(h, l.kette2, alt2, neu2)
	Game.flags["gezeigt_zirkus"] = neu2
	if Game.flags.has("bin_fest") and not Game.flags.has("besucher"): await besucher(h, alt3, neu3); return
	if neu3 > alt3: await _einschrauben(h, l.kette3, alt3, neu3)
	Game.flags["gezeigt_cyber"] = neu3
	for q: Array in [["traum", l.kette4], ["aqua", l.kette5]]:
		var n := Game.light_count(q[0]); var vor: int = Game.flags.get("gezeigt_" + q[0], 0); if n <= vor: continue
		if Game.flags.has(q[0] + "_fest") and vor < Lichter.noetig(q[0]): await geschafft(h, q[0])
		await _einschrauben(h, q[1], vor, n); Game.flags["gezeigt_" + q[0]] = n
	if _rakete_dran(): await rakete(h); return
	if Game.flags.has("zirkus_fertig") and not Game.flags.has("fernrohr"): await dip(1.0, 0.6); await fernrohr(h); return
	l.besuch_da(true); Game.save_game(); _daheim(h, 2.4); finish(1.0)
## Alle noetigen Lichter aus beiden neuen Welten haengen: jetzt reicht die Kraft
func _rakete_dran() -> bool: return Game.flags.has("traum_fest") and Game.flags.has("aqua_fest") and not Game.flags.has("rakete") and ["suess", "zirkus", "cyber", "traum", "aqua"].all(func(w_: String) -> bool: return Game.light_count(w_) >= Lichter.noetig(w_))
## Neue Birnen leuchten eine nach der anderen auf
func _einschrauben(h: Vector3, k: Kette, alt: int, neu: int) -> void:
	var m := k.ort((alt + neu) / 2); var o := h + Vector3(-4.0, 1.4, 5.0); var o2 := h + Vector3(-3.2, 1.9, 4.4)
	if k == l.kette2: o = _hof(-7.0, -123.6) + Vector3.UP * 1.4; o2 = _hof(-7.6, -124.2) + Vector3.UP * 1.9
	if k in [l.kette4, l.kette5]: m = Level.TOWER + Vector3(0, 13.4, 0); o = Level.TOWER + Vector3(-3.0, 5.0, 24.0); o2 = Level.TOWER + Vector3(7.0, 8.0, 21.0)
	if k == l.kette3: o = _hof(2.6, -133.0) + Vector3.UP * 1.3; o2 = _hof(1.0, -134.4) + Vector3.UP * 1.7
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
	c.shot(mh - s * 0.75 - d * 0.1 + Vector3.UP * 1.3, h + Vector3.UP * 0.92, mh - d * 0.4 - s * 0.62 + Vector3.UP * 1.25, h + Vector3.UP * 0.95, 6.2, 40, {"blur": 0.12, "fill": 0.45}); await say("Ja, und es war total voll! Kasimir hat mit vier Bällen jongliert.", 0.4)
	c.shot(h - d * 0.35 + s * 0.95 + Vector3.UP * 1.25, mh + Vector3.UP * 1.36, h - d * 0.1 + s * 0.85 + Vector3.UP * 1.25, mh + Vector3.UP * 1.38, 6.6, 38, {"blur": 0.12, "fill": 0.5}); act("meet", 1.0, 3.4, 0.35); await say("Kasimir, der Springteufel? Den gibt es noch? Vor dem hatte ich als Kind immer Angst!", 0.4, "mira")
	c.shot(h - d * 1.9 - s * 1.7 + Vector3.UP * 1.1, (h + mh) * 0.5 + Vector3.UP * 0.95, h - d * 1.7 - s * 1.5 + Vector3.UP * 1.08, (h + mh) * 0.5 + Vector3.UP * 0.97, 9.0, 42, {"blur": 0.07, "fill": 0.45}); p.funke.stage(h - d * 0.7 + s * 0.9 + Vector3.UP * 1.2, 5.0, true); p.act("achseln", 0.2); await say("Brauchst du nicht. Der ist eigentlich total nett, der wollte nur auch mal mitmachen.", 0.4); act("idle", 1.0, 0.0, 0.4); await say("Dann gehen wir da zusammen hin. Aber erst schrauben wir die Birnen rein!", 0.4, "mira")
	ka.queue_free(); if neu > alt: await _einschrauben(h, l.kette2, alt, neu)
	# Die Wolke
	l.look.mood("nacht", 0.01); var fern := Vector3(-128, 0, 92); var r := (fern - h); r.y = 0; r = r.normalized(); var rs := r.cross(Vector3.UP); l.wolke_an(); p.stage(h, atan2(r.x, r.z)); p.act("idle"); p.funke.stage(h - rs * 1.0 - r * 0.6 + Vector3.UP * 0.5, 6.0, true); ashore(h + rs * 1.25 - r * 0.2, atan2(r.x, r.z)); act("see", 1.0, 0.0, 0.0)
	c.shot(h - r * 5.2 - rs * 0.1 + Vector3.UP * 1.75, h + r * 40 + Vector3.UP * 1.0, h - r * 4.2 + Vector3.UP * 1.8, h + r * 40 + rs * 1.6 + Vector3.UP * 2.6, 13.0, 44, {"fill": 0.35}); await w(1.4); await say("Siehst du die dicke Wolke da hinten? Die hängt da jetzt schon den dritten Tag.", 0.5, "mira"); p.act("notice", 0.3); await say("Und die anderen fliegen alle weiter. Komisch! Ob da was drin ist?", 0.6)
	p.funke.stage(h - rs * 0.8 + r * 0.7 + Vector3.UP * 0.7, 6.0, true); c.shot(h + r * 3.5 + rs * 1.3 + Vector3.UP * 1.5, h + rs * 0.6 + Vector3.UP * 1.25, h + r * 3.1 + rs * 1.2 + Vector3.UP * 1.45, h + rs * 0.6 + Vector3.UP * 1.27, 12.0, 44, {"blur": 0.07, "fill": 1.5}); act("idle", 1.0, 0.0, 0.4); await say("Ich hole morgen mal das Fernrohr vom Dachboden, dann schauen wir nach.", 0.2, "mira"); await say("Jetzt gibt es erst mal Kakao. Willst du mir den Zirkus noch ganz genau erzählen?", 0.3, "mira"); p.act("win", 0.2); snd("nilo_happy", -4); await say("Au ja! Also, zuerst war da der Direktor mit seiner Lampe.", 0.9)
	await dip(1.0, 0.9); Game.flags["gezeigt_zirkus"] = neu; Game.flags["zirkus_fertig"] = true; Game.save_game(); await w(0.5); await fernrohr(h)

# ---------------------------------------------------------------- Am naechsten Morgen
## Durchs Fernrohr sieht man lauter eckige Lichter in der Wolke, und das Boot lernt fliegen
func fernrohr(h: Vector3) -> void:
	l.mira_da.visible = false; l.look.mood("insel"); l.turmlicht(0.01); l.wolke_an(); Sfx.music("world", 1.0); var fern: Vector3 = l.wolke.global_position; var r: Vector3 = fern - h; r.y = 0; r = r.normalized(); var rs: Vector3 = r.cross(Vector3.UP); var ry := atan2(r.x, r.z)
	# Masse aus blender/fernrohr.py und den Bewegungen "durchs": So liegt das rechte Auge genau am Glas und beide Haende an der Stange
	var fo: Vector3 = l.boden_an(h + r * 1.05); var fr := Ent.glb("fernrohr_hoch"); l.add_child(fr); fr.global_position = fo; fr.rotation.y = ry; var oben: Vector3 = fo - r * 0.948 - rs * 0.028 + Vector3.UP * 0.80; var mr: Vector3 = fo - r * 1.224 - rs * 0.079; var mh: Vector3 = l.boden_an(h - rs * 1.75 + r * 0.55); p.stage(l.boden_an(h - r * 0.4 + rs * 1.25), ry + 0.9); p.act("idle"); p.funke.stage(h + rs * 1.9 + r * 0.6 + Vector3.UP * 1.5, 5.0, true); ashore(mr, ry); act("durchs", 1.0, 0.0, 0.0)
	c.shot(fo - r * 3.6 - rs * 3.0 + Vector3.UP * 1.9, fo - r * 0.7 + Vector3.UP * 1.55, fo - r * 2.9 - rs * 2.9 + Vector3.UP * 1.8, fo - r * 0.55 + Vector3.UP * 1.62, 8.4, 46, {"blur": 0.04, "fill": 0.5}); Game.hud.black(0.0, 1.0); await w(1.5); await say("Nilo, komm mal her! Ich habe das Fernrohr gefunden, es war ganz hinten unter den Decken.", 0.3, "mira")
	# Mira stellt es fuer ihn tiefer und schiebt den Tritt davor
	fr.queue_free(); fr = Ent.glb("fernrohr"); l.add_child(fr); fr.global_position = fo; fr.rotation.y = ry; var ki := Ent.glb("tritt"); l.add_child(ki); ki.global_position = oben - Vector3.UP * 0.80; ki.rotation.y = ry
	ashore(mh, atan2((h - mh).x, (h - mh).z)); act("idle", 1.0, 1.0, 0.0); p.stage(l.boden_an(h - r * 1.35 + rs * 0.75), atan2((mh - h).x, (mh - h).z)); p.act("win"); snd("nilo_happy", -4); c.shot(mh - rs * 1.6 - r * 2.2 + Vector3.UP * 1.6, h - r * 0.4 + Vector3.UP * 1.05, mh - rs * 1.4 - r * 1.9 + Vector3.UP * 1.55, h - r * 0.4 + Vector3.UP * 1.1, 7.0, 46, {"blur": 0.07, "fill": 0.5}); await say("Darf ich mal durchgucken? Ist die Wolke noch da?", 0.2); await say("Die hat sich kein Stück bewegt. Steig auf den Tritt, ich habe es dir schon tiefer gestellt.", 0.3, "mira")
	p.stage(oben, ry); p.global_position = oben; p.act("durchs"); c.shot(oben + r * 0.1 + rs * 2.3 + Vector3.UP * 1.05, oben + r * 0.42 + Vector3.UP * 0.86, oben + r * 0.35 + rs * 1.75 + Vector3.UP * 1.05, oben + r * 0.36 + Vector3.UP * 0.90, 3.6, 42, {"blur": 0.07, "fill": 0.45}); await w(3.1)
	# Blick durchs Fernrohr
	var rund := _rundblick(); fr.visible = false; l.wolke.staerke = 1.5; l.wolke.dunkel = 1.0; p.visual.visible = false; var a: Vector3 = h + Vector3.UP * 2.0; var z: Vector3 = fern + Vector3.UP * 25.0; c.shot(a, z + rs * 14.0 + Vector3.UP * 5.0, a, z - rs * 5.0 + Vector3.UP * 1.0, 11.5, 17, {"fov1": 11.5, "hand": 0.5}); snd("whoosh", -16, 1.5); await w(2.2); await say("Da sind ganz viele Lichter drin! Und die sind alle eckig!", 0.4); await say("Eckig? Dann sind das vielleicht Fenster.", 0.4, "mira"); await say("Und da unten blinkt eins genau wie unsere Birnen!", 0.8)
	rund.queue_free(); l.wolke.staerke = 0.35; l.wolke.dunkel = 0.0; fr.visible = true; p.visual.visible = true; p.global_position = oben - r * 0.09
	c.shot(h - r * 2.6 - rs * 3.1 + Vector3.UP * 1.8, (h + mh) * 0.5 + Vector3.UP * 1.50, h - r * 2.3 - rs * 2.8 + Vector3.UP * 1.8, (h + mh) * 0.5 + Vector3.UP * 1.53, 13.0, 42, {"blur": 0.07, "fill": 0.4}); p.yaw = atan2((mh - h).x, (mh - h).z); p.play("idle", 0.2); mira.rotation.y = atan2((h - mh).x, (h - mh).z); await say("Ich will da hoch! Wir müssen nur irgendwie das Boot in die Luft kriegen.", 0.3); c.shot(h + rs * 0.55 - r * 1.9 + Vector3.UP * 1.95, mh + Vector3.UP * 1.62, h + rs * 0.4 - r * 1.65 + Vector3.UP * 1.95, mh + Vector3.UP * 1.64, 4.2, 40, {"blur": 0.10, "fill": 0.5}); act("see", 1.0, 0.0, 0.35); await say("Das Boot? Das schwimmt doch gerade mal so!", 0.4, "mira"); p.act("greet", 0.2); c.shot(h - r * 2.0 - rs * 2.2 + Vector3.UP * 1.9, h + Vector3.UP * 1.62, h - r * 1.75 - rs * 1.95 + Vector3.UP * 1.9, h + Vector3.UP * 1.64, 6.0, 40, {"blur": 0.08, "fill": 0.4}); act("idle", 1.0, 0.0, 0.4); await say("Der Zirkusdirektor hat so viele Ballons! Der leiht uns bestimmt welche.", 0.6)
	await dip(1.0, 0.6); fr.queue_free(); ki.queue_free()
	# Unten am Boot: es schwebt
	l.ballons(true); var b := Level.LIEGEPLATZ + Vector3(0, 0.9, 0); l.boat_at(b, PI / 2); mira.visible = false; p.stage(b + Vector3(-0.35, 0.52, 0), PI / 2); p.act("sit"); var bt := create_tween(); bt.tween_method(func(k: float) -> void: l.boat_at(b + Vector3.UP * (k * 1.5 + 0.12 * sin(k * 20.0)), PI / 2); l.schaukeln(); p.global_position = l.boat.to_global(Vector3(0, 0.52, -0.35)), 0.0, 1.0, 11.0); p.funke.stage(b + Vector3(2.4, 2.3, 0.4), 4.0, true)
	c.shot(b + Vector3(5.4, 0.2, 9.6), b + Vector3(0.4, 2.6, 0), b + Vector3(7.0, 0.8, 8.4), b + Vector3(0.4, 3.8, 0), 10.4, 50, {"blur": 0.03, "hand": 1.2, "fill": 0.4}); Game.hud.black(0.0, 0.7); await w(1.2); p.act("wave_sit", 0.2); snd("nilo_happy", -2); await say("Mira, guck mal! Das Boot fliegt!", 0.5); await say("Halt dich bloß gut fest da oben! Ich zeichne dir die Wolke auf die Karte.", 0.6, "mira"); snd("karte", -4)
	await dip(1.0, 0.7); bt.kill(); Game.flags["fernrohr"] = true; Game.save_game(); l.boot_heim(); l.kette3_an(true); Game.changed.emit(); _daheim(h, 2.4); Game.hud.black(0.0, 0.7); finish(0.0); await get_tree().create_timer(1.0).timeout; if Game.state == Game.State.PLAY: Game.hint.emit("Spring in den Eimer am Kran.\nMit den Ballons kommst du bis in die dicke Wolke."); await get_tree().create_timer(7.0).timeout; if Game.hud._note_raw.begins_with("Spring in den Eimer"): Game.hint.emit("")
func _rundblick() -> CanvasLayer:
	var cl := CanvasLayer.new(); cl.layer = 9; l.add_child(cl); var q := ColorRect.new(); q.set_anchors_preset(Control.PRESET_FULL_RECT); q.mouse_filter = Control.MOUSE_FILTER_IGNORE; var m := ShaderMaterial.new(); m.shader = load("res://shaders/fernrohr.gdshader"); q.material = m; cl.add_child(q); return cl

# ---------------------------------------------------------------- Eine der beiden neuen Welten ist geschafft
func geschafft(h: Vector3, w_: String) -> void:
	l.mira_da.visible = false; l.besuch_da(false); l.look.mood("abend"); var mh := _hof(8.4, -136.2); var d := mh - h; d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP); p.stage(h, atan2(d.x, d.z)); p.act("win"); ashore(mh, atan2(-d.x, -d.z)); act("idle", 1.0, 0.0, 0.0); p.funke.stage(h - s * 0.9 + Vector3.UP * 1.3, 5.0, true); var tr := w_ == "traum"; var noch: bool = not Game.flags.has("aqua_fest" if tr else "traum_fest")
	c.shot(h - d * 2.2 + s * 1.5 + Vector3.UP * 1.4, mh + Vector3.UP * 1.18, h - d * 2.0 + s * 1.3 + Vector3.UP * 1.38, mh + Vector3.UP * 1.2, 10.5, 46, {"blur": 0.09, "fill": 0.4}); snd("nilo_happy", -3); act("bend", 1.0, 0.0, 0.5); await say("Na, schlafen sie jetzt im Schlummerland?" if tr else "Na, ist das Wasser wieder klar?", 0.3, "mira")
	p.act("greet", 0.2); await say("Alle! Sogar die Königin. Die hat vorher noch mit Kissen nach mir geworfen." if tr else "Ganz klar! Und hinten wohnt eine Krake, die spielt mit acht Armen Orgel.", 0.5)
	c.shot(h - d * 0.35 + s * 0.95 + Vector3.UP * 1.25, mh + Vector3.UP * 1.36, h - d * 0.1 + s * 0.85 + Vector3.UP * 1.25, mh + Vector3.UP * 1.38, 9.4, 38, {"blur": 0.12, "fill": 0.5}); act("meet", 1.0, 3.4, 0.35); await say("Eine Königin! Und hast du zurückgeworfen?" if tr else "Mit acht Armen! Ich kann nicht mal mit zweien Blockflöte.", 0.5, "mira")
	c.shot(mh - s * 0.75 - d * 0.1 + Vector3.UP * 1.3, h + Vector3.UP * 0.92, mh - d * 0.4 - s * 0.62 + Vector3.UP * 1.25, h + Vector3.UP * 0.95, 7.4, 40, {"blur": 0.12, "fill": 0.45}); p.act("achseln" if tr else "win", 0.2); await say("Nur ganz wenig. Und ganz viele Birnen habe ich auch dabei!" if tr else "Und guck mal, wie viele Birnen in dem Filter gesteckt haben!", 0.4)
	if noch: act("idle", 1.0, 0.0, 0.3); await say("Dann schrauben wir sie rein. Danach ist %s dran, ja?" % ("das Aquarialand" if tr else "das Schlummerland"), 0.3, "mira")
	else: act("idle", 1.0, 0.0, 0.3); await say("Dann ist das jetzt die letzte Kette. Komm, schnell rein damit!", 0.3, "mira")

# ---------------------------------------------------------------- Zurueck aus der Wolke
## Es klopft: Ein muedes Schaf und ein nasser Taucher brauchen beide sofort Hilfe, und Nilo sucht sich aus, wem er zuerst hilft
func besucher(h: Vector3, alt: int, neu: int) -> void:
	l.mira_da.visible = false; l.besuch_da(false); l.look.mood("abend"); var mh := _hof(8.4, -136.2); var d := mh - h; d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP); p.stage(h, atan2(d.x, d.z)); p.act("win"); ashore(mh, atan2(-d.x, -d.z)); act("idle", 1.0, 0.0, 0.0); p.funke.stage(h - s * 0.9 + Vector3.UP * 1.3, 5.0, true); Sfx.music("world", 1.0); var erst: bool = not Game.flags.has("bin_fertig")
	if erst:
		c.shot(h - d * 2.2 + s * 1.5 + Vector3.UP * 1.4, mh + Vector3.UP * 1.18, h - d * 2.0 + s * 1.3 + Vector3.UP * 1.38, mh + Vector3.UP * 1.2, 10.5, 46, {"blur": 0.09, "fill": 0.4}); snd("nilo_happy", -3); await w(0.5); act("bend", 1.0, 0.0, 0.5); await say("Da bist du ja wieder! Und, was ist jetzt in der Wolke drin?", 0.2, "mira"); await say("Eine ganze Stadt! Mit einer Bahn auf Stelzen und einer Spielhalle, und überall leuchtet was!", 0.4)
		c.shot(mh - s * 0.75 - d * 0.1 + Vector3.UP * 1.3, h + Vector3.UP * 0.92, mh - d * 0.4 - s * 0.62 + Vector3.UP * 1.25, h + Vector3.UP * 0.95, 7.0, 40, {"blur": 0.12, "fill": 0.45}); p.act("achseln", 0.2); await say("Und alle hatten Angst vor einem Virus, dabei war das gar keiner. Der wollte nur spielen!", 0.4)
		act("meet", 1.0, 3.4, 0.35); c.shot(h - d * 0.35 + s * 0.95 + Vector3.UP * 1.25, mh + Vector3.UP * 1.36, h - d * 0.1 + s * 0.85 + Vector3.UP * 1.25, mh + Vector3.UP * 1.38, 6.0, 38, {"blur": 0.12, "fill": 0.5}); await say("Das musst du mir gleich beim Abendbrot alles erzählen. Hast du auch Birnen dabei?", 0.4, "mira")
	if neu > alt: await _einschrauben(h, l.kette3, alt, neu)
	# Es klopft, aber die beiden stehen ja draussen
	act("idle", 1.0, 0.0, 0.2); p.play("idle", 0.2); c.shot(h - d * 1.9 - s * 1.7 + Vector3.UP * 1.1, (h + mh) * 0.5 + Vector3.UP * 1.10, h - d * 1.7 - s * 1.5 + Vector3.UP * 1.08, (h + mh) * 0.5 + Vector3.UP * 1.14, 9.6, 48, {"blur": 0.07, "fill": 0.45}); await w(0.5); await say("So, jetzt gibt es Abendbrot. Heute kommt ja bestimmt keiner mehr.", 0.1, "mira")
	var tu := Level.TOWER + Vector3(0, 1.3, 5.0); for i in 3: snd("klopf", 0, 0.9 + i * 0.05); await w(0.24)
	p.act("notice", 0.1); var ty := atan2(tu.x - h.x, tu.z - h.z); p.yaw = ty; mira.rotation.y = ty; await w(0.35); var tv := Vector3(sin(ty), 0, cos(ty)); var tq := tv.cross(Vector3.UP); var ms: Vector3 = l.boden_an(h + tq * 1.25 - tv * 0.5); ashore(ms, ty); act("idle", 1.0, 0.0, 0.0); var tm: Vector3 = (h + ms) * 0.5; c.shot(tm + tv * 4.1 - tq * 0.9 + Vector3.UP * 1.3, tm + Vector3.UP * 1.26, tm + tv * 3.7 - tq * 0.7 + Vector3.UP * 1.3, tm + Vector3.UP * 1.28, 4.4, 44, {"blur": 0.08, "fill": 0.5}); await w(0.3); await say("Mira? Wer klopft denn da an unsere Tür?", 0.6); Sfx.music("", 0.6)
	var ka := _hof(-4.85, -139.55); var kb := _hof(-3.45, -139.4); var gl := _gast("volk26", ka, PI + 0.1, 1.0, "wave"); var sf := _gast("volk18", kb, PI - 0.1, 1.0, "schlaf"); _licht(tu + Vector3(-0.8, 2.0, 2.4), Color(1.0, 0.80, 0.52), 2.4, 8.0)
	c.shot(Vector3(-4.1, kb.y + 2.0, -134.9), tu + Vector3(-0.1, -0.05, 0), Vector3(-4.1, kb.y + 1.75, -135.9), tu + Vector3(-0.1, -0.15, 0), 9.4, 46, {"blur": 0.05, "fill": 0.45}); Sfx.music("suess", 0.5)
	for i in 4: snd("klopf", -1, 1.1); await w(0.13)
	await say("Hallo? Ist da wer? Aufmachen, bitte, schnell, ganz schnell, blubb!", 0.2, "gluck"); snd("klopf", -7, 0.6); await say("Nicht so laut. Ich versuche gerade, im Stehen zu schlafen.", 0.5, "nummer")
	# Hinter den beiden
	var g := _hof(-5.1, -136.3); var m := _hof(-3.0, -135.7); p.stage(g, PI); p.act("idle"); p.funke.stage(g + Vector3(-0.9, 1.4, 0), 5.0, true); ashore(m, PI - 0.15); act("idle", 1.0, 0.0, 0.0); c.shot(Vector3(-7.9, g.y + 1.5, -140.2), Vector3(-4.2, g.y + 1.0, -137.5), Vector3(-7.5, g.y + 1.45, -139.9), Vector3(-4.2, g.y + 1.0, -137.5), 4.6, 50, {"blur": 0.05, "fill": 0.45}); _spiel(gl, "idle"); await w(0.3); p.act("greet", 0.15); await say("Wir stehen hinter euch!", 0.0)
	_spiel(gl, "sorge"); _spiel(sf, "sorge"); snd("alert", -6, 1.2); var td := create_tween().set_parallel(); _tw.append(td); td.tween_property(gl, "rotation:y", -0.25, 0.3); td.tween_property(sf, "rotation:y", 0.1, 0.7); await w(1.2)
	c.shot(Vector3(-0.3, g.y + 1.5, -134.3), Vector3(-2.3, g.y + 1.2, -138.4), Vector3(-0.5, g.y + 1.45, -134.7), Vector3(-2.2, g.y + 1.2, -138.4), 4.4, 50, {"blur": 0.05, "fill": 0.45}); act("idle", 1.0, 0.0, 0.0); await say("Bommel, du sitzt doch daneben! Warum sagst du denn nichts?", 0.1, "mira"); await say("Hmpf.", 0.5, "bommel")
	# Beide zuerst
	mira.visible = false; var kk := (ka + kb) * 0.5; c.shot(kk + Vector3(0.7, 1.5, 4.1), kk + Vector3.UP * 0.95, kk + Vector3(0.4, 1.35, 3.3), kk + Vector3.UP * 0.98, 15.6, 44, {"blur": 0.07, "fill": 0.5}); _spiel(gl, "talk"); _spiel(sf, "idle"); await say("Ihr müsst mitkommen! Bei uns im Aquarialand wird das ganze Wasser trüb, ganz trüb!", 0.0, "gluck"); _spiel(gl, "idle"); _spiel(sf, "talk"); await say("Nein, zu uns ins Schlummerland. Da kann keiner mehr schlafen.", 0.1, "nummer"); _spiel(sf, "idle"); _spiel(gl, "sorge"); await say("Ich hab aber zuerst geklopft!", 0.0, "gluck"); _spiel(gl, "idle"); _spiel(sf, "gaehn"); await say("Und ich hab zuerst ge... ge... gegähnt.", 0.3, "nummer"); _spiel(sf, "schlaf"); _spiel(gl, "talk"); await say("Das zählt doch gar nicht!", 0.1, "gluck")
	# Der Helm
	c.shot(kk + Vector3(-1.0, 1.3, 3.0), kk + Vector3(0.05, 0.95, 0), kk + Vector3(-0.8, 1.25, 2.6), kk + Vector3(0.05, 0.95, 0), 7.4, 46, {"blur": 0.07, "fill": 0.5}); await say("Ich, ich bin nämlich den ganzen Meeresboden, blubb, blubb, blubb ...", 0.0, "gluck"); gl.rotation.y = 1.1; _spiel(gl, "kippen", 1.0, "idle"); await w(0.9); snd("splash", 0, 1.2); Fx.burst("splash", kb + Vector3.UP * 1.2, 1.4); await w(0.7); _spiel(sf, "talk"); await say("Siebenundvierzig, mach das Fenster zu. Es regnet rein.", 0.7, "nummer"); _spiel(sf, "schlaf"); _spiel(gl, "sorge"); gl.rotation.y = -0.1
	# Dieselben Birnen
	var mm := (g + m) * 0.5; c.shot(mm + Vector3(1.3, 1.5, -3.5), mm + Vector3(0.1, 1.2, 0), mm + Vector3(1.0, 1.45, -3.1), mm + Vector3(0.1, 1.2, 0), 4.4, 46, {"blur": 0.07, "fill": 0.5}); act("bend", 1.0, 0.0, 0.3); snd("lach", -6, 0.9); await say("Jetzt mal langsam, ihr zwei. Was ist denn bei euch passiert?", 0.3, "mira")
	c.shot(kk + Vector3(1.0, 0.9, 3.0), kk + Vector3(0, 1.15, 0), kk + Vector3(0.8, 0.85, 2.7), kk + Vector3(0, 1.2, 0), 9.4, 46, {"blur": 0.07, "fill": 0.5}); _spiel(gl, "jubel"); await say("Glühbirnen! Nach dem Sturm! Die stecken bei uns in jedem Rohr! Genau solche wie die da oben!", 0.1, "gluck"); _spiel(gl, "idle"); _spiel(sf, "talk"); await say("Bei uns hängen die auch überall. Und keiner findet den Schalter.", 0.4, "nummer"); _spiel(sf, "schlaf")
	act("see", 1.0, 0.0, 0.3); p.act("win", 0.15); snd("nilo_happy", -3); c.shot(g + Vector3(1.2, 1.0, -2.3), g + Vector3(0.2, 0.95, 0), g + Vector3(1.0, 1.0, -2.0), g + Vector3(0.2, 0.97, 0), 4.4, 42, {"blur": 0.10, "fill": 0.5}); await say("Das sind unsere! Der Sturm hat sie bis zu euch geweht!", 0.5)
	c.shot(m + Vector3(-1.1, 1.3, -2.4), m + Vector3.UP * 1.36, m + Vector3(-0.9, 1.3, -2.1), m + Vector3.UP * 1.38, 10.6, 40, {"blur": 0.11, "fill": 0.5}); act("bend", 1.0, 0.0, 0.3); mira.rotation.y = _zu(m, g) + 0.35; p.yaw = _zu(g, m) - 0.2; p.play("idle", 0.2); await say("Auf einmal geht das aber nicht. Such du dir aus, Nilo, wem du zuerst hilfst.", 0.2, "mira"); await say("Wer warten muss, bleibt so lange bei mir und kriegt einen Kakao.", 0.3, "mira")
	gl.rotation.y = 0.25; _spiel(gl, "jubel"); c.shot(ka + Vector3(0.9, 1.5, 3.0), ka + Vector3(0.45, 1.05, 0), ka + Vector3(0.7, 1.45, 2.6), ka + Vector3(0.45, 1.08, 0), 4.4, 44, {"blur": 0.09, "fill": 0.5}); await say("Kakao? Au ja! Den bitte oben rein, direkt, blubb, in den Helm!", 0.5, "gluck"); Sfx.music("world", 1.5)
	c.shot(Vector3(-4.0, g.y + 2.2, -131.8), Vector3(-4.1, g.y + 1.6, -138.0), Vector3(-2.0, g.y + 4.6, -124.0), Vector3(-4.0, g.y + 5.6, -140.0), 8.4, 48, {"ease": "io", "fill": 0.3}); await w(0.6); snd("karte", -3); await say("Ich zeichne dir beide Orte auf die Karte. Jetzt kommt erst mal rein, ihr holt euch ja was weg!", 0.3, "mira"); snd("daunela_schnarch", -10, 1.5); await say("Chrrr ...", 1.3, "nummer")
	await dip(1.0, 0.9); _abbau(); Game.flags["gezeigt_cyber"] = neu; Game.flags["bin_fertig"] = true; Game.flags["besucher"] = true; Game.save_game(); l.ketten(); l.besuch_da(true); Game.changed.emit(); _daheim(h, 2.4); Game.hud.black(0.0, 0.7); finish(0.0); await get_tree().create_timer(1.0).timeout; if Game.state == Game.State.PLAY: Game.hint.emit("Auf der Karte stehen jetzt zwei neue Orte.\nSpring in den Eimer am Kran und such dir einen aus."); await get_tree().create_timer(8.0).timeout; if Game.hud._note_raw.begins_with("Auf der Karte stehen"): Game.hint.emit("")

# ---------------------------------------------------------------- Die Insel des Lichts und der Leuchtturm als Rakete
func rakete(h: Vector3) -> void:
	await raketenabend(h); _abbau(); _heim(); r.baustelle(); l.quer = 1.0; Game.flags["rakete"] = true; Game.save_game(); Game.changed.emit(); _daheim(h, 2.4); Game.hud.black(0.0, 0.6); finish(0.0)
