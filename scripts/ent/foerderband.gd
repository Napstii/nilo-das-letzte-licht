class_name Foerderband
extends StaticBody3D
## Foerderband, laeuft in Richtung seiner z-Achse. Beim obersten kommen Pakete aus der Luke, fahren mit und fallen von Band zu Band.
const LANG := 8.3
@export var tempo := 4.0
@export var pakete := 0.0             ## alle so viel Sekunden eins, 0 = keine
@export var luke := 5.7               ## so weit hinter der Mitte steckt das neue Paket noch im Container
@export var phase := 0.0
var sb: Standbild
var _g: MeshInstance3D
var _w := 0.0
var _t := 0.0
func _ready() -> void:
	collision_layer = 1; add_to_group("baender"); var m := Ent.glb("foerderband"); add_child(m); _g = m.find_child("gurt", true, false); Ent.box(self, Vector3(3.6, 0.6, LANG), Vector3(0, -0.3, 0)); for s: float in [-1.0, 1.0]: Ent.box(self, Vector3(0.24, 0.5, LANG), Vector3(1.72 * s, -0.03, 0))
	sb = Standbild.an(self, Vector3(0, 0.3, 0), 4.6); _t = phase * pakete
func lauf_v() -> Vector3: return Vector3.ZERO if sb.steht else global_basis.z.normalized() * tempo
## Welches Band liegt unter diesem Punkt?
static func unter(t: SceneTree, q: Vector3) -> Foerderband:
	for b: Foerderband in t.get_nodes_in_group("baender"): var l := b.to_local(q); if absf(l.x) < 1.8 and absf(l.z) < LANG * 0.5 and l.y > -0.4: return b
	return null
func _physics_process(dt: float) -> void:
	var d := sb.dt(dt); _w += d * tempo; _g.set_instance_shader_parameter("lauf", _w); constant_linear_velocity = lauf_v()
	if pakete <= 0.0: return
	_t += d; if _t < pakete: return
	_t -= pakete; if Game.player and Game.player.global_position.distance_to(global_position) > 45.0: return
	var k := Paket.new(); k.art = randi() % 3; k.band = self; get_parent().add_child(k); k.global_position = to_global(Vector3([-0.8, 0.8, 0.0][randi() % 3], k.halb(), -luke)); k.reset_physics_interpolation()
