extends Node3D
## Modellschau: stellt Modelle nebeneinander und speichert ein Bild.  godot ... res://tests/schau.tscn -- ziel.png abstand modell...
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_SKY; var sky := Sky.new(); var pm := ShaderMaterial.new(); pm.shader = load("res://shaders/sky.gdshader"); pm.set_shader_parameter("pano", load("res://assets/textures/sky.hdr")); sky.sky_material = pm; e.sky = sky; e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; we.environment = e; add_child(we)
	var s := DirectionalLight3D.new(); s.basis = Basis.looking_at(Vector3(0.5, -0.8, -0.5)); s.shadow_enabled = true; add_child(s); var lk := Look.new(); add_child(lk); lk.setup(we, s)
	var gr := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(300, 300); gr.mesh = pl; var gm := StandardMaterial3D.new(); gm.albedo_color = Color(0.55, 0.52, 0.48); gr.material_override = gm; gr.position.y = -0.02; add_child(gr)
	var gap := float(a[1]); var names := Array(a.slice(2)).filter(func(n: String) -> bool: return not n.begins_with("--")); var cols := ceili(sqrt(names.size() * 2.0)); var rows := ceili(names.size() / float(cols))
	for i in names.size():
		var q: PackedStringArray = String(names[i]).split(":"); var n := Ent.glb(q[0]); add_child(n); n.position = Vector3((i % cols - (cols - 1) / 2.0) * gap, float(OS.get_environment("HOCH")), (i / cols) * gap * 0.95); n.rotation.y = -0.35 if q[0] != "gelaende" else 0.0
		var ap := n.find_child("AnimationPlayer", true, false) as AnimationPlayer; if ap: ap.play(q[1] if q.size() > 1 else "idle"); ap.seek(float(q[2]) if q.size() > 2 else 0.2, true); ap.pause()
	var c := Camera3D.new(); c.fov = 34; add_child(c); var w := cols * gap; var h := (rows - 1) * gap * 0.95; c.position = Vector3(0, w * 0.55 + h * 0.4, h * 0.5 + w * 1.05 + h * 0.5); c.look_at(Vector3(0, gap * 0.18, h * 0.46)); c.make_current()
	for i in 8: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(a[0]); print("SCHAU ", a[0]); get_tree().quit()
