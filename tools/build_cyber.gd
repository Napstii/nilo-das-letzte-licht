extends "res://tools/build_zirkus.gd"
## Baut scenes/cyber.scn. Aufruf: godot --headless --fixed-fps 60 --path . res://tools/build_cyber.tscn

func umgebung() -> void:
	super(); var pm := ((lvl.get_node("Umgebung") as WorldEnvironment).environment.sky.sky_material as ShaderMaterial); pm.shader = load("res://shaders/himmel_cyber.gdshader"); pm.set_shader_parameter("noise_t", load("res://assets/textures/noise.png"))
func plan() -> void:                          ## Bodenarten und der See kommen aus dem Lageplan (blender/cyber_common.py)
	var p: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://level/cyber.json")); var k: Array = p.k; var nx := int(p.nx)
	for j in bo.d:
		for i in bo.w: var q := int((bo.x0 + i * bo.cell + 0.01 - p.x0) / 2.0); var r := int((bo.z0 + j * bo.cell + 0.01 - p.z0) / 2.0); if q >= 0 and r >= 0 and q < nx and r < int(p.nz): bo.k[j * bo.w + i] = int(k[r * nx + q])
func build() -> void:
	rng.seed = 73; lvl = Node3D.new(); lvl.name = "Cyber"; lvl.set_script(load("res://scripts/cyber.gd")); umgebung()
	var gl := glb("gelaende_cyber", Vector3.ZERO); gl.name = "Gelaende"; belegt.clear(); var ms: Array = []; for m: MeshInstance3D in gl.find_children("*", "MeshInstance3D", true, false): ms.append([m, m.position])
	bo = Boden.aus(ms, -160, -132, 172, 124); plan(); print("boden ", ResourceSaver.save(bo, "res://assets/welt/boden_cyber.res", ResourceSaver.FLAG_COMPRESS)); lvl.set("boden", load("res://assets/welt/boden_cyber.res"))
	var see := glb("glitchsee", Vector3(0, 0.9, 0)); see.name = "Meer"; for m: MeshInstance3D in see.find_children("*", "MeshInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 2.0
	ent(Nilo.new(), "Nilo", g(-90.0, 88.0, 0.05)); glb("boat", Vector3(-86, 0.3, 101), -90, 1.6).name = "Boot"
	lvl.set_meta("wege", wege); lvl.set_meta("ringe", ringe); var ps := PackedScene.new(); var er := ps.pack(lvl); print("pack ", er); print("save ", ResourceSaver.save(ps, "res://scenes/cyber.scn", ResourceSaver.FLAG_COMPRESS)); get_tree().quit()
