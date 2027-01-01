class_name Langerflur
extends Traumraum
## Ein Flur mit einer Tuer, die vor Nilo davonlaeuft. Geht er von ihr weg, kommt sie hinterher. Also muss er rueckwaerts durch den ganzen Flur, und dort hat der Boden Loecher.
## Der Flur liegt laengs z: Bei z < 0 wiederholt er sich ohne Ende (alle 16 m), bei z > 0 beginnt die Strecke. Die Tuer steht immer auf der Seite von -z.
const LANG := 134.0
const WEIT := 25.0                       ## so weit ist die Tuer am Anfang weg
const NAH := 3.1
const PERIODE := 16.0
const B := 3.2                            ## halbe Breite
const LOCH := [[12.0, 16.0], [24.0, 28.0], [30.0, 34.0], [66.0, 70.0], [100.0, 104.0], [110.0, 114.0], [118.0, 122.0]]
const BRUECHIG := [[90.0, 100.0], [104.0, 110.0], [114.0, 118.0], [122.0, 128.0]]          ## Dielen, die nach dem Betreten wegbrechen
const KOMMODE := [[19.5, -1.75, 0.0], [20.0, 1.55, 0.1], [84.5, 0.0, 0.0]]
const GARDEROBE := [[38.5, -2.45], [42.5, 2.45], [53.0, 2.45], [59.0, -2.45]]
const PENDEL := [[50.0, 0.0], [56.0, 1.6], [62.0, 3.0], [68.0, 0.8], [112.0, 0.0], [120.0, 1.7]]
const TEPPICH := [72.5, 88.0]             ## hier rollen die Teppiche: von rechts nach links in diesem Bereich
const SCHWUNG := 0.62                     ## so weit, dass auch an der Wand kein Platz bleibt
const MARKEN := [46.0, 89.0]
class Diele:
	var n: Node3D; var b: CollisionShape3D; var t := -1.0; var z := 0.0; var v := 0.0
class Garderobe:
	var n: Node3D; var arme: Array[Node3D] = []; var z := 0.0; var s := 1.0; var t := 0.0; var k := 0.0
class Uhr:
	var n: Node3D; var p: Node3D; var z := 0.0; var ph := 0.0; var halt := 0.0; var w := 0.0
class Rolle:
	var n: Node3D; var z := 0.0; var y := 0.0; var v := 0.0; var an := false
var _dielen: Array[Diele] = []
var _gard: Array[Garderobe] = []
var _uhren: Array[Uhr] = []
var _rollen: Array[Rolle] = []
var _tuer: Node3D
var _tz := -WEIT                         ## Tuer, oertlich
var _ty := 0.0
var _tv := 0.0                           ## Lauftempo der Tuer, fuer die Schlappen
var _tt := 0.0
var _hoff := 0.0
var _kam := Vector3(0, 3.0, 7.0)
var _blick := 0.0
var _vor := 0.0                          ## 1 = er laeuft auf die Kamera zu
var _t := 0.0
var _lampen: Array[OmniLight3D] = []
var _teppich := 0.0
var _hin := 0.0                          ## so lange rennt er schon hinterher
var _gesagt := 0
var da := false
var _stufe := 0
const ANSAGE := "Da hinten ist die Tür, mehr gibt es hier nicht.\nGeh einfach hindurch."
func _init() -> void: regel = ANSAGE
func grenze() -> float: return 240.0
func tiefe() -> float: return global_position.y - 9.0
## Wer schon an einer Lampe war, faengt dort wieder an
func start_ort() -> Vector3: return global_position + (Vector3(0, 0.1, MARKEN[_stufe - 1] + 0.6) if _stufe > 0 and not da else Vector3(0, 0.1, 0.0))
func start_yaw() -> float: return 0.0 if _stufe > 0 and not da else PI
static func loch(z: float) -> bool: return LOCH.any(func(l: Array) -> bool: return z > l[0] and z < l[1])
static func bruechig(z: float) -> bool: return BRUECHIG.any(func(l: Array) -> bool: return z > l[0] and z < l[1])
func _bau() -> void:
	for i in range(-7, 18): glb("lflur_wand%d" % (absi(i) % 2), Vector3(0, 0, i * 8.0 + 4.0))
	for b: StaticBody3D in find_children("*", "StaticBody3D", true, false): b.add_to_group("glatt")
	var z := -56.0
	while z < LANG + 2.0:
		var m := z + 1.0
		if not loch(m):
			if bruechig(m):
				var d := Diele.new(); d.z = m; d.n = glb("lflur_diele", Vector3(0, 0, m)); for b: Node in d.n.find_children("*", "StaticBody3D", true, false): b.free()
				var s := StaticBody3D.new(); s.collision_layer = 1; s.add_to_group("glatt"); s.add_to_group("fluechtig"); s.position = Vector3(0, -0.25, m); add_child(s); d.b = Ent.box(s, Vector3(2.0 * B, 0.5, 2.0)); _dielen.append(d)
			else:
				var vl := loch(m - 2.0) and not bruechig(m); var nl := loch(m + 2.0) and not bruechig(m); var n := glb("lflur_diele", Vector3(0, 0, m)); if vl or nl: glb("lflur_bruch", Vector3(0, 0, m + (-1.0 if vl else 1.0)), 0.0 if vl else PI)
				for b: StaticBody3D in n.find_children("*", "StaticBody3D", true, false): b.add_to_group("glatt")
		z += 2.0
	for i in range(-7, 12): if i < 1: glb("lflur_laeufer", Vector3(0, 0.005, i * 8.0 + 4.0))
	# Unter den Dielen ist es stockfinster
	var gr := MeshInstance3D.new(); var gm := PlaneMesh.new(); gm.size = Vector2(70, 320); gr.mesh = gm; var ma := StandardMaterial3D.new(); ma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ma.albedo_color = Color(0.030, 0.018, 0.070); ma.disable_fog = true; gr.material_override = ma; gr.position = Vector3(0, -5.0, 40.0); add_child(gr)
	wand(Vector3(8, 8, 0.6), Vector3(0, 3, LANG + 2.3)); glb("lflur_wand0", Vector3(0, 0, LANG + 5.4), PI * 0.5); glb("flur_kommode", Vector3(0, 0, LANG + 1.4), PI); glb("flur_blumen", Vector3(0.1, 1.63, LANG + 1.4))
	for k: Array in KOMMODE: var m := glb("lflur_kommode", Vector3(k[1], 0, k[0]), PI + float(k[2])); m.scale = Vector3(1.28 if absf(k[1]) > 0.1 else 1.0, 1.0, 1.0); var b := wand(Vector3(2.55 if absf(k[1]) > 0.1 else 2.4, 1.63, 1.2), Vector3(k[1], 0.815, k[0])); b.rotation.y = k[2]
	for g: Array in GARDEROBE:
		var q := Garderobe.new(); q.z = g[0]; q.s = signf(g[1]); q.n = glb("garderobe", Vector3(g[1], 0, g[0]), -PI * 0.5 * q.s); for i in 3: q.arme.append(q.n.find_child("arm%d" % i, true, false))
		for b: StaticBody3D in q.n.find_children("*", "StaticBody3D", true, false): b.add_to_group("glatt")
		_gard.append(q)
	for u: Array in PENDEL: var q := Uhr.new(); q.z = u[0]; q.ph = u[1]; q.n = glb("pendeluhr", Vector3(0, 5.15, u[0]), 0.0); q.p = q.n.find_child("pendel", true, false); _uhren.append(q)
	for i in 4: var q := Rolle.new(); q.n = glb("teppichrolle", Vector3.ZERO); q.n.visible = false; _rollen.append(q)
	_tuer = glb("fluchttuer", Vector3(0, 0, -WEIT)); _tuer.find_child("blatt", true, false)
	for i in 5: _lampen.append(lampe(Vector3(0, 4.2, 0), Color(1.0, 0.76, 0.48), 11.0, 2.1))
	for m: float in MARKEN: glb("nachtlampe1", Vector3(-2.5, 0, m), 0.0, 0.8); lampe(Vector3(-2.3, 2.6, m), Color(1.0, 0.85, 0.6), 6.0, 1.6)
func _neu() -> void:
	da = Game.geloest("flur"); _tz = -WEIT; _ty = 0.0; _hin = 0.0; _gesagt = 0; _blick = 0.0; _vor = 0.0; _teppich = 0.0; for d in _dielen: _heil(d)
	for r in _rollen: r.an = false; r.n.visible = false
	_lid(0.0); _blatt(1.0 if da else 0.0)
	if da: _tz = -6.0; _licht_hin()
	regel = "" if _stufe > 0 or da else ANSAGE
	if _stufe > 0 and not da: _tz = MARKEN[_stufe - 1] - dist(MARKEN[_stufe - 1])
func _heil(d: Diele) -> void: d.t = -1.0; d.v = 0.0; d.n.position = Vector3(0, 0, d.z); d.n.rotation = Vector3.ZERO; d.n.visible = true; d.b.disabled = false
func _licht_hin() -> void: if _licht and is_instance_valid(_licht): _licht.global_position = global_position + Vector3(0, 1.35, _tz + 1.5)
func dist(z: float) -> float: return lerpf(WEIT, NAH, clampf(z / (LANG - 4.0), 0.0, 1.0))
func _lauf(dt: float) -> void:
	var p := Game.player; var q := to_local(p.global_position); _t += dt
	if not da and q.z < -PERIODE: p.global_position.z += PERIODE; p.reset_physics_interpolation(); _tz += PERIODE; _kam.z += PERIODE; q.z += PERIODE; if p._sicher != Vector3.INF: p._sicher.z = global_position.z
	if not da:
		var ziel := q.z - dist(q.z); var alt := _tz; _tz = lerpf(_tz, ziel, 1.0 - exp(-dt * 6.0)); _tv = lerpf(_tv, (_tz - alt) / maxf(dt, 0.001), 1.0 - exp(-dt * 8.0))
		if p.velocity.z < -3.0 and q.z < 8.0: _hin += dt
		if _hin > 3.0 and _gesagt == 0: _gesagt = 1; Game.level.merk_text("flur_weg")
		elif _hin > 9.0 and _gesagt == 1: _gesagt = 2; Game.level.merk_text("flur_tipp")
		if q.z > LANG - 2.5 and p.is_on_floor(): _erwischt(p); return
	_tuer_an(dt); _gefahr(dt, p, q)
	for i in MARKEN.size(): if _stufe == i and q.z > MARKEN[i] and p.is_on_floor(): _stufe = i + 1; Sfx.play("bereit", -6); p.heal(3); Fx.burst("glow", to_global(Vector3(-2.5, 2.4, MARKEN[i])), 1.0)
## die Tuer trippelt, huepft ueber Loecher und Moebel und schielt zu Nilo
func _tuer_an(dt: float) -> void:
	_tt += dt * (2.0 + absf(_tv) * 1.5); var l := absf(_tv) > 0.4; var hoch := 0.0
	for a: Array in LOCH: hoch = maxf(hoch, 1.3 * smoothstep(a[0] - 1.6, a[0] + 0.6, _tz) * (1.0 - smoothstep(a[1] - 0.6, a[1] + 1.6, _tz)))
	for k: Array in KOMMODE: hoch = maxf(hoch, 2.1 * smoothstep(1.9, 0.9, absf(_tz - float(k[0]))))
	for a: Array in BRUECHIG: hoch = maxf(hoch, 0.9 * smoothstep(a[0] - 1.0, a[0], _tz) * (1.0 - smoothstep(a[1], a[1] + 1.0, _tz)))
	_ty = lerpf(_ty, hoch, 1.0 - exp(-dt * 9.0)); _tuer.position = Vector3(0, _ty + (absf(sin(_tt * 3.1)) * 0.16 if l else 0.0), _tz); _tuer.rotation.z = (sin(_tt * 3.1) * 0.05 if l else 0.0); _tuer.rotation.x = clampf(_tv * 0.012, -0.12, 0.12)
	for i in 2: var s := _tuer.find_child("schuh%d" % i, true, false) as Node3D; s.position.y = maxf(0.0, sin(_tt * 3.1 + PI * i)) * 0.32 if l else 0.0; s.position.z = cos(_tt * 3.1 + PI * i) * 0.35 * signf(_tv) if l else 0.0
	var q := to_local(Game.player.global_position); var pu := _tuer.find_child("pup", true, false) as Node3D; pu.position.x = 1.15 + clampf(q.x * 0.05, -0.12, 0.12); var bl := fmod(_t, 3.7) < 0.13; _lid(1.0 if bl else (0.0 if _tv < -1.0 else 0.28))
	if l and fmod(_tt * 3.1, PI) < dt * (2.0 + absf(_tv) * 1.5) * 3.1: Sfx.at("step_wood%d" % (int(_tt) % 3), _tuer.global_position, -14, 0.1, 1.2)
func _lid(k: float) -> void: var l := _tuer.find_child("lid", true, false) as Node3D; l.scale.y = lerpf(0.35, 1.9, k)
func _blatt(k: float) -> void: (_tuer.find_child("blatt", true, false) as Node3D).rotation.y = -1.95 * smoothstep(0.0, 1.0, k)
func _gefahr(dt: float, p: Nilo, q: Vector3) -> void:
	var hin := Game.state == Game.State.PLAY and not p._dead
	for d in _dielen:
		if d.t < 0.0:
			if not da and absf(q.z - d.z) < 1.05 and q.y > -0.2 and q.y < 0.15 and p.is_on_floor() and hin: d.t = 0.0; Sfx.at("diele", d.n.global_position, -5, 0.1)
		else:
			d.t += dt
			if d.t < 0.42: d.n.rotation.z = sin(_t * 60.0) * 0.012; d.n.position.y = -d.t * 0.12
			elif d.t < 3.2:
				if not d.b.disabled: d.b.disabled = true; Fx.burst("dust", d.n.global_position, 0.9)
				d.v += 26.0 * dt; d.n.position.y -= d.v * dt; d.n.rotation.x += dt * 0.5; d.n.rotation.z += dt * 0.3; if d.n.position.y < -14.0: d.n.visible = false
			elif absf(q.z - d.z) > 5.0 or d.t > 4.2: _heil(d); d.n.scale = Vector3(1, 0.05, 1); create_tween().tween_property(d.n, "scale", Vector3.ONE, 0.25)
	for g in _gard:
		var ab := q.z - g.z; var fern := absf(_tz - g.z) < 3.0; var will := 1.0 if absf(ab) < 3.4 and not fern and not da else 0.0; g.t += dt
		if will > 0.0 and g.k <= 0.0 and g.t > 1.25: g.k = 0.001; g.t = 0.0; Sfx.at("whoosh", g.n.global_position, -6, 0.1, 0.7)
		if g.k > 0.0:                                              # ausholen, zugreifen, zurueck
			g.k += dt; var w := 0.0
			if g.k < 0.34: w = -0.35 * smoothstep(0.0, 0.34, g.k)
			elif g.k < 0.62: w = lerpf(-0.35, 1.0, smoothstep(0.34, 0.50, g.k))
			else: w = 1.0 - smoothstep(0.62, 1.1, g.k)
			_arme(g, w); var hand := g.k > 0.38 and g.k < 0.70
			if hand and hin and absf(ab) < 1.0 and q.x * g.s > -0.95 and q.y < 2.6: p.hurt(Vector3(g.n.global_position.x, p.global_position.y, g.n.global_position.z - 0.5), 6.5)
			if g.k > 1.1: g.k = 0.0; g.t = 0.0
		else: _arme(g, 0.10 * sin(_t * 1.6 + g.z) if not fern else -0.5)
	for u in _uhren:
		var fern := absf(_tz - u.z) < 2.6; u.halt = move_toward(u.halt, 1.0 if fern else 0.0, dt * 3.0); var a := _t * 2.35 + u.ph; u.w = lerpf(sin(a) * SCHWUNG, 0.95, u.halt); u.p.rotation.z = u.w
		u.n.visible = to_local(Game.cam.global_position).z - u.z > 1.3 or to_local(Game.cam.global_position).z < u.z - 1.0
		var o := Vector3(sin(u.w) * 4.25, 5.15 - cos(u.w) * 4.25, u.z); var c := q + Vector3.UP * 0.65; if hin and absf(c.z - o.z) < 0.62 and Vector2(c.x - o.x, c.y - o.y).length() < 1.22: p.hurt(global_position + Vector3(o.x - signf(cos(a)) * 1.0, q.y, o.z), 7.0); Sfx.at("glocke", global_position + o, -6, 0.05, 0.7)
		if absf(sin(a)) < 0.05 and absf(q.z - u.z) < 14.0 and u.halt < 0.5: Sfx.at("whoosh", global_position + o, -13, 0.05, 0.6)
	# Teppiche kommen von vorn angerollt und fallen ins Loch
	if q.z > TEPPICH[0] - 6.0 and q.z < TEPPICH[1] - 1.0 and not da:
		_teppich -= dt
		if _teppich <= 0.0:
			_teppich = 1.9; for r in _rollen: if not r.an: r.an = true; r.z = TEPPICH[1]; r.y = 0.82; r.v = 0.0; r.n.visible = true; Sfx.at("kugel_rollt", global_position + Vector3(0, 0, r.z), -4, 0.05, 0.8); break
	for r in _rollen:
		if not r.an: continue
		r.z -= 6.2 * dt; if r.z < 70.0 + 0.4: r.v += 24.0 * dt; r.y -= r.v * dt
		elif absf(r.z - 84.5) < 1.5: r.y = lerpf(r.y, 2.45, 1.0 - exp(-dt * 16.0))      # holpert ueber die Kommode
		else: r.y = lerpf(r.y, 0.82, 1.0 - exp(-dt * 12.0))
		r.n.position = Vector3(0, r.y, r.z); r.n.rotation.x -= 6.2 / 0.8 * dt; if r.y < -8.0: r.an = false; r.n.visible = false
		var c := q + Vector3.UP * 0.5; if hin and r.y > 0.0 and Vector2(c.z - r.z, c.y - r.y).length() < 1.16:
			if q.y > r.y + 0.35 and p.velocity.y < 0.0: p.bounce(2.4, "bounce", "jump2")
			else: p.hurt(global_position + Vector3(q.x, q.y, r.z), 7.0)
func _arme(g: Garderobe, w: float) -> void:
	for i in 3: g.arme[i].rotation.y = [-0.2, 0.25, 0.0][i] * (1.0 - absf(w)) - PI * 0.5 + (1.0 - clampf(w, -0.5, 1.0)) * [1.15, -1.15, 0.9][i]; g.arme[i].rotation.z = 0.25 - 0.45 * maxf(0.0, w) + 0.6 * maxf(0.0, -w)
## Am Ende des Flurs: Die Tuer ist ihm nachgelaufen und steht jetzt direkt hinter ihm
func _erwischt(p: Nilo) -> void:
	da = true; _tv = 0.0; for r in _rollen: r.an = false; r.n.visible = false
	Sfx.play("bereit"); Game.level.merk_text("flur_da"); var t := create_tween(); t.tween_property(self, "_tz", LANG - 2.5 - NAH - 1.2, 0.5).set_trans(Tween.TRANS_SINE); t.tween_method(_blatt, 0.0, 1.0, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_callback(func() -> void: Game.level.fertig("flur"); _licht_hin(); Fx.burst("konfetti", _tuer.global_position + Vector3(0, 3, 1.5), 1.2))
	p._sicher = p.global_position
func kamera() -> Array: return [global_position + _kam, global_position + Vector3(_kam.x * 0.8, 1.75 - 0.35 * _vor, _blick), lerpf(54.0, 66.0, _vor)]
func _stell(dt: float) -> void:
	var p := Game.player; var q := to_local(p.global_position); var v := 1.0 if q.z > 7.0 or p.velocity.z > 2.0 else 0.0; if da: v = 0.0
	_vor = lerpf(_vor, v, 1.0 - exp(-dt * 2.4)); var ab := lerpf(6.0, 9.6, _vor); var z := minf(q.z + ab, LANG + 1.0); _kam = Vector3(lerpf(_kam.x, q.x * 0.35, 1.0 - exp(-dt * 5.0)), lerpf(2.8, 3.3, _vor), lerpf(_kam.z, z, 1.0 - exp(-dt * 9.0))); _blick = _kam.z - ab - 2.0
	for i in _lampen.size(): var n := roundf(q.z / 4.0) + i - 2; _lampen[i].position = Vector3(1.9 if int(n) % 2 == 0 else -1.9, 3.9, n * 4.0 + 1.0)
