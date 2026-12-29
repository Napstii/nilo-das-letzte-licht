class_name Lukas
extends Node3D
## Hau den Lukas: Je tiefer der Stampfer faellt, desto hoeher schiesst die Scheibe. Ganz oben haengt die Glocke.
@export var gruppe := "lukas"
@export var braucht := 5.6                ## Fallhoehe fuer die Glocke
var _puck: Node3D
var _sw: Node3D
var _spitze := 0.0
var _platte: Node3D
var fertig := false
var _laeuft := false
func _ready() -> void:
	add_child(Ent.glb("lukas")); _puck = Ent.glb("lukaspuck"); _puck.position = Vector3(0, 0.9, -0.0); add_child(_puck); _platte = Node3D.new(); _platte.position = Vector3(0, 0, 2.4); add_child(_platte); var m := Ent.glb("druckplatte"); _platte.add_child(m); _sw = m.get_node("sw"); var b := StaticBody3D.new(); _platte.add_child(b); Ent.cyl(b, 1.45, 0.24, 0.12)
	var z := Schlagflaeche.new(); z.wer = self; _platte.add_child(z)
func _physics_process(_dt: float) -> void:
	var p := Game.player; if p == null: return
	_spitze = p.global_position.y if p.is_on_floor() else maxf(_spitze, p.global_position.y)
func schlag(p: Nilo) -> void:
	if _laeuft: return
	_laeuft = true; var k := clampf((_spitze - _platte.global_position.y) / braucht, 0.12, 1.0); var t := create_tween(); t.tween_property(_sw, "position:y", -0.16, 0.05); t.tween_property(_sw, "position:y", 0.0, 0.3).set_trans(Tween.TRANS_BACK)
	Sfx.at("pound_hit", global_position, 2, 0.0, 1.2); var hoch := 0.9 + (9.35 - 0.9) * k; var auf := 0.25 + 0.45 * k; Sfx.at("lukas", global_position, 0, 0.0, 0.8 + 0.5 * k); var u := create_tween(); u.tween_property(_puck, "position:y", hoch, auf).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); await u.finished
	if k >= 1.0:
		Sfx.at("glocke", global_position, 2); Fx.burst("konfetti", global_position + Vector3.UP * 9.6, 1.4); Game.cam.shake(0.25); Game.buzz(90, 0.9)
		if not fertig: fertig = true; Game.level.fertig(gruppe); Game.level.lukas_ergebnis(1.0)
	else: Game.level.lukas_ergebnis(k)
	var r := create_tween(); r.tween_property(_puck, "position:y", 0.9, 0.35 + 0.5 * k).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); await r.finished; Sfx.at("crate", global_position, -10, 0.1, 1.4); _laeuft = false
class Schlagflaeche extends Node3D:
	var wer: Node3D
	func _ready() -> void: add_to_group("hittable"); set_meta("pound_r", 1.5); set_meta("dash_r", 0.0); set_meta("kein_ziel", true)
	func hit(kind: String, by: Node3D) -> void: if kind == "pound": wer.schlag(by)
