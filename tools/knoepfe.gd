extends Node
## Legt zusaetzliche Knoepfe entlang der Wege in den beiden neuen Welten: sucht unter jedem Punkt den Boden,
## laesst alles weg, was in etwas steckt oder zu nah an einem anderen Ding haengt, und schreibt level/knoepfe.json.
## godot --headless --path . res://tools/knoepfe.tscn      danach die Welten neu bauen
const TRAUM := [[-20, 92, -35, 97, 5], [5, 55, 13, 51.5, 4], [32, 84, 43, 76.5, 4], [1, 116, 1, 127, 4], [-9, 58, -15, 59, 3], [0, 4, 0, 33, 7], [-44, 68, -64, 53, 5], [46, 74, 68, 54, 5], [-106.5, -5, -106.5, -40, 7], [104.5, 0, 104.5, -36, 7], [-34, -40, -64, -60, 6], [34, -40, 68, -59, 6], [-26, -44, -12, -54, 4], [12, -54, 26, -44, 4],
	[-28, -26, -14, -5, 5], [14, -4, 28, -24, 5], [-106, 2, -106, 9, 3], ["ring", -101, 25, 15.5, 10], [-122, 44, -135, 48, 4], [-118, -90, -128, -84, 4], [-96, -100, -84, -94, 4], [-94, -60, -78, -66, 5], [112, -100, 126, -96, 4], [92, -52, 82, -60, 3], ["ring", 129, -62, 11.5, 8], [112, 46, 132, 56, 6], [120, 34, 128, 42, 3], [112, 62, 126, 50, 5], [84, 62, 94, 78, 4], [-30, -118, -26, -108, 4], [31, -138, 34, -120, 5], [-8, -158, -24, -158, 5], [-50, 96, -30, 84, 4], [20, 62, 34, 54, 4]]
## x, z, Hoehe ueber dem Kies (oder y0 fest), Schwingung
const AQUA := [[[-8, 20, 1.3], [-36, 2, 1.3], 8, 0.0], [[4, 2, 1.3], [-2, -24, 3.0], 7, 0.9], [[-7, -32, 2.0], [-10, -74, 2.0], 9, 1.1], [[10, -5, 1.5], [26, -18, 3.0], 5, 0.0], [[34, -26, 4.0], [50, -42, 2.0], 6, 1.0], [[24, 35, 1.3], [44, 23, 2.5], 6, 0.0], [[24, 40, 1.3], [54, 60, 1.3], 8, 0.7], [[-8, 36, 1.3], [-30, 49, 1.3], 6, 0.0], [[60, 1, 3.0], [78, -9, 3.0], 6, 0.0], [[82, -62, 2.0], [92, -42, 2.5], 6, 0.6], [[-62, -60, 2.0], [-30, -62, 2.0], 7, 1.2],
	["kreis", 8, -14, 12.5, 2.0, 15.0, 12, 1.25], ["kreis", -78, -34, 18.0, 2.0, 20.0, 14, 1.0], ["kreis", 22, -60, 11.0, 5.0, 5.0, 10, 1.0], ["kreis", 2, 56, 17.0, 34.0, 34.0, 12, 1.0], ["kreis", 69, 27, 8.0, 3.0, 12.0, 9, 1.3], [[2, -89, 3.5], [30, -89, 3.5], 6, 0.0], [[-54, -92, 2.0], [-20, -92, 2.0], 7, 0.5]]
var raum: PhysicsDirectSpaceState3D
func _ready() -> void:
	Game.no_save = true; Game.intro_done = true; Game.entry = "test"; var aus := {}
	for w: String in ["traum", "aqua"]:
		Game.world = w; var l: Welt = (load(Game.WELTEN[w].scene) as PackedScene).instantiate(); add_child(l); for i in 10: await get_tree().physics_frame
		raum = l.get_world_3d().direct_space_state; var da: Array[Vector3] = []; var neu: Array = []
		for c: Node in l.find_children("*", "", true, false): if (c is Coin and not c.has_meta("mehr")) or c is Licht or c is Checkpoint: da.append(c.global_position)
		for g: Array in RoteOrte.ORTE[w]: for q: Vector3 in g: da.append(q)
		for r: Array in (TRAUM if w == "traum" else AQUA):
			var da_ := 0; var p := _traum(l, r) if w == "traum" else _aqua(l, r)
			for q: Vector3 in p:
				if da.any(func(x: Vector3) -> bool: return x.distance_to(q) < 1.5) or not _frei(q): continue
				da.append(q); neu.append([snappedf(q.x, 0.01), snappedf(q.y, 0.01), snappedf(q.z, 0.01)]); da_ += 1
			if da_ < p.size() * 0.6: print("KNOEPFE wenig ", w, " ", r, " ", da_, "/", p.size())
		aus[w] = neu; print("KNOEPFE ", w, " ", neu.size()); l.free(); await get_tree().process_frame
	FileAccess.open("res://level/knoepfe.json", FileAccess.WRITE).store_string(JSON.stringify(aus)); get_tree().quit()
func _frei(q: Vector3) -> bool:
	var k := SphereShape3D.new(); k.radius = 0.5; var f := PhysicsShapeQueryParameters3D.new(); f.shape = k; f.transform.origin = q; f.collision_mask = 1 | 4; return raum.intersect_shape(f, 1).is_empty()
func _traum(l: Welt, r: Array) -> Array[Vector3]:
	var o: Array[Vector3] = []; var n: int = r[4]; var vor := INF
	for i in n:
		var x := 0.0; var z := 0.0
		if r[0] is String: x = r[1] + sin(TAU * i / n) * r[3]; z = r[2] + cos(TAU * i / n) * r[3]
		else: x = lerpf(r[0], r[2], i / (n - 1.0)); z = lerpf(r[1], r[3], i / (n - 1.0))
		var h: float = l.boden.hoehe(x, z); var von := 70.0; var gut := INF
		for v in 8:                                                          # von oben nach unten: der Boden, der zum Punkt davor passt
			var t := raum.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, von, z), Vector3(x, -40, z), 1)); if t.is_empty(): break
			if (t.normal as Vector3).y > 0.6 and (absf(t.position.y - h) < 0.4 or (h < -20.0 and (vor == INF or absf(t.position.y - vor) < 4.0))): gut = t.position.y; break
			von = t.position.y - 0.3
		if gut != INF: o.append(Vector3(x, gut + 0.85, z)); vor = gut
	return o
func _aqua(l: Welt, r: Array) -> Array[Vector3]:
	var o: Array[Vector3] = []
	if r[0] is String:
		for i in r[6]: var k: float = i / (r[6] - 1.0) if r[4] != r[5] else i / float(r[6]); var a: float = TAU * k * r[7]; o.append(Vector3(r[1] + sin(a) * r[3], l.boden.hoehe(r[1], r[2] + r[3]) + lerpf(r[4], r[5], k) if r[4] < 30.0 else r[4], r[2] + cos(a) * r[3]))
		return o
	var n: int = r[2]
	for i in n: var k := i / (n - 1.0); var x := lerpf(r[0][0], r[1][0], k); var z := lerpf(r[0][1], r[1][1], k); var b: float = l.boden.hoehe(x, z); o.append(Vector3(x, (b if b > -20.0 else 0.0) + lerpf(r[0][2], r[1][2], k) + sin(k * (n - 1) * 1.15) * r[3], z))
	return o
