class_name Rutsche
extends Node3D
## Fahrt durch die grosse Roehre: die Stroemung zieht, Nilo lenkt. Zaehlt die Perlen dieser Fahrt. Wer oben hinausfaellt, muss von vorn anfangen
@export var punkte: PackedVector3Array = []
@export var kreuze: Array[float] = []            ## Drehkreuze: Meter ab Anfang
const R := 2.85
const PERLEN := 30
var laeuft_ := false
var s := 0.0
var zahl := 0
var _st: Stroemung
var _pe: Array[Perle] = []
var _kr: Array[Node3D] = []
var _raus := 0.0
var _t := 0.0
var _f := PI / 2
func laeuft() -> bool: return laeuft_
func _ready() -> void:
	_st = Stroemung.new(); _st.punkte = punkte; _st.radius = R + 0.25; _st.kraft = 12.0; _st.sammelt = 0.7; add_child(_st); add_to_group("laeuft")
	for i in PERLEN:
		var m := 16.0 + i * (_st.laenge - 30.0) / (PERLEN - 1.0); var b := rahmen(m); var a := -PI / 2 + _winkel(i); var p := Perle.new(); p.gross = 1.15; add_child(p); p.global_position = b.origin + (b.basis.x * cos(a) + b.basis.y * sin(a)) * 1.75; p.genommen.connect(_perle); _pe.append(p)
	for i in kreuze.size(): var k := Ent.glb("drehkreuz"); add_child(k); k.global_transform = rahmen(kreuze[i]); _kr.append(k)
## Winkel der Perlen: erst ruhige Boegen, dann enger, zum Schluss einmal ganz herum
func _winkel(i: int) -> float: return 1.25 * sin(i * 0.62) if i < 12 else (1.9 * sin(i * 0.95) if i < 22 else (i - 22) * TAU / 7.0)
## Ort auf der Bahn: z zeigt zurueck (gegen die Fahrt), x nach rechts, y nach oben
func rahmen(m: float) -> Transform3D:
	var o := _st.ort(m); var d := (_st.ort(m + 0.8) - _st.ort(m - 0.8)).normalized(); var x := d.cross(Vector3.UP).normalized(); return Transform3D(Basis(x, x.cross(d), -d), o)
func _perle(_p: Perle) -> void: zahl += 1; if laeuft_: Game.hud.zaehler(zahl, PERLEN)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or p.global_position.distance_to(_st._p[0]) > 130.0: return
	_t += dt; for i in _kr.size(): (_kr[i].get_node("kreuz") as Node3D).rotation.z = _t * (1.25 + 0.15 * i) * (1.0 if i % 2 == 0 else -1.0)
	var o := p.schwimm.mitte(); var b := _st.bei(o)
	if not laeuft_:
		if not p._dead and Game.state == Game.State.PLAY and b.d < R and b.s < 9.0 and p.st == Nilo.S.SWIM: _los()
		return
	if p._dead or b.d > R + 0.9 or absf(b.s - s) > 9.0: _raus += dt
	else: _raus = 0.0; s = maxf(s, b.s)
	if _raus > 0.45 or p._dead: _ende(false); return
	if Game.cam._manual <= 0.0: var d := rahmen(b.s + 5.0).basis.z; Game.cam.yaw = lerp_angle(Game.cam.yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 3.4)); Game.cam.pitch = lerpf(Game.cam.pitch, -0.20 - d.y * 0.7, 1.0 - exp(-dt * 2.4))
	if p.inv <= 0.0:
		for k in _kr:
			var q := k.global_transform.affine_inverse() * o; var z := (k.get_node("kreuz") as Node3D).rotation.z; if absf(q.z - 0.0) > 0.62: continue
			for i in 3:
				var a := z + PI / 2 + TAU * i / 3.0; var r := Vector2(cos(a), sin(a)); var w := Vector2(q.x, q.y); var l := clampf(w.dot(r), 0.0, 2.4)
				if w.distance_to(r * l) < 0.60: p.hurt(k.global_position, 5.0); Sfx.play("gummi", -3, 0.05); break
	if b.s > _st.laenge - 3.0: _ende(true)
func _los() -> void:
	laeuft_ = true; s = 0.0; zahl = 0; _raus = 0.0; for p in _pe: p.zeig(true)
	Sfx.play("whoosh", -2, 0.0, 0.8); Game.hud.zaehler(0, PERLEN); Game.cam.shake(0.1); Game.level.merk_text("rutsche_los")
func _ende(da: bool) -> void:
	laeuft_ = false
	if not da: Sfx.play("daneben", -4); Game.level.merk_text("rutsche_raus", roundi(s), roundi(_st.laenge)); return
	Sfx.play("bereit"); Fx.burst("konfetti", Game.player.schwimm.mitte(), 1.6); Game.buzz(40, 0.7)
	if not Game.geloest("rutsche"): Game.level.fertig("rutsche")
	if zahl >= PERLEN and not Game.geloest("perlen"): Game.level.fertig("perlen")
	elif zahl < PERLEN: Game.level.merk_text("perlen", zahl, PERLEN)
