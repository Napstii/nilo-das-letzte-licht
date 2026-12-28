class_name Heiss
extends Area3D
## Heisse Schokolade: tut weh und schleudert Nilo wieder hoch.
@export var radius := 6.5
func _ready() -> void: collision_layer = 0; collision_mask = 2; Ent.cyl(self, radius, 1.0, -0.62)
var _pause := 0.0
func _physics_process(dt: float) -> void:
	_pause -= dt; if _pause > 0.0: return
	for b in get_overlapping_bodies():
		if not b is Nilo or b._dead or Game.state != Game.State.PLAY: continue
		var p: Nilo = b; _pause = 0.7; p.inv = 0.0; Fx.burst("schoko", Vector3(p.global_position.x, global_position.y, p.global_position.z), 1.6); Sfx.play("splash", -4, 0.1, 0.7); p.hurt(p.global_position - p.facing(), 2.0); if not p._dead: p.velocity.y = 15.0; p.st = Nilo.S.NORMAL; p._t = 0.0; p._hover = Nilo.HOVER; p.funke.bounce_ready = true; p._cuttable = false
