class_name Pendel
extends Node3D
## Sandsack am Seil. Schwingt quer ueber den Weg und schubst.
@export var seil := 5.0
@export var weit := 0.9
@export var tempo := 1.7
@export var phase := 0.0
var _s: Node3D
var _t := 0.0
func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; _s = Node3D.new(); add_child(_s); var m := Ent.glb("sandsack"); m.position.y = -seil; _s.add_child(m); var r := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.04; c.bottom_radius = 0.04; c.height = seil - 0.9; c.radial_segments = 6; r.mesh = c; r.position.y = -(seil - 0.9) * 0.5; r.material_override = load("res://assets/materials/c_gelb.tres"); _s.add_child(r); _t = phase * TAU / tempo
func _physics_process(dt: float) -> void:
	_t += dt; var alt := _s.rotation.x; _s.rotation.x = sin(_t * tempo) * weit; var p := Game.player; if p == null: return
	var o := _s.to_global(Vector3(0, -seil + 0.1, 0)); var d := p.global_position + Vector3.UP * 0.6 - o; if signf(alt) != signf(_s.rotation.x) and d.length() < 18.0: Sfx.at("whoosh", o, -10, 0.05, 0.8)
	if d.length() < 1.12 and Game.state == Game.State.PLAY and not p._dead and p.inv <= 0.0: p.hurt(o, 9.0); Sfx.at("hand_klatsch", o, -2, 0.0, 0.6)
