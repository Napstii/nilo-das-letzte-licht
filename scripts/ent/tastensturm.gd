class_name Tastensturm
extends Node3D
## Feld aus dunklen Tasten. Wo Nilo war, bricht die Taste weg. Zwoelf Punkte einsammeln, ohne sich den Rueckweg abzuschneiden.
@export var gruppe := "sturm"
@export var plan: Array[String] = []         ## . = nichts, o = Taste, p = Taste mit Punkt
const MASS := 3.4
var _t: Array = []                    ## [Koerper, Form, Modell, Punkt oder null, Zustand, Zeit, hat Punkt]
var _soll := 0
var _hat := 0
var _los := false
var geschafft := false
func _ready() -> void:
	for z in plan.size(): for x in plan[z].length():
		var c := plan[z][x]; if c == ".": continue
		var b := StaticBody3D.new(); b.collision_layer = 1; b.add_to_group("glatt"); b.add_to_group("fluechtig"); b.position = Vector3((x - (plan[z].length() - 1) * 0.5) * MASS, 0, z * MASS); add_child(b); var m := Ent.glb("taste_dunkel"); b.add_child(m); var k := Ent.box(b, Vector3(3.36, 0.9, 3.36), Vector3(0, 0.45, 0)); var q: Node3D = null; if c == "p": q = Ent.glb("punkt_gross"); q.position = Vector3(0, 1.35, 0); q.scale = Vector3.ONE * 0.8; b.add_child(q); _soll += 1
		_t.append([b, k, m, q, 0, 0.0, c == "p"])
func _neu() -> void:
	_los = false; _hat = 0
	for q: Array in _t: q[4] = 0; q[5] = 0.0; (q[1] as CollisionShape3D).disabled = false; var m: Node3D = q[2]; m.visible = true; m.position = Vector3.ZERO; m.rotation = Vector3.ZERO; m.scale = Vector3.ONE * 0.01; create_tween().tween_property(m, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); if q[3]: q[3].visible = true
	Sfx.at("appear", global_position, -4)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	var da := false; var l := to_local(p.global_position); var nah := l.y > -3.0 and l.y < 12.0 and absf(l.x) < 24.0 and l.z > -5.0 and l.z < plan.size() * MASS + 3.0
	for q: Array in _t:
		var b: StaticBody3D = q[0]; var d := p.global_position - b.global_position
		if q[3] and q[3].visible: q[3].rotation.y += dt * 2.0; if d.length() < 2.0 and absf(d.x) < 1.3 and absf(d.z) < 1.3: q[3].visible = false; _hat += 1; _los = true; Sfx.play("coin", -2, 0.0, 0.7 + 0.04 * _hat); Fx.burst("spark", b.global_position + Vector3.UP * 1.4); Game.hud.zaehler(_hat, _soll); if _hat >= _soll and not geschafft: geschafft = true; Sfx.play("bereit"); Fx.burst("konfetti", p.global_position + Vector3.UP, 1.4); Game.level.fertig(gruppe)
		if q[4] == 0 and p.is_on_floor() and absf(d.x) < 1.6 and absf(d.z) < 1.6 and absf(d.y - 0.9) < 0.35: q[4] = 1; q[5] = 0.0; _los = true; Sfx.at("tippen", b.global_position, -5, 0.05)
		if q[4] == 0: continue
		q[5] += dt; var m: Node3D = q[2]
		if q[4] == 1: m.position = Vector3(sin(q[5] * 70.0) * 0.03, -0.12 * minf(1.0, q[5] * 4.0), 0); if q[5] > 0.75: q[4] = 2; q[5] = 0.0; (q[1] as CollisionShape3D).disabled = true; Sfx.at("pixel", b.global_position, -9, 0.08)
		if q[4] == 2 and m.visible: m.position.y -= dt * (4.0 + q[5] * 26.0); m.rotation.x += dt * 1.6; m.visible = q[5] < 1.2
	if _los and not nah and p.is_on_floor() and not p._dead: _neu(); if _hat < _soll and not geschafft: Game.level.merk_text("sturm")
