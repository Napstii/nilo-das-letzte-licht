class_name Rasekabine
extends AnimatableBody3D
## Fahrstuhl ausser Kontrolle: saust auf und ab und gibt Stromschlaege. Angehalten ist er eine ganz normale Plattform.
@export var hub := 5.0
@export var periode := 2.4
@export var phase := 0.0
var sb: Standbild
var _o := Vector3.ZERO
var _t := 0.0
var _p := 0.0
func _ready() -> void:
	collision_layer = 1; sync_to_physics = true; add_to_group("glatt"); var m := Ent.glb("kabine")
	for b: Node in m.find_children("*", "StaticBody3D", true, false): b.free()
	add_child(m); Ent.box(self, Vector3(3.2, 0.3, 3.2), Vector3(0, -0.15, 0)); _o = position; _t = phase * periode; sb = Standbild.an(self, Vector3.UP * 0.6, 1.8); sb.weit = 22.0
func _physics_process(dt: float) -> void:
	var d := sb.dt(dt); _t += d; _p -= dt; var alt := position.y; position = _o + Vector3.UP * hub * (0.5 - 0.5 * cos(_t / periode * TAU)); if d <= 0.0: return
	if fmod(_t, 0.35) < d: Fx.burst("funken", global_position + Vector3(randf_range(-1.5, 1.5), 0.1, 1.5), 0.4)
	var p := Game.player; if p == null or p._dead or _p > 0.0 or Game.state != Game.State.PLAY: return
	var l := p.global_position - global_position; var v := (position.y - alt) / maxf(dt, 0.001); if absf(l.x) > 1.95 or absf(l.z) > 1.95 or l.y < -1.7 or l.y > 0.45 or absf(v) < 1.2: return
	_p = 0.9; p.hurt(global_position + Vector3(0, 0, -0.5), 5.0); Sfx.at("kurzschluss", global_position, 0); Fx.burst("funken", p.global_position + Vector3.UP * 0.5, 1.6)
