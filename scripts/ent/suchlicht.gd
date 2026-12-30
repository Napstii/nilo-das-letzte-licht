class_name Suchlicht
extends Node3D
## Scheinwerfer, der ueber den See schwenkt. Die Platten gibt es immer, sehen kann man sie nur in seinem Licht.
@export var platten: Array[Vector3] = []      ## in Weltkoordinaten
@export var bahn: Array[Vector3] = []         ## diese Punkte leuchtet er der Reihe nach ab
@export var tempo := 3.4
@export var weit := 4.6
var _p: Array[MeshInstance3D] = []
var _kopf: Node3D
var _o: SpotLight3D
var _kegel: MeshInstance3D
var _s := 0.0
var _an: Array[float] = []
var sb: Standbild
func _ready() -> void:
	add_child(Ent.glb("scheinwerfer")); _kopf = Node3D.new(); _kopf.position.y = 3.0; add_child(_kopf); _kopf.add_child(Ent.glb("scheinwerfer_kopf")); sb = Standbild.an(self, Vector3.UP * 3.0, 0.9)
	_o = SpotLight3D.new(); _o.light_energy = 9.0; _o.spot_range = 60.0; _o.spot_angle = 9.0; _o.light_color = Color(0.85, 0.95, 1.0); _o.rotation.y = PI; _kopf.add_child(_o)
	_kegel = MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.6; c.bottom_radius = weit * 0.8; c.height = 1.0; c.radial_segments = 28; c.cap_top = false; c.cap_bottom = false; _kegel.mesh = c; var m := ShaderMaterial.new(); m.shader = load("res://shaders/lichtkegel.gdshader"); _kegel.material_override = m; _kegel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _kegel.set_meta("kein_lack", true); add_child(_kegel); _kegel.top_level = true
	for q in platten:
		var b := StaticBody3D.new(); b.collision_layer = 1; b.add_to_group("glatt"); add_child(b); b.global_position = q; var n := Ent.glb("glitchwuerfel"); b.add_child(n); Ent.box(b, Vector3(2.6, 1.3, 2.6), Vector3(0, -0.65, 0)); _p.append(n.find_children("*", "MeshInstance3D", true, false)[0]); _an.append(0.0)
func ziel() -> Vector3: var n := bahn.size() - 1; var k := pingpong(_s, float(n)); var i := mini(int(k), n - 1); return bahn[i].lerp(bahn[i + 1], k - i)
func _physics_process(dt: float) -> void:
	if bahn.size() < 2: return
	var n := bahn.size() - 1; var i := mini(int(pingpong(_s, float(n))), n - 1); _s += sb.dt(dt) * tempo / maxf(bahn[i].distance_to(bahn[i + 1]), 0.5); var z := ziel(); var o := _kopf.global_position; _kopf.look_at(z, Vector3.UP, true)
	var d := z - o; var l := d.length(); var y := -d / l; var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized(); _kegel.global_transform = Transform3D(Basis(x, y * l, x.cross(y)), (o + z) * 0.5); _o.spot_angle = rad_to_deg(atan(weit / l))
	for q in _p.size(): var w := _p[q].global_position - z; w.y = 0; var soll := 1.0 if w.length() < weit else 0.0; _an[q] = move_toward(_an[q], soll, dt * (6.0 if soll > 0.0 else 1.7)); _p[q].visible = _an[q] > 0.01; _p[q].set_instance_shader_parameter("weg", 1.0 - _an[q])
