class_name Griffstelle
extends Node3D
## Stelle an einem Gegner, die nur die Klatschhand packen kann. Haengt an einem Knochen.
signal gepackt
signal gezogen
var frei := Callable()
var halte := 0.16
func _init(h := 0.16) -> void: halte = h; add_to_group("greifbar")
func griff() -> Vector3: return global_position
func art_griff() -> String: return "ziehen"
func greif_bereit() -> bool: return is_visible_in_tree() and frei.is_valid() and frei.call()
func haltezeit() -> float: return halte
func angefasst() -> void: gepackt.emit()
func gegriffen(_p: Nilo) -> void: gezogen.emit()
