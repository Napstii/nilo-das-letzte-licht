class_name Pixelfloss
extends AnimatableBody3D
## Floss auf dem Glitch-Ecksee. Es faehrt dorthin, wo Nilo daraufsteht. Steht er in der Mitte, haelt es an.
@export var tempo := 6.2
var sb: Standbild
var v := Vector3.ZERO
var _o := Vector3.ZERO
var _allein := 0.0
var drauf := false
var _pf: Node3D
var _t := 0.0
func _ready() -> void: collision_layer = 1; add_to_group("floesse"); sync_to_physics = true; add_child(Ent.glb("floss")); Ent.box(self, Vector3(5.1, 0.6, 5.1), Vector3(0, -0.24, 0)); _o = position; _pf = Ent.glb("floss_pfeil"); _pf.scale = Vector3.ONE * 1.6; add_child(_pf); _pf.visible = false
func _frei(q: Vector3) -> bool:
	for s: Anlegesteg in get_tree().get_nodes_in_group("stege"): if not s.frei(q): return false
	for a in 8: var w := TAU * a / 8.0; var r := 2.75 / maxf(absf(cos(w)), absf(sin(w))); if not Game.level.im_see(q + Vector3(cos(w), 0, sin(w)) * r): return false
	return true
func _physics_process(dt: float) -> void:
	_t += dt; var p := Game.player; if p == null: return
	var d := p.global_position - global_position; drauf = p.is_on_floor() and absf(d.x) < 2.75 and absf(d.z) < 2.75 and absf(d.y - 0.06) < 0.5; var z := Vector3.ZERO
	_allein = 0.0 if drauf else _allein + dt; var f := Vector3(d.x, 0, d.z)
	if drauf and f.length() > 0.55: z = f.normalized() * tempo * clampf((f.length() - 0.35) / 1.4, 0.0, 1.0)
	_pf.visible = drauf and z.length() > 0.3; if _pf.visible: _pf.rotation.y = atan2(-z.z, z.x); _pf.position = Vector3(z.x, 0.10 + 0.02 * sin(_t * 9.0), z.z).normalized() * 1.9 * Vector3(1, 0, 1) + Vector3.UP * 0.12
	if _allein > 5.0 and position.distance_to(_o) > 0.5 and d.length() > 9.0: Fx.burst("pixel", global_position + Vector3.UP * 0.3, 1.6); position = _o; v = Vector3.ZERO; reset_physics_interpolation(); return
	v = v.move_toward(z, dt * 9.0); var n := position + v * dt
	if not _frei(Vector3(n.x, n.y, position.z)): n.x = position.x; v.x = -v.x * 0.3
	if not _frei(Vector3(n.x, n.y, n.z)): n.z = position.z; v.z = -v.z * 0.3
	n.y = _o.y + 0.04 * sin(_t * 1.7); position = n
