extends "res://tools/build_traum.gd"
## Baut scenes/aqua.scn. Aufruf: godot --headless --fixed-fps 60 --path . res://tools/build_aqua.tscn
const WASSER := 40.0
const RAND := 47.0

func umgebung() -> void:
	super(); var pm := ((lvl.get_node("Umgebung") as WorldEnvironment).environment.sky.sky_material as ShaderMaterial); pm.shader = load("res://shaders/sky.gdshader"); pm.set_shader_parameter("pano", load("res://assets/textures/sky.hdr"))
func build() -> void:
	rng.seed = 117; lvl = Node3D.new(); lvl.name = "Aqua"; lvl.set_script(load("res://scripts/aqua.gd")); umgebung()
	var ms: Array = []; var gl := glb("gelaende_aqua", Vector3.ZERO); gl.name = "Gelaende"
	for m: MeshInstance3D in gl.find_children("*", "MeshInstance3D", true, false): ms.append([m, m.position])
	belegt.clear(); bo = Boden.aus(ms, -101, -81, 101, 81); print("boden ", ResourceSaver.save(bo, "res://assets/welt/boden_aqua.res", ResourceSaver.FLAG_COMPRESS)); lvl.set("boden", load("res://assets/welt/boden_aqua.res"))
	becken()
	ent(Nilo.new(), "Nilo", Vector3(0, 30.0, 30)); glb("boat", Vector3(6.5, 39.85, 70.0), 0, 1.6).name = "Boot"
	lvl.set_meta("wege", wege); lvl.set_meta("ringe", ringe); var ps := PackedScene.new(); var er := ps.pack(lvl); print("pack ", er); print("save ", ResourceSaver.save(ps, "res://scenes/aqua.scn", ResourceSaver.FLAG_COMPRESS)); get_tree().quit()
func becken() -> void:
	for n: String in ["becken_glas", "becken_rahmen", "becken_rueckwand"]: glb(n, Vector3.ZERO).name = n.capitalize().replace(" ", "")
	for i in 7: glb("lampenbalken", Vector3((i - 3) * 29.4, 56.0, -20.0))
	for s in [-1, 1]: glb("lampenbein", Vector3(s * 101.2, RAND, -20.0))
	var q := PlaneMesh.new(); q.size = Vector2(200, 160); q.subdivide_width = 9; q.subdivide_depth = 7; var m := MeshInstance3D.new(); m.mesh = q; m.position = Vector3(0, WASSER, 0); m.material_override = load("res://assets/materials/a_spiegel.tres"); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.name = "Wasserspiegel"; own(m)
	var sea := MeshInstance3D.new(); sea.name = "Meer"; var pl := PlaneMesh.new(); pl.size = Vector2(1800, 1800); pl.subdivide_depth = 24; pl.subdivide_width = 24; sea.mesh = pl; sea.position = Vector3(0, -1, 0); sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var wm := ShaderMaterial.new(); wm.shader = load("res://shaders/water.gdshader"); wm.set_shader_parameter("wn", load("res://assets/textures/water_n.png")); wm.set_shader_parameter("shore", load("res://assets/textures/kueste_aqua.png")); wm.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); wm.set_shader_parameter("mitte", Vector2(0, 0)); sea.material_override = wm; own(sea)
