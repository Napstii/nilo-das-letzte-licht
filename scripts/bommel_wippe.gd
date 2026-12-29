class_name Bommelwippe
extends Node3D
## Die Bommeln am Clownshut haengen an Federn: Sie bleiben beim Loslaufen zurueck und schwingen beim Anhalten nach.
var _b: Array[Node3D] = []
var _o: Array[Vector3] = []
var _x: Array[Vector3] = []
var _v: Array[Vector3] = []
var _alt := Vector3.ZERO
var _tempo := Vector3.ZERO
func _ready() -> void:
	for i in 4: var n := find_child("bommel%d" % i, true, false) as Node3D; if n: _b.append(n); _o.append(n.position); _x.append(Vector3.ZERO); _v.append(Vector3.ZERO)
	_alt = global_position
func _process(dt: float) -> void:
	dt = minf(dt, 0.033); if dt <= 0.0: return
	var t := (global_position - _alt) / dt; _alt = global_position; if t.length() > 60.0: t = _tempo                 # versetzt, nicht gelaufen
	t = _tempo.lerp(t, 1.0 - exp(-dt * 20.0)); var stoss := (global_basis.orthonormalized().inverse() * (t - _tempo)); _tempo = t
	for i in _b.size():
		var hoch := 1.0 if i == 0 else 0.45                                                                         # die an der Spitze schwingt am weitesten
		_v[i] += -stoss * 0.55 * hoch - _x[i] * (150.0 + 40.0 * i) * dt; _v[i] *= exp(-dt * 4.2); _x[i] = (_x[i] + _v[i] * dt).limit_length(0.16 * hoch); _b[i].position = _o[i] + _x[i]
