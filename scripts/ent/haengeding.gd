class_name Haengeding
extends Node3D
## Etwas Schweres an einer Schnur, das sachte hin und her schwingt. Man kann hineinspringen
@export var model := ""
@export var leine := Vector3.ZERO
@export var oese := 2.6
@export var weite := 0.02
var _k: AnimatableBody3D
var _s: Leine
var _t := 0.0
func _ready() -> void:
	_k = Ent.beweglich(model, self); _s = Leine.neu(0.04); add_child(_s)
	_stell()
func _stell() -> void: var h := leine.y - global_position.y; var b := Basis(Vector3.BACK, sin(_t * 0.9) * weite) * Basis(Vector3.RIGHT, sin(_t * 0.7 + 1.0) * weite); var c := Vector3(0, h, 0); _k.transform = Transform3D(b, c - b * c); _s.zieh(leine, _k.global_transform * Vector3(0, oese, 0))
func _physics_process(dt: float) -> void: _t += dt; _stell()
