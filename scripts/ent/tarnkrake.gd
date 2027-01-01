class_name Tarnkrake
extends Node3D
## Einer von Oktavias fuenf Kleinen. Hat sich als Deko verkleidet, aber die Muetze sitzt noch oben drauf. Beim Hupen erschrickt er und verraet sich
@export var nr := 0
@export var tarnung := "hirn0"
@export var gross := 1.0
@export var hoch := 1.5                   ## hier oben schaut der Hut heraus
const WER := ["Pips", "Paps", "Pups", "Pops", "Peps"]
const SPRUCH := ["Menno! Ich war doch ein Stein!", "Woran hast du mich erkannt?\nAn der Brille?", "Hihi! Noch mal! Noch mal!", "Ich hab die ganze Zeit\ndie Luft angehalten!", "Petze! Die Hupe zählt nicht!"]
var gefunden := false
var _d: Node3D
var _k: Node3D
var _a: AnimationPlayer
var _t := 0.0
static func liste() -> Array: return Game.flags.get("kraken", [])
func _ready() -> void:
	_d = Ent.glb(tarnung); _d.scale = Vector3.ONE * gross; add_child(_d); Ent.frei(_d); _k = Ent.glb("krake%d" % nr); add_child(_k); _a = _k.find_child("AnimationPlayer", true, false); _a.play("idle"); _t = nr * 1.3; gefunden = nr in liste() or Game.geloest("kraken")
	if gefunden: _k.visible = false; return
	_k.scale = Vector3.ONE * 0.62; _k.position.y = hoch - 0.62; add_to_group("hupbar"); add_to_group("hittable"); set_meta("dash_r", 1.9); set_meta("pound_r", 0.0)
func mitte() -> Vector3: return global_position + Vector3.UP * hoch * 0.6
func _process(dt: float) -> void:
	if gefunden or Game.player == null or Game.player.global_position.distance_to(global_position) > 40.0: return
	_t += dt; var z := fmod(_t, 4.2); var k := sin(clampf(z / 0.7, 0.0, 1.0) * PI) * 0.05; _d.scale = Vector3(1.0 + k, 1.0 - k * 1.4, 1.0 + k) * gross      # er muss ja doch mal atmen
	if z < dt: Fx.burst("blubber", global_position + Vector3.UP * hoch, 0.35)
func hupe(_v: Vector3, _d2: float) -> void: _raus()
func hit(_kind: String, _by: Node3D) -> void: _raus()
func _raus() -> void:
	if gefunden: return
	gefunden = true; remove_from_group("hupbar"); remove_from_group("hittable"); var l := liste().duplicate(); l.append(nr); Game.flags["kraken"] = l; Game.save_game(); Sfx.at("notice", mitte(), 0, 0.0, 1.5); Sfx.at("plustern", mitte(), -5, 0.1, 1.5); Fx.burst("blubber", mitte(), 2.4); Fx.burst("spark", mitte(), 1.0)
	_a.play("jubel"); var t := create_tween().set_parallel(); t.tween_property(_k, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_property(_k, "position:y", hoch + 1.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_property(_d, "scale", Vector3.ONE * gross, 0.2)
	var p := Game.player; if p: var d := p.global_position - global_position; _k.rotation.y = atan2(d.x, d.z) - rotation.y
	Game.level.tarnung_auf(nr, l.size()); Game.hud.zaehler(l.size(), WER.size())
	if l.size() >= WER.size(): Game.level.fertig("kraken")
	await get_tree().create_timer(2.4, false).timeout; if not is_inside_tree(): return
	_a.play("schwimm"); var u := create_tween(); u.tween_property(_k, "position", _k.position + Vector3(0, 16.0, 0) + _k.basis.z * -9.0, 3.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); await u.finished; _k.visible = false
