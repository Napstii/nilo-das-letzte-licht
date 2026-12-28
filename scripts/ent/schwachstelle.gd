class_name Schwachstelle
extends Node3D
## Eine Stelle an einem Gegner, die nur Kugeln etwas anhaben. Haengt an einem Knochen; jeder Treffer klebt mehr Kaugummi daran.
signal voll
signal prallt
var noetig := 2
var hat := 0
var frei := Callable()             ## sagt der Besitzer: zaehlt die Stelle gerade?
var gross := 0.5
var zu := false                    ## abgedeckt (Schutzbrille)
var gummi: Node3D
var _g := 0.0
var _gv := 0.0
var _mass := 1.0
func _init(modell: String, mass: float, r: float) -> void: gross = r; _mass = mass; gummi = Ent.glb(modell); add_child(gummi); gummi.scale = Vector3.ONE * 0.001; gummi.visible = false; add_to_group("schwach")
func mitte() -> Vector3: return global_position
func radius() -> float: return gross
func fertig() -> bool: return hat >= noetig
func offen() -> bool: return is_visible_in_tree() and not fertig() and not zu and frei.is_valid() and frei.call()
func hit(kind: String, _by: Node3D) -> void:
	if kind != "kugel" or not offen(): return
	hat += 1; _gv = 7.0 * _mass; Sfx.at("klatsch", global_position, 2, 0.0, 0.8 + 0.14 * hat); Fx.burst("gummi", global_position, 1.8)
	if fertig(): voll.emit()
func leer(knall := true) -> void:
	if hat > 0 and knall: Fx.burst("gummi", global_position, 1.6); Sfx.at("plopp", global_position, 0, 0.1, 0.6)
	hat = 0
func _process(dt: float) -> void:                                     # der Fladen schnalzt an seinen Platz
	var soll := _mass * (0.0 if hat == 0 else lerpf(0.62, 1.0, float(hat) / noetig)); _gv += ((soll - _g) * 260.0 - _gv * 15.0) * minf(dt, 0.03); _g += _gv * minf(dt, 0.03); gummi.visible = _g > 0.02; if gummi.visible: gummi.scale = Vector3.ONE * _g
