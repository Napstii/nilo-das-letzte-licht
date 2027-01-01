class_name Licht
extends Area3D
## Ein Birnchen der grossen Lichterkette. Mit quelle bleibt es versteckt, bis die zugehoerige Aufgabe erledigt ist.

@export var id := ""
@export var quelle := ""
@export var tuer := Vector3.INF     ## haengt es in einem Traumzimmer, zeigen Karte und Funke auf die Tuer davor
var da := true
func ort() -> Vector3: return tuer if tuer != Vector3.INF else global_position
var _m: Node3D
var _t := 0.0
var _glow: MeshInstance3D
var _alt := false                  ## schon gefunden: nur noch ein blasser Umriss

func _ready() -> void:
	collision_layer = 0; collision_mask = 2; Ent.sphere(self, 0.95); add_to_group("lichter"); body_entered.connect(_got); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; _t = position.x
	_m = Ent.glb("birnchen"); _m.scale = Vector3.ONE * 1.25; add_child(_m); _alt = Game.has_light(Game.world, id)
	if _alt:
		var g := StandardMaterial3D.new(); g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; g.albedo_color = Color(0.70, 0.86, 1.0, 0.26); g.roughness = 0.2; g.rim_enabled = true; for x: MeshInstance3D in _m.find_children("*", "MeshInstance3D", true, false): x.material_override = g; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else:
		_glow = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(3.4, 3.4); _glow.mesh = q; var mt: StandardMaterial3D = Fx._mat("p_glow", true); mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; mt.albedo_color = Color(1.0, 0.70, 0.28, 0.62); _glow.material_override = mt; _glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_glow)
		if Look.plus(): var o := OmniLight3D.new(); o.light_color = Color(1.0, 0.72, 0.36); o.light_energy = 1.5; o.omni_range = 5.0; o.distance_fade_enabled = true; o.distance_fade_begin = 30.0; add_child(o)
	if quelle != "" and not Game.erledigt(Game.world, id): da = false; visible = false; set_deferred("monitoring", false)

func _process(dt: float) -> void:
	if not visible or Game.player == null: return
	var d := global_position.distance_to(Game.player.global_position); if d > 90.0: return
	if da and monitoring and d < 1.9 and Game.state == Game.State.PLAY and get_overlapping_bodies().has(Game.player): _got(Game.player); return      # stand er schon da, als es erschien, meldet sich die Flaeche nicht von selbst
	_t += dt; _m.rotation.y = _t * 1.5; _m.rotation.z = 0.14 * sin(_t * 1.3); _m.position.y = 0.12 * sin(_t * 1.9)
	if _glow: _glow.scale = Vector3.ONE * (1.0 + 0.10 * sin(_t * 3.1)); if d < 45.0 and fmod(_t, 0.9) < dt: Fx.burst("glow", global_position, 0.7)
## Aufgabe geschafft: Birnchen ploppt auf
func erscheine() -> void:
	if da or _alt: return
	da = true; visible = true; _m.scale = Vector3.ONE * 0.01; create_tween().tween_property(_m, "scale", Vector3.ONE * 1.25, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Sfx.play("appear", -2); Fx.burst("spark", global_position, 1.5); Fx.burst("glow", global_position, 1.5); set_deferred("monitoring", true); Game.level.story.zeig(global_position, 2.0, "funke", self)
func _got(b: Node3D) -> void:
	if not b is Nilo or not da or Game.state != Game.State.PLAY or b._dead: return
	if _alt: Sfx.play("coin", -10, 0.0, 0.6); return
	da = false; set_deferred("monitoring", false); remove_from_group("lichter"); var at := _m.global_transform; remove_child(_m); Game.level.add_child(_m); _m.global_transform = at; Game.level.licht_gefunden(self, _m); queue_free()
