@tool
extends EditorScenePostImport
## Ersetzt beim GLB-Import jedes Blender-Material durch das gleichnamige Spielmaterial.

func _post_import(scene: Node) -> Object:
	_walk(scene)
	return scene

func _walk(n: Node) -> void:
	if n is MeshInstance3D and n.mesh:
		for i in n.mesh.get_surface_count():
			var m: Material = n.mesh.surface_get_material(i)
			if m == null: continue
			var p := "res://assets/materials/%s.tres" % m.resource_name.get_slice(".", 0)
			if ResourceLoader.exists(p):
				n.mesh.surface_set_material(i, load(p))
			else:
				push_warning("Kein Spielmaterial fuer " + m.resource_name)
	for c in n.get_children(): _walk(c)
