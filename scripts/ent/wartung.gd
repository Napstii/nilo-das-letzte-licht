class_name Wartung
extends Node3D
## Wartungsschacht hinter dem Filterwerk, innen trocken. Von unten nach oben braucht man jeden Aufsatz: Kugeln lassen Gitter aus der Wand fahren, die Hand greift den Ring an der
## Laufkatze, im Dunkeln des Nachtschirms halten die Sternplatten, der Zeitknopf haelt den Luefter an, und die Hupe oeffnet die Luke vor dem Licht. Ursprung: Mitte am Boden
@export var licht := "filter5"
const LUEFTER := 25.8
const LUKE := Vector3(-7.0, 33.4, 0)
var _sb: Standbild
var _rad: Node3D
var _fl: AnimatableBody3D
var _v := 11.0
var _ho: Luke
var _roste: Array[Rost] = []
var _war := false
class Rost extends AnimatableBody3D:
	## Gitterrost, der aus der Wand faehrt. zeit: so lange bleibt er draussen
	var zeit := 6.0
	var raus := 0.0
	var rein := Vector3.ZERO
	var _u := 0.0
	var _m: Node3D
	func _ready() -> void: collision_layer = 1; collision_mask = 0; sync_to_physics = false; add_to_group("glatt"); _m = Ent.glb("gitterrost"); add_child(_m); _u = position.z; _stell(0.0)
	func _stell(k: float) -> void: position.z = _u + rein.z * (1.0 - k); visible = k > 0.03
	func an() -> void:
		if raus <= 0.0: Sfx.at("presse", global_position, -4, 0.05, 1.3)
		raus = zeit
	var _k := 0.0
	func _physics_process(dt: float) -> void:
		if raus <= 0.0 and _k <= 0.0: return
		var v := raus; raus -= dt; if v > 0.0 and raus <= 0.0: Sfx.at("presse", global_position, -6, 0.05, 0.9)
		if raus > 0.0 and raus < 1.6 and fmod(raus, 0.4) < dt: Sfx.at("tick", global_position, -6, 0.0, 1.2)
		_k = move_toward(_k, 1.0 if raus > 0.0 else 0.0, dt * (4.0 if raus > 0.0 else 2.2)); _stell(smoothstep(0.0, 1.0, _k)); _m.position.x = sin(raus * 40.0) * 0.03 if raus > 0.0 and raus < 1.2 else 0.0
class Ziel extends StaticBody3D:
	## Scheibe an der Wand, nur eine Kugel bewegt sie
	var rost: Rost
	var _m: Node3D
	var _r := 0.0
	var _zu := 0.0
	func _ready() -> void: collision_layer = 1 | 4; collision_mask = 0; add_to_group("hittable"); add_to_group("glatt"); set_meta("dash_r", 0.0); set_meta("pound_r", 0.0); _m = Ent.glb("wandziel"); add_child(_m); var c := Ent.cyl(self, 0.98, 0.30, 0.0); c.rotation.x = PI / 2; c.position = Vector3(0, 0, 0.15)
	func mitte() -> Vector3: return to_global(Vector3(0, 0, 0.25))
	func radius() -> float: return 0.95
	func hit(art: String, _by: Node3D) -> void:
		if art != "kugel":
			if _zu <= 0.0: _zu = 3.0; Sfx.at("gummi", global_position, -6); Game.level.merk_text("schacht_ziel")
			return
		_r = 1.0; Sfx.at("scheibe", global_position, 0, 0.05, 1.1); Fx.burst("spark", mitte(), 1.0); Game.buzz(20, 0.5); rost.an()
	func _process(dt: float) -> void: _zu -= dt; if _r > 0.0: _r = maxf(0.0, _r - dt * 1.4); _m.rotation.y = _r * _r * TAU * 1.0; _m.scale = Vector3.ONE * (1.0 + 0.12 * sin(_r * PI))
class Luke extends Node3D:
	## Runde Luke mit Trichter: Ein Huper, und sie geht fuer ein paar Sekunden auf
	const OFFEN := 4.2
	var rest := 0.0
	var immer := false
	var _b: Array[Node3D] = []
	var _w: StaticBody3D
	var _k := 0.0
	func _ready() -> void:
		add_to_group("hupbar"); set_meta("dick", 3.4); add_child(Ent.glb("hupkranz")); var f := 1.75 / 6.82
		for i in 8:
			var a := TAU * i / 8.0; var p := Node3D.new(); add_child(p); p.position = Vector3(cos(a) * Filterrad.ANGEL * f, sin(a) * Filterrad.ANGEL * f, -0.20); p.rotation.z = a - PI / 2; var g := Node3D.new(); p.add_child(g); var b := Ent.glb("torblatt"); b.scale = Vector3.ONE * f; b.position.y = 0.55 * f; g.add_child(b); _b.append(g)
			for s: Node in b.find_children("*", "StaticBody3D", true, false): s.queue_free()
		_w = StaticBody3D.new(); _w.collision_layer = 1; _w.add_to_group("glatt"); add_child(_w); var c := Ent.cyl(_w, 1.8, 0.2, 0.0); c.rotation.x = PI / 2; c.position = Vector3(0, 0, -0.2)
	func mitte() -> Vector3: return to_global(Vector3(0, 2.5, 0.5))
	func hupe(von: Vector3, _d: float) -> void:
		var q := PhysicsRayQueryParameters3D.create(von, to_global(Vector3(0, 2.5, 1.3)), 1); q.exclude = [Game.player.get_rid()]; if not get_world_3d().direct_space_state.intersect_ray(q).is_empty(): return
		if rest <= 0.0: Sfx.at("slam", global_position, -4, 0.0, 1.5); Fx.burst("spark", mitte(), 0.8)
		rest = OFFEN
	func _physics_process(dt: float) -> void:
		if immer: rest = 1.0
		if rest > 0.0 and not immer: var v := rest; rest -= dt; if rest < 2.0 and fmod(v, 0.5) < dt: Sfx.at("tick", global_position, -4, 0.0, 1.3)
		var z := 1.0 if rest > 0.0 else 0.0; if _k == z: return
		if z == 0.0 and _k == 1.0: Sfx.at("slam", global_position, -5, 0.0, 1.1)
		_k = move_toward(_k, z, dt * 5.0); for g in _b: g.rotation.x = 1.57 * _k
		(_w.get_child(0) as CollisionShape3D).disabled = _k > 0.5
func _raum(p: Vector3, yaw: float, n: Node3D) -> Node3D: n.position = p; n.rotation.y = yaw; add_child(n); return n
func _ready() -> void:
	_war = Game.has_light("aqua", licht); var t := Trockenraum.new(); t.halb = Vector3(7.08, 36.0, 6.5); t.stand = 0.35; add_child(t); var t2 := Trockenraum.new(); t2.halb = Vector3(2.4, 4.8, 2.5); t2.position = Vector3(-9.3, 31.0, 0); add_child(t2)
	# Eingang: davor steht das Wasser wie eine Wand
	var q := MeshInstance3D.new(); var z := CylinderMesh.new(); z.top_radius = 2.52; z.bottom_radius = 2.52; z.height = 0.02; z.radial_segments = 48; q.mesh = z; q.rotation.z = PI / 2; q.position = Vector3(7.08, 5, 0); var mt := ShaderMaterial.new(); mt.shader = load("res://shaders/wasserkugel.gdshader"); mt.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); q.material_override = mt; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(q)
	# 1. Kugeln
	for a: Array in [[Vector3(3.2, 2.9, -5.48), Vector3(-4.6, 4.6, 6.48), PI, 7.0], [Vector3(-1.7, 5.0, -5.48), Vector3(-6.98, 9.9, -2.6), PI / 2, 5.0]]:
		var r := Rost.new(); r.position = a[0]; r.rein = Vector3(0, 0, -2.05); r.zeit = a[3]; add_child(r); _roste.append(r); var s := Ziel.new(); s.rost = r; _raum(a[1], a[2], s)
	# 2. Hand
	var g := Griffring.new(); g.model = "krangriff"; g.fahrt = Vector3(0, 0, 4.2); g.dauer = 4.6; _raum(Vector3(-1.0, 13.6, 0), 0.0, g)
	# 3. Nachtschirm
	for a: Array in [[Vector3(1.5, 16.2, -4.3), Vector3.ZERO, 6.0], [Vector3(-2.9, 18.0, -4.3), Vector3(0, 0, 4.6), 4.4], [Vector3(-5.1, 19.9, -0.9), Vector3.ZERO, 6.0]]: var n := Nachtplatte.new(); n.travel = a[1]; n.period = a[2]; _raum(a[0], 0.0, n)
	# 4. Feder und Luefter
	var f := SpringPad.new(); f.height = 6.6; _raum(Vector3(-1.0, 21.5, 2.75), 0.0, f)
	_fl = AnimatableBody3D.new(); _fl.sync_to_physics = false; _fl.collision_layer = 0; _fl.add_to_group("glatt"); _raum(Vector3(0, LUEFTER, 0), 0.0, _fl); _rad = Ent.glb("luefterrad"); _fl.add_child(_rad); Ent.cyl(_fl, 0.72, 0.9, 0.0)
	for i in 3: var c := Ent.box(_fl, Vector3(3.0, 0.16, 1.5), Vector3(2.1, 0, 0).rotated(Vector3.UP, TAU * i / 3.0)); c.rotation = Vector3(0, TAU * i / 3.0, 0)
	_sb = Standbild.an(_fl, Vector3.ZERO, 3.2); _sb.weit = 16.0; _sb.los.connect(func() -> void: _fl.collision_layer = 1); _sb.weiter.connect(func() -> void: if not _war: _fl.collision_layer = 0)
	# 5. Hand und Hupe
	var h := Griffring.new(); h.model = "krangriff"; h.fahrt = Vector3(0, 0, 2.0); h.dauer = 6.0; _raum(Vector3(-1.5, 30.9, 0), 0.0, h)
	_ho = Luke.new(); _raum(LUKE, PI / 2, _ho); if _war: _ruhe()
func _ruhe() -> void: _v = 0.0; _ho.immer = true; _fl.collision_layer = 1; _sb.sperre = func() -> bool: return true
func drin(p: Vector3) -> bool: var q := to_local(p); return q.x > -12.0 and q.x < 7.1 and absf(q.z) < 6.6 and q.y > -0.5 and q.y < 36.5
func _physics_process(dt: float) -> void:
	if not _war and Game.has_light("aqua", licht): _war = true; _ruhe()
	var p := Game.player; if p == null or p.global_position.distance_to(global_position) > 60.0: return
	_fl.rotation.y -= _v * _sb.dt(dt)
	if _war or _sb.steht or Game.state != Game.State.PLAY or not drin(p.global_position): return
	var l := to_local(p.global_position); if Vector2(l.x, l.z).length() > 3.75 or l.y + 1.25 < LUEFTER - 0.35 or l.y > LUEFTER + 0.5: return
	var von_unten := l.y < LUEFTER - 0.3; if p.inv <= 0.0: p.hurt(to_global(Vector3(0, LUEFTER, 0)), 4.0); Sfx.at("slam", p.global_position, -2, 0.05, 1.4); Game.level.merk_text("schacht_luefter")
	p.velocity.y = -9.0 if von_unten else 11.0; if von_unten: p.global_position.y = minf(p.global_position.y, to_global(Vector3(0, LUEFTER - 1.65, 0)).y)
