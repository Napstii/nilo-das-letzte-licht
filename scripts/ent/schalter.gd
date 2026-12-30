class_name Schalter
extends StaticBody3D
## Knopf zum Stampfen. Loest eine Gruppe aus; mit zeit springt er nach Ablauf wieder heraus.
## gruppe "-": der Besitzer hoert auf gedrueckt, zaehlt selbst und laesst ihn mit loese() wieder heraus.
signal gedrueckt
@export var gruppe := ""
@export var zeit := 0.0
@export var model := "schalter"
var an := false
var _s: Node3D
var _rest := 0.0
func _ready() -> void:
	collision_layer = 1 | 4; var m := Ent.glb(model); add_child(m); _s = m.get_node_or_null("sw"); if _s == null: _s = m
	Ent.cyl(self, 1.0, 0.50, 0.25); add_to_group("hittable"); set_meta("pound_r", 1.75); set_meta("dash_r", 0.0); if gruppe != "" and zeit <= 0.0: add_to_group("g_" + gruppe)
func hit(kind: String, _by: Node3D) -> void:
	if kind != "pound" or an:
		if kind in ["funke", "kugel"]: Sfx.at("tick", global_position, -6)
		return
	an = true; create_tween().tween_property(_s, "position:y", -0.24, 0.08); Sfx.play("switch"); Fx.burst("spark", global_position + Vector3.UP * 0.6); Game.cam.shake(0.3); gedrueckt.emit()
	if gruppe == "-": return
	if zeit > 0.0: _rest = zeit; Game.level.zeitlauf(gruppe, zeit)
	elif gruppe != "": Game.level.zaehl(gruppe)
func loese() -> void: an = false; create_tween().tween_property(_s, "position:y", 0.0, 0.25).set_trans(Tween.TRANS_BACK)
func _process(dt: float) -> void:
	if _rest <= 0.0: return
	var v := _rest; _rest -= dt; if fmod(v, 1.0 if _rest > 5.0 else 0.5) < dt: Sfx.play("tick", -8 if _rest > 5.0 else -4, 0.0, 1.0 if _rest > 5.0 else 1.25)
	if _rest <= 0.0: loese()
