class_name Fluse
extends MeshInstance3D
## Zusammengeknuellte Fluse, fliegt im Bogen. Ein Ring am Boden zeigt, wo sie landet.
var _a := Vector3.ZERO
var _b := Vector3.ZERO
var _t := 0.0
var _dauer := 1.0
var _ring: MeshInstance3D
static func los(eltern: Node, von: Vector3, wen: Nilo) -> Fluse:
	var f := Fluse.new(); f.mesh = Welt.netz_von("flusenball"); f._a = von; var z := wen.global_position + Vector3(wen.velocity.x, 0, wen.velocity.z) * 0.35; var h := wen.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(z + Vector3.UP, z + Vector3.DOWN * 8.0, 1)); f._b = h.position if h else z; f._dauer = 0.55 + von.distance_to(f._b) * 0.055; f.add_to_group("bolzen"); eltern.add_child(f); f.global_position = von
	f._ring = MeshInstance3D.new(); var q := TorusMesh.new(); q.inner_radius = 0.62; q.outer_radius = 0.72; q.rings = 28; q.ring_segments = 5; f._ring.mesh = q; f._ring.scale.y = 0.25; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(0.86, 0.22, 0.34); f._ring.material_override = m; f._ring.top_level = true; f.add_child(f._ring); f._ring.global_position = f._b + Vector3.UP * 0.05; return f
func _physics_process(dt: float) -> void:
	if Game.state == Game.State.CUTSCENE: queue_free(); return
	_t += dt / _dauer; var k := minf(_t, 1.0); global_position = _a.lerp(_b + Vector3.UP * 0.25, k) + Vector3.UP * 2.6 * 4.0 * k * (1.0 - k); rotate_x(dt * 6.0); rotate_z(dt * 4.0); var p := Game.player
	if p and global_position.distance_to(p.global_position + Vector3.UP * 0.55) < 0.72: p.hurt(_a); _weg(); return
	if _t >= 1.0: _weg()
func _weg() -> void: Fx.burst("stuff", global_position, 0.8); Sfx.at("stomp", global_position, -14, 0.1, 1.5); queue_free()
