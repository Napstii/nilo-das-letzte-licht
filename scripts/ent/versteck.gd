class_name Versteck
extends Volk
## Ein Lebkuchenkind, das sich versteckt hat.
var gefunden := false
func _ready() -> void:
	if Game.geloest(rolle): Ent.weg(self); return
	super(); add_to_group("g_" + rolle)
func _an() -> void:
	if gefunden or Game.state != Game.State.PLAY: return
	gefunden = true; Sfx.play("nilo_happy", -5, 0.0, 1.35); Fx.burst("spark", global_position + Vector3.UP); sag(text); Game.level.zaehl(rolle); play("jubel"); await get_tree().create_timer(2.6).timeout; Fx.burst("dust", global_position + Vector3.UP * 0.4, 1.6); Sfx.at("whoosh", global_position, -8); _ab(); queue_free()
