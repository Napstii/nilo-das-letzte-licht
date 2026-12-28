## Schreibt Name, Modell und Lage aller Objekte im Level als JSON (fuer blender/karte.py)
extends SceneTree
func _init() -> void:
	var l := (load(OS.get_environment("SZENE") if OS.has_environment("SZENE") else "res://scenes/level_01.tscn") as PackedScene).instantiate(); var o := []
	for n in l.get_children():
		if n is Node3D: var t := (n as Node3D).transform; o.append({"n": str(n.name), "f": n.scene_file_path.get_file(), "s": (n.get_script() as Script).resource_path.get_file() if n.get_script() else "", "p": [t.origin.x, t.origin.y, t.origin.z], "r": rad_to_deg(t.basis.get_euler().y), "k": t.basis.get_scale().x})
	print("JSON", JSON.stringify(o)); quit()
