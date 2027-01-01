class_name Fernsicht
extends Node3D
## Leben ausserhalb der begehbaren Welt: ferne Inseln, Aufziehwal, Badeenten, Papierboote, Ballons, Drachen, Moewen, springende Fische.
## Alle Tiere schauen im Modell nach +Z. Alles ohne Kollision; Bewegungen sind einfache Bahnen, damit es auch auf dem Handy fast nichts kostet.

const PLAN := {
	"insel": {"mitte": Vector3(10, 0, -66), "r": 105.0, "berge": [["ferninsel0", 250, 0.9, 1.6], ["ferninsel1", 300, 2.2, 1.9], ["ferninsel2", 210, 3.7, 1.3], ["ferninsel1", 340, 5.0, 2.4], ["ferninsel0", 380, 4.3, 2.2], ["ferninsel2", 330, 1.6, 2.0]], "wal": [[118.0, 0.020, 0.0], [175.0, -0.013, 2.0]], "enten": [[72.0, 0.4, 5]], "boote": 5, "ballons": [[Vector3(95, 42, -120), 14.0], [Vector3(-85, 55, -30), 20.0]], "drachen": Vector3(15, 21, -36), "bojen": [Vector3(26, 0, -18), Vector3(-24, 0, -62), Vector3(52, 0, -104), Vector3(-34, 0, -118)], "moewen": 9, "wolken": []},
	"suess": {"mitte": Vector3(0, 0, -8), "r": 150.0, "berge": [["eistuete", 290, 0.7, 6.0], ["eistuete", 340, 1.0, 9.0], ["eistuete", 270, 3.6, 6.5], ["donut", 230, 2.0, 11.0], ["donut2", 300, 5.2, 14.0], ["cupcake", 260, 4.4, 9.0], ["cupcake", 330, 2.7, 13.0], ["lutscher3", 225, 5.8, 4.2], ["lutscher3", 250, 0.15, 5.0], ["lutscher1", 235, 5.65, 4.0], ["stange", 240, 0.35, 9.0], ["stange", 300, 3.1, 11.0], ["kugelstiel0", 230, 2.3, 9.0], ["kugelstiel1", 245, 2.42, 11.0]], "wal": [[165.0, 0.016, 1.0], [205.0, -0.012, 4.0]], "enten": [[146.0, 1.2, 6], [158.0, 3.9, 4]], "boote": 6, "ballons": [[Vector3(60, 52, 70), 18.0], [Vector3(-110, 60, 40), 22.0], [Vector3(120, 66, -90), 20.0]], "drachen": Vector3(-24, 24, 58), "bojen": [Vector3(22, 0, 112), Vector3(-30, 0, 116), Vector3(112, 0, 60), Vector3(-122, 0, 52)], "moewen": 7, "wolken": [[Vector3(-50, 31, 10), 1.6], [Vector3(70, 38, -10), 2.0], [Vector3(20, 46, -120), 2.4], [Vector3(-110, 40, -110), 2.6], [Vector3(-20, 36, 84), 1.5], [Vector3(130, 44, 50), 2.2], [Vector3(34, 30, 20), 1.2]]},
	"aqua": {"mitte": Vector3(0, 0, 40), "r": 310.0, "berge": [["ferninsel0", 300, 0.9, 1.5], ["ferninsel1", 360, 2.2, 2.0], ["fernzelt1", 380, 1.5, 1.2], ["ferninsel2", 290, 3.9, 1.4], ["ferninsel0", 400, 5.2, 2.3]], "wal": [[285.0, 0.014, 0.0], [320.0, -0.011, 2.0]], "enten": [[252.0, 0.4, 5], [262.0, 3.2, 4]], "boote": 6, "ballons": [[Vector3(-160, 70, -120), 20.0], [Vector3(170, 82, 90), 26.0]], "drachen": Vector3(40, 58, 120), "bojen": [Vector3(30, 0, 112), Vector3(-34, 0, 118), Vector3(132, 0, 50), Vector3(-130, 0, 40)], "moewen": 9, "moewen_y": 54.0, "wolken": []},
	"zirkus": {"mitte": Vector3(0, 0, -8), "r": 150.0, "berge": [["fernzelt0", 270, 0.8, 1.0], ["fernzelt1", 320, 1.9, 1.3], ["fernzelt2", 260, 3.0, 1.0], ["fernzelt0", 350, 3.9, 1.6], ["fernzelt1", 280, 5.1, 1.1], ["fernzelt2", 360, 5.9, 1.7], ["ferninsel2", 300, 2.5, 1.6]], "wal": [[168.0, 0.014, 1.0], [210.0, -0.011, 4.0]], "enten": [[146.0, 1.2, 6], [158.0, 3.9, 4]], "boote": 6, "ballons": [[Vector3(-66, 48, 84), 16.0], [Vector3(110, 58, 40), 22.0], [Vector3(20, 66, -130), 20.0], [Vector3(-120, 60, -70), 18.0]], "drachen": Vector3(22, 26, 74), "bojen": [Vector3(22, 0, 112), Vector3(-30, 0, 116), Vector3(118, 0, 60), Vector3(-126, 0, 52)], "moewen": 5, "wolken": [[Vector3(-80, 44, 70), 1.8], [Vector3(90, 52, -120), 2.4], [Vector3(-130, 50, -110), 2.6], [Vector3(130, 46, 60), 2.0]]},
}
var _p: Dictionary
var _t := 0.0
var _wal: Array = []
var _enten: Array = []
var _boote: Array = []
var _ballons: Array = []
var _bojen: Array = []
var _moewen: Array = []
var _wolken: Array = []
var _drachen: Node3D
var _schwanz: Array[Node3D] = []
var _fische: Array = []
var _naechster := 3.0

func _still(n: Node) -> void:
	if n is GeometryInstance3D: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children(): _still(c)
func _neu(m: String, gross := 1.0, schatten := false) -> Node3D:
	var n := Ent.glb(m); for b: Node in n.find_children("*", "StaticBody3D", true, false): b.free()
	n.scale = Vector3.ONE * gross; add_child(n); if not schatten: _still(n)
	return n
func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; _p = PLAN[Game.world]; var m: Vector3 = _p.mitte; var g := RandomNumberGenerator.new(); g.seed = 3
	for b: Array in _p.berge: var n := _neu(b[0], b[3]); n.position = m + Vector3(sin(b[2]), 0, cos(b[2])) * b[1] + Vector3.DOWN * (b[3] * (1.7 if (b[0] as String).begins_with("eis") else 0.05)); n.rotation = Vector3(0.10 * sin(b[1]), g.randf() * TAU, 0.22 * cos(b[1]) if (b[0] as String).begins_with("eis") else 0.0)
	for w: Array in _p.wal: var n := _neu("wal", 2.6); _wal.append({"n": n, "f": n.get_node("fluke"), "r": w[0], "v": w[1], "a": w[2], "gespritzt": false})
	for e: Array in _p.enten: for i: int in e[2]: _enten.append({"n": _neu("ente", 2.4 if i == 0 else 1.4), "r": e[0] + sin(i * 2.0) * 1.2, "a": e[1] - (i * 3.4 + (2.0 if i > 0 else 0.0)) / float(e[0]), "i": i})
	for i: int in _p.boote: var a := g.randf() * TAU; _boote.append({"n": _neu("papierboot", 1.5), "a": a, "r": _p.r * g.randf_range(0.72, 1.12), "v": g.randf_range(0.004, 0.009) * (1 if i % 2 else -1), "h": g.randf() * TAU})
	for b: Array in _p.ballons: _ballons.append({"n": _neu("ballon", 2.1), "o": b[0], "r": b[1], "h": g.randf() * TAU})
	for b: Vector3 in _p.bojen: var n := _neu("boje", 1.3); var mt := (load("res://assets/materials/m_glass.tres") as StandardMaterial3D).duplicate() as StandardMaterial3D; (n.get_node("glas") as MeshInstance3D).material_override = mt; _bojen.append({"n": n, "o": b, "m": mt, "h": b.x})
	for i: int in _p.moewen: var n := _neu("gull", 1.7); _moewen.append({"n": n, "l": n.get_node("wing_l"), "r": n.get_node("wing_r"), "a": g.randf() * TAU, "d": g.randf_range(26, 62), "y": g.randf_range(19, 34) + float(_p.get("moewen_y", 0.0)), "v": g.randf_range(0.10, 0.17) * (1 if i % 3 else -1), "h": g.randf() * TAU, "o": m + Vector3(g.randf_range(-30, 30), 0, g.randf_range(-55, 55))})
	for w: Array in _p.wolken: var n := _neu("wolke", w[1] * 2.4); _wolken.append({"n": n, "o": w[0], "h": g.randf() * TAU})
	_drachen = _neu("drachen", 1.4); for i in 7: var s := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.34, 0.12, 0.03); s.mesh = b; s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(s); _schwanz.append(s)
	for i in 3: var f := _neu("fisch", 1.9); f.visible = false; _fische.append({"n": f, "t": -1.0, "o": Vector3.ZERO, "d": Vector3.RIGHT})
func stufe(q: int) -> void:
	for i in _moewen.size(): _moewen[i].n.visible = i < [3, 6, 99][q]
	for i in _boote.size(): _boote[i].n.visible = i < [2, 4, 99][q]

func _process(dt: float) -> void:
	_t += dt; var m: Vector3 = _p.mitte
	for w: Dictionary in _wal:
		w.a += w.v * dt; var n: Node3D = w.n; var u := fmod(_t + w.r, 26.0) / 26.0; var y := -0.9 + 1.0 * sin(_t * 0.6 + w.r); var kipp := 0.05 * sin(_t * 0.6 + w.r + 1.4)
		if u > 0.72: var q := (u - 0.72) / 0.28; y = lerpf(y, -7.5, sin(q * PI)); kipp += 0.32 * sin(q * TAU)                       # abtauchen, Fluke zuletzt
		n.position = m + Vector3(sin(w.a) * w.r, y, cos(w.a) * w.r); n.rotation = Vector3(kipp, w.a + PI / 2 * (1.0 if w.v > 0 else -1.0), 0.05 * sin(_t * 0.5)); (w.f as Node3D).rotation.x = 0.28 * sin(_t * 1.5 + w.r)
		if u > 0.30 and u < 0.34:
			if not w.gespritzt: w.gespritzt = true; Fx.burst("milch" if Game.world == "suess" else "splash", n.to_global(Vector3(0, -0.6, 2.0)), 4.5)
		else: w.gespritzt = false
	for e: Dictionary in _enten: var a: float = e.a + _t * 0.012; (e.n as Node3D).position = m + Vector3(sin(a) * e.r, 0.05 * sin(_t * 1.7 + e.i) - 0.25, cos(a) * e.r); (e.n as Node3D).rotation = Vector3(0.06 * sin(_t * 1.3 + e.i), a + PI / 2 + 0.12 * sin(_t * 0.7 + e.i), 0.08 * sin(_t * 1.9 + e.i * 1.3))
	for b: Dictionary in _boote: b.a += b.v * dt; (b.n as Node3D).position = m + Vector3(sin(b.a) * b.r, 0.06 * sin(_t * 1.4 + b.h) - 0.15, cos(b.a) * b.r * 1.05); (b.n as Node3D).rotation = Vector3(0.09 * sin(_t * 1.1 + b.h), b.a + PI / 2, 0.13 * sin(_t * 1.6 + b.h))
	for b: Dictionary in _ballons: (b.n as Node3D).position = b.o + Vector3(sin(_t * 0.03 + b.h) * b.r, sin(_t * 0.22 + b.h) * 1.8, cos(_t * 0.023 + b.h) * b.r); (b.n as Node3D).rotation = Vector3(0.03 * sin(_t * 0.6), _t * 0.05 + b.h, 0.03 * cos(_t * 0.5))
	for b: Dictionary in _bojen: (b.n as Node3D).position = b.o + Vector3.UP * 0.12 * sin(_t * 1.1 + b.h); (b.n as Node3D).rotation = Vector3(0.10 * sin(_t * 0.9 + b.h), b.h, 0.12 * sin(_t * 1.2 + b.h)); (b.m as StandardMaterial3D).emission_energy_multiplier = 3.0 if fmod(_t + b.h, 3.0) < 0.35 else 0.05
	for g: Dictionary in _moewen:
		var n: Node3D = g.n; if not n.visible: continue
		g.a += g.v * dt; n.position = g.o + Vector3(sin(g.a) * g.d, g.y + 2.5 * sin(_t * 0.3 + g.h), cos(g.a) * g.d); n.rotation = Vector3(0, g.a + (PI / 2 if g.v > 0 else -PI / 2), -0.30 if g.v > 0 else 0.30); var f := 0.10 + 0.45 * sin(_t * 7.0 + g.h) * smoothstep(-0.1, 0.4, sin(_t * 0.55 + g.h)); (g.l as Node3D).rotation.z = f; (g.r as Node3D).rotation.z = -f
	for w: Dictionary in _wolken: (w.n as Node3D).position = w.o + Vector3(sin(_t * 0.02 + w.h) * 16.0, sin(_t * 0.2 + w.h) * 0.9, cos(_t * 0.016 + w.h) * 10.0); (w.n as Node3D).rotation.y = w.h + _t * 0.012
	var k: Vector3 = _p.drachen + Vector3(sin(_t * 0.5) * 3.0, sin(_t * 0.83) * 1.3, cos(_t * 0.41) * 1.6); _drachen.position = k; _drachen.rotation = Vector3(-0.5 + 0.12 * sin(_t * 1.2), 0.5 + 0.2 * sin(_t * 0.5), 0.22 * sin(_t * 1.6))
	for i in _schwanz.size(): var s := _schwanz[i]; var q := (i + 1.0); s.position = k + Vector3(sin(_t * 2.3 - q * 0.7) * 0.16 * q, -1.5 - q * 0.52, 0.30 * q + cos(_t * 1.9 - q * 0.6) * 0.10 * q); s.rotation = Vector3(0, _t + q, sin(_t * 3.0 - q))
	_springen(dt)
## Fische springen dort, wo Nilo gerade aufs Wasser schaut
func _springen(dt: float) -> void:
	var p := Game.player; if p == null: return
	_naechster -= dt
	if _naechster <= 0.0:
		_naechster = randf_range(2.5, 6.5); var cam := get_viewport().get_camera_3d(); var r := randf_range(-0.6, 0.6); var d := Vector3.FORWARD; if cam: d = -cam.global_basis.z
		d.y = 0; var o := p.global_position + d.normalized().rotated(Vector3.UP, r) * randf_range(16.0, 42.0); o.y = 0.0; var b: Boden = Game.level.boden
		for f: Dictionary in _fische: if f.t < 0.0 and (b == null or b.hoehe(o.x, o.z) < -0.4) : f.t = 0.0; f.o = o; f.d = Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU); (f.n as Node3D).visible = true; Fx.burst(Game.level.nass(o), o, 0.7); break
	for f: Dictionary in _fische:
		if f.t < 0.0: continue
		f.t += dt / 0.95; var n: Node3D = f.n; var u: float = f.t; n.position = f.o + f.d * u * 2.6 + Vector3.UP * (6.4 * u * (1.0 - u) - 0.1); n.rotation = Vector3((2.0 * u - 1.0) * 1.05, atan2(f.d.x, f.d.z), 0)
		if u >= 1.0: f.t = -1.0; n.visible = false; Fx.burst(Game.level.nass(f.o), n.position, 0.8); Sfx.at("splash", n.position, -17, 0.1, 1.7)
