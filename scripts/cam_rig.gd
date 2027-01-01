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

## Feste Kamera (Spielhalle): liefert [Ort, Blickpunkt, Oeffnung]
var fest := Callable()
var ziel_k := 0.0        ## 1 = Zielen: nah ueber der rechten Schulter
var _zs := 0.0           ## Rest des Schwenks beim Anlegen
var _zv := Vector2.ZERO
var _zm: Node3D
var _zw := Vector2.ZERO

func drag(d: Vector2) -> void:
	var s := Game.sens * (1.0 - 0.42 * ziel_k) * (0.62 if ziel_k > 0.5 and Game.device != "key" and target and target.visier_ziel else 1.0)      # mit Stick und Daumen bremst das Ziel ein wenig
	yaw -= d.x * 0.0052 * s; pitch = clampf(pitch - d.y * 0.0038 * s * (-1.0 if Game.invert_y else 1.0), -1.15, 1.0); _manual = 1.6; if d.length() > 1.5: _zs = 0.0
## Richtung von der Kamera zu einem Punkt als (yaw, pitch)
func _winkel(q: Vector3) -> Vector2: var d := (q - global_position).normalized(); return Vector2(atan2(-d.x, -d.z), asin(clampf(d.y, -1.0, 1.0)))
## Anlegen: Die Kamera schwenkt auf das naechste Ziel in Blickrichtung, sonst nur in die Waagerechte
func anlegen() -> void:
	var best := 9.0; var weite := 0.22 if Game.device == "key" else 0.60; _zv = Vector2(0.0, -0.07 - pitch); _zs = 1.0
	for q: Node3D in Kugel.alle(get_tree()):
		var z := Kugel.punkt(q); var w := _winkel(z); var a := absf(wrapf(w.x - yaw, -PI, PI)); var l := z.distance_to(target.global_position); if a > weite or l > Kugel.WEIT + 4.0 or absf(w.y) > 0.8 or not Kugel.frei(target, target.global_position + Vector3.UP * 1.2, q): continue
		if a + l * 0.02 < best: best = a + l * 0.02; _zv = Vector2(wrapf(w.x - yaw, -PI, PI), w.y - pitch)
func _zielen(dt: float) -> void:
	var an := target.zielt; ziel_k = move_toward(ziel_k, 1.0 if an else 0.0, dt * (5.5 if an else 4.5))
	if not an:
		_zs = 0.0; _zm = null; if ziel_k > 0.0: pitch = lerpf(pitch, -0.33, 1.0 - exp(-dt * 7.0))
		return
	if _zs > 0.0: var n := maxf(0.0, _zs - dt * 4.5); var h := smoothstep(0.0, 1.0, _zs) - smoothstep(0.0, 1.0, n); yaw += _zv.x * h; pitch = clampf(pitch + _zv.y * h, -1.15, 1.0); _zs = n
	# Mit Stick und Daumen geht die Kamera ein Stueck mit, wenn das Ziel wandert
	var z := target.visier_ziel; if z == null or Game.device == "key": _zm = null; return
	var w := _winkel(Kugel.punkt(z)); if z == _zm and _zs <= 0.0: yaw += clampf(wrapf(w.x - _zw.x, -PI, PI), -0.05, 0.05) * 0.65; pitch = clampf(pitch + clampf(w.y - _zw.y, -0.05, 0.05) * 0.65, -1.15, 1.0)
	_zm = z; _zw = w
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
	if fest.is_valid():
		var f: Array = fest.call(); _trauma = maxf(0.0, _trauma - dt * 1.7); var s := _trauma * _trauma * 0.4; var t := Time.get_ticks_msec() * 0.001; fov = f[2]; look_at_from_position(f[0] + Vector3(sin(t * 57.0), sin(t * 49.0 + 2.0), 0) * s, f[1]); if f.size() > 3: rotate_object_local(Vector3.BACK, f[3])
		var v := (f[1] as Vector3) - (f[0] as Vector3); yaw = atan2(-v.x, -v.z); _focus = target.global_position; return
	var c := Input.get_vector("cam_left", "cam_right", "cam_up", "cam_down")
	if c.length() > 0.1 and Game.state == Game.State.PLAY: drag(c * pow(minf(c.length(), 1.0), 0.7) * dt * 700.0)      # fein in der Mitte, schnell am Rand
	_manual = maxf(0.0, _manual - dt); _zielen(dt); var zk := smoothstep(0.0, 1.0, ziel_k)
	var p := target.get_global_transform_interpolated().origin; var v := target.velocity; var hv := Vector3(v.x, 0, v.z)
	# Hoehe: folgt dem Boden, nicht jedem Huepfer
	var swim := target.st == Nilo.S.SWIM
	if swim: _ground = lerpf(_ground, p.y - 0.25, 1.0 - exp(-dt * 11.0))      # im Wasser geht der Blick jede Hoehe mit
	elif target.is_on_floor() or target.st in [Nilo.S.WALL, Nilo.S.LIFT] or target._anim == "haeng": _ground = lerpf(_ground, p.y, 1.0 - exp(-dt * 7.0))
	elif ziel_k > 0.3: _ground = lerpf(_ground, p.y, 1.0 - exp(-dt * 16.0))
	elif p.y > _ground + 2.6: _ground = lerpf(_ground, p.y - 2.6, 1.0 - exp(-dt * 7.0))
	elif p.y < _ground - 0.2: _ground = lerpf(_ground, p.y, 1.0 - exp(-dt * 11.0))
	if not target.is_on_floor() and target._ray.is_colliding(): var tritt: float = target._ray.get_collision_point().y; if tritt > _ground and p.y > tritt - 0.1: _ground = lerpf(_ground, tritt, 1.0 - exp(-dt * 8.0))      # ueber einer hoeheren Stufe: schon beim Sprung mit hinauf, sonst steckt der Blickpunkt in ihr
	_look = _look.lerp(hv * 0.13, 1.0 - exp(-dt * 2.2))
	var goal := Vector3(p.x, _ground + 1.15 + 0.16 * zk, p.z) + _look * (1.0 - zk) + Basis(Vector3.UP, yaw).x * 0.66 * zk
	if boss_focus and is_instance_valid(boss_focus):
		_boss = move_toward(_boss, 1.0, dt * 0.8); var mitte: Vector3 = boss_focus.get_meta("mitte", boss_focus.global_position); var to := mitte - p; goal += to.limit_length(9.0) * 0.30 * _boss * (1.0 - zk)
		var ruhe: bool = boss_focus.get_meta("ruhe", false)      # hier soll der Spieler selbst suchen, die Kamera dreht nicht mit
		if ziel_k <= 0.0 and _manual <= 0.0 and not ruhe and to.length() > 2.0: yaw = lerp_angle(yaw, atan2(-to.x, -to.z), 1.0 - exp(-dt * 1.8))
		var kh: float = boss_focus.get_meta("kopf", 0.0)                              # grosser Gegner: so weit hochschauen, dass der Kopf unter der Lebensanzeige bleibt
		if kh > 0.0 and ziel_k <= 0.0 and _manual <= 0.0 and not ruhe: var kv := mitte + Vector3.UP * kh - global_position; pitch = lerpf(pitch, clampf(atan2(kv.y, Vector2(kv.x, kv.z).length()) - deg_to_rad(fov) * 0.27, -0.33, -0.10), 1.0 - exp(-dt * 1.6))
		# Im Wasser kommt auch etwas von oben und unten: Der Blick neigt sich mit
		if boss_focus.get_meta("neig", false) and ziel_k <= 0.0 and _manual <= 0.0: pitch = lerpf(pitch, clampf(atan2(to.y, Vector2(to.x, to.z).length()) * 0.75 - 0.20, -0.75, 0.32), 1.0 - exp(-dt * 1.5))
	else: _boss = move_toward(_boss, 0.0, dt)
	var zug := lerpf(14.0, 26.0, zk); _focus = Vector3(lerpf(_focus.x, goal.x, 1.0 - exp(-dt * zug)), lerpf(_focus.y, goal.y, 1.0 - exp(-dt * lerpf(9.0, 18.0, zk))), lerpf(_focus.z, goal.z, 1.0 - exp(-dt * zug)))
	# dreht beim Laufen langsam hinter Nilo
	if ziel_k <= 0.0 and _manual <= 0.0 and hv.length() > 2.5 and boss_focus == null:
		var diff := wrapf(atan2(-hv.x, -hv.z) - yaw, -PI, PI); yaw += diff * dt * 0.85 * sin(minf(absf(diff), PI * 0.5)) * clampf(hv.length() / 7.6, 0, 1) * (1.0 if absf(diff) < 2.5 else 0.0)
		if not swim: pitch = lerpf(pitch, -0.33, dt * 0.5)
	# Ring hoch ueber ihm, den die Klatschhand fassen koennte: von selbst so weit hinaufschauen, dass man ihn sieht
	if ziel_k <= 0.0 and _manual <= 0.0 and target.hand and is_instance_valid(target.hand.vor) and target.hand.vor is Griffring:
		var hz := minf(_winkel(Klatschhand.punkt(target.hand.vor)).y - deg_to_rad(fov) * 0.30, 0.75); if hz > pitch: pitch = lerpf(pitch, hz, 1.0 - exp(-dt * 3.0))
	fov = lerpf(fov, 52.0 + clampf(hv.length() - 7.6, 0, 6) * 1.6 + _boss * 5.0 * (1.0 - zk) - 9.0 * zk, dt * 6.0 if ziel_k <= 0.0 else dt * 11.0)
	_place(dt)

var _duenn: Array[RID] = []
var _heb := 0.0
var _kugel := SphereShape3D.new()
## Wie weit (0..1) kommt eine Kugel von a nach b, ohne etwas zu beruehren?
func _weit(a: Vector3, b: Vector3, r := 0.26) -> float:
	var q := PhysicsShapeQueryParameters3D.new(); _kugel.radius = r; q.shape = _kugel; q.transform.origin = a; q.motion = b - a; q.collision_mask = 1; q.exclude = _duenn; return get_world_3d().direct_space_state.cast_motion(q)[0]
func _place(dt: float) -> void:
	var b := Basis.from_euler(Vector3(lerpf(pitch, -0.16, near_k), yaw + _turn * near_k, 0)); var zk := smoothstep(0.0, 1.0, ziel_k) * (1.0 - near_k); var want := lerpf(dist * (1.0 + 0.45 * _boss * (1.0 - near_k)) * lerpf(1.0, 0.72, smoothstep(-0.2, 0.25, pitch)) * lerpf(1.0, 0.42, near_k), 2.5, zk)
	if _duenn.size() != get_tree().get_node_count_in_group("duenn") or Engine.get_process_frames() % 12 == 0: _duenn.clear(); for q: CollisionObject3D in get_tree().get_nodes_in_group("duenn"): _duenn.append(q.get_rid())
	var brust := target.get_global_transform_interpolated().origin + Vector3.UP * 0.95; _focus = brust.lerp(_focus, _weit(brust, _focus))       # der Blickpunkt eilt voraus, aber nie in eine Wand oder Stufe hinein
	want = maxf(0.3, (want + 0.12) * _weit(_focus, _focus + b.z * (want + 0.12)) - 0.12)                            # an duennen Stangen ruckt die Kamera nicht heran
	_d = want if (want < _d and near_k <= 0.0) or dt == 0.0 else lerpf(_d, want, 1.0 - exp(-dt * lerpf(3.5, 14.0, zk)))
	# Wand dicht im Ruecken: nicht hindurch, sondern ueber Nilos Kopf steigen und nach vorn unten schauen (ausser man schaut gerade hinauf)
	var heb := clampf(2.4 - _d, 0.0, 2.1) * 0.85 * (1.0 - near_k) * (1.0 - zk) * (1.0 - smoothstep(-0.05, 0.30, pitch)); if heb > 0.05: heb *= _weit(_focus + b.z * _d, _focus + b.z * _d + Vector3.UP * heb)
	_heb = heb if dt == 0.0 else lerpf(_heb, heb, 1.0 - exp(-dt * 7.0)); b = Basis.from_euler(Vector3(maxf(b.get_euler().x - _heb * 0.43, -1.3), b.get_euler().y, 0)); var zur := Basis.from_euler(Vector3(b.get_euler().x + _heb * 0.43, b.get_euler().y, 0)).z
	var o := _focus + zur * _d + Vector3.UP * _heb; o = _focus.lerp(o, _weit(_focus, o, 0.2)); o.y = maxf(o.y, 0.5) if _focus.y > -20.0 and (Game.level == null or Game.level.tief(_focus) > -1000.0) else o.y; o = Game.level.kamera_ort(o) if Game.level else o; _trauma = maxf(0.0, _trauma - dt * 1.7); var s := _trauma * _trauma; var t := Time.get_ticks_msec() * 0.001
	global_transform = Transform3D(b * Basis.from_euler(Vector3(sin(t * 53.0) * 0.030, sin(t * 47.0 + 1.0) * 0.030, sin(t * 61.0 + 2.0) * 0.045) * s), o + Vector3(sin(t * 57.0), sin(t * 49.0 + 2.0), 0) * s * 0.16)
