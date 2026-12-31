class_name Zz
extends Label3D
## Ein kleines gesticktes Z, das von Schlafenden aufsteigt
static func los(p: Vector3, gr := 1.0) -> void:
	if Game.level == null: return
	var z := Zz.new(); z.text = "z" if randf() < 0.6 else "Z"; z.font = load("res://assets/fonts/CaveatBrush.ttf"); z.font_size = 96; z.pixel_size = 0.0055 * gr; z.modulate = Color(0.86, 0.90, 1.0); z.outline_modulate = Color(0.12, 0.14, 0.36, 0.9); z.outline_size = 22; z.billboard = BaseMaterial3D.BILLBOARD_ENABLED; z.shaded = false; Game.level.add_child(z); z.global_position = p
	var t := z.create_tween().set_parallel(); t.tween_property(z, "position", p + Vector3(randf_range(-0.3, 0.6), 1.5, randf_range(-0.3, 0.3)) * gr, 2.0).set_ease(Tween.EASE_OUT); t.tween_property(z, "modulate:a", 0.0, 0.7).set_delay(1.3); t.tween_property(z, "outline_modulate:a", 0.0, 0.7).set_delay(1.3); z.scale = Vector3.ONE * 0.3; t.tween_property(z, "scale", Vector3.ONE, 1.6); t.chain().tween_callback(z.queue_free)
