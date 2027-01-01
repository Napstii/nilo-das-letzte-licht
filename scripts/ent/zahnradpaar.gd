class_name Zahnradpaar
extends Node3D
## Zwei Zahnraeder dicht uebereinander, jedes mit einer Luecke. Beide drehen gleich schnell, aber die Luecken stehen sich gegenueber: Nur wer eins anhaelt
## (Zeitlupen-Knopf), erwischt den Moment, in dem sie uebereinanderliegen. Danach holt das angehaltene den Vorsprung wieder auf.
@export var tempo := 0.9                  ## Bogenmass je Sekunde, minus = andersherum
@export var luecke := 80.0                ## Grad
@export var modell := 0
const H := 0.40                           ## halbe Dicke
const AB := 1.0                           ## Abstand der beiden
class Rad:
	var k: AnimatableBody3D; var w := 0.0; var stop: Standbild; var y := 0.0; var hinten := 0.0
var _r: Array[Rad] = []
var _seite := 0                           ## Nilo ist darunter (-1) oder darueber (1)
var _dran := 0.0
func _ready() -> void:
	for i in 2:
		var q := Rad.new(); q.y = (i - 0.5) * AB; q.w = PI * i; q.k = AnimatableBody3D.new(); q.k.sync_to_physics = false; q.k.collision_layer = 1; q.k.position.y = q.y; add_child(q.k); var m := Ent.glb("zahnrad_aqua%d" % (modell + i)); q.k.add_child(m); q.stop = Standbild.an(q.k, Vector3(-2.6, 0, 0), 1.6); q.stop.weit = 14.0
		_form(q.k); _r.append(q); q.k.rotation.y = q.w
	_nur_kamera.call_deferred()
## Kollision nur fuer Kamera und Sicht; Nilo rechnen wir selbst, damit ihn nichts einklemmt
func _nur_kamera() -> void: for q in _r: if Game.player: Game.player.add_collision_exception_with(q.k)
func _form(b: Node3D) -> void:
	var g := deg_to_rad(luecke); var n := 7
	for i in n:
		var a0 := g / 2 + (TAU - g) * i / n; var a1 := g / 2 + (TAU - g) * (i + 1) / n; var P := PackedVector3Array()
		for h in [-0.30, 0.30]: for a in [a0, a1]: for rr in [0.5, 4.9]: P.append(Vector3(cos(a) * rr, h, -sin(a) * rr))
		var c := ConvexPolygonShape3D.new(); c.points = P; var s := CollisionShape3D.new(); s.shape = c; b.add_child(s)
## Winkelabstand vom Rand der Luecke in Metern auf diesem Radius; positiv = frei
func frei(q: Rad, v: Vector3) -> float: var a := atan2(-v.z, v.x); return (deg_to_rad(luecke) / 2 - absf(wrapf(a - q.w, -PI, PI))) * maxf(0.4, Vector2(v.x, v.z).length())
func _physics_process(d: float) -> void:
	var p := Game.player; if p == null or p.global_position.distance_to(global_position) > 50.0: return
	for i in 2:
		var q := _r[i]; var dt := q.stop.dt(d); if q.stop.steht: q.hinten += d
		elif q.hinten > 0.0: var n := minf(q.hinten, d * 1.5); q.hinten -= n; dt += n
		q.w = wrapf(q.w + tempo * dt, -PI, PI); q.k.rotation.y = q.w
	_dran -= d; var v := to_local(p.schwimm.mitte()); if Vector2(v.x, v.z).length() > 5.6 or absf(v.y) > 4.0: _seite = 0; return
	if absf(v.y) > AB / 2 + H + 0.45: _seite = signi(int(signf(v.y))); return
	if _seite == 0: _seite = 1 if v.y > 0.0 else -1
	for q in _r:
		var dy := v.y - q.y; if absf(dy) > H + 0.38: continue
		var f := frei(q, v); if f > 0.36: continue
		# sitzt nicht in der Luecke: zurueck auf die Seite, von der er kam; wen eine Kante erwischt, den schubst sie hinaus
		var hin := to_global(Vector3(v.x, (AB / 2 + H + 0.50) * _seite, v.z)) - Vector3.UP * Schwimmen.MITTE
		if absf(v.y * _seite) < AB / 2 + H - 0.1 and _dran <= 0.0: _dran = 0.8; p.hurt(p.global_position - Vector3.UP * _seite, 5.0)
		p.global_position.y = move_toward(p.global_position.y, hin.y, d * 16.0); if p.velocity.y * _seite < 0.0: p.velocity.y = 0.0
		if _dran <= 0.0 and p.schwimm.schnell(): _dran = 0.5; Sfx.at("gong", p.global_position, -14, 0.05, 1.6)
