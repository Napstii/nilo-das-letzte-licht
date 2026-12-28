class_name Deko
extends MultiMeshInstance3D
## Viele gleiche Pflanzen in einem Zeichenaufruf. Die Lagen stehen in der Szene, das MultiMesh entsteht beim Laden.
@export var form: Mesh
@export var lagen := PackedFloat32Array()        ## je 12 Werte: Basis zeilenweise mit Ort
@export var schatten: Mesh        ## einfacher Koerper, der statt der Pflanze den Schatten wirft
func _ready() -> void:
	multimesh = _viele(form)
	if schatten: cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var s := MultiMeshInstance3D.new(); s.multimesh = _viele(schatten); s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; s.visibility_range_end = 90.0; add_child(s)
func _viele(f: Mesh) -> MultiMesh: var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = f; m.instance_count = lagen.size() / 12; m.buffer = lagen; return m
