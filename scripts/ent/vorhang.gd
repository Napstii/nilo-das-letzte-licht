class_name Vorhang
extends Node3D
## Vorhang vor der Manege. Geht auf, wenn genug Lampen brennen und jemand an der Quaste zieht.
var offen := false
var _l: Node3D
var _r: Node3D
var _c: CollisionShape3D
func _ready() -> void:
	_l = Ent.glb("vorhang_l"); _r = Ent.glb("vorhang_r"); add_child(_l); add_child(_r); var b := StaticBody3D.new(); add_child(b); _c = Ent.box(b, Vector3(14.6, 8.0, 0.5), Vector3(0, 4.0, 0)); for s: float in [-6.9, 6.9]: Ent.box(b, Vector3(1.0, 7.0, 0.5), Vector3(s, 3.5, 0))
func auf(sek := 1.4) -> void:
	if offen: return
	offen = true; _c.set_deferred("disabled", true); if sek > 0.0: Sfx.at("vorhang", global_position, 2)
	var t := create_tween().set_parallel(); for q: Array in [[_l, -6.4], [_r, 6.4]]: t.tween_property(q[0], "scale:x", 0.14, maxf(sek, 0.01)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT); t.tween_property(q[0], "position:x", q[1], maxf(sek, 0.01)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
func wackel() -> void: var t := create_tween(); for i in 4: t.tween_property(self, "rotation:x", 0.035 * (1 if i % 2 == 0 else -1) / (i + 1), 0.09); t.tween_property(self, "rotation:x", 0.0, 0.1)
