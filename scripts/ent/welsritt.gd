class_name Welsritt
extends Node3D
## Der alte Wels schlaeft auf dem Kies. Erst wachhupen, dann den roten Griff packen: Er schiesst los und will Nilo abwerfen.
## Links und rechts haelt man das Gleichgewicht (in Kurven und wenn er bockt, zieht es einen hinaus), ueber die Ketten aus Seeigeln hilft nur ein Sprung.
## Drei Fehler, dann ist er abgeworfen.
enum Z { SCHLAF, WACH, RITT, RAUS }
const V := 12.5
const HOP := 9.4
const SCHWER := 22.0
const GRIFF := Vector3(0, 1.55, 2.95)
const MUSTER := ["l", "r", "o", "lr", "m", "o", "r", "l", "lr", "o"]
@export var punkte: PackedVector3Array = []
var z := Z.SCHLAF
var s := 0.0
var griffe := 3
var laenge := 0.0
var _f: PackedVector3Array = []
var _l: PackedFloat32Array = []
var _m: Node3D
var _a: AnimationPlayer
var _cur := ""
var _wand: StaticBody3D
var _t := 0.0
var _phi := 0.0                          ## Winkel auf dem Ruecken, nach rechts positiv
var _vphi := 0.0
var _h := 0.0
var _vh := 0.0
var _v := 0.0
var _s0 := 0.0
var _inv := 0.0
var _hopp := 0.0                          ## Sprungtaste kurz vorher gedrueckt
var _reihen: Array = []                   ## [Meter, Muster, Knoten, da]
var _bock: Array[Vector3] = []            ## x bis y Meter, z: erste Richtung
var _seil: MeshInstance3D
var _zu := 0.0
var _kp := Vector3.ZERO
var _kk := 0.0
var _gehabt := {}
func _ready() -> void:
	add_to_group("laeuft"); add_to_group("hupbar"); set_meta("dick", 2.5); _m = Ent.glb("wels"); add_child(_m); _a = _m.find_child("AnimationPlayer", true, false); _wand = StaticBody3D.new(); _wand.collision_layer = 1; _wand.add_to_group("glatt"); add_child(_wand)
	var c := CollisionShape3D.new(); var k := CapsuleShape3D.new(); k.radius = 1.05; k.height = 9.6; c.shape = k; c.rotation.x = PI / 2; c.position = Vector3(0, 0.05, -0.4); _wand.add_child(c)
	_f = Stroemung.fein(punkte, 1.0); _l.append(0.0); for i in range(1, _f.size()): _l.append(_l[i - 1] + _f[i].distance_to(_f[i - 1]))
	laenge = _l[_l.size() - 1]; _seil = MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 0.035; y.bottom_radius = 0.035; y.height = 1.0; y.radial_segments = 8; _seil.mesh = y; _seil.material_override = load("res://assets/materials/a_gurt.tres"); _seil.visible = false; _seil.top_level = true; add_child(_seil)
	for m: float in [128.0, 262.0, 392.0]: _bock.append(Vector3(m, m + 32.0, 1.0 if m != 262.0 else -1.0))
	var w := 46.0; var i := 0
	while w < laenge - 22.0:
		var frei := true; for b in _bock: if w > b.x - 10.0 and w < b.y + 8.0: frei = false
		if frei: _reihen.append([w, MUSTER[i % MUSTER.size()], null, true]); i += 1
		w += lerpf(25.0, 17.5, clampf(w / laenge, 0.0, 1.0)) if frei else 4.0
	_spiel("schlaf")
func laeuft() -> bool: return z == Z.RITT
func _spiel(n: String, tempo := 1.0) -> void: if _cur != n: _cur = n; _a.play(n, 0.25, tempo)
func mitte() -> Vector3: return to_global(Vector3(0, 0.6, 2.0))
func griff() -> Vector3: return to_global(GRIFF)
## Ort und Lage auf der Bahn: z nach vorn, x nach links, y nach oben; in Kurven legt er sich hinein
func ort(m: float) -> Vector3:
	m = clampf(m, 0.0, laenge); var i := clampi(_l.bsearch(m), 1, _f.size() - 1); return _f[i - 1].lerp(_f[i], clampf((m - _l[i - 1]) / maxf(_l[i] - _l[i - 1], 0.001), 0.0, 1.0))
func rahmen(m: float) -> Transform3D:
	m = clampf(m, 0.0, laenge - 0.1); var d := (ort(m + 2.5) - ort(m - 2.5)).normalized(); var x := Vector3.UP.cross(d).normalized(); return Transform3D(Basis(x, d.cross(x), d).rotated(d, clampf(-kurve(m) * 7.0, -0.45, 0.45)), ort(m))
## Kruemmung, Linkskurve positiv
func kurve(m: float) -> float:
	var a := ort(m + 5.0) - ort(m); var b := ort(m) - ort(m - 5.0); return wrapf(atan2(a.x, a.z) - atan2(b.x, b.z), -PI, PI) / 5.0
func hupe(_von: Vector3, d: float) -> void:
	if z != Z.SCHLAF or d > 8.0: return
	z = Z.WACH; _t = 0.0; _spiel("wach"); Sfx.at("roar", mitte(), -6, 0.0, 0.55); Fx.burst("blubber", to_global(Vector3(0, 0.4, 5.0)), 2.0); Game.level.merk_text("wels_wach")
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	_t += dt; _zu -= dt; _inv -= dt
	match z:
		Z.SCHLAF:
			if p.global_position.distance_to(global_position) > 45.0: return
			if int(_t / 3.6) != int((_t - dt) / 3.6): Fx.burst("blubber", to_global(Vector3(0, 0.2, 5.1)), 0.8)
			if _packt(p) and _zu <= 0.0: _zu = 4.0; Game.level.merk_text("wels_schlaeft")
		Z.WACH:
			if _t > 1.0: _spiel("schwimm")
			if _packt(p): _los(p); return
			if _t > 9.0: z = Z.SCHLAF; _spiel("schlaf"); Game.level.merk_text("wels_muede")
		Z.RITT: _reiten(dt, p)
func _packt(p: Nilo) -> bool: return p.st == Nilo.S.SWIM and not p._dead and Game.state == Game.State.PLAY and p.schwimm.mitte().distance_to(griff()) < 1.55
func _los(p: Nilo) -> void:
	z = Z.RITT; s = 0.0; _s0 = 0.0; _v = 0.0; griffe = 3; _phi = 0.0; _vphi = 0.0; _h = 0.0; _vh = 0.0; _inv = 2.0; _hopp = 0.0; _kk = 0.0; _kp = Game.cam.global_position; _gehabt.clear(); _wand.process_mode = Node.PROCESS_MODE_DISABLED; (_wand.get_child(0) as CollisionShape3D).disabled = true
	p.stop_all(); p.stage(p.global_position, p.yaw); p.play("reiten", 0.15); _spiel("schnell"); Sfx.at("roar", mitte(), 0, 0.0, 0.75); Sfx.play("whoosh", -1, 0.0, 0.7); Game.cam.shake(0.25); Game.buzz(90, 0.9); Game.cam.fest = _kamera; _seil.visible = true; _sek = -1; _schild(); Game.level.merk_text("wels_los"); Sfx.music("boss", 0.5)
	for q: Array in _reihen: _leg(q)
## Seeigel einer Reihe: erst klein und unsichtbar, sie blubbern dreissig Meter voraus auf
func _leg(q: Array) -> void:
	if q[2]: (q[2] as Node3D).queue_free()
	var n := Node3D.new(); n.top_level = true; add_child(n); var wo: Array = {"m": [Vector3(0, 1.95, 0)], "l": [Vector3(1.55, 1.35, 0), Vector3(0.1, 1.95, 0)], "r": [Vector3(-1.55, 1.35, 0), Vector3(-0.1, 1.95, 0)], "lr": [Vector3(1.75, 1.15, 0), Vector3(-1.75, 1.15, 0)], "o": [Vector3(-1.45, 1.05, 0), Vector3(0, 1.60, 0), Vector3(1.45, 1.05, 0)]}[q[1]]
	for o: Vector3 in wo: var g := Ent.glb("seeigel%d" % (1 if q[1] == "o" else 0)); n.add_child(g); g.position = o; g.scale = Vector3.ONE * 0.80; g.rotation = Vector3(o.x, o.y * 3.0, q[0])
	n.global_transform = rahmen(q[0]); n.visible = false; q[2] = n; q[3] = true
func _reiten(dt: float, p: Nilo) -> void:
	if p._dead or p.st != Nilo.S.LOCK: _aus(p, false); return
	if Game.state != Game.State.PLAY: return
	_s0 = s; _v = move_toward(_v, V, dt * 9.0); s += _v * dt; if s >= laenge - 2.0: _geschafft(p); return
	var b := rahmen(s); global_transform = b; var ix := Game.move_input().x; var druck := kurve(s) * 62.0; var bockt := false
	for q in _bock:
		if s > q.x and s < q.y:
			bockt = true; var k := int((s - q.x) / 8.0); druck += q.z * (1.0 if k % 2 == 0 else -1.0) * 10.5; if k != int((_s0 - q.x) / 8.0) or _s0 <= q.x: Sfx.at("roar", mitte(), -5, 0.06, 0.9); Game.cam.shake(0.2); Game.buzz(50, 0.7)
			if _s0 <= q.x: Game.level.merk_text("wels_bockt")
	_spiel("buckel" if bockt else "schnell")
	_hopp = 0.13 if Game.frisch("jump") else _hopp - dt
	if _h <= 0.0 and _hopp > 0.0: _vh = HOP; _hopp = 0.0; Sfx.play("jump", -3, 0.05); p.play("reit_hopp", 0.06)
	_vh -= SCHWER * dt; _h += _vh * dt; if _h <= 0.0 and _vh < 0.0: if _vh < -5.0: Sfx.play("gummi", -10, 0.1, 1.4); p.play("reiten", 0.1)
	if _h <= 0.0: _h = 0.0; _vh = 0.0
	# In der Luft greift die Hand nicht so gut, aber der Zug der Kurve auch nicht
	var fest := 1.0 if _h <= 0.0 else 0.45; _vphi += (ix * 15.0 + druck * fest) * dt; _vphi -= _vphi * 4.6 * dt; _phi += _vphi * dt
	if absf(_phi) > 1.38: _fehler(p, "ab"); if z != Z.RITT: return
	if absf(_phi) > 1.05 and fmod(_t, 0.16) < dt: Fx.burst("blubber", p.global_position, 0.4); Game.buzz(12, 0.3)
	_setz(p, b); _ketten(p)
	if z == Z.RITT: _schild()
func _setz(p: Nilo, b: Transform3D) -> void:
	var n := Vector3(-sin(_phi), cos(_phi), 0); var wo := Vector3(-sin(_phi) * 1.32, cos(_phi) * 1.04, 0.9) + n * _h; p.global_position = b * wo; var q := b.basis * Basis(Vector3.BACK, _phi * 0.9); p.yaw = atan2(b.basis.z.x, b.basis.z.z); p.visual.transform = Transform3D(q, Vector3.ZERO)
	if not _inv > 0.0 or fmod(_t, 0.2) < 0.13: p.visual.visible = true
	else: p.visual.visible = false
	var h := b * (wo + Basis(Vector3.BACK, _phi * 0.9) * Vector3(0, 0.66, 0.50)); var g := b * (GRIFF + Vector3(0, 0.05, -0.1)); var d := h - g; _seil.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, d.normalized())).scaled_local(Vector3(1, d.length(), 1)), (h + g) * 0.5)
func _koerper() -> Vector3: var n := Vector3(-sin(_phi), cos(_phi), 0); return Vector3(-sin(_phi) * 1.32, cos(_phi) * 1.04, 0) + n * (_h + 0.60)
func _ketten(p: Nilo) -> void:
	for q: Array in _reihen:
		var n := q[2] as Node3D; if n == null: continue
		var ab: float = q[0] - s - 0.9
		if not n.visible and ab < 34.0 and ab > 0.0: n.visible = true; n.scale = Vector3.ONE * 0.1; var w := n.create_tween(); w.tween_property(n, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Fx.burst("blubber", n.global_position + Vector3.UP * 1.5, 2.0)
		if q[3] and ab < 0.35:
			q[3] = false; var o := _koerper(); var autsch := false
			for g: Node3D in n.get_children(): if Vector2(g.position.x - o.x, g.position.y - o.y).length() < 0.58 + 0.28: autsch = true
			if autsch and _inv <= 0.0: _fehler(p, "igel")
			elif not autsch: Sfx.play("coin", -8, 0.0, 1.0 + 0.02 * _reihen.find(q))
		if n.visible and ab < -9.0: n.visible = false
func _fehler(p: Nilo, was: String) -> void:
	griffe -= 1; _sek = -1; _schild(); _inv = 1.8; Sfx.play("gummi", 0, 0.05, 0.8); Game.cam.shake(0.35); Game.buzz(120, 1.0); Fx.hitstop(0.05); Fx.burst("blubber", p.global_position, 2.0); _phi = clampf(_phi, -1.0, 1.0) * (0.15 if was == "ab" else 0.8); _vphi = 0.0
	if griffe <= 0: _aus(p, true); return
	Game.level.merk_text("wels_" + was, griffe)
var _sek := -1
func _schild() -> void:
	var r := maxi(1, ceili((laenge - s) / V)); if r != _sek: _sek = r; Game.hud.boss(true, griffe, "NOCH %d SEKUNDE%s" % [r, "" if r == 1 else "N"])
## Abgeworfen: Er saust davon, und Nilo steht gleich wieder neben dem Bett
func _aus(p: Nilo, geworfen: bool) -> void:
	z = Z.RAUS; _seil.visible = false; Game.hud.boss(false, 0); Sfx.music(Game.level.lied, 1.0); p.visual.visible = true
	if not geworfen: _frei_kamera(p); _heim(); return
	var b := rahmen(s); var zeit := roundi(s / V); p.release(); p.visual.transform = Transform3D(Basis(Vector3.UP, p.yaw), Vector3.ZERO); p.inv = 2.5; p.velocity = -b.basis.z * 3.0 + Vector3.UP * 11.0; Sfx.play("daneben", -3); Sfx.at("roar", mitte(), 0, 0.0, 1.1); var w := create_tween(); w.tween_method(func(m: float) -> void: global_transform = rahmen(m), s, minf(s + 22.0, laenge - 3.0), 1.0)
	await get_tree().create_timer(0.9, false).timeout; if not p._dead and Game.state == Game.State.PLAY: await Game.hud.iris_out(0.3); _neben(p)
	_heim(); _frei_kamera(p); Game.hud.iris_in(0.3); Game.level.merk_text("wels_ab", zeit, roundi(laenge / V))
func _neben(p: Nilo) -> void: var b := rahmen(0.0); var o := b * Vector3(4.2, 1.6, 3.4); p.teleport(o, atan2((b.origin - o).x, (b.origin - o).z)); p.inv = 1.0
func _frei_kamera(p: Nilo) -> void:
	if Game.cam.fest == Callable(self, "_kamera"): Game.cam.fest = Callable(); Game.cam.snap(p.yaw + PI)
func _heim() -> void:
	global_transform = rahmen(0.0).translated_local(Vector3.ZERO) if _bett == Transform3D() else _bett; z = Z.SCHLAF; _t = 0.0; _spiel("schlaf"); _wand.process_mode = Node.PROCESS_MODE_INHERIT; (_wand.get_child(0) as CollisionShape3D).disabled = false; for q: Array in _reihen: if q[2]: (q[2] as Node3D).queue_free(); q[2] = null
var _bett := Transform3D()
func _enter_tree() -> void: _bett = global_transform
func _geschafft(p: Nilo) -> void:
	z = Z.RAUS; _seil.visible = false; Game.hud.boss(false, 0); p.visual.visible = true; Sfx.play("bereit"); Game.buzz(60, 0.8); await Game.hud.iris_out(0.35); Sfx.music(Game.level.lied, 1.0); p.release(); _neben(p); _heim(); _frei_kamera(p); Game.hud.iris_in(0.4); Fx.burst("konfetti", mitte() + Vector3.UP * 2.0, 1.8); Game.level.merk_text("wels_sieg")
	if not Game.geloest("wels"): Game.level.fertig("wels")
## Von hinten ueber den Schwanz, weit genug voraus, dass man die naechsten zwei Reihen sieht
func _kamera() -> Array:
	var m := lerpf(_s0, s, Engine.get_physics_interpolation_fraction()); var b := rahmen(m); var h := rahmen(maxf(m - 7.0, 0.0)); var wo := h.origin - b.basis.z * 2.8 + Vector3.UP * 4.6 - b.basis.x * sin(_phi) * 0.5; var dt := get_process_delta_time(); _kk = minf(1.0, _kk + dt / 1.2); var e := smoothstep(0.0, 1.0, _kk); return [_kp.lerp(wo, e), rahmen(m + 8.0).origin + Vector3.UP * 1.3, lerpf(56.0, 68.0, e)]
