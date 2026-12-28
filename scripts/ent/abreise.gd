class_name Abreise
extends Area3D
## Eimer oder Boot: Einsteigen oeffnet die Reisekarte. Wer sie zumacht, huepft wieder heraus.
@export var raus := Vector3(0, 0, 3)
@export var radius := 1.1
@export var hoch := 1.2
var frei := true
func _ready() -> void: collision_layer = 0; collision_mask = 2; Ent.cyl(self, radius, hoch, hoch * 0.5); body_entered.connect(_rein)
func _rein(b: Node3D) -> void:
	if not b is Nilo or not frei or Game.state != Game.State.PLAY or b._dead or not Game.intro_done: return
	frei = false; b.stop_all(); Sfx.play("land", -6); Game.hud.karte.oeffne("reise"); await Game.hud.karte.zu
	if Game.state == Game.State.PLAY: b.teleport(global_position + raus, b.yaw); b.velocity.y = 6.0; Sfx.play("jump", -4)
	await get_tree().create_timer(1.2).timeout; frei = true
