class_name Logikplatine
extends Node3D
## Sechs Hebel, fuenf Kaesten, eine grosse Lampe. Leuchten alle fuenf Kaesten, geht sie an.
@export var gruppe := "logik"
## [Kasten, Hebel...]: 0 = UND, 1 = ODER, 2 = NICHT, 3 = UND mit NICHT dahinter
const PLAN := [[0, 0, 1], [2, 2], [1, 2, 3], [3, 3, 4], [1, 4, 5]]
const ANFANG := [true, false, true, false, true, false]
var an: Array = ANFANG.duplicate()
var fertig := false
var _h: Array[Umlegehebel] = []
var _dr: Array = []                    ## je Draht: [MeshInstance3D, Hebel oder -1, Kasten]
var _lampe: MeshInstance3D
static func wert(plan: Array, s: Array) -> bool: var a: bool = s[plan[1]]; var b: bool = s[plan[2]] if plan.size() > 2 else false; return [a and b, a or b, not a, not (a and b)][plan[0]]
func hebel_x(i: int) -> float: return (i - 2.5) * 4.4
func _ready() -> void:
	if Game.has_light(Game.world, "wald3"): fertig = true; an = [true, true, false, true, false, true]
	for i in 6: var h := Umlegehebel.new(); h.i = i; h.brett = self; h.an = an[i]; h.position = Vector3(hebel_x(i), 0, 5.0); add_child(h); _h.append(h)
	for i in 5:
		var x := (i - 2) * 5.0; var m := Ent.glb("logik%d" % [0, 1, 2, 0][PLAN[i][0]]); m.position = Vector3(x, 0, -1.6); add_child(m); if PLAN[i][0] == 3: var n := Ent.glb("logik2"); n.position = Vector3(x, 0, -4.9); add_child(n)
		for k in range(1, PLAN[i].size()): var hx := hebel_x(PLAN[i][k]); var ex := x + ((k - 1.5) * 1.1 if PLAN[i].size() > 2 else 0.0); var zz := 1.2 + 0.45 * int(PLAN[i][k]); _draht([Vector3(hx + (0.35 if ex > hx else -0.35), 0, 4.5), Vector3(hx + (0.35 if ex > hx else -0.35), 0, zz), Vector3(ex, 0, zz), Vector3(ex, 0, -0.4)], PLAN[i][k], -1)
		var hin := -6.1 if PLAN[i][0] == 3 else -2.8; if PLAN[i][0] == 3: _draht([Vector3(x, 0, -2.7), Vector3(x, 0, -3.8)], -1, 100 + i)
		_draht([Vector3(x, 0, hin), Vector3(x, 0, -7.4 - 0.4 * absf(i - 2.0)), Vector3((i - 2) * 0.5, 0, -7.4 - 0.4 * absf(i - 2.0)), Vector3((i - 2) * 0.5, 0, -9.4)], -1, i)
	var l := Ent.glb("grosse_lampe"); l.position = Vector3(0, 0, -10.2); add_child(l); var lk := StaticBody3D.new(); lk.collision_layer = 1; lk.add_to_group("glatt"); l.add_child(lk); Ent.cyl(lk, 0.8, 2.6, 1.3); _lampe = l.get_node("lampen"); rechne()
func _draht(pts: Array, h: int, k: int) -> void: for i in pts.size() - 1: if (pts[i] as Vector3).distance_to(pts[i + 1]) > 0.05: var s := Strahl.neu(pts[i] + Vector3.UP * 0.09, pts[i + 1] + Vector3.UP * 0.09, 0.09, "gruen"); add_child(s); _dr.append([s, h, k])
func rechne() -> void:
	var w: Array = PLAN.map(func(q: Array) -> bool: return wert(q, an))
	for d: Array in _dr: var hell: bool = an[d[1]] if d[1] >= 0 else (w[d[2]] if d[2] < 100 else not w[d[2] - 100]); (d[0] as Strahl).set_instance_shader_parameter("an", 1.0 if hell else 0.05)
	var alle := w.all(func(q: bool) -> bool: return q); _lampe.set_instance_shader_parameter("an", 1.0 if alle else 0.0); if alle and not fertig: fertig = true; Sfx.play("bereit"); Sfx.at("light_on", _lampe.global_position, 2); Fx.burst("glow", _lampe.global_position + Vector3.UP * 2.0, 2.0); Game.level.fertig(gruppe)
func um(i: int) -> void: if not fertig: an[i] = not an[i]; _h[i].stell(an[i]); rechne()
class Umlegehebel extends StaticBody3D:
	var i := 0
	var an := false
	var brett: Logikplatine
	var _m: Node3D
	var _w := 0.0
	func _ready() -> void: collision_layer = 1 | 4; add_to_group("glatt"); add_to_group("hittable"); set_meta("pound_r", 1.7); set_meta("dash_r", 1.5); var m := Ent.glb("hebel"); m.scale = Vector3.ONE * 1.1; add_child(m); _m = m.get_node("hebel"); Ent.box(self, Vector3(1.54, 0.78, 1.1), Vector3(0, 0.39, 0)); _m.rotation.x = 0.55 if an else -0.55
	func stell(a: bool) -> void: an = a; create_tween().tween_property(_m, "rotation:x", 0.55 if an else -0.55, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Sfx.at("switch", global_position, 1, 0.0, 1.15 if an else 0.85); Fx.burst("funken", global_position + Vector3.UP * 1.2, 0.8)
	func hit(_kind: String, _by: Node3D) -> void: if _w <= 0.0: _w = 0.45; brett.um(i)
	func _process(dt: float) -> void: _w -= dt
