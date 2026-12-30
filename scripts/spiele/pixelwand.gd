class_name Pixelwand
extends Node3D
## Werbetafel, in die man hineinspringt: Nilo laeuft als flache Pixelfigur ueber die Hauswand, auch um die Ecken herum.
const C := 0.9                          ## Kantenlaenge eines Feldes in Metern
const G := 40.0
const V := 7.4
const HUPF := 15.4
const FEDER := 22.0
const FALL := 21.0
const B2 := 0.38                        ## halbe Breite und Hoehe der Figur, in Feldern
const H := 1.55
const BLINK := 1.35
@export var gruppe := ""
@export var ecken: Array[Vector3] = []  ## Unterkante entlang der Hauswand, von aussen gesehen nach rechts
@export_multiline var karte := ""
@export var wagen: Array = []           ## fahrende Buehnen: x, y, Breite, Weg x, Weg y, Dauer
@export var ausgang := Vector3.ZERO     ## dorthin springt er am Ende
@export var ausgang_yaw := 0.0
var br := 0
var ho := 0
var _z: PackedStringArray = []
var _l: PackedFloat32Array = []
var _st := {}                           ## Zustand der Figur
var _start := Vector2.ZERO
var _flagge := Vector2(-1, -1)
var _feinde: Array[Dictionary] = []
var _punkte := {}
var _t := 0.0
var drin := false
var _tot := 0.0
var _mm: MultiMesh
var _n := 0
var _ein := Vector3.ZERO
var _kn := Vector3.ZERO
var _kp := Vector3.ZERO
var _sperr := 0.0
var _links := false
func _ready() -> void:
	var r := karte.split("\n"); r.reverse(); _z = r; ho = _z.size(); for q in _z: br = maxi(br, q.length())
	_l = [0.0]; for i in range(1, ecken.size()): _l.append(_l[-1] + ecken[i].distance_to(ecken[i - 1]) / C)
	for y in ho: for x in br:
		match feld(x, y):
			"S": _start = Vector2(x + 0.5, y)
			"o": _punkte[Vector2i(x, y)] = true
			"v":
				var a := x; var b := x
				while _boden(a - 1, y): a -= 1
				while _boden(b + 1, y): b += 1
				_feinde.append({"a": a + 0.5, "b": b + 0.5, "p": float(x - a), "y": float(y), "weg": false})
	_bild(); _neu(); set_physics_process(true)
func _boden(x: int, y: int) -> bool: return x >= 0 and x < br and fest(x, y - 1, 0.0) and not feld(x, y) in ["#", "A", "B", "^"]
func feld(x: int, y: int) -> String: return _z[y][x] if y >= 0 and y < ho and x >= 0 and x < _z[y].length() else " "
func fest(x: int, y: int, t: float) -> bool:
	if x < 0 or x >= br: return true
	match feld(x, y):
		"#": return true
		"A": return fmod(t, BLINK * 2.0) < BLINK
		"B": return fmod(t, BLINK * 2.0) >= BLINK
	return false
func wagen_ort(w: Array, t: float) -> Vector2: var k := 0.5 - 0.5 * cos(TAU * t / float(w[5])); return Vector2(w[0] + w[3] * k, w[1] + w[4] * k)
func feind_ort(f: Dictionary, t: float) -> float: var l: float = f.b - f.a; return f.a + pingpong(f.p + t * 2.4, l) if l > 0.0 else f.a
# ---------------------------------------------------------------- Lage auf der Wand
## Feldort -> Ort in der Welt; x-Achse laeuft an der Wand entlang, z zeigt von ihr weg
func lage(x: float, y: float, vor := 0.0) -> Transform3D:
	var i := 1
	while i < _l.size() - 1 and x > _l[i]: i += 1
	var d := (ecken[i] - ecken[i - 1]).normalized(); var n := d.cross(Vector3.UP); return Transform3D(Basis(d, Vector3.UP, n), ecken[i - 1] + d * (x - _l[i - 1]) * C + Vector3.UP * y * C + n * vor)
## Fuer die Kamera: an den Ecken weich herum
func normale(x: float) -> Vector3:
	var s := Vector3.ZERO; for k: float in [-3.0, -2.0, -1.0, 0.0, 1.0, 2.0, 3.0]: s += lage(clampf(x + k, 0.1, br - 0.1), 0).basis.z
	return s.normalized()
func _bild() -> void:
	var fest_: Array = []; var bg := StandardMaterial3D.new(); bg.albedo_color = Color(0.010, 0.012, 0.035); bg.roughness = 0.25
	for i in range(1, ecken.size()):
		var l := ecken[i].distance_to(ecken[i - 1]); var t := lage((_l[i] + _l[i - 1]) * 0.5, ho * 0.5, -0.11); var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(l + 0.2, ho * C + 0.3, 0.16); m.mesh = b; m.material_override = bg; add_child(m); m.global_transform = t
		for s: float in [-1.0, 1.0]: var r := MeshInstance3D.new(); var rb := BoxMesh.new(); rb.size = Vector3(l + 0.3, 0.14, 0.24); r.mesh = rb; r.material_override = load("res://assets/materials/y_dunkel.tres"); add_child(r); r.global_transform = lage((_l[i] + _l[i - 1]) * 0.5, ho * 0.5 + s * (ho * 0.5 + 0.2), -0.06)
	var rng := RandomNumberGenerator.new(); rng.seed = 5; var x0 := 0
	while x0 < br:                                                      # dunkle Pixelstadt dahinter
		var w := rng.randi_range(2, 4); var h := rng.randi_range(2, mini(6, ho - 3)); var art := 22 + rng.randi() % 2
		for x in range(x0, mini(br, x0 + w)): for y in h: fest_.append([art, x + 0.5, y + 0.5, 1.0, 1.0, -0.025])
		if x0 + 1 < br: fest_.append([24, x0 + 1.0, h + 0.5, 1.0, 1.0, -0.025])
		x0 += w + rng.randi() % 2
	for i in br * ho / 14: fest_.append([26 if i % 7 == 0 else 25, rng.randf_range(1.0, br - 1.0), rng.randf_range(4.0, ho - 0.6), 1.7 if i % 7 == 0 else 1.0, 1.7 if i % 7 == 0 else 1.0, -0.027])
	for y in ho: for x in br:
		var k: int = {"#": 1 if (x * 7 + y * 5) % 9 == 0 else 0, "=": 2, "^": 3, ">": 21}.get(feld(x, y), -1); if k >= 0: fest_.append([k, x + 0.5, y + 0.5, 1.0, 1.0, 0.0])
	var mm := _netz(fest_.size()); for i in fest_.size(): var q: Array = fest_[i]; _setz(mm, i, q[0], q[1], q[2], q[3], q[4], q[5])
	_mm = _netz(260); _ein = lage(_start.x, _start.y + 0.8, 0.0).origin
	var o := OmniLight3D.new(); o.light_color = Color(0.5, 0.3, 1.0); o.omni_range = 9.0; o.light_energy = 1.6; o.distance_fade_enabled = true; o.distance_fade_begin = 50.0; add_child(o); o.global_position = lage(_start.x + 1.0, 2.0, 2.0).origin
	var rg := MeshInstance3D.new(); var tq := TorusMesh.new(); tq.inner_radius = 0.98; tq.outer_radius = 1.10; tq.rings = 4; tq.ring_segments = 4; rg.mesh = tq; var rm := StandardMaterial3D.new(); rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; rm.albedo_color = Color(0.4, 2.0, 0.9); rg.material_override = rm; add_child(rg); var tr := lage(_start.x, _start.y + 0.95, 0.05); rg.global_transform = Transform3D(tr.basis * Basis(Vector3.BACK, PI * 0.25) * Basis(Vector3.RIGHT, PI * 0.5) * Basis().scaled(Vector3(1.15, 0.6, 1.15)), tr.origin); rg.name = "Rahmen"
func _netz(n: int) -> MultiMesh:
	var mi := MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; var q := QuadMesh.new(); q.size = Vector2(C, C); mm.mesh = q; mm.instance_count = n; mi.multimesh = mm; var m := ShaderMaterial.new(); m.shader = load("res://shaders/pixelwelt.gdshader"); m.set_shader_parameter("bogen", load("res://assets/textures/pixelbogen.png")); mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(mi); mi.top_level = true; mi.global_transform = Transform3D.IDENTITY; return mm
## Ein Bild aus dem Bogen, in Streifen zerlegt, damit es an der Hausecke umknickt
func _setz(mm: MultiMesh, i: int, k: int, x: float, y: float, w: float, h: float, vor: float, a := 0.0, b := 1.0, links := false) -> void:
	var t := lage(x, y, 0.03 + vor); t.basis = t.basis * Basis().scaled(Vector3(w, h, 1.0)); mm.set_instance_transform(i, t); var fx := (k % 8) / 8.0; var fy := (k / 8) / 4.0; mm.set_instance_custom_data(i, Color(fx + (1.0 - a if links else a) / 8.0, fy, (a - b if links else b - a) / 8.0, 0.25))
func _mal(k: int, x: float, y: float, w: float, h: float, vor: float, teile := 1, links := false) -> void:
	for i in teile: if _n < _mm.instance_count: _setz(_mm, _n, k, x + w * ((i + 0.5) / teile - 0.5), y, w / teile * 1.02, h, vor, float(i) / teile, float(i + 1) / teile, links); _n += 1
func _process(_dt: float) -> void:
	var c := get_viewport().get_camera_3d(); if c == null or (not drin and c.global_position.distance_to(_ein) > 90.0): return
	_n = 0; var bl := fmod(_t, BLINK * 2.0); var rest := fmod(bl, BLINK); var zuck := rest > BLINK - 0.4 and fmod(rest, 0.13) < 0.065
	for y in ho: for x in br:
		var f := feld(x, y)
		if f == "A" or f == "B": var an := (bl < BLINK) == (f == "A"); _mal((8 if f == "A" else 10) + (0 if an and not zuck else 1), x + 0.5, y + 0.5, 1, 1, 0.01)
		elif f == "F": _mal(7 if _flagge == Vector2(x + 0.5, y) else 6, x + 0.6, y + 0.7, 1.4, 1.4, 0.01)
		elif f == "J": _mal(15, x + 0.5, y + 0.5, 1, 1, 0.01)
		elif f == "G": _mal(12, x + 0.5, y + 0.8 + 0.08 * sin(_t * 5.0), 1.6, 1.6, 0.01, 4)
	for q: Vector2i in _punkte: if _punkte[q]: _mal(4, q.x + 0.5, q.y + 0.5, maxf(0.12, absf(cos(_t * 3.0 + q.x * 0.4))), 1, 0.02)
	for f in _feinde: if not f.weg: _mal(13 + int(_t * 6.0) % 2, feind_ort(f, _t), f.y + 0.5, 1.1, 1.1, 0.02, 4)
	for w in wagen: var o := wagen_ort(w, _t); for i in int(w[2]): _mal(2, o.x + i + 0.5, o.y + 0.5, 1, 1, 0.01, 2)
	if drin and _tot <= 0.0: _mal((19 if not _st.on else (16 if absf(_st.vx) < 0.4 else 17 + int(_t * 11.0) % 2)), _st.x, _st.y + 0.95, 1.9, 1.9, 0.04, 16, _links)
	for i in range(_n, int(_mm.get_meta("n", 0))): _mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.0001), _ein))
	_mm.set_meta("n", _n); $Rahmen.visible = not drin
# ---------------------------------------------------------------- Laufen und Springen in Feldern. Reine Rechnung, der Test sucht damit den Weg
static func anfang(x: float, y: float) -> Dictionary: return {"x": x, "y": y, "vx": 0.0, "vy": 0.0, "on": false, "coy": 0.0, "buf": 0.0, "halt": false}
func _voll(x: float, y: float, t: float) -> bool:
	for yy in range(floori(y + 0.02), floori(y + H - 0.02) + 1): for xx: int in [floori(x - B2), floori(x + B2)]: if fest(xx, yy, t): return true
	return false
## Liefert "" oder was passiert ist: tot, sprung, feder, stampf:<Nr>
func schritt(s: Dictionary, dt: float, t: float, ix: float, druck: bool, halten: bool, weg: Array = []) -> String:
	var was := ""; s.vx = move_toward(s.vx, ix * V, (62.0 if s.on else 40.0) * dt); s.buf = 0.12 if druck else s.buf - dt; s.coy = 0.09 if s.on else s.coy - dt
	if s.buf > 0.0 and s.coy > 0.0: s.vy = HUPF; s.on = false; s.buf = 0.0; s.coy = 0.0; s.halt = true; was = "sprung"
	if s.halt and not halten and s.vy > 0.0: s.vy *= 0.5; s.halt = false
	var nx: float = clampf(s.x + s.vx * dt, 0.4, br - 0.4); if _voll(nx, s.y, t): s.vx = 0.0
	else: s.x = nx
	var alt: float = s.y; s.vy = maxf(s.vy - G * dt, -FALL); var ny: float = alt + s.vy * dt; var stand := false
	if s.vy <= 0.0:
		for xx: int in [floori(s.x - B2), floori(s.x + B2)]:
			var yy := floori(ny - 0.001); var f := feld(xx, yy); if fest(xx, yy, t) and yy + 1.0 <= alt + 0.35: ny = yy + 1.0; stand = true
			elif f == "=" and alt >= yy + 0.98: ny = yy + 1.0; stand = true
		for w in wagen:
			var o := wagen_ort(w, t); var v := (o - wagen_ort(w, t - dt)); if s.x > o.x - B2 and s.x < o.x + w[2] + B2 and alt >= o.y + 0.97 - v.y - 0.12 and ny <= o.y + 1.02: ny = o.y + 1.0; stand = true; if not _voll(s.x + v.x, ny, t): s.x += v.x
	elif _voll(s.x, ny, t): ny = alt; s.vy = 0.0
	s.y = ny; if stand: s.vy = 0.0
	s.on = stand; var fx := floori(s.x); var fy := floori(s.y + 0.1)
	if stand and feld(fx, fy) == "J": s.vy = FEDER; s.on = false; s.halt = false; was = "feder"
	for xx: int in [floori(s.x - 0.22), floori(s.x + 0.22)]: if feld(xx, fy) == "^" and s.y < fy + 0.55: return "tot"
	if s.y < -1.0 or _voll(s.x, s.y, t): return "tot"
	for i in _feinde.size():
		var f := _feinde[i]; if f.weg or i in weg: continue
		var dx := absf(feind_ort(f, t) - s.x); var dy: float = s.y - f.y; if dx > 0.78 or dy > 0.85 or dy < -1.3: continue
		if s.vy < -1.0 and dy > 0.15: s.vy = HUPF * 0.8; s.halt = false; return "stampf:%d" % i
		return "tot"
	return was
func am_ziel(s: Dictionary) -> bool:
	for dx in [-1, 0, 1]: if feld(floori(s.x) + dx, floori(s.y + 0.4)) == "G": return true
	return false
# ---------------------------------------------------------------- Spielablauf
func _neu() -> void:
	_st = anfang(_start.x, _start.y); _flagge = Vector2(-1, -1); for f in _feinde: f.weg = false
func _physics_process(dt: float) -> void:
	_t += dt; _sperr -= dt; var p := Game.player; if p == null: return
	if not drin:
		var tr := lage(_start.x, _start.y); var l := tr.affine_inverse() * p.global_position; if _sperr <= 0.0 and Game.state == Game.State.PLAY and not p._dead and absf(l.x) < 1.0 and l.z < 0.85 and l.z > -0.5 and l.y > -1.7 and l.y < 1.7 and p.st in [Nilo.S.NORMAL, Nilo.S.DASH, Nilo.S.WALL]: _rein()
		return
	if p.global_position.distance_to(_ich) > 1.5: _schluss(); return         # jemand anderes hat ihn versetzt: ueber die Karte weggereist
	if Game.state != Game.State.PLAY: return
	if _tot > 0.0:
		_tot -= dt; if _tot <= 0.0: var a := _flagge if _flagge.x >= 0.0 else _start; _st = anfang(a.x, a.y); _links = false; _setz_ihn(); for f in _feinde: f.weg = false
		return
	var ix := Game.move_input().x; ix = 0.0 if absf(ix) < 0.25 else clampf(ix * 1.25, -1.0, 1.0); if ix != 0.0: _links = ix < 0.0
	var was := schritt(_st, dt, _t, ix, Game.frisch("jump"), Game.gedrueckt("jump")); var ort_ := lage(_st.x, _st.y + 0.9, 0.3).origin
	match was.get_slice(":", 0):
		"sprung": Sfx.play("spiel_punkt", -8, 0.03, 0.62)
		"feder": Sfx.play("spring", -4); Game.buzz(20, 0.4)
		"stampf": _feinde[int(was.get_slice(":", 1))].weg = true; Sfx.play("squash", -3); Fx.burst("pixel", ort_, 0.8); Game.buzz(25, 0.5)
		"tot": _tot = 0.8; Sfx.play("pixel"); Fx.burst("pixel", ort_, 1.6); Game.buzz(70, 0.8)
	_setz_ihn(); if _tot > 0.0: return
	for q in muenzen(_st): _punkte[q] = false; Game.add_button(); Sfx.coin(); Fx.burst("spark", lage(q.x + 0.5, q.y + 0.5, 0.15).origin, 0.5)
	var fl := Vector2(floori(_st.x) + 0.5, floori(_st.y + 0.3)); if feld(floori(_st.x), int(fl.y)) == "F" and _flagge != fl: _flagge = fl; Sfx.play("spiel_reihe", -5)
	if am_ziel(_st): _fertig()
	_halt = _halt + dt if Game.gedrueckt("pound") else 0.0; if drin and _halt > 0.45: _raus(lage(_st.x, _st.y, 1.6).origin, atan2(lage(_st.x, 0).basis.z.x, lage(_st.x, 0).basis.z.z))
## Nilo selbst steht unsichtbar vor der Wand, immer genau dort, wo die flache Figur ist
var _ich := Vector3.ZERO
var _halt := 0.0
func _setz_ihn() -> void: _ich = lage(_st.x, maxf(_st.y, 0.0), 0.6).origin; Game.player.global_position = _ich; Game.player.reset_physics_interpolation()
## Muenzen, die die Figur gerade beruehrt. Es zaehlt nur das flache Bild: ihr Kasten gegen den der Muenze
func muenzen(s: Dictionary) -> Array[Vector2i]:
	var o: Array[Vector2i] = []
	for x in range(floori(s.x - 0.9), floori(s.x + 0.9) + 1): for y in range(floori(s.y - 0.4), floori(s.y + 2.1) + 1):
		var q := Vector2i(x, y); if _punkte.get(q, false) and absf(x + 0.5 - s.x) < 0.92 and y + 0.5 > s.y - 0.35 and y + 0.5 < s.y + 2.15: o.append(q)
	return o
func _rein() -> void:
	drin = true; _halt = 0.0; _tot = 0.0; _neu(); _setz_ihn(); var p := Game.player; p.stop_all(); p.st = Nilo.S.LOCK; p._still = true; Fx.burst("pixel", p.global_position + Vector3.UP * 0.7, 1.6); Sfx.play("spiel_an"); p.visual.visible = false; p.funke.visible = false; _kn = normale(_st.x); _kp = lage(_st.x, _st.y + 2.0).origin; Game.cam.fest = _kamera; Game.hint.emit("Lauf nach rechts und spring wie sonst auch.\nHalt {pound} gedrückt, wenn du wieder aus der Wand raus willst."); get_tree().create_timer(5.0, false).timeout.connect(func() -> void: if Game.hud._note_raw.begins_with("Lauf nach rechts"): Game.hint.emit(""))
func _kamera() -> Array:
	var dt := get_process_delta_time(); var k := 1.0 - exp(-dt * 5.0); _kn = _kn.lerp(normale(_st.x), k).normalized(); var y := clampf(_st.y + 1.2, 3.2, maxf(3.2, ho - 3.4)); _kp = _kp.lerp(lage(clampf(_st.x + (0.8 if not _links else -0.8), 0.5, br - 0.5), y).origin, 1.0 - exp(-dt * 6.0)); return [_kp + _kn * 8.6 + Vector3.UP * 0.4, _kp, 56.0]
func _schluss() -> void:
	drin = false; _sperr = 1.5; var p := Game.player; p.visual.visible = true; p.funke.visible = true; p._still = false; if p.st == Nilo.S.LOCK: p.st = Nilo.S.NORMAL
	Game.cam.fest = Callable(); Game.cam._focus = p.global_position + Vector3.UP
func _raus(o: Vector3, yaw: float) -> void: var p := Game.player; _schluss(); p.teleport(o, yaw); p.velocity = Vector3(sin(yaw), 0, cos(yaw)) * 3.0; Game.cam.snap(yaw + PI); Fx.burst("pixel", o + Vector3.UP * 0.7, 1.6); Sfx.play("spiel_aus", -4)
func _fertig() -> void: Fx.burst("konfetti", lage(_st.x, _st.y + 1.0, 0.5).origin, 1.5); _raus(ausgang, ausgang_yaw); Sfx.play("spiel_reihe"); if not Game.has_light(Game.world, gruppe): Game.level.fertig(gruppe)
