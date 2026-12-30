class_name Virling
extends Grummel
## Virenkind: huepft herum und kopiert sich einmal, wenn man draufspringt. Die beiden Kleinen sind dann endgueltig weg.
@export var klein := false
@export var bande := ""                ## sind alle einer Bande weg, ist die Aufgabe geloest
var _hop := 0.0
func _init() -> void: model = "virling"; tempo = 4.6; sieht = 9.0; rest_fx = "pixel"; roam = 3.5
func _ready() -> void:
	super(); if bande != "": add_to_group("b_" + bande); if Game.geloest(bande): Ent.weg(self)
	_m.scale = Vector3.ONE * (0.85 if klein else 1.45); set_meta("pound_r", 1.0)
func _zaehlt() -> bool: return super() or bande != ""
func _lauf(dt: float) -> float: _hop += dt; _m.position.y = absf(sin(_hop * 7.5)) * (0.30 if klein else 0.55); return tempo * (1.15 if klein else 1.0)
func _die() -> void:
	if st == G.DEAD: return
	if not klein:
		for s: float in [-1.0, 1.0]:
			var v := Virling.new(); v.klein = true; v.bande = bande; v.roam = roam; var a := randf() * TAU; get_parent().add_child(v); v.global_position = global_position + Vector3(cos(a), 0.15, sin(a)) * 0.6 * s; v.home = home; v.st = G.DIZZY; v._t = 1.7; v.velocity = Vector3(cos(a) * s * 5.0, 6.0, sin(a) * s * 5.0); v.reset_physics_interpolation()
		Fx.burst("pixel", global_position + Vector3.UP * 0.7, 1.4); Sfx.at("pixel", global_position, 0, 0.05)
	super(); if bande == "": return
	var noch := 0; for q: Virling in get_tree().get_nodes_in_group("b_" + bande): if q.st != G.DEAD: noch += 1 if q.klein else 3      # ein grosses und die zwei kleinen, die daraus werden
	Game.level.rest(bande, noch, 1); if not klein: Game.level.merk_text("kinder")
