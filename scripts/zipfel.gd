class_name Zipfel
extends Node3D
## Zipfel der Schlafmuetze: sechs Glieder, die nachschwingen, am Kopf und am Ruecken aufliegen und beim Anhalten auspendeln.
var _sk: Skeleton3D
var _i: Array[int] = []
var _l: Array[float] = []
var _p: Array[Vector3] = []          ## Gelenke in der Welt, 0 sitzt fest
var _a: Array[Vector3] = []
var _d: Array[Vector3] = []          ## Ruherichtung je Glied, im Raum der Muetze
const KOPF := Vector3(0, 0.99, 0.0)
const KOPF_R := 0.292
const RUMPF_R := 0.235
func _ready() -> void:
	_sk = find_child("Skeleton3D", true, false)
	for k in 6: _i.append(_sk.find_bone("z%d" % k))
	for k in 6: var a := _sk.get_bone_global_rest(_i[k]).origin; var b := _sk.get_bone_global_rest(_i[k + 1]).origin if k < 5 else a + _sk.get_bone_global_rest(_i[k]).basis.y * 0.072; _l.append(a.distance_to(b)); _d.append((b - a).normalized())
	_neu()
func _neu() -> void:
	_p.clear(); _a.clear(); var t := _sk.global_transform; for k in 7: var q := t * (_sk.get_bone_global_rest(_i[k]).origin if k < 6 else _sk.get_bone_global_rest(_i[5]).origin + _d[5] * _l[5]); _p.append(q); _a.append(q)
func _process(dt: float) -> void:
	if not is_visible_in_tree(): return
	var t := _sk.global_transform; var gr := t.basis.get_scale().y; dt = clampf(dt, 0.0, 0.034); if dt <= 0.0: return
	var o := t * _sk.get_bone_global_rest(_i[0]).origin; if o.distance_to(_p[0]) > 1.5 * maxf(gr, 1.0): _neu(); return      # versetzt, nicht gelaufen
	_p[0] = o; _a[0] = o; var rb := t.basis.orthonormalized(); var unten := Vector3.DOWN
	for k in range(1, 7): var v := (_p[k] - _a[k]) * exp(-dt * 3.4); _a[k] = _p[k]; _p[k] += v.limit_length(0.5 * gr) + unten * 9.0 * gr * dt * dt + (rb * _d[k - 1]) * (26.0 if k == 1 else 5.0) * gr * dt * dt
	var ko := t * KOPF; var rumpf := t * Vector3(0, 0.50, 0)
	for n in 4:
		for k in range(1, 7):
			var r := _p[k] - _p[k - 1]; var l := r.length(); if l > 0.0001: var f := r * (1.0 - _l[k - 1] * gr / l); if k == 1: _p[k] -= f
			if l > 0.0001 and k > 1: var h := r * (1.0 - _l[k - 1] * gr / l) * 0.5; _p[k] -= h; _p[k - 1] += h if k > 2 else Vector3.ZERO; _p[k] -= h if k == 2 else Vector3.ZERO
			var dick := (0.10 - 0.008 * k) * gr; var w := _p[k] - ko; if w.length() < KOPF_R * gr + dick * 0.4: _p[k] = ko + w.normalized() * (KOPF_R * gr + dick * 0.4)
			var u := _p[k] - rumpf; var hoehe := u.dot(rb.y); if hoehe < 0.24 * gr: var q := u - rb.y * hoehe; if q.length() < RUMPF_R * gr + dick * 0.5: _p[k] += q.normalized() * (RUMPF_R * gr + dick * 0.5 - q.length())
	var vor := _sk.get_bone_global_rest(_sk.get_bone_parent(_i[0])).basis.orthonormalized(); var ti := rb.inverse()
	for k in 6:
		var ist := (ti * (_p[k + 1] - _p[k])).normalized(); if ist.is_zero_approx(): return
		var g := Basis(Quaternion(_d[k], ist)) * _sk.get_bone_global_rest(_i[k]).basis.orthonormalized(); _sk.set_bone_pose_rotation(_i[k], (vor.inverse() * g).get_rotation_quaternion()); vor = g
