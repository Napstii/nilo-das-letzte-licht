class_name Wimpelkette
extends Node3D
## Bunte Wimpel an einer durchhaengenden Schnur. Sie flattern im Wind (Shader).
@export var bis := Vector3(8, 0, 0)
static var _form: ArrayMesh
static var _stoff: ShaderMaterial
func _pt(k: float) -> Vector3: return bis * k + Vector3.DOWN * bis.length() * 0.11 * 4.0 * k * (1.0 - k)
func _ready() -> void:
	if _form == null:
		_form = ArrayMesh.new(); var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-0.34, 0, 0), Vector3(0.34, 0, 0), Vector3(-0.17, -0.39, 0), Vector3(0.17, -0.39, 0), Vector3(0, -0.78, 0)]); ar[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK]); ar[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 1, 3, 2, 2, 3, 4]); _form.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
		_stoff = ShaderMaterial.new(); _stoff.shader = load("res://shaders/wimpel.gdshader")
	var l := bis.length(); var n := maxi(3, int(l / 0.95)); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = _form; mm.instance_count = n; var yaw := atan2(bis.x, bis.z) + PI / 2; var f := [Color(0.70, 0.07, 0.07), Color(0.90, 0.80, 0.60), Color(0.92, 0.55, 0.06), Color(0.04, 0.40, 0.44)]
	for i in n: mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, yaw), _pt((i + 0.5) / n))); mm.set_instance_color(i, f[i % 4])
	var m := MultiMeshInstance3D.new(); m.multimesh = mm; m.material_override = _stoff; m.visibility_range_end = 130.0; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 1.0; add_child(m)
	var s := ImmediateMesh.new(); s.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var quer := bis.cross(Vector3.UP).normalized() * 0.022; for i in 17: var p := _pt(i / 16.0); s.surface_set_normal(Vector3.UP); s.surface_add_vertex(p + quer + Vector3.UP * 0.022); s.surface_set_normal(Vector3.UP); s.surface_add_vertex(p - quer - Vector3.UP * 0.022)
	s.surface_end(); var k := MeshInstance3D.new(); k.mesh = s; k.material_override = load("res://assets/materials/c_wimpel.tres"); k.set_instance_shader_parameter("x", 0.0); k.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(k)
