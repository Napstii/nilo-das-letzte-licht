class_name Blasen
extends Node3D
## Aufsteigende Luftblasen. Mit trage > 0 nimmt die Saeule Nilo mit nach oben (hoch bis zum Spiegel); endet sie dort, sprudelt es an der Oberflaeche
@export var radius := 1.3
@export var hoch := 20.0
@export var trage := 0.0              ## m/s nach oben
@export var zahl := 90
@export var gross := 0.16
@export var tempo := 5.0
@export var spritzt := false          ## stoesst bis an den Spiegel und wirft ihn oben hinaus
@export var wurf := 15.0
@export var weich := 0.0              ## ab hier verschwindet sie in der Ferne (0: 90 m)
var an := true
var k := 1.0
var _mi: MultiMeshInstance3D
var _mt: ShaderMaterial
var _schaum: MeshInstance3D
var _ton := 0.0
static func gitter(n: int, kasten: AABB) -> MultiMesh:
	var q := QuadMesh.new(); q.size = Vector2(1, 1); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = q; mm.instance_count = n; mm.custom_aabb = kasten
	for i in n: mm.set_instance_transform(i, Transform3D.IDENTITY)
	return mm
func _ready() -> void:
	_mi = MultiMeshInstance3D.new(); _mi.multimesh = gitter(int(zahl * (1.0 if Look.plus() else 0.55)), AABB(Vector3(-radius - 0.6, -0.5, -radius - 0.6), Vector3(radius * 2.0 + 1.2, hoch + 1.0, radius * 2.0 + 1.2)))
	_mt = ShaderMaterial.new(); _mt.shader = load("res://shaders/blasensaeule.gdshader"); _mt.set_shader_parameter("radius", radius); _mt.set_shader_parameter("hoch", hoch); _mt.set_shader_parameter("tempo", tempo); _mt.set_shader_parameter("gross", gross); _mi.material_override = _mt; _mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; _mi.visibility_range_end = weich if weich > 0.0 else 90.0; add_child(_mi)
	if spritzt:
		_schaum = MeshInstance3D.new(); var d := QuadMesh.new(); d.size = Vector2.ONE * radius * 4.4; d.orientation = PlaneMesh.FACE_Y; _schaum.mesh = d; var m := ShaderMaterial.new(); m.shader = load("res://shaders/sprudel.gdshader"); m.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); _schaum.material_override = m; _schaum.position.y = hoch + 0.06; _schaum.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_schaum)
func setze(a: bool) -> void: an = a
func _physics_process(dt: float) -> void:
	var z := 1.0 if an else 0.0
	if k != z: k = move_toward(k, z, dt * 1.6); _mt.set_shader_parameter("k", k); _mi.visible = k > 0.01; if _schaum: _schaum.visible = k > 0.5
	var p := Game.player; if p == null or trage <= 0.0 or k < 0.4: return
	var q := p.schwimm.mitte() - global_position; var r := Vector2(q.x, q.z).length(); if r > radius + 0.35 or q.y < -0.4 or q.y > hoch + 0.3 or p.st != Nilo.S.SWIM: return
	_ton -= dt; if _ton <= 0.0: _ton = 0.5; Sfx.play("blubb", -13, 0.15, 1.2)
	var v := trage * k * clampf((radius + 0.35 - r) / 0.5, 0.0, 1.0); p.sog += Vector3(-q.x, 0, -q.z) * 0.8 + Vector3.UP * v
	if spritzt and q.y > hoch - 1.1 and Game.state == Game.State.PLAY: p.velocity = Vector3(p.velocity.x, maxf(p.velocity.y, wurf), p.velocity.z); Sfx.at("stoss", global_position + Vector3.UP * hoch, -2, 0.05, 1.1); Fx.burst("splash", global_position + Vector3.UP * hoch, 1.4)
