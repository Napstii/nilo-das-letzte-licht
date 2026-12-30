class_name Rolltor
extends Node3D
## Rollladen am Tunnel der Hochbahn. Er geht nur fuer den Zug hoch, zu Fuss kommt man nicht hinein. Gleis entlang der x-Achse.
const HOCH := 6.85
const UNTEN := -0.55
@export var vorlauf := 17.0           ## so weit vor dem Zug faengt er an zu oeffnen
var offen := 0.0
var _b: AnimatableBody3D
var _k: CollisionShape3D
var _zug: Hochbahn
var _war := false
var _l: Array[MeshInstance3D] = []
func _ready() -> void:
	var m := Ent.glb("rolltor"); add_child(m); var r := StaticBody3D.new(); r.collision_layer = 1; r.add_to_group("glatt"); add_child(r)
	for s: float in [-1.0, 1.0]: Ent.box(r, Vector3(0.9, 7.9, 0.55), Vector3(0, 3.35, 2.55 * s))
	Ent.box(r, Vector3(1.3, 1.15, 5.9), Vector3(0, 6.92, 0)); _b = AnimatableBody3D.new(); _b.collision_layer = 1; _b.sync_to_physics = false; _b.add_to_group("glatt"); add_child(_b); _k = Ent.box(_b, Vector3(0.34, HOCH, 4.6), Vector3(0, UNTEN + HOCH * 0.5, 0)); for i in 17: _l.append(m.find_child("l%d" % i, true, false))
	_zug = get_parent().get_node_or_null("Hochbahn")
## Kommt der Zug auf das Tor zu oder faehrt er gerade hindurch?
func noetig() -> bool:
	if _zug == null: return false
	for i in _zug._w.size(): var l := _zug._w[i].global_transform.affine_inverse() * global_position; if absf(l.z) < 5.0 and absf(l.x) < 6.6 or i == 0 and absf(l.z) < 4.0 and l.x < 0.0 and l.x > -vorlauf: return true
	return false
## Die Lamellen fahren hoch und verschwinden oben im Kasten auf der Rolle
func _physics_process(dt: float) -> void:
	var auf := noetig(); if auf != _war: _war = auf; Sfx.at("tuer", global_position, -6, 0.0, 0.8)
	if not auf and Game.player: var d := to_local(Game.player.global_position); if absf(d.x) < 0.9 and absf(d.z) < 2.6 and d.y > -1.0 and d.y < 6.0 and offen > 0.05: auf = true       # niemand wird eingeklemmt
	var alt := offen; offen = move_toward(offen, 1.0 if auf else 0.0, dt * (1.5 if auf else 1.1)); if offen == alt and alt > 0.0 and alt < 1.0: return
	var h := 6.9 * offen * offen * (3.0 - 2.0 * offen); for i in _l.size(): _l[i].position.y = UNTEN + HOCH * i / 17.0 + h; _l[i].visible = _l[i].position.y < 6.6
	var r := maxf(0.1, HOCH - h); (_k.shape as BoxShape3D).size.y = r; _k.position.y = UNTEN + HOCH - r * 0.5
