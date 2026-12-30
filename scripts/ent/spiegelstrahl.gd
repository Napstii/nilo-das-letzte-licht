class_name Spiegelstrahl
extends Node3D
## Scheinwerfer, Drehspiegel und eine Discokugel auf einer Holzbuehne. Ein Spiegel wirft den Strahl nur mit der blanken Seite weiter, an der Bretterseite ist Schluss.
## Jeder Zug dreht um eine Vierteldrehung, und alle Spiegel derselben Farbe drehen sich mit.
@export var gruppe := "strahl"
@export var spiegel: Array[Vector4] = []            ## x, z, Stellung 0..3, Farbe
@export var kugel := Vector2.ZERO
@export var quelle := Vector2.ZERO                  ## der Strahl startet hier nach +x
@export var sperren := PackedVector3Array()         ## x, z, Drehung in Grad: Wandschirme
@export var boden := 0.36
const Y := 1.98                                     ## Hoehe des Strahls ueber der Buehne
const FARBEN := ["rot", "blau", "gelb", "violett"]
var fertig := false
var _s: Array = []
var _bal: Array[MeshInstance3D] = []
var _punkte: Array[MeshInstance3D] = []
var _k: Node3D
var _mt: ShaderMaterial
var _glanz: OmniLight3D
var _t := 0.0
func _ready() -> void:
	var w := Ent.glb("scheinwerfer"); w.position = Vector3(quelle.x, boden + Y - 1.55, quelle.y); w.rotation.y = PI / 2; add_child(w); var so := Ent.glb("podest0"); so.position = Vector3(quelle.x, boden, quelle.y); so.scale = Vector3(0.75, (Y - 1.55), 0.75); add_child(so); var b := StaticBody3D.new(); b.position = w.position; add_child(b); Ent.cyl(b, 0.75, 2.2, 1.0)
	_k = Ent.glb("discokugel"); _k.position = Vector3(kugel.x, boden + 1.86, kugel.y); add_child(_k); var kb := StaticBody3D.new(); _k.add_child(kb); Ent.sphere(kb, 0.96); var st := Ent.glb("kugelstaender"); st.position = Vector3(kugel.x, boden, kugel.y); add_child(st)
	_glanz = OmniLight3D.new(); _glanz.position = _k.position + Vector3.UP * 1.4; _glanz.omni_range = 11.0; _glanz.light_energy = 0.0; add_child(_glanz)
	for q in spiegel: var m := Spiegel.new(); m.wer = self; m.position = Vector3(q.x, boden, q.y); m.stellung = int(q.z); m.farbe = int(q.w); add_child(m); _s.append(m)
	for q in sperren: var g := Ent.glb("wandschirm"); g.position = Vector3(q.x, boden, q.y); g.rotation.y = deg_to_rad(q.z); add_child(g)
	_mt = ShaderMaterial.new(); _mt.shader = load("res://shaders/strahl.gdshader")
	for i in 12:
		var c := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.13; y.bottom_radius = 0.13; y.height = 1.0; y.radial_segments = 14; y.cap_top = false; y.cap_bottom = false; c.mesh = y; c.material_override = _mt; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.visible = false; add_child(c); _bal.append(c)
		var g := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(1.5, 1.5); g.mesh = qm; var gm: StandardMaterial3D = Fx._mat("p_glow", true); gm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; gm.albedo_color = Color(1.0, 0.78, 0.40, 0.8); g.material_override = gm; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.visible = false; add_child(g); _punkte.append(g)
	if Game.geloest(gruppe): _stelle_ein()
	rechne()
## Schon geschafft: Spiegel gleich in die Loesung drehen, die Kugel leuchtet
func _stelle_ein() -> void:
	fertig = true; _glanz.light_energy = 5.0
	for n in 256:
		var s := []; for m: Spiegel in _s: s.append((m.stellung + (n >> (2 * m.farbe)) % 4) % 4)
		if not bahn(s)[1]: continue
		for i in _s.size(): _s[i].stelle(s[i])
		return
## Punkte des Strahls in der Ebene und ob die Kugel getroffen ist
func bahn(stell: Array) -> Array:
	var o := quelle; var d := Vector2(1, 0); var pts := [o]; var letzter := -1
	for runde in 12:
		var best := 40.0; var wer := -1; var bis := o + d * (minf(14.2 - o.x * d.x if absf(d.x) > 0.5 else 99.0, 7.6 - o.y * d.y if absf(d.y) > 0.5 else 99.0) + 1.0)
		for i in spiegel.size():
			if i == letzter: continue
			var q := Vector2(spiegel[i].x, spiegel[i].y) - o; var l := q.dot(d); if l > 0.2 and l < best and absf(q.cross(d)) < 0.3: best = l; wer = i
		for h in sperren: var u := Vector2(h.x, h.y) - o; var m := u.dot(d); if m > 0.2 and m < best and absf(u.cross(d)) < 0.3: best = m; wer = -2
		var z := kugel - o; var lz := z.dot(d); if lz > 0.2 and lz < best and absf(z.cross(d)) < 0.3: pts.append(o + d * (lz - 0.9)); return [pts, true]
		if wer == -1: pts.append(bis); return [pts, false]
		if wer == -2: pts.append(o + d * (best - 0.1)); return [pts, false]
		var a: float = PI / 4.0 + int(stell[wer]) * PI / 2.0; var n := Vector2(sin(a), cos(a)); var k := d.dot(n)
		if k > 0.0: pts.append(o + d * (best - 0.22)); return [pts, false]                       # Bretterseite
		o += d * best; pts.append(o); d = d - n * 2.0 * k; d = Vector2(roundf(d.x), roundf(d.y)); letzter = wer
	return [pts, false]
func stellungen() -> Array: return _s.map(func(m: Spiegel) -> int: return m.stellung)
func rechne() -> void:
	var r := bahn(stellungen()); var pts: Array = r[0]; var y := boden + Y; var e: Vector2 = pts[-1]; var raus := absf(e.x) > 13.3 or absf(e.y) > 6.7
	for i in _bal.size():
		_punkte[i].visible = i > 0 and i < pts.size(); if raus and i == pts.size() - 1: _punkte[i].visible = false
		if _punkte[i].visible: _punkte[i].position = Vector3(pts[i].x, y, pts[i].y)
		_bal[i].visible = i < pts.size() - 1; if not _bal[i].visible: continue
		var a := Vector3(pts[i].x, y, pts[i].y); var b := Vector3(pts[i + 1].x, y, pts[i + 1].y); var d := b - a; _bal[i].position = (a + b) * 0.5; _bal[i].basis = Basis(Quaternion(Vector3.UP, d.normalized())).scaled_local(Vector3(1, maxf(d.length(), 0.01), 1)); _bal[i].reset_physics_interpolation(); _bal[i].set_instance_shader_parameter("ende", 1.0 if raus and i == pts.size() - 2 else 0.0)
	if r[1] and not fertig: fertig = true; Sfx.play("bereit"); Fx.burst("konfetti", _k.global_position, 1.6); create_tween().tween_property(_glanz, "light_energy", 5.0, 0.6); Game.level.fertig(gruppe)
func aus() -> void: for i in _bal.size(): _bal[i].visible = false; _punkte[i].visible = false
func dreh(farbe: int) -> void:
	var dran := _s.filter(func(m: Spiegel) -> bool: return m.farbe == farbe); if fertig or dran.any(func(m: Spiegel) -> bool: return m.dreht): return
	for m: Spiegel in dran: m.viertel()
	await get_tree().create_timer(0.36, false).timeout; rechne()
func _process(dt: float) -> void: _t += dt; _mt.set_shader_parameter("puls", 0.92 + 0.08 * sin(_t * 9.0)); if fertig: _k.rotation.y += dt * 1.6; _glanz.light_color = Color.from_hsv(fmod(_t * 0.13, 1.0), 0.55, 1.0)
class Spiegel extends Node3D:
	var wer: Spiegelstrahl
	var stellung := 0
	var farbe := 0
	var dreht := false
	var _sp: Node3D
	func _ready() -> void: add_to_group("greifbar"); var m := Ent.glb("spiegel_" + FARBEN[farbe]); add_child(m); _sp = m.get_node("spiegel"); _sp.rotation.y = PI / 4.0 + stellung * PI / 2.0; var b := StaticBody3D.new(); b.collision_layer = 1; b.add_to_group("duenn"); add_child(b); Ent.cyl(b, 1.10, 0.30, 0.15); Ent.cyl(b, 0.70, 2.9, 1.75)
	func stelle(s: int) -> void: stellung = s; _sp.rotation.y = PI / 4.0 + s * PI / 2.0
	func griff() -> Vector3: var d := Game.player.global_position - global_position if Game.player else Vector3.BACK; d.y = 0.0; return global_position + Vector3.UP * 1.9 + d.normalized() * 0.66      # vorn am Rahmen, da wo er steht
	func art_griff() -> String: return "ziehen"
	func greif_bereit() -> bool: return not dreht and not wer.fertig
	func gegriffen(_p: Nilo) -> void: wer.dreh(farbe)
	func viertel() -> void:
		dreht = true; stellung = (stellung + 1) % 4; Sfx.at("ratchet", global_position, -4, 0.05, 1.1); var t := create_tween(); t.tween_property(_sp, "rotation:y", _sp.rotation.y + PI / 2.0, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_callback(func() -> void: dreht = false)
