class_name Level
extends Node3D
## Steuert Level 1: Stimmung, Gras, Zwischensequenzen, Finale.

const TOWER := Vector3(-4, 15, -145)
const SUN_DIR := Vector3(-0.65, 0.60, 0.35)
var beat_time := 0.0
var _skip := false
var _cut: Camera3D
var _sun: DirectionalLight3D
var _env: Environment
var _grass: Array[MultiMeshInstance3D] = []
var _beam: Node3D
var _beam_m: ShaderMaterial
var _lens: StandardMaterial3D
var _lens_l: OmniLight3D
var _lift: Area3D
var _boat: Node3D
var _boat_l: MeshInstance3D
var _sails: Node3D
var _spin := 0.0
var player: Nilo
var fast := false     ## Tests ueberspringen die Zwischensequenzen

func _ready() -> void:
	Game.level = self; _sun = $Sonne; _env = ($Umgebung as WorldEnvironment).environment; _cut = Camera3D.new(); _cut.far = 900; _cut.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(_cut)
	fast = "--fast" in OS.get_cmdline_user_args()
	add_child(Hud.new()); player = $Nilo; var cam := CamRig.new(); cam.target = player; add_child(cam); cam.snap(0.0)
	_sails = find_child("sails", true, false); _boat = $Boot; _setup_tower(); _setup_boat(); _plant(); set_quality(Game.quality); Game.hud.tapped.connect(func() -> void: _skip = true)
	($Klingel as DeskBell).rung.connect(_bridge); ($Bommel as Bommel).beaten.connect(_boss_down)
	if fast: Game.state = Game.State.PLAY; cam.make_current(); Game.hud.iris_in(0.1); Sfx.music("world")
	else: _title()

func set_quality(q: int) -> void:
	_sun.directional_shadow_max_distance = [26.0, 38.0, 52.0][q]; _env.glow_enabled = q > 0
	for g in _grass: g.multimesh.visible_instance_count = int(g.multimesh.instance_count * [0.35, 0.65, 1.0][q]); g.visibility_range_end = [22.0, 34.0, 46.0][q]

func _process(dt: float) -> void:
	beat_time += dt; _spin += dt * 0.55
	if _sails: _sails.rotation.z = _spin
	if _beam: _beam.rotation.y = beat_time * 0.45
	if _boat: _boat.position.y = -0.12 + sin(beat_time * 0.9) * 0.08; _boat.rotation.z = sin(beat_time * 0.7) * 0.05
	if Game.state == Game.State.PLAY and player: Sfx.intensity(Vector2(player.velocity.x, player.velocity.z).length() > 2.5)

# ---------------------------------------------------------------- Aufbau
func _beam_mesh(r0: float, r1: float, l: float) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.bottom_radius = r1; c.top_radius = r0; c.height = l; c.cap_top = false; c.cap_bottom = false; c.radial_segments = 28; c.rings = 1; m.mesh = c; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 200; return m
func _setup_tower() -> void:
	var g := $Turm.find_child("lens", true, false) as MeshInstance3D; _lens = (load("res://assets/materials/m_glass.tres") as StandardMaterial3D).duplicate(); g.material_override = _lens; _beam = Node3D.new(); _beam.position = TOWER + Vector3(0, 26.7, 0); add_child(_beam); _beam_m = ShaderMaterial.new(); _beam_m.shader = load("res://shaders/beam.gdshader"); _beam_m.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); _beam_m.set_shader_parameter("power", 0.0)
	for i in 2: var b := _beam_mesh(0.7, 7.5, 95.0); b.rotation.x = -PI / 2 if i == 0 else PI / 2; b.position.z = (47.5 + 0.8) * (1 if i == 0 else -1); b.material_override = _beam_m; _beam.add_child(b)
	_lens_l = OmniLight3D.new(); _lens_l.omni_range = 22; _lens_l.light_color = Color(1, 0.68, 0.34); _lens_l.light_energy = 0; _beam.add_child(_lens_l); _beam.visible = false
func light(power: float, sec: float) -> void:
	_beam.visible = true; var t := create_tween().set_parallel(); t.tween_property(_beam_m, "shader_parameter/power", power * 0.55, sec); t.tween_property(_lens, "emission_energy_multiplier", 0.1 + power * 1.7, sec); t.tween_property(_lens_l, "light_energy", power * 3.0, sec)
func _setup_boat() -> void:
	_boat_l = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(8, 8); _boat_l.mesh = q; var m: StandardMaterial3D = Fx._mat("p_glow", true); m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.albedo_color = Color(0, 0, 0); m.disable_fog = true; m.no_depth_test = true; _boat_l.material_override = m; _boat_l.position = Vector3(0, 2.05, 0.86); _boat.add_child(_boat_l)

## Gras und Blumen direkt auf die Grasflaechen der Inselmeshes streuen (deterministisch).
func _plant() -> void:
	var tuft := _first_mesh(Ent.glb("tuft")); var flower := _first_mesh(Ent.glb("flower")); var gm := ShaderMaterial.new(); gm.shader = load("res://shaders/grass.gdshader"); var rng := RandomNumberGenerator.new(); rng.seed = 7
	for isl in $Inseln.get_children():
		var mi := isl.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D; var ar := mi.mesh.surface_get_arrays(0); var v: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]; var n: PackedVector3Array = ar[Mesh.ARRAY_NORMAL]; var c: PackedColorArray = ar[Mesh.ARRAY_COLOR]; var ix: PackedInt32Array = ar[Mesh.ARRAY_INDEX]; var cells: Dictionary = {}; var fl: Array[Transform3D] = []; var o := (isl as Node3D).position
		for t in range(0, ix.size(), 3):
			var a := ix[t]; var b := ix[t + 1]; var d := ix[t + 2]
			if n[a].y + n[b].y + n[d].y < 2.55 or v[a].y < -0.6: continue
			var ca := c[a]; if ca.g + ca.b > 0.5 and c[b].g + c[b].b > 0.5: continue
			var want := (v[b] - v[a]).cross(v[d] - v[a]).length() * 0.5 * 8.5; var k := int(want) + (1 if rng.randf() < fposmod(want, 1.0) else 0)
			for i in k:
				var r1 := sqrt(rng.randf()); var r2 := rng.randf(); var wa := 1.0 - r1; var wb := r1 * (1.0 - r2); var wc := r1 * r2; var col := ca * wa + c[b] * wb + c[d] * wc; if col.g + col.b > rng.randf_range(0.2, 0.6): continue
				var p := v[a] * wa + v[b] * wb + v[d] * wc; var s := rng.randf_range(0.7, 1.25); var x := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.8, 1.2), s)), p - Vector3.UP * 0.02); var key := Vector2i(floori(p.x / 9.0), floori(p.z / 9.0))
				if not cells.has(key): cells[key] = []
				cells[key].append(x); if rng.randf() < 0.014: fl.append(x)
		for key: Vector2i in cells: var g := _multi(tuft, cells[key], o, gm, rng); add_child(g); _grass.append(g)
		if fl.size() > 0: var f := _multi(flower, fl, o, null, rng); f.visibility_range_end = 40; add_child(f)
func _first_mesh(s: Node) -> Mesh: var m: Mesh = (s.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh; s.free(); return m
func _multi(mesh: Mesh, xf: Array, o: Vector3, mat: Material, rng: RandomNumberGenerator) -> MultiMeshInstance3D:
	xf.shuffle(); var ce := Vector3.ZERO
	for x: Transform3D in xf: ce += x.origin / xf.size()
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = mesh; mm.instance_count = xf.size()
	for i in xf.size(): var x: Transform3D = xf[i]; x.origin -= ce; mm.set_instance_transform(i, x); mm.set_instance_custom_data(i, Color(rng.randf() * 0.7 + 0.3 * sin(x.origin.x * 0.5), 0, 0, 0))
	var m := MultiMeshInstance3D.new(); m.multimesh = mm; m.position = o + ce; m.material_override = mat; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; return m

# ---------------------------------------------------------------- Kino-Helfer
func _begin() -> void: Game.state = Game.State.CUTSCENE; Game.hud.pad.release_all(); Sfx.hover(false); Sfx.intensity(false); Game.hud.bars(true); _skip = false
func _finish() -> void: Game.hud.bars(false); Game.cam.make_current(); player.st = Nilo.S.NORMAL; Game.state = Game.State.PLAY
func _wait(s: float) -> void:
	var t := 0.0
	while t < s and not _skip: await get_tree().process_frame; t += get_process_delta_time()
	_skip = false
func _shot(p0: Vector3, l0: Vector3, p1: Vector3, l1: Vector3, sec: float, fov := 45.0) -> void:
	_cut.fov = fov; _cut.make_current(); var f := func(k: float) -> void: _cut.global_position = p0.lerp(p1, k); _cut.look_at(l0.lerp(l1, k))
	f.call(0.0); if _tw: _tw.kill()
	_tw = create_tween(); _tw.tween_method(f, 0.0, 1.0, sec).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
var _tw: Tween
func _say(t: String, hold := 1.6) -> void: Game.hud.subtitle(t); await _wait(t.length() * 0.028 + hold)

# ---------------------------------------------------------------- Titel und Intro
func _title() -> void:
	Game.state = Game.State.TITLE; player.st = Nilo.S.LOCK; light(1.0, 0.1); Sfx.music("title"); Game.hud.title(true); Game.hud.iris_in(1.2)
	_shot(Vector3(38, 25, -98), Vector3(13, 30, -145), Vector3(28, 33, -88), Vector3(13, 31, -145), 40.0, 42.0); await get_tree().create_timer(0.8).timeout; await Game.hud.tapped; Sfx.play("ui"); Game.hud.title(false); await Game.hud.iris_out(0.6); await intro()

func intro() -> void:
	_begin(); player.teleport($Nilo.position, PI); player.st = Nilo.S.LOCK; player.play("sleep", 0.0); Game.hud.iris_in(0.8)
	_shot(Vector3(66, 9, -70), Vector3(2, 24, -140), Vector3(48, 17, -92), Vector3(0, 32, -145), 13.0, 42.0); await _wait(0.8)
	await _say("Mira repariert Spielzeug. Und abends macht sie das Leuchtfeuer an."); await _say("Mich hat sie aus einer Schiffslaterne und zwei Keksdosen gebaut."); Game.hud.subtitle("")
	_shot(Vector3(6, 43.5, -132), TOWER + Vector3(0, 26.5, 0), Vector3(3.5, 42.6, -134.5), TOWER + Vector3(0, 26.8, 0), 6.0, 38.0); await _wait(1.0)
	for e: float in [0.2, 0.9, 0.1, 0.5, 0.0]: light(e, 0.07); await get_tree().create_timer(0.16).timeout
	Sfx.play("pound_start", -8, 0, 0.5); _beam.visible = false; await _say("Am Dienstag ging das Licht nicht an.", 2.0); Game.hud.subtitle("")
	var p := player.global_position; await Game.hud.iris_out(0.35); Game.hud.iris_in(0.5); _shot(p + Vector3(2.7, 0.85, 0.9), p + Vector3(0, 0.25, 0.45), p + Vector3(1.6, 1.05, -2.7), p + Vector3(0, 0.72, 0), 5.0, 40.0); await _say("Am Mittwoch auch nicht.", 0.9); Sfx.play("funke", -4); player.play("wake", 0.1); await _wait(1.6); Sfx.play("nilo_sad", -6); await _wait(2.6); Game.hud.subtitle("")
	player.play("look", 0.25); _shot(p + Vector3(1.5, 0.75, 3.3), p + Vector3(-0.4, 2.2, -10), p + Vector3(1.1, 1.5, 3.9), p + Vector3(-0.3, 3.6, -14), 5.0, 48.0); Sfx.music("world", 2.0); await _wait(0.8); await _say("Irgendwer muss mal nachsehen.", 1.5); Sfx.play("nilo_happy", -5); Game.cam.snap(0.0); _finish(); Game.changed.emit()

# ---------------------------------------------------------------- Miras Sachen
func collect_item(i: int, mesh: Node3D) -> void:
	Game.items[i] = true; Game.changed.emit(); if fast: mesh.queue_free(); return
	_begin(); _calm(true); player.st = Nilo.S.LOCK; player.velocity = Vector3.ZERO; Sfx.play("shard"); Sfx.music("", 0.4); Game.buzz(60, 0.6); player.inv = 0; var p := player.global_position; var yaw: float = Game.cam.yaw; player.yaw = yaw + 0.25; player.play("win", 0.08); player.visual.add_child(mesh); mesh.scale = Vector3.ONE * 0.9; mesh.position = Vector3(0, 1.95, 0.05); mesh.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var b := Basis(Vector3.UP, yaw); _shot(p + b * Vector3(1.6, 1.0, 4.4), p + Vector3.UP * 1.05, p + b * Vector3(0.5, 1.15, 3.3), p + Vector3.UP * 1.25, 2.2, 42.0); Fx.burst("glow", p + Vector3.UP * 1.9, 1.5); Game.hud.subtitle(Game.ITEM_NAMES[i]); await _wait(2.6)
	Sfx.music("memory", 0.5); Game.hud.memory(i); await _wait(1.0)
	for t: String in Game.ITEM_TEXTS[i]: await _say(t, 2.1)
	await _wait(0.6); Game.hud.memory_off(); mesh.queue_free(); player.heal(3); Sfx.music("world", 1.5); player.play("idle", 0.2); _calm(false); _finish()

## Waehrend einer Erinnerung halten sich die Grummel aus dem Bild heraus.
func _calm(on: bool) -> void:
	for n in get_tree().get_nodes_in_group("hittable"):
		if n is Grummel: n.visible = not on; n.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT
func _bridge() -> void:
	var a := find_children("Bruecke*", "", true, false); for i in a.size(): (a[i] as ButtonPlatform).show_up(0.35 + i * 0.22)
	if fast: return
	_begin(); player.st = Nilo.S.LOCK; _shot(Vector3(14, 14.5, -86), Vector3(4, 11, -92), Vector3(9, 15.5, -84), Vector3(-12, 12, -95), 2.6, 50); await _wait(2.8); _finish()

func _boss_down() -> void:
	Sfx.music("world", 2.0); _make_lift(); if fast: return
	_begin(); player.st = Nilo.S.LOCK; _shot(Vector3(6, 19, -122), TOWER + Vector3(0, 6, 5), Vector3(9, 24, -119), TOWER + Vector3(0, 20, 0), 3.6, 52); await _say("Da oben. Die Tür klemmt, aber warme Luft steigt immer.", 1.6); _finish()
func _make_lift() -> void:
	_lift = Area3D.new(); _lift.collision_layer = 0; _lift.collision_mask = 2; _lift.position = TOWER + Vector3(0, 0, 7.4); add_child(_lift); Ent.cyl(_lift, 1.5, 26.0, 13.0); var b := _beam_mesh(1.4, 1.4, 27.0); b.position.y = 13.5; var m := _beam_m.duplicate() as ShaderMaterial; m.set_shader_parameter("power", 0.55); m.set_shader_parameter("scroll", 0.5); m.set_shader_parameter("along", 0.6); b.material_override = m; _lift.add_child(b); Sfx.play("appear"); _lift.body_entered.connect(func(n: Node3D) -> void: if n is Nilo and n.st != Nilo.S.LIFT: n.st = Nilo.S.LIFT; n.play("hover"); Sfx.play("whoosh"))
func _physics_process(dt: float) -> void:
	if player and player.st == Nilo.S.LIFT:
		var c := _lift.position; player.velocity.x += (c.x - player.global_position.x) * dt * 14.0; player.velocity.z += (c.z - player.global_position.z) * dt * 14.0
		if player.global_position.y > TOWER.y + 25.5: player.st = Nilo.S.LOCK; ending()

# ---------------------------------------------------------------- Finale
func ending() -> void:
	if fast: ended = true; player.set_physics_process(false); return
	_begin(); Sfx.music("", 0.8); await Game.hud.iris_out(0.4); var g := TOWER + Vector3(0, 24.32, 3.3); player.teleport(g, PI); player.st = Nilo.S.LOCK; player.play("look", 0.0); Game.hud.iris_in(0.7)
	_shot(g + Vector3(3.2, 1.1, 2.6), g + Vector3(-0.3, 1.0, -1.5), g + Vector3(2.0, 1.4, 3.3), g + Vector3(-0.2, 1.4, -2.0), 9.0, 46); await _wait(0.8); await _say("Mira hat gesagt: Falls ich mich mal verlaufe, mach einfach das Licht an.", 2.2); await _say("Also.", 1.3); Game.hud.subtitle(""); player.play("throw", 0.05)
	Sfx.play("throw"); Sfx.play("light_on"); await get_tree().create_timer(0.5).timeout; Fx.burst("glow", TOWER + Vector3(0, 26.7, 0.9), 3.0); light(1.0, 1.4); Game.buzz(150, 0.8); Sfx.music("finale", 0.6)
	var t := create_tween().set_parallel(); t.tween_property(_env, "background_energy_multiplier", 0.17, 5.0); t.tween_property(_env, "fog_light_color", Color(0.09, 0.13, 0.22), 5.0); t.tween_property(_sun, "light_energy", 0.42, 5.0); t.tween_property(_sun, "light_color", Color(0.55, 0.68, 1.0), 5.0); t.tween_method(func(k: float) -> void: _beam_m.set_shader_parameter("power", k), 0.55, 0.20, 5.0)
	await _wait(1.2); _shot(Vector3(10, 44, -124), TOWER + Vector3(0, 26, 0), Vector3(52, 40, -78), TOWER + Vector3(0, 20, 0), 8.0, 48); await _wait(8.0)
	var d := (_boat.position - TOWER); d.y = 0; d = d.normalized(); var s := TOWER + Vector3(0, 24.32, 0) + d * 3.7; player.teleport(s, atan2(d.x, d.z)); player.play("sit", 0.0); var side := d.cross(Vector3.UP); _shot(s - d * 1.7 + side * 1.35 + Vector3.UP * 1.45, s + d * 30 - side * 7.0 + Vector3.UP * -5.6, s - d * 1.35 + side * 1.15 + Vector3.UP * 1.3, s + d * 30 - side * 6.0 + Vector3.UP * -6.0, 14.0, 46); await _wait(3.5)
	var lm := _boat_l.material_override as StandardMaterial3D
	for i in 2: lm.albedo_color = Color(2.4, 1.3, 0.45); Sfx.play("coin", -10, 0, 0.5); await get_tree().create_timer(0.28).timeout; lm.albedo_color = Color.BLACK; await get_tree().create_timer(0.35).timeout
	await _wait(1.2); Sfx.play("nilo_happy", -3); player.play("wave", 0.2); await _say("Zweimal kurz.", 1.6); lm.albedo_color = Color(1.0, 0.52, 0.17); await _say("Das heißt: Setz schon mal Wasser auf.", 3.0); Game.hud.subtitle(""); Game.hud._skip.visible = false; await Game.hud.iris_out(0.4); Game.hud.iris_in(0.6)
	_shot(s + d * 5.0 + side * 2.2 + Vector3.UP * 0.7, s + Vector3.UP * 0.8, s + d * 34 + side * 12.0 + Vector3.UP * 7.0, TOWER + Vector3(0, 20.5, 0), 14.0, 44); await get_tree().create_timer(2.5).timeout; ended = true; Game.hud.ending_card()
var ended := false
