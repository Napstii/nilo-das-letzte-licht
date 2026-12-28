extends Node
## Bildtest: laedt das Level und speichert Ansichten. Aufruf: tools/shots.sh <Name...>
const V := {
	"start": [Vector3(3, 3.4, 17), Vector3(-0.5, 4.2, -10)], "nilo": [Vector3(1.5, 2.6, 7.9), Vector3(0.2, 2.3, 10.5)], "wiese": [Vector3(8, 6.5, -16), Vector3(-2, 4, -34)], "grummel": [Vector3(5, 4.4, -24.5), Vector3(6, 3.6, -28)], "huegel": [Vector3(0, 7.5, -29), Vector3(-9, 6.5, -38)],
	"muehle": [Vector3(27, 10, -37), Vector3(42, 9, -54)], "nadel": [Vector3(57, 17, -58), Vector3(46, 11.5, -70)], "ruinen": [Vector3(37, 14.5, -76), Vector3(18, 12, -88)], "knopf": [Vector3(-12, 16, -88), Vector3(-26, 13.5, -97)], "turm": [Vector3(-12, 18.5, -116), Vector3(-4, 24, -145)], "boss": [Vector3(-9, 17.5, -124), Vector3(-4, 17, -132)], "weit": [Vector3(60, 38, 10), Vector3(5, 8, -80)]}
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var out := a[0]; var names: Array = Array(a.slice(1)).filter(func(x: String) -> bool: return not x.begins_with("--")); if names.is_empty(): names = V.keys()
	var l := (load("res://scenes/level_01.tscn") as PackedScene).instantiate() as Level; add_child(l); await get_tree().create_timer(1.0).timeout; Game.state = Game.State.CUTSCENE
	for n: String in names:
		if V.has(n): l.story.c.fov = 55; l.story.c.global_position = V[n][0]; l.story.c.look_at(V[n][1]); l.story.c.make_current()
		for i in 4: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])
	get_tree().quit()
