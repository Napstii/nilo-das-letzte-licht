class_name ButtonPlatform
extends AnimatableBody3D
## Riesenknopf als Trittflaeche. group_id >= 0: im Takt sichtbar; sonst bei Bedarf per show_up().

@export var beat := -1            ## -1 = dauerhaft, 0/1 = Wechseltakt
@export var hidden_until := false ## erscheint erst durch die Tischklingel
@export var gross := 1.0
@export var model := ""            ## statt des Knopfs, z. B. eine Spielkarte
@export var masse := Vector3.ZERO  ## ... dann mit eckiger Trittflaeche
const HALF := 2.4
var _m: Node3D
var _c: CollisionShape3D
var _k := 1.0
var _on := true
var _sink := 0.0

func _ready() -> void:
	sync_to_physics = false; collision_layer = 1; _m = Ent.glb(model if model != "" else ("button_red" if beat != 1 else "button_blue"))
	for b: Node in _m.find_children("*", "StaticBody3D", true, false): b.free()
	add_child(_m); if masse == Vector3.ZERO: _c = Ent.cyl(self, 1.42 * gross, 0.3, -0.13); _m.rotation.y = position.x
	else: _c = Ent.box(self, masse * gross, Vector3(0, -masse.y * 0.5, 0))
	if hidden_until: _on = false; _k = 0.0; _apply()

func weg() -> void: hidden_until = true; _on = false
func show_up(delay: float) -> void: await get_tree().create_timer(delay).timeout; hidden_until = false; _on = true; Sfx.at("appear", global_position, -3); Fx.burst("spark", global_position)
func _physics_process(dt: float) -> void:
	if beat >= 0 and not hidden_until:
		var t := fmod(Game.level.beat_time, HALF * 2.0); var on := (t < HALF) == (beat == 0); var left := HALF - fmod(t, HALF)
		if on != _on: _on = on; if on: Sfx.at("ui", global_position, -14)
		if _on and left < 0.55: _m.position.x = sin(Game.level.beat_time * 60.0) * 0.03
		else: _m.position.x = 0
	_k = move_toward(_k, 1.0 if _on else 0.0, dt * 5.5); _apply()
	var p := Game.player; var stand := p != null and p.is_on_floor() and Vector2(p.global_position.x - global_position.x, p.global_position.z - global_position.z).length() < 1.5 * gross and absf(p.global_position.y - global_position.y) < 0.4
	_sink = lerpf(_sink, -0.10 if stand else 0.0, dt * 8.0); _m.position.y = _sink
func _apply() -> void: var s := maxf(0.001, _k * (1.0 + 0.25 * sin(_k * PI)) * gross); _m.scale = Vector3(s, s, s); _m.visible = _k > 0.02; _c.disabled = _k < 0.5
