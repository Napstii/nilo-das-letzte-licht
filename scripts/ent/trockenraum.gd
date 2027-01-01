class_name Trockenraum
extends Node3D
## Luft unter Wasser: ein Quader (oder Zylinder) mit eigenem Wasserstand. stand = Hoehe des Wassers ueber der Unterkante
@export var halb := Vector3(4, 4, 4)      ## halbe Breite, ganze Hoehe, halbe Tiefe
@export var rund := false
@export var stand := 0.0
var soll := 0.0
var tempo := 3.6
var _f: MeshInstance3D
func _ready() -> void:
	soll = stand; var w := Game.level as Aqua if Game.level else null; if w == null: w = get_tree().current_scene as Aqua
	if w: w.trocken.append(self)
	_f = MeshInstance3D.new(); _f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _f.material_override = load("res://assets/materials/a_spiegel.tres"); add_child(_f)
	if rund: var c := CylinderMesh.new(); c.top_radius = halb.x; c.bottom_radius = halb.x; c.height = 0.01; c.cap_bottom = false; c.radial_segments = 64; _f.mesh = c
	else: var q := PlaneMesh.new(); q.size = Vector2(halb.x, halb.z) * 2.0; _f.mesh = q
	_setz()
func _setz() -> void: _f.position.y = stand; _f.visible = stand > 0.02
func pegel() -> float: return global_position.y + stand
func drin(p: Vector3) -> bool:
	var q := to_local(p); if q.y < 0.0 or q.y > halb.y: return false
	return Vector2(q.x, q.z).length() < halb.x if rund else absf(q.x) < halb.x and absf(q.z) < halb.z
func fliesst() -> bool: return absf(soll - stand) > 0.01
func _physics_process(dt: float) -> void:
	if not fliesst(): return
	stand = move_toward(stand, soll, tempo * dt); _setz()
