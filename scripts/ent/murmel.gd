class_name Murmelbahn
extends Node3D
## Riesige Murmelbonbons rollen eine Strecke entlang. weg: Punkte von oben nach unten (Weltkoordinaten)
@export var weg: PackedVector3Array = []
@export var takt := 2.6
@export var tempo := 7.5
@export var r := 1.15
var _b: Array = []
var _t := 0.0
var _pool: Array[Node3D] = []
func _ready() -> void: physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; for i in 7: var m := Ent.glb("murmelbonbon"); m.scale = Vector3.ONE * r; m.visible = false; add_child(m); _pool.append(m)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or p.global_position.distance_to(weg[weg.size() / 2]) > 75.0: return
	_t += dt; if _t > takt and not _pool.is_empty(): _t = 0.0; var m: Node3D = _pool.pop_back(); m.visible = true; m.global_position = weg[0]; _b.append({"m": m, "i": 0, "y": 0.0}); Sfx.at("spring", weg[0], -10, 0.1, 0.5)
	for b: Dictionary in _b.duplicate():
		var m: Node3D = b.m; var z: Vector3 = weg[b.i + 1]; var v := z - m.global_position; var s := tempo * dt; m.global_position = m.global_position.move_toward(z, s); m.global_rotate(v.cross(Vector3.DOWN).normalized() if absf(v.normalized().y) < 0.95 else Vector3.RIGHT, s / r)
		if v.length() < s * 1.5:
			b.i += 1; if b.i >= weg.size() - 1: _b.erase(b); m.visible = false; _pool.append(m); Fx.burst("kruemel", m.global_position, 1.5); Sfx.at("crate", m.global_position, -6, 0.1, 1.4); continue
		var d := p.global_position + Vector3.UP * 0.6 - m.global_position; if d.length() < r + 0.42 and Game.state == Game.State.PLAY and not p._dead:
			if d.y > r * 0.75 and p.velocity.y < 0.0: p.bounce(2.8, "bounce")
			else: p.hurt(m.global_position, 10.0)
