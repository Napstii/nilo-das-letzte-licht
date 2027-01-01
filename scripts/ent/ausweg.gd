class_name Ausweg
extends StaticBody3D
## Runde Klappe in der Wand (Aussenseite schaut nach +z): geht erst auf, wenn das Licht dahinter eingesammelt ist. So gibt es einen schnellen Weg hinaus, aber keinen hinein
@export var id := ""
@export var haut := false                 ## draussen Wasser, drinnen Luft: eine Wasserhaut spannt sich im Loch
var _d: Node3D
var _offen := false
func _ready() -> void:
	collision_layer = 1; collision_mask = 0; add_to_group("glatt"); var m := Ent.glb("klappe"); add_child(m); _d = m.find_child("deckel", true, false)
	var b := BoxShape3D.new(); b.size = Vector3(2.1, 2.1, 0.3); var c := CollisionShape3D.new(); c.shape = b; add_child(c)
	if haut:
		var q := MeshInstance3D.new(); var z := CylinderMesh.new(); z.top_radius = 1.02; z.bottom_radius = 1.02; z.height = 0.02; z.radial_segments = 40; q.mesh = z; q.rotation.x = PI / 2; var mt := ShaderMaterial.new(); mt.shader = load("res://shaders/wasserkugel.gdshader"); mt.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); q.material_override = mt; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(q)
	if Game.has_light(Game.world, id): _auf(true)
func _auf(sofort := false) -> void:
	_offen = true; collision_layer = 0; var t := create_tween(); t.tween_property(_d, "rotation:y", -2.1, 0.01 if sofort else 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.parallel().tween_property(_d, "position", Vector3(-1.62, 0, 0.93), 0.01 if sofort else 0.7)
	if not sofort: Sfx.at("ventil", global_position, 0); Fx.burst("blubber", global_position, 2.0)
func _process(_dt: float) -> void:
	if not _offen and Game.state == Game.State.PLAY and Engine.get_process_frames() % 12 == 0 and Game.has_light(Game.world, id): _auf()
