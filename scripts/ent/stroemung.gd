class_name Stroemung
extends Node3D
## Stroemung entlang einer Linie: zieht Nilo mit (oder drueckt ihn zurueck, wenn er dagegen schwimmt). Weiche Streifen zeigen, wohin es geht
@export var punkte: PackedVector3Array = []       ## Weltorte
@export var radius := 2.4
@export var kraft := 6.0
@export var sammelt := 1.2                        ## wie stark sie zur Mitte zieht
@export var sichtbar := true
@export var zahl := 40                            ## Blasen, die mitschwimmen
@export var zieht := true                         ## false: nur das Bild, den Zug rechnet jemand anderes
var an := true
var k := 1.0
var laenge := 0.0
var _p: PackedVector3Array = []                   ## feiner unterteilt
var _l: PackedFloat32Array = []
var _mt: ShaderMaterial
var _m: MeshInstance3D
static func fein(a: PackedVector3Array, schritt := 1.5) -> PackedVector3Array:
	if a.size() < 2: return a
	var o: PackedVector3Array = []
	for i in a.size() - 1:
		var p0 := a[i - 1] if i > 0 else a[0] * 2.0 - a[1]; var p3 := a[i + 2] if i + 2 < a.size() else a[i + 1] * 2.0 - a[i]; var n := maxi(1, ceili(a[i].distance_to(a[i + 1]) / schritt))
		for j in n: o.append(a[i].cubic_interpolate(a[i + 1], p0, p3, j / float(n)))
	o.append(a[a.size() - 1]); return o
func _ready() -> void:
	_p = fein(punkte); _l = [0.0]
	for i in _p.size() - 1: _l.append(_l[i] + _p[i].distance_to(_p[i + 1]))
	laenge = _l[_l.size() - 1]; if sichtbar: _bau()
func _bau() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 14; var o := _p[0]; var hoch := Vector3.UP
	for i in _p.size():
		var d := (_p[mini(i + 1, _p.size() - 1)] - _p[maxi(i - 1, 0)]).normalized(); var s := d.cross(hoch); s = s.normalized() if s.length() > 0.05 else Vector3.RIGHT; hoch = s.cross(d).normalized()
		for j in n + 1: var a := TAU * j / n; var q := s * cos(a) + hoch * sin(a); st.set_normal(q); st.set_uv(Vector2(j / float(n), _l[i])); st.add_vertex(_p[i] - o + q * radius * 0.82)
	for i in _p.size() - 1:
		for j in n: var a := i * (n + 1) + j; for x: int in [a, a + 1, a + n + 1, a + 1, a + n + 2, a + n + 1]: st.add_index(x)
	_m = MeshInstance3D.new(); _m.mesh = st.commit(); _m.top_level = true; _mt = ShaderMaterial.new(); _mt.shader = load("res://shaders/stroemung.gdshader"); _mt.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); _mt.set_shader_parameter("tempo", kraft); _m.material_override = _mt; _m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_m); _m.global_position = o
## Naechste Stelle auf der Linie: {d Abstand, s Strecke, dir Richtung, o Ort}
func bei(p: Vector3) -> Dictionary:
	var b := {"d": 1e9, "s": 0.0, "dir": Vector3.FORWARD, "o": Vector3.ZERO}
	for i in _p.size() - 1:
		var q := Geometry3D.get_closest_point_to_segment(p, _p[i], _p[i + 1]); var d := q.distance_to(p)
		if d < b.d: b = {"d": d, "s": _l[i] + _p[i].distance_to(q), "dir": (_p[i + 1] - _p[i]).normalized(), "o": q}
	return b
func ort(s: float) -> Vector3:
	s = clampf(s, 0.0, laenge)
	for i in _p.size() - 1: if _l[i + 1] >= s: return _p[i].lerp(_p[i + 1], (s - _l[i]) / maxf(0.001, _l[i + 1] - _l[i]))
	return _p[_p.size() - 1]
func setze(a: bool) -> void: an = a
## Die Streifen laufen schneller oder langsamer, ohne zu springen
func tempo(v: float) -> void: if _mt: _weg_ += v * get_physics_process_delta_time(); _mt.set_shader_parameter("weg", _weg_); _mt.set_shader_parameter("tempo", 0.0)
var _weg_ := 0.0
func _physics_process(dt: float) -> void:
	var z := 1.0 if an else 0.0
	if k != z: k = move_toward(k, z, dt * 1.5); if _mt: _mt.set_shader_parameter("k", k); _m.visible = k > 0.01
	var p := Game.player; if p == null or not zieht or k < 0.05 or p.st != Nilo.S.SWIM and p.st != Nilo.S.HURT or not p.schwimm.nass: return
	var o := p.schwimm.mitte(); if o.distance_to(_p[0]) > laenge + 8.0: return
	var b := bei(o); if b.d > radius: return
	var f := k * clampf((radius - float(b.d)) / (radius * 0.35), 0.0, 1.0); p.sog += (b.dir as Vector3) * kraft * f + ((b.o as Vector3) - o) * sammelt * f
