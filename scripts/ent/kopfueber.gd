class_name Kopfueber
extends Traumraum
## Ein Salon, in dem Nilo an der Zimmerdecke entlanglaeuft. Gebaut ist alles umgekehrt: Die Decke ist sein Boden, die Moebel haengen ueber ihm. Erst die gedrehte Kamera stellt das Zimmer wieder richtig herum.
## Der Weg fuehrt in Richtung -x. Abschnitte: [Art, Anfang s, Werte]; s = -x in Metern
const LANG := 104.0
const DECKE := [[0.0, 8], [8.0, 4], [16.6, 4], [31.0, 8], [39.0, 8], [47.0, 4], [62.5, 4], [75.0, 4], [88.0, 8], [96.0, 8]]      # [Anfang, Laenge]
const KRON := [[10.0, 0, 0.0], [18.6, 1, 0.0], [64.5, 0, 0.0], [77.0, 1, 0.0], [92.0, 0, -1.2]]                                    # [s, Groesse, z]
const PENDEL := [[33.6, 0.0], [38.0, 1.3], [42.4, 2.6], [46.2, 3.9]]
const VENTI := [[25.9, 0.85], [55.2, -0.95], [69.9, 1.05]]
const LAMPEN := [[8.9, 1.9], [17.4, 1.9], [75.9, 1.7]]                                                                              # federnde Deckenlampen
class Haengelampe:
	var n: Node3D; var ph := 0.0; var s := 0.0
class Federlampe:
	var n: Node3D; var g: Node3D; var t := 0.0
var _pendel: Array[Haengelampe] = []
var _feder: Array[Federlampe] = []
var _venti: Array = []
var _t := 0.0
var _kam := Vector3.ZERO
func _init() -> void: regel = "Hoppla, hier steht ja alles auf dem Kopf!\nOder stehst du auf dem Kopf?"
func grenze() -> float: return 140.0
func tiefe() -> float: return global_position.y - 7.0
func start_ort() -> Vector3: return global_position + Vector3(-1.9, 0.1, 0.6)
func start_yaw() -> float: return -PI * 0.5
func _bau() -> void:
	for d: Array in DECKE: var m := glb("salon_decke%d" % d[1], Vector3(-d[0] - d[1] * 0.5, 0, 0)); for b: StaticBody3D in m.find_children("*", "StaticBody3D", true, false): b.add_to_group("glatt")
	for i in int(LANG / 8.0): var x := -4.0 - i * 8.0; glb("salon_wand%d" % (i % 3), Vector3(x, 0, -3.5)); glb("salon_boden%d" % [0, 2, 1][i % 3], Vector3(x, 10.0, 0)); if i % 2 == 0: lampe(Vector3(x, 5.2, 3.2), Color(1.0, 0.86, 0.68), 13.0, 1.9)
	for e in 2: glb("salon_wand2", Vector3(0.16 if e == 0 else -LANG - 0.16, 0, 0.0), -PI * 0.5 if e == 0 else PI * 0.5)
	wand(Vector3(LANG + 2.0, 26, 0.5), Vector3(-LANG * 0.5, 5, 3.55)); wand(Vector3(LANG + 2.0, 26, 0.5), Vector3(-LANG * 0.5, 5, -3.35)); wand(Vector3(0.5, 26, 8), Vector3(0.1, 5, 0)); wand(Vector3(0.5, 26, 8), Vector3(-LANG - 0.1, 5, 0)); wand(Vector3(LANG, 0.5, 8), Vector3(-LANG * 0.5, 7.6, 0))
	glb("flur_tuer", Vector3(-1.3, 0, -3.28))
	for k: Array in KRON: var m := glb("salon_kron%d" % k[1], Vector3(-k[0], 0, k[2])); for b: StaticBody3D in m.find_children("*", "StaticBody3D", true, false): b.add_to_group("glatt"); b.add_to_group("duenn")
	for q: Array in PENDEL: var p := Haengelampe.new(); p.n = glb("salon_pendel", Vector3(-q[0], 10.0, 0)); p.ph = q[1]; p.s = q[0]; _pendel.append(p)
	for q: Array in VENTI:
		var m := glb("salon_venti", Vector3(-q[0], -0.75, 0)); var st := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.09; c.bottom_radius = 0.09; c.height = 11.0; st.mesh = c; st.material_override = load("res://assets/materials/d_holzdunkel.tres"); st.position = Vector3(0, 5.5, 0); m.add_child(st)
		var fl := m.find_child("fluegel", true, false) as Node3D; var b := AnimatableBody3D.new(); b.sync_to_physics = true; b.collision_layer = 1; b.add_to_group("glatt"); b.position = m.position; add_child(b); fl.get_parent().remove_child(fl); fl.owner = null; b.add_child(fl); fl.transform = Transform3D.IDENTITY; Ent.cyl(b, 0.55, 0.45, 0.80)
		for i in 4: var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(3.2, 0.14, 0.98); cs.shape = bx; cs.transform = Transform3D(Basis(Vector3.UP, i * PI * 0.5), Vector3.ZERO) * Transform3D(Basis(), Vector3(2.0, 0.76, 0)); b.add_child(cs)
		_venti.append([b, float(q[1])])
	for q: Array in LAMPEN: var f := Federlampe.new(); f.n = glb("salon_lampe", Vector3(-q[0], 0, q[1])); f.g = f.n.find_child("glas", true, false); _feder.append(f)
func _neu() -> void: _t = 0.0; Game.player.spiegel = true
func _physics_process(dt: float) -> void:
	super(dt); if not drin: return
	_t += dt
	for v: Array in _venti: (v[0] as Node3D).rotate_y(v[1] * dt)
	var p := Game.player
	for q in _pendel:
		var w := sin(_t * 2.25 + q.ph) * 0.34; q.n.rotation.x = w; if Game.state != Game.State.PLAY or _zu: continue
		var o: Vector3 = q.n.global_transform * Vector3(0, -8.4, 0); var b := p.global_position + Vector3.UP * 0.7
		if Vector2(b.x - o.x, b.z - o.z).length() < 1.25 and absf(b.y - o.y) < 1.15: p.hurt(Vector3(o.x + 0.4, p.global_position.y, o.z), 6.0)
	for f in _feder:
		f.t = maxf(0.0, f.t - dt * 3.0); f.g.scale = Vector3(1.0 + 0.10 * f.t, 1.0 - 0.45 * f.t, 1.0 + 0.10 * f.t); var d := p.global_position - f.n.global_position
		if Vector2(d.x, d.z).length() < 1.25 and d.y > -0.1 and d.y < 0.95 and p.velocity.y <= 0.1 and p.st in [Nilo.S.NORMAL, Nilo.S.POUND] and f.t <= 0.0: f.t = 1.0; p.bounce(5.2); Sfx.play("bounce", -3)
func _lauf(_dt: float) -> void:
	var q := to_local(Game.player.global_position); if absf(q.x + 1.3) < 0.7 and q.z < -2.5 and absf(q.y) < 0.5 and Game.move_input().y < -0.3: raus()
func kamera() -> Array: return [global_position + _kam, global_position + Vector3(_kam.x, _kam.y - 0.6, 0), 46.0, PI]
func _stell(dt: float) -> void: var q := to_local(Game.player.global_position); _kam = _kam.lerp(Vector3(clampf(q.x - 2.0, -LANG + 7.0, -7.0), 4.6 + clampf(q.y * 0.25, -0.6, 0.9), 14.5), 1.0 - exp(-dt * 4.0))
