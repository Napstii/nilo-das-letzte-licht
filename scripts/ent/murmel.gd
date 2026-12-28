class_name Murmelbahn
extends Node3D
## Riesige Murmelbonbons rollen eine Strecke entlang. weg: Punkte von oben nach unten (Weltkoordinaten)
@export var weg: PackedVector3Array = []
@export var takt := 2.6
@export var tempo := 7.5
@export var r := 1.15
@export var rohr := false
var _b: Array = []
var _t := 0.0
var _pool: Array[Node3D] = []
var _r: Node3D
func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for i in 7: var m := Ent.glb("murmelbonbon"); m.scale = Vector3.ONE * r; m.visible = false; add_child(m); _pool.append(m)
	if not rohr: return
	var nach := weg[2] - weg[1]; nach.y = 0.0; nach = nach.normalized(); _r = Ent.glb("waffelrohr"); add_child(_r); _r.global_transform = Transform3D(Basis.looking_at(-nach).scaled(Vector3.ONE * r), weg[0] + nach * 0.9)      # aus dem Waffelroellchen kullern sie heraus
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or p.global_position.distance_to(weg[weg.size() / 2]) > 75.0: return
	_t += dt
	if _t > takt and not _pool.is_empty():
		_t = 0.0; var m: Node3D = _pool.pop_back(); m.visible = true; m.global_position = weg[0] - (weg[1] - weg[0]) * Vector3(0.5, 0, 0.5); _b.append({"m": m, "i": -1, "f": Vector3.ZERO, "platsch": false}); Sfx.at("spring", weg[0], -10, 0.1, 0.5); _hops()
	for b: Dictionary in _b.duplicate():
		var m: Node3D = b.m; var s := tempo * dt
		if b.i < weg.size() - 1:
			var z: Vector3 = weg[b.i + 1]; var v := z - m.global_position; m.global_position = m.global_position.move_toward(z, s); if b.i != 0: _dreh(m, v, s)
			if v.length() < s * 1.5: b.i += 1; if b.i == 1: Sfx.at("crate", m.global_position, -14, 0.1, 0.6)
			if b.i >= weg.size() - 1: b.f = (weg[-1] - weg[-2]).normalized() * tempo
		else:                                                               # ueber die Kante hinaus und in die Milch
			b.f.y -= 20.0 * dt; m.global_position += b.f * dt; _dreh(m, b.f * Vector3(1, 0, 1), s)
			if not b.platsch and m.global_position.y < 0.4 * r: b.platsch = true; var o := Vector3(m.global_position.x, 0.1, m.global_position.z); Fx.burst(Game.level.nass(o), o, 1.6); Fx.ring(o, 2.4, 0.8, Color(1, 0.95, 0.94, 0.8)); Sfx.at("splash", o, -5, 0.1, 0.8)
			if b.platsch: b.f *= 0.90
			if m.global_position.y < -1.8 * r or b.platsch and b.f.length() < 0.7: _b.erase(b); m.visible = false; _pool.append(m); continue
		var d := p.global_position + Vector3.UP * 0.6 - m.global_position; if d.length() < r + 0.42 and Game.state == Game.State.PLAY and not p._dead:
			if d.y > r * 0.75 and p.velocity.y < 0.0: p.bounce(2.8, "bounce")
			else: p.hurt(m.global_position, 10.0)
func _dreh(m: Node3D, v: Vector3, s: float) -> void: if absf(v.normalized().y) < 0.95: m.global_rotate(v.cross(Vector3.DOWN).normalized(), s / r)
## Das Roellchen spuckt eine aus: kurzer Hopser
func _hops() -> void:
	if _r == null: return
	var m := _r.get_child(0) as Node3D; var t := create_tween(); t.tween_property(m, "scale", Vector3(1.10, 1.10, 0.90), 0.07); t.tween_property(m, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
