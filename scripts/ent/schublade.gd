class_name Schublade
extends AnimatableBody3D
## Schublade am grossen Karteiregal: geht auf, bleibt kurz offen, geht wieder zu
@export var periode := 5.0
@export var offen := 2.6
@export var phase := 0.0
@export var weit := 2.9
var sb: Standbild
var _o := Vector3.ZERO
var _t := 0.0
var _war := 0.0
func _ready() -> void: collision_layer = 1; add_to_group("glatt"); sync_to_physics = true; add_child(Ent.glb("schublade")); Ent.box(self, Vector3(2.8, 1.66, 4.0), Vector3(0, 0.83, 0)); Ent.box(self, Vector3(1.0, 0.12, 0.3), Vector3(0, 0.5, 2.15)); sb = Standbild.an(self, Vector3(0, 0.9, 2.0), 2.4, func() -> bool: return _k() < 0.3); _o = position; _t = phase * periode
func _k() -> float: var t := fmod(_t, periode); return smoothstep(0.0, 0.45, t) * (1.0 - smoothstep(offen + 0.45, offen + 0.95, t))
func _physics_process(dt: float) -> void:
	_t += sb.dt(dt); var k := _k(); position = _o + basis.z * weit * k; var p := Game.player
	if p and global_position.distance_to(p.global_position) < 22.0: if _war < 0.03 and k >= 0.03: Sfx.at("kiste", global_position, -9, 0.08, 1.25)
	if p and global_position.distance_to(p.global_position) < 22.0: if _war > 0.10 and k <= 0.10: Sfx.at("tuer", global_position, -10, 0.08, 1.2)
	_war = k
