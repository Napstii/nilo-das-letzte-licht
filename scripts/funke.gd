class_name Funke
extends Area3D
## Nilos Flamme. Fliegt auf Knopfdruck voraus, bleibt kurz stehen und dient als Trittstein, Waffe und Schalter.

enum F { HOME, OUT, HOLD, BACK, STAGE, WEISER }
const REACH := 2.3
var owner_p: Nilo
var st := F.HOME
var bounce_ready := true
var _t := 0.0
var _from := Vector3.ZERO
var _goal := Vector3.ZERO
var _mesh: MeshInstance3D
var _trail: CPUParticles3D
var _hit: Array = []

func _ready() -> void:
	collision_layer = 0; collision_mask = 4 | 8; monitoring = true
	var c := CollisionShape3D.new(); var s := SphereShape3D.new(); s.radius = 0.62; c.shape = s; add_child(c)
	_mesh = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.9, 0.9); _mesh.mesh = q
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.billboard_keep_scale = true
	m.albedo_texture = load("res://assets/textures/p_star.png"); m.albedo_color = Color(1.5, 1.12, 0.46) if Look.plus() else Color(2.2, 1.12, 0.34); _mesh.material_override = m; _mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_mesh)
	_trail = CPUParticles3D.new(); _trail.amount = 18; _trail.lifetime = 0.45; _trail.local_coords = false; _trail.gravity = Vector3.UP; _trail.spread = 180; _trail.initial_velocity_max = 0.5; _trail.scale_amount_min = 0.4
	var q2 := QuadMesh.new(); q2.size = Vector2(0.24, 0.24); q2.material = Fx._mat("p_glow", true); _trail.mesh = q2; _trail.color = Color(1.1, 0.80, 0.36, 0.7) if Look.plus() else Color(1.8, 0.95, 0.35, 0.8)
	var cv := Curve.new(); cv.add_point(Vector2(0, 1)); cv.add_point(Vector2(1, 0)); _trail.scale_amount_curve = cv; add_child(_trail)
	area_entered.connect(_touch); body_entered.connect(_touch); snap_home()

func home() -> Vector3: return owner_p.global_position + Vector3(0, 1.35, 0) + owner_p.facing().rotated(Vector3.UP, 2.3) * 0.62 + Vector3.UP * sin(Time.get_ticks_msec() * 0.004) * 0.08
var _pull := 6.0
var _rot := 0.0
var _ang := 0.0
## Zwischensequenz: schwebt zu einem Ort (weltbezogen), spin() laesst ihn dort kreisen
func stage(pos: Vector3, pull := 6.0, jump := false) -> void:
	st = F.STAGE; _goal = pos; _pull = pull; _rot = 0.0; _weg = Vector3.ZERO; _platz()
	if jump: global_position = pos + _weg; reset_physics_interpolation(); _trail.restart()
## In Zwischensequenzen schwebt er nie zwischen Kamera und Gesicht: Ist sein Platz dort, rueckt er zur Seite, bis alle frei zu sehen sind.
var _weg := Vector3.ZERO
func schnitt() -> void:
	if st == F.STAGE: _weg = Vector3.ZERO; _platz(); if _weg != Vector3.ZERO: global_position = _goal + _weg; reset_physics_interpolation(); _trail.restart()
func _platz() -> void:
	var cam: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null; if not cam is Cine or _rot > 0.0 or (_goal - owner_p.global_position - Vector3.UP * 0.7).length() < 0.62: _weg = Vector3.ZERO; return      # in Nilos Haenden darf er bleiben
	var k := _koepfe(); if _frei(cam, _goal + _weg, k): return
	var h := 1.0 if (cam.global_transform.affine_inverse() * _goal).x > 0.0 else -1.0
	for d: float in [0.4, 0.65, 0.9, 1.2, 1.6, 2.1]:
		for v: Vector2 in [Vector2(h, 0), Vector2(-h, 0), Vector2(h, 0.5), Vector2(-h, 0.5), Vector2(0, 0.9)]: var w := cam.global_basis.x * v.x * d + Vector3.UP * v.y * d; if _frei(cam, _goal + w, k): _weg = w; return
func _koepfe() -> Array[Vector3]:
	var k: Array[Vector3] = []; if owner_p.visual.visible: k.append(owner_p.global_position + Vector3.UP * 0.95)
	var s: Regie = Game.level.story if Game.level else null; if s and s.mira and s.mira.is_visible_in_tree(): k.append(s.mira.global_position + Vector3.UP * 1.45 * s.mira.global_basis.y.length())
	for v: Volk in get_tree().get_nodes_in_group("volk"): if v.is_visible_in_tree(): k.append(v.global_position + Vector3.UP * 1.3 * v.global_basis.y.length())
	return k
func _frei(cam: Camera3D, wo: Vector3, k: Array[Vector3]) -> bool:
	var i := cam.global_transform.affine_inverse(); var a := i * wo; if a.z > -0.1: return true
	for x in k:
		var b := i * x; if b.z > -0.4 or b.z < -16.0 or a.z < b.z + 0.1: continue
		if Vector2(a.x / a.z - b.x / b.z, a.y / a.z - b.y / b.z).length() < 0.24 / -a.z + 0.30 / -b.z: return false
	return true
func spin(turns: float) -> void: _rot = turns * TAU
func release() -> void: if st == F.STAGE: st = F.HOME
func snap_home() -> void:
	st = F.HOME
	if is_inside_tree(): global_position = home(); reset_physics_interpolation()

func throw(dir: Vector3, speed: float, air: bool) -> bool:
	if st != F.HOME: return false
	st = F.OUT; _t = 0; _hit.clear(); _from = owner_p.global_position + Vector3.UP * 0.8
	_goal = _from + dir * (REACH + speed * 0.25) + Vector3.UP * (-0.55 if air else -0.15)
	var best := 5.2                                                # sanfte Zielhilfe: naechstes Ziel im 35-Grad-Kegel
	for n in get_tree().get_nodes_in_group("hittable"):
		var to: Vector3 = n.global_position + Vector3.UP * 0.5 - _from; var fl := Vector3(to.x, 0, to.z)
		if fl.length() < best and absf(to.y) < 2.2 and fl.normalized().dot(dir) > 0.82: best = fl.length(); _goal = _from + to
	var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(_from, _goal, 1))
	if h: _goal = h.position - (_goal - _from).normalized() * 0.35
	Sfx.play("throw", -2); return true

## Wegweiser: fliegt ein Stueck auf das Ziel zu, wartet kurz und kommt zurueck
func weise(ort: Vector3) -> void:
	if st != F.HOME: return
	st = F.WEISER; _t = 0.0; _hit.clear(); _from = global_position; var o := owner_p.global_position + Vector3.UP * 1.5; var d := ort + Vector3.UP * 1.0 - o; var weit := d.length(); d = d.normalized(); d.y = clampf(d.y, -0.25, 0.55); _goal = o + d.normalized() * minf(weit, 8.0)
	var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o, _goal, 1)); if h: _goal = h.position - d * 0.5 + Vector3.UP * 0.9
	Sfx.play("funke", -4, 0.0, 1.25)
func _physics_process(dt: float) -> void:
	if owner_p == null: return
	_t += dt
	match st:
		F.STAGE:
			_ang += dt * _rot; if _t > 0.2: _t = 0.0; _platz()
			global_position = global_position.lerp(_goal + _weg + Vector3(cos(_ang), 0.35 * sin(_ang * 0.7), sin(_ang)) * (0.13 if _rot > 0.0 else 0.03), 1.0 - exp(-dt * _pull)); _mesh.scale = _mesh.scale.lerp(Vector3.ONE * 0.62, dt * 8.0); return
		F.HOME: global_position = global_position.lerp(home(), 1.0 - exp(-dt * 11.0))
		F.OUT:
			var k := minf(_t / 0.20, 1.0); global_position = _from.lerp(_goal, 1.0 - pow(1.0 - k, 2.4))
			if k >= 1.0: st = F.HOLD; _t = 0
		F.WEISER:                                                    # Zickzack voraus, dann huepft er auf der Stelle
			var k := minf(_t / 0.75, 1.0); var s := (_goal - _from).cross(Vector3.UP).normalized(); global_position = _from.lerp(_goal, smoothstep(0.0, 1.0, k)) + s * sin(k * TAU) * 0.55 * (1.0 - k * 0.5) + Vector3.UP * (absf(sin(maxf(0.0, _t - 0.75) * 7.0)) * 0.35)
			if fmod(_t, 0.12) < dt: Fx.burst("glow", global_position, 0.45)
			if _t > 2.3: st = F.BACK; _t = 0
		F.HOLD:
			if _t > (1.35 if Input.is_action_pressed("throw") else 0.55): st = F.BACK; _t = 0
		F.BACK:
			var g := owner_p.global_position + Vector3.UP; global_position = global_position.move_toward(g, (14.0 + _t * 50.0) * dt)
			if global_position.distance_to(g) < 0.7: st = F.HOME; Sfx.play("funke", -12)
	var out := st != F.HOME
	_mesh.scale = _mesh.scale.lerp(Vector3.ONE * ((1.75 + 0.15 * sin(_t * 30)) if out else 0.62), dt * 16.0)
	if st in [F.HOLD, F.OUT] and (_t > 0.05 or st == F.HOLD) and bounce_ready and not owner_p.is_on_floor() and owner_p.velocity.y < 6.0:
		var d := owner_p.global_position + Vector3.UP * 0.35 - global_position
		if Vector2(d.x, d.z).length() < 1.15 and absf(d.y) < 1.15:
			bounce_ready = false; owner_p.bounce(3.3); Fx.burst("glow", global_position); Fx.ring(global_position, 1.2, 0.3); st = F.BACK; _t = 0

func _touch(n: Node3D) -> void:
	if st in [F.HOME, F.STAGE, F.WEISER] or n in _hit: return
	if n.has_method("hit"): _hit.append(n); n.hit("funke", owner_p); Fx.burst("spark", global_position)
