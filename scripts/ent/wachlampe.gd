class_name Wachlampe
extends StaticBody3D
## Stehlampe, mit der sich Daunela wach haelt. Nacht dicht daneben macht sie eine Weile aus.
signal geaendert
const NAH := 4.4                       ## so nah muss Nilo mit dem offenen Schirm sein
var dauer := 18.0                      ## so lange bleibt sie aus
var haelt := false                     ## schlaeft die Koenigin, geht keine wieder an
var wandert := Callable()              ## Zeit -> Ort; die Lampe huepft dann dort entlang
var an := false
var _aus := 0.0
var _dunkel := 0.0
var _m: Node3D
var _birne: MeshInstance3D
var _licht: OmniLight3D
var _fleck: MeshInstance3D
var _fm: StandardMaterial3D
var _schwarz: StandardMaterial3D
var _form: CollisionShape3D
var _t := 0.0
var _fall := 1.0
func _ready() -> void:
	collision_layer = 1; add_to_group("glatt"); add_to_group("duenn"); _m = Ent.glb("wachlampe"); add_child(_m); _birne = _m.find_child("birne", true, false); _form = Ent.cyl(self, 0.34, 2.9, 1.45)
	_licht = OmniLight3D.new(); _licht.light_color = Color(1.0, 0.80, 0.48); _licht.omni_range = 8.0; _licht.position.y = 2.1; _licht.light_energy = 0.0; add_child(_licht)
	_fleck = MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(2, 2); _fleck.mesh = q; _fm = StandardMaterial3D.new(); _fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; _fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _fm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; _fm.albedo_texture = load("res://assets/textures/p_glow.png"); _fm.albedo_color = Color(1.0, 0.72, 0.3, 0.0); _fleck.material_override = _fm; _fleck.scale = Vector3.ONE * NAH; _fleck.position.y = 0.09; _fleck.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_fleck)
	_schwarz = StandardMaterial3D.new(); _schwarz.albedo_color = Color(0.30, 0.30, 0.34); _schwarz.roughness = 0.25
	_zeig(); _m.position.y = 15.0; _fall = 0.0
func _zeig() -> void: _birne.material_override = null if an else _schwarz
func schalte(ja: bool) -> void:
	if an == ja: return
	an = ja; _dunkel = 0.0; _zeig(); _aus = 0.0 if ja else dauer; Sfx.at("switch", global_position + Vector3.UP * 2.0, -2, 0.04, 1.0 if ja else 0.75); _m.scale = Vector3(1.12, 0.86, 1.12)
	if ja: Fx.burst("glow", global_position + Vector3.UP * 2.6, 0.8)
	geaendert.emit()
func _physics_process(dt: float) -> void:
	_t += dt; var p := Game.player
	if _fall < 1.0:
		_fall = minf(1.0, _fall + dt / 0.65); _m.position.y = 15.0 * (1.0 - _fall * _fall)
		if _fall >= 1.0: _m.scale = Vector3(1.25, 0.7, 1.25); Fx.burst("daunen", global_position + Vector3.UP * 0.3, 0.8); Sfx.at("land", global_position, 0, 0.05, 0.8); schalte(true)
		elif p and Game.state == Game.State.PLAY and _fall > 0.8 and Vector2(p.global_position.x - global_position.x, p.global_position.z - global_position.z).length() < 1.0 and p.global_position.y < global_position.y + 3.0: p.hurt(global_position)
		return
	if wandert.is_valid() and not haelt: var o: Vector3 = wandert.call(); var h := absf(sin(_t * 4.4)); global_position = o; _m.position.y = h * 0.5; _m.rotation.z = sin(_t * 4.4) * 0.07
	else: _m.position.y = move_toward(_m.position.y, 0.0, dt * 4.0); _m.rotation.z = lerpf(_m.rotation.z, 0.0, 1.0 - exp(-dt * 8.0))
	_form.disabled = wandert.is_valid()
	if an and p and p.schirm.offen and Nacht.r > 6.0 and p.global_position.distance_to(global_position) < NAH:
		_dunkel += dt
		if _dunkel > 0.35: schalte(false)
	else: _dunkel = 0.0
	if not an and not haelt:
		_aus -= dt; if _aus <= 0.0: schalte(true)
func _process(dt: float) -> void:
	_m.scale = _m.scale.lerp(Vector3.ONE, 1.0 - exp(-dt * 10.0)); var z := 1.0 if an else 0.0
	if an and _dunkel > 0.0: z = 0.45
	if not an and _aus < 3.0 and not haelt and _fall >= 1.0: z = 0.30 * (0.5 + 0.5 * sin(_t * 9.0)); _birne.material_override = null if sin(_t * 9.0) > 0.2 else _schwarz      # gleich geht sie wieder an
	_licht.light_energy = lerpf(_licht.light_energy, 2.6 * z, 1.0 - exp(-dt * 14.0)); _fm.albedo_color.a = lerpf(_fm.albedo_color.a, 0.55 * z, 1.0 - exp(-dt * 14.0)); _fleck.visible = _fm.albedo_color.a > 0.01
