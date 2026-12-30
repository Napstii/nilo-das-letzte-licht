class_name Memory
extends Node3D
## Zwoelf Karten liegen verdeckt. Stampfen dreht eine um, zwei gleiche bleiben offen. Nach jedem Paar tauschen zwei andere Karten den Platz.
@export var gruppe := "memory"
const LAGE := [2, 5, 3, 1, 4, 0, 5, 2, 1, 3, 0, 4]
const PAARE := 6
var _k: Array = []
var _auf: Array = []
var _paare := 0
func _ready() -> void: for i in 12: var k := Blatt.new(); k.wer = self; k.bild = LAGE[i]; k.position = Vector3((i % 4 - 1.5) * 2.45, 0.0, (i / 4 - 1) * 2.95); add_child(k); _k.append(k); if Game.geloest(gruppe): k.liegt_offen(); _paare = PAARE
func gedreht(k: Blatt) -> void:
	_auf.append(k); if _auf.size() < 2: return
	var a: Blatt = _auf[0]; var b: Blatt = _auf[1]; _auf = []
	if a.bild == b.bild:
		a.fest = true; b.fest = true; _paare += 1; Game.hud.zaehler(_paare, PAARE); await get_tree().create_timer(0.3).timeout; Sfx.play("coin", 0, 0.0, 0.6 + 0.1 * _paare); for q: Blatt in [a, b]: Fx.burst("spark", q.global_position + Vector3.UP * 0.4, 1.4)
		if _paare < PAARE - 1: _tausch()
		if _paare == PAARE: Fx.burst("konfetti", global_position + Vector3.UP, 1.8); Game.level.fertig(gruppe)
	else:
		for q: Blatt in _k: q.warten = true
		await get_tree().create_timer(1.15).timeout; Sfx.play("daneben", -9); a.dreh(false); b.dreh(false); for q: Blatt in _k: q.warten = false
## Zwei verdeckte Karten hopsen auf den Platz der anderen; wer gut hinschaut, merkt es sich
func _tausch() -> void:
	var zu := _k.filter(func(q: Blatt) -> bool: return not q.fest and not q._off); if zu.size() < 4: return
	var a: Blatt = zu.pick_random(); var b: Blatt = zu.filter(func(q: Blatt) -> bool: return q.bild != a.bild).pick_random(); for q: Blatt in _k: q.warten = true
	await get_tree().create_timer(0.5, false).timeout; var pa := a.position; var pb := b.position; Sfx.at("karte", to_global((pa + pb) * 0.5), 2, 0.05, 0.8)
	var t := create_tween(); t.tween_method(func(x: float) -> void: a.position = pa.lerp(pb, x) + Vector3.UP * sin(x * PI) * 1.5; b.position = pb.lerp(pa, x) + Vector3.UP * sin(x * PI) * 0.7, 0.0, 1.0, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT); await t.finished; Sfx.at("karte", a.global_position, -2, 0.05, 1.1); for q: Blatt in _k: q.warten = false
class Blatt extends StaticBody3D:
	var wer: Memory
	var bild := 0
	var fest := false
	var warten := false
	var _off := false
	var _m: Node3D
	func _ready() -> void: collision_layer = 1; add_to_group("hittable"); set_meta("pound_r", 1.18); set_meta("dash_r", 0.0); set_meta("kein_ziel", true); Ent.box(self, Vector3(1.9, 0.16, 2.5), Vector3(0, 0.08, 0)); _m = Node3D.new(); _m.position.y = 0.10; add_child(_m); var g := Ent.glb("memo%d" % bild); g.position.y = 0.06; _m.add_child(g); _m.rotation.z = PI
	func liegt_offen() -> void: fest = true; _off = true; _m.rotation.z = 0.0
	func hit(kind: String, _by: Node3D) -> void:
		if kind != "pound" or _off or fest or warten: return
		dreh(true); wer.gedreht(self)
	func dreh(auf: bool) -> void:
		_off = auf; Sfx.at("karte", global_position, 0, 0.06); var t := create_tween().set_parallel(); t.tween_property(_m, "rotation:z", 0.0 if auf else PI, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT); t.tween_property(_m, "position:y", 1.1, 0.16).set_ease(Tween.EASE_OUT); t.chain().tween_property(_m, "position:y", 0.10, 0.14)
