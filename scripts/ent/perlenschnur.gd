class_name Perlenschnur
extends Node3D
## Spur aus Perlen quer durchs Becken. Immer nur die naechsten zwei sind zu sehen, und die vordere verblasst schnell
@export var punkte: PackedVector3Array = []
@export var abstand := 8.5
@export var tempo := 10.6                       ## so schnell muss man im Schnitt sein
@export var gruppe := "schnur"
var laeuft_ := false
var dran := 0
var rest := 0.0
var _o: PackedVector3Array = []
var _pe: Array[Perle] = []
var _ge := false
func laeuft() -> bool: return laeuft_
func _ready() -> void:
	add_to_group("laeuft"); var f := Stroemung.fein(punkte, 0.5); var w := 0.0; _o.append(f[0])
	for i in range(1, f.size()): w += f[i].distance_to(f[i - 1]); if w >= abstand: w = 0.0; _o.append(f[i])
	for i in 2: var p := Perle.new(); p.gross = 1.7 - i * 0.6; add_child(p); _pe.append(p)
	_pe[0].genommen.connect(_nimm); _reihe()
func zahl() -> int: return _o.size()
func frist(i: int) -> float: return _o[i].distance_to(_o[i - 1]) / tempo + 0.55 if i > 0 else 0.0
func _reihe() -> void:
	_pe[0].zeig(true); _pe[0].global_position = _o[dran]; _pe[1].da = false; _pe[1].visible = laeuft_ and dran + 1 < _o.size(); _pe[1]._m.scale = Vector3.ONE * 0.8; if _pe[1].visible: _pe[1].global_position = _o[dran + 1]
func _nimm(_p: Perle) -> void:
	if dran == 0: laeuft_ = true; Game.level.merk_text("schnur_los")
	dran += 1; Game.hud.zaehler(dran, _o.size()); Fx.ring(_o[dran - 1], 1.6, 0.35, Color(1.0, 0.95, 0.85))
	if dran >= _o.size():
		laeuft_ = false; dran = 0; Sfx.play("bereit"); Fx.burst("konfetti", Game.player.schwimm.mitte(), 1.8); Game.buzz(40, 0.7); if not Game.geloest(gruppe): Game.level.fertig(gruppe)
		await get_tree().create_timer(3.0, false).timeout; if not laeuft_: _reihe()
		return
	rest = frist(dran); await get_tree().create_timer(0.05, false).timeout; if laeuft_: _reihe(); _pe[0]._m.scale = Vector3.ONE * 1.7
func _physics_process(dt: float) -> void:
	if not laeuft_: return
	var p := Game.player; rest -= dt; var k := clampf(rest / frist(dran), 0.0, 1.0); if _pe[0].da: _pe[0]._m.scale = Vector3.ONE * lerpf(0.35, 1.7, k)
	if rest <= 0.0 or p._dead: laeuft_ = false; dran = 0; Sfx.play("daneben", -4); if _pe[0].da: Fx.burst("glow", _pe[0].global_position, 0.8)
	if rest <= 0.0 and not laeuft_: Game.level.merk_text("schnur_weg", _letzte, _o.size()); _reihe(); if _letzte > 4: _zurueck(p)
	_letzte = dran
var _letzte := 0
## Nach einem langen Stueck nicht den ganzen Weg zurueckschwimmen muessen
func _zurueck(p: Nilo) -> void:
	await get_tree().create_timer(0.7, false).timeout; if p._dead or Game.state != Game.State.PLAY or laeuft_ or not is_inside_tree(): return
	await Game.hud.iris_out(0.25); if p._dead or Game.state != Game.State.PLAY: Game.hud.iris_in(0.25); return
	var d := _o[1] - _o[0]; var h := Vector3(d.x, 0, d.z).normalized(); p.teleport(_o[0] - h * 3.2 - Vector3.UP * Schwimmen.MITTE, atan2(h.x, h.z)); p.inv = 1.0; Game.cam.snap(atan2(h.x, h.z) + PI); Game.hud.iris_in(0.3)
