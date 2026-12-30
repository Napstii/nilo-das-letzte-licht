class_name Paket
extends AnimatableBody3D
## Paket auf dem Foerderband. Von vorn schubst es Nilo zurueck, obendrauf darf er mitfahren.
var art := 0
var quer := 0.0
var boden := 0.0
var weit := 7.0
var v := Vector3.ZERO
var _vy := 0.0
var _w := 0.0
var _h := 1.3
var _am := false
func _ready() -> void: collision_layer = 1; sync_to_physics = false; _h = [1.3, 1.0, 1.6][art]; add_child(Ent.glb("paket%d" % art)); Ent.box(self, Vector3(_h, _h, _h)); add_to_group("glatt")
func _physics_process(dt: float) -> void:
	_vy -= 26.0 * dt; var q := global_position + v * dt + Vector3.UP * _vy * dt; _w += v.length() * dt; var ende := _w > weit
	if not ende and q.y < boden + _h * 0.5: if not _am: _am = true; Sfx.at("crate", q, -12, 0.1, 1.3)
	if not ende and q.y < boden + _h * 0.5: q.y = boden + _h * 0.5; _vy = 0.0
	if ende: v = v.move_toward(Vector3.ZERO, dt * 4.0); rotation.x += dt * 2.0; rotation.z += dt; if _w > weit + 0.6: collision_layer = 0
	global_position = q; var p := Game.player
	if p and not ende and v.length() > 0.5 and Game.state == Game.State.PLAY and p.inv <= 0.0 and not p._dead:
		var d := p.global_position - q; if absf(d.x) < _h * 0.5 + 0.36 and absf(d.z) < _h * 0.5 + 0.36 and d.y < _h * 0.35 and d.y > -_h * 0.5 - 0.9 and d.dot(v) > 0.0: Sfx.at("crate", q, -2); p.hurt(q, 6.0)
	if q.y < boden - 14.0: queue_free()
