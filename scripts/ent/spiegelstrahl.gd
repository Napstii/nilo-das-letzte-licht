class_name Spiegelstrahl
extends Node3D
## Ein Scheinwerfer, Spiegel zum Drehen und eine Discokugel. Trifft der Strahl die Kugel, ist die Aufgabe geloest.
## spiegel: x, z und Drehung in Achteln je Spiegel, bezogen auf diesen Knoten. Der Scheinwerfer steht im Ursprung und strahlt nach +z.
@export var gruppe := "strahl"
@export var spiegel := PackedVector3Array()
@export var kugel := Vector3.ZERO
@export var sperren := PackedVector3Array()          ## x, z, Halbmesser: hier kommt der Strahl nicht durch
const Y := 1.75
var fertig := false
var an := true
var _s: Array = []
var _bal: Array[MeshInstance3D] = []
var _k: Node3D
var _mt: StandardMaterial3D
var _glanz: OmniLight3D
func _ready() -> void:
	var w := Ent.glb("scheinwerfer"); add_child(w); var b := StaticBody3D.new(); add_child(b); Ent.cyl(b, 0.75, 2.0, 1.0); _k = Ent.glb("discokugel"); _k.position = Vector3(kugel.x, Y, kugel.z); add_child(_k); _glanz = OmniLight3D.new(); _glanz.position = _k.position + Vector3.UP * 1.4; _glanz.omni_range = 9.0; _glanz.light_energy = 0.0; add_child(_glanz)
	for q in spiegel: var m := Spiegel.new(); m.wer = self; m.position = Vector3(q.x, 0, q.y); m.achtel = int(q.z); add_child(m); _s.append(m)
	_mt = StandardMaterial3D.new(); _mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; _mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; _mt.albedo_color = Color(1.0, 0.82, 0.42, 0.75); _mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in 7: var c := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.10; y.bottom_radius = 0.10; y.height = 1.0; y.radial_segments = 10; y.cap_top = false; y.cap_bottom = false; c.mesh = y; c.material_override = _mt; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.visible = false; add_child(c); _bal.append(c)
	rechne()
## Punkte des Strahls in der Ebene; letzter Eintrag: ob die Kugel getroffen ist
func bahn(stell: Array) -> Array:
	var o := Vector2.ZERO; var d := Vector2(0, 1); var pts := [o]; var letzter := -1
	for runde in 7:
		var best := 16.0; var wer := -2; var z := Vector2(kugel.x, kugel.z)
		for i in _s.size():
			if i == letzter: continue
			var q := Vector2(spiegel[i].x, spiegel[i].y) - o; var l := q.dot(d); if l > 0.2 and l < best and absf(q.cross(d)) < 0.6: best = l; wer = i
		var q := z - o; var l := q.dot(d); if l > 0.2 and l < best and absf(q.cross(d)) < 0.9: best = l; wer = 99
		for h in sperren: var u := Vector2(h.x, h.y) - o; var m := u.dot(d); if m > 0.2 and m < best and absf(u.cross(d)) < h.z: best = m; wer = -2
		o += d * best; pts.append(o); if wer == 99: return [pts, true]
		if wer < 0: return [pts, false]
		var a: float = int(stell[wer]) * PI / 4.0; var n := Vector2(sin(a), cos(a)); var k := d.dot(n); if absf(k) < 0.1: letzter = wer; continue      # genau von der Kante: der Strahl geht vorbei
		d = (d - n * 2.0 * k); d = Vector2(roundf(d.x * 100.0) / 100.0, roundf(d.y * 100.0) / 100.0).normalized(); letzter = wer
	return [pts, false]
func rechne() -> void:
	var r := bahn(_s.map(func(m: Spiegel) -> int: return m.achtel)); var pts: Array = r[0]
	for i in _bal.size():
		_bal[i].visible = i < pts.size() - 1; if not _bal[i].visible: continue
		var a := Vector3(pts[i].x, Y, pts[i].y); var b := Vector3(pts[i + 1].x, Y, pts[i + 1].y); var d := b - a; _bal[i].position = (a + b) * 0.5; _bal[i].basis = Basis(Quaternion(Vector3.UP, d.normalized())).scaled_local(Vector3(1, maxf(d.length(), 0.01), 1)); _bal[i].reset_physics_interpolation()
	if r[1] and not fertig: fertig = true; Sfx.play("bereit"); Fx.burst("konfetti", _k.global_position, 1.6); create_tween().tween_property(_glanz, "light_energy", 5.0, 0.6); Game.level.fertig(gruppe)
var _t := 0.0
func _process(dt: float) -> void: _t += dt; _mt.albedo_color.a = 0.62 + 0.10 * sin(_t * 9.0); if fertig: _k.rotation.y += dt * 1.6; _glanz.light_color = Color.from_hsv(fmod(_t * 0.13, 1.0), 0.55, 1.0)
class Spiegel extends Node3D:
	var wer: Spiegelstrahl
	var achtel := 0
	var _m: Node3D
	var _dreht := false
	func _ready() -> void: add_to_group("greifbar"); _m = Ent.glb("spiegel"); add_child(_m); (_m.get_node("spiegel") as Node3D).rotation.y = achtel * PI / 4.0; var b := StaticBody3D.new(); b.collision_layer = 1; b.add_to_group("duenn"); add_child(b); Ent.cyl(b, 0.65, 2.2, 1.1)
	func griff() -> Vector3: return global_position + Vector3.UP * 1.7
	func art_griff() -> String: return "ziehen"
	func greif_bereit() -> bool: return not _dreht and not wer.fertig
	func gegriffen(_p: Nilo) -> void:
		_dreht = true; achtel = (achtel + 1) % 8; var s := _m.get_node("spiegel") as Node3D; Sfx.at("ratchet", global_position, -2, 0.05, 1.1); var t := create_tween(); t.tween_property(s, "rotation:y", s.rotation.y + PI / 4.0, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); await t.finished; _dreht = false; wer.rechne()
