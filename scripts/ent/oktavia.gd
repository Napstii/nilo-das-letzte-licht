class_name Oktavia
extends Node3D
## Oktavia an ihrer Wasserorgel. Ursprung = Mitte vom Saalboden, sie sitzt im Norden (-z). Alles laeuft im Takt, 120 Schlaege in der Minute.
## Aus den Trichtern kommen Ringe. Im richtigen Moment gehupt, fliegen sie zurueck und verstopfen den Trichter. Sind genug zu, geht der Orgel die Luft aus:
## Der Blasenvorhang um den Notenstaender faellt weg, und dort steckt Miras Birne als Leselampe. Ein Schwimmstoss darauf ist ein Treffer. Drei Treffer, drei Runden.
## Runde 1: drei Trichter, ab und zu Noten. Runde 2: vier, dazu Arme aus dem Boden und der Strudel im Abfluss; ein Arm putzt Trichter wieder frei. Runde 3: alle fuenf, alles schneller.
## Wer verliert, faengt die Runde neu an, nicht den ganzen Kampf.
signal beaten
enum K { SLEEP, WAKE, KAMPF, LUFT, HURT, DEAD }
const HP := 3
const NAME_ := "OKTAVIA"
const SITZ := Vector3(0, 0, -18.4)
const BIRNE := Vector3(0, 5.72, -10.7)
const HOERNER := [Vector2(-52, 8.5), Vector2(52, 8.5), Vector2(0, 16.2), Vector2(-98, 12.5), Vector2(98, 12.5)]      ## Winkel, Hoehe: wie in blender/aqua_orgel.py
const TOENE := [-5.0, 0.0, 7.0, -12.0, 3.0]                       ## Tonhoehe je Trichter, in Halbtoenen
const FARBEN := [Color(0.80, 0.22, 0.95), Color(0.25, 0.45, 1.0), Color(1.0, 0.25, 0.55), Color(0.15, 0.80, 0.85), Color(0.55, 0.85, 0.25)]
const SPB := 0.5                                                  ## Sekunden pro Schlag
const TREFF := 0.14                                               ## so viel nach dem Schlag ist der Ring da
const RUNDEN := [
	{"hoerner": [0, 1, 2], "flug": 4, "lang": 16, "luft": 15, "plan": [[0, "ring"], [4, "ring"], [6, "faecher", 5], [8, "ring"], [11, "faecher", 5], [12, "ring"]]},
	{"hoerner": [0, 1, 3, 4], "flug": 4, "lang": 32, "luft": 14, "plan": [[0, "arm", 1], [1, "ring"], [5, "ring"], [8, "sog", 8], [9, "ring"], [13, "ring"], [16, "arm", 2], [18, "ring"], [19, "ring"], [23, "faecher", 7], [24, "sog", 6], [25, "ring"], [29, "ring"]]},
	{"hoerner": [0, 1, 2, 3, 4], "flug": 3, "lang": 32, "luft": 16, "plan": [[0, "arm", 2], [1, "ring"], [3, "ring"], [4, "ring"], [7, "kranz", 9], [8, "ring"], [10, "arm", 1], [11, "ring"], [12, "ring"], [15, "sog", 8], [16, "ring"], [18, "ring"], [20, "ring"], [22, "kranz", 9], [24, "arm", 2], [25, "ring"], [27, "ring"], [28, "ring"], [30, "kranz", 9]]}]
var st := K.SLEEP
var hp := HP
var home := Vector3.ZERO
var freund := false
var _a: AnimationPlayer
var _m: Node3D
var _cur := ""
var _t := 0.0
var _n := 0
var _b := 0.0                          ## Takt in Schlaegen
var _bi := 0
var _start := 0
var _plan: Array = []
var _spaeter: Array = []               ## [Schlag, Aufruf]
var _h: Array[Dictionary] = []         ## Trichter: n Netz, licht, zu (seit welchem Schlag, sonst -1), dran, ort, ring
var _arme: Array[Fangarm] = []
var _putzer := -1
var _ringe: Array[Tonring] = []
var _noten: Array[Tonnote] = []
var _letztes := -1
var _birne: OktBirne
var _licht: OmniLight3D
var _vorhang: MeshInstance3D
var _vmt: ShaderMaterial
var _vbl: CPUParticles3D
var _vk := 0.0
var _trichter: MeshInstance3D
var _tmt: ShaderMaterial
var _sog_bis := -1.0
var _sog := 0.0
var _seen := false
var _tot := false
var _aus_k := false
var _weg_t := 0.0
var _erklaert := {}
var _fehlt := 0
var _verloren := 0
var _mitte := Vector3.ZERO
var _gehupt_nr := 0

static func pol(a: float, r: float, y := 0.0) -> Vector3: return Vector3(sin(deg_to_rad(a)) * r, y, -cos(deg_to_rad(a)) * r)
func _ready() -> void:
	home = global_position; _m = Ent.glb("oktavia"); _m.position = SITZ; add_child(_m); _a = _m.find_child("AnimationPlayer", true, false); _play("spiel"); set_meta("neig", true); _mitte = home + SITZ + Vector3(0, 7.4, 0); set_meta("mitte", _mitte)
	var k := StaticBody3D.new(); k.collision_layer = 1; k.add_to_group("glatt"); add_child(k); var c := Ent.cyl(k, 2.45, 10.0, 5.0); c.position += SITZ; var c2 := Ent.cyl(k, 4.6, 1.2, 4.6); c2.position += SITZ + Vector3(0, 0, -0.6)
	for i in HOERNER.size():
		var q: Vector2 = HOERNER[i]; var n := Ent.glb("okt_horn"); add_child(n); n.position = pol(q.x, 23.6, q.y); n.rotation.y = -deg_to_rad(q.x); var s := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2.ONE * 4.6; s.mesh = qm; var mt := ShaderMaterial.new(); mt.shader = load("res://shaders/schein.gdshader"); mt.set_shader_parameter("farbe", FARBEN[i]); s.material_override = mt; s.position = Vector3(0, 0, 3.7); s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(s)
		var st_ := StaticBody3D.new(); st_.collision_layer = 1; st_.add_to_group("glatt"); n.add_child(st_); Ent.sphere(st_, 2.0, 0.0); (st_.get_child(0) as Node3D).position = Vector3(0, 0, 2.9); _h.append({"n": n, "mt": mt, "zu": -1.0, "k": 0.0, "dran": false, "ort": home + pol(q.x, 19.6, q.y), "gr": 1.0, "ring": null})
	for i in 8: var a := Fangarm.new(); a.position = pol(22.5 + 45.0 * i, 15.0, 0.0); a.takt = SPB; add_child(a); _arme.append(a); a.geputzt.connect(_geputzt)
	_birne = OktBirne.new(); _birne.chef = self; _birne.position = BIRNE; add_child(_birne); _licht = OmniLight3D.new(); _licht.light_color = Color(1.0, 0.80, 0.45); _licht.light_energy = 2.0; _licht.omni_range = 9.0; _licht.light_specular = 0.2; _licht.position = BIRNE + Vector3(0, 0.9, 0.5); add_child(_licht)
	_vorhang = _rohr([[5.3, 1.3], [5.2, 4.0], [4.9, 7.0], [4.4, 10.0]], 0.0); _vmt = _vorhang.material_override; _vorhang.position = Vector3(BIRNE.x, 0, BIRNE.z); _vmt.set_shader_parameter("tempo", -12.0); _vmt.set_shader_parameter("farbe", Color(1, 1, 1))
	_trichter = _rohr([[14.0, 10.0], [10.5, 6.6], [7.2, 4.0], [4.6, 2.0], [3.1, 0.3]], 0.13); _tmt = _trichter.material_override; _tmt.set_shader_parameter("tempo", 16.0)
	_vbl = CPUParticles3D.new(); _vbl.amount = 260 if Look.plus() else 110; _vbl.lifetime = 1.9; _vbl.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING; _vbl.emission_ring_axis = Vector3.UP; _vbl.emission_ring_radius = 5.3; _vbl.emission_ring_inner_radius = 4.6; _vbl.emission_ring_height = 0.3; _vbl.direction = Vector3.UP; _vbl.spread = 5.0; _vbl.gravity = Vector3.UP * 1.5; _vbl.initial_velocity_min = 3.0; _vbl.initial_velocity_max = 5.0; _vbl.scale_amount_min = 0.5; _vbl.scale_amount_max = 1.9
	var vq := QuadMesh.new(); vq.size = Vector2.ONE * 0.26; vq.material = Fx._mat("p_blase", false); _vbl.mesh = vq; _vbl.color = Color(0.95, 0.99, 1.0, 0.9); _vbl.position = Vector3(BIRNE.x, 1.2, BIRNE.z); _vbl.emitting = false; add_child(_vbl)
	if Game.erledigt(Game.world, "orgel1"): zahm()
## Schlauch mit Stroemungsstreifen, aus einem Profil [Radius, Hoehe]; dreh: so stark laufen die Streifen im Kreis
func _rohr(prof: Array, dreh: float) -> MeshInstance3D:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 48; var l := 0.0; var fein := 5; var q: PackedVector2Array = []
	for i in prof.size() - 1:
		for j in fein: q.append(Vector2(prof[i][0], prof[i][1]).lerp(Vector2(prof[i + 1][0], prof[i + 1][1]), j / float(fein)))
	q.append(Vector2(prof[-1][0], prof[-1][1]))
	for i in q.size():
		if i > 0: l += q[i].distance_to(q[i - 1])
		for j in n + 1: var a := TAU * j / n; s.set_normal(Vector3(cos(a), 0.3, sin(a)).normalized()); s.set_uv(Vector2(j / float(n) + l * dreh, l)); s.add_vertex(Vector3(cos(a) * q[i].x, q[i].y, sin(a) * q[i].x))
	for i in q.size() - 1:
		for j in n: var a := i * (n + 1) + j; for x: int in [a, a + 1, a + n + 1, a + 1, a + n + 2, a + n + 1]: s.add_index(x)
	var m := MeshInstance3D.new(); m.mesh = s.commit(); var mt := ShaderMaterial.new(); mt.shader = load("res://shaders/stroemung.gdshader"); mt.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); mt.set_shader_parameter("k", 0.0); m.material_override = mt; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visible = false; add_child(m); return m
## Nach dem Kampf: Sie spielt nur noch zum Spass
func zahm() -> void: _raeum(); freund = true; st = K.DEAD; _birne.weg(); _licht.light_energy = 0.0; _play("stolz")
func _play(n: String, sp := 1.0) -> void:
	if _cur != n: _cur = n; _a.play(n, 0.18, sp)
func _neu(n: String, sp := 1.0, dann := "") -> void:
	_cur = n; _a.stop(true); _a.play(n, 0.12, sp)
	if dann != "": _a.queue(dann); _cur = dann
func runde() -> Dictionary: return RUNDEN[clampi(HP - hp, 0, 2)]
func kopf() -> Vector3: return home + SITZ + Vector3(0, 7.4, 1.8)
func mund() -> Vector3: return home + SITZ + Vector3(0, 6.5, 2.4)
func im_saal(o: Vector3) -> bool: var h := o - home; return Vector2(h.x, h.z).length() < 27.0 and h.y > -2.0 and h.y < 31.0
func _sag(t: String, sek := 5.0) -> void:
	Game.hint.emit(t); var an := t.left(14); await get_tree().create_timer(sek, false).timeout
	if Game.hud._note_raw.begins_with(an): Game.hint.emit("")
func _einmal(k: String, t: String, sek := 6.0) -> void:
	if not _erklaert.has(k): _erklaert[k] = true; _sag(t, sek)
func _ruf(t: String, sek := 2.8) -> void:
	if Game.hud._note_raw == "" and not Game.level.fast: _sag("@Oktavia@" + t, sek)

func _physics_process(dt: float) -> void:
	var p := Game.player
	_bild(dt, p)
	if p == null or st == K.DEAD: return
	if Game.state == Game.State.CUTSCENE: _t = 0.0; return
	_t += dt; var play := Game.state == Game.State.PLAY and not p._dead
	if p._dead: _tot = true
	if p._dead and p.hp <= 0: _aus_k = true
	elif _aus_k:
		_aus_k = false; if st != K.SLEEP: _verloren += 1; _reset()
	if st == K.SLEEP:
		if play and p.global_position.z < home.z + 21.0 and im_saal(p.global_position): _meet()
		return
	_uhr(dt); _ziehen(dt, p)
	match st:
		K.WAKE:
			if _t > 1.0: _los()
		K.KAMPF:
			if _offen() == 0: _luft()
		K.LUFT: _luft_lauf()
		K.HURT: _schmerz()
	if not play or st == K.SLEEP: return
	if im_saal(p.global_position): _weg_t = 0.0; return
	_weg_t += dt
	if _weg_t > 8.0 or p.global_position.distance_to(home) > 60.0: _reset()

# ---------------------------------------------------------------- Takt
## Eigene Uhr, die sich sanft an die Musik anlehnt: gezaehlt wird immer weiter, verschoben nie mehr als ein Hauch pro Bild
func _uhr(dt: float) -> void:
	_b += dt / SPB; var m := Sfx.takt("oktavia", SPB)
	if m >= 0.0: var f := wrapf(m - fposmod(_b, 4.0), -2.0, 2.0); _b += clampf(f, -0.5, 0.5) * minf(1.0, dt * 1.5)
	for q: Array in _spaeter.duplicate():
		if _b >= float(q[0]): _spaeter.erase(q); (q[1] as Callable).call()
	while int(floorf(_b)) > _bi:
		_bi += 1
		if st == K.KAMPF: _schlag(_bi)
		elif st == K.LUFT and hp == 1: _wache(_bi)
func _bald(schlaege: float, was: Callable) -> void: _spaeter.append([_b + schlaege, was])
func _schlag(i: int) -> void:
	var r := i - _start; if r < 0 or Game.state != Game.State.PLAY: return
	var u := runde(); var rr := posmod(r, int(u.lang))
	for e: Array in u.plan:
		if e[0] != rr: continue
		match e[1]:
			"ring": _ring_an()
			"faecher": _faecher(int(e[2]))
			"kranz": _kranz(int(e[2]))
			"arm": _arme_an(int(e[2]))
			"sog": _sog_bis = _b + float(e[2]); Sfx.at("strudel", home + Vector3.UP, 1, 0.03); _einmal("sog", "Der Abfluss zieht! Schwimm von der Mitte weg.", 3.5)
	if hp < HP: _putzen(i)

# ---------------------------------------------------------------- Ringe
func _offen() -> int:
	var n := 0
	for i: int in runde().hoerner: if _h[i].zu < 0.0: n += 1
	return n
func _ring_an() -> void:
	var frei: Array = []
	for i: int in runde().hoerner: if _h[i].zu < 0.0 and not _h[i].dran: frei.append(i)
	if frei.is_empty(): return
	if frei.size() > 1: frei.erase(_letztes)
	var w: int = frei[randi() % frei.size()] if hp < HP else frei[0]; _letztes = w; _h[w].dran = true; Sfx.at("horn_luft", _h[w].ort, -2, 0.04); _bald(1.0, _ring_los.bind(w))
	if _cur in ["spiel", "wild"]: _play("wild" if hp == 1 else "spiel")
func _ring_los(i: int) -> void:
	if st != K.KAMPF: _h[i].dran = false; return
	var r := Tonring.new(); r.horn = i; r.ziel_horn = _h[i].ort - home; r.farbe = FARBEN[i]; var halt := _bi + int(runde().flug); r.rest = (halt - _b) * SPB + TREFF; r.position = (_h[i].ort as Vector3) - home; r.ziel_horn = _h[i].ort; add_child(r); r.zurueck.connect(_rein); _ringe.append(r); r.tree_exited.connect(func() -> void: _ringe.erase(r)); _h[i].gr = 1.22; _h[i].dran = false
	Sfx.at("horn_ton", _h[i].ort, 2, 0.0, pow(2.0, TOENE[i] / 12.0)); Fx.burst("blubber", _h[i].ort, 1.2)
	if not _erklaert.has("ring"): _erklaert["ring"] = true; _sag("Der Ring kommt auf dich zu. Sobald er golden wird: {gadget}!", 5.0)
## Er steckt wieder im Trichter
func _rein(r: Tonring) -> void:
	_ringe.erase(r); var i := r.horn; if st != K.KAMPF: return
	_h[i].zu = _b; _h[i].gr = 1.35; Sfx.at("horn_zu", _h[i].ort, 3, 0.03); Fx.burst("blubber", _h[i].ort, 2.4); Fx.burst("glow", _h[i].ort, 1.2); var noch := _offen(); _fehlt = 0
	if noch > 0: _einmal("zu", "Der Trichter ist verstopft! Mach das mit allen,\ndann geht der Orgel die Luft aus.", 4.5)
	if noch > 0 and randf() < 0.4: _ruf(["Mein schönes Fis!", "Wer hat das reingestopft?", "Das war ein Solo!", "Pfff, ich hab noch andere Trichter!"][randi() % 4], 2.0)
## Ein Arm putzt alte Trichter wieder frei, wenn man ihn laesst
func _putzen(_i: int) -> void:
	if _putzer >= 0: return
	for i: int in runde().hoerner:
		if i == 2 or _h[i].zu < 0.0 or _b - float(_h[i].zu) < (22.0 if hp == 2 else 18.0): continue
		var w: float = HOERNER[i].x; var a := _arme[_loch(w)]; if not a.frei(): continue
		_putzer = i; a.putz((_h[i].ort as Vector3), i); _einmal("putz", "Ein Arm putzt den Trichter wieder frei!\nVerscheuch ihn mit {pound} oder hup ihn an.", 5.0); return
func _loch(w: float) -> int:
	var b := 0; var d := 999.0
	for j in 8:
		var f := absf(wrapf(22.5 + 45.0 * j - w, -180.0, 180.0)); if f < d: d = f; b = j
	return b
func _geputzt(a: Fangarm) -> void:
	var i := a.horn_nr; if i < 0: return
	_h[i].zu = -1.0; _h[i].gr = 1.3; Sfx.at("horn_frei", _h[i].ort, 2, 0.04); Fx.burst("blubber", _h[i].ort, 2.0)

# ---------------------------------------------------------------- Noten, Arme, Strudel
func _note(von: Vector3, v: Vector3) -> void:
	if _noten.size() > (34 if Look.plus() else 26): return
	var n := Tonnote.new(); n.v = v; n.position = von - home; add_child(n); _noten.append(n); n.tree_exited.connect(func() -> void: _noten.erase(n))
func _faecher(n: int) -> void:
	var von := home + Vector3(0, 13.0, -16.5); var d := (Game.player.schwimm.mitte() - von).normalized(); Sfx.at("pfeifen", von, -1, 0.04); _einmal("noten", "Noten! Weich ihnen aus oder drück {throw},\ndann drehst du dich durch sie durch.", 4.0)
	for i in n: _note(von + d * 1.5, d.rotated(Vector3.UP, (i - (n - 1) * 0.5) * 0.26) * (7.4 if hp > 2 else 8.2))
## Ein Kranz rundherum auf Nilos Hoehe, mit einer Luecke
func _kranz(n: int) -> void:
	var h := clampf(Game.player.schwimm.mitte().y, 1.5, 20.0); var von := home + Vector3(0, h, 0.0); var w := randf() * TAU; Sfx.at("pfeifen", von, 0, 0.04, 1.2)
	for i in n: var a := w + TAU * i / (n + 2.0); _note(home + Vector3(cos(a) * 17.0, h, sin(a) * 17.0), Vector3(-cos(a), 0, -sin(a)) * 5.6 + Vector3(sin(a), 0, -cos(a)) * 2.2)
func _arme_an(n: int) -> void:
	var m := Game.player.schwimm.mitte(); var l := _arme.filter(func(a: Fangarm) -> bool: return a.frei()); l.sort_custom(func(a: Fangarm, b: Fangarm) -> bool: return a.global_position.distance_to(m) < b.global_position.distance_to(m))
	if _putzer >= 0: var x := _arme[_loch(HOERNER[_putzer].x)]; l.erase(x)
	for i in mini(n, l.size()): var a: Fangarm = l[i * 2 if l.size() > 2 * i else i]; a.fest_ziel = Vector3.INF; a.komm(2.0 + i, 1 if hp == 2 else 2)
	_einmal("arm", "Wo es aus dem Boden blubbert, kommt gleich ein Arm.\nEr holt aus und haut auf die Stelle, an der du bist.", 5.0)
func _ziehen(dt: float, p: Nilo) -> void:
	var an := st == K.KAMPF and _b < _sog_bis; _sog = move_toward(_sog, 1.0 if an else 0.0, dt * (0.9 if an else 1.6)); _vk = move_toward(_vk, 1.0 if st in [K.KAMPF, K.WAKE] else 0.0, dt * 2.5)
	if p.st != Nilo.S.SWIM and p.st != Nilo.S.HURT or Game.state != Game.State.PLAY: return
	var m := p.schwimm.mitte()
	if _sog > 0.02:
		var d := m - home; var r := Vector2(d.x, d.z).length(); var inn := Vector3(-d.x, 0, -d.z).normalized(); var k := _sog * smoothstep(25.0, 9.0, r); p.sog += (inn * 5.2 + Vector3.UP.cross(inn) * 3.4 + Vector3.DOWN * 3.2 * smoothstep(1.0, 4.0, d.y)) * k
		if r < 3.0 and d.y < 3.2 and p.inv <= 0.0: p.hurt(home + Vector3(0, -1, 0), 4.0); p.velocity = (Vector3(d.x, 0, d.z).normalized() * 7.0 if r > 0.1 else Vector3.BACK * 7.0) + Vector3.UP * 12.0; Sfx.at("blubb", home, 2); Fx.burst("blubber", m, 2.0)
	if _vk > 0.3:                                        # Der Blasenvorhang drueckt jeden weg, auch im Schwimmstoss
		var q := m - (home + Vector3(BIRNE.x, 0, BIRNE.z)); var r := Vector2(q.x, q.z).length()
		if r < 5.9 and q.y < 12.0: p.sog += Vector3(q.x, 0, absf(q.z) + 0.4).normalized() * 19.0 * smoothstep(6.0, 4.4, r) * _vk; _einmal("vorhang", "Der Blasenvorhang lässt dich nicht durch.\nErst muss der Orgel die Luft ausgehen.", 4.0)

# ---------------------------------------------------------------- Der Orgel geht die Luft aus
func _luft() -> void:
	st = K.LUFT; _t = 0.0; _n = 0; _sog_bis = -1.0; _spaeter.clear(); _ringe_weg(); for h in _h: h.dran = false
	for a in _arme: a.geh_weg()
	_putzer = -1; _neu("luft", 1.0, "luft-loop" if _a.has_animation("luft-loop") else "luft"); Sfx.at("orgel_aus", mund(), 4); Sfx.dumpf(true); Game.cam.shake(0.3); _luft_bis = ceilf(_b) + float(runde().luft)
	if not _erklaert.has("luft") or _fehlt >= 1: _erklaert["luft"] = true; _sag("Der Orgel geht die Luft aus! Jetzt schnell zum Notenständer\nund mit {pound} gegen die Glühbirne.", 5.0)
	else: _ruf(["Hust! Wo ... ist ... mein Wind?", "Moment! Kurze ... Pause ...", "Pffff ... das ist ... nur das Ritardando ..."][randi() % 3])
	if hp == 1: for i in 2: var a := _arme[[7, 0][i]]; a.fest_ziel = home + BIRNE + Vector3([-1.2, 1.2][i], 0.2, 2.2)
var _luft_bis := 0.0
func _luft_lauf() -> void:
	if _b < _luft_bis: return
	_fehlt += 1; _wieder(); st = K.KAMPF; _neu("wach", 1.0, "spiel"); _start = int(ceilf(_b / 4.0)) * 4 + 4; _ruf("So! Und weiter im Takt!")
## In der letzten Runde bewachen zwei Arme die Birne. Sie hauen abwechselnd
func _wache(i: int) -> void:
	var r := i - int(_luft_bis) + int(runde().luft)
	if r == 1: _arme[7].komm(0.0, 3); _arme[7].fest_ziel = home + BIRNE + Vector3(-1.0, 0.3, 2.4)
	if r == 4: _arme[0].komm(0.0, 3); _arme[0].fest_ziel = home + BIRNE + Vector3(1.0, 0.3, 2.4)
func _wieder() -> void:
	Sfx.dumpf(false); _noten_weg(); for h in _h: if h.zu >= 0.0: h.zu = -1.0; h.gr = 1.25; Fx.burst("blubber", h.ort, 1.8)
	for a in _arme: a.fest_ziel = Vector3.INF; a.geh_weg()
	Sfx.at("horn_frei", mund(), 3)
func treffer() -> void:
	if st != K.LUFT: return
	hp -= 1; st = K.HURT; _t = 0.0; _n = 0; _fehlt = 0; _verloren = 0; _wieder(); _neu("treffer", 1.0, "spiel"); Fx.hitstop(0.13); Game.cam.shake(0.7); Game.buzz(120, 1.0); Sfx.play("stomp"); Sfx.at("oktavia_autsch", mund(), 4); Game.hud.boss(true, hp, NAME_, HP); Game.hint.emit(""); Fx.burst("glow", home + BIRNE, 1.8); var p := Game.player; p.schwimm._stoss = 0.0; p.velocity = Vector3(signf(p.global_position.x - home.x) * 2.0, 3.0, 14.0); p.inv = maxf(p.inv, 1.6)
func _schmerz() -> void:
	if _n == 0 and _t > 1.0:
		_n = 1
		if hp <= 0: _aus(); return
		Game.player.heal(1); Fx.burst("glow", Game.player.schwimm.mitte(), 1.2); Sfx.play("light_on", -6); _neu("wut", 1.0, "spiel" if hp == 2 else "wild"); Sfx.at("oktavia_wut", mund(), 4); Game.cam.shake(0.3); _ruf({2: "Das war nur das Vorspiel! Jetzt kommt der Hauptsatz!", 1: "Genug! Das Finale! Mit allen acht Armen!"}[hp], 2.6)
	if _n == 1 and _t > 2.8: _los()
func _los() -> void: st = K.KAMPF; _t = 0.0; _start = int(ceilf(_b / 4.0)) * 4; _spaeter.clear(); _play("wild" if hp == 1 else "spiel")

# ---------------------------------------------------------------- Ablauf
func _meet() -> void:
	Game.cam.boss_focus = self; Game.hud.boss(true, hp, NAME_, HP)
	if _seen or Game.level.fast or Game.entry == "test": Sfx.music("oktavia", 0.3); wake()
	else: _seen = true; Game.level.story.boss_intro(self)
func wake() -> void:
	st = K.WAKE; _t = 0.0; _b = 0.0; _bi = 0; _neu("wach", 1.0, "wild" if hp == 1 else "spiel"); Sfx.at("oktavia_wut", mund(), 2)
	if Game.player.hupe == null or Game.aufsatz != "hupe": _sag("Gegen Oktavia brauchst du die Blubberhupe: {wechsel}", 5.0)
func _ringe_weg() -> void:
	for r in _ringe.duplicate(): r.weg()
	_ringe.clear()
func _noten_weg() -> void:
	for n in _noten.duplicate(): if is_instance_valid(n): n._platz(false)
## Fuer Szenen: Blasenvorhang und Trichter sofort weg, sonst liegen sie ueber jedem Gesicht
func ruhig() -> void:
	_vk = 0.0; _sog = 0.0; _vorhang.visible = false; _trichter.visible = false; _vbl.emitting = false; _vbl.visible = false
func _raeum() -> void:
	_ringe_weg(); _noten_weg(); _spaeter.clear(); _putzer = -1; _sog_bis = -1.0; Sfx.dumpf(false)
	for a in _arme: a.fest_ziel = Vector3.INF; a.sofort_weg()
	for h in _h: h.zu = -1.0; h.dran = false
func _aus() -> void:
	Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music("", 0.6); _raeum(); st = K.DEAD; _play("sorge"); await get_tree().create_timer(0.9, false).timeout; Coin.spill(get_parent(), home + Vector3(0, 5.0, -4.0), 16, home.y); beaten.emit()
func _reset() -> void:
	_raeum(); st = K.SLEEP; _tot = false; _weg_t = 0.0; _neu("spiel"); Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music(Game.level.lied)

# ---------------------------------------------------------------- Bild
func _bild(dt: float, p: Nilo) -> void:
	var s := fposmod(_b, 1.0); var puls := exp(-s * 5.0) if st in [K.KAMPF, K.WAKE] else 0.0
	for i in _h.size():
		var h := _h[i]; var n: Node3D = h.n; var zu: bool = h.zu >= 0.0; h.gr = lerpf(h.gr, 1.0, 1.0 - exp(-dt * 6.0)); h.k = move_toward(h.k, 1.0 if h.dran else 0.0, dt * 2.4); var g: float = h.gr * (1.07 + 0.03 * sin(_b * 9.0 + i) if zu else 1.0 + 0.03 * puls + 0.06 * float(h.k)); n.scale = Vector3.ONE * g; (h.mt as ShaderMaterial).set_shader_parameter("k", maxf(float(h.k) * 1.6, 0.9 if zu else 0.0)); (h.mt as ShaderMaterial).set_shader_parameter("farbe", Color(1.0, 0.72, 0.2) if zu else FARBEN[i])
		if zu and h.ring == null: var r := MeshInstance3D.new(); r.mesh = Tonring.netz(); var mt := Tonring.stoff(FARBEN[i]); mt.set_shader_parameter("reif", 1.0); r.material_override = mt; r.rotation.x = PI * 0.5; r.position.z = 3.5; r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(r); h.ring = r
		elif not zu and h.ring != null: (h.ring as Node).queue_free(); h.ring = null
		if h.ring != null: (h.ring as MeshInstance3D).rotation.z = sin(_b * 5.0 + i) * 0.05; ((h.ring as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("weg", _b * 0.5)
	if _putzer >= 0 and _arme[_loch(HOERNER[_putzer].x)].z in [Fangarm.Z.WEG, Fangarm.Z.RUNTER]: if _h[_putzer].zu >= 0.0: _h[_putzer].zu = _b
	if _putzer >= 0 and _arme[_loch(HOERNER[_putzer].x)].z in [Fangarm.Z.WEG, Fangarm.Z.RUNTER]: _putzer = -1
	_vorhang.visible = _vk > 0.02; _vmt.set_shader_parameter("k", _vk * 0.95); _vbl.emitting = _vk > 0.4; _vbl.visible = true; _trichter.visible = _sog > 0.02; _tmt.set_shader_parameter("k", _sog * 1.9); _trichter.rotation.y -= dt * 2.4
	if not freund: _licht.light_energy = lerpf(_licht.light_energy, (4.2 + 1.2 * sin(_b * PI)) if st == K.LUFT else 1.8, 1.0 - exp(-dt * 5.0)); _birne.hell = st == K.LUFT
	if p == null or st in [K.SLEEP, K.DEAD]: return
	# Die Kamera schaut dorthin, wo gerade etwas herkommt
	var z := home + SITZ + Vector3(0, 7.0, 3.0); var b := 99.0
	for r in _ringe: if is_instance_valid(r) and r.z in [Tonring.Z.FLUG, Tonring.Z.GERADE] and r.rest < b: b = r.rest; z = (_h[r.horn].ort as Vector3).lerp(r.global_position, 0.25)
	if b > 50.0 and st == K.KAMPF: for h in _h: if h.dran: z = h.ort
	if st == K.LUFT: z = home + BIRNE
	_mitte = _mitte.lerp(z, 1.0 - exp(-dt * 5.0)); set_meta("mitte", _mitte)


## Miras Birne als Leselampe am Notenstaender
class OktBirne extends Node3D:
	var chef: Oktavia
	var hell := false
	var _m: Node3D
	var _t := 0.0
	func _ready() -> void: add_to_group("hittable"); set_meta("kein_ziel", true); set_meta("dash_r", 1.75); _m = Ent.glb("birnchen"); _m.scale = Vector3.ONE * 2.1; add_child(_m)
	func mitte() -> Vector3: return global_position + Vector3.UP * 0.6
	func _process(dt: float) -> void: _t += dt; var g := 2.1 * (1.0 + (0.07 * sin(_t * 9.0) if hell else 0.0)); _m.scale = _m.scale.lerp(Vector3.ONE * g, 1.0 - exp(-dt * 10.0))
	func hit(kind: String, _by: Node3D) -> void:
		if chef.st != Oktavia.K.LUFT: return
		if kind == "dash": chef.treffer(); _m.scale = Vector3.ONE * 2.9
	func weg() -> void: visible = false; remove_from_group("hittable")
