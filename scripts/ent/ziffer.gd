class_name Ziffernschirm
extends Node3D
## Bildschirm mit einer Ziffer vom Tresor. Die Punkte darunter sagen, die wievielte es ist.
@export var stelle := 0
func _ready() -> void:
	add_child(Ent.glb("ziffernschirm")); _zeig.call_deferred()
func _zeig() -> void:
	var c: Array = Zahlenschloss.zahl(); var s := find_child("schirm*", true, false) as MeshInstance3D; var o := Vector3(0, 1.6, 0.4); if s: s.set_instance_shader_parameter("bild", 31.0); o = to_local(s.global_transform * s.get_aabb().get_center()) + Vector3(0, 0, 0.06)
	var l := schrift(str(c[stelle]), 220); l.position = o + Vector3(0, 0.12, 0); add_child(l); var q := schrift(" ".join(range(4).map(func(i: int) -> String: return "●" if i <= stelle else "○")), 44); q.position = o + Vector3(0, -0.62, 0); add_child(q)
static func schrift(t: String, gr: int, farbe := Color(0.25, 1.0, 0.75)) -> Label3D:
	var l := Label3D.new(); l.text = t; l.font = load("res://assets/fonts/Londrina.ttf"); l.font_size = gr; l.pixel_size = 0.006; l.modulate = farbe * 1.6; l.outline_size = 0; l.shaded = false; l.double_sided = false; l.alpha_cut = Label3D.ALPHA_CUT_DISABLED; return l
