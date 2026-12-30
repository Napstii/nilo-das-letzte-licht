class_name Foerderband
extends StaticBody3D
## Foerderband, laeuft in Richtung seiner z-Achse. Pakete kommen am oberen Ende heraus und fahren mit.
@export var tempo := 4.0
@export var pakete := 0.0             ## alle so viel Sekunden eins, 0 = keine
@export var phase := 0.0
var sb: Standbild
var _g: MeshInstance3D
var _w := 0.0
var _t := 0.0
var _p: Array[Paket] = []
func _ready() -> void:
	collision_layer = 1; var m := Ent.glb("foerderband"); add_child(m); _g = m.find_child("gurt", true, false); Ent.box(self, Vector3(3.6, 0.6, 8.3), Vector3(0, -0.3, 0)); for s: float in [-1.0, 1.0]: Ent.box(self, Vector3(0.24, 0.5, 8.3), Vector3(1.72 * s, -0.03, 0))
	sb = Standbild.an(self, Vector3(0, 0.3, 0), 4.6); _t = phase * pakete
func _physics_process(dt: float) -> void:
	var d := sb.dt(dt); _w += d * tempo; _g.set_instance_shader_parameter("lauf", _w); constant_linear_velocity = global_basis.z.normalized() * (tempo if d > 0.0 else 0.0)
	for q in _p: if is_instance_valid(q): q.v = constant_linear_velocity
	if pakete <= 0.0: return
	_t += d; if _t < pakete: return
	_t -= pakete; _p = _p.filter(func(q: Variant) -> bool: return is_instance_valid(q)); if Game.player and Game.player.global_position.distance_to(global_position) > 45.0: return
	var k := Paket.new(); k.art = randi() % 3; k.quer = [-0.85, 0.85, 0.0][randi() % 3]; get_parent().add_child(k); k.global_position = to_global(Vector3(k.quer, 1.5, -3.2)); k.boden = global_position.y; k.weit = 7.0; k.v = constant_linear_velocity; k.reset_physics_interpolation(); _p.append(k)
