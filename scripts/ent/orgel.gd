class_name Orgel
extends Node3D
## Drehorgel: an der Kurbel ziehen, dann spielt sie eine Tonfolge vor. Nilo huepft sie auf den vier Trommeln nach. Drei Runden.
@export var gruppe := "orgel"
@export var trommeln: Array[NodePath] = []
const RUNDEN := [3, 5, 6]
const LIED := [0, 2, 1, 3, 2, 0, 1, 1, 3, 2, 0, 3]
var fertig := false
var _k: Node3D
var _tr: Array = []
var _runde := 0
var _folge: Array = []
var _i := -1                    ## naechster erwarteter Ton, -1 = es laeuft nichts
var _spielt := false
var _ruhe := 0.0
func _ready() -> void:
	var m := Ent.glb("orgel"); add_child(m); _k = m.get_node("kurbel"); add_to_group("greifbar"); for q in trommeln: var t := get_node(q) as Klangtrommel; t.orgel = self; _tr.append(t)
func griff() -> Vector3: return _k.global_position
func art_griff() -> String: return "ziehen"
func greif_bereit() -> bool: return not _spielt and not fertig
func gegriffen(_p: Nilo) -> void: Game.level.orgel_text(""); _vorspiel()
func _vorspiel() -> void:
	_spielt = true; _i = -1; _folge = LIED.slice(_runde * 4, _runde * 4 + RUNDEN[_runde]) if _runde < 2 else [3, 2, 0, 3, 1, 2]; var t := create_tween(); t.tween_property(_k, "rotation:x", _k.rotation.x + TAU * 2.0, 1.0).set_trans(Tween.TRANS_SINE); Sfx.at("ratchet", global_position, 0, 0.0, 0.8); await get_tree().create_timer(1.0).timeout
	for n: int in _folge: (_tr[n] as Klangtrommel).klingt(); await get_tree().create_timer([0.62, 0.54, 0.46][_runde]).timeout
	_spielt = false; _i = 0; _ruhe = 0.0; Game.level.orgel_text("Jetzt du! Spring auf die Trommeln, in derselben Reihenfolge.")
func getrommelt(n: int) -> void:
	if fertig or _spielt or _i < 0: return
	_ruhe = 0.0
	if n != _folge[_i]:
		_i = -1; _spielt = true; Sfx.play("daneben", -3); Game.level.orgel_text("Das war die falsche Trommel. Hör noch mal zu!"); await get_tree().create_timer(1.6).timeout; _vorspiel(); return
	_i += 1; Game.hud.zaehler(_i, _folge.size()); if _i < _folge.size(): return
	_i = -1; _runde += 1; Fx.burst("konfetti", global_position + Vector3.UP * 3.0, 1.2); Sfx.play("bereit", -2)
	if _runde >= RUNDEN.size(): fertig = true; Game.level.orgel_text(""); Game.level.fertig(gruppe); return
	_spielt = true; Game.level.orgel_text("Richtig! Die nächste Melodie ist etwas länger."); await get_tree().create_timer(1.8).timeout; _vorspiel()
func _process(dt: float) -> void:
	if _i < 0 or Game.player == null: return
	_ruhe += dt; if _ruhe > 14.0 or Game.player.global_position.distance_to(global_position) > 26.0: _i = -1; Game.level.orgel_text("")
