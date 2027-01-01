class_name Nachtplatte
extends AnimatableBody3D
## Sternplatte: nur fest, wenn es unter dem Nachtschirm dunkel ist. Sonnenplatte ("tag"): nur fest, solange dort Licht ist. Sonst sieht man bloss ihre Naht.
@export var art := "stern"
@export var gross := 1.0
@export var travel := Vector3.ZERO
@export var period := 6.0
@export var phase := 0.0
@export var gruppe_an := true            ## der Bosskampf schaltet seine Stufen selbst frei
var _m: Node3D
var _naht: Node3D
var _c: CollisionShape3D
var _k := 0.0
var _an := false
var _o := Vector3.ZERO
var _t := 0.0
var bahn := Callable()                  ## wer sie wandern laesst, gibt hier Zeit -> Ort an
func _ready() -> void:
	add_to_group("nachtplatten"); sync_to_physics = travel != Vector3.ZERO or bahn.is_valid(); collision_layer = 1; _m = Ent.glb("sternplatte" if art == "stern" else "tagplatte"); _naht = Ent.glb("sternnaht" if art == "stern" else "tagnaht"); add_child(_m); add_child(_naht); _naht.scale = Vector3.ONE * gross
	_c = Ent.cyl(self, (1.72 if art == "stern" else 1.92) * gross, 0.34 * gross, -0.17 * gross); _o = position; _t = phase * period; _an = fest(); _k = 1.0 if _an else 0.0; _apply()
func fest() -> bool: return gruppe_an and Nacht.drin(global_position, 0.5 if not _an else 0.0) == (art == "stern")
func _physics_process(dt: float) -> void:
	if travel != Vector3.ZERO: _t += dt; position = _o + travel * smoothstep(0.06, 0.94, pingpong(_t / period * 2.0, 1.0))
	if bahn.is_valid(): _t += dt; position = bahn.call()
	if Game.player == null or global_position.distance_to(Game.player.global_position) > 60.0: return
	var f := fest()
	if f != _an: _an = f; if f: Sfx.at("sternplatte", global_position, -8, 0.05, 1.0 if art == "stern" else 0.8)
	if not is_equal_approx(_k, 1.0 if _an else 0.0): _k = move_toward(_k, 1.0 if _an else 0.0, dt * 6.0); _apply()
	var s := Game.player.schirm; _m.position.x = sin(_t + Time.get_ticks_msec() * 0.05) * 0.03 if art == "stern" and _an and s.offen and s.rest < 0.9 else 0.0
func _apply() -> void:
	var s := maxf(0.001, _k * (1.0 + 0.22 * sin(_k * PI)) * gross); _m.scale = Vector3(s, maxf(0.001, _k) * gross, s); _m.visible = _k > 0.02; _c.disabled = _k < 0.5; _naht.visible = _k < 0.6 and gruppe_an
