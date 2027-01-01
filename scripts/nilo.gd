class_name Nilo
extends CharacterBody3D
## Spielfigur. Alle Sprungwerte sind aus Zielhoehen abgeleitet, damit das Leveldesign planbar bleibt.

const RUN := 7.6
const ACC := 62.0
const DEC := 48.0
const AIR_ACC := 30.0
const G_UP := 26.0
const G_DOWN := 40.0
const G_CUT := 74.0
const FALL_MAX := 24.0
const H1 := 2.4
const H2 := 3.2
const H3 := 4.6
const COYOTE := 0.10
const BUFFER := 0.13
const CHAIN := 0.24
const HOVER := 0.78
const DASH_V := 13.0
const DASH_T := 0.42
const HP_MAX := 3          ## ohne Extra-Leben, sonst Game.hp_max()

enum S { NORMAL, WALL, POUND_UP, POUND, POUND_LAND, DASH, HURT, LOCK, LIFT, ZUG, SWIM }

var st := S.NORMAL
var hp := Game.hp_max()
var yaw := PI
var visual: Node3D
var model: Node3D
var anim: AnimationPlayer
var funke: Funke
var checkpoint := Vector3.ZERO
var checkpoint_yaw := PI
var inv := 0.0
var _coy := 0.0
var _buf := 0.0
var _chain := 0
var _chain_t := 0.0
var _hover := 0.0
var _hovering := false
var _t := 0.0
var _lock_air := 0.0
var spiegel := false      ## Kamera steht auf dem Kopf: links und rechts tauschen
var _wall_n := Vector3.ZERO
var _squash := 0.0
var _squash_v := 0.0
var _lean := Vector2.ZERO
var _step := 0.0
var _sp_old := 0.0
var _was_floor := true
var _fall_v := 0.0
var _anim := ""
var _anim_hold := 0.0
var _long := false
var _air_from := 0.0
var _globe: ShaderMaterial
var _light: OmniLight3D
var _shadow: MeshInstance3D
var _ray: RayCast3D
var _dead := false
var _idle_t := 0.0
var _glow := 1.0
var glow_k := 1.0          ## Regie: 0 = Laterne aus
var _still := false        ## Regie: steht exakt, ohne Schwerkraft
var _held: BoneAttachment3D
var _bob := 0.0
var _cap: CapsuleShape3D
var _capn: CollisionShape3D
var _low := false          ## geduckt: beim Rutschen passt er unter niedrige Kanten
var _rille := Vector3.INF
var sog := Vector3.ZERO    ## Windzug von aussen, gilt jeweils ein Bild lang
var _sicher := Vector3.INF ## letzte feste Stelle: dorthin geht es nach einem Bad zurueck
var _sicher_yaw := 0.0

static func v0(h: float) -> float: return sqrt(2.0 * G_UP * h)

func _ready() -> void:
	Game.player = self; rotation = Vector3.ZERO      # gedreht wird nur das Modell (yaw)
	collision_layer = 2; collision_mask = 1 | 4
	floor_snap_length = 0.35; floor_max_angle = deg_to_rad(52); platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_ADD_VELOCITY
	var c := CollisionShape3D.new(); var cap := CapsuleShape3D.new(); cap.radius = 0.30; cap.height = 1.20; c.shape = cap; c.position.y = 0.60; add_child(c); _cap = cap; _capn = c
	visual = Node3D.new(); add_child(visual)
	model = (load("res://assets/models/nilo.glb") as PackedScene).instantiate(); visual.add_child(model)
	anim = model.find_child("AnimationPlayer", true, false)
	model.add_child(Warten.new(self)); _setup_material(model); _dreh = Zieldreh.new(); (model.find_child("Skeleton3D", true, false) as Skeleton3D).add_child(_dreh)
	_light = OmniLight3D.new(); _light.position = Vector3(0, 0.95, 0.25); _light.light_color = Color(1.0, 0.66, 0.32); _light.omni_range = 4.2; _light.light_energy = 0.9; visual.add_child(_light)
	var scarf := Scarf.new(); scarf.body = self; add_child(scarf)
	hand = Klatschhand.new(self); add_child(hand); zeit = Zeitknopf.new(self); add_child(zeit); schirm = Nachtschirm.new(self); add_child(schirm); schwimm = Schwimmen.new(self); add_child(schwimm); hupe = Blubberhupe.new(self); add_child(hupe); funke = Funke.new(); funke.owner_p = self; get_parent().add_child.call_deferred(funke)
	_ray = RayCast3D.new(); _ray.position.y = 0.4; _ray.target_position = Vector3(0, -30, 0); _ray.collision_mask = 1; add_child(_ray)
	_shadow = MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(1.1, 1.1); _shadow.mesh = q; _shadow.top_level = true
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_texture = load("res://assets/textures/p_glow.png"); m.albedo_color = Color(0.02, 0.02, 0.05, 0.75); _shadow.material_override = m
	_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_shadow)
	checkpoint = global_position; anziehen(Game.hut, Game.farbe); if Game.n0l1: mit_n0l1()
	play("idle")

## N0L1 sitzt hinten drauf und haelt den Aufsatz
var n0l1: N0l1
var hand: Klatschhand
var zeit: Zeitknopf
var schirm: Nachtschirm
var hupe: Blubberhupe
var schwimm: Schwimmen
var _trocken := 0.0        ## gerade versetzt: da spritzt es nicht
var _takt := 0.0            ## bis zum naechsten Schuss
var _auf_neu := false
var _auf_buf := 0.0        ## ein etwas zu frueher Druck zaehlt noch
const ZIEL_V := 3.3
var zielt := false         ## Knopf gehalten: Kamera ueber der Schulter, er laeuft seitwaerts und schaut nach vorn
var visier_ziel: Node3D    ## liegt gerade unter dem Fadenkreuz
var visier_punkt := Vector3.ZERO
var _dreh: Zieldreh
func kann_zielen() -> bool: return schwimm.wand == null and Game.aufsatz != "" and n0l1 != null and Aufsaetze.LISTE[Game.aufsatz].has("vorrat")
func _zielen(ctl: bool) -> void:
	var war := zielt; zielt = ctl and st in [S.NORMAL, S.SWIM] and kann_zielen() and Game.gedrueckt("aim"); visier_ziel = null
	if zielt and not war: Game.cam.anlegen(); Sfx.play("servo", -12, 0.05, 1.5); _hovering = false
	elif war and not zielt: Sfx.play("servo", -17, 0.05, 1.1); _anim_hold = 0.0
	if not zielt: return
	var c := Game.cam; var f := -c.global_basis.z; visier_ziel = Kugel.visier(self, c.global_position, f)
	if visier_ziel: visier_punkt = Kugel.punkt(visier_ziel); return
	var von := c.global_position + f * 2.6; var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(von, von + f * 45.0, 1 | 4)); visier_punkt = h.position if h else von + f * 45.0
func mit_n0l1(n: N0l1 = null) -> void:
	if n0l1 == null: n0l1 = n if n else N0l1.new(); n0l1.anbauen(self)
func _aufsatz(frisch: bool) -> void:
	var id := Game.aufsatz; if id == "" or n0l1 == null: return
	if id == "hand":
		if float(Game.kalt.get(id, 0.0)) <= 0.0: _auf_buf = 0.0; hand.los()
		return
	if id == "zeit":
		if not frisch: return                                     # nur ein neuer Druck zaehlt, sonst liesse Gedrueckthalten sofort wieder los
		if zeit.haelt() or float(Game.kalt.get(id, 0.0)) <= 0.0: _auf_buf = 0.0; zeit.los()
		else: _auf_buf = 0.0; Sfx.play("leer", -9)
		return
	if id == "schirm":
		if not frisch: return
		if schirm.offen or float(Game.kalt.get(id, 0.0)) <= 0.0: _auf_buf = 0.0; schirm.los()
		else: _auf_buf = 0.0; Sfx.play("leer", -9)
		return
	if id == "hupe":
		if float(Game.kalt.get(id, 0.0)) <= 0.0: _auf_buf = 0.0; hupe.los()
		return
	var d: Dictionary = Aufsaetze.LISTE[id]
	if d.has("vorrat"):
		if _takt > 0.0: return
		if Aufsaetze.rest(id) < 1.0:
			if frisch: _auf_buf = 0.0; Sfx.play("leer", -7); Game.hud.gadget.ruckel(); n0l1.spiel("nein", 0.08)
			return
		_auf_buf = 0.0; _takt = d.takt; Game.vorrat[id] = Aufsaetze.rest(id) - 1.0; _spuck()
	elif frisch and float(Game.kalt.get(id, 0.0)) <= 0.0: _auf_buf = 0.0; Game.kalt[id] = d.kalt; n0l1.spiel("druck", 0.04)
## Kugelspucker: ein Kaugummi nach vorn. Steht er still, dreht er sich zum Ziel hin
func _spuck() -> void:
	if zielt:
		var m := n0l1.muendung(); Kugel.los(m, (visier_punkt - m).normalized(), visier_ziel, self, int(Game.vorrat[Game.aufsatz]), true); n0l1.schuss(); Sfx.play("plopp", -4, 0.07); Fx.burst("dust", m, 0.35); Game.buzz(18, 0.45); Game.cam.shake(0.05); Game.hud.visier.schuss(); return
	var von := global_position + Vector3.UP * 0.8; var dir := schwimm.blick() if st == S.SWIM else facing(); var z := Kugel.sucht(self, von, dir); var steht := is_on_floor() and Vector2(velocity.x, velocity.z).length() < 1.0
	if z and steht: var d := Kugel.punkt(z) - global_position; yaw = atan2(d.x, d.z); visual.rotation.y = lerp_angle(visual.rotation.y, yaw, 0.7)
	Kugel.los(n0l1.muendung(), dir, z, self, int(Game.vorrat[Game.aufsatz])); n0l1.schuss(); Sfx.play("plopp", -5, 0.07); Fx.burst("dust", n0l1.muendung(), 0.35); Game.buzz(14, 0.35)
	if steht and st == S.NORMAL: act("schuss", 0.03); _anim_hold = 0.22

## Hut auf den Deckel, Farbe aufs Blech. Leer heisst: so, wie Mira ihn gebaut hat
var _zeug: Array[Node3D] = []
func anziehen(h: String, f: String) -> void: _zeug = Kleider.anlegen(model, h, f, _zeug)
func _setup_material(n: Node) -> void:
	if n is MeshInstance3D:
		for i in n.mesh.get_surface_count():
			var m: Material = n.mesh.surface_get_material(i)
			if m and m.resource_path.ends_with("n_glow.tres"): _globe = m.duplicate(); n.set_surface_override_material(i, _globe)
	for c in n.get_children(): _setup_material(c)

# ---------------------------------------------------------------- Ablauf
func _physics_process(dt: float) -> void:
	if schutz != Vector3.INF and global_position.distance_to(schutz) > 1.8: schutz = Vector3.INF
	RenderingServer.global_shader_parameter_set("player_pos", global_position)
	_t += dt; _trocken -= dt; inv = maxf(0.0, inv - dt); _anim_hold -= dt; _lock_air -= dt
	var ctl := st != S.LOCK and st != S.HURT and Game.state == Game.State.PLAY and not _dead
	var inp := Game.move_input() if ctl else Vector2.ZERO
	var dir := Vector3.ZERO
	if spiegel: inp.x = -inp.x
	if Game.cam and inp.length() > 0.08:
		var b := Basis(Vector3.UP, Game.cam.yaw); dir = b * Vector3(inp.x, 0, inp.y); dir = dir.limit_length(1.0)
	_zielen(ctl); _buf = BUFFER if ctl and not kein_sprung and Game.frisch("jump") else maxf(0.0, _buf - dt)
	var floor_now := is_on_floor()
	if floor_now: _coy = COYOTE; _chain_t += dt
	else: _coy = maxf(0.0, _coy - dt)
	if Game.level.schwimmbar: schwimm.pruefe()
	if st != S.SWIM: _duck(st == S.DASH or (_low and _blocked()))
	match st:
		S.NORMAL: _normal(dt, dir, ctl)
		S.SWIM: schwimm.schritt(dt, ctl)
		S.WALL: _wall(dt, dir)
		S.POUND_UP:
			velocity = Vector3.ZERO
			if floor_now: st = S.NORMAL; _start_dash(dir)                # genau beim Aufkommen gedrueckt: dann rutscht er
			elif _t > 0.22: st = S.POUND; _t = 0; velocity.y = -30.0; play("pound")
		S.POUND: velocity = Vector3(dir.x * 1.5, -30.0, dir.z * 1.5)
		S.POUND_LAND:
			velocity.x = 0; velocity.z = 0; velocity.y -= G_DOWN * dt
			if _buf > 0: st = S.NORMAL; _jump(H3, "jump3", "jump3")
			elif _t > 0.30: st = S.NORMAL
		S.DASH: _dash(dt, dir)
		S.HURT:
			velocity = velocity * exp(-dt * 3.5) if schwimm.nass else velocity + Vector3.DOWN * G_DOWN * dt
			if _t > 0.45 and (floor_now or _t > 0.9): st = S.NORMAL
		S.LOCK: velocity = Vector3.ZERO if _still or schwimm.nass else Vector3(0, velocity.y - G_DOWN * dt, 0)
		S.LIFT: velocity = velocity.lerp(Vector3(0, 9.0, 0), dt * 3.0)
		S.ZUG: hand.ziehe(dt, dir)
	_fall_v = velocity.y
	if not _still:
		velocity += sog; move_and_slide(); velocity -= sog; sog = Vector3.ZERO
	if is_on_floor() and (not _was_floor or st == S.POUND): _landed()      # ein Stampfer endet immer, auch wenn der Boden schon im selben Augenblick da war
	elif not is_on_floor() and _was_floor: _air_from = global_position.y
	_was_floor = is_on_floor(); if _was_floor and st == S.NORMAL and Engine.get_physics_frames() % 5 == 0: _merken()
	for q: String in Game.kalt.keys(): Game.kalt[q] = maxf(0.0, Game.kalt[q] - dt)
	for q: String in Game.vorrat.keys(): Game.vorrat[q] = minf(Aufsaetze.LISTE[q].vorrat, Game.vorrat[q] + dt / float(Aufsaetze.LISTE[q].nach))
	_takt -= dt; _auf_buf -= dt; var maus := zielt and Game.desktop() and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT); var druck := maus or Game.gedrueckt("gadget"); var neu := druck or Game.frisch("gadget"); if ctl and neu and not _auf_neu: _auf_buf = 0.2
	_auf_neu = neu      # beides zusammen: ein Druck aus dem Touchknopf gilt erst einen Schritt spaeter als frisch und schoesse sonst doppelt
	if ctl and st in [S.NORMAL, S.WALL, S.SWIM] and (_auf_buf > 0.0 or druck): _aufsatz(_auf_buf > 0.0)
	if ctl and not maus and Game.frisch("throw") and st in [S.NORMAL, S.WALL, S.DASH]: _throw()
	if global_position.y < Game.level.tief(global_position) and not _dead: _drown()
	_visuals(dt, dir)

## Von etwas Schnellem abgesprungen (Hochbahn): dessen Tempo bleibt in der Luft erhalten
var _mit := Vector3.ZERO
var _mit_luft := false
var kein_sprung := false             ## im Labyrinth bleiben die Fuesse am Boden
func _normal(dt: float, dir: Vector3, ctl: bool) -> void:
	var on := is_on_floor()
	var hv := Vector3(velocity.x, 0, velocity.z)
	if not on and _mit != Vector3.ZERO: _mit_luft = true
	if _mit_luft: hv -= _mit                                       # vom fahrenden Zug aus gerechnet
	if on: var pv := get_platform_velocity(); _mit_luft = false; _mit = Vector3(pv.x, 0, pv.z) if Vector2(pv.x, pv.z).length() > 5.0 else Vector3.ZERO
	var goal := dir * (ZIEL_V if zielt and on else RUN)
	if on:
		var a := ACC if dir != Vector3.ZERO else DEC
		if dir != Vector3.ZERO and hv.normalized().dot(dir.normalized()) < -0.3: a *= 1.5      # knackige Kehrtwende
		hv = hv.move_toward(goal, a * dt); _long = false
	elif _lock_air <= 0.0:
		var a := AIR_ACC
		if hv.length() > RUN + 0.5 and dir.dot(hv.normalized()) > 0.2: goal = dir.normalized() * hv.length(); a = AIR_ACC * 0.5   # Schwung behalten
		elif dir == Vector3.ZERO: a = AIR_ACC * 0.55
		hv = hv.move_toward(goal, a * dt)
	if _mit_luft: hv += _mit
	velocity.x = hv.x; velocity.z = hv.z
	if _buf > 0.0 and _coy > 0.0:
		if on and _chain_t < CHAIN and hv.length() > 4.0: _chain = (_chain + 1) % 3
		else: _chain = 0
		_jump([H1, H2, H3][_chain], ["jump", "jump2", "jump3"][_chain], ["jump", "jump2", "jump3"][_chain])
	elif not on:
		var haelt := ctl and _hover > 0.0 and Game.gedrueckt("jump") and (_hovering or not _boden_nah()); _hovering = haelt and velocity.y < 1.5 and (_hovering or _buf > 0.0)
		if haelt and not _hovering and velocity.y < 0.0:                  # Knopf seit dem Absprung gehalten: am Scheitel geht es ins Schweben ueber, eine Wand hat Vorrang
			if is_on_wall() and dir != Vector3.ZERO: _try_wall(dir)
			_hovering = st == S.NORMAL
		if _hovering:
			_hover -= dt; _buf = 0.0; velocity.y = move_toward(velocity.y, 1.1, dt * 90.0)
			if Engine.get_physics_frames() % 5 == 0: Fx.burst("dust", global_position, 0.6)
		else:
			var g := G_UP if velocity.y > 0.0 else G_DOWN
			if velocity.y > 0.0 and not _long and not Game.gedrueckt("jump") and _lock_air <= 0.0 and _cuttable: g = G_CUT
			velocity.y = maxf(velocity.y - g * dt, -FALL_MAX)
		if velocity.y < 1.0 and is_on_wall() and not _hovering and dir != Vector3.ZERO: _try_wall(dir)
	elif velocity.y <= 0.0: velocity.y = -1.0
	Sfx.hover(_hovering)
	if ctl and Game.frisch("pound"):
		if on: _start_dash(dir)
		elif st == S.NORMAL: st = S.POUND_UP; _t = 0; _hovering = false; Sfx.hover(false); play("pound_start", 0.03); Sfx.play("pound_start")

## Gleich setzt er auf: dann merkt sich der Sprungknopf den naechsten Sprung, statt noch zu schweben
func _boden_nah() -> bool: return velocity.y < -3.0 and _ray.is_colliding() and global_position.y - _ray.get_collision_point().y < 0.1 - velocity.y * BUFFER
var _cuttable := true
var _walls := 0            ## Wandspruenge in Folge an derselben Wand
var _wall_old := Vector3.ZERO
func _jump(h: float, a: String, snd: String, cut := true, refill := true) -> void:
	velocity.y = v0(h); _cuttable = cut; _buf = 0; _coy = 0; _hovering = false; _long = false
	if refill: _hover = HOVER; _walls = 0
	_squash_v = 5.5; play(a, 0.05); _anim_hold = {"jump": 0.3, "jump2": 0.5, "jump3": 0.75}.get(a, 0.3)
	Sfx.play(snd); Fx.burst("dust", global_position)
	if a == "jump3": Fx.burst("spark", global_position + Vector3.UP * 0.6); Game.buzz(18, 0.4)

func _landed() -> void:
	if st == S.ZUG: return
	var hard := clampf(-_fall_v / FALL_MAX, 0.0, 1.0)
	_chain_t = 0.0; _hover = HOVER; _walls = 0; _hovering = false; Sfx.hover(false); funke.bounce_ready = true
	if hard > 0.28 or st == S.POUND: Game.level.spuren.delle(global_position, get_floor_normal(), _bodenart(), 0.75 if st == S.POUND else lerpf(0.26, 0.42, hard))
	if st == S.POUND: _pound_hit(); return
	if st == S.LIFT: return
	if hard > 0.12:
		_squash_v = -7.0 * hard - 1.5; Sfx.play("land", lerpf(-16, -5, hard)); Fx.burst("land" if hard > 0.45 else "dust", global_position)
		if st == S.NORMAL and Vector2(velocity.x, velocity.z).length() < 2.5: play("land", 0.04); _anim_hold = 0.22

func _pound_hit() -> void:
	st = S.POUND_LAND; _t = 0; _squash_v = -11; play("pound_land", 0.02); _anim_hold = 0.34
	Sfx.play("pound_hit"); Fx.burst("land", global_position, 1.4); Fx.ring(global_position, 2.6); Game.cam.shake(0.45); Game.buzz(45, 0.8)
	for n in get_tree().get_nodes_in_group("hittable"):
		var d: float = n.global_position.distance_to(global_position)
		if d < n.get_meta("pound_r", 2.5): n.hit("pound", self)
		elif d < 2.8 and n.has_method("schubs"): n.schubs(global_position)      # daneben: der Stoss wirft nur um

## Flach machen: beim Rutschen, und danach so lange, wie noch etwas ueber ihm ist
func _duck(on: bool) -> void:
	if on != _low: _low = on; _cap.height = 0.72 if on else 1.20; _capn.position.y = 0.36 if on else 0.60
	if _low and st == S.NORMAL: st = S.DASH; _t = DASH_T
func _blocked() -> bool:
	var sp := get_world_3d().direct_space_state
	for o: Vector3 in [Vector3.ZERO, Vector3(0.24, 0, 0), Vector3(-0.24, 0, 0), Vector3(0, 0, 0.24), Vector3(0, 0, -0.24)]:
		if sp.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + o + Vector3.UP * 0.35, global_position + o + Vector3.UP * 1.24, 1)): return true
	return false
func _start_dash(dir: Vector3) -> void:
	var d := dir if dir != Vector3.ZERO else facing()
	d = d.normalized(); st = S.DASH; _t = 0; velocity = d * DASH_V; yaw = atan2(d.x, d.z); play("dash", 0.05); Sfx.play("dash", -3); Fx.burst("dust", global_position, 1.2)

func _dash(dt: float, dir: Vector3) -> void:
	var d := facing()
	if dir != Vector3.ZERO: d = d.slerp(dir.normalized(), minf(1, dt * 4.0)).normalized() if d.dot(dir.normalized()) > -0.95 else d; yaw = atan2(d.x, d.z)
	var v := lerpf(DASH_V, RUN, smoothstep(0.45, 1.0, _t / DASH_T)); velocity.x = d.x * v; velocity.z = d.z * v
	velocity.y = -2.0 if is_on_floor() else velocity.y - G_DOWN * dt
	if Engine.get_physics_frames() % 4 == 0 and is_on_floor(): Fx.burst("dust", global_position, 0.7)
	var zu := _t > DASH_T * 0.5 and _blocked(); if zu: _buf = 0.0; _t = minf(_t, DASH_T)
	if zu: velocity.x = d.x * maxf(v, 5.5); velocity.z = d.z * maxf(v, 5.5)
	elif _buf > 0 and _coy > 0:                                   # Weitsprung aus dem Rutscher
		st = S.NORMAL; velocity.x = d.x * 12.6; velocity.z = d.z * 12.6; _jump(1.9, "jump2", "jump2", false); _long = true
	elif _t > DASH_T: st = S.NORMAL
	if is_on_floor() and (_rille == Vector3.INF or _rille.distance_to(global_position) > 0.34): _rille = global_position; Game.level.spuren.rille(global_position, get_floor_normal(), yaw, _bodenart(), 0.36)
	for n in get_tree().get_nodes_in_group("hittable"):
		if n.global_position.distance_to(global_position) < n.get_meta("dash_r", 1.1): n.hit("dash", self)

func _try_wall(dir: Vector3) -> void:
	var n := get_wall_normal()
	for i in get_slide_collision_count(): var o := get_slide_collision(i).get_collider() as Node; if o and o.is_in_group("duenn"): return      # an Stangen und Staemmen ringsum hochzuhuepfen waere ein Schlupfloch
	if absf(n.y) > 0.25 or dir.normalized().dot(n) > -0.35: return
	var c := get_last_slide_collision()
	if c and c.get_collider() is CollisionObject3D and (c.get_collider() as CollisionObject3D).collision_layer & 4: return
	var q := c.get_collider() as Node if c else null
	for i in 3:                                                    # frisch lackiert, da haelt kein Schuh
		if q and q.is_in_group("glatt"): return
		if q: q = q.get_parent()
	var sp := get_world_3d().direct_space_state
	for h: float in [0.25, 1.0]:                                  # Wand muss auf ganzer Koerperhoehe da sein
		if sp.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * h, global_position + Vector3.UP * h - n * 0.65, 1)).is_empty(): return
	if sp.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.2, global_position - Vector3.UP * 0.7, 1)): return
	st = S.WALL; _t = 0; _wall_n = Vector3(n.x, 0, n.z).normalized(); yaw = atan2(-_wall_n.x, -_wall_n.z); play("wall", 0.06)

func _wall(dt: float, dir: Vector3) -> void:
	velocity = -_wall_n * 1.5 + Vector3.UP * move_toward(velocity.y, -2.6, 45.0 * dt)
	if Engine.get_physics_frames() % 6 == 0: Fx.burst("dust", global_position - _wall_n * 0.3 + Vector3.UP * 0.2, 0.5)
	if _buf > 0:
		st = S.NORMAL; velocity.x = _wall_n.x * 8.2; velocity.z = _wall_n.z * 8.2; yaw = atan2(_wall_n.x, _wall_n.z)
		_walls = _walls + 1 if _walls > 0 and _wall_n.dot(_wall_old) > -0.3 else 1; _wall_old = _wall_n      # nur eine gegenueberliegende Wand zaehlt neu; sonst traegt jeder Sprung weniger, das Schweben laedt erst am Boden wieder auf
		_jump(2.7 * pow(0.3, _walls - 1), "jump2", "jump2", false, false); _lock_air = 0.20; Game.buzz(14, 0.3)
	elif is_on_floor() or not is_on_wall() or (dir != Vector3.ZERO and dir.normalized().dot(_wall_n) > 0.5 and _t > 0.12): st = S.NORMAL

var wurf := Callable()        ## Spiele, in denen er etwas anderes wirft als Funke
func _throw() -> void:
	if wurf.is_valid():
		if wurf.call(): play("throw", 0.03); _anim_hold = 0.30; _squash_v = 2.0
		return
	if funke.throw(facing(), Vector3(velocity.x, 0, velocity.z).length(), not is_on_floor()):
		if not is_on_floor() and st == S.NORMAL: velocity.y = maxf(velocity.y, 3.2)
		if st == S.WALL: st = S.NORMAL
		play("throw", 0.03); _anim_hold = 0.30; _squash_v = 2.0

## Absprung von Funke, Gegnern oder Federn.
func bounce(h: float, snd := "bounce", a := "jump2") -> void:
	if st in [S.POUND, S.POUND_UP]: st = S.NORMAL
	st = S.NORMAL; _jump(h, a, snd, false); _chain = 0; Game.buzz(20, 0.5)

func facing() -> Vector3: return Vector3(sin(yaw), 0, cos(yaw))

# ---------------------------------------------------------------- Schaden
## Wer gerade an einer Laterne angekommen ist, wird dort nicht gleich getroffen. Der Schutz endet mit dem ersten Treffer weiter weg
var schutz := Vector3.INF
func hurt(from: Vector3, force := 7.0) -> void:
	if inv > 0 or _dead or st in [S.LOCK, S.LIFT] or Game.state != Game.State.PLAY: return
	if schutz != Vector3.INF:
		if global_position.distance_to(schutz) < 1.8: return
		schutz = Vector3.INF
	hp -= 0 if Game.unverwundbar else 1; inv = 1.7; st = S.HURT; _t = 0; _hovering = false; Sfx.hover(false)
	var d := global_position - from; d.y = 0; d = d.normalized() if d.length() > 0.05 else -facing()
	velocity = d * force + Vector3.UP * (1.5 if schwimm.nass else 8.0); yaw = atan2(-d.x, -d.z); play("hurt", 0.03); Sfx.play("hurt"); Game.cam.shake(0.55); Game.buzz(90, 1.0); Fx.burst("spark", global_position + Vector3.UP * 0.9); Game.changed.emit()
	Fx.hitstop(0.07)
	Game.hud.hit_pulse()
	if hp <= 0: _run_down()

func heal(n: int) -> void: hp = mini(Game.hp_max(), hp + n); Game.changed.emit()

func _drown() -> void:
	var wo := global_position; wo.y = Game.level.spiegel(wo); var pix: bool = Game.level.pixelig(wo); Fx.burst(Game.level.nass(global_position), wo, 1.6 if not pix else 2.2); if pix: Fx.burst("pixel", wo + Vector3.UP * 0.7, 2.0); Fx.ring(wo, 2.4, 0.5, Color(1.0, 0.1, 0.7, 0.9)); Sfx.play("pixel")
	else: Fx.ring(wo - Vector3.UP * 0.05, 2.2, 0.8, Color(0.9, 0.97, 1.0, 0.8)); Sfx.play("whoosh" if Game.level.welt in ["cyber", "traum"] else "splash")
	Game.buzz(60, 0.7); Sfx.hover(false)
	hp -= 0 if Game.unverwundbar else 1; Game.falls += 1; Game.changed.emit(); visual.visible = false; _dead = true; glow_k = 0.0 if hp <= 0 else 1.0
	var nah := _sicher; var nah_yaw := _sicher_yaw; await _w(0.45); await Game.hud.iris_out(0.35)
	if hp <= 0: Game.hud.black(1.0, 0.0); Game.hud.iris_in(0.0); visual.visible = true; await _rewound(); return
	if nah != Vector3.INF: visual.visible = true; teleport(nah + Vector3.UP * 0.05, nah_yaw); _sicher = nah; _sicher_yaw = nah_yaw; Game.changed.emit(); Game.cam.snap(Game.cam.yaw)
	else: _home(); Game.cam.snap(checkpoint_yaw + PI)
	play("shake", 0.0); _anim_hold = 0.95; st = S.LOCK; await _w(0.10); Game.hud.iris_in(0.4); Sfx.play("shake", -5); await _w(0.12)
	for i in 3: Fx.burst("pixel" if pix else ("wolke" if Game.level.welt == "traum" else "drops"), global_position + Vector3.UP * (0.6 + 0.3 * i), 0.8); await _w(0.12)
	st = S.NORMAL; inv = 1.2; _dead = false
## Fester Boden rundherum, der bleibt, wo er ist? Dann ist das die Stelle fuer die Rueckkehr aus dem Wasser
func _merken() -> void:
	if not _ray.is_colliding() or (global_position.y < 0.15 and global_position.y > -60.0): return          # unter -60 liegen die Zimmer hinter den Traumtueren
	var c := _ray.get_collider(); if not c is StaticBody3D or c is AnimatableBody3D or c is SpringPad or c is Zeitkeks or c.is_in_group("fluechtig"): return
	var sp := get_world_3d().direct_space_state
	for i in 4:
		var o := global_position + Vector3(0.62, 0, 0).rotated(Vector3.UP, i * PI / 2); var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3.UP * 0.5, o + Vector3.DOWN * 0.45, 1)); if not h or h.collider is AnimatableBody3D: return
	_sicher = global_position; _sicher_yaw = yaw
func _home() -> void: visual.visible = true; teleport(checkpoint + Vector3.UP * 0.05, checkpoint_yaw); schutz = checkpoint; Game.changed.emit()
func _w(s: float) -> void: await get_tree().create_timer(s, false, false, true).timeout

## Energie alle: Die Feder laeuft ab. Er wird ruckelig, sinkt zusammen, die Laterne geht aus. An der letzten Laterne zieht Funke ihn wieder auf.
func _run_down() -> void:
	_dead = true; Game.falls += 1; Sfx.hover(false); Sfx.duck(true); funke.release(); Engine.time_scale = 0.35; Game.hud.focus(0.85, 1.4); Game.cam.closeup(1.0, 1.5, true)
	var t := create_tween().set_ignore_time_scale(true).set_parallel(); t.tween_method(Game.level.look.colour, 1.0, 0.0, 1.8); t.tween_property(self, "glow_k", 0.0, 2.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await _w(0.35); Engine.time_scale = 1.0
	for i in 40:
		if is_on_floor() or global_position.y < 0.0: break
		await get_tree().physics_frame
	st = S.LOCK; velocity = Vector3.ZERO; act("rundown", 0.08, 0.1)
	for d: float in [0.10, 0.13, 0.17, 0.22, 0.28, 0.36, 0.46]: Sfx.play("tick", -4, 0.02, 1.15 - d); await _w(d)
	Sfx.play("flameout", -5); Game.buzz(40, 0.4); await _w(0.55); Game.hud.black(1.0, 0.45); await _w(0.55); await _rewound()
func _rewound() -> void:
	hp = Game.hp_max(); glow_k = 0.0; st = S.LOCK; _home(); Game.cam.snap(checkpoint_yaw + PI - 0.5); Game.cam.closeup(1.0, 0.0); Game.level.look.colour(0.25); Game.hud.focus(0.6, 0.0); act("rewind", 0.0); anim.pause(); _squash = 0.0
	funke.stage(global_position + off(Vector3(0.7, 1.1, -0.5)), 9.0, true); await _w(0.15); Game.hud.black(0.0, 0.35); funke.stage(global_position + off(Vector3(0, 0.74, -0.46)), 12.0); await _w(0.42); anim.play(); funke.spin(3.0)
	var t := create_tween().set_parallel(); t.tween_method(Game.level.look.colour, 0.25, 1.0, 1.6); t.tween_property(self, "glow_k", 1.0, 1.5); Game.hud.focus(0.0, 1.6); await _w(0.20)
	for i in 4: Sfx.play("ratchet", -3, 0.0, 0.9 + i * 0.07); Fx.burst("spark", global_position + off(Vector3(0, 0.74, -0.46)), 0.4); _squash_v = 1.6; Game.buzz(12, 0.35); await _w(0.30)
	Sfx.play("nilo_happy", -5); funke.release(); Sfx.duck(false); Game.cam.closeup(0.0, 0.9); await _w(0.50); st = S.NORMAL; _anim_hold = 0.35; inv = 1.4; _dead = false; Game.changed.emit()

# ---------------------------------------------------------------- Regie
func stage(pos: Vector3, y: float) -> void: hand.einpacken(); zeit.einpacken(); schirm.einpacken(); schwimm.einpacken(); hupe.einpacken(); _still = true; st = S.LOCK; teleport(pos, y); _anim_hold = 0.0; _squash = 0.0; _squash_v = 0.0; _lean = Vector2.ZERO; Sfx.hover(false)
func stop_all() -> void: velocity = Vector3.ZERO; _hovering = false; Sfx.hover(false)
func release() -> void: _still = false; st = S.NORMAL; velocity = Vector3.ZERO; _anim_hold = 0.0
## Spielt eine Szene immer von vorn (oder ab from), auch wenn sie schon laeuft
func act(a: String, blend := 0.15, from := 0.0, speed := 1.0) -> void: _anim = a; anim.speed_scale = 1.0; anim.stop(blend > 0.0); anim.play(a, blend, speed); anim.seek(from, true)
func off(v: Vector3) -> Vector3: return Basis(Vector3.UP, yaw) * v
func floor_point() -> Vector3:
	var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.5, global_position + Vector3.DOWN * 6.0, 1)); return h.position if h else global_position
## Legt einen Gegenstand in beide Haende
func hold(m: Node3D, i := 0) -> void:
	if _held == null: _held = BoneAttachment3D.new(); _held.bone_name = "spine"; (model.find_child("Skeleton3D", true, false) as Skeleton3D).add_child(_held)
	var sk := _held.get_parent() as Skeleton3D; m.reparent(_held, false); m.transform = sk.get_bone_global_rest(sk.find_bone("spine")).affine_inverse() * Transform3D(Basis.from_euler([Vector3(0.0, 0.0, 1.95), Vector3(-0.35, 0, 0.10), Vector3(-0.45, 0, 0.06), Vector3(-0.45, 0, -0.05), Vector3(-0.15, 0.4, 0.10)][i]).scaled(Vector3.ONE * 0.44), Vector3(0, 0.575, 0.355))

func teleport(p: Vector3, y: float) -> void:
	schirm.einpacken(); schwimm.einpacken(); _trocken = 0.2; _mit = Vector3.ZERO; _mit_luft = false; global_position = p; velocity = Vector3.ZERO; _sicher = Vector3.INF; yaw = y; visual.rotation.y = y; reset_physics_interpolation(); funke.snap_home()

## Steht er still genug, um etwas zu bedienen? Im Wasser zaehlt auch ruhiges Schweben dicht ueber dem Boden
func steht() -> bool: return is_on_floor() or (st == S.SWIM and _ray.is_colliding() and global_position.y - _ray.get_collision_point().y < 1.1)
# ---------------------------------------------------------------- Darstellung
func play(a: String, blend := 0.12, speed := 1.0) -> void:
	if anim.has_animation(a) and _anim != a: anim.play(a, blend, speed); _anim = a
	anim.speed_scale = speed

func _visuals(dt: float, _dir: Vector3) -> void:
	var hv := Vector3(velocity.x, 0, velocity.z); var sp := hv.length(); var on := is_on_floor(); var swim := st == S.SWIM
	if swim: pass
	elif zielt: yaw = lerp_angle(yaw, Game.cam.yaw + PI, 1.0 - exp(-dt * 24.0))
	elif st == S.NORMAL and sp > 0.6 and _lock_air <= 0.0: yaw = lerp_angle(yaw, atan2(hv.x, hv.z), 1.0 - exp(-dt * (17.0 if on else 9.0)))
	var turn := 0.0 if swim else wrapf(yaw - visual.rotation.y, -PI, PI)
	if swim: schwimm.bild(dt)
	else: visual.rotation.y = yaw
	# Beim Zielen zeigen die Beine dorthin, wo er laeuft, und der Rumpf dreht sich zum Ziel zurueck
	var zurueck := false; var quer := 0.0
	if zielt and on and sp > 0.35: quer = wrapf(atan2(hv.x, hv.z) - yaw, -PI, PI); zurueck = absf(quer) > PI * 0.56; if zurueck: quer = wrapf(quer + PI, -PI, PI)
	_dreh.quer = lerp_angle(_dreh.quer, clampf(quer, -1.25, 1.25), 1.0 - exp(-dt * 13.0)); _dreh.nick = lerpf(_dreh.nick, clampf(-Game.cam.pitch, -0.7, 0.8) if zielt else 0.0, 1.0 - exp(-dt * 16.0)); model.rotation.y = _dreh.quer
	_lean.x = lerpf(_lean.x, clampf(turn * 2.4, -0.32, 0.32) * clampf(sp / RUN, 0, 1), dt * 9.0); model.rotation.z = -_lean.x
	_squash_v += (-_squash * 420.0 - _squash_v * 21.0) * dt; _squash += _squash_v * dt; var s := clampf(_squash, -0.36, 0.34)   # gedaempfte Feder
	model.scale = Vector3(1.0 - s * 0.55, 1.0 + s, 1.0 - s * 0.55)
	var brake := _sp_old > 5.6 and _dir.length() < 0.1 and sp > 2.0 and on and st == S.NORMAL; _sp_old = maxf(sp, move_toward(_sp_old, sp, dt * 30.0))
	if brake and _anim == "run" and _anim_hold <= 0.0: act("skid", 0.06); _anim_hold = 0.26; Sfx.play("land", -20, 0.1, 1.3); Fx.burst("dust", global_position + facing() * 0.25, 0.9)
	if _anim == "skid" and _dir.length() > 0.3: _anim_hold = 0.0
	if st == S.NORMAL and _anim_hold <= 0.0:
		if on and zielt: play("walk" if sp > 0.35 else "ziel", 0.14, clampf(sp / 1.75, 0.55, 2.0) * (-1.0 if zurueck else 1.0) if sp > 0.35 else 1.0); _idle_t = 0
		elif on:
			if sp > (3.4 if _anim == "run" else 4.0): play("run", 0.14, clampf(sp / RUN * 1.06, 0.62, 1.4)); _idle_t = 0
			elif sp > 0.35: play("walk", 0.16, clampf(sp / 1.75, 0.55, 2.0)); _idle_t = 0
			else: _idle_t += dt; play("idle" if _idle_t < 14.0 else Warten.fuer(Game.farbe), 0.20 if _idle_t < 14.0 else 0.5)
		elif _hovering: play("hover", 0.08)
		elif velocity.y < 2.0: play("fall", 0.18)
	if on and st == S.NORMAL and _anim in ["run", "walk"]:                         # Fuss setzt bei 0 und 0.5 der Schrittfolge auf
		var ph := fmod(anim.current_animation_position / maxf(anim.current_animation_length, 0.01) + 0.96, 1.0); var half := int(ph * 2.0)
		if half != int(_step):
			_step = half; var run := _anim == "run"; Sfx.play("step_%s%d" % [_ground(), randi() % 3], -9 if run else -15, 0.1)
			Game.level.spuren.tritt(global_position + facing() * 0.05, get_floor_normal(), yaw, _bodenart(), half == 0, run)
			if sp > 6.0: Fx.burst("dust", global_position - facing() * 0.12 + facing().cross(Vector3.UP) * (0.1 if half == 0 else -0.1), 0.5)
	if _ray.is_colliding():
		var p := _ray.get_collision_point(); var h := global_position.y - p.y; _shadow.visible = h > 0.12 and h < 25; _shadow.global_position = p + _ray.get_collision_normal() * 0.04
		_shadow.scale = Vector3.ONE * clampf(1.0 - h * 0.05, 0.45, 1.0)
	else: _shadow.visible = false
	var glow := [0.10, 0.34, 0.66, 1.0][clampi(hp, 0, 3)] as float
	if hp == 1: glow *= 0.75 + 0.25 * sin(Time.get_ticks_msec() * 0.009)
	glow *= glow_k; _glow = lerpf(_glow, glow, 1.0 - exp(-dt * 9.0)); if _globe: _globe.set_shader_parameter("glow", _glow)
	_light.light_energy = (0.35 * glow_k + _glow * 0.9)
	model.visible = _dead or inv <= 0.0 or st == S.HURT or fmod(inv, 0.16) > 0.06

## Worauf steht er? Gelaende kennt seine Bodenart, Torte und Sahne sind weich
func _bodenart() -> int:
	var n := _wo(); if "torte" in n: return Boden.GUSS
	return Game.level.bodenart(global_position) if "island" in n or "gelaende" in n else Boden.NICHTS
func _wo() -> String:
	var c := _ray.get_collider() as Node if _ray.is_colliding() else null; if c == null: return ""
	return (str(c.name) + str(c.get_parent().name) + str(c.get_parent().get_parent().name)).to_lower()
func _ground() -> String:
	var n := _wo()
	if "island" in n or "gelaende" in n: return ["stone", "grass", "sand", "sand" if Game.level.welt == "insel" else "keks", "sand", "guss", "plastik", "stone", "blech", "plastik", "plastik", "blech", "plastik", "stoff"][Game.level.bodenart(global_position)]
	if Game.level.welt == "traum": return "stoff" if ["kissen", "matratze", "decke", "bett", "wolke", "stern", "teppich", "baldachin", "himmel", "sofa", "polster", "schaf", "mobile"].any(func(k: String) -> bool: return k in n) else "blech" if "mond" in n or "glocke" in n else "wood"
	if Game.level.welt == "cyber": return "blech" if ["container", "bahn", "wind", "press", "kabine", "etage", "rotor", "schublade"].any(func(k: String) -> bool: return k in n) else "plastik"
	for k: String in ["torte", "makrone", "marsh", "donut", "sahne", "gelee", "cupcake"]: if k in n: return "guss"
	for k: String in ["keks", "waffel", "riegel", "haus", "tunnel", "brezel", "dreher"]: if k in n: return "keks"
	for k: String in ["plat", "block", "pencil", "crate", "spool", "steg", "buecher", "wood"]: if k in n: return "wood"
	return "stone"
