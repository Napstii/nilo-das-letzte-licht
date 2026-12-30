extends Node
## Bildtest: laedt das Level und speichert Ansichten. Aufruf: tools/shots.sh <Name...>
const V := {
	"turmblock": [Vector3(5.5, 6.2, -29.5), Vector3(15.5, 5.6, -39.5)], "buecher": [Vector3(27.5, 9.0, -39.0), Vector3(36, 8.0, -49)], "loch": [Vector3(32.6, 7.2, -45.0), Vector3(35.4, 7.0, -48.4)], "knopf_rot": [Vector3(35.6, 8.6, -56.0), Vector3(41.5, 7.0, -54.0)], "klingel": [Vector3(22, 17.4, -78), Vector3(11, 14.6, -84.5)], "bruecke": [Vector3(11, 13.6, -87.5), Vector3(-8, 12.0, -94)], "hof": [Vector3(2.5, 18.4, -125.5), Vector3(12, 16.6, -136)], "kran": [Vector3(11.5, 17.6, -128.5), Vector3(17.6, 16.4, -133.8)],
	"start": [Vector3(3, 3.4, 17), Vector3(-0.5, 4.2, -10)], "nilo": [Vector3(1.5, 2.6, 7.9), Vector3(0.2, 2.3, 10.5)], "wiese": [Vector3(8, 6.5, -16), Vector3(-2, 4, -34)], "grummel": [Vector3(5, 4.4, -24.5), Vector3(6, 3.6, -28)], "huegel": [Vector3(0, 7.5, -29), Vector3(-9, 6.5, -38)],
	"muehle": [Vector3(27, 10, -37), Vector3(42, 9, -54)], "nadel": [Vector3(57, 17, -58), Vector3(46, 11.5, -70)], "ruinen": [Vector3(37, 14.5, -76), Vector3(18, 12, -88)], "knopf": [Vector3(-12, 16, -88), Vector3(-26, 13.5, -97)], "turm": [Vector3(-12, 18.5, -116), Vector3(-4, 24, -145)], "boss": [Vector3(-9, 17.5, -124), Vector3(-4, 17, -132)], "weit": [Vector3(60, 38, 10), Vector3(5, 8, -80)]}
const S := {
	"ankunft": [Vector3(9, 2.0, 168), Vector3(-2, 7, 60)], "strand": [Vector3(3.5, 3.6, 104), Vector3(-1, 3.4, 80)], "dorf": [Vector3(5, 7.0, 62), Vector3(-1, 6.0, 34)], "platz": [Vector3(9, 5.2, 50), Vector3(-6, 5.2, 33)], "bruecke": [Vector3(9, 6.0, 14), Vector3(-2, 4.0, -12)], "fluss": [Vector3(20, 8, 6), Vector3(52, 5, -8)], "wald": [Vector3(-47, 5.4, 35.5), Vector3(-80, 6, 33)], "lichtung": [Vector3(-79, 8, 17), Vector3(-90, 5, 28)],
	"gelee": [Vector3(42, 10, 60), Vector3(76, 9, 42)], "gelee2": [Vector3(68, 13, 62), Vector3(82, 11, 40)], "werk": [Vector3(56, 11, -38), Vector3(84, 9, -58)], "berg": [Vector3(-38, 13, -30), Vector3(-78, 14, -64)], "krater": [Vector3(-90, 27, -55), Vector3(-79, 19, -66)], "torte": [Vector3(6, 7, -22), Vector3(0, 21, -78)], "torte1": [Vector3(20, 17, -46), Vector3(-2, 20, -66)], "boss": [Vector3(5, 38, -66), Vector3(0, 35, -80)], "weit": [Vector3(70, 52, 96), Vector3(-6, 8, -10)], "oben": [Vector3(0, 175, 70), Vector3(0, 0, -12)], "eiland": [Vector3(-42, 5, 92), Vector3(-90, 3, 94)], "taktweg": [Vector3(24, 9, -104), Vector3(42, 5, -120)]}
func _ready() -> void:
	print("start ", Time.get_ticks_msec()); get_viewport().disable_3d = true; RenderingServer.render_loop_enabled = false      # gezeichnet wird nur kurz vor jedem Bild; braucht --fixed-fps
	var a := OS.get_cmdline_user_args(); var out := a[0]; var names: Array = Array(a.slice(1)).filter(func(x: String) -> bool: return not x.begins_with("--")); if names.is_empty(): names = V.keys()
	Game.no_save = true; if OS.has_environment("HEIM"): Game.intro_done = true; for i: Dictionary in Lichter.alle("suess").slice(0, int(OS.get_environment("HEIM"))): Game.add_light("suess", i.id)
	var w := OS.get_environment("WELT"); var A := S if w == "suess" else V; Game.world = w if w != "" else "insel"; if w == "suess": Game.entry = "test"
	var l := (load(Game.WELTEN[Game.world].scene) as PackedScene).instantiate() as Welt; add_child(l); print("da ", Time.get_ticks_msec()); await get_tree().create_timer(1.0).timeout; print("bereit ", Time.get_ticks_msec()); Game.state = Game.State.CUTSCENE; Game.hud.visible = false
	var cam := Camera3D.new(); cam.far = 900; l.add_child(cam)
	for n: String in names:
		if n.begins_with("karte"): _karte(l, n)
		if A.has(n): cam.fov = 55; cam.global_position = A[n][0]; cam.look_at(A[n][1]); cam.make_current(); if w == "suess": await get_tree().create_timer(0.7).timeout
		get_viewport().disable_3d = n.begins_with("karte"); RenderingServer.render_loop_enabled = true
		for i in 5: await RenderingServer.frame_post_draw
		RenderingServer.render_loop_enabled = false; get_viewport().disable_3d = true; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n]); print(n, " ", Time.get_ticks_msec())
	get_tree().quit()

## karte, karte_lat (Laternen), karte_reise: die Karte so, wie man sie im Spiel sieht
func _karte(l: Welt, n: String) -> void:
	Game.state = Game.State.PLAY; Game.hud.visible = true; Game.buttons = 43; Game.set_device("pad" if n == "karte" else "touch"); for q: Checkpoint in l.laternen(): q.lit = true
	if l.welt == "suess": for id: String in ["strand1", "dorf1", "dorf3", "wald2", "gelee1"]: Game.add_light("suess", id)
	Game.tips.append("suess:berg1"); Game.tips.append("suess:fluss1"); Game.hud.karte._tab = "laternen" if n == "karte_lat" else "lichter"; Game.hud.karte.visible = false; Game.hud.karte.oeffne("reise" if n == "karte_reise" else "welt")
	if n == "karte_lat": var kq := Game.hud.karte; kq._visier(l.laternen()[int(OS.get_environment("Q")) if OS.has_environment("Q") else 2]); kq._ziel_t = -2.0
	Game.hud.karte.modulate.a = 1.0; get_tree().paused = false
