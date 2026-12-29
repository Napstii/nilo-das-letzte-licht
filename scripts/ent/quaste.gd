class_name Quaste
extends Node3D
## Quaste an einem Seil. Mit der Klatschhand gezogen, loest sie etwas aus.
signal gezogen
@export var gruppe := ""
@export var einmal := true
@export var seil := 3.0
@export var pause := 0.8
var zu := false                ## gerade nicht zu fassen
var _m: Node3D
var _t := 0.0
var _y := 0.0
var _v := 0.0
var _kipp := Vector2.ZERO
var _kv := Vector2.ZERO
func _ready() -> void:
	add_to_group("greifbar"); _m = Node3D.new(); add_child(_m); var q := Ent.glb("quaste"); _m.add_child(q); _t = position.x; if gruppe != "": add_to_group("g_" + gruppe)
	var s := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.045; c.bottom_radius = 0.045; c.height = seil + 1.2; c.radial_segments = 8; s.mesh = c; s.position.y = 0.8 + (seil + 1.2) * 0.5; s.material_override = load("res://assets/materials/s_gold.tres") if ResourceLoader.exists("res://assets/materials/s_gold.tres") else load("res://assets/materials/c_gelb.tres"); _m.add_child(s)
func griff() -> Vector3: return _m.to_global(Vector3(0, 0.1, 0))
func art_griff() -> String: return "ziehen"
func greif_bereit() -> bool: return not zu and is_visible_in_tree()
func gegriffen(p: Nilo) -> void:
	zu = true; var d := p.global_position - global_position; _v = -9.0; _kv += Vector2(d.x, d.z).normalized() * 2.2; Sfx.at("seil", global_position, 0, 0.05); Fx.burst("dust", griff(), 0.8); gezogen.emit(); if gruppe != "": Game.level.zaehl(gruppe)
	if not einmal: await get_tree().create_timer(pause).timeout; zu = false
func wieder() -> void: zu = false
func _process(dt: float) -> void:
	dt = minf(dt, 0.04); _t += dt; _v += (-_y * 90.0 - _v * 7.0) * dt; _y += _v * dt; _kv += (-_kipp * 22.0 - _kv * 1.8) * dt; _kipp += _kv * dt; _m.position.y = _y; _m.rotation = Vector3(_kipp.y + 0.03 * sin(_t * 1.3), 0, -_kipp.x + 0.03 * cos(_t * 1.1))
