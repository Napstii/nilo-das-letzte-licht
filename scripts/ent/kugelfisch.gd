class_name Kugelfisch
extends Wassertier
## Aufziehfisch. Kommt Nilo zu nah, plustert er sich auf und sticht. Nur solange er schlank ist, erwischt ihn die Drehung
@export var art := 0
enum K { STREIFT, WARNT, PRALL, MUEDE, SAUST }
var st := K.STREIFT
var prall := 0.0
var _a: Node3D
var _b: Node3D
var _sw: Node3D
var _fl: Node3D
var _fr: Node3D
var _ge: Node3D
var _sl: Node3D
var _z := 0.0
func _ready() -> void:
	bau("kugelfisch%d" % art, 0.5); _a = teil("schlank"); _b = teil("prall"); _sw = teil("schwanz"); _fl = teil("flosse_l"); _fr = teil("flosse_r"); _ge = teil("gesicht"); _sl = teil("schluessel"); teil("nummer").visible = false; add_to_group("hupbar"); _form(0.0)
func hupe(von: Vector3, d: float) -> void:
	if tot or stop.steht: return
	if st != K.PRALL: _plustern()
	_z = 0.0; velocity = (global_position - von).normalized() * lerpf(11.0, 5.0, d / 12.0)
func _plustern() -> void: st = K.PRALL; _z = 0.0; Sfx.at("plustern", global_position, -4, 0.06)
func _form(k: float) -> void:
	prall = k; _b.visible = k > 0.15; _a.visible = k < 0.55; _b.scale = Vector3.ONE * lerpf(0.42, 1.0, k); _a.scale = Vector3.ONE * lerpf(1.0, 1.25, k); _ge.position.z = lerpf(0.56, 0.86, k); _ge.scale = Vector3.ONE * lerpf(1.0, 1.25, k); _sw.position.z = -lerpf(0.58, 0.88, k); _sl.position.y = lerpf(0.38, 0.84, k); _fl.position.x = lerpf(0.33, 0.84, k); _fr.position.x = -_fl.position.x
func _physics_process(d: float) -> void:
	if tot and st != K.SAUST or not nah(): return
	var dt := stop.dt(d); if dt <= 0.0: return
	t += dt; _z += dt; var s := 16.0 if st in [K.WARNT, K.SAUST] else 7.0; _sw.rotation.y = sin(t * s) * 0.5; _fl.rotation.y = sin(t * s * 1.3) * 0.4; _fr.rotation.y = -_fl.rotation.y; _sl.rotation.y += dt * (2.0 if st != K.PRALL else 0.0)
	var n := zu_nilo(); var ab := n.length() if n != Vector3.INF else 99.0; var ziel := 0.0
	match st:
		K.STREIFT:
			streife(dt, 1.7); schau(velocity, dt, 3.0)
			if ab < 4.2 and frei_zu(global_position + n): st = K.WARNT; _z = 0.0
		K.WARNT: fahre(Vector3.ZERO, dt); schau(n, dt, 9.0); ziel = 0.18 + 0.10 * sin(_z * 40.0); if _z > 0.42: _plustern()
		K.PRALL:
			ziel = 1.0; fahre(n.normalized() * 1.9 if ab < 9.0 else Vector3.ZERO, dt, 1.5); schau(n if ab < 9.0 else velocity, dt, 3.0); if _z > 2.6: st = K.MUEDE; _z = 0.0; Sfx.at("plustern", global_position, -9, 0.0, 1.6); Fx.burst("blubber", global_position, 1.4)
		K.MUEDE: fahre(Vector3.ZERO, dt); ziel = 0.0; if _z > 1.5: st = K.STREIFT; _z = 0.0
		K.SAUST: pass
	if st != K.SAUST: _form(move_toward(prall, ziel, dt * (6.0 if ziel > prall else 3.0)))
	if prall > 0.5 and beruehrt(0.95): Game.player.hurt(global_position, 9.0)
	elif prall <= 0.5 and st in [K.STREIFT, K.WARNT] and beruehrt(0.55): _plustern()
func hit(kind: String, by: Node3D) -> void:
	if tot: return
	if prall > 0.5 and not stop.steht: velocity = (global_position - by.global_position).normalized() * 12.0; Sfx.at("gummi", global_position, -2, 0.08, 0.8); _z = minf(_z, 1.6); return
	_luft(by)
## Ohne Stacheln geht ihm die Luft aus: Er saust im Zickzack davon
func _luft(by: Node3D) -> void:
	st = K.SAUST; tot = true; stop.frei(); remove_from_group("hittable"); remove_from_group("hupbar"); collision_layer = 0; Game.cam.shake(0.15); Game.buzz(30, 0.7); Fx.hitstop(0.04); Sfx.at("zisch", global_position, 0, 0.06); var ri := (global_position - by.global_position).normalized(); _form(0.3)
	for i in 5:
		ri = (ri + Vector3(randf_range(-1, 1), randf_range(-0.2, 1), randf_range(-1, 1)) * 0.9).normalized(); var w := create_tween(); w.tween_property(self, "global_position", global_position + ri * 1.5, 0.11); w.parallel().tween_property(m, "rotation", Vector3(randf() * 6.0, randf() * 6.0, 0), 0.11); w.parallel().tween_method(_form, prall, maxf(0.0, prall - 0.07), 0.11); Fx.burst("blubber", global_position, 0.9); await w.finished
	if gruppe != "": Game.level.zaehl(gruppe)
	Sfx.at("gummi", global_position, -3, 0.05, 1.5); Fx.burst("stuff", global_position); Coin.spill(get_parent(), global_position, 3, global_position.y - 1.0); queue_free()
