extends Node
## Bilder aus einem Spielhallen-Spiel: -- Spiel1 ausgabe sek sek ...   Die Bot-Steuerung kommt aus tests/bot.gd
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); seed(3); Game.auto_quality = false; Game.no_save = true; Game.world = "cyber"; Game.entry = "test"; Game.n0l1 = true; Game.aufsaetze = ["kugeln", "hand", "zeit"]; Game.aufsatz = "zeit"; Game.state = Game.State.PLAY
	var l := (load(Game.WELTEN["cyber"].scene) as PackedScene).instantiate(); l.set("fast", true); add_child(l); get_viewport().disable_3d = true; for i in 20: await get_tree().process_frame
	Game.state = Game.State.PLAY; Game.hud.iris_in(0.0); var ar := l.get_node(a[0]) as Arena; var b := load("res://tests/bot.gd").new() as Node; b.set_process(false); b.set("p", l.player); b.set("l", l); var t := 0.0; var k := 2
	for q: Automat in l.find_children("Automat*", "", true, false): if q.spiel == a[0]: ar.rein(q)
	b.set_meta("nur_helfer", true); add_child(b); if b.has_method("spiel_ki"): b.call("spiel_ki", ar)
	while k < a.size():
		await get_tree().process_frame; t += get_process_delta_time()
		if t >= float(a[k]): get_viewport().disable_3d = false; for i in 3: await RenderingServer.frame_post_draw
		if t >= float(a[k]): get_viewport().get_texture().get_image().save_png("%s_%02d.png" % [a[1], k - 2]); k += 1; get_viewport().disable_3d = true
	get_tree().quit()
