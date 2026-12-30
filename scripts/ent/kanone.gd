class_name Kanone
extends Area3D
## Knallbonbon-Kanone: hineinspringen, warten, fliegen.
@export var ziel := Vector3.ZERO
@export var hoch := 16.0
var _r: Node3D
var _t := -1.0
func _ready() -> void:
	collision_layer = 0; collision_mask = 2; var m := Ent.glb("knallkanone"); m.scale = Vector3.ONE * 1.25; add_child(m); _r = m.get_node("rohr"); Ent.cyl(self, 0.95, 0.9, 3.55); body_entered.connect(_rein)
	var b := StaticBody3D.new(); add_child(b); Ent.cyl(b, 1.75, 0.35, 0.0); for i in 10: var a := TAU * i / 10.0; var c := Ent.box(b, Vector3(0.62, 2.5, 0.18), Vector3(sin(a) * 1.02, 2.05, cos(a) * 1.02)); c.rotation.y = a
func bahn(k: float) -> Vector3: var a := global_position + Vector3.UP * 2.4; return a.lerp(ziel, k) + Vector3.UP * hoch * 4.0 * k * (1.0 - k)
func _rein(b: Node3D) -> void:
	if not b is Nilo or _t >= 0.0 or Game.state != Game.State.PLAY or b._dead: return
	_t = 0.0; var p: Nilo = b; p.stage(global_position + Vector3.UP * 1.3, p.yaw); p.play("idle", 0.1); Sfx.play("land"); var d := ziel - global_position; var yaw := atan2(d.x, d.z); Game.cam.yaw = yaw + PI; _r.rotation = Vector3.ZERO
	var t := create_tween(); t.tween_property(_r, "rotation", (Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, 0.55)).get_euler(), 0.6).set_trans(Tween.TRANS_BACK).set_delay(0.2)
	for i in 5: await get_tree().create_timer(0.16).timeout; Sfx.play("tick", -2, 0.0, 0.9 + i * 0.1)
	Sfx.play("knall"); Game.cam.shake(0.8); Game.buzz(140, 1.0); Fx.burst("konfetti", global_position + Vector3.UP * 3.4, 1.6); Fx.burst("land", global_position + Vector3.UP * 3.0, 1.6); p.yaw = yaw; p.play("jump3", 0.05); p.inv = 0.0
	var dauer := sqrt(8.0 * hoch / 22.0); var k := 0.0; var alt := bahn(0.0)
	while k < 1.0:
		await get_tree().physics_frame; var dt := 1.0 / Engine.physics_ticks_per_second; k += dt / dauer
		if p.st != Nilo.S.LOCK: _t = -1.0; _r.rotation = Vector3.ZERO; return          # mitten im Flug ueber die Karte weggereist
		if k > 0.96: break
		alt = p.global_position; p.global_position = bahn(k); p.velocity = (p.global_position - alt) / dt; if k > 0.45: p.play("hover", 0.3)
	p._still = false; p.st = Nilo.S.NORMAL; p._hover = Nilo.HOVER; p.velocity = Vector3(d.x, 0, d.z).normalized() * 3.0 + Vector3.DOWN * 8.0; create_tween().tween_property(_r, "rotation", Vector3.ZERO, 0.8).set_trans(Tween.TRANS_SINE); await get_tree().create_timer(0.8).timeout; _t = -1.0
