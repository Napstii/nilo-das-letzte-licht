class_name Qualle
extends Node3D
## Haengende Plastikqualle mit einer Gluehbirne im Bauch. Beim Hupen geht sie acht Sekunden lang an. Durch den Tang hindurch hoert sie nichts
@export var art := 0
@export var gross := 1.0
const SEK := 8.0
const WARM := Color(1.0, 0.76, 0.40)
var rest := 0.0
var _m: Node3D
var _gl: Node3D
var _te: Node3D
var _mt: StandardMaterial3D
var _o: OmniLight3D
var _t := 0.0
var _k := 0.0
var _f := 1.0
func _ready() -> void:
	_m = Ent.glb("qualle%d" % art); add_child(_m); _m.scale = Vector3.ONE * gross; _gl = _m.find_child("glocke", true, false); _te = _m.find_child("tentakel", true, false); _t = fmod(absf(position.x * 1.3 + position.z), 6.0)
	_mt = StandardMaterial3D.new(); _mt.albedo_color = Color(0.42, 0.36, 0.26); _mt.roughness = 0.12; _mt.emission_enabled = true; _mt.emission = WARM; _mt.emission_energy_multiplier = 0.0
	(_m.find_child("neon_birne", true, false) as MeshInstance3D).material_override = _mt
	_o = OmniLight3D.new(); _o.light_color = WARM; _o.omni_range = 15.0; _o.omni_attenuation = 1.2; _o.light_energy = 0.0; _o.visible = false; _o.shadow_enabled = false; add_child(_o); _o.position.y = -0.2; add_to_group("hupbar")
func mitte() -> Vector3: return global_position
func an() -> bool: return rest > 0.0
func hupe(von: Vector3, _d: float) -> void:
	var q := PhysicsRayQueryParameters3D.create(von, global_position, 1); if Game.player: q.exclude = [Game.player.get_rid()]
	if not get_world_3d().direct_space_state.intersect_ray(q).is_empty(): return
	if rest <= 0.0: Sfx.at("qualle", global_position, -2, 0.0, [1.0, 1.122, 1.26, 1.5][int(_t * 7.0) % 4])
	rest = SEK; Fx.burst("blubber", global_position + Vector3.DOWN * 0.4, 0.8)
func _process(dt: float) -> void:
	var nah := Game.player != null and Game.player.global_position.distance_to(global_position) < 50.0; rest = maxf(0.0, rest - dt); if not nah and _k <= 0.0: return
	_t += dt; var z := 1.0 if rest > 1.4 else rest / 1.4; _k = move_toward(_k, z, dt * (5.0 if z > _k else 1.2)); _mt.emission_energy_multiplier = _k * 3.2; _o.visible = _k > 0.01; _o.light_energy = _k * (3.0 + 0.15 * sin(_t * 3.0))
	var p := sin(_t * 1.9); var s := 1.0 + 0.07 * p; if _gl: _gl.scale = Vector3(s, 2.0 - s, s)
	if _te: _te.scale = Vector3(1.0 - 0.05 * p, 1.0 + 0.10 * p, 1.0 - 0.05 * p)
	_m.position = Vector3(0.12 * sin(_t * 0.7), 0.16 * sin(_t * 1.9 - 0.8), 0.12 * cos(_t * 0.6)); _m.rotation = Vector3(0.06 * sin(_t * 0.8), _t * 0.15, 0.06 * cos(_t * 0.9))
