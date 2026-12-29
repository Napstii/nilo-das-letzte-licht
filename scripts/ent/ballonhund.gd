class_name Ballonhund
extends Grummel
## Hund aus Luftballons. Draufspringen schleudert Nilo hoch; ein Schuss oder eine Ohrfeige, und die Luft geht raus.
var _pfeif := -1.0
var _bahn := Vector3.ZERO
func _init() -> void: model = "ballonhund"; tempo = 5.6; sieht = 8.0; rest_fx = "gummi"; roam = 5.0
func _ready() -> void: super(); _m.scale = Vector3.ONE * 1.2
func _tritt(p: Nilo) -> void:
	if p.st == Nilo.S.POUND: _pfeifen(p); return
	p.bounce(5.4 if not Input.is_action_pressed("jump") else 6.2, "ballon", "jump3"); st = G.DIZZY; _t = 1.6; _cur = ""; _play("feder"); velocity = Vector3.ZERO
func hit(kind: String, by: Node3D) -> void: if st != G.DEAD: _pfeifen(by)
func _pfeifen(_by: Node3D) -> void:
	st = G.DEAD; remove_from_group("hittable"); collision_layer = 0; _pfeif = 0.0; Sfx.at("pfeif", global_position, 1, 0.04); if gruppe != "": Game.level.zaehl(gruppe)
func _physics_process(dt: float) -> void:
	super(dt); if _pfeif < 0.0: return
	_pfeif += dt; var a := _pfeif * 7.0 + home.x; global_position += (Vector3(sin(a) * 8.0, 3.4 + 2.0 * sin(a * 1.7), cos(a * 0.8) * 8.0)) * dt; _m.rotation = Vector3(a * 1.3, a, a * 0.7); _m.scale = Vector3.ONE * 1.2 * lerpf(1.0, 0.25, _pfeif / 1.3); if Engine.get_physics_frames() % 5 == 0: Fx.burst("dust", global_position, 0.6)
	if _pfeif > 1.3: _pfeif = -1.0; Fx.burst("gummi", global_position, 1.4); Sfx.at("plopp", global_position, 0, 0.1, 0.8); var u := global_position; Coin.spill(get_parent(), u, 3, home.y); queue_free()
