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
	if OS.has_environment("EXPR"): for t in OS.get_environment("EXPR").split(";"): var x := Expression.new(); x.parse(t); x.execute([], l); print("EXPR ", t, " ", x.get_error_text())      # zum Ausprobieren: Ausdruecke auf der Welt
	# WART=schoko:3.0,clown:2.0  Nilo mit dieser Bemalung, so viele Sekunden in seiner Warte-Bewegung; Kamera schraeg vor ihm
	if OS.has_environment("WART"):
		var p: Nilo = Game.player; var nr := 0; Game.state = Game.State.PLAY; for i in 90: await get_tree().physics_frame
		for e in OS.get_environment("WART").split(","):
			var w := e.split(":"); Game.farbe = w[0]; Game.hut = w[2] if w.size() > 2 else ""; p.anziehen(Game.hut, w[0]); p._idle_t = 14.0; await get_tree().physics_frame; await get_tree().create_timer(float(w[1])).timeout
			var vor := p.visual.global_basis.z; vor.y = 0; vor = vor.normalized(); var g := p.global_position; c.position = g + vor.rotated(Vector3.UP, 0.55) * 2.5 + Vector3.UP * 1.25; c.look_at(g + Vector3.UP * 0.75); c.fov = 42; c.make_current(); get_viewport().disable_3d = false
			for k in 4: await RenderingServer.frame_post_draw
			print("WART ", w[0], " ", p.anim.current_animation, " ", snappedf(p.anim.current_animation_position, 0.01)); get_viewport().get_texture().get_image().save_png("%s_w%02d.png" % [a[2], nr]); nr += 1; get_viewport().disable_3d = true; p._idle_t = 0.0; for i in 40: await get_tree().physics_frame
	# ROT=1  jede Gruppe roter Muenzen aus der Richtung mit der freiesten Sicht, Nummer oben links
	if OS.has_environment("ROT"):
		var sch := Label.new(); sch.add_theme_font_size_override("font_size", 60); sch.add_theme_constant_override("outline_size", 16); sch.position = Vector2(12, 0); var cl := CanvasLayer.new(); cl.layer = 100; add_child(cl); cl.add_child(sch); var raum: PhysicsDirectSpaceState3D = c.get_world_3d().direct_space_state; var gr: Array = RoteOrte.ORTE[a[0]]
		var nur := Array(OS.get_environment("ROT").split(",")).map(func(s: String) -> int: return int(s)) if "," in OS.get_environment("ROT") else range(gr.size())
		for g: int in nur:
			var m := Vector3.ZERO; for p: Vector3 in gr[g]: m += p / gr[g].size()
			var best := -1.0; var bo := m + Vector3(0, 2, 6); for q in 24: for h: float in [1.8, 3.6]:
				var o := m + Vector3(sin(TAU * q / 24) * 6.6, h, cos(TAU * q / 24) * 6.6); var s := 0.0
				for p: Vector3 in gr[g]: var t := raum.intersect_ray(PhysicsRayQueryParameters3D.create(p, o)); s += 1.0 if t.is_empty() else 0.0
				var z := raum.intersect_ray(PhysicsRayQueryParameters3D.create(m, o + (o - m) * 0.15)); s = s / gr[g].size() * 3.0 + (1.0 if z.is_empty() else 0.0) + (0.25 if h < 2.0 else 0.0); if s > best: best = s; bo = o
			c.position = bo; c.look_at(m); c.fov = 58; c.make_current(); sch.text = str(g); Game.player.global_position = m + Vector3(0, 60, 0); get_viewport().disable_3d = false
			for k in 4: await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s_r%02d.png" % [a[2], g]); get_viewport().disable_3d = true
	for i in range(3, a.size()):
		if a[i].begins_with("@"):                                     # @x,y,z,yaw[>text]: so, wie man es beim Spielen sieht, mit Anzeige
			var q := a[i].substr(1).split(">")[0].split_floats(","); var p: Nilo = Game.player; Game.state = Game.State.PLAY; Game.hud._title.visible = false; Game.hud.visible = true; Game.set_device(OS.get_environment("GERAET") if OS.has_environment("GERAET") else "key"); p.teleport(Vector3(q[0], q[1], q[2]), q[3]); Game.cam.snap(q[3] + PI); Game.cam.make_current()
			for e in OS.get_environment("GEMERKT").split(",", false): if not a[0] + ":" + e in Game.gemerkt: Game.tips.append(a[0] + ":" + e); Game.gemerkt.append(a[0] + ":" + e)
			for k in 80: await get_tree().physics_frame
			if a[i].contains(">schirm"):                               # Nachtschirm auf, N Bilder warten: >schirm[:N]
				if not "schirm" in Game.aufsaetze: Game.aufsaetze.append("schirm")
				Game.aufsatz = "schirm"; Game.n0l1 = true; p.mit_n0l1(); p.n0l1.setze("schirm"); p.schirm.los(); var sw := a[i].split(">schirm")[1].split(">")[0]; for k in (int(sw.substr(1)) if sw.begins_with(":") else 50): await get_tree().physics_frame
			if a[i].contains(">ziel"): Game.zeig_ziel()
			if OS.has_environment("HERZEN"): Game.herzen = Array(OS.get_environment("HERZEN").split(",")); Game.buttons = 1234; p.hp = Game.hp_max() - 1; Game.changed.emit()
			if a[i].contains(">karte"): Game.buttons = 1234; Game.rote[a[0]] = range(int(OS.get_environment("ROTE"))); Game.hud.karte.oeffne()
			if a[i].contains(">laden"):                                # >laden:zeile[:kauf]  mit ROTE=n roten Muenzen in der Kasse
				var o := a[i].split(">laden")[1].split(":"); var bl: Ladenbild = Game.hud.laden; Game.buttons = 87; Game.rote = {}; var geld := int(OS.get_environment("ROTE")); if geld > 0: Game.rote[Game.world] = range(mini(geld, 100))
				if geld > 100: Game.rote["insel"] = range(geld - 100)
				var la: Laden = l.get_node("Laden"); if not bl.visible: la.frei = false; la.bedienen()
				for k in 90: await get_tree().physics_frame
				var kn := bl._liste.get_child(int(o[1])) as Button; kn.grab_focus(); for k in 90: await get_tree().physics_frame
				if o.size() > 2:
					kn.pressed.emit(); for k in (int(o[3]) if o.size() > 3 else 44): await get_tree().physics_frame
			for k in (0 if a[i].contains(":kauf") else 50): await get_tree().process_frame
			get_viewport().disable_3d = false; for k in 4: await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s_%02d.png" % [a[2], i - 3]); get_viewport().disable_3d = true
			if Game.hud.karte.visible: Game.hud.karte.schliesse()
			continue
		var t := a[i].split(">"); var v := func(s: String) -> Vector3: var q := s.split_floats(","); return Vector3(q[0], q[1], q[2])
		c.position = v.call(t[0]); c.look_at(v.call(t[1]), Vector3.FORWARD if t[0].split(",")[0] == t[1].split(",")[0] and t[0].split(",")[2] == t[1].split(",")[2] else Vector3.UP); c.fov = float(t[2]) if t.size() > 2 else 60.0; c.make_current(); get_viewport().disable_3d = false
		for k in 4: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s_%02d.png" % [a[2], i - 3]); get_viewport().disable_3d = true
	get_tree().quit()
