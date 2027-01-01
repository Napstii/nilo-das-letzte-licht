class_name Trockenraum
extends Node3D
## Luft unter Wasser: ein Quader (oder Zylinder) mit eigenem Wasserstand. stand = Hoehe des Wassers ueber der Unterkante
@export var halb := Vector3(4, 4, 4)
@export var rund := false
@export var stand := 0.0
func _ready() -> void: var w := Game.level as Aqua; if w: w.trocken.append(self)
func pegel() -> float: return global_position.y + stand
func drin(p: Vector3) -> bool:
	var q := to_local(p); if q.y < 0.0 or q.y > halb.y: return false
	return Vector2(q.x, q.z).length() < halb.x if rund else absf(q.x) < halb.x and absf(q.z) < halb.z
