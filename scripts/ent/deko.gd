class_name Deko
extends MultiMeshInstance3D
## Viele gleiche Pflanzen in einem Zeichenaufruf. Die Lagen stehen in der Szene, das MultiMesh entsteht beim Laden.
@export var form: Mesh
@export var lagen := PackedFloat32Array()        ## je 12 Werte: Basis zeilenweise mit Ort
@export var schatten: Mesh        ## einfacher Koerper, der statt der Pflanze den Schatten wirft
static var _weich := {}
## Stiele und Lutscherscheiben loesen sich wie Laub und Watte auf, wenn sie zwischen Kamera und Nilo stehen
static func weich(f: Mesh) -> Mesh:
	if _weich.has(f): return _weich[f]
	var n := f.duplicate() as Mesh
	for i in n.get_surface_count():
		var m := n.surface_get_material(i) as ShaderMaterial; if m == null or not "void fragment() {" in m.shader.code or "im_weg" in m.shader.code: continue
		if not _weich.has(m.shader): var s := Shader.new(); s.code = m.shader.code.replace('#include "', '#include "res://shaders/').replace("void fragment() {", '#include "res://shaders/frei.gdshaderinc"\nvoid fragment() {\n	if (!IN_SHADOW_PASS && im_weg((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, FRAGCOORD.xy)) discard;'); _weich[m.shader] = s
		var k := m.duplicate() as ShaderMaterial; k.shader = _weich[m.shader]; n.surface_set_material(i, k)
	_weich[f] = n; return n
func _ready() -> void:
	if name.begins_with("Deko_lutscher") or name.begins_with("Deko_kugel") or name.begins_with("Deko_stange"): form = weich(form)
	multimesh = _viele(form)
	if schatten: cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var s := MultiMeshInstance3D.new(); s.multimesh = _viele(schatten); s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; s.visibility_range_end = 90.0; add_child(s)
func _viele(f: Mesh) -> MultiMesh: var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = f; m.instance_count = lagen.size() / 12; m.buffer = lagen; return m
