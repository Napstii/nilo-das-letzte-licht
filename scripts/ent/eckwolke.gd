class_name Eckwolke
extends Node3D
## Die dicke Wolke, die ueber dem Meer stehen bleibt. Darin leuchten lauter eckige Lichter.
const TEILE := [[0, 26, 0, 9.0], [-17, 22, 4, 6.6], [17, 23, -3, 7.2], [-7, 34, -2, 6.4], [9, 35, 2, 5.6], [-30, 19, 0, 4.4], [30, 19, 3, 4.6]]
const FARBEN := [Color(1.0, 0.25, 0.75), Color(0.25, 0.85, 1.0), Color(1.0, 0.72, 0.25), Color(0.45, 0.4, 1.0)]
var _l: Array[MeshInstance3D] = []
var _t := 0.0
var dunkel := 0.0                 ## beim Blick durchs Fernrohr ist sie nicht mehr so grell
var _wm: StandardMaterial3D
var staerke := 0.0                ## 0 = nur Wolke, 1 = die Lichter sind gut zu sehen
var _mt: Array[StandardMaterial3D] = []
func _ready() -> void:
	var mt := StandardMaterial3D.new(); mt.albedo_color = Color(0.80, 0.82, 0.88); mt.roughness = 1.0; mt.rim_enabled = true; mt.rim = 0.6; _wm = mt
	for q: Array in TEILE:
		var k := Ent.glb("wolke"); k.scale = Vector3.ONE * float(q[3]); k.position = Vector3(q[0], q[1], q[2]); k.rotation.y = q[0] * 0.3; add_child(k)
		for m: Node in k.find_children("*", "GeometryInstance3D", true, false): (m as GeometryInstance3D).material_override = mt; (m as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for f: Color in FARBEN: var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.no_depth_test = true; m.disable_fog = true; m.albedo_color = Color.BLACK; _mt.append(m)
	# Haeuserzeile in der Wolke: Fenster in Reihen, dazwischen einzelne grosse Vierecke
	var g := RandomNumberGenerator.new(); g.seed = 12
	for h in 9:
		var x := -17.0 + h * 4.2; var stock := g.randi_range(2, 6); var fb := g.randi_range(0, 3)
		for s in stock: for i in 2: if g.randf() < 0.78: _fenster(Vector3(x + i * 1.35, 17.5 + s * 1.75, 13.0), Vector2(0.75, 0.95), fb if g.randf() < 0.7 else g.randi_range(0, 3))
	for q: Array in [[-10, 30.5, 3.4, 1.7, 0], [9.5, 31.5, 2.2, 3.0, 1], [0, 34.0, 1.6, 1.6, 2]]: _fenster(Vector3(q[0], q[1], 13.0), Vector2(q[2], q[3]), q[4])
func _fenster(o: Vector3, s: Vector2, f: int) -> void:
	var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = s; m.mesh = q; m.position = o; m.material_override = _mt[f]; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); _l.append(m)
func _process(dt: float) -> void:
	_wm.albedo_color = Color(0.80, 0.82, 0.88).lerp(Color(0.10, 0.12, 0.20), dunkel); _wm.rim = 0.6 * (1.0 - dunkel); _wm.disable_fog = dunkel > 0.5
	_t += dt; for i in _mt.size(): _mt[i].albedo_color = (FARBEN[i] as Color) * staerke * (0.72 + 0.28 * sin(_t * (1.3 + i * 0.4) + i * 2.0))
	var j := int(_t * 3.0) % maxi(_l.size(), 1); _l[(j * 7) % _l.size()].visible = (j / _l.size() + j) % 3 != 0
