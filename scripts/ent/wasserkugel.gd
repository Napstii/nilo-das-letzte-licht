class_name Wasserkugel
extends Node3D
## Schwebende Kugel aus Wasser: Man schwimmt darin und springt in jede Richtung heraus
@export var radius := 2.6
@export var bahn := Vector3.ZERO           ## Pendelweg
@export var sek := 5.0
@export var phase := 0.0
@export var nach := ""              ## gibt es erst, wenn dieses Licht eingesammelt ist
var _o: Vector3
var _m: MeshInstance3D
var _t := 0.0
func _ready() -> void:
	_o = position; var w := Game.level as Aqua; if w: w.kugeln.append(self)
	_m = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 1.0; s.height = 2.0; s.radial_segments = 48; s.rings = 24; _m.mesh = s; _m.scale = Vector3.ONE * radius; var m := ShaderMaterial.new(); m.shader = load("res://shaders/wasserkugel.gdshader"); m.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); _m.material_override = m; _m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_m)
func _process(_d: float) -> void: if nach != "": visible = Game.has_light(Game.world, nach)
func tiefe(p: Vector3) -> float: return -99.0 if not visible else radius - p.distance_to(global_position)
func _physics_process(dt: float) -> void:
	if bahn == Vector3.ZERO: return
	_t += dt; var alt := position; position = _o + bahn * 0.5 * sin(TAU * (_t / sek + phase)); var p := Game.player; if p and tiefe(p.schwimm.mitte()) > 0.0: p.sog += (position - alt) / maxf(dt, 0.001)
