extends Node
## Bilder aus einer Welt von festen Kameras. Aufruf: -- welt lichter ausgabe "x,y,z>tx,ty,tz[>fov]" ...
func _ready() -> void:
	seed(1); var a := OS.get_cmdline_user_args(); Game.auto_quality = false; Game.no_save = true; Game.world = a[0]; Game.entry = "test"; var n := int(a[1]); Game.lights[a[0]] = Lichter.L[a[0]].map(func(q: Dictionary) -> String: return q.id).slice(0, n); if OS.has_environment("OHNE"): (Game.lights[a[0]] as Array).erase(OS.get_environment("OHNE"))
	var l := (load(Game.WELTEN[a[0]].scene) as PackedScene).instantiate(); add_child(l); await get_tree().process_frame; Game.hud.visible = false; Game.hud.black(0.0, 0.0); var c := Camera3D.new(); c.far = 1200; add_child(c)
	if OS.has_environment("WO"): for k: Node in l.find_children("*", "", true, false): if k is Node3D and k.get_script() and str(k.get_script().get_global_name()) in OS.get_environment("WO").split(","): print("WO ", k.get_script().get_global_name(), " ", k.name, " ", k.global_position.snappedf(0.1), " ", snappedf(k.global_rotation_degrees.y, 1.0))
	get_viewport().disable_3d = true; for i in 20: await get_tree().process_frame
	for i in range(3, a.size()):
		var t := a[i].split(">"); var v := func(s: String) -> Vector3: var q := s.split_floats(","); return Vector3(q[0], q[1], q[2])
		c.position = v.call(t[0]); c.look_at(v.call(t[1]), Vector3.FORWARD if t[0].split(",")[0] == t[1].split(",")[0] and t[0].split(",")[2] == t[1].split(",")[2] else Vector3.UP); c.fov = float(t[2]) if t.size() > 2 else 60.0; c.make_current(); get_viewport().disable_3d = false
		for k in 4: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s_%02d.png" % [a[2], i - 3]); get_viewport().disable_3d = true
	get_tree().quit()
