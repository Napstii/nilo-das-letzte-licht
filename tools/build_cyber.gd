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
	stadt()
	lvl.set_meta("wege", wege); lvl.set_meta("ringe", ringe); var ps := PackedScene.new(); var er := ps.pack(lvl); print("pack ", er); print("save ", ResourceSaver.save(ps, "res://scenes/cyber.scn", ResourceSaver.FLAG_COMPRESS)); get_tree().quit()

# ---------------------------------------------------------------- Helfer
## Modell mit Bildschirmen: bilder = je Bildschirm [Feld im Bilderbogen, Takt, wie viele]
func haus(m: String, x: float, z: float, yaw := 0.0, bilder: Array = [], sc := 1.0) -> Node3D: return bau(m, g(x, z), yaw, bilder, sc)
func bau(m: String, p: Vector3, yaw := 0.0, bilder: Array = [], sc := 1.0) -> Node3D:
	var n := glb(m, p, yaw, sc); if not bilder.is_empty(): n.set_meta("bilder", bilder)
	return n
func neonlicht(p: Vector3, col: Color, r := 11.0, e := 2.0) -> void: var o := OmniLight3D.new(); o.name = "Neonlicht"; o.position = p; o.omni_range = r; o.light_energy = e; o.light_color = col; o.omni_attenuation = 1.2; o.light_specular = 1.5; o.distance_fade_enabled = true; o.distance_fade_begin = 48.0; o.distance_fade_length = 14.0; o.add_to_group("neonlicht", true); own(o)
const PINK := Color(1.0, 0.12, 0.50)
const TUERKIS := Color(0.10, 0.75, 1.0)
const ORANGE := Color(1.0, 0.45, 0.12)
const VIOLETT := Color(0.52, 0.18, 1.0)
const GRUEN := Color(0.15, 1.0, 0.45)

# ---------------------------------------------------------------- Electri*CITY
func stadt() -> void:
	haus("haus_elko0", 36.6, 33.4, 90, [[6, 0, 1]]); haus("haus_elko1", 46.8, 33.4, 90, [[0, 7.0, 2]]); haus("haus_ram0", 42.0, 44.0, 90)
	haus("haus_chip", 40.6, 2.4, 90, [[15, 0.4, 5]]); haus("haus_turm2", 48.4, -39.0, 90); haus("laden_1", 33.4, -33.0, 90); haus("haus_turm0", 81.0, -42.6, 0, [[5, 0, 1], [1, 6.0, 3]]); haus("laden_2", 81.0, -30.8, 0)
	haus("haus_turm1", 74.0, 2.4, -90, [[2, 8.0, 2]]); haus("haus_spielhalle", 79.0, 35.4, 180, [[24, 3.0, 4], [4, 0, 1]]); haus("haus_stecker", 48.6, -22.0, 0)
	neonlicht(Vector3(79, 8, 20), PINK, 14, 3.0); neonlicht(Vector3(52, 9, 33), ORANGE, 11, 2.4); neonlicht(Vector3(52, 10, 2), GRUEN, 12, 2.0); neonlicht(Vector3(66, 10, 2), PINK, 12, 2.4); neonlicht(Vector3(60, 9, -20), TUERKIS, 16, 2.6); neonlicht(Vector3(40, 8, -33), VIOLETT, 12, 2.4); neonlicht(Vector3(80, 8, -26), GRUEN, 11, 2.0)
