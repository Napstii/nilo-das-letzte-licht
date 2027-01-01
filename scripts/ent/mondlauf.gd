class_name Mondlauf
extends Node3D
## Der grosse Mond auf seiner Achse. Steht er still, kann man darauf herumlaufen. Nach dem Stampfer auf den Knopf rollt er unter Nilo weg, erst nach vorn, dann zurueck, dann schnell.
## Ursprung = Mitte des Mondes, Achse x. Haeuser, Zaeune und Kissenstapel stehen fest auf dem Mond und kommen mit ihm herum.
@export var gruppe := "mondlauf"
const R := 9.0
const WEG := R * PI                       ## eine halbe Umdrehung
## [Strecke in halben Umdrehungen mit Vorzeichen, Tempo am Anfang, Tempo am Ende]
const PLAN := [[3.0, 3.6, 5.2], [-3.0, 4.6, 5.9], [2.0, 5.6, 6.5]]
## [Winkel (0 = vorn, PI/2 = oben), x, Modell, halbe Breite, halbe Tiefe, Hoehe]
const DINGE := [[2.06, 0.0, "mondzaun", 1.80, 0.16, 1.15], [2.50, -2.3, "mondhaus", 1.35, 1.35, 2.0], [2.60, 2.5, "mondstapel", 0.85, 0.80, 2.2], [3.02, -1.9, "mondzaun", 1.80, 0.16, 1.15], [3.02, 1.9, "mondzaun", 1.80, 0.16, 1.15], [3.44, 0.0, "mondhaus", 1.35, 1.35, 2.0], [3.82, -2.5, "mondstapel", 0.85, 0.80, 2.2], [3.80, 1.7, "mondzaun", 1.80, 0.16, 1.15], [4.18, 0.0, "mondzaun", 1.80, 0.16, 1.15], [5.16, 2.2, "mondhaus", 1.35, 1.35, 2.0], [5.22, -2.2, "mondstapel", 0.85, 0.80, 2.2], [5.58, -1.5, "mondzaun", 1.80, 0.16, 1.15], [5.94, -0.9, "mondstapel", 0.85, 0.80, 2.2], [5.90, 2.9, "mondstapel", 0.85, 0.80, 2.2], [0.96, 0.9, "mondstapel", 0.85, 0.80, 2.2], [1.02, -2.6, "mondzaun", 1.80, 0.16, 1.15]]
const ZIERDE := [[2.5, 5.6, "mondfahne"], [5.0, -5.8, "mondfahne"], [3.9, 5.9, "mondhaus"], [1.1, -6.2, "mondhaus"]]
var laeuft := false
var phi := 0.0                            ## so weit ist der Mond gerollt (Bogenmass), + = oben geht es nach vorn zur Kamera
var om := 0.0
var _m: Node3D
var _b: StaticBody3D
var _k: Schalter
var _knopf_da := true
var _stufe := 0
var _strecke := 0.0                       ## in dieser Stufe schon gerollt
var _start := 0.0
var _halt := 0.0
var _cw := 0.0                            ## Blickrichtung der Kamera um die Hochachse
var _cz := 0.0
var _kx := 0.0
var _rollt := 0.0
var _rueck := false
func _ready() -> void:
	add_to_group("mondlauf"); _b = StaticBody3D.new(); _b.collision_layer = 1; _b.add_to_group("glatt"); add_child(_b); var c := CollisionShape3D.new(); var s := SphereShape3D.new(); s.radius = R; c.shape = s; _b.add_child(c); _b.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_m = Ent.glb("mond_kugel"); add_child(_m); for d: Array in DINGE + ZIERDE: _setz(Ent.glb(d[2]), d[0], d[1])
	_k = Schalter.new(); _k.model = "kissenknopf"; _k.gruppe = "-"; _k.position = Vector3(0, R - 0.06, 0); add_child(_k); _k.gedrueckt.connect(_los)
func _setz(n: Node3D, w: float, x: float) -> void:
	var h := asin(x / R); var o := Vector3(sin(h), cos(h) * sin(w), cos(h) * cos(w)); var v := Vector3(0, cos(w), -sin(w)); var r := o.cross(v).normalized() * -1.0; var z := r.cross(o).normalized(); n.transform = Transform3D(Basis(r, o, z), o * R); _m.add_child(n)
func oben(x := 0.0) -> Vector3: return global_position + Vector3(x, sqrt(R * R - x * x), 0)
## Winkel von Nilo am Mond, PI/2 = ganz oben, kleiner = zur Kamera hin
func winkel(p: Vector3) -> float: var d := p - global_position; return atan2(d.y, d.z)
func hoch(p: Vector3) -> float: return p.distance_to(global_position) - R
func _los() -> void:
	if laeuft: return
	if not Game.erledigt("traum", "mond1") and not Game.has_light("traum", "mond1"): Game.level.merk_text("mond_erst"); await get_tree().create_timer(0.8, false).timeout; _k.loese(); return
	_knopf(false); laeuft = true; _stufe = 0; _strecke = 0.0; _start = 0.0; _halt = 1.5; _cw = 0.0; _cz = 0.0; _kx = 0.0; om = 0.0; Game.cam.fest = _blick; Game.level.merk_text("mond_los"); Game.hud.uhr(dauer()); Sfx.play("pfeif", -4); for q: Mondbrett in get_tree().get_nodes_in_group("mondbrett"): q.nach_unten()
func _knopf(da: bool) -> void:
	if da == _knopf_da: return
	_knopf_da = da; if da: _k.an = false; _k.process_mode = Node.PROCESS_MODE_INHERIT; _k.visible = true
	create_tween().tween_property(_k, "scale", Vector3.ONE * (1.0 if da else 0.02), 0.25).set_trans(Tween.TRANS_BACK if da else Tween.TRANS_SINE); Fx.burst("stuff", oben() + Vector3.UP * 0.3, 0.8)
	for c: CollisionShape3D in _k.find_children("*", "CollisionShape3D", false, false): c.set_deferred("disabled", not da)
	if da: _k.loese()
	else: get_tree().create_timer(0.3, false).timeout.connect(func() -> void: _k.visible = _knopf_da)
## so lange dauert der ganze Lauf
static func dauer() -> float:
	var t := 0.0
	for q: Array in PLAN:
		var s := 0.0; var ganz: float = absf(q[0]) * WEG; t += 1.5
		while s < ganz - 0.01: s += tempo(q, s) / 60.0; t += 1.0 / 60.0
	return t
static func tempo(q: Array, s: float) -> float:
	var ganz: float = absf(q[0]) * WEG; return minf(minf(lerpf(q[1], q[2], s / ganz), 1.2 + s * 2.2), maxf(0.35, sqrt(maxf(0.0, ganz - s) * 9.0)))
func _blick() -> Array:
	var v := Vector3(sin(_cw), 0, cos(_cw)); return [global_position + Vector3(_kx * 0.6, R + 5.4, 0) + v * 10.2, global_position + Vector3(_kx * 0.8, R + 0.4, 0) - v * 2.6, 60.0]
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or p.global_position.distance_to(global_position) > 70.0: return
	if laeuft: _lauf(dt, p)
	elif absf(phi) > 0.0001: phi = lerpf(phi, 0.0, 1.0 - exp(-dt * 5.0)); if absf(phi) < 0.002: phi = 0.0
	_m.rotation.x = phi; if Game.state == Game.State.PLAY and hoch(p.global_position) < 6.0 and not p._dead: _stoss(p)
func _lauf(dt: float, p: Nilo) -> void:
	if Game.state == Game.State.CUTSCENE or p._dead: _aus(false); return
	var q: Array = PLAN[_stufe]; var ri := signf(q[0]); var ganz: float = absf(q[0]) * WEG; _cz = 0.0 if ri > 0.0 else PI; _cw = lerpf(_cw, _cz, 1.0 - exp(-dt * 4.0)); _kx = lerpf(_kx, p.global_position.x - global_position.x, 1.0 - exp(-dt * 4.0))
	if _halt > 0.0:
		_halt -= dt; om = 0.0
	else:
		var v := tempo(q, _strecke); _strecke = minf(ganz, _strecke + v * dt); phi = _start + ri * _strecke / R; om = ri * v / R
		_rollt -= dt; if _rollt <= 0.0: _rollt = 0.85; Sfx.at("kugel_rollt", oben(), -6, 0.05, 0.75)
		if _strecke >= ganz - 0.01: _start = phi; _strecke = 0.0; _stufe += 1; _halt = 1.5; om = 0.0; if _stufe >= PLAN.size(): _aus(true); return
		if _halt > 0.0: Sfx.play("pfeif", -4, 0.0, 1.1); Game.level.merk_text("mond_wende", _stufe)
	# der Boden nimmt ihn mit, auch im Sprung: so bleibt es ein Laufband
	var d := p.global_position - global_position; var h := hoch(p.global_position)
	if h < 6.0 and om != 0.0: var t := Vector3(0, -d.z, d.y).normalized(); p.global_position += t * om * (R + clampf(h, 0.0, 2.0) * 0.3) * dt
	if p.global_position.y < global_position.y + 2.2 or absf(d.x) > 8.6: _aus(false)
## Haeuser, Zaeune und Stapel sind fest: seitlich schieben sie ihn weg, von oben federn sie
func _stoss(p: Nilo) -> void:
	var d := p.global_position - global_position; var w := winkel(p.global_position); var h := hoch(p.global_position)
	for q: Array in DINGE + ZIERDE:
		var breit: float = q[3] if q.size() > 3 else (0.18 if q[2] == "mondfahne" else 1.35); var tief: float = q[4] if q.size() > 3 else breit; var oben_: float = q[5] if q.size() > 3 else (3.0 if q[2] == "mondfahne" else 2.0)
		var a := wrapf(w - (float(q[0]) - phi), -PI, PI) * R * cos(asin(clampf(float(q[1]) / R, -0.95, 0.95))); var x: float = d.x - float(q[1]); var ex := breit + 0.38 - absf(x); var ea := tief + 0.38 - absf(a); if ex <= 0.0 or ea <= 0.0 or h > oben_: continue
		if h > oben_ - 0.55 and p.velocity.y < 0.5 and q[2] != "mondfahne": p.bounce(1.5, "bounce"); return
		if ex < ea: p.global_position.x += signf(x) * ex; p.velocity.x = 0.0 if signf(p.velocity.x) != signf(x) else p.velocity.x
		else:
			p.global_position += Vector3(0, cos(w), -sin(w)) * signf(a) * ea
func _aus(sieg: bool) -> void:
	laeuft = false; om = 0.0; Game.hud.uhr(0.0); var p := Game.player
	if sieg:
		phi = 0.0; if Game.cam.fest == _blick: Game.cam.fest = Callable(); Game.cam.snap(p.yaw + PI)
		Sfx.play("bereit"); Fx.burst("konfetti", p.global_position + Vector3.UP, 1.6); Game.level.fertig(gruppe); Game.level.merk_text("mond_sieg"); await get_tree().create_timer(3.0, false).timeout; if is_inside_tree() and not laeuft: _knopf(true)
		return
	if p._dead or Game.state == Game.State.CUTSCENE:
		phi = wrapf(phi, -PI, PI); if Game.cam.fest == _blick: Game.cam.fest = Callable()
	else: _zurueck(p)
	if not _rueck: _knopf(true)
func _zurueck(p: Nilo) -> void:
	_rueck = true; Sfx.play("daneben", -3); p.stop_all(); p.st = Nilo.S.LOCK; await Game.hud.iris_out(0.28); if Game.cam.fest == _blick: Game.cam.fest = Callable()
	phi = 0.0; _m.rotation.x = 0.0; _knopf(true); _rueck = false; p.teleport(oben(0.0) + Vector3(0, -0.15, 1.9), PI); p.st = Nilo.S.NORMAL; Game.cam.snap(0.0); Game.hud.iris_in(0.35); Game.level.merk_text("mond_runter")
