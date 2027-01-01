extends SceneTree
func _init() -> void:
	var b: Boden = load("res://assets/welt/boden_traum.res"); var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://level/murmel.json")); var s: Array = []
	for i in range(4, q.bahn.size() - 2, 12): var p: Array = q.bahn[i]; var h := b.hoehe(p[0], p[2], 2.0); s.append([i, snappedf(h, 0.01) - 0.05 if h > -50.0 else -3.0]); 
	q.stuetzen = s; print(s); FileAccess.open("res://level/murmel.json", FileAccess.WRITE).store_string(JSON.stringify(q)); quit()
