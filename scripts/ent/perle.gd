class_name Perle
extends Node3D
## Schimmernde Perle. Wer sie einsammelt, sagt Bescheid; was sie wert ist, weiss der Besitzer
signal genommen(p: Perle)
@export var gross := 1.0
var da := true
var zu := false                      ## liegt in einer geschlossenen Muschel
var _m: Node3D
var _t := 0.0
func _ready() -> void: _m = Ent.glb("perle"); _m.scale = Vector3.ONE * gross; add_child(_m); _t = position.x + position.z
func zeig(an: bool) -> void: da = an; visible = an; _m.scale = Vector3.ONE * gross
func _physics_process(dt: float) -> void:
	_t += dt; _m.position.y = 0.06 * sin(_t * 2.2); var p := Game.player; if not da or zu or p == null or p._dead or Game.state != Game.State.PLAY: return
	if p.schwimm.mitte().distance_to(global_position) < 0.95 + 0.25 * gross or p.global_position.distance_to(global_position) < 0.9: nimm()
func nimm() -> void:
	da = false; Sfx.play("perle", -3, 0.04); Fx.burst("glow", global_position, 1.0); Fx.burst("spark", global_position, 0.7); Game.buzz(14, 0.4); var t := create_tween(); t.tween_property(_m, "scale", Vector3.ZERO, 0.16); t.tween_callback(func() -> void: visible = false); genommen.emit(self)
