class_name Wutkissen
extends Grummel
## Kissen mit schlechter Laune: springt im hohen Bogen dorthin, wo Nilo gerade steht, und liegt danach kurz platt da.
var _von := Vector3.ZERO
var _nach := Vector3.ZERO
var _hop := 0.0
var _ring: MeshInstance3D
func _init() -> void: model = "wutkissen"; tempo = 4.0; sieht = 10.0; rest_fx = "stuff"; roam = 3.5; benommen = 1.5
func _lauf(dt: float) -> float: _hop += dt; _m.position.y = absf(sin(_hop * 6.0)) * 0.28; return tempo
func _will(d: float, to: Vector3) -> bool: return d < 7.0 and d > 1.6 and absf(to.y) < 2.2 and _t > 0.9
func _los(_to: Vector3) -> void: _play("alert"); _m.position.y = 0.0; Sfx.at("alert", global_position, -3, 0.05, 0.8)
func _angriff(dt: float, to: Vector3, _d: float) -> Vector3:
	if _t < 0.45: _face(to, dt * 2.0); _m.scale = Vector3(1.0 + 0.2 * _t, 1.0 - 0.6 * _t, 1.0 + 0.2 * _t); return Vector3.ZERO
	if _m.scale.y < 1.0:
		_m.scale = Vector3.ONE; _von = global_position; _nach = Game.player.global_position; var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(_nach + Vector3.UP, _nach + Vector3.DOWN * 5.0, 1)); if h.is_empty(): st = G.CHASE; _t = 0.0; return Vector3.ZERO
		_nach = h.position; velocity = Vector3((_nach.x - _von.x) / 0.72, 40.0 * 0.36 + (_nach.y - _von.y) / 0.72, (_nach.z - _von.z) / 0.72); _play("chase"); Sfx.at("bounce", global_position, -3, 0.06, 0.8)
		_ring = MeshInstance3D.new(); var q := TorusMesh.new(); q.inner_radius = 0.75; q.outer_radius = 0.87; q.rings = 28; q.ring_segments = 5; _ring.mesh = q; _ring.scale.y = 0.25; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(0.86, 0.22, 0.34); _ring.material_override = m; _ring.top_level = true; add_child(_ring); _ring.global_position = _nach + Vector3.UP * 0.05
	zaeh = 0.0; _m.rotation.x = clampf((_t - 0.45) / 0.72, 0.0, 1.0) * TAU
	if _t > 0.62 and is_on_floor() or _t > 1.6: _land()
	return Vector3.ZERO
func _land() -> void: _m.rotation.x = 0.0; zaeh = 8.0; velocity = Vector3.ZERO; st = G.DIZZY; _t = 0.0; Fx.burst("stuff", global_position + Vector3.UP * 0.3, 1.0); Sfx.at("stomp", global_position, -5, 0.1, 0.8); if is_instance_valid(_ring): _ring.queue_free()
func _physics_process(dt: float) -> void:
	super(dt); if st != G.ANGRIFF: zaeh = 8.0; _m.rotation.x = 0.0; if is_instance_valid(_ring) and st != G.ANGRIFF: _ring.queue_free()
	if st != G.CHASE and st != G.ANGRIFF: _m.position.y = lerpf(_m.position.y, 0.0, 1.0 - exp(-dt * 12.0)); _m.scale = _m.scale.lerp(Vector3.ONE, 1.0 - exp(-dt * 12.0))
