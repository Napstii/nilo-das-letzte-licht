class_name Muschel
extends StaticBody3D
## Riesenmuschel. Beim Hupen klappt sie fuenf Sekunden auf, dann schnappt sie zu. Wer dann noch drinsteckt, fliegt hinaus
@export var art := 0
@export var inhalt := "perle"         ## perle, knoepfe, flamme, nichts
@export var gruppe := ""              ## Perlenaufgabe, zu der sie gehoert
@export var sek := 5.0
const AUF := 1.05
var auf := 0.0                        ## 0 zu, 1 offen
var _rest := 0.0
var _o: Node3D
var _k: CollisionShape3D
var _p: Perle
var _t := 0.0
var _leer := false
func _ready() -> void:
	collision_layer = 1; add_to_group("hupbar"); add_to_group("glatt"); add_to_group("hittable"); set_meta("dash_r", 1.5); var m := Ent.glb("riesenmuschel%d" % art); add_child(m); _o = m.find_child("oben", true, false); _t = position.x
	var u := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 1.35; s.height = 0.70; u.shape = s; u.position = Vector3(0, -0.02, 1.45); add_child(u); _k = CollisionShape3D.new(); var d := CylinderShape3D.new(); d.radius = 1.50; d.height = 0.9; _k.shape = d; _k.position = Vector3(0, 0.95, 1.45); add_child(_k)
	if inhalt == "perle": _p = Perle.new(); _p.gross = 1.25; _p.position = Vector3(0, 1.0, 1.50); _p.zu = true; add_child(_p); _p.genommen.connect(_perle); if gruppe != "": add_to_group("g_" + gruppe)
	if inhalt == "perle" and gruppe != "" and Game.geloest(gruppe): _leer = true; _p.zeig(false)
func mitte() -> Vector3: return to_global(Vector3(0, 0.8, 1.45))
func hit(kind: String, _by: Node3D) -> void:
	if kind == "dash" and auf < 0.1: Sfx.at("gummi", mitte(), -4, 0.06, 0.7); _wackel()
func hupe(_von: Vector3, _d: float) -> void:
	if _rest <= 0.0: Sfx.at("muschel_auf", mitte(), -2, 0.05); Fx.burst("blubber", mitte(), 1.6)
	_rest = sek
func _wackel() -> void: var t := create_tween(); t.tween_property(self, "scale", Vector3(1.05, 0.94, 1.05), 0.07); t.tween_property(self, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK)
func _physics_process(dt: float) -> void:
	_t += dt; var vor := _rest; _rest -= dt; var ziel := 1.0 if _rest > 0.0 else 0.0
	if vor > 1.2 and _rest <= 1.2: Sfx.at("muschel_zu", mitte(), -8, 0.0, 1.5)
	var z := ziel; if _rest > 0.0 and _rest < 1.2: z = 0.82 + 0.10 * sin(_t * 26.0)          # kurz vorher zittert sie
	var a := auf; auf = move_toward(auf, z, dt * (5.0 if ziel > 0.5 else 6.5)); _o.rotation.x = -AUF * auf - 0.02 * maxf(0.0, sin(_t * 1.7)) * (1.0 - auf)
	_k.disabled = auf > 0.55; if _p: _p.zu = auf < 0.45
	if a >= 0.5 and auf < 0.5 and ziel < 0.5: _zu()
func _zu() -> void:
	Sfx.at("muschel_zu", mitte(), -1, 0.05); Fx.burst("blubber", mitte(), 1.2); var p := Game.player; if p == null: return
	var q := to_local(p.schwimm.mitte()) - Vector3(0, 0.8, 1.45)
	if Vector2(q.x, q.z).length() < 1.7 and absf(q.y) < 1.15: p.hurt(mitte() - global_basis.z * 2.0, 9.0); p.global_position = to_global(Vector3(q.x * 0.5, 0.5, 3.6)); p.velocity = global_basis.z * 9.0 + Vector3.UP * 2.0
func _perle(_q: Perle) -> void:
	_leer = true; if gruppe != "": Game.level.zaehl(gruppe)
	else: Game.buttons += 5; Game.changed.emit()
