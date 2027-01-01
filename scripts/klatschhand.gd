class_name Klatschhand
extends Node3D
## Zweiter Aufsatz: eine Hand an der Feder. Sie schnappt nach allem in der Gruppe "greifbar" vor Nilo, sonst klatscht sie nach vorn.
## Greifbares kennt griff() (Punkt), art_griff() (zug = Nilo fliegt hin, holen = kommt her, ziehen = Ruck), greif_bereit() und gegriffen(Nilo).
enum H { DA, RAUS, ZUG, HALT, ZUR }
const WEIT := 14.0
const OHNE := 6.5              ## ohne Ziel so weit nach vorn
const TEMPO := 48.0
var p: Nilo
var st := H.DA
var ziel: Node3D
var vor: Node3D                ## das bekaeme er gerade zu fassen
var _t := 0.0
var _hin := Vector3.ZERO
var _richt := Vector3.FORWARD
var _fest := 0.0
var _hand: Node3D
var _arm: MeshInstance3D
var _marke: MeshInstance3D
var _mk := 0.0
static var _feder: ArrayMesh

func _init(n: Nilo) -> void: p = n
func _ready() -> void:
	top_level = true; _hand = Ent.glb("klatschhand"); _hand.scale = Vector3.ONE * 1.35; add_child(_hand); _arm = MeshInstance3D.new(); _arm.mesh = _spirale(); _arm.material_override = load("res://assets/materials/t_tin.tres"); add_child(_arm); _hand.visible = false; _arm.visible = false
	_marke = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.6, 1.6); _marke.mesh = q; var m := ShaderMaterial.new(); m.shader = load("res://shaders/marke.gdshader"); m.render_priority = 5; _marke.material_override = m; _marke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _marke.visible = false; _marke.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; _marke.extra_cull_margin = 4.0; add_child(_marke)
## Schraubenfeder der Laenge 1 entlang z
static func _spirale() -> ArrayMesh:
	if _feder: return _feder
	var v: PackedVector3Array = []; var n: PackedVector3Array = []; var ix: PackedInt32Array = []; var win := 16; var teile := win * 12; var r := 0.075; var d := 0.019; var e := 6
	for i in teile + 1:
		var k := float(i) / teile; var a := k * win * TAU; var o := Vector3(cos(a) * r, sin(a) * r, k); var aus := Vector3(cos(a), sin(a), 0)
		for j in e: var b := TAU * j / e; var w := aus * cos(b) + Vector3(0, 0, 1) * sin(b); v.append(o + Vector3(w.x * d, w.y * d, w.z * d * 0.25)); n.append(w)
	for i in teile: for j in e: var a := i * e + j; var b := i * e + (j + 1) % e; ix.append_array([a, a + e, b, b, a + e, b + e])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_NORMAL] = n; ar[Mesh.ARRAY_INDEX] = ix; _feder = ArrayMesh.new(); _feder.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return _feder

func brust() -> Vector3: return p.global_position + Vector3.UP * 0.85
static func punkt(q: Node3D) -> Vector3: return q.griff() if q.has_method("griff") else Kugel.punkt(q)
static func taugt(q: Node3D) -> bool: return is_instance_valid(q) and q.is_inside_tree() and (q.greif_bereit() if q.has_method("greif_bereit") else Kugel.taugt(q))
func frei(q: Node3D) -> bool:
	var z := punkt(q); var a := brust(); var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, z, 1)); return h.is_empty() or h.collider == q or h.position.distance_to(z) < 0.75
## Das Naechste vor ihm. In der Luft zaehlt auch, wohin der Stick zeigt
func suche() -> Node3D:
	var a := brust(); var f := p.facing(); var best: Node3D = null; var wert := 1e9; var i := Game.move_input(); if i.length() > 0.3 and Game.cam: f = (f + (Basis(Vector3.UP, Game.cam.yaw) * Vector3(i.x, 0, i.y)).normalized() * 0.9).normalized()
	for g: String in ["greifbar", "hittable"]:
		for q: Node3D in get_tree().get_nodes_in_group(g):
			var gegner := g == "hittable"; if gegner and q.has_method("griff"): continue
			var d := punkt(q) - a; var l := d.length(); if l > (8.0 if gegner else WEIT) or l < 0.35 or not taugt(q): continue
			var fl := Vector2(d.x, d.z).length(); var c := 1.0 if fl < 1.0 else Vector2(d.x, d.z).normalized().dot(Vector2(f.x, f.z)); if c < (0.70 if gegner else 0.30): continue
			var w := l * (1.0 + 2.6 * (1.0 - c)) * (1.5 if gegner else 1.0); if w >= wert or not frei(q): continue
			best = q; wert = w
	return best
func an() -> bool: return Game.aufsatz == "hand" and p.n0l1 != null

func los() -> void:
	if st != H.DA: return
	ziel = suche(); _t = 0.0; st = H.RAUS; var a := brust(); var z := punkt(ziel) if ziel else a + p.facing() * OHNE; _hin = z; _richt = (z - a).normalized()
	if ziel == null:
		var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, z, 1)); if h: _hin = h.position - _richt * 0.25
	elif p.is_on_floor() and Vector2(p.velocity.x, p.velocity.z).length() < 3.0: p.yaw = atan2(_richt.x, _richt.z)
	_hand.global_position = p.n0l1.muendung(); _hand.visible = true; _arm.visible = true; _legen(); _hand.reset_physics_interpolation(); _arm.reset_physics_interpolation(); p.n0l1.hand(false); p.n0l1.schuss(); Sfx.play("hand_raus", -4, 0.05); Game.buzz(18, 0.45); if p.st == Nilo.S.NORMAL and p.is_on_floor(): p.act("schuss", 0.03); p._anim_hold = 0.22
	Game.kalt["hand"] = 9.0
func _physics_process(dt: float) -> void:
	_marker(dt); if st == H.DA: return
	_t += dt; if ziel != null and not is_instance_valid(ziel): ziel = null; if st in [H.ZUG, H.HALT]: _zurueck(0.4)
	match st:
		H.RAUS:
			if ziel: _hin = punkt(ziel)
			_hand.global_position = _hand.global_position.move_toward(_hin, TEMPO * dt)
			if _hand.global_position.distance_to(_hin) < 0.05: _da()
			elif _t > 0.8: _zurueck(0.4)
		H.ZUG:
			if ziel: _hand.global_position = punkt(ziel)
			if p.st != Nilo.S.ZUG: _zurueck(0.25)
		H.HALT:
			if ziel: _hand.global_position = punkt(ziel)
			if _t > (ziel.haltezeit() if ziel.has_method("haltezeit") else 0.16): ziel.gegriffen(p); Game.cam.shake(0.10); Game.buzz(35, 0.7); _zurueck(0.35)
		H.ZUR:
			var m := p.n0l1.muendung() if p.n0l1 else brust(); _hand.global_position = _hand.global_position.move_toward(m, (22.0 + _t * 60.0) * dt); if ziel and ziel.has_method("mitgenommen"): ziel.mitgenommen(_hand.global_position)
			if _hand.global_position.distance_to(m) < 0.45 or _t > 1.4: _drin()
	if st != H.DA: _legen()
func _da() -> void:
	if ziel == null or not taugt(ziel):
		if ziel == null: Sfx.at("hand_klatsch", _hand.global_position, -9, 0.1, 1.2); Fx.burst("dust", _hand.global_position, 0.5)
		ziel = null; _zurueck(0.55); return
	if not ziel.has_method("griff"): Sfx.at("hand_klatsch", _hand.global_position, 0, 0.08); Fx.burst("spark", _hand.global_position, 0.9); Fx.hitstop(0.04); Game.cam.shake(0.12); ziel.hit("hand", p); ziel = null; _zurueck(0.45); return
	Sfx.at("hand_klatsch", _hand.global_position, -2, 0.06, 0.95); Fx.burst("spark", _hand.global_position, 0.7); _t = 0.0
	match str(ziel.art_griff()):
		"zug": st = H.ZUG; _fest = 0.0; p.st = Nilo.S.ZUG; p._t = 0.0; p._hovering = false; Sfx.hover(false); p.play("jump", 0.05); Sfx.play("hand_zug", -4, 0.04)
		"holen": ziel.gegriffen(p); _zurueck(0.3, true)
		_:
			st = H.HALT; if ziel.has_method("angefasst"): ziel.angefasst()
## Solange er gezogen wird, bestimmt die Feder sein Tempo (ruft Nilo in seinem Schritt auf)
func ziehe(dt: float, dir: Vector3) -> void:
	if ziel == null or st != H.ZUG: p.st = Nilo.S.NORMAL; return
	var d := punkt(ziel) - (p.global_position + Vector3.UP * 1.0); var v := minf(27.0, 11.0 + p._t * 80.0); if p.get_real_velocity().length() < 3.0 and p._t > 0.12: _fest += dt
	if d.length() < maxf(0.9, v * dt * 1.4) or (p._t > 0.08 and d.dot(_richt) < 0.0) or p._t > 1.1 or _fest > 0.12: _lass(dir); return
	_richt = d.normalized(); p.velocity = _richt * v; if absf(_richt.y) < 0.95: p.yaw = lerp_angle(p.yaw, atan2(_richt.x, _richt.z), 1.0 - exp(-dt * 18.0))
	if Engine.get_physics_frames() % 4 == 0: Fx.burst("dust", p.global_position + Vector3.UP * 0.5, 0.4)
## Losgelassen: mit Schwung drueber hinaus, danach darf er wieder schweben
func _lass(dir: Vector3) -> void:
	var r := Vector3(_richt.x, 0, _richt.z); r = r.normalized() if r.length() > 0.25 else p.facing() * 0.5; if dir != Vector3.ZERO: r = r.lerp(dir, 0.45); if r.length() > 1.0: r = r.normalized()
	p.st = Nilo.S.NORMAL; p.velocity = r * 9.4 + Vector3.UP * Nilo.v0(2.5); p._cuttable = false; p._long = false; p._lock_air = 0.10; p._hover = Nilo.HOVER; p._chain = 0; p._walls = 0; p.funke.bounce_ready = true; p.act("jump3", 0.05); p._anim_hold = 0.7; p._anim = "jump3"; Sfx.play("jump3", -5); Game.buzz(20, 0.5); ziel.gegriffen(p); _zurueck(0.12)
func _zurueck(kalt: float, mit := false) -> void:
	st = H.ZUR; _t = 0.0; if not mit: ziel = null
	Game.kalt["hand"] = kalt
	if p.st == Nilo.S.ZUG: p.st = Nilo.S.NORMAL
func _drin() -> void:
	st = H.DA; _hand.visible = false; _arm.visible = false; if ziel and ziel.has_method("angekommen"): ziel.angekommen(p)
	ziel = null; if p.n0l1: p.n0l1.hand(true); Sfx.play("klammer", -16, 0.05, 1.6)
## Weltwechsel, Zwischenszene, Aufsatz gewechselt: sofort einpacken
func einpacken() -> void:
	if st == H.DA: return
	if p.st == Nilo.S.ZUG: p.st = Nilo.S.NORMAL
	st = H.DA; ziel = null; _hand.visible = false; _arm.visible = false; Game.kalt["hand"] = 0.0; if p.n0l1: p.n0l1.hand(true)
func _legen() -> void:
	var a := p.n0l1.muendung() if p.n0l1 else brust(); var b := _hand.global_position; var d := b - a; var l := maxf(d.length(), 0.05); var z := d / l; var u := Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT; var x := u.cross(z).normalized(); var y := z.cross(x)
	_arm.global_transform = Transform3D(Basis(x, y, z * l), a); _hand.global_basis = Basis(x, y, z).scaled(Vector3.ONE * 1.35)
func _marker(dt: float) -> void:
	var zeigen := an() and Game.state == Game.State.PLAY and st in [H.DA, H.ZUR] and not p._dead; if zeigen and Engine.get_physics_frames() % 3 == 0: vor = suche()
	if not zeigen: vor = null
	if vor != null and not is_instance_valid(vor): vor = null
	_mk = move_toward(_mk, 1.0 if vor else 0.0, dt * 8.0); _marke.visible = _mk > 0.01; if vor: _marke.global_position = punkt(vor)
	if _marke.visible: (_marke.material_override as ShaderMaterial).set_shader_parameter("an", _mk)
