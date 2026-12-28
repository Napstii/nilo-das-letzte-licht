class_name Deko
extends MultiMeshInstance3D
## Viele gleiche Pflanzen in einem Zeichenaufruf. Die Lagen stehen in der Szene, das MultiMesh entsteht beim Laden.
@export var form: Mesh
@export var lagen := PackedFloat32Array()        ## je 12 Werte: Basis zeilenweise mit Ort
func _ready() -> void: var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.mesh = form; m.instance_count = lagen.size() / 12; m.buffer = lagen; multimesh = m
