extends Node
## Bilder aus einer Welt von festen Kameras. Aufruf: -- welt lichter ausgabe "x,y,z>tx,ty,tz[>fov]" ...
func _ready() -> void:
	seed(1); var a := OS.get_cmdline_user_args(); Game.auto_quality = false; Game.no_save = true; Game.world = a[0]; Game.entry = "test"; var n := int(a[1]); Game.lights[a[0]] = Lichter.L[a[0]].map(func(q: Dictionary) -> String: return q.id).slice(0, n); if OS.has_environment("OHNE"): (Game.lights[a[0]] as Array).erase(OS.get_environment("OHNE"))
	if OS.has_environment("MERK"):
		Game.intro_done = true
		for q in OS.get_environment("MERK").split(","): Game.flags[q] = true
	var l := (load(Game.WELTEN[a[0]].scene) as PackedScene).instantiate(); add_child(l); await get_tree().process_frame; Game.hud.visible = false; Game.hud.black(0.0, 0.0); var c := Camera3D.new(); c.far = 1200; add_child(c)
	if OS.has_environment("WO"): for k: Node in l.find_children("*", "", true, false): if k is Node3D and k.get_script() and str(k.get_script().get_global_name()) in OS.get_environment("WO").split(","): print("WO ", k.get_script().get_global_name(), " ", k.name, " ", k.global_position.snappedf(0.1), " ", snappedf(k.global_rotation_degrees.y, 1.0))
	get_viewport().disable_3d = true; for i in 20: await get_tree().process_frame
	# WART=schoko:3.0,clown:2.0  Nilo mit dieser Bemalung, so viele Sekunden in seiner Warte-Bewegung; Kamera schraeg vor ihm
	if OS.has_environment("WART"):
		var p: Nilo = Game.player; var nr := 0; Game.state = Game.State.PLAY; for i in 90: await get_tree().physics_frame
		for e in OS.get_environment("WART").split(","):
			var w := e.split(":"); Game.farbe = w[0]; Game.hut = w[2] if w.size() > 2 else ""; p.anziehen(Game.hut, w[0]); p._idle_t = 14.0; await get_tree().physics_frame; await get_tree().create_timer(float(w[1])).timeout
			var vor := p.visual.global_basis.z; vor.y = 0; vor = vor.normalized(); var g := p.global_position; c.position = g + vor.rotated(Vector3.UP, 0.55) * 2.5 + Vector3.UP * 1.25; c.look_at(g + Vector3.UP * 0.75); c.fov = 42; c.make_current(); get_viewport().disable_3d = false
			for k in 4: await RenderingServer.frame_post_draw
			print("WART ", w[0], " ", p.anim.current_animation, " ", snappedf(p.anim.current_animation_position, 0.01)); get_viewport().get_texture().get_image().save_png("%s_w%02d.png" % [a[2], nr]); nr += 1; get_viewport().disable_3d = true; p._idle_t = 0.0; for i in 40: await get_tree().physics_frame
	for i in range(3, a.size()):
		if a[i].begins_with("@"):                                     # @x,y,z,yaw[>text]: so, wie man es beim Spielen sieht, mit Anzeige
			var q := a[i].substr(1).split(">")[0].split_floats(","); var p: Nilo = Game.player; Game.state = Game.State.PLAY; Game.hud._title.visible = false; Game.hud.visible = true; Game.set_device(OS.get_environment("GERAET") if OS.has_environment("GERAET") else "key"); p.teleport(Vector3(q[0], q[1], q[2]), q[3]); Game.cam.snap(q[3] + PI); Game.cam.make_current()
			for e in OS.get_environment("GEMERKT").split(",", false): if not a[0] + ":" + e in Game.gemerkt: Game.tips.append(a[0] + ":" + e); Game.gemerkt.append(a[0] + ":" + e)
			for k in 80: await get_tree().physics_frame
			if a[i].contains(">ziel"): Game.zeig_ziel()
			if a[i].contains(">karte"): Game.hud.karte.oeffne()
			for k in 50: await get_tree().process_frame
			get_viewport().disable_3d = false; for k in 4: await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s_%02d.png" % [a[2], i - 3]); get_viewport().disable_3d = true
			if Game.hud.karte.visible: Game.hud.karte.schliesse()
			continue
		var t := a[i].split(">"); var v := func(s: String) -> Vector3: var q := s.split_floats(","); return Vector3(q[0], q[1], q[2])
		c.position = v.call(t[0]); c.look_at(v.call(t[1]), Vector3.FORWARD if t[0].split(",")[0] == t[1].split(",")[0] and t[0].split(",")[2] == t[1].split(",")[2] else Vector3.UP); c.fov = float(t[2]) if t.size() > 2 else 60.0; c.make_current(); get_viewport().disable_3d = false
		for k in 4: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s_%02d.png" % [a[2], i - 3]); get_viewport().disable_3d = true
	get_tree().quit()
