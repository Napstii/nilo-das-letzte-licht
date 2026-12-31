extends "res://tools/build_cyber.gd"
## Baut scenes/traum.scn. Aufruf: godot --headless --fixed-fps 60 --path . res://tools/build_traum.tscn

func umgebung() -> void:
	super(); var pm := ((lvl.get_node("Umgebung") as WorldEnvironment).environment.sky.sky_material as ShaderMaterial); pm.shader = load("res://shaders/himmel_traum.gdshader"); pm.set_shader_parameter("wolken_t", load("res://assets/textures/wolken_pano.png"))
func build() -> void:
	rng.seed = 91; lvl = Node3D.new(); lvl.name = "Traum"; lvl.set_script(load("res://scripts/traum.gd")); umgebung()
	var ms: Array = []
	for i in 4: var gl := glb("gelaende_traum%d" % i, Vector3.ZERO); gl.name = "Gelaende%d" % i; for m: MeshInstance3D in gl.find_children("*", "MeshInstance3D", true, false): ms.append([m, m.position])
	belegt.clear()
	bo = Boden.aus(ms, -176, -188, 184, 156); print("boden ", ResourceSaver.save(bo, "res://assets/welt/boden_traum.res", ResourceSaver.FLAG_COMPRESS)); lvl.set("boden", load("res://assets/welt/boden_traum.res"))
	ballen(); probe()
	ent(Nilo.new(), "Nilo", g(0, 118, 0.05)); glb("boat", Vector3(4, 4.6, 140), 0, 1.6).name = "Boot"
	lvl.set_meta("wege", wege); lvl.set_meta("ringe", ringe); var ps := PackedScene.new(); var er := ps.pack(lvl); print("pack ", er); print("save ", ResourceSaver.save(ps, "res://scenes/traum.scn", ResourceSaver.FLAG_COMPRESS)); get_tree().quit()

## Wolkenballen unter den Inseln, kachelweise zusammengefasst
func ballen() -> void:
	var p: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://level/traum.json")); var k := {}
	for b: Array in p.ballen:
		var key := Vector3i(floori(b[0] / 44.0), floori(b[2] / 44.0), int(b[5])); if not k.has(key): k[key] = PackedFloat32Array()
		var t := Transform3D(Basis(Vector3.UP, b[4]).scaled(Vector3(1.0, 0.86, 1.0) * b[3]), Vector3(b[0] - key.x * 44.0, b[1], b[2] - key.y * 44.0)); for r in 3: k[key].append_array([t.basis.x[r], t.basis.y[r], t.basis.z[r], t.origin[r]])
	for key: Vector3i in k: var m := Deko.new(); m.form = Welt.netz_von("ballen%d" % key.z); m.lagen = k[key]; m.position = Vector3(key.x * 44.0, 0, key.y * 44.0); m.name = "Ballen"; m.material_override = load("res://assets/materials/wolke.tres"); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; own(m)

func probe() -> void:
	for i in 4: ent(s(Nachtplatte.new(), {"art": "stern" if i % 2 == 0 else "tag"}), "Probe", g(-12 + i * 4.8, 96, 1.2), 20)
	ent(Wachwolke.new(), "Wolke", g(9, 104, 1.6)); ent(Wachwolke.new(), "Wolke", g(-10, 105, 1.6))
	ent(Klingler.new(), "K", g(3, 104, 0.1)); ent(Bettwanze.new(), "B", g(-4, 103, 0.1)); ent(Wutkissen.new(), "W", g(1, 100, 0.1)); ent(Albtraeumchen.new(), "A", g(-3, 99, 0.3))
