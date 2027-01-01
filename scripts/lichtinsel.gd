class_name Lichtinsel
extends Node3D
## Die Insel des Lichts. Jede Gruppe Birnen hat ihr eigenes Material, damit sie nacheinander an- und wieder ausgehen koennen.
var an: Array[float] = []                                  ## sechs Gruppen am Baum, dann der Kern, dann vier Ringstuecke
var _m: Array[StandardMaterial3D] = []
var _hof: Array[MeshInstance3D] = []
var _ring: Array[Node3D] = []
var _stein: Array[Node3D] = []
var _baum: OmniLight3D
var _unten: OmniLight3D
var _t := 0.0
var _tropf := 0.0
const TROPFEN := Vector3(0, -56, 0)

func _ready() -> void:
	var g := Ent.glb("lichtinsel"); add_child(g); var r := Ent.glb("lichtinsel_ring"); add_child(r)
	for i in 6: _gruppe(g.find_child("birnen%d" % i, true, false) as MeshInstance3D, "o_birne")
	_gruppe(g.find_child("kern", true, false) as MeshInstance3D, "o_kern")
	for i in 4: _gruppe(r.find_child("licht%d" % i, true, false) as MeshInstance3D, "o_birne"); _ring.append(r.find_child("ring%d" % i, true, false) as Node3D)
	for q: Array in [[Vector3(0, 27, 0), 62.0, 0.34], [Vector3(0, -22, 0), 66.0, 0.30], [Vector3(0, 30, 0), 26.0, 0.5]]:
		var h := MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2.ONE * float(q[1]); h.mesh = m; var mt: StandardMaterial3D = Fx._mat("p_glow", true); mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; mt.disable_fog = true; h.material_override = mt; h.position = q[0]; h.set_meta("k", q[2]); h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(h); _hof.append(h)
	_baum = OmniLight3D.new(); _baum.position = Vector3(0, 21, 0); _baum.omni_range = 70.0; _baum.omni_attenuation = 0.7; _baum.light_color = Color(1.0, 0.74, 0.40); add_child(_baum); _unten = OmniLight3D.new(); _unten.position = Vector3(0, -36, 18); _unten.omni_range = 60.0; _unten.omni_attenuation = 0.7; _unten.light_color = Color(1.0, 0.62, 0.30); add_child(_unten)
	for i in 7:
		var b := Ent.glb("lichtbrocken%d" % (i % 3)); add_child(b); var a := i * TAU / 7.0 + 0.4; b.position = Vector3(cos(a), 0, sin(a)) * (52.0 + 9.0 * (i % 3)) + Vector3.UP * (-14.0 + 11.0 * (i % 4)); b.rotation.y = i * 1.9; b.scale = Vector3.ONE * (1.0 + 0.25 * (i % 2)); _stein.append(b)
		for mi: MeshInstance3D in b.find_children("birnen0", "MeshInstance3D", true, false): mi.material_override = _m[i % 6]
	_setze()
func _gruppe(n: MeshInstance3D, stoff: String) -> void:
	var m := (load("res://assets/materials/%s.tres" % stoff) as StandardMaterial3D).duplicate() as StandardMaterial3D; n.material_override = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _m.append(m); an.append(0.0)
func setze(i: int, k: float) -> void: an[i] = k
func alle(k: float) -> void: for i in an.size(): an[i] = k
func _setze() -> void:
	for i in _m.size(): var k := an[i]; _m[i].albedo_color = Color(0.20, 0.15, 0.12).lerp(Color(1.0, 0.74, 0.38), k); _m[i].emission_energy_multiplier = k * (2.6 if i == 6 else 1.5)
	var b := 0.0
	for i in 6: b += an[i] / 6.0
	_baum.light_energy = b * 11.0; _unten.light_energy = an[6] * 9.0; for i in 3: var h := _hof[i]; (h.material_override as StandardMaterial3D).albedo_color = Color(1.0, 0.62, 0.26) * (float(h.get_meta("k")) * (an[6] if i == 1 else b))
func _process(dt: float) -> void:
	_t += dt; _setze(); for i in _ring.size(): _ring[i].position.y = 1.2 * sin(_t * 0.35 + i * 1.7)
	for i in _stein.size(): _stein[i].position.y += sin(_t * 0.5 + i * 1.3) * 0.25 * dt; _stein[i].rotation.y += dt * 0.03
	_tropf -= dt; if _tropf < 0.0 and an[6] > 0.5: _tropf = 1.5; tropfen()
## Ein Tropfen Licht loest sich unten vom Kern und faellt als Sternschnuppe hinunter
func tropfen() -> void:
	var k := Node3D.new(); add_child(k); k.position = TROPFEN
	for i in 9:
		var q := MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2.ONE * (6.4 - i * 0.55); q.mesh = m; var mt: StandardMaterial3D = Fx._mat("p_glow", true); mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; mt.disable_fog = true; mt.albedo_color = Color(1.5, 1.05, 0.55) * (1.0 - i * 0.105); q.material_override = mt; k.add_child(q)
	var t := create_tween().set_parallel(); t.tween_method(func(z: float) -> void:
		k.position = TROPFEN + Vector3.DOWN * 150.0 * z * z; for i in k.get_child_count(): (k.get_child(i) as Node3D).position.y = i * 5.5 * z * z, 0.0, 1.0, 2.6)
	t.chain().tween_callback(k.queue_free)
