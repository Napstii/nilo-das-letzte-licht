class_name Weckerflucht
extends Node3D
## Drei Wecker sind weggelaufen. Sie sind schneller als Nilo, aber im Dunkeln schlafen sie ein. Dann nur noch ausschalten.
@export var mitte := Vector3.ZERO
@export var radius := Vector2(30, 24)
@export var regal: Array = []               ## Plaetze neben Kuno, dort stehen sie danach
const TEMPO := 8.9
class Wecker:
	var m: Node3D; var a: AnimationPlayer; var v := Vector3.ZERO; var dunkel := 0.0; var schlaeft := false; var da := false; var t := 0.0; var an := ""; var kl := 0.0; var wach := 0.0; var hupf := 0.0
var _w: Array[Wecker] = []
var _zz := 0.0
func _ready() -> void:
	var weg := Game.erledigt("traum", "kind4")
	for i in 3:
		var w := Wecker.new(); w.m = Ent.glb("klingler"); w.m.scale = Vector3.ONE * [1.0, 0.85, 1.15][i]; add_child(w.m); w.a = w.m.find_child("AnimationPlayer", true, false); var c: Vector3 = regal[i] if weg else _boden(mitte + Vector3(sin(i * 2.1) * 12.0, 0, cos(i * 2.1) * 9.0)); w.m.global_position = c; w.da = weg; _an(w, "schlaf" if weg else "idle"); _w.append(w)
func _an(w: Wecker, s: String, tempo := 1.0) -> void: if w.an != s: w.an = s; w.a.play(s, 0.15, tempo)
func _boden(q: Vector3) -> Vector3: var h: float = (get_parent() as Welt).boden.hoehe(q.x, q.z, 3.0); q.y = h if h > -50.0 else -99.0; return q
func noch() -> int: return _w.filter(func(w: Wecker) -> bool: return not w.da).size()
## Ist der Platz frei und noch auf der Insel?
func _geht(q: Vector3, y: float) -> bool:
	var d := Vector2(q.x - mitte.x, q.z - mitte.z) / radius; if d.length() > 1.0: return false
	var bo: Boden = Game.level.boden; var h := bo.hoehe(q.x, q.z, 2.0); return h > -50.0 and absf(h - y) < 1.0 and not bo.besetzt(q.x, q.z)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or Game.state != Game.State.PLAY or global_position.distance_to(p.global_position) > 90.0: return
	_zz -= dt
	for w in _w:
		if w.da: continue
		var o := w.m.global_position; var d := (p.global_position - o) * Vector3(1, 0, 1); var nah := d.length(); w.dunkel = clampf(w.dunkel + (dt if Nacht.drin(o, 0.0) else -dt * 1.4), 0.0, 1.9)
		if not w.schlaeft and w.dunkel > 0.55: w.schlaeft = true; w.dunkel = 1.9; _an(w, "schlaf"); Sfx.at("gaehn", o, -5, 0.1, 1.5)
		elif w.schlaeft and w.dunkel <= 0.0: w.schlaeft = false; _an(w, "alert"); Sfx.at("wecker", o, -4, 0.06); w.t = 0.4
		if w.schlaeft:
			w.v = Vector3.ZERO; if _zz < 0.0 and nah < 26.0: Zz.los(o + Vector3.UP * 1.4)
			if nah < 1.35 and absf(p.global_position.y - o.y) < 1.9: _fang(w)
			continue
		w.t -= dt; if w.t > 0.0: continue
		if nah > 13.0:
			if w.v.length() > 0.5: w.v = w.v.move_toward(Vector3.ZERO, dt * 9.0); _geh(w, dt)
			else: _an(w, "idle"); w.kl -= dt; if w.kl < 0.0 and nah < 34.0: w.kl = randf_range(3.0, 6.0); Sfx.at("wecker", o, -13, 0.1, 1.2)
			continue
		# Fluchtrichtung: weg von Nilo, aber nicht in die Ecke
		var best := Vector3.ZERO; var wert := -99.0
		for k in 16:
			var r := Vector3(sin(k * TAU / 16.0), 0, cos(k * TAU / 16.0)); var q := o + r * 1.6; if not _geht(q, o.y): continue
			var weit := 0.0; for s in [3.0, 5.0, 7.5]: if _geht(o + r * s, o.y): weit += 1.0
			var g := r.dot(-d.normalized()) * 2.0 + weit * 0.55 + r.dot(w.v.normalized()) * 0.45; if g > wert: wert = g; best = r
		w.v = w.v.move_toward(best * TEMPO * (1.0 if nah < 7.2 else 0.72), dt * 34.0); _geh(w, dt)
	if _zz < 0.0: _zz = 1.3
func _geh(w: Wecker, dt: float) -> void:
	_an(w, "chase" if w.v.length() > 4.0 else "walk"); var o := w.m.global_position; var q := o + w.v * dt; if not _geht(q, o.y): w.v = w.v.bounce(((mitte - o) * Vector3(1, 0, 1)).normalized()) * 0.5; return
	q.y = lerpf(o.y, _boden(q).y, 1.0 - exp(-dt * 16.0)); w.m.global_position = q; if w.v.length() > 0.3: w.m.rotation.y = lerp_angle(w.m.rotation.y, atan2(w.v.x, w.v.z), 1.0 - exp(-dt * 12.0))
func _fang(w: Wecker) -> void:
	w.da = true; var o := w.m.global_position; Sfx.at("switch", o, 0, 0.0, 1.3); Sfx.play("bereit", -6); Fx.burst("spark", o + Vector3.UP * 0.7, 1.0); Game.buzz(30, 0.5); var i := _w.find(w); var n := noch(); Game.level.merk_text("wecker_noch", n); var t := create_tween(); t.tween_interval(0.5); t.tween_property(w.m, "scale", Vector3.ONE * 0.01, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void: Fx.burst("dust", o, 1.0); w.m.global_position = regal[i]; w.m.rotation.y = 0.0); t.tween_property(w.m, "scale", Vector3.ONE * [1.0, 0.85, 1.15][i], 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if n == 0: Game.level.fertig("wecker")
