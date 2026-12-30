class_name Saegeblock
extends AnimatableBody3D
## Roter Zackenblock, faehrt hin und her und tut weh
@export var travel := Vector3(6, 0, 0)
@export var period := 4.0
@export var phase := 0.0
var sb: Standbild
var _o := Vector3.ZERO
var _t := 0.0
var _m: Node3D
func _ready() -> void: collision_layer = 1; sync_to_physics = true; add_to_group("glatt"); _m = Ent.glb("saegeblock"); add_child(_m); Ent.box(self, Vector3(1.8, 1.8, 1.8), Vector3(0, 0.9, 0)); sb = Standbild.an(self, Vector3.UP * 0.9, 1.3); _o = position; _t = phase * period
func _physics_process(dt: float) -> void:
	_t += sb.dt(dt); position = _o + travel * smoothstep(0.04, 0.96, pingpong(_t / period * 2.0, 1.0)); var p := Game.player; if p == null or sb.steht: return
	var d := p.global_position - global_position; if absf(d.x) < 1.42 and absf(d.z) < 1.42 and d.y > -1.2 and d.y < 2.0 and p.inv <= 0.0: Sfx.at("kurzschluss", global_position, -3); p.hurt(global_position, 8.0)
