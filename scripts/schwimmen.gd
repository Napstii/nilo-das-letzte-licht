class_name Schwimmen
extends Node3D
## Schwimmen wie ein Delfin. Geht nur, wo die Welt Wasser hat (Welt.tauch), und rechnet dann Nilos Zustand S.SWIM: Der Stick schwimmt dorthin, wohin die Kamera
## schaut, {jump} hinauf, {pound} ist der Schwimmstoss (ohne Richtung: abtauchen), {throw} die Drehung. Luft braucht er keine, er ist aus Blech.
const V := 8.2                  ## gemuetlich
const STOSS := 15.5             ## im Schwimmstoss
const STOSS_T := 0.46
const PAUSE := 0.20             ## so lange nach einem Stoss geht kein neuer
const MITTE := 0.62             ## Koerpermitte ueber den Fuessen
const TREIB := 0.16             ## so tief liegt die Mitte, wenn er oben treibt: Kopf und Laterne schauen heraus
const RAUS := 9.3               ## schneller als das durch die Oberflaeche: Delfinsprung
const DREH_T := 0.46
const DREH_R := 1.9
const SPRUNG := 2.7             ## Absprung von der Oberflaeche
var p: Nilo
var nass := false               ## steckt gerade im Wasser
var _stoss := 0.0
var _pause := 0.0
var _richt := Vector3.FORWARD
var _dreh := 0.0
var _hat := {}                  ## was diese Drehung oder dieser Stoss schon getroffen hat
var _ab := 0.0                  ## {pound} ohne Richtung gehalten
var _neig := 0.0
var _roll := 0.0
var _yaw_alt := 0.0
var _schlag := 0.0
var _blub := 0.0
var _liegt := 0.0
var _takt := 0.0
var wand: Node3D                ## Schrubbs Magnet haelt ihn flach an der Scheibe: Der Stick geht dann hinauf, hinunter und zur Seite
var wand_ab := 1.45
var _spur: CPUParticles3D
var _blase: MeshInstance3D      ## Funke steckt unter Wasser in einer Luftblase

func _init(n: Nilo) -> void: p = n
func _ready() -> void:
	set_physics_process(false); _spur = CPUParticles3D.new(); _spur.emitting = false; _spur.amount = 40 if Look.plus() else 20; _spur.lifetime = 0.9; _spur.local_coords = false; _spur.gravity = Vector3.UP * 1.5; _spur.direction = Vector3.BACK; _spur.spread = 32.0; _spur.initial_velocity_min = 0.2; _spur.initial_velocity_max = 1.1; _spur.scale_amount_min = 0.35; _spur.scale_amount_max = 1.15; _spur.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; _spur.emission_sphere_radius = 0.24; _spur.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var q := QuadMesh.new(); q.size = Vector2.ONE * 0.17; q.material = Fx._mat("p_blase", false); _spur.mesh = q; _spur.color = Color(0.86, 0.97, 1.0, 0.85); _spur.position = Vector3(0, MITTE, 0); var c := Curve.new(); c.add_point(Vector2(0, 0.4)); c.add_point(Vector2(0.35, 1.0)); c.add_point(Vector2(1, 0.0)); _spur.scale_amount_curve = c; add_child(_spur)
func mitte() -> Vector3: return p.global_position + Vector3.UP * MITTE
func tiefe() -> float: return Game.level.tauch(mitte())
func schnell() -> bool: return _stoss > 0.0
func dreht() -> bool: return _dreh > 0.0

## Vor jedem Bild: Ist er hineingefallen, oder hat sich das Wasser um ihn herum geaendert?
func pruefe() -> void:
	var t := tiefe(); var n: Vector3 = Game.level.ober(mitte()); nass = t > -0.25 if p.st == Nilo.S.SWIM else t > 0.30
	if p.st == Nilo.S.SWIM:
		if t < -0.25: _raus(n)
		return
	if t > 0.30 and not p._dead and (p.velocity.dot(n) < 1.0 or t > 1.1) and p.st in [Nilo.S.NORMAL, Nilo.S.WALL, Nilo.S.DASH, Nilo.S.POUND, Nilo.S.POUND_UP, Nilo.S.POUND_LAND] or (t > 0.30 and p.st == Nilo.S.HURT and p._t > 0.45): _rein()
func _rein() -> void:
	var stampf := p.st == Nilo.S.POUND; var v := p.velocity; p.st = Nilo.S.SWIM; p.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING; p._hovering = false; Sfx.hover(false); p._duck(false); p._cap.radius = 0.40; p._cap.height = 0.82; p._capn.position.y = MITTE
	_stoss = 0.0; _pause = 0.0; _dreh = 0.0; _neig = 0.0; _roll = 0.0; _liegt = 0.0; _yaw_alt = p.yaw; p.velocity = v * (0.55 if v.length() < 14.0 else 0.45); var hart := v.length()
	if stampf: _los(Vector3.DOWN, false)
	elif p._trocken <= 0.0: _schwall(hart)
	p._anim_hold = 0.0; p._was_floor = false
func _schwall(hart: float) -> void:
	var o: Vector3 = Game.level.spiegel_ort(mitte()); if o.distance_to(mitte()) > 2.5: return
	Fx.burst("splash", o, clampf(hart / 11.0, 0.5, 1.5)); Fx.ring(o, 1.0 + hart * 0.09, 0.7, Color(0.9, 0.97, 1.0, 0.7)); Sfx.play("splash", clampf(-15.0 + hart * 0.9, -14.0, -2.0), 0.08, 1.15); Fx.burst("blubber", mitte(), 1.2)
## An die Luft: Ab hier gilt wieder die Schwerkraft
func _raus(n: Vector3) -> void:
	var v := p.velocity; _ende(); p.st = Nilo.S.NORMAL; p._hover = Nilo.HOVER; p._walls = 0; p._chain = 0; p._long = true; p._cuttable = false; p.funke.bounce_ready = true; p.velocity = v
	if v.dot(n) > 5.0: p._air_from = p.global_position.y; p.play("delfin", 0.06); p._anim_hold = 0.78; Sfx.play("delfin", -3, 0.05); Game.buzz(24, 0.5)
	_schwall(v.length())
func _ende() -> void:
	p.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED; p._cap.radius = 0.30; p._cap.height = 1.20; p._capn.position.y = 0.60; p._low = false; p.visual.transform = Transform3D(Basis(Vector3.UP, p.yaw), Vector3.ZERO); _spur.emitting = false; _stoss = 0.0; _dreh = 0.0
## Zwischensequenz, Versetzen, Umziehen in ein anderes Zimmer: alles wieder aufrecht
func einpacken() -> void:
	wand = null
	if p.motion_mode == CharacterBody3D.MOTION_MODE_FLOATING: _ende()

## Blickrichtung mit Hoehe, zum Schiessen aus der Huefte
func blick() -> Vector3: var w := clampf((Game.cam.pitch + 0.22) * 1.35, -1.3, 1.3) if Game.cam else 0.0; return p.facing() * cos(w) + Vector3.UP * (sin(w) if absf(w) > 0.1 else 0.001)
## Wohin er will, in der Welt: geradeaus folgt dem Blick auch nach oben und unten, rueckwaerts und seitwaerts bleibt er auf einer Hoehe
func _will(ctl: bool) -> Vector3:
	if not ctl: return Vector3.ZERO
	if wand: var w_ := Game.move_input().limit_length(1.0); var b_ := wand.global_basis; return (b_.x * w_.x - b_.y * w_.y + b_.y * (1.0 if Game.gedrueckt("jump") else 0.0)).limit_length(1.0)
	var i := Game.move_input(); if p.spiegel: i.x = -i.x
	var d := Vector3.ZERO
	if i.length() > 0.08 and Game.cam:
		i = i.limit_length(1.0); var vor := maxf(0.0, -i.y); var w := clampf((Game.cam.pitch + 0.22) * 1.35, -1.4, 1.4); if absf(w) < 0.10: w = 0.0      # der gewohnte Blick von schraeg oben heisst geradeaus
		d = Basis(Vector3.UP, Game.cam.yaw) * Vector3(i.x, 0, i.y); d = d * lerpf(1.0, cos(w), vor) + Vector3.UP * sin(w) * vor
	if Game.gedrueckt("jump"): d.y += 1.0
	if _ab > 0.16: d.y -= 1.0
	return d.limit_length(1.0)
func _los(d: Vector3, laut := true) -> void:
	_richt = d.normalized(); _stoss = STOSS_T; _pause = STOSS_T + PAUSE; _hat.clear(); p.velocity = _richt * STOSS; p._squash_v = 3.0; Fx.burst("blubber", mitte(), 1.3); Game.buzz(18, 0.4)
	if laut: Sfx.play("stoss", -4, 0.06)
func schritt(dt: float, ctl: bool) -> void:
	var t := tiefe(); var n: Vector3 = Game.level.ober(mitte()); var d := _will(ctl); var oben := t < 0.55 and _stoss <= 0.0
	_pause -= dt; _stoss -= dt; _ab = _ab + dt if ctl and Game.gedrueckt("pound") and Game.move_input().length() < 0.2 else 0.0
	if ctl and Game.frisch("pound") and _pause <= 0.0:
		var i := Game.move_input().length() > 0.2 or Game.gedrueckt("jump"); _los(d if i and d.length() > 0.1 else Vector3.DOWN)
	if ctl and Game.frisch("throw") and _dreh <= 0.0: _dreh = DREH_T; _hat.clear(); Sfx.play("drehung", -5, 0.06); Fx.burst("blubber", mitte(), 1.0); p._squash_v = 2.0; p.velocity += (d if d.length() > 0.2 else Vector3.ZERO) * 2.0
	if _stoss > 0.0:
		if d.length() > 0.2 and d.normalized().dot(_richt) > -0.9: _richt = _richt.slerp(d.normalized(), minf(1.0, dt * 4.6)).normalized()
		p.velocity = _richt * lerpf(V, STOSS, smoothstep(0.0, STOSS_T * 0.55, _stoss)); _treffer(1.15)
	else:
		var s := p.velocity.length(); var a := 30.0 if d.length() > 0.1 else 13.0
		if s > V + 0.4 and d.length() > 0.1: a = 13.0                        # Schwung laeuft aus, statt abzureissen
		p.velocity = p.velocity.move_toward(d * V * (0.45 if p.zielt else 1.0), a * dt)
	if _dreh > 0.0: _dreh -= dt; _treffer(DREH_R)
	if wand: var b := wand.global_basis.z; p.velocity += b * (clampf((wand_ab - wand.to_local(mitte()).z) * 6.0, -9.0, 9.0) - p.velocity.dot(b))
	# Oberflaeche: langsam kommt er mit dem Kopf heraus und treibt, schnell springt er hindurch
	var vn := p.velocity.dot(n)
	if t < 0.9 and t > -0.3 and vn < RAUS:
		var hoch := (t - TREIB) * 7.0; if vn > hoch: p.velocity += n * (hoch - vn) * minf(1.0, dt * 30.0)
		elif oben and d.length() > 0.1 and d.dot(n) > -0.5 and vn < hoch: p.velocity += n * (hoch - vn) * minf(1.0, dt * 8.0)
	if oben and ctl and Game.frisch("jump"):
		var h := p.velocity - n * p.velocity.dot(n); _ende(); p.st = Nilo.S.NORMAL; p.global_position += n * 0.05; p._jump(SPRUNG, "jump", "jump"); p._cuttable = false; p.velocity = h.limit_length(Nilo.RUN) + n * Nilo.v0(SPRUNG); p._lock_air = 0.08; _schwall(7.0); return
	_blasen(dt, t)
func _treffer(r: float) -> void:
	for q in get_tree().get_nodes_in_group("hittable"):
		var o: Vector3 = q.mitte() if q.has_method("mitte") else q.global_position; var w: float = q.get_meta("dash_r", 1.1) - 1.1
		if not _hat.has(q.get_instance_id()) and o.distance_to(mitte()) < r + w: _hat[q.get_instance_id()] = true; q.hit("dash", p)
func _blasen(dt: float, t: float) -> void:
	var s := p.velocity.length(); _spur.emitting = s > 9.5 and t > 0.3; _blub += dt
	if t > 0.6 and _blub > (2.3 if s < 2.0 else 1.5): _blub = randf() * 0.5; Fx.burst("blubber", mitte() + p.facing() * 0.3 + Vector3.UP * 0.3, 0.6); if randf() < 0.5: Sfx.play("blubb", -19, 0.2)
	_schlag += dt * s / 8.0; if _schlag > 0.52 and s > 3.0 and _stoss <= 0.0: _schlag = 0.0; Sfx.play("schwimmzug", -17, 0.12); if t < 0.7: Fx.ring(Game.level.spiegel_ort(mitte()), 0.9, 0.9, Color(0.9, 0.97, 1.0, 0.45))

## Haltung: im Schwimmen liegt er in der Richtung, in die es geht, im Stehen paddelt er aufrecht
func bild(dt: float) -> void:
	var v := p.velocity; var s := v.length(); var hv := Vector2(v.x, v.z).length(); _takt += dt
	if p.zielt: p.yaw = lerp_angle(p.yaw, Game.cam.yaw + PI, 1.0 - exp(-dt * 24.0))
	elif hv > 0.7: p.yaw = lerp_angle(p.yaw, atan2(v.x, v.z), 1.0 - exp(-dt * (16.0 if _stoss > 0.0 else 8.5)))
	var w := wrapf(p.yaw - _yaw_alt, -PI, PI) / maxf(dt, 0.001); _yaw_alt = p.yaw; var ziel := asin(clampf(v.y / maxf(s, 0.01), -1.0, 1.0)) * smoothstep(0.6, 3.0, s) * (0.0 if p.zielt else 1.0)
	_liegt = lerpf(_liegt, smoothstep(1.0, 4.0, s) * (0.0 if p.zielt else 1.0), 1.0 - exp(-dt * 8.0)); _neig = lerpf(_neig, ziel, 1.0 - exp(-dt * 9.0)); _roll = lerpf(_roll, clampf(-w * 0.16, -0.75, 0.75) * _liegt, 1.0 - exp(-dt * 7.0))
	var um := ease(1.0 - _dreh / DREH_T, 0.55) * TAU * 2.0 if _dreh > 0.0 else 0.0; var b := Basis(Vector3.UP, p.yaw + um * (1.0 - roundf(_liegt))) * Basis(Vector3.RIGHT, -_neig) * Basis(Vector3.BACK, _roll + um * roundf(_liegt)); var c := Vector3(0, MITTE, 0)
	p.visual.transform = Transform3D(b, c - b * c + Vector3.UP * sin(_takt * 2.1) * 0.045 * (1.0 - _liegt)); _spur.direction = -v.normalized() if s > 1.0 else Vector3.UP
	if p._anim_hold > 0.0: return
	if _dreh > 0.0: p.play("schwimm_dreh", 0.05)
	elif _stoss > 0.0: p.play("schwimm_stoss", 0.07)
	elif s > 1.6 and not p.zielt: p.play("schwimm", 0.22, clampf(s / V, 0.6, 1.25))
	else: p.play("schwimm_ruhe", 0.3)
