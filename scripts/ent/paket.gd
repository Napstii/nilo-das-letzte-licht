class_name Paket
extends AnimatableBody3D
## Paket auf dem Foerderband. Es liegt wirklich auf: Am Ende kippt es ueber die Kante, landet auf dem naechsten Band oder platzt unten auf.
## Von vorn schubst es Nilo zurueck, obendrauf darf er mitfahren.
const G := 26.0
var art := 0
var band: Foerderband
var _v := Vector3.ZERO
var _h := 1.3
var _kipp := 0.0                      ## Neigung beim Fallen
var _stoss := 0.0                     ## federt beim Aufsetzen kurz nach
var _m: Node3D
func _ready() -> void: collision_layer = 1; sync_to_physics = false; _h = [1.3, 1.0, 1.6][art]; _m = Ent.glb("paket%d" % art); add_child(_m); Ent.box(self, Vector3(_h, _h, _h)); add_to_group("glatt"); add_to_group("pakete")
func halb() -> float: return _h * 0.5
func _physics_process(dt: float) -> void:
	var alt := global_position; var q := alt
	if band:
		_v = band.lauf_v(); q += _v * dt; q.y = band.global_position.y + halb(); _kipp = move_toward(_kipp, 0.0, dt * 3.0)
		if band.to_local(q).z > Foerderband.LANG * 0.5: band = null
	else:
		_v.y -= G * dt; q += _v * dt; _kipp = move_toward(_kipp, 0.42, dt * 1.6); var u := Foerderband.unter(get_tree(), q)
		if u and alt.y - halb() >= u.global_position.y - 0.25 and q.y - halb() <= u.global_position.y: band = u; q.y = u.global_position.y + halb(); _v.y = 0.0; _stoss = 1.0; Sfx.at("crate", q, -10, 0.1, 1.3); Fx.burst("dust", q - Vector3.UP * halb(), 0.8)
		else:
			var h := get_world_3d().direct_space_state.intersect_ray(_strahl(alt, q)); if h: _platzt(h.position); return
			if q.y < Game.level.tief(q) + 0.4: Fx.burst(Game.level.nass(q), Vector3(q.x, Game.level.spiegel(q), q.z), 1.2); Sfx.at("splash", q, -9, 0.1, 1.2); queue_free(); return
	_stoss = move_toward(_stoss, 0.0, dt * 5.0); global_transform = Transform3D(Basis(Vector3.RIGHT, _kipp), q); var s := sin(_stoss * PI) * 0.07; _m.scale = Vector3(1.0 + s, 1.0 - s, 1.0 + s); _m.position.y = -halb() * s
	var p := Game.player; if p == null or p._dead or Game.state != Game.State.PLAY or _v.length() < 0.5: return
	var d := p.global_position - q; if absf(d.x) > halb() + 0.36 or absf(d.z) > halb() + 0.36 or d.y > _h * 0.35 or d.y < -halb() - 1.1: return
	if band == null and not Foerderband.unter(get_tree(), q): _platzt(q); return                     # hinter dem letzten Band tut es keinem mehr weh
	if p.inv <= 0.0 and (d.dot(_v) > 0.0 or band == null): Sfx.at("crate", q, -2); p.hurt(q, 6.0)
func _strahl(a: Vector3, b: Vector3) -> PhysicsRayQueryParameters3D: var r := PhysicsRayQueryParameters3D.create(a, b - Vector3.UP * halb() * 0.9, 1); r.exclude = [get_rid()]; return r
func _platzt(o: Vector3) -> void: Fx.burst("karton", o + Vector3.UP * 0.4, 1.0 + _h * 0.3); Fx.burst("dust", o, 1.6); Sfx.at("kiste", o, -9, 0.1, 1.25); queue_free()
