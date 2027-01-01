class_name Zeitknopf
extends Node3D
## Dritter Aufsatz: haelt an, was der Kreis zeigt. Immer nur eins auf einmal. Noch ein Druck laesst es sofort wieder laufen, und je kuerzer es stand, desto schneller ist der Knopf wieder bereit.
var p: Nilo
var vor: Standbild
var jetzt: Standbild
var _mk := 0.0
var _marke: MeshInstance3D
var _welle: MeshInstance3D
var _w := 9.0
func _init(n: Nilo) -> void: p = n
func _ready() -> void:
	top_level = true; _marke = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.6, 1.6); _marke.mesh = q; var m := ShaderMaterial.new(); m.shader = load("res://shaders/marke.gdshader"); m.set_shader_parameter("farbe", Color(1.0, 0.36, 0.42)); m.render_priority = 5; _marke.material_override = m; _marke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _marke.visible = false; _marke.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; _marke.extra_cull_margin = 4.0; add_child(_marke)
	_welle = MeshInstance3D.new(); var k := SphereMesh.new(); k.radius = 1.0; k.height = 2.0; k.radial_segments = 32; k.rings = 16; _welle.mesh = k; var w := ShaderMaterial.new(); w.shader = load("res://shaders/zeitwelle.gdshader"); _welle.material_override = w; _welle.visible = false; _welle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _welle.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(_welle)
func an() -> bool: return Game.aufsatz == "zeit" and p.n0l1 != null
## Was die Kamera am ehesten in der Mitte hat; wohin Nilo schaut und der Stick zeigt, zaehlt mit
func suche() -> Standbild:
	var a := p.global_position + Vector3.UP * 0.9; var c := Game.cam; var f := p.facing() * 0.7; if c: var k := -c.global_basis.z; f += Vector3(k.x, 0, k.z).normalized()
	var i := Game.move_input(); if i.length() > 0.3 and c: f += (Basis(Vector3.UP, c.yaw) * Vector3(i.x, 0, i.y)).normalized() * 0.6
	f = f.normalized(); var best: Standbild = null; var wert := 1e9; var nass := p.st == Nilo.S.SWIM; if nass: f = p.schwimm.blick()      # unter Wasser zaehlt auch, ob er hinauf oder hinunter schaut
	for s: Standbild in get_tree().get_nodes_in_group("anhaltbar"):
		var d := s.global_position - a; var l := d.length(); if l > s.weit or not s.bereit(): continue
		var fl := Vector2(d.x, d.z); var g := d.normalized().dot(f) if nass else 1.0 if fl.length() < 1.6 else fl.normalized().dot(Vector2(f.x, f.z)); if g < 0.35: continue
		var w := l * (1.0 + 3.4 * (1.0 - g)); if w >= wert: continue
		var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, s.global_position, 1)); if h and h.collider != s._wer and not s._wer.is_ancestor_of(h.collider) and h.position.distance_to(s.global_position) > s.dicke + 0.4: continue
		best = s; wert = w
	return best
func haelt() -> bool: return is_instance_valid(jetzt) and jetzt.steht
var _lang := 0.0                       ## so lange steht es schon
var _hielt := false
func _wieder() -> void: _hielt = false; Game.kalt["zeit"] = maxf(0.25, float(Aufsaetze.LISTE.zeit.kalt) * clampf(_lang / Standbild.DAUER, 0.0, 1.0)); jetzt = null
func los() -> void:
	if haelt(): Sfx.at("zeit_weiter", jetzt.global_position, -3, 0.03); p.n0l1.schuss(); Game.buzz(20, 0.4); jetzt.frei(); _wieder(); return
	var z := suche(); p.n0l1.schuss(); Game.buzz(30, 0.6); if p.st == Nilo.S.NORMAL and p.is_on_floor(): p.act("schuss", 0.03); p._anim_hold = 0.22
	if z == null: Game.kalt["zeit"] = 0.8; Sfx.play("leer", -5); p.n0l1.spiel("nein", 0.08); return
	jetzt = z; _lang = 0.0; _hielt = true; Game.kalt["zeit"] = 0.0; z.halt(); Sfx.play("zeit_an", -2, 0.03); Game.cam.shake(0.08); Fx.hitstop(0.05); _w = 0.0; _welle.global_position = p.n0l1.muendung()
func _physics_process(dt: float) -> void:
	if _hielt: if haelt(): _lang += dt if Game.state == Game.State.PLAY else 0.0
	if _hielt and not haelt(): _wieder()
	var zeigen := an() and not haelt() and Game.state == Game.State.PLAY and not p._dead and float(Game.kalt.get("zeit", 0.0)) <= 0.0; if zeigen and Engine.get_physics_frames() % 3 == 0: vor = suche()
	if not zeigen or not is_instance_valid(vor): vor = null
	_mk = move_toward(_mk, 1.0 if vor else 0.0, dt * 8.0); _marke.visible = _mk > 0.01; if vor: _marke.global_position = vor.global_position
	if _marke.visible: (_marke.material_override as ShaderMaterial).set_shader_parameter("an", _mk)
	_w += dt; _welle.visible = _w < 0.45; if _welle.visible: var k := _w / 0.45; _welle.scale = Vector3.ONE * (0.3 + 9.0 * k * (2.0 - k)); (_welle.material_override as ShaderMaterial).set_shader_parameter("k", k)
## Zurueckgesetzt oder Welt gewechselt
func einpacken() -> void:
	vor = null; if is_instance_valid(jetzt): jetzt.frei()
	_hielt = false; jetzt = null
