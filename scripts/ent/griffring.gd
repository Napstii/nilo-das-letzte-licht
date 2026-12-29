class_name Griffring
extends Node3D
## Goldener Ring an Luftballons oder am Galgen: die Klatschhand zieht Nilo hin, mit Schwung fliegt er weiter.
@export var model := "ballonring0"
@export var fahrt := Vector3.ZERO
@export var dauer := 5.0
var _m: Node3D
var _t := 0.0
var _zu := 0.0
var _a := Vector3.ZERO
var _v := Vector3.ZERO
func _ready() -> void: add_to_group("greifbar"); _m = Ent.glb(model); add_child(_m); _t = position.x * 0.7 + position.z; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
func griff() -> Vector3: return _m.global_position
func art_griff() -> String: return "zug"
func greif_bereit() -> bool: return _zu <= 0.0 and visible
func gegriffen(p: Nilo) -> void: _zu = 0.7; _v += Vector3(p.velocity.x, -4.0, p.velocity.z) * 0.35; Fx.burst("spark", griff(), 1.0); Sfx.at("coin", griff(), -6, 0.0, 0.5)
func _process(dt: float) -> void:
	dt = minf(dt, 0.05); _t += dt; _zu -= dt; _v += (-_a * 46.0 - _v * 3.4) * dt; _a += _v * dt; var ballon := model.begins_with("ballon")
	_m.position = fahrt * (0.5 - 0.5 * cos(_t * TAU / dauer)) + (_a * 0.35 + Vector3(0, 0.12 * sin(_t * 1.6), 0) if ballon else Vector3.ZERO); _m.rotation = Vector3(-_a.z * 0.20, _m.rotation.y, _a.x * 0.20) if ballon else Vector3(_a.z * 0.10, 0, -_a.x * 0.10)
