class_name Nachtschirm
extends Node3D
## Vierter Aufsatz: Der Schirm springt auf, und im Umkreis von neun Metern um Nilo ist sechs Sekunden lang Nacht. Noch ein Druck klappt ihn zu.
const DAUER := 6.0
var p: Nilo
var offen := false
var rest := 0.0
var _k := 0.0                           ## 0 = zu, 1 = ganz offen
var _v := 0.0
var _m: Node3D
var _dunkel: MeshInstance3D
var _sterne: MeshInstance3D
var _nick := Vector2.ZERO               ## der Schirm haengt der Bewegung etwas nach
var _tick := 9
func _init(n: Nilo) -> void: p = n
func _ready() -> void:
	_m = Ent.glb("nachtschirm"); _m.visible = false; _m.position = Vector3(0.0, 1.72, -0.30); p.visual.add_child(_m)
	_dunkel = _kugel("nachtfeld", 6); _sterne = _kugel("nachtsterne", 7)
func _kugel(sh: String, prio: int) -> MeshInstance3D:
	var o := MeshInstance3D.new(); var k := SphereMesh.new(); k.radius = 1.0; k.height = 2.0; k.radial_segments = 48; k.rings = 24; o.mesh = k; var w := ShaderMaterial.new(); w.shader = load("res://shaders/%s.gdshader" % sh); w.render_priority = prio; o.material_override = w; o.visible = false; o.top_level = true
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; o.extra_cull_margin = 2.0; add_child(o); return o
func los() -> void:
	if offen: zu(); return
	offen = true; rest = DAUER; _tick = 9; _v = 0.0; Game.kalt["schirm"] = 0.0; Sfx.play("schirm_auf", -2, 0.03); p.n0l1.spiel("druck", 0.04); Game.buzz(30, 0.5); Fx.burst("glow", p.global_position + Vector3.UP * 2.4, 0.8)
	if p.st == Nilo.S.NORMAL and p.is_on_floor(): p.act("schuss", 0.03); p._anim_hold = 0.18
func zu() -> void:
	if not offen: return
	offen = false; Game.kalt["schirm"] = float(Aufsaetze.LISTE.schirm.kalt); Sfx.play("schirm_zu", -4, 0.03); Game.buzz(18, 0.35)
func _physics_process(dt: float) -> void:
	if offen and Game.state == Game.State.PLAY:
		rest -= dt; var n := ceili(rest); if n < _tick: _tick = n; if n <= 2 and n > 0: Sfx.play("tick", -9, 0.0, 0.8)
		if rest <= 0.0 or p._dead or Game.aufsatz != "schirm": zu()
	if offen: _v += ((1.0 - _k) * 190.0 - _v * 15.0) * dt; _k = maxf(0.0, _k + _v * dt)      # springt auf und wippt nach
	else: _v = 0.0; _k = move_toward(_k, 0.0, dt * 5.0)
	Nacht.mitte = p.global_position + Vector3.UP * 1.0; Nacht.r = Nacht.WEIT * clampf(_k, 0.0, 1.0); if _k < 0.02: Nacht.r = 0.0
	RenderingServer.global_shader_parameter_set("nacht", Vector4(Nacht.mitte.x, Nacht.mitte.y, Nacht.mitte.z, Nacht.r))
func _process(dt: float) -> void:
	var da := _k > 0.02; _m.visible = da; _dunkel.visible = da; _sterne.visible = da; if p.n0l1: p.n0l1.schirm_offen(da)
	if not da: return
	var l := p.visual.global_basis.orthonormalized().inverse() * p.velocity; _nick = _nick.lerp(Vector2(clampf(-l.z * 0.022, -0.2, 0.2), clampf(l.x * 0.022, -0.2, 0.2)), 1.0 - exp(-dt * 7.0)); var q := clampf(_k, 0.0, 1.25)
	var zittern := sin(rest * 46.0) * 0.05 if offen and rest < 0.8 else 0.0      # kurz bevor er zuklappt, flattert er
	_m.scale = Vector3(0.10 + 0.90 * q, 1.12 - 0.12 * q, 0.10 + 0.90 * q) * 0.66; _m.rotation = Vector3(_nick.x - 0.10, 0.0, _nick.y + zittern); _m.position.y = 1.72 + 0.03 * sin(rest * 2.2)
	var o := p.get_global_transform_interpolated().origin + Vector3.UP; for w: MeshInstance3D in [_dunkel, _sterne]: w.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * maxf(0.05, Nacht.r * 1.02)), o)
## Zwischenszene, Tod, Weltwechsel: weg damit
func einpacken() -> void:
	offen = false; rest = 0.0; _k = 0.0; _v = 0.0; Nacht.r = 0.0; RenderingServer.global_shader_parameter_set("nacht", Vector4(0, -500, 0, 0)); if _m: _m.visible = false; _dunkel.visible = false; _sterne.visible = false
