extends "res://tests/bot.gd"
## Spielt echte Szenen in fester Spielzeit (--fixed-fps 60) und speichert Einzelbilder.
## Dazwischen wird nicht gezeichnet; das geht nur mit --fixed-fps und solange es keine GPU-Partikel gibt.
var out := ""
var n := 0
var tag := ""

func _ready() -> void:
	seed(1); Game.auto_quality = false; var a := OS.get_cmdline_user_args(); tag = a[0]; out = a[1]
	l = (load("res://scenes/level_01.tscn") as PackedScene).instantiate(); add_child(l); p = l.player; _draw(false)
	if tag in ["sache", "ende"]: Game.hud._title.modulate.a = 0; Game.hud._title.position.x = 9999; Game.hud.iris_in(0.1); p.st = Nilo.S.NORMAL; Game.cam.make_current(); Game.state = Game.State.PLAY
	await call(tag); print("FILM ", tag, " bilder=", n); get_tree().quit()
func sec(s: float) -> void: for i in int(s * 60): await get_tree().process_frame
func snap() -> void:
	var t0 := Time.get_ticks_msec(); _draw(true)
	for i in 3: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s_%02d.png" % [out, tag, n]); n += 1; _draw(false); print("bild ", n, " bei ", t0, " ms, gezeichnet in ", Time.get_ticks_msec() - t0, " ms")
func _draw(on: bool) -> void: RenderingServer.render_loop_enabled = on; get_viewport().disable_3d = not on
func shots(t: Array) -> void: for s: float in t: await sec(s); await snap()

func intro() -> void: await shots([2.5]); Game.hud.tapped.emit(); await shots([3.0, 5.0, 3.6, 3.4, 3.0, 2.2, 2.6])
func spiel() -> void:
	await put(0.3, 2.0, 10.5); await snap(); Game.move_touch = Vector2(0, -1); await shots([0.7]); press("jump"); await shots([0.22]); rel("jump"); await sec(0.8); stop()
	await put(-3, 3.4, -24, PI); Game.move_touch = Vector2(0.3, -1); await sec(0.4); press("pound"); await _f(1); rel("pound"); await shots([0.12]); stop(); await sec(1.0)
	await put(2, 3.4, -24, PI); press("throw"); await _f(1); await shots([0.2]); rel("throw"); await sec(1); press("jump"); await sec(0.7); rel("jump"); press("jump"); await shots([0.4]); rel("jump")
	Game.hud.toggle_pause(); await snap()
func sache() -> void: await put(-7, 6.4, -37.5, PI); await sec(0.3); Game.cam.snap(0.0); await go(-9.0, -38.2, 0.3, 2.0); await shots([1.2, 3.0, 4.0])
func kampf() -> void: p.inv = 9999; await put(-6, 15.8, -124.5); go(-5, -127.0, 0.6); await shots([2.0, 1.2, 1.5, 1.5])
func ende() -> void: await put(-4, 16, -130); l.ending(); await shots([2.0, 4.5, 4.5, 3.0, 5.0, 4.0, 4.0, 7.0])
func posen() -> void:
	await put(0.3, 2.0, 11.5, 0.0); Game.state = Game.State.CUTSCENE; p.st = Nilo.S.LOCK; Game.hud._play_ui.visible = false; var o := p.global_position; l._cut.fov = 34; l._cut.make_current()
	for a: String in ["idle", "run", "jump", "hover", "dash", "wall", "throw", "pound", "sit", "win"]:
		p.play(a, 0.0); await sec(0.3); l._cut.global_position = o + Vector3(1.9, 1.3, 3.0); l._cut.look_at(o + Vector3.UP * 0.65); await snap()
func schlaf() -> void:
	await put(0.3, 2.0, 11.5, PI); Game.state = Game.State.CUTSCENE; p.st = Nilo.S.LOCK; Game.hud._play_ui.visible = false; var o := p.global_position; l._cut.fov = 40; l._cut.make_current(); p.play("sleep", 0.0); await sec(0.5)
	l._cut.global_position = o + Vector3(2.7, 0.5, 0.9); l._cut.look_at(o + Vector3(0, 0.25, 0.45)); await snap(); p.play("wake", 0.1); await sec(0.8); await snap()
## GPU-Last an typischen Stellen: Zeichenaufrufe und Dreiecke je Qualitaetsstufe
func last() -> void:
	for q in [2, 1, 0]:
		Game.quality = q; Game.apply_quality()
		for v: Array in [["Strand", 0.3, 2.0, 10.5, PI], ["Wiese", 2, 3.4, -22, PI], ["Ruinen", 30, 10.6, -80, PI], ["Turm", -8, 15.8, -122, PI]]:
			await put(v[1], v[2], v[3], v[4]); _draw(true)
			for i in 3: await RenderingServer.frame_post_draw
			print("LAST q%d %s aufrufe=%d dreiecke=%dk" % [q, v[0], Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000)]); _draw(false)
	n = 12
