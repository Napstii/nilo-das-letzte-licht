class_name Gegenstrom
extends Node3D
## Das lange Rohr: Das Wasser drueckt zurueck, erst maessig, dann kommt ein Schwall. Hinter den Blechen ist Ruhe. Seeigel treiben mit dem Strom herunter,
## im letzten Stueck drehen sich die Bleche. punkte: vom Eingang zum Ausgang
@export var punkte: PackedVector3Array = []
const R := 3.0
const RUHIG := 8.4
const SCHWALL := 17.0
const TAKT := 5.4
const ZIEH := 3.5                       ## ab hier kommt der Schwall
const BLECH := [[13.0, 0.0], [25.0, 3.14], [37.5, 1.57], [50.0, -1.57], [62.5, 0.6], [75.0, 3.7], [87.0, -1.0], [99.0, 1.2], [111.0, 3.14], [123.0, 0.0], [135.0, 2.0], [146.0, 0.7]]
const DREHT := 7                        ## ab diesem Blech drehen sie sich
var kraft := RUHIG
var laenge := 0.0
var _st: Stroemung
var _bl: Array[Node3D] = []
var _w: Array[float] = []
var _ig: Array = []                     ## [Knoten, Meter, Winkel, Bogen]
var _t := 0.0
var _neu := 0.0
var _drin := false
var _war := 0.0
var _rng := RandomNumberGenerator.new()
func _ready() -> void:
	_rng.seed = 5; var u := punkte.duplicate(); u.reverse(); _st = Stroemung.new(); _st.punkte = u; _st.radius = R - 0.2; _st.kraft = RUHIG; _st.zieht = false; add_child(_st); laenge = _st.laenge
	for q: Array in BLECH: var n := Ent.glb("blech"); add_child(n); n.global_transform = rahmen(q[0]) * Transform3D(Basis(Vector3.BACK, q[1]), Vector3.ZERO); _bl.append(n); _w.append(q[1])
	for i in 9: var g := Ent.glb("seeigel%d" % (i % 3)); g.scale = Vector3.ONE * 0.8; g.visible = false; add_child(g); _ig.append([g, -1.0, 0.0, 0.0])
## Ort bei Meter m ab Eingang: -z zeigt hinauf gegen den Strom
func rahmen(m: float) -> Transform3D:
	m = clampf(m, 0.0, laenge); var o := _st.ort(laenge - m); var d := (_st.ort(laenge - m - 0.8) - _st.ort(laenge - m + 0.8)).normalized(); var x := d.cross(Vector3.UP).normalized(); return Transform3D(Basis(x, x.cross(d), -d), o)
## Deckung: 1 dicht hinter einem Blech, auf der richtigen Seite
func schutz(m: float, q: Vector2) -> float:
	var k := 0.0
	for i in _bl.size():
		var ab: float = BLECH[i][0] - m; if ab < 0.0 or ab > 5.0: continue
		var u := Vector2(sin(_w[i]), -cos(_w[i])); k = maxf(k, smoothstep(-0.5, 0.35, q.dot(u)) * (1.0 - smoothstep(3.4, 5.0, ab)))
	return k
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or Game.state != Game.State.PLAY: return
	var o := p.schwimm.mitte(); if Game.level == null or not Aqua.im_werk(o): return
	_t += dt; var r := fmod(_t, TAKT); var z := SCHWALL if r > ZIEH else RUHIG; kraft = move_toward(kraft, z, dt * (14.0 if z > kraft else 9.0)); _st.tempo(kraft)
	for i in range(DREHT, _bl.size()): _w[i] = BLECH[i][1] + _t * (0.55 if i % 2 == 0 else -0.55); _bl[i].global_transform = rahmen(BLECH[i][0]) * Transform3D(Basis(Vector3.BACK, _w[i]), Vector3.ZERO)
	_igel(dt, p, o); var b := _st.bei(o); var m: float = laenge - b.s; var war := _drin; _drin = b.d < R + 0.1 and m > 0.5 and m < laenge - 0.2
	if not _drin: if war and _war > 20.0 and m < 2.0 and not p._dead: Game.level.merk_text("strom_raus", int(_war), int(laenge))
	if not _drin: _war = 0.0; return
	if r > ZIEH - 0.75 and r - dt <= ZIEH - 0.75: Sfx.play("knarz", -6, 0.05, 0.6); Game.cam.shake(0.10)
	if r > ZIEH and r - dt <= ZIEH: Sfx.play("flut", -3, 0.05, 1.3); Game.cam.shake(0.20); Game.buzz(60, 0.5)
	_war = maxf(_war, m); var f := rahmen(m); var l := f.affine_inverse() * o; var s := schutz(m, Vector2(l.x, l.y)); p.sog += (b.dir as Vector3) * kraft * (1.0 - 0.96 * s) * smoothstep(laenge, laenge - 2.0, m) * smoothstep(0.0, 3.0, m)
	if s > 0.5: p.sog += f.basis * Vector3(sin(0.0), 0, 0)
	if kraft > 12.0 and s < 0.3 and fmod(_t, 0.12) < dt: Fx.burst("blubber", o - (b.dir as Vector3) * 2.0, 0.6)
	if Game.cam._manual <= 0.0: var d := rahmen(m + 4.0).basis.z; Game.cam.yaw = lerp_angle(Game.cam.yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 2.8)); Game.cam.pitch = lerpf(Game.cam.pitch, -0.20 - d.y * 0.7, 1.0 - exp(-dt * 2.0))
func _igel(dt: float, p: Nilo, o: Vector3) -> void:
	_neu -= dt
	for q: Array in _ig:
		var n: Node3D = q[0]
		if q[1] < 0.0:
			if _neu <= 0.0: _neu = _rng.randf_range(1.9, 2.9); q[1] = laenge - 1.0; q[2] = _rng.randf() * TAU; q[3] = _rng.randf_range(1.35, 1.9); n.visible = true
			continue
		var m: float = q[1] - (kraft * 0.75 + 1.0) * dt; q[1] = m; if m < 2.0: q[1] = -1.0; n.visible = false; Fx.burst("blubber", n.global_position, 0.8); continue
		# Vor einem Blech treibt er zur offenen Seite hinueber
		for i in _bl.size():
			var ab: float = m - BLECH[i][0]; if ab < -0.6 or ab > 8.0: continue
			var frei := _w[i] + PI / 2; var w := wrapf(frei - (q[2] as float), -PI, PI); q[2] += signf(w) * minf(absf(w), dt * 3.4) if absf(w) > 0.45 else 0.0
		var f := rahmen(m); n.global_position = f * Vector3(cos(q[2]) * q[3], sin(q[2]) * q[3], 0); n.rotate_object_local(Vector3.RIGHT, dt * 2.4)
		if p.inv <= 0.0 and not p._dead and p.st == Nilo.S.SWIM and n.global_position.distance_to(o) < 0.95: p.hurt(n.global_position, 5.0); Sfx.play("gummi", -3, 0.05)
