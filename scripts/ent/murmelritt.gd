class_name Murmelritt
extends Node3D
## Auf der grossen Murmel die ganze Holzbahn hinunter. Die Murmel rollt unter den Fuessen nach vorn weg, in Kurven zieht es nach aussen.
@export var daten := "res://level/murmel.json"
## [Anteil der Strecke, Art]
@export var hindernisse := [[0.13, "balken"], [0.24, "balken"], [0.33, "pendel"], [0.43, "balken"], [0.475, "balken"], [0.57, "pendel"], [0.66, "balken"], [0.74, "pendel"], [0.79, "pendel"], [0.87, "balken"], [0.905, "balken"]]
const R := 1.5
var _c := Curve3D.new()
var _b: AnimatableBody3D
var _m: Node3D
var _s := 0.0
var _v := 0.0
var _z := 0                         ## 0 wartet oben, 1 rollt, 2 rollt ohne Nilo weiter, 3 kommt zurueck
var _t := 0.0
var _weg := 0.0
var _rollt: AudioStreamPlayer3D
var _pendel: Array = []
func _ready() -> void:
	var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(daten)); _c.bake_interval = 0.3; for a: Array in q.bahn: _c.add_point(Vector3(a[0], a[1], a[2]))
	for i in 4: add_child(Ent.glb("murmelbahn%d" % i))
	_b = AnimatableBody3D.new(); _b.sync_to_physics = true; _b.collision_layer = 1; _b.add_to_group("glatt"); add_child(_b); _m = Ent.glb("murmel"); _b.add_child(_m); var c := CollisionShape3D.new(); var k := SphereShape3D.new(); k.radius = R; c.shape = k; _b.add_child(c)
	for h: Array in hindernisse:
		var n := Node3D.new(); add_child(n); var s: float = h[0] * lang(); var o := ort(s); n.global_position = o - Vector3.UP * R; n.rotation.y = gier(s)
		if h[1] == "balken": n.add_child(Ent.glb("murmel_balken"))
		else: n.add_child(Ent.glb("murmel_galgen")); var w := Ent.glb("murmel_pendel"); w.position.y = 9.5; n.add_child(w); _pendel.append([w, s, _pendel.size() * 0.9])
	_setz(0.0)
func lang() -> float: return _c.get_baked_length()
func ort(s: float) -> Vector3: return _c.sample_baked(clampf(s, 0.0, lang()))
func richt(s: float) -> Vector3: return (ort(s + 0.6) - ort(s - 0.6)).normalized()
func gier(s: float) -> float: var r := richt(s); return atan2(r.x, r.z)
func drauf() -> bool: var d := Game.player.global_position - _b.global_position; return Vector2(d.x, d.z).length() < 1.35 and d.y > 0.7 and d.y < 2.3 and Game.player.is_on_floor()
func _setz(dt: float) -> void:
	_s += _v * dt; _b.global_position = ort(_s); if _v > 0.0: _m.rotate((Vector3.UP.cross(richt(_s))).normalized(), _v * dt / R)
func pendelwinkel(w: Array, zeit: float) -> float: return sin(zeit * 2.3 + w[2]) * 0.72
var _uhr := 0.0
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	_uhr += dt; var nah := p.global_position.distance_to(_b.global_position) < 80.0
	for w: Array in _pendel:
		(w[0] as Node3D).rotation.z = pendelwinkel(w, _uhr); if not nah: continue
		var n := w[0] as Node3D; var o := n.to_global(Vector3(0, -5.9, 0)); var d := p.global_position + Vector3.UP * 0.8 - o
		if d.length() < 1.55 and absf((n.global_basis.inverse() * d).z) < 0.75 and _z == 1: p.velocity = n.global_basis.x * signf(cos(_uhr * 2.3 + w[2])) * 9.0 + Vector3.UP * 4.0; p._lock_air = 0.45; Sfx.at("klopf", o, 0, 0.05, 0.7); Fx.burst("spark", o, 0.8); Game.buzz(50, 0.7)
	_t += dt
	match _z:
		0:
			_weg = _weg + dt if drauf() and Game.state == Game.State.PLAY else 0.0; if _weg > 0.5: _z = 1; _t = 0.0; _weg = 0.0; Game.level.merk_text("murmel_los"); Sfx.at("kugel_rollt", _b.global_position, -2)
		1, 2:
			var v := lerpf(5.6, 7.4, _s / lang()); _v = move_toward(_v, v * smoothstep(0.0, 4.0, lang() - _s + 0.3), dt * 4.0); _setz(dt); if int(_t * 1.1) != int((_t - dt) * 1.1): Sfx.at("kugel_rollt", _b.global_position, -7, 0.04)
			if _z == 1:
				if drauf():
					var c := Game.cam; if c._manual <= 0.0: var vr := richt(minf(_s + 3.0, lang() - 1.0)); c.yaw = lerp_angle(c.yaw, atan2(-vr.x, -vr.z), 1.0 - exp(-dt * 1.9))      # Kamera schaut die Bahn entlang
					_weg = 0.0; var r := richt(_s); var k := (richt(_s + 1.5) - richt(_s - 1.5)) / 3.0; p.global_position += (r * 0.16 * _v - k * _v * _v * 0.34) * Vector3(1, 0, 1) * dt
				elif p.is_on_floor() or p.global_position.y < _b.global_position.y - 1.0: _weg += dt
				if _weg > 0.25: _z = 2; _t = 0.0
			if _s >= lang() - 0.15:
				if _z == 1 and p.global_position.distance_to(_b.global_position) < 4.5: Game.level.fertig("murmel"); Sfx.play("bereit"); Fx.burst("konfetti", _b.global_position + Vector3.UP * 2.0, 1.4)
				_z = 3; _t = 0.0; _v = 0.0
			elif _z == 2 and _t > 1.6: _z = 3; _t = 1.5; _v = 0.0
		3: if _t > 3.0 and not drauf(): Fx.burst("spark", _b.global_position, 1.4); _s = 0.0; _z = 0; _weg = 0.0; _setz(0.0); _b.reset_physics_interpolation(); Fx.burst("spark", _b.global_position, 1.4); Sfx.at("plopp", _b.global_position, -2, 0.0, 0.6)
