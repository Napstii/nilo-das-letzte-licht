extends Node3D
## Animations-Lichtpult: <ordner> <modell> <seite|vorn> <animation...> -> je Animation ein Bildstreifen mit 10 Phasen
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var out := a[0]; var m := (load("res://assets/models/%s.glb" % a[1]) as PackedScene).instantiate() as Node3D; add_child(m)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(0.62, 0.66, 0.70); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(0.7, 0.75, 0.85); e.environment.ambient_light_energy = 0.6; add_child(e)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-50, 40, 0); s.shadow_enabled = true; add_child(s); var f := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(12, 12); f.mesh = p; var sm := StandardMaterial3D.new(); sm.albedo_color = Color(0.5, 0.45, 0.4); f.material_override = sm; add_child(f)
	var big := 1.0 if a[1] == "nilo" else (1.35 if a[1] == "mira" else 0.9); var c := Camera3D.new(); c.fov = 30; add_child(c); var side := {"seite": Vector3(3.6, 0.7, 0.0), "vorn": Vector3(1.6, 0.9, 3.1), "hinten": Vector3(-2.4, 1.2, -2.6)}[a[2]] as Vector3; var ho := float(OS.get_environment("H")) if OS.get_environment("H") != "" else 0.62 * big; var na := float(OS.get_environment("D")) if OS.get_environment("D") != "" else 1.0; c.position = side * big * na + Vector3.UP * (0.1 + ho - 0.62 * big); c.look_at(Vector3(0, ho, 0)); c.make_current()
	var pl := m.find_child("AnimationPlayer", true, false) as AnimationPlayer; pl.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for n: String in a.slice(3):
		if not pl.has_animation(n): print("FEHLT ", n, " in ", pl.get_animation_list()); continue
		pl.play(n); var l := pl.get_animation(n).length; var im := Image.create(10 * 256, 288, false, Image.FORMAT_RGB8)
		for i in 10:
			pl.seek(l * i / (10.0 if pl.get_animation(n).loop_mode else 9.0), true)
			for k in 2: await RenderingServer.frame_post_draw
			var g := get_viewport().get_texture().get_image(); g.convert(Image.FORMAT_RGB8); im.blit_rect(g, Rect2i(0, 0, 256, 288), Vector2i(i * 256, 0))
		im.save_png("%s/%s_%s_%s.png" % [out, a[1], n, a[2]])
	get_tree().quit()
