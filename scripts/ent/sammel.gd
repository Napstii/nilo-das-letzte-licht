class_name Sammel
extends Area3D
## Teil einer Suchaufgabe: Kirschen aufsammeln, durch Donuts springen, Kerzen anzuenden (art = nimm, tor, kerze)
@export var gruppe := ""
@export var model := "kirsche"
@export var art := "nimm"
@export var gross := 0.5
var fertig := false
var _m: Node3D
var _t := 0.0
var _fl: Node3D
func _ready() -> void:
	if art == "nimm" and Game.geloest(gruppe): Ent.weg(self); return
	collision_layer = 8 if art == "kerze" else 0; collision_mask = 2; add_to_group("g_" + gruppe); _m = Ent.glb(model); _m.scale = Vector3.ONE * gross; add_child(_m); _t = position.x
	match art:
		"nimm": Ent.sphere(self, 1.0, 0.5)
		"tor": var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 1.75 * gross; s.height = 0.5; c.shape = s; c.rotation.x = PI / 2; c.position.y = 2.6 * gross; add_child(c)
		"kerze": Ent.cyl(self, 1.3, 7.5 * gross, 3.9 * gross); _fl = _m.find_child("flamme*", true, false); _fl.visible = false; add_to_group("hittable"); set_meta("pound_r", 0.0); set_meta("dash_r", 0.0); var b := StaticBody3D.new(); add_child(b); Ent.cyl(b, 0.45 * gross, 6.0 * gross, 3.0 * gross)
	body_entered.connect(func(n: Node3D) -> void: if n is Nilo and art != "kerze": _ok())
	if art == "kerze" and Game.geloest(gruppe): fertig = true; _brennt()
func hit(kind: String, _by: Node3D) -> void: if kind == "funke" and art == "kerze": _ok()
func _ok() -> void:
	if fertig or Game.state != Game.State.PLAY: return
	fertig = true; Game.level.zaehl(gruppe); Fx.burst("spark", global_position + Vector3.UP * (6.6 if art == "kerze" else 1.0) * gross, 1.2); Game.buzz(25, 0.5)
	match art:
		"nimm": Sfx.play("coin", -2, 0.0, 0.6); var t := create_tween().set_parallel(); t.tween_property(_m, "scale", Vector3.ZERO, 0.25); t.tween_property(_m, "position:y", 1.2, 0.25); t.chain().tween_callback(queue_free)
		"tor": Sfx.play("whoosh", -3); Sfx.play("coin", -2, 0.0, 0.7)
		"kerze": Sfx.play("funke", 0); _brennt()
func _brennt() -> void: _fl.visible = true; remove_from_group("hittable"); var o := OmniLight3D.new(); o.position.y = 6.9 * gross; o.light_color = Color(1.0, 0.62, 0.28); o.light_energy = 2.0; o.omni_range = 7.0; add_child(o)
func _process(dt: float) -> void:
	_t += dt
	if art == "nimm" and not fertig: _m.rotation.y = _t * 1.4; _m.position.y = 0.10 + 0.08 * sin(_t * 2.2)
	elif _fl and _fl.visible: _fl.scale = Vector3(1.0 + 0.08 * sin(_t * 17.0), 1.0 + 0.10 * sin(_t * 13.0), 1.0 + 0.08 * sin(_t * 19.0))
