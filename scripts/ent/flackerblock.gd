class_name Flackerblock
extends StaticBody3D
## Block aus Glitch, der nach festem Takt verschwindet. Kurz vorher flackert er.
@export var periode := 4.0
@export var da := 0.62                ## Anteil der Zeit, in der er steht
@export var phase := 0.0
@export var gross := 1.0
var sb: Standbild
var _c: CollisionShape3D
var _m: MeshInstance3D
var _an := true
var _t := 0.0
func _ready() -> void:
	collision_layer = 1; add_to_group("glatt"); add_to_group("fluechtig"); var n := Ent.glb("glitchwuerfel"); n.scale = Vector3.ONE * gross; add_child(n); _m = n.find_children("*", "MeshInstance3D", true, false)[0]; _c = Ent.box(self, Vector3(2.6, 1.3, 2.6) * gross, Vector3(0, -0.65 * gross, 0)); sb = Standbild.an(self, Vector3(0, 0.1, 0), 1.6, func() -> bool: return not _an); _t = phase * periode
func _physics_process(dt: float) -> void:
	_t += sb.dt(dt); var t := fmod(_t, periode) / periode; var an := t < da; var rest := (da - t) * periode; var k := 1.0 if not an else smoothstep(0.22, 0.0, rest); _m.set_instance_shader_parameter("weg", 1.1 if not an else maxf(k * 0.8, 1.0 - smoothstep(0.0, 0.25, t * periode))); _m.set_instance_shader_parameter("unruhe", smoothstep(1.0, 0.1, rest) if an else 0.0); _m.visible = an
	if an != _an: _an = an; _c.disabled = not an; if Game.player and Game.player.global_position.distance_to(global_position) < 16.0: Sfx.at("appear" if an else "plopp", global_position, -13, 0.06, 1.3 if an else 0.8)
