extends SceneTree
## Schreibt die Lizenztexte von Godot, seinen Bibliotheken und den Schriften:  godot --headless --path . -s tools/licenses.gd -- ziel.txt
func _init() -> void:
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	f.store_string("Nilo - Das letzte Licht\n\nDieses Spiel benutzt die Godot Engine und freie Schriften unter der SIL Open Font License.\n\n==== Godot Engine (https://godotengine.org/license) ====\n\n" + Engine.get_license_text())
	for d: String in DirAccess.get_files_at("res://assets/fonts"):
		if d.begins_with("OFL-"): f.store_string("\n\n==== Schrift: %s ====\n\n%s" % [d.trim_prefix("OFL-").trim_suffix(".txt"), FileAccess.get_file_as_string("res://assets/fonts/" + d)])
	f.store_string("\n\n==== Bestandteile der Godot Engine ====\n")
	for c: Dictionary in Engine.get_copyright_info():
		f.store_string("\n" + c.name + "\n"); for p: Dictionary in c.parts: f.store_string("  (c) " + "\n  (c) ".join(p.copyright) + "\n  Lizenz: " + p.license + "\n")
	var l := Engine.get_license_info(); for k: String in l: f.store_string("\n\n---- %s ----\n\n%s" % [k, l[k]])
	f.close(); quit()
