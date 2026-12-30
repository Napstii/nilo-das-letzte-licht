class_name Kaefer
extends Area3D
## Datenkaefer: krabbelt an seinem Platz im Kreis und flitzt weg, wenn Nilo auf ihn zurennt
@export var gruppe := "kaefer"
@export var kreis := 1.6
var _m: Node3D
var _t := 0.0
var _o := Vector3.ZERO
var _weg := false
var _v := Vector3.ZERO
func _ready() -> void:
	if Game.geloest(gruppe): Ent.weg(self); return
	collision_layer = 0; collision_mask = 2; add_to_group("g_" + gruppe); _m = Ent.glb("datenkaefer"); _m.scale = Vector3.ONE * 1.25; add_child(_m); Ent.sphere(self, 0.85, 0.3); _o = position; _t = position.x; body_entered.connect(_nimm)
func _nimm(b: Node3D) -> void:
	if _weg or not b is Nilo or Game.state != Game.State.PLAY: return
	_weg = true; Game.level.zaehl(gruppe); Sfx.play("plopp", 0, 0.05, 1.5); Sfx.play("coin", -4, 0.0, 0.7); Fx.burst("spark", global_position + Vector3.UP * 0.4, 1.2); var t := create_tween(); t.tween_property(_m, "scale", Vector3.ZERO, 0.2); t.tween_callback(queue_free)
func _physics_process(dt: float) -> void:
	var p := Game.player; if _weg or p == null or global_position.distance_to(p.global_position) > 40.0: return
	_t += dt; var ziel := _o + Vector3(cos(_t * 1.1), 0, sin(_t * 1.7)) * kreis; var d := global_position - p.global_position; d.y = 0; if d.length() < 4.0: ziel = _o + d.normalized() * kreis * 1.25
	var w := ziel - position; w.y = 0; _v = _v.lerp(w.limit_length(1.0) * (4.6 if d.length() < 4.0 else 1.5), minf(1.0, dt * 6.0)); position += _v * dt; if _v.length() > 0.2: _m.rotation.y = lerp_angle(_m.rotation.y, atan2(_v.x, _v.z), dt * 9.0)
	_m.position.y = absf(sin(_t * 22.0)) * 0.05 * clampf(_v.length(), 0.0, 1.0); if fmod(_t, 1.7) < dt and d.length() < 14.0: Sfx.at("krabbel", global_position, -9, 0.1, 1.4)
