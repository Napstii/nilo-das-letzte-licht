class_name Bettor
extends Node3D
## Zwei Bettpfosten bewachen die Himmelstreppe. Mit genug Lichtern haengen sie die Kordel aus und schlafen danach im Stehen ein.
## Ursprung = Mitte vor der untersten Stufe, die Treppe geht nach -z hinauf.
const SPERRE := Vector3(9.0, 80.0, 33.0)       ## die ganze Treppe ist zu, sonst springt einer von der Seite drauf
var offen := false
var _b: StaticBody3D
var _kordel: Node3D
var wache: Array[Volk] = []
func _ready() -> void:
	_kordel = Node3D.new(); _kordel.position = Vector3(-2.38, 0, 0.0); add_child(_kordel); var k := Ent.glb("absperrkordel"); k.scale = Vector3(1.25, 1.0, 1.25); k.position.x = 2.38; _kordel.add_child(k)
	for i in 2: var v := Volk.new(); v.modell = "bettwache"; v.form = 7; v.wer = ["Pfosten Links", "Pfosten Rechts"][i]; v.rolle = "wache%d" % i; v.laune = "gaehn" if i == 0 else "idle"; v.position = Vector3([-2.85, 2.85][i], 0, 0.0); v.name = "Wache%d" % i; wache.append(v); add_child(v)
	_b = StaticBody3D.new(); _b.collision_layer = 1; _b.add_to_group("glatt"); _b.add_to_group("duenn"); add_child(_b); Ent.box(_b, SPERRE, Vector3(0, SPERRE.y * 0.5 - 8.0, -SPERRE.z * 0.5 - 0.25))
	if Game.flags.has("bettor"): auf(0.0)
func _physics_process(_dt: float) -> void:
	var p := Game.player; if offen or p == null or Game.state != Game.State.PLAY or Game.light_count(Game.world) < Traum.TOR or not p.is_on_floor(): return
	var d := p.global_position - global_position; if Vector2(d.x, d.z).length() < 7.0 and absf(d.y) < 2.5: offen = true; Game.level.bettor(self)
func auf(sek := 0.8) -> void:
	offen = true; _b.collision_layer = 0; for v in wache: v.laune = "schlaf"
	if sek <= 0.0: _kordel.visible = false; return
	Sfx.at("seil", global_position + Vector3.UP, 0, 0.0, 1.2); var t := create_tween(); t.tween_property(_kordel, "scale", Vector3(0.06, 1.0, 1.0), sek).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN); t.tween_callback(func() -> void: _kordel.visible = false)
