extends Node
## Misst Ladezeit und Rechenzeit je Bild ohne Zeichnen: godot --headless --fixed-fps 60 res://tests/mess.tscn -- <welt> --fast
func _ready() -> void:
	RenderingServer.render_loop_enabled = false; Game.no_save = true; Game.world = OS.get_cmdline_user_args()[0]; Game.entry = "test"; var t := Time.get_ticks_msec(); var s: PackedScene = load(Game.WELTEN[Game.world].scene); print("laden ", Time.get_ticks_msec() - t); t = Time.get_ticks_msec(); var l := s.instantiate(); print("bauen ", Time.get_ticks_msec() - t, " knoten ", l.get_child_count()); t = Time.get_ticks_msec(); add_child(l); print("bereit ", Time.get_ticks_msec() - t)
	for k in 4:
		t = Time.get_ticks_msec(); var a := 0.0; var b := 0.0
		for i in 30: await get_tree().process_frame; a += Performance.get_monitor(Performance.TIME_PROCESS); b += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
		print("30 Bilder: %d ms  process %.2f ms  physik %.2f ms" % [Time.get_ticks_msec() - t, a / 30 * 1000, b / 30 * 1000])
	get_tree().quit()
