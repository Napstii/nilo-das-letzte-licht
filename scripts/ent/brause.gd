class_name Brause
extends Area3D
## Offene Brauseflasche: der Sprudel traegt Nilo nach oben.
@export var hoehe := 12.0
@export var kraft := 9.5
var _t := 0.0
var _s: AudioStreamPlayer3D
func _ready() -> void:
	collision_layer = 0; collision_mask = 2; Ent.cyl(self, 1.15, hoehe, hoehe * 0.5)
	var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 1.15; c.bottom_radius = 0.35; c.height = hoehe; c.cap_top = false; c.cap_bottom = false; c.radial_segments = 24; c.rings = 6; m.mesh = c; m.position.y = hoehe * 0.5; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var mt := ShaderMaterial.new(); mt.shader = load("res://shaders/brause.gdshader"); mt.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); m.material_override = mt; add_child(m)
	_perlen()
func _perlen() -> void:
	var p := CPUParticles3D.new(); p.amount = 60 if Look.plus() else 30; p.lifetime = hoehe / 8.0; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = 0.35; p.direction = Vector3.UP; p.spread = 7.0; p.gravity = Vector3.ZERO; p.initial_velocity_min = 6.5; p.initial_velocity_max = 9.5; p.scale_amount_min = 0.4; p.scale_amount_max = 1.3; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; p.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; p.visibility_range_end = 70.0
	var q := SphereMesh.new(); q.radius = 0.09; q.height = 0.18; q.radial_segments = 10; q.rings = 5; var m := StandardMaterial3D.new(); m.albedo_color = Color(0.95, 1.0, 0.92, 0.55); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = 0.05; m.rim_enabled = true; q.material = m; p.mesh = q; add_child(p)
func _physics_process(dt: float) -> void:
	_t += dt
	for b in get_overlapping_bodies():
		if not b is Nilo or b.st in [Nilo.S.LOCK, Nilo.S.HURT] or b._dead: continue
		var p: Nilo = b; if p.st != Nilo.S.NORMAL: p.st = Nilo.S.NORMAL
		var k := clampf((global_position.y + hoehe - p.global_position.y) / 2.5, 0.0, 1.0); p.velocity.y = move_toward(p.velocity.y, lerpf(1.2 + sin(_t * 5.0), kraft, k), 90.0 * dt); p._hover = Nilo.HOVER; p.funke.bounce_ready = true
		if fmod(_t, 0.35) < dt: Sfx.at("brause", global_position, -8, 0.15); Fx.burst("drops", p.global_position, 1.2)
