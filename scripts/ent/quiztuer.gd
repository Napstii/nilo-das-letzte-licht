class_name Quiztuer
extends Node3D
## Eine von drei Tueren. Hinter der richtigen haengt das Licht, hinter den anderen wartet ein Boxhandschuh.
@export var farbe := 0
@export var richtig := false
@export var gruppe := "tueren"
@export_multiline var schild := ""
var _t: Node3D
var _offen := false
var _f: Node3D
func _ready() -> void:
	add_child(Ent.glb("tuerrahmen")); _t = Ent.glb("tuer%d" % farbe); _t.position = Vector3(-1.12, 0, 0); add_child(_t); var b := StaticBody3D.new(); add_child(b); for s: float in [-1.35, 1.35]: Ent.box(b, Vector3(0.36, 3.5, 0.7), Vector3(s, 1.75, 0))
	Ent.box(b, Vector3(3.0, 0.5, 0.7), Vector3(0, 3.45, 0)); Ent.box(b, Vector3(2.4, 3.2, 0.12), Vector3(0, 1.6, -0.22))
	add_to_group("greifbar"); var a := Area3D.new(); a.collision_layer = 0; a.collision_mask = 2; add_child(a); Ent.box(a, Vector3(2.6, 2.2, 3.4), Vector3(0, 1.1, 1.9)); a.body_entered.connect(func(q: Node3D) -> void: if q is Nilo and not _offen: Game.hint.emit(schild)); a.body_exited.connect(func(q: Node3D) -> void: if q is Nilo and Game.hud._note_raw == schild: Game.hint.emit(""))
	if richtig and Game.geloest(gruppe): _offen = true; _t.rotation.y = -1.9
	_f = Ent.glb("klatschhand"); _f.scale = Vector3.ONE * 3.2; _f.position = Vector3(0, 1.2, -0.5); _f.visible = false; add_child(_f)
func griff() -> Vector3: return to_global(Vector3(0.75, 1.5, 0.15))
func art_griff() -> String: return "ziehen"
func greif_bereit() -> bool: return not _offen and to_local(Game.player.global_position).z > 0.4
func gegriffen(p: Nilo) -> void:
	_offen = true; Game.hint.emit(""); Sfx.at("tuer", global_position, 0, 0.05); var t := create_tween(); t.tween_property(_t, "rotation:y", -1.9, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if richtig: Fx.burst("konfetti", global_position + Vector3.UP * 2.0, 1.4); Sfx.play("bereit"); Game.level.fertig(gruppe); return
	await get_tree().create_timer(0.35).timeout; _f.visible = true; var u := create_tween(); u.tween_property(_f, "position:z", 4.6, 0.12); u.tween_interval(0.35); u.tween_property(_f, "position:z", -0.5, 0.5); Sfx.at("spring", global_position, 3, 0.0, 0.7); var q := to_local(p.global_position)
	if q.z < 6.5 and absf(q.x) < 1.6 and q.y < 2.5: Sfx.at("hand_klatsch", p.global_position, 3, 0.0, 0.6); Game.cam.shake(0.5); Game.buzz(80, 0.9); p.bounce(3.0, "bounce", "hurt"); p.velocity += global_basis.z * 13.0; p._lock_air = 0.5
	Game.level.tuer_text(); await u.finished; _f.visible = false; var w := create_tween(); w.tween_property(_t, "rotation:y", 0.0, 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT); await w.finished; _offen = false
