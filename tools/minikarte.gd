extends Node
## Nimmt eine Welt genau von oben auf: Farben ohne Licht (<ziel>_farbe_i_j.png) und Hoehen per Strahl (<ziel>_hoehe.bin). blender/minikarte.py zeichnet daraus den Plan.
## Aufruf: godot --path . --rendering-method mobile res://tools/minikarte.tscn -- welt ziel
const PX := 1000                    # Bildpunkte je Kachel
const M := 100.0                    # Meter je Kachel
const FEIN := 0.25
## Hoehe, ab der alles weggeschnitten wird: im Aquarialand unter den Lampen, bei den beiden Hallen dahinter unter dem Dach
static func schnitt(w: String, z: float) -> float: return 160.0 if w != "aqua" else 55.9 if z > -82.0 else 24.0
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); seed(1); Game.auto_quality = false; Game.no_save = true; Game.world = a[0]; Game.entry = "test"; Game.intro_done = true; for q in ["feder", "bruecke"]: Game.flags[q] = true
	Game.lights[a[0]] = Lichter.L[a[0]].map(func(q: Dictionary) -> String: return q.id); var l: Welt = (load(Game.WELTEN[a[0]].scene) as PackedScene).instantiate(); add_child(l); Game.hud.visible = false; for i in 20: await get_tree().physics_frame
	var b := l.boden; var x0 := floorf(b.x0 - 14.0); var z0 := floorf(b.z0 - 14.0); var br := b.w * b.cell + 28.0; var ho := b.d * b.cell + 28.0; if a[0] == "aqua": x0 = -115.0; z0 = -282.0; br = 230.0; ho = 380.0
	for n: Node in l.find_children("*", "", true, false):
		if not is_instance_valid(n) or not n.is_inside_tree(): continue
		if n is CharacterBody3D or n is RigidBody3D or n is Area3D or n is AnimatableBody3D or n is Label3D or n is GPUParticles3D or n is CPUParticles3D or (n is MultiMeshInstance3D and not n is Deko) or n is Inselnacht or n is Fernsicht or n is FernCyber:
			(n as Node3D).visible = false; if n is CollisionObject3D: (n as CollisionObject3D).collision_layer = 0
		elif n is Deko: (n as Deko).visibility_range_end = 0.0
		elif n is MeshInstance3D and (n as MeshInstance3D).mesh:
			var m := n as MeshInstance3D; m.visibility_range_end = 0.0; var weg := m.global_position.y > 150.0 or m.global_position.y < -60.0; var hatte := false
			for s in m.mesh.get_surface_count():
				var q := m.get_active_material(s); if q is BaseMaterial3D and ((q as BaseMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_ALPHA or (q as BaseMaterial3D).blend_mode != BaseMaterial3D.BLEND_MODE_MIX): weg = true
				elif q is ShaderMaterial and (q as ShaderMaterial).shader and ("blend_add" in (q as ShaderMaterial).shader.code or "water" in (q as ShaderMaterial).shader.resource_path or "ALPHA =" in (q as ShaderMaterial).shader.code): weg = true
				else: hatte = true
			if weg and not hatte: m.visible = false
	get_viewport().debug_draw = Viewport.DEBUG_DRAW_UNSHADED; var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = M; c.far = 700.0; c.rotation_degrees = Vector3(-90, 0, 0); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(1, 0, 1); c.environment = e; add_child(c); c.make_current()
	var nx := ceili(br / M); var nz := ceili(ho / M)
	for j in nz: for i in nx:
		c.position = Vector3(x0 + (i + 0.5) * M, 400.0, z0 + (j + 0.5) * M)
		c.near = 400.0 - schnitt(a[0], z0 + (j + 0.5) * M); for k in 3: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s_farbe_%d_%d.png" % [a[1], i, j])
	var raum := l.get_world_3d().direct_space_state; var w := int(br / FEIN); var d := int(ho / FEIN); var f := FileAccess.open(a[1] + "_hoehe.bin", FileAccess.WRITE); f.store_string("%06d%06d" % [w, d]); f.store_float(x0); f.store_float(z0); var s := PhysicsRayQueryParameters3D.new(); s.collision_mask = 1; var reihe := PackedFloat32Array(); reihe.resize(w); var art := PackedByteArray(); art.resize(w)
	for j in d:
		for i in w:
			var x := x0 + (i + 0.5) * FEIN; var z := z0 + (j + 0.5) * FEIN; s.from = Vector3(x, schnitt(a[0], z), z); s.to = Vector3(x, -20, z); var t := raum.intersect_ray(s); reihe[i] = t.position.y if t else -99.0; art[i] = b.art(x, z); if a[0] == "aqua" and absf(reihe[i] - b.hoehe(x, z)) > 1.2: art[i] = 0      # steht etwas auf dem Kies, behaelt es seine eigene Farbe
		f.store_buffer(reihe.to_byte_array()); f.store_buffer(art)
	f.close(); print("PLAN ", a[0], " ", x0, " ", z0, " ", br, " ", ho, " ", nx, "x", nz); get_tree().quit()
