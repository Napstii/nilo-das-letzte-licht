class_name Suchlicht
extends Node3D
## Scheinwerfer, der ueber den See schwenkt. Die Platten gibt es immer, sehen kann man sie nur in seinem Licht.
@export var platten: Array[Vector3] = []      ## in Weltkoordinaten
@export var bahn: Array[Vector3] = []         ## diese Punkte leuchtet er der Reihe nach ab
@export var tempo := 3.4
@export var weit := 4.6
@export var gruppe := ""                       ## jede Platte muss einmal unter den Fuessen gewesen sein, dann erscheint das Licht
@export var ende := Vector3.INF                ## dort wartet es
var _fuss: Array[bool] = []
var _gabel: Node3D
var _glanz: MeshInstance3D
var _gesagt := 0.0
var _p: Array[MeshInstance3D] = []
var _kopf: Node3D
var _o: SpotLight3D
var _kegel: MeshInstance3D
var _s := 0.0
var _an: Array[float] = []
var sb: Standbild
func _ready() -> void:
	add_child(Ent.glb("scheinwerfer")); _gabel = Ent.glb("scheinwerfer_gabel"); _gabel.position.y = 3.0; add_child(_gabel); _kopf = Node3D.new(); _kopf.position.y = 3.0; add_child(_kopf); _kopf.add_child(Ent.glb("scheinwerfer_kopf")); sb = Standbild.an(self, Vector3.UP * 3.0, 0.9)
	_o = SpotLight3D.new(); _o.light_energy = 16.0; _o.spot_range = 60.0; _o.spot_attenuation = 0.5; _o.spot_angle_attenuation = 0.35; _o.light_color = Color(1.0, 0.95, 0.84); _o.rotation.y = PI; _o.position.z = 0.9; _kopf.add_child(_o)
	_kegel = MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = LINSE; c.bottom_radius = weit; c.height = 1.0; c.radial_segments = 48; c.rings = 1; c.cap_top = false; c.cap_bottom = false; _kegel.mesh = c; var m := ShaderMaterial.new(); m.shader = load("res://shaders/lichtkegel.gdshader"); m.set_shader_parameter("rauschen", load("res://assets/textures/noise.png")); _kegel.material_override = m; _kegel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _kegel.set_meta("kein_lack", true); add_child(_kegel); _kegel.top_level = true
	_glanz = MeshInstance3D.new(); var gq := QuadMesh.new(); gq.size = Vector2(3.4, 3.4); _glanz.mesh = gq; var gm: StandardMaterial3D = Fx._mat("p_glow", true); gm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; gm.albedo_color = Color(1.0, 0.93, 0.80, 0.9); _glanz.material_override = gm; _glanz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _kopf.add_child(_glanz); _glanz.position.z = 1.0
	for q in platten:
		var b := StaticBody3D.new(); b.collision_layer = 1; b.add_to_group("glatt"); add_child(b); b.global_position = q; var n := Ent.glb("glitchwuerfel"); b.add_child(n); Ent.box(b, Vector3(2.6, 1.3, 2.6), Vector3(0, -0.65, 0)); _p.append(n.find_children("*", "MeshInstance3D", true, false)[0]); _an.append(0.0); _fuss.append(false); if gruppe != "": b.add_to_group("g_" + gruppe)
	if gruppe != "" and Game.geloest(gruppe): _fuss.fill(true)
func ziel() -> Vector3: var n := bahn.size() - 1; var k := pingpong(_s, float(n)); var i := mini(int(k), n - 1); return bahn[i].lerp(bahn[i + 1], k - i)
func _physics_process(dt: float) -> void:
	if bahn.size() < 2: return
	var n := bahn.size() - 1; var i := mini(int(pingpong(_s, float(n))), n - 1); _s += sb.dt(dt) * tempo / maxf(bahn[i].distance_to(bahn[i + 1]), 0.5); var z := ziel(); var o := _kopf.global_position; _kopf.look_at(z, Vector3.UP, true); _gabel.rotation.y = _kopf.rotation.y; o += _kopf.global_basis.z.normalized() * 0.72
	var d := z - o; var l := d.length(); var y := -d / l; var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized(); _kegel.global_transform = Transform3D(Basis(x, y * l, x.cross(y)), (o + z) * 0.5); _o.spot_angle = rad_to_deg(atan(weit / l)) * 1.05; _fluten()
	for q in _p.size(): var w := _p[q].global_position - z; w.y = 0; var soll := 1.0 if w.length() < weit or _fuss[q] else 0.0; _an[q] = move_toward(_an[q], soll, dt * (6.0 if soll > 0.0 else 1.7)); _p[q].visible = _an[q] > 0.01; _p[q].set_instance_shader_parameter("weg", 1.0 - _an[q])
	if gruppe != "": _schritte(dt)
const LINSE := 0.70
## Wer in den Strahl schaut, wird geblendet: der Schein vor der Linse waechst, je genauer sie zur Kamera zeigt
func _fluten() -> void:
	var c := get_viewport().get_camera_3d(); if c == null: return
	var k := maxf(0.0, _kopf.global_basis.z.normalized().dot((c.global_position - _kopf.global_position).normalized())); _glanz.scale = Vector3.ONE * (0.45 + 1.5 * k * k * k * k); (_glanz.material_override as StandardMaterial3D).albedo_color.a = 0.25 + 0.75 * k
func fehlt() -> int: return _fuss.count(false)
func _schritte(dt: float) -> void:
	var p := Game.player; if p == null or not p.is_on_floor() or p._dead: return
	_gesagt -= dt
	for i in _p.size():
		if _fuss[i]: continue
		var d := p.global_position - _p[i].global_position; if absf(d.x) > 1.6 or absf(d.z) > 1.6 or absf(d.y) > 0.35: continue
		_fuss[i] = true; Sfx.play("spiel_punkt", -2, 0.0, 0.8 + 0.09 * _fuss.count(true)); Fx.ring(_p[i].global_position + Vector3.UP * 0.05, 2.4, 0.4, Color(0.5, 1.0, 0.8)); Game.level.zaehl(gruppe)
	if ende.is_finite() and fehlt() > 0 and _gesagt <= 0.0 and not Game.geloest(gruppe) and p.global_position.distance_to(ende) < 2.6: _gesagt = 12.0; Game.level.merk_text("weg")
