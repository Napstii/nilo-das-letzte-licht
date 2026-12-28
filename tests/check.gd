extends Node
## Laedt alle Skripte, Shader und Materialien; Rueckgabewert 1 bei Fehlern.
func _ready() -> void:
	var bad := 0
	for d: String in ["res://scripts", "res://scripts/ent", "res://tests", "res://tools", "res://shaders", "res://assets/materials"]:
		for f in DirAccess.get_files_at(d):
			if f.get_extension() in ["gd", "gdshader", "tres"]:
				var r := load(d + "/" + f); if r == null or (r is GDScript and not r.can_instantiate() and f != "post_import.gd"): bad += 1; print("DEFEKT ", f)
	print("CHECK fehlerhaft=", bad); get_tree().quit(1 if bad else 0)
