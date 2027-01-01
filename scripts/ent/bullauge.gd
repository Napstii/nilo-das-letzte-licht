class_name Bullauge
extends StaticBody3D
## Vorderes Fenster am Taucherhelm. Von innen springt es auf, wenn Nilo dagegenstoesst, von aussen haelt es dicht
var auf := false
var _m: Node3D
var _c: CollisionShape3D
func _ready() -> void:
	collision_layer = 1 | 4; collision_mask = 0; _m = Ent.glb("bullauge"); add_child(_m); _m.position.x = 2.1; _c = CollisionShape3D.new(); var z := CylinderShape3D.new(); z.radius = 2.0; z.height = 0.3; _c.shape = z; _c.rotation.x = PI / 2; add_child(_c); add_to_group("hittable"); set_meta("dash_r", 2.3)
	if Game.has_light(Game.world, "taucher1"): _oeffne(true)
func mitte() -> Vector3: return global_position
func hit(art: String, wer: Node3D) -> void:
	if auf or art != "dash": return
	if to_local((wer as Nilo).schwimm.mitte()).z > 0.0: Sfx.at("gummi", global_position, -4, 0.05, 1.3); Game.level.merk_text("bullauge_aussen"); return
	_oeffne(false)
func _oeffne(gleich: bool) -> void:
	auf = true; remove_from_group("hittable"); _c.disabled = true; if gleich: _m.rotation.y = 2.2; return
	Sfx.at("knarz", global_position, 0, 0.0, 1.2); Fx.burst("blubber", global_position, 3.0); Game.buzz(30, 0.6); create_tween().tween_property(_m, "rotation:y", 2.2, 1.1).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
