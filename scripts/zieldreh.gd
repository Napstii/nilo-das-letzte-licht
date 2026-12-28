class_name Zieldreh
extends SkeletonModifier3D
## Dreht Nilos Oberkoerper beim Zielen gegen die Laufrichtung zurueck und neigt ihn zum Ziel. N0L1 haengt am Rumpf und macht alles mit.
var quer := 0.0
var nick := 0.0
var _s := -1
var _k := -1
func _process_modification_with_delta(_dt: float) -> void:
	if absf(quer) < 0.002 and absf(nick) < 0.002: return
	var sk := get_skeleton(); if _s < 0: _s = sk.find_bone("spine"); _k = sk.find_bone("head")
	var t := sk.get_bone_global_pose(_s); sk.set_bone_global_pose(_s, Transform3D(Basis(Vector3.UP, -quer) * Basis(Vector3.RIGHT, nick * 0.45) * t.basis, t.origin))
	t = sk.get_bone_global_pose(_k); sk.set_bone_global_pose(_k, Transform3D(Basis(Basis(Vector3.UP, -quer).x, nick * 0.40) * t.basis, t.origin))
