class_name Ententeich
extends Node3D
## Entenangeln mit der Klatschhand: fuenf Enten schwimmen im Kreis, drei davon tauchen ab und zu unter.
@export var gruppe := "enten"
const R := 4.4
var _e: Array = []
var _zahl := 0
func _ready() -> void:
	var b := StaticBody3D.new(); b.collision_layer = 1; add_child(b); for i in 20: var a := TAU * i / 20.0; var c := Ent.box(b, Vector3(1.62, 0.75, 0.42), Vector3(sin(a) * (R + 0.55), 0.36, cos(a) * (R + 0.55))); c.rotation.y = a
	Ent.cyl(b, R + 0.4, 0.3, 0.02); _ring(R + 0.55, 0.36, "c_rot", 0.36, 0.95); _ring(R + 0.55, 0.13, "c_gelb", 0.76); _ring(R + 0.86, 0.08, "c_gelb", 0.06)
	var w := MeshInstance3D.new(); var p := CylinderMesh.new(); p.top_radius = R + 0.35; p.bottom_radius = R + 0.35; p.height = 0.04; p.radial_segments = 56; w.mesh = p; w.position.y = 0.50; var m := StandardMaterial3D.new(); m.albedo_color = Color(0.05, 0.42, 0.50); m.roughness = 0.06; m.metallic_specular = 0.7; m.normal_enabled = true; m.normal_texture = load("res://assets/textures/water_n.png"); m.normal_scale = 0.35; m.uv1_scale = Vector3(5, 5, 5); w.material_override = m; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(w)
	for i in 5: var e := Ente.new(); e.teich = self; e.i = i; add_child(e); _e.append(e)
func _ring(r: float, d: float, mat: String, hoch: float, streck := 1.0) -> void:
	var t := TorusMesh.new(); t.inner_radius = r - d; t.outer_radius = r + d; t.rings = 64; t.ring_segments = 12; var m := MeshInstance3D.new(); m.mesh = t; m.position.y = hoch; m.scale.y = streck; m.material_override = load("res://assets/materials/%s.tres" % mat); add_child(m)
func gefangen() -> void:
	_zahl += 1; Game.hud.zaehler(_zahl, 5); if _zahl >= 5: Game.level.fertig(gruppe)
class Ente extends Node3D:
	var teich: Ententeich
	var i := 0
	var _t := 0.0
	var _m: Node3D
	var _weg := false
	func _ready() -> void: add_to_group("greifbar"); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; _m = Ent.glb("ente"); _m.scale = Vector3.ONE * (0.62 if i < 3 else 0.46); add_child(_m); _t = i * 7.3
	func griff() -> Vector3: return global_position + Vector3.UP * 0.35
	func art_griff() -> String: return "holen"
	func greif_bereit() -> bool: return not _weg and position.y > 0.25
	func gegriffen(_p: Nilo) -> void: _weg = true; remove_from_group("greifbar"); Sfx.at("ente", global_position, 0, 0.08); Fx.burst("splash", global_position, 0.6)
	func mitgenommen(q: Vector3) -> void: global_position = q - Vector3.UP * 0.2; _m.rotate_y(0.3)
	func angekommen(_p: Nilo) -> void: Fx.burst("spark", global_position, 1.0); Sfx.play("coin", -3, 0.0, 0.7); teich.gefangen(); var t := create_tween(); t.tween_property(_m, "scale", Vector3.ONE * 0.01, 0.2); t.tween_callback(queue_free)
	func _process(dt: float) -> void:
		if _weg: return
		_t += dt; var v: float = [0.35, -0.42, 0.52, -0.70, 0.85][i]; var a: float = _t * v + i * 1.3; var r: float = [3.5, 2.6, 1.7, 3.0, 2.2][i] + 0.3 * sin(_t * 0.8); var taucht := i > 1 and fmod(_t, 6.0) > 4.2
		position = Vector3(sin(a) * r, lerpf(position.y, -0.75 if taucht else 0.52 + 0.04 * sin(_t * 2.4), minf(1.0, dt * 6.0)), cos(a) * r); _m.rotation = Vector3(0.08 * sin(_t * 2.0), a + (PI / 2 if v > 0.0 else -PI / 2), 0.08 * sin(_t * 1.7))
