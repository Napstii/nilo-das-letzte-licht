class_name Ziffernschirm
extends Node3D
## Bildschirm mit einer Ziffer vom Tresor. Die Punkte darunter sagen, die wievielte es ist.
@export var stelle := 0
func _ready() -> void:
	add_child(Ent.glb("ziffernschirm")); _zeig.call_deferred()
func _zeig() -> void:
	var c: Array = Zahlenschloss.zahl(); var s := find_child("schirm*", true, false) as MeshInstance3D; var o := Vector3(0, 1.6, 0.4); if s: s.set_instance_shader_parameter("an", 0.0); o = to_local(s.global_transform * s.get_aabb().get_center()) + Vector3(0, 0, 0.06)
	var l := schrift(str(c[stelle]), 220); l.position = o + Vector3(0, 0.12, 0); add_child(l)
	for i in 4:                                                                                      # vier Laempchen, so viele an wie die Stelle im Code
		var k := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 0.075; sm.height = 0.15; sm.radial_segments = 20; sm.rings = 10; k.mesh = sm; k.scale.z = 0.4; k.position = o + Vector3((i - 1.5) * 0.24, -0.62, 0); var mm := StandardMaterial3D.new(); mm.albedo_color = Color(0.05, 0.16, 0.14); mm.roughness = 0.35
		if i <= stelle: mm.emission_enabled = true; mm.emission = Color(0.25, 1.0, 0.75); mm.emission_energy_multiplier = 1.6
		k.material_override = mm; add_child(k)
static func schrift(t: String, gr: int, farbe := Color(0.25, 1.0, 0.75), art := "Wallpoet") -> Label3D:
	var l := Label3D.new(); l.text = t; l.font = load("res://assets/fonts/%s.ttf" % art); l.font_size = gr; l.pixel_size = 0.006; l.modulate = farbe * 1.6; l.outline_size = 0; l.shaded = false; l.double_sided = false; l.alpha_cut = Label3D.ALPHA_CUT_DISABLED; return l
