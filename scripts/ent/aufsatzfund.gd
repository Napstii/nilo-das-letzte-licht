class_name AufsatzFund
extends Area3D
## Ein verlorener Aufsatz fuer N0L1
@export var id := "kugeln"
var _m: Node3D
var _i: Node3D                 ## das Modell selbst, zum Drehen in die Mitte gerueckt
var _t := 0.0
var _weg := false
func _ready() -> void:
	if id in Game.aufsaetze: Ent.weg(self); return
	add_to_group("aufsatzfund"); collision_layer = 0; collision_mask = 2; Ent.sphere(self, 0.95, 0.6); _m = Node3D.new(); _i = Aufsaetze.modell(id); _i.position = Aufsaetze.LISTE[id].get("mitte", Vector3.ZERO); _m.add_child(_i); _m.scale = Vector3.ONE * 1.7; add_child(_m)
	var o := OmniLight3D.new(); o.position.y = 0.8; o.omni_range = 4.0; o.light_color = Color(0.45, 1.0, 0.9); o.light_energy = 1.1; add_child(o); body_entered.connect(func(b: Node3D) -> void: if b is Nilo: _nimm())
func _process(dt: float) -> void:
	if _weg: return
	_t += dt; _m.rotation.y = _t * 1.5; _m.position.y = 0.42 + 0.09 * sin(_t * 2.1); if fmod(_t, 1.1) < dt and Game.player and Game.player.global_position.distance_to(global_position) < 26.0: Fx.burst("blasen", global_position + Vector3.UP * 0.7, 0.7)
func _nimm() -> void:
	if _weg or Game.state != Game.State.PLAY: return
	if not Game.n0l1: Game.hint.emit("Das ist ein Teil von einer Maschine.\nVielleicht liegt die ja hier in der Nähe."); await get_tree().create_timer(4.0).timeout; if Game.hud._note_raw.begins_with("Das ist ein Teil"): Game.hint.emit("")
	if _weg or not Game.n0l1 or Game.state != Game.State.PLAY: return
	_weg = true; Game.neuer_aufsatz(id); if Game.level.fast: Game.player.n0l1.setze(id); queue_free(); return
	(Game.level.story as Regie).aufsatz_szene(self)
