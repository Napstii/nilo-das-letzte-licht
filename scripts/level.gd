class_name Level
extends Node3D
## Steuert Level 1: Stimmung, Gras, Zwischensequenzen, Finale.

const TOWER := Vector3(-4, 15, -145)
const SUN_DIR := Vector3(-0.65, 0.60, 0.35)
var beat_time := 0.0
var look: Look
var story: Story
var start := Vector3.ZERO
var _lamp := 0.0
var _boat_y := -0.12
var _boat_o: OmniLight3D
var _sun: DirectionalLight3D
var _grass: Array[MultiMeshInstance3D] = []
var _beam: Node3D
var _beam_m: ShaderMaterial
var _lens: StandardMaterial3D
var _lens_l: OmniLight3D
var _lift: Area3D
var boat: Node3D
var _boat_l: MeshInstance3D
var _sails: Node3D
var _spin := 0.0
var player: Nilo
var fast := false     ## Tests ueberspringen die Zwischensequenzen

func _ready() -> void:
	Game.level = self; _sun = $Sonne; look = Look.new(); add_child(look); look.setup($Umgebung, _sun)
	fast = "--fast" in OS.get_cmdline_user_args()
	add_child(Hud.new()); player = $Nilo; start = player.position; var cam := CamRig.new(); cam.target = player; add_child(cam); cam.snap(0.0)
	_sails = find_child("sails", true, false); boat = $Boot; _setup_tower(); _setup_boat(); _plant(); set_quality(Game.quality); story = Story.new(); add_child(story); story.setup(self)
	($Klingel as DeskBell).rung.connect(_bridge); ($Bommel as Bommel).beaten.connect(_boss_down)
	if fast: Game.state = Game.State.PLAY; cam.make_current(); Game.hud.iris_in(0.1); Sfx.music("world")
	else: story.title()

func set_quality(q: int) -> void:
	look.quality(q); var pc := Look.plus(); q = mini(q, 2)
	for g in _grass: g.multimesh.visible_instance_count = int(g.multimesh.instance_count * [0.35, 0.65, 1.0][q]); g.visibility_range_end = [22.0, 34.0, 46.0][q] * (1.7 if pc else 1.0); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if pc and q > 1 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(dt: float) -> void:
	beat_time += dt; _spin += dt * 0.55
	if _sails: _sails.rotation.z = _spin
	if _beam: _beam.rotation.y = beat_time * 0.45; _beam_m.set_shader_parameter("power", _lamp * look.beam)
	if boat: boat.position.y = _boat_y + sin(beat_time * 0.9) * 0.08; boat.rotation.z = sin(beat_time * 0.7) * 0.05
	if Game.state == Game.State.PLAY and player: Sfx.intensity(Vector2(player.velocity.x, player.velocity.z).length() > 2.5)

# ---------------------------------------------------------------- Aufbau
func _beam_mesh(r0: float, r1: float, l: float) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.bottom_radius = r1; c.top_radius = r0; c.height = l; c.cap_top = false; c.cap_bottom = false; c.radial_segments = 28; c.rings = 1; m.mesh = c; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 200; return m
func _setup_tower() -> void:
	var g := $Turm.find_child("lens", true, false) as MeshInstance3D; _lens = (load("res://assets/materials/m_glass.tres") as StandardMaterial3D).duplicate(); g.material_override = _lens; _beam = Node3D.new(); _beam.position = TOWER + Vector3(0, 26.7, 0); add_child(_beam); _beam_m = ShaderMaterial.new(); _beam_m.shader = load("res://shaders/beam.gdshader"); _beam_m.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); _beam_m.set_shader_parameter("power", 0.0)
	for i in 2: var b := _beam_mesh(0.7, 7.5, 95.0); b.rotation.x = -PI / 2 if i == 0 else PI / 2; b.position.z = (47.5 + 0.8) * (1 if i == 0 else -1); b.material_override = _beam_m; _beam.add_child(b)
	_lens_l = OmniLight3D.new(); _lens_l.omni_range = 22; _lens_l.light_color = Color(1, 0.68, 0.34); _lens_l.light_energy = 0; _beam.add_child(_lens_l); _beam.visible = false
func light(power: float, sec: float) -> void:
	_beam.visible = true; var t := create_tween().set_parallel(); t.tween_property(self, "_lamp", power, sec); t.tween_property(_lens, "emission_energy_multiplier", 0.02 + power * 2.2, sec); t.tween_property(_lens_l, "light_energy", power * 3.2, sec); t.chain().tween_callback(func() -> void: _beam.visible = _lamp > 0.001)
func _setup_boat() -> void:
	_boat_l = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(8, 8); _boat_l.mesh = q; var m: StandardMaterial3D = Fx._mat("p_glow", true); m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.albedo_color = Color(0, 0, 0); m.disable_fog = true; m.no_depth_test = true; _boat_l.material_override = m; _boat_l.position = Vector3(0, 2.05, 0.86); boat.add_child(_boat_l); _boat_o = OmniLight3D.new(); _boat_o.position = Vector3(0, 1.9, 0.6); _boat_o.omni_range = 5.0; _boat_o.light_color = Color(1.0, 0.62, 0.30); _boat_o.light_energy = 0.0; boat.add_child(_boat_o)

## Gras und Blumen direkt auf die Grasflaechen der Inselmeshes streuen (deterministisch).
func _plant() -> void:
	var tuft := _first_mesh(Ent.glb("tuft")); var flower := _first_mesh(Ent.glb("flower")); var gm := ShaderMaterial.new(); gm.shader = load("res://shaders/grass.gdshader"); var rng := RandomNumberGenerator.new(); rng.seed = 7; gm.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); var dens := 17.0 if Look.plus() else 8.5
	for isl in $Inseln.get_children():
		var mi := isl.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D; var ar := mi.mesh.surface_get_arrays(0); var v: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]; var n: PackedVector3Array = ar[Mesh.ARRAY_NORMAL]; var c: PackedColorArray = ar[Mesh.ARRAY_COLOR]; var ix: PackedInt32Array = ar[Mesh.ARRAY_INDEX]; var cells: Dictionary = {}; var fl: Array[Transform3D] = []; var o := (isl as Node3D).position
		for t in range(0, ix.size(), 3):
			var a := ix[t]; var b := ix[t + 1]; var d := ix[t + 2]
			if n[a].y + n[b].y + n[d].y < 2.55 or v[a].y < -0.6: continue
			var ca := c[a]; if ca.g + ca.b > 0.5 and c[b].g + c[b].b > 0.5: continue
			var want := (v[b] - v[a]).cross(v[d] - v[a]).length() * 0.5 * dens; var k := int(want) + (1 if rng.randf() < fposmod(want, 1.0) else 0)
			for i in k:
				var r1 := sqrt(rng.randf()); var r2 := rng.randf(); var wa := 1.0 - r1; var wb := r1 * (1.0 - r2); var wc := r1 * r2; var col := ca * wa + c[b] * wb + c[d] * wc; if col.g + col.b > rng.randf_range(0.2, 0.6): continue
				var p := v[a] * wa + v[b] * wb + v[d] * wc; var s := rng.randf_range(0.7, 1.25); var x := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.8, 1.2), s)), p - Vector3.UP * 0.02); var key := Vector2i(floori(p.x / 9.0), floori(p.z / 9.0))
				if not cells.has(key): cells[key] = []
				cells[key].append(x); if rng.randf() < 0.12 / dens: fl.append(x)
		for key: Vector2i in cells: var g := _multi(tuft, cells[key], o, gm, rng); add_child(g); _grass.append(g)
		if fl.size() > 0: var f := _multi(flower, fl, o, null, rng); f.visibility_range_end = 40; add_child(f)
func _first_mesh(s: Node) -> Mesh: var m: Mesh = (s.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh; s.free(); return m
func _multi(mesh: Mesh, xf: Array, o: Vector3, mat: Material, rng: RandomNumberGenerator) -> MultiMeshInstance3D:
	xf.shuffle(); var ce := Vector3.ZERO
	for x: Transform3D in xf: ce += x.origin / xf.size()
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = mesh; mm.instance_count = xf.size()
	for i in xf.size(): var x: Transform3D = xf[i]; x.origin -= ce; mm.set_instance_transform(i, x); mm.set_instance_custom_data(i, Color(rng.randf() * 0.7 + 0.3 * sin(x.origin.x * 0.5), 0, 0, 0))
	var m := MultiMeshInstance3D.new(); m.multimesh = mm; m.position = o + ce; m.material_override = mat; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; return m

# ---------------------------------------------------------------- Handlung
var ended := false
func collect_item(i: int, mesh: Node3D) -> void: story.collect_item(i, mesh)
func _bridge() -> void:
	var a := find_children("Bruecke*", "", true, false); for i in a.size(): (a[i] as ButtonPlatform).show_up((0.35 if fast else 0.7) + i * 0.24)
	if not fast: story.bridge()
func _boss_down() -> void:
	if fast: make_lift(); Sfx.music("world", 2.0)
	else: story.boss_down()
func make_lift() -> void:
	if _lift: return
	_lift = Area3D.new(); _lift.collision_layer = 0; _lift.collision_mask = 2; _lift.position = TOWER + Vector3(0, 0, 7.4); add_child(_lift); Ent.cyl(_lift, 1.5, 26.0, 13.0); var b := _beam_mesh(1.4, 1.4, 27.0); b.position.y = 13.5; var m := _beam_m.duplicate() as ShaderMaterial; m.set_shader_parameter("power", 0.55); m.set_shader_parameter("scroll", 0.5); m.set_shader_parameter("along", 0.6); b.material_override = m; _lift.add_child(b); Sfx.play("appear"); _lift.body_entered.connect(func(n: Node3D) -> void: if n is Nilo and n.st != Nilo.S.LIFT and not story.ending_started and not ended: n.st = Nilo.S.LIFT; n.play("hover"); Sfx.play("whoosh"))
func _physics_process(dt: float) -> void:
	if player and player.st == Nilo.S.LIFT and not ended:
		var c := _lift.position; player.velocity.x += (c.x - player.global_position.x) * dt * 14.0; player.velocity.z += (c.z - player.global_position.z) * dt * 14.0
		if player.global_position.y > TOWER.y + 25.5:
			player.st = Nilo.S.LOCK; _lift.set_deferred("monitoring", false)
			if fast: ended = true; player.set_physics_process(false)
			else: story.ending()

# ---------------------------------------------------------------- Requisiten
func boat_at(pos: Vector3, yaw: float) -> void: _boat_y = pos.y; boat.position = pos; boat.rotation.y = yaw
func lantern(k: float, glow := 1.0) -> void: (_boat_l.material_override as StandardMaterial3D).albedo_color = Color(1.0, 0.54, 0.19) * k * glow; _boat_o.light_energy = k * 1.6
## Der Lichtkegel streicht einmal ueber das Boot
func sweep(pos: Vector3, sec: float) -> void:
	var o := OmniLight3D.new(); o.position = pos; o.omni_range = 13; o.light_color = Color(1, 0.80, 0.52); o.light_energy = 0.0; add_child(o); var t := create_tween(); t.tween_property(o, "light_energy", 5.0, sec * 0.45).set_trans(Tween.TRANS_SINE); t.tween_property(o, "light_energy", 1.5, sec); t.tween_interval(3.0); t.tween_callback(o.queue_free)
func seat(pos: Vector3, yaw: float) -> Node3D:
	var m := MeshInstance3D.new(); m.mesh = _first_mesh(Ent.glb("crate")); var b := m.mesh.get_aabb(); var k := 0.40 / b.size.y; m.scale = Vector3(k * 1.3, k, k * 0.95); m.position = pos + Vector3.UP * (-b.position.y * k); m.rotation.y = yaw; add_child(m); return m
