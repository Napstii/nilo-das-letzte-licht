class_name Zahlenschloss
extends Node3D
## Tresor mit neun Zifferntasten am Boden. Vier richtige hintereinander, dann geht die Tuer auf.
@export var gruppe := "schloss"
var ein: Array = []
var offen := false
var _tuer: Node3D
var _l: Label3D
var _z := 0.0
static func zahl() -> Array:
	if not Game.flags.has("tresorzahl") or (Game.flags.tresorzahl as Array).size() != 4: var r := range(1, 10); r.shuffle(); Game.flags["tresorzahl"] = r.slice(0, 4)
	return Game.flags.tresorzahl
func _ready() -> void:
	add_child(Ent.glb("tresor")); _tuer = Ent.glb("tresor_tuer"); _tuer.position.z = 1.35; add_child(_tuer); _l = Ziffernschirm.schrift("_ _ _ _", 150); _l.position = Vector3(0, 5.6, 1.6); add_child(_l)
	for i in 9: var t := Zifferntaste.new(); t.zahl = i + 1; t.schloss = self; t.position = Vector3((i % 3 - 1) * 2.9, 0, 5.0 + (i / 3) * 2.9); add_child(t)
	if Game.has_light(Game.world, "db4"): _auf(0.0)
func druck(n: int) -> void:
	if offen or _z > 0.0: return
	ein.append(n); _l.text = " ".join(range(4).map(func(i: int) -> String: return str(ein[i]) if i < ein.size() else "_"))
	if ein.size() < 4: return
	if ein == zahl().map(func(q: Variant) -> int: return int(q)): _auf(1.1); Sfx.play("bereit"); Game.level.fertig(gruppe); return
	_z = 1.2; _l.modulate = Color(2.0, 0.2, 0.2); Sfx.play("daneben", -4); Game.level.merk_text("schloss"); await get_tree().create_timer(1.1, false).timeout; ein.clear(); _l.text = "_ _ _ _"; _l.modulate = Color(0.25, 1.0, 0.75) * 1.6
func _auf(sek: float) -> void:
	offen = true; _l.text = "O F F E N"; if sek > 0.0: Sfx.at("tuer", global_position, 2, 0.0, 0.6); Game.cam.shake(0.25)
	var t := create_tween(); t.tween_property(_tuer, "position:x", -3.7, maxf(sek, 0.01)).set_trans(Tween.TRANS_CUBIC); t.parallel().tween_property(_tuer, "position:z", 1.75, maxf(sek * 0.3, 0.01))
func _process(dt: float) -> void: _z -= dt
class Zifferntaste extends StaticBody3D:
	var zahl := 1
	var schloss: Zahlenschloss
	var _m: Node3D
	func _ready() -> void:
		collision_layer = 1 | 4; _m = Ent.glb("ziffertaste"); add_child(_m); Ent.box(self, Vector3(2.4, 0.5, 2.4), Vector3(0, 0.25, 0)); add_to_group("hittable"); set_meta("pound_r", 1.45); set_meta("dash_r", 0.0); set_meta("kein_ziel", true); var l := Ziffernschirm.schrift(str(zahl), 240, Color(0.03, 0.05, 0.12)); l.modulate = Color(0.03, 0.05, 0.12); l.rotation.x = -PI / 2; l.position.y = 0.53; _m.add_child(l)
	func hit(kind: String, _by: Node3D) -> void:
		if kind != "pound": return
		var t := create_tween(); t.tween_property(_m, "position:y", -0.22, 0.06); t.tween_property(_m, "position:y", 0.0, 0.25).set_trans(Tween.TRANS_BACK); Sfx.at("switch", global_position, 0, 0.0, 0.8 + zahl * 0.05); schloss.druck(zahl)
