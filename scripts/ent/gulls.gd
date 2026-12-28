class_name Gull
extends Node3D
## Moewe: sitzt herum, fliegt auf, wenn Nilo zu nah kommt.
var _m: Node3D
var _t := randf() * 10.0
var _fly := false
var _v := Vector3.ZERO
func _ready() -> void: _m = Ent.glb("gull"); _m.scale = Vector3.ONE * 1.3; _m.position.y = 0.16; add_child(_m); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
func _process(dt: float) -> void:
	_t += dt; var l := _m.get_node("wing_l") as Node3D; var r := _m.get_node("wing_r") as Node3D
	if _fly:
		global_position += _v * dt; _v.y += dt * 1.2; var f := sin(_t * 15.0) * 0.7 + 0.15; l.rotation.z = f; r.rotation.z = -f
		if global_position.y > 60: queue_free()
	else:
		l.rotation.z = -1.25; r.rotation.z = 1.25; l.scale.x = 0.55; r.scale.x = 0.55; _m.rotation.x = 0.25 * maxf(0.0, sin(_t * 1.3) - 0.8) * 5.0
		if Game.player and global_position.distance_to(Game.player.global_position) < 4.2 and Game.state == Game.State.PLAY:
			_fly = true; l.scale.x = 1; r.scale.x = 1; _m.rotation.x = 0; var d := (global_position - Game.player.global_position); d.y = 0; _v = d.normalized().rotated(Vector3.UP, randf_range(-0.5, 0.5)) * 6.0 + Vector3.UP * 4.5; rotation.y = atan2(_v.x, _v.z); Sfx.at("throw", global_position, -8, 0.2)
