class_name Kissentritt
extends AnimatableBody3D
## Kissen, das zwischen zwei Matratzen klemmt. Es sackt unter Nilo ab, rutscht heraus und ploppt spaeter wieder hinein. Es ragt nach +z aus dem Stapel.
@export var form := 0
@export var halt := 0.85
@export var wieder := 2.6
var _m: Node3D
var _c: CollisionShape3D
var _t := -1.0
var _weg := false
var _o := Vector3.ZERO
var _b := Basis()
var _v := Vector3.ZERO
func _ready() -> void:
	collision_layer = 1; sync_to_physics = true; _m = Ent.glb("kissen%d" % form); for b: Node in _m.find_children("*", "StaticBody3D", true, false): b.free()
	add_child(_m); _m.scale = Vector3(1.0, 0.62, 1.0); _m.position.y = -0.52; _c = Ent.box(self, Vector3(2.2, 0.40, 2.2), Vector3(0, -0.20, 0)); _o = position; _b = basis
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	if _t < 0.0:
		var d := global_transform.affine_inverse() * p.global_position; if p.is_on_floor() and absf(d.x) < 1.35 and absf(d.z) < 1.35 and absf(d.y) < 0.35: _t = 0.0; Sfx.at("stomp", global_position, -11, 0.1, 1.4); Fx.burst("dust", p.global_position, 0.4)
		return
	_t += dt
	if not _weg:
		var k := clampf(_t / halt, 0.0, 1.0); position = _o + _b * Vector3(sin(_t * 38.0) * 0.02 * k, -0.18 * k, 0.55 * k * k); basis = _b * Basis(Vector3.RIGHT, 0.22 * k * k)
		if _t > halt: _weg = true; _t = 0.0; _c.disabled = true; _v = _b * Vector3(0, 0.6, 2.6); Sfx.at("wurf", global_position, -8, 0.1, 0.8); Fx.burst("stuff", global_position, 0.5)
		return
	if _t < 1.6: _v.y -= 16.0 * dt; position += _v * dt; basis = basis * Basis(Vector3.RIGHT, dt * 2.4); _m.scale = Vector3(1.0, 0.62, 1.0) * clampf((1.6 - _t) * 2.5, 0.02, 1.0); return
	if _t < wieder: _m.visible = false; return
	_weg = false; _t = -1.0; position = _o; basis = _b; reset_physics_interpolation(); _m.visible = true; _m.scale = Vector3(0.7, 0.4, 0.2); create_tween().tween_property(_m, "scale", Vector3(1.0, 0.62, 1.0), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); _c.disabled = false; Sfx.at("plopp", global_position, -9, 0.1, 0.8)
