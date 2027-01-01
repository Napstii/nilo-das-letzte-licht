class_name Schwarm
extends Node3D
## Fischschwarm als Kulisse. Kreist um seine Mitte, beim Hupen stiebt er auseinander. Die Fische bewegt die Grafikkarte
@export var art := 0
@export var zahl := 26
@export var weit := Vector3(5, 1.6, 4)
@export var tempo := 0.5
@export var eng := 1.9
var _mi: MultiMeshInstance3D
var _t := 0.0
var _s := 0.0
func _ready() -> void:
	add_to_group("hupbar"); set_meta("dick", weit.x); _t = position.x; var q := Ent.glb("schwarmfisch%d" % art); var net: Mesh = (q.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh.duplicate(); q.free()
	for i in net.get_surface_count():
		var alt := net.surface_get_material(i) as ShaderMaterial; var m := ShaderMaterial.new(); m.shader = load("res://shaders/schwarm.gdshader"); m.set_shader_parameter("farbe", alt.get_shader_parameter("paint") if alt else Color.WHITE); m.set_shader_parameter("weit", weit); m.set_shader_parameter("tempo", tempo); m.set_shader_parameter("eng", eng); net.surface_set_material(i, m)
	var g := weit * 2.4 + Vector3.ONE * 2.0; var mm := Blasen.gitter(zahl if Look.plus() else zahl * 2 / 3, AABB(-g, g * 2.0)); mm.mesh = net; _mi = MultiMeshInstance3D.new(); _mi.multimesh = mm; _mi.visibility_range_end = 75.0; _mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; _mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_mi)
func _process(dt: float) -> void:
	var c := get_viewport().get_camera_3d(); if c == null or c.global_position.distance_to(global_position) > 90.0: return
	_s = move_toward(_s, 0.0, dt * 0.35); _t += dt * (1.0 + _s * 3.0); _mi.set_instance_shader_parameter("zeit", _t); _mi.set_instance_shader_parameter("schreck", _s)
	var p := Game.player; if p and p.st == Nilo.S.SWIM and p.velocity.length() > 11.0 and p.global_position.distance_to(global_position) < weit.x + 1.5: _s = maxf(_s, 0.6)
func hupe(_von: Vector3, _d: float) -> void: _s = 1.0
