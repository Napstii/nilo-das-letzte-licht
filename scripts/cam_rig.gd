class_name CamRig
extends Camera3D
## Verfolgerkamera: ruhige Hoehe bei Spruengen, sanftes Mitdrehen, Kollisionsschutz, Erschuetterung.

var yaw := 0.0
var pitch := -0.33
var dist := 6.3
var target: Nilo
var _focus := Vector3.ZERO
var _look := Vector3.ZERO
var _d := 6.3
var _trauma := 0.0
var _manual := 0.0
var _ground := 0.0
var _boss := 0.0
var boss_focus: Node3D
var live := false        ## rechnet weiter, waehrend die Filmkamera uebergibt
var near_k := 0.0        ## 1 = ganz nah dran (Feder laeuft ab)

func _ready() -> void:
	Game.cam = self; fov = 52; near = 0.1; far = 900; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; process_priority = 10

func drag(d: Vector2) -> void:
	yaw -= d.x * 0.0052 * Game.sens; pitch = clampf(pitch - d.y * 0.0038 * Game.sens * (-1.0 if Game.invert_y else 1.0), -1.15, 0.25); _manual = 1.6
func shake(v: float) -> void: _trauma = minf(1.0, _trauma + v)
var _turn := 0.0
## front: schwenkt dabei vor sein Gesicht
func closeup(k: float, sec: float, front := false) -> void:
	if k > 0.0: _turn = wrapf(target.yaw + 0.45 - yaw, -PI, PI) if front else 0.0
	if _nt: _nt.kill()
	if sec <= 0.0: near_k = k; return
	_nt = create_tween().set_ignore_time_scale(true); _nt.tween_property(self, "near_k", k, sec).set_trans(Tween.TRANS_SINE)
var _nt: Tween
func snap(y: float) -> void:
	yaw = y; pitch = -0.33; _focus = target.global_position + Vector3.UP * 1.15; _ground = target.global_position.y; _look = Vector3.ZERO; _d = dist; _place(0.0)

func _process(dt: float) -> void:
	RenderingServer.global_shader_parameter_set("freisicht", Vector4(global_position.x, global_position.y, global_position.z, 1.0 if current else 0.0))
	if target == null or not (current or live): return
	var c := Input.get_vector("cam_left", "cam_right", "cam_up", "cam_down")
	if c.length() > 0.1 and Game.state == Game.State.PLAY: drag(c * pow(minf(c.length(), 1.0), 0.7) * dt * 700.0)      # fein in der Mitte, schnell am Rand
	_manual = maxf(0.0, _manual - dt)
	var p := target.get_global_transform_interpolated().origin; var v := target.velocity; var hv := Vector3(v.x, 0, v.z)
	# Hoehe: folgt dem Boden, nicht jedem Huepfer
	if target.is_on_floor() or target.st in [Nilo.S.WALL, Nilo.S.LIFT]: _ground = lerpf(_ground, p.y, 1.0 - exp(-dt * 7.0))
	elif p.y > _ground + 2.6: _ground = lerpf(_ground, p.y - 2.6, 1.0 - exp(-dt * 7.0))
	elif p.y < _ground - 0.2: _ground = lerpf(_ground, p.y, 1.0 - exp(-dt * 11.0))
	if not target.is_on_floor() and target._ray.is_colliding(): var tritt: float = target._ray.get_collision_point().y; if tritt > _ground and p.y > tritt - 0.1: _ground = lerpf(_ground, tritt, 1.0 - exp(-dt * 8.0))      # ueber einer hoeheren Stufe: schon beim Sprung mit hinauf, sonst steckt der Blickpunkt in ihr
	_look = _look.lerp(hv * 0.13, 1.0 - exp(-dt * 2.2))
	var goal := Vector3(p.x, _ground + 1.15, p.z) + _look
	if boss_focus and is_instance_valid(boss_focus):
		_boss = move_toward(_boss, 1.0, dt * 0.8); var to := boss_focus.global_position - p; goal += to.limit_length(9.0) * 0.30 * _boss
		if _manual <= 0.0 and to.length() > 2.0: yaw = lerp_angle(yaw, atan2(-to.x, -to.z), 1.0 - exp(-dt * 1.8))
	else: _boss = move_toward(_boss, 0.0, dt)
	_focus = Vector3(lerpf(_focus.x, goal.x, 1.0 - exp(-dt * 14.0)), lerpf(_focus.y, goal.y, 1.0 - exp(-dt * 9.0)), lerpf(_focus.z, goal.z, 1.0 - exp(-dt * 14.0)))
	# dreht beim Laufen langsam hinter Nilo
	if _manual <= 0.0 and hv.length() > 2.5 and boss_focus == null:
		var diff := wrapf(atan2(-hv.x, -hv.z) - yaw, -PI, PI); yaw += diff * dt * 0.85 * sin(minf(absf(diff), PI * 0.5)) * clampf(hv.length() / 7.6, 0, 1) * (1.0 if absf(diff) < 2.5 else 0.0)
		pitch = lerpf(pitch, -0.33, dt * 0.5)
	fov = lerpf(fov, 52.0 + clampf(hv.length() - 7.6, 0, 6) * 1.6 + _boss * 5.0, dt * 6.0)
	_place(dt)

var _duenn: Array[RID] = []
var _heb := 0.0
var _kugel := SphereShape3D.new()
## Wie weit (0..1) kommt eine Kugel von a nach b, ohne etwas zu beruehren?
func _weit(a: Vector3, b: Vector3, r := 0.26) -> float:
	var q := PhysicsShapeQueryParameters3D.new(); _kugel.radius = r; q.shape = _kugel; q.transform.origin = a; q.motion = b - a; q.collision_mask = 1; q.exclude = _duenn; return get_world_3d().direct_space_state.cast_motion(q)[0]
func _place(dt: float) -> void:
	var b := Basis.from_euler(Vector3(lerpf(pitch, -0.16, near_k), yaw + _turn * near_k, 0)); var want := dist * (1.0 + 0.45 * _boss * (1.0 - near_k)) * lerpf(1.0, 0.72, smoothstep(-0.2, 0.25, pitch)) * lerpf(1.0, 0.42, near_k)
	if _duenn.is_empty(): for q: CollisionObject3D in get_tree().get_nodes_in_group("duenn"): _duenn.append(q.get_rid())
	var brust := target.get_global_transform_interpolated().origin + Vector3.UP * 0.95; _focus = brust.lerp(_focus, _weit(brust, _focus))       # der Blickpunkt eilt voraus, aber nie in eine Wand oder Stufe hinein
	want = maxf(0.3, (want + 0.12) * _weit(_focus, _focus + b.z * (want + 0.12)) - 0.12)                            # an duennen Stangen ruckt die Kamera nicht heran
	_d = want if (want < _d and near_k <= 0.0) or dt == 0.0 else lerpf(_d, want, 1.0 - exp(-dt * 3.5))
	# Wand dicht im Ruecken: nicht hindurch, sondern ueber Nilos Kopf steigen und nach vorn unten schauen
	var heb := clampf(2.4 - _d, 0.0, 2.1) * 0.85 * (1.0 - near_k); if heb > 0.05: heb *= _weit(_focus + b.z * _d, _focus + b.z * _d + Vector3.UP * heb)
	_heb = heb if dt == 0.0 else lerpf(_heb, heb, 1.0 - exp(-dt * 7.0)); b = Basis.from_euler(Vector3(maxf(b.get_euler().x - _heb * 0.43, -1.3), b.get_euler().y, 0)); var zur := Basis.from_euler(Vector3(b.get_euler().x + _heb * 0.43, b.get_euler().y, 0)).z
	var o := _focus + zur * _d + Vector3.UP * _heb; o = _focus.lerp(o, _weit(_focus, o, 0.2)); o.y = maxf(o.y, 0.5); _trauma = maxf(0.0, _trauma - dt * 1.7); var s := _trauma * _trauma; var t := Time.get_ticks_msec() * 0.001
	global_transform = Transform3D(b * Basis.from_euler(Vector3(sin(t * 53.0) * 0.030, sin(t * 47.0 + 1.0) * 0.030, sin(t * 61.0 + 2.0) * 0.045) * s), o + Vector3(sin(t * 57.0), sin(t * 49.0 + 2.0), 0) * s * 0.16)
