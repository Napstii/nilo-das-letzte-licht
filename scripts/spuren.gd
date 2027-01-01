class_name Spuren
extends MultiMeshInstance3D
## Fussspuren, Landedellen und Rutschspuren in weichem Boden. Ringpuffer: die aelteste Spur wird ueberschrieben.

const WEICH := [Boden.SAND, Boden.SCHOKO, Boden.GUSS, Boden.STOFF]
var _i := 0
var _m: ShaderMaterial
var _jetzt := 0.0

func _ready() -> void:
	var n := 360 if Look.plus() else 150; multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.use_custom_data = true; var q := PlaneMesh.new(); q.size = Vector2.ONE; multimesh.mesh = q; multimesh.instance_count = n
	for i in n: multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3(0, -50, 0))); multimesh.set_instance_custom_data(i, Color(100, 0, 0, 0))
	_m = ShaderMaterial.new(); _m.shader = load("res://shaders/spur%s.gdshader" % ("" if Look.plus() else "_handy")); _m.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); _m.render_priority = -1; var so := get_parent().get_node_or_null("Sonne") as Node3D
	if so: _m.set_shader_parameter("sonne", so.global_basis.z)
	material_override = _m; cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 200, 800)); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
func _process(dt: float) -> void: _jetzt = fmod(_jetzt + dt, 512.0); _m.set_shader_parameter("jetzt", _jetzt)
func _setz(p: Vector3, n: Vector3, yaw: float, art: int, size: Vector2, form: int, kraft: float) -> void:
	var f := Vector3(sin(yaw), 0, cos(yaw)); var r := n.cross(f).normalized(); f = r.cross(n).normalized(); multimesh.set_instance_transform(_i, Transform3D(Basis(r * size.x, n, f * size.y), p + n * 0.018)); multimesh.set_instance_custom_data(_i, Color(_jetzt, art, form, kraft)); _i = (_i + 1) % multimesh.instance_count
func anzahl() -> int: return _i
func tritt(p: Vector3, n: Vector3, yaw: float, art: int, links: bool, rennt: bool) -> void:
	if art in WEICH: var s := Vector3(cos(yaw), 0, -sin(yaw)) * (0.11 if links else -0.11); _setz(p + s, n, yaw + (0.10 if links else -0.10), art, Vector2(0.27, 0.46 if rennt else 0.42), 0, 0.95 if rennt else 0.75)
func delle(p: Vector3, n: Vector3, art: int, r: float) -> void: if art in WEICH: _setz(p, n, randf() * TAU, art, Vector2.ONE * r * 2.0, 1, 1.0)
func rille(p: Vector3, n: Vector3, yaw: float, art: int, l: float) -> void: if art in WEICH: _setz(p, n, yaw, art, Vector2(0.62, l * 1.06), 2, 0.9)
