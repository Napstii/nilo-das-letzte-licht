class_name Tonring
extends Node3D
## Ein Ton aus einem der Schalltrichter. Er fliegt auf Nilo zu und kommt genau auf einem Schlag an. Golden ist er reif: Wer dann hupt, wirft ihn zurueck in
## den Trichter. Zu frueh gehupt, und er fliegt weiter. Auf den letzten Metern fliegt er geradeaus, man kann ihm also auch ausweichen.
enum Z { FLUG, GERADE, ZURUECK, WEG }
const R := 1.85
const FENSTER := 0.38                  ## so viele Sekunden vor der Ankunft darf man hupen
const SPAET := 0.14                    ## und so viele danach noch
const NAH := 6.5                       ## weiter weg trifft der Huplaut ihn nicht hart genug
const WEG_ := 12.0
signal zurueck(r: Tonring)
var horn := 0
var ziel_horn := Vector3.ZERO          ## Mitte vom Trichter, aus dem er kam
var rest := 2.0                        ## Sekunden bis zur Ankunft
var farbe := Color(0.78, 0.22, 0.95)
var z := Z.FLUG
var v := Vector3.ZERO
var _mt: ShaderMaterial
var _n: MeshInstance3D
var _alter := 0.0
var _reif := 0.0
var _wackel := 0.0
var _hat := false
var _start := 0.0
var _spur: CPUParticles3D
static var _netz: TorusMesh
static var _gut := -99                 ## wann zuletzt einer zurueckflog: Wer einen trifft, wird fuer den dahinter nicht bestraft
static func netz() -> TorusMesh:
	if _netz == null: _netz = TorusMesh.new(); _netz.inner_radius = R - 0.34; _netz.outer_radius = R + 0.34; _netz.rings = 44; _netz.ring_segments = 14
	return _netz
static func stoff(f: Color) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/tonring.gdshader"); m.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); m.set_shader_parameter("farbe", f); return m

func _ready() -> void:
	add_to_group("hupbar"); _start = rest
	_n = MeshInstance3D.new(); _n.mesh = netz(); _mt = stoff(farbe); _n.material_override = _mt; _n.rotation.x = PI * 0.5; _n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_n)
	_spur = CPUParticles3D.new(); _spur.amount = 26 if Look.plus() else 14; _spur.lifetime = 0.8; _spur.local_coords = false; _spur.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING; _spur.emission_ring_axis = Vector3.BACK; _spur.emission_ring_radius = R; _spur.emission_ring_inner_radius = R - 0.2; _spur.emission_ring_height = 0.1; _spur.gravity = Vector3.UP * 1.2; _spur.spread = 180.0; _spur.initial_velocity_max = 0.5; _spur.scale_amount_min = 0.5; _spur.scale_amount_max = 1.3
	var q := QuadMesh.new(); q.size = Vector2.ONE * 0.20; q.material = Fx._mat("p_blase", false); _spur.mesh = q; _spur.color = Color(0.9, 0.95, 1.0, 0.8); add_child(_spur); _richte(Game.player.schwimm.mitte() - global_position); scale = Vector3.ONE * 0.5
func mitte() -> Vector3: return global_position
func _richte(d: Vector3) -> void:
	if d.length() > 0.1: basis = Basis.looking_at(d.normalized(), Vector3.UP if absf(d.normalized().y) < 0.97 else Vector3.RIGHT).scaled(scale)
func reif() -> bool: return rest <= FENSTER and z in [Z.FLUG, Z.GERADE]
func _physics_process(dt: float) -> void:
	var p := Game.player; _alter += dt; _wackel = maxf(0.0, _wackel - dt * 2.2); var g := lerpf(0.5, 1.0, smoothstep(0.0, 0.35, _alter)) * (1.0 + 0.16 * sin(_alter * 42.0) * _wackel)
	match z:
		Z.FLUG:
			rest -= dt; var m := p.schwimm.mitte() + p.velocity * minf(maxf(rest, 0.0), 0.35) * 0.55; var d := m - global_position
			v = d / maxf(rest, 0.05); global_position += v * dt; _richte(d)
			if rest <= 0.5: z = Z.GERADE
		Z.GERADE:
			rest -= dt; global_position += v * dt
			if rest < 0.16 and rest > -0.25 and not _hat and global_position.distance_to(p.schwimm.mitte()) < 1.55 and Game.state == Game.State.PLAY and p.inv <= 0.0:
				_hat = true; p.hurt(global_position - v.normalized() * 2.0, 9.0); _platz()
			elif rest < -0.9: _platz()
		Z.ZURUECK:
			rest -= dt; var d := ziel_horn - global_position; global_position += d * minf(1.0, dt / maxf(rest, dt)); _richte(d); g *= lerpf(1.15, 0.8, clampf(1.0 - rest / 0.5, 0.0, 1.0))
			if rest <= 0.0: z = Z.WEG; zurueck.emit(self); queue_free()
	scale = Vector3.ONE * g; _reif = move_toward(_reif, 1.0 if reif() or z == Z.ZURUECK else 0.0, dt * 12.0)
func _process(dt: float) -> void: _weg += dt * (1.0 if z != Z.ZURUECK else -2.0); _mt.set_shader_parameter("weg", _weg); _mt.set_shader_parameter("reif", _reif)
var _weg := 0.0
## Der Huplaut kommt bei ihm an. d: so weit war er weg; gehupt wurde also d / TEMPO frueher
func hupe(_von: Vector3, d: float) -> void:
	if not z in [Z.FLUG, Z.GERADE]: return
	var da := rest + d / Blubberhupe.TEMPO
	if da > FENSTER or da < -SPAET or d > NAH:
		_wackel = 1.0; Sfx.at("ton_frueh", global_position, -6, 0.05)
		if da > FENSTER and d < WEG_ and Engine.get_physics_frames() - _gut > 30: Game.kalt["hupe"] = maxf(float(Game.kalt.get("hupe", 0.0)), 1.5)      # auf gut Glueck draufloshupen hilft nicht: Die Hupe verschluckt sich
		return
	_gut = Engine.get_physics_frames(); z = Z.ZURUECK; rest = 0.5; _hat = true; remove_from_group("hupbar"); Game.kalt["hupe"] = 0.0; Sfx.at("ton_zurueck", global_position, 2, 0.02); Fx.burst("glow", global_position, 1.0); Fx.hitstop(0.05); Game.cam.shake(0.22); Game.buzz(60, 0.9)
func _platz() -> void: z = Z.WEG; remove_from_group("hupbar"); Fx.burst("blubber", global_position, 1.6); Sfx.at("blubb", global_position, -6, 0.1); queue_free()
func weg() -> void:
	if z != Z.WEG: _platz()
