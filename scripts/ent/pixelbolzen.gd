class_name Pixelbolzen
extends MeshInstance3D
## Leuchtender Pixel, der geradeaus fliegt und wehtut.
var v := Vector3.ZERO
var _t := 0.0
static func los(eltern: Node, von: Vector3, v_: Vector3, farbe := Color(2.0, 0.4, 0.8)) -> Pixelbolzen:
	var n := Pixelbolzen.new(); var b := BoxMesh.new(); b.size = Vector3(0.36, 0.36, 0.9); n.mesh = b; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = farbe; n.material_override = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.v = v_; n.add_to_group("bolzen"); eltern.add_child(n); n.global_position = von; n.look_at(von + v_, Vector3.UP if absf(v_.normalized().y) < 0.95 else Vector3.RIGHT); n.reset_physics_interpolation(); return n
func _physics_process(dt: float) -> void:
	if Game.state == Game.State.CUTSCENE: queue_free(); return
	_t += dt; var a := global_position; global_position += v * dt; rotate_object_local(Vector3.BACK, dt * 7.0); var p := Game.player; if p and global_position.distance_to(p.global_position + Vector3.UP * 0.6) < 0.68: p.hurt(global_position - v.normalized()); _weg(); return
	var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, global_position, 1)); if h or _t > 3.5: _weg()
func _weg() -> void: Fx.burst("pixel", global_position, 0.5); queue_free()
