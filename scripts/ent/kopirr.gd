class_name Kopirr
extends AnimatableBody3D
## Der Virus auf dem Serverturm. Alles, was er kann, hat er irgendwo abgeschaut.
## Jede Runde braucht zwei Treffer, vor dem zweiten wird er gemeiner. Wer verliert, faengt die Runde neu an, nicht den ganzen Kampf.
## Runde 1: Er schwebt und laesst ganze Spielsteine regnen. Einen Klotz anhalten, hinaufspringen, auf die Krone stampfen. Danach schiesst er dabei auch noch.
## Runde 2: Er ist eine Schlange aus Wuerfeln und macht das Dach kaputt. Den Kopf anhalten und ueber den Ruecken hinauflaufen. Danach laeuft einem dabei Strom vom Schwanz her nach.
## Runde 3: Vier Kopirrs. Haelt man eine Kopie an, zerfaellt sie. Nur der echte bleibt stehen. Danach sind es sechs, sie laufen im Kreis, und es regnet wieder.
signal beaten
enum K { SLEEP, WAKE, REGEN, SCHLANGE, VIER, HURT, WUT, DEAD }
const HP := 6
const JE := 2                          ## Treffer je Runde
const NAME_ := "KOPIRR"
const FELD := 3.92
const SCHWEB := 1.45
const GR := 1.25
const KLEIN := 0.62
const GLIEDER := 10
var st := K.SLEEP
var hp := HP
var home := Vector3.ZERO
var freund := false
var _t := 0.0
var _n := 0
var _yaw := 0.0
var _m: Node3D
var _a: AnimationPlayer
var _cur := ""
var _seen := false
var _tot := false
var _aus_k := false
var _form: CollisionShape3D
var _zyl: CylinderShape3D
var _erklaert := {}
var _kl: Array[Dictionary] = []        ## fallende Kloetze
var _takt := 0.0
var _schl: Array[Dictionary] = []      ## Schlange: Glieder von vorn nach hinten
var _pfad: Array[Vector3] = []
var _dir := Vector2i(0, 1)
var _kopf_sb: Standbild
var _u := 0.0
var _fertig_n := 0
var _felder := {}                      ## kaputte Dachplatten: Feld -> [Netz, Rest]
var _kop: Array = []
var _sb: Standbild
var _oben := 0.0
var _blase := 0.0
var _daneben := 0
var _schutz := 0.0

func _ready() -> void:
	collision_layer = 1 | 4; sync_to_physics = false; add_to_group("glatt"); add_to_group("fluechtig"); home = global_position; _m = Ent.glb("kopirr"); _m.scale = Vector3.ONE * GR; add_child(_m); _a = _m.find_child("AnimationPlayer", true, false); _zyl = CylinderShape3D.new(); _form = CollisionShape3D.new(); _form.shape = _zyl; add_child(_form); _groesse(GR)
	set_meta("pound_r", 9.0); set_meta("dash_r", 0.0); set_meta("kein_ziel", true); set_meta("kopf", 3.2); _sb = Standbild.an(self, Vector3.UP * 1.4, 2.0, func() -> bool: return st != K.VIER or _n < 1); _sb.weit = 30.0; _sb.los.connect(_echt_steht); _play("idle")
	if Game.erledigt(Game.world, "turm1"): zahm()
	else: add_to_group("hittable")
func zahm() -> void: _raeum(); freund = true; st = K.DEAD; remove_from_group("hittable"); visible = false; _form.disabled = true; global_position = home + Vector3.DOWN * 300.0
func _groesse(k: float) -> void: _m.scale = Vector3.ONE * k; _zyl.radius = 1.15 * k; _zyl.height = 3.4 * k; _form.position.y = 1.7 * k; _oben = 3.4 * k
func _play(n: String, sp := 1.0) -> void: if _cur != n: _cur = n; _a.play(n, 0.12, sp)
func _neu(n: String, sp := 1.0, dann := "") -> void: _cur = n; _a.stop(true); _a.play(n, 0.08, sp); if dann != "": _a.queue(dann); _cur = dann
func stufe() -> int: return clampi(1 + (HP - hp) / JE, 1, 3)
func hart() -> bool: return (HP - hp) % JE == 1
func _zu(b: K) -> void: st = b; _t = 0.0; _n = 0
func _face(d: Vector3, dt: float) -> void: _yaw = lerp_angle(_yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 6.0)); _m.rotation.y = _yaw
func rand(q: Vector3, r := 11.8) -> Vector3: return Vector3(clampf(q.x, home.x - r, home.x + r), home.y, clampf(q.z, home.z - r, home.z + r))
func _sag(t: String, sek := 5.0) -> void: Game.hint.emit(t); var kopf := t.left(14); await get_tree().create_timer(sek, false).timeout; if Game.hud._note_raw.begins_with(kopf): Game.hint.emit("")
func _einmal(k: String, t: String, sek := 6.0) -> void: if not _erklaert.has(k): _erklaert[k] = true; _sag(t, sek)
func _ruf(t: String, sek := 3.0) -> void: if Game.hud._note_raw == "" and not Game.level.fast: Sfx.at("kopirr_ruf", global_position, -3, 0.1); _sag("@Kopirr@" + t, sek)
func _eile() -> float: return 1.25 if hart() else 1.0

func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or st == K.DEAD: return
	_t += dt; var to := p.global_position - global_position; var play := Game.state == Game.State.PLAY and not p._dead
	if Game.state == Game.State.CUTSCENE: _t = 0.0; return
	if p._dead: _tot = true
	if p._dead and p.hp <= 0: _aus_k = true
	elif _aus_k: _aus_k = false; if st != K.SLEEP: _reset()      # verloren: sofort Ruhe, sonst gilt unten an der Laterne noch die Tiefe vom Turm und Nilo stirbt immer weiter
	_felder_zeit(dt, p); var h0 := p.global_position - home; if absf(h0.x) < 13.2 and absf(h0.z) < 13.2 and h0.y < -0.5 and h0.y > -5.0: p.global_position.y = home.y + 0.05; p.velocity.y = 0.0      # nie ins Dach gedrueckt werden
	if not _wellen.is_empty(): _druck(dt, p)
	match st:
		K.SLEEP:
			_face(to, dt); var h := p.global_position - home; if play and absf(h.x) < 12.6 and absf(h.z) < 12.6 and absf(h.y) < 2.0 and p.is_on_floor(): _meet()
		K.WAKE: _face(to, dt); if _t > 1.1: _weiter()
		K.REGEN: _regen(dt, to, p)
		K.SCHLANGE: _schlange(dt, p)
		K.VIER: _vier(dt, to, p)
		K.HURT: _platt(dt)
		K.WUT:
			_face(to, dt); if _t > 1.3: _weiter()
	if play and st != K.SLEEP and (p.global_position.distance_to(home) > 40.0): _reset()

# ---------------------------------------------------------------- Ablauf
func wake() -> void: _zu(K.WAKE); _neu("lach", 1.0, "idle"); Sfx.at("kopirr_lach", global_position, 2)
func _meet() -> void:
	Game.cam.boss_focus = self; Game.hud.boss(true, hp, NAME_, HP)
	if _seen or Game.level.fast: Sfx.music("kopirr", 0.4); wake()
	else: _seen = true; Game.level.story.boss_intro(self)
func _weiter() -> void:
	match stufe():
		1: _zu(K.REGEN); _groesse(GR); _takt = 1.2; _einmal("regen", "Halt einen Klotz mit {gadget} in der Luft an.\nDann kannst du draufklettern und Kopirr auf die Krone stampfen.", 7.0)
		2: _schlange_an()
		3: _vier_an()
func _weg_von(p: Nilo, stark := 8.0) -> void: var d := p.global_position - global_position; d.y = 0; d = d.normalized() if d.length() > 0.2 else Vector3.BACK; p.velocity += d * stark; p._lock_air = 0.25

# ---------------------------------------------------------------- Runde 1: Kloetze regnen
func _regen(dt: float, to: Vector3, p: Nilo) -> void:
	_face(to, dt); var halt: Dictionary = {}; for k in _kl: if (k.sb as Standbild).steht: halt = k
	# Steht ein Klotz still, kommt er neugierig naeher, sonst schwebt er in Achten herum
	var ziel := home + Vector3(sin(_t * 0.55) * 6.5, 0, sin(_t * 1.1) * 4.0 - 2.0)
	if not halt.is_empty(): var o: Vector3 = halt.o; var d := Vector3(global_position.x - o.x, 0, global_position.z - o.z); d = d.normalized() if d.length() > 0.3 else Vector3.FORWARD; ziel = rand(Vector3(o.x, 0, o.z) + d * 3.5); _play("idle"); if not _erklaert.has("ruf1"): _erklaert["ruf1"] = true; _ruf("Hä? Wieso bleibt der denn oben?")
	ziel.y = home.y + (SCHWEB if halt.is_empty() else 0.55) + sin(_t * 2.0) * 0.12; global_position = global_position.move_toward(ziel, dt * (7.0 if not halt.is_empty() else 5.0))
	if p.is_on_floor() and _drauf(p): _n += 1; if _n > 50: _n = 0; p.bounce(2.4); _weg_von(p, 9.0); Sfx.at("kopirr_lach", global_position, 0)
	_takt -= dt; if _takt <= 0.0 and Game.state == Game.State.PLAY:
		_takt = (1.45 if hart() else 1.85) * (1.0 if halt.is_empty() else 1.5); _n2 += 1; _stein(p, halt); if halt.is_empty(): _neu("wurf", 1.2, "idle")
	_schuss -= dt; if hart() and _schuss <= 0.0 and Game.state == Game.State.PLAY and p.global_position.y < home.y + 1.0: _schuss = 2.6; schiess(global_position + Vector3.UP * 0.8, p)
	for k in _kl.duplicate(): _klotz_faellt(k, dt, p)
## Ein ganzer Spielstein aus vier Kloetzen, einer davon genau dort, wo Nilo gleich sein wird. Was sich nicht bewegt, wird immer getroffen
const STEINE := [[[0, 0], [1, 0], [2, 0], [-1, 0]], [[0, 0], [1, 0], [0, 1], [1, 1]], [[0, 0], [1, 0], [-1, 0], [0, 1]], [[0, 0], [1, 0], [0, 1], [-1, 1]], [[0, 0], [1, 0], [2, 0], [0, 1]]]
var _n2 := 0
var _schuss := 2.0
func _stein(p: Nilo, halt: Dictionary) -> void:
	var z := p.global_position + Vector3(p.velocity.x, 0, p.velocity.z) * (0.55 if _n2 % 2 == 0 else 0.0); z = rand(z, 9.6); var art := randi() % STEINE.size(); var dreh := randi() % 4
	for q: Array in STEINE[art]:
		var v := Vector2(q[0], q[1]).rotated(dreh * PI * 0.5) * 2.02; var o := z + Vector3(v.x, 0, v.y); if absf(o.x - home.x) > 12.6 or absf(o.z - home.z) > 12.6: continue
		if not halt.is_empty() and Vector2(o.x - (halt.o as Vector3).x, o.z - (halt.o as Vector3).z).length() < 2.6: continue      # nicht auf den, der gerade stillsteht
		_klotz(o, [3, 1, 5, 4, 6][art], q[0] == 0 and q[1] == 0)
func _klotz(o: Vector3, art: int, mitte: bool) -> void:
	var b := AnimatableBody3D.new(); b.sync_to_physics = false; b.collision_layer = 1; b.add_to_group("glatt"); b.add_to_group("duenn"); b.add_to_group("fluechtig"); var m := Ent.glb("klotz%d" % art); b.add_child(m); Ent.box(b, Vector3.ONE * 1.98); get_parent().add_child(b); b.global_position = o + Vector3.UP * 13.0; b.reset_physics_interpolation()
	var s := MeshInstance3D.new(); var q := BoxMesh.new(); q.size = Vector3(2.0, 0.05, 2.0); s.mesh = q; var sm := StandardMaterial3D.new(); sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; sm.albedo_color = Color(1.6, 0.25, 0.3, 0.5); s.material_override = sm; s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; get_parent().add_child(s); s.global_position = o + Vector3.UP * 0.04
	var sb := Standbild.an(b, Vector3.ZERO, 2.2); sb.weit = 26.0; var k := {"n": b, "s": s, "sm": sm, "sb": sb, "o": o, "y": 13.0, "v": 0.0, "l": -1.0, "mitte": mitte, "w": -1.0}; _kl.append(k); sb.los.connect(func() -> void: sb.rest = 5.5)
	if mitte: Sfx.at("spiel_schuss", b.global_position, -2, 0.05, 0.6)
func _klotz_faellt(k: Dictionary, dt: float, p: Nilo) -> void:
	var b: AnimatableBody3D = k.n; var sb: Standbild = k.sb; var sm: StandardMaterial3D = k.sm; sm.albedo_color.a = 0.34 + 0.2 * sin(_t * 9.0)
	if sb.steht:
		if not _drunter(k, p): k.y = move_toward(k.y, 1.18, dt * 9.0)
		b.collision_layer = 1; k.v = 0.0; b.global_position = k.o + Vector3.UP * k.y; return          # gleitet auf eine Hoehe, auf die man hinaufkommt
	if k.l >= 0.0:
		k.l += dt; if k.l > 0.45: Fx.burst("pixel", b.global_position, 1.8); Sfx.at("pixel", b.global_position, -7); _klotz_weg(k)
		return
	k.v = minf(k.v + (8.5 if hart() else 6.8) * dt, 10.5 if hart() else 8.8); k.y -= k.v * dt; var u: float = k.y - 1.0; b.collision_layer = 0 if _drunter(k, p) else 1; var d := p.global_position - b.global_position
	if absf(d.x) < 1.2 and absf(d.z) < 1.2 and p.global_position.y < home.y + u and p.global_position.y + 1.2 > home.y + u and Game.state == Game.State.PLAY: p.hurt(b.global_position, 9.0)
	if u <= 0.0:
		k.y = 1.0; k.l = 0.0; Fx.burst("land", k.o, 1.6)
		if k.mitte: Sfx.at("slam", b.global_position, -3, 0.06, 1.1); Game.cam.shake(0.22); Fx.ring(k.o + Vector3.UP * 0.12, WELLE * 1.05, 0.42, Color(1.0, 0.35, 0.5)); _wellen.append([k.o, 0.0])
	b.global_position = k.o + Vector3.UP * k.y
## Vom Aufschlag laeuft eine kurze Druckwelle ueber den Boden: wer springt, dem passiert nichts
const WELLE := 4.2
var _wellen: Array = []
func _druck(dt: float, p: Nilo) -> void:
	for w: Array in _wellen.duplicate():
		w[1] += dt; var r: float = WELLE * float(w[1]) / 0.42; if r > WELLE: _wellen.erase(w); continue
		var d := p.global_position - (w[0] as Vector3); if p.is_on_floor() and absf(d.y) < 0.4 and absf(Vector2(d.x, d.z).length() - r) < 0.45 and Vector2(d.x, d.z).length() > 1.3 and Game.state == Game.State.PLAY: p.hurt(w[0], 6.0)
func _drunter(k: Dictionary, p: Nilo) -> bool: var d := p.global_position - (k.n as Node3D).global_position; return absf(d.x) < 1.3 and absf(d.z) < 1.3 and d.y < -0.6 and k.y < 2.4
func _klotz_weg(k: Dictionary) -> void: _kl.erase(k); (k.n as Node).queue_free(); (k.s as Node).queue_free()
func _drauf(p: Nilo) -> bool: var d := p.global_position - global_position; return absf(d.y - _oben) < 0.4 and Vector2(d.x, d.z).length() < _zyl.radius + 0.35

# ---------------------------------------------------------------- Runde 2: Schlange
func _ort(f: Vector2i) -> Vector3: return home + Vector3(f.x * FELD, 0, f.y * FELD)
func _hoehe(i: int) -> float: return lerpf(3.8, 0.7, i / float(GLIEDER - 1))
func _schlange_an() -> void:
	_zu(K.SCHLANGE); _form.disabled = true; _m.visible = false; Fx.burst("pixel", global_position + Vector3.UP * 2.0, 3.0); Sfx.play("pixel"); global_position = _ort(Vector2i(0, -3)); _pfad = []; for i in GLIEDER + 6: _pfad.append(_ort(Vector2i(0, -3)) + Vector3(0, 0, -FELD * 0.52 * i))
	_dir = Vector2i(0, 1); _u = 0.0; _fertig_n = 0; _schutz = 1.0
	for i in GLIEDER:
		var b := AnimatableBody3D.new(); b.sync_to_physics = false; b.collision_layer = 1; b.add_to_group("glatt"); b.add_to_group("duenn"); b.add_to_group("fluechtig"); var h := _hoehe(i); get_parent().add_child(b); Ent.box(b, Vector3(2.2, h, 2.2), Vector3(0, h * 0.5, 0))
		var w := Ent.glb("klotz%d" % (3 if i % 2 == 0 else 2)); w.scale = Vector3(1.1, h * 0.5, 1.1); w.position.y = h * 0.5; b.add_child(w); b.global_position = _pfad[0]; b.visible = false; _schl.append({"n": b, "h": h})
		if i == 0: var ko := Ent.glb("kopirr"); ko.scale = Vector3.ONE * 0.62; ko.position = Vector3(0, h - 0.25, 0); b.add_child(ko); (ko.find_child("AnimationPlayer", true, false) as AnimationPlayer).play("lach"); _kopf_sb = Standbild.an(b, Vector3.UP * 1.8, 2.4, func() -> bool: return _schutz > 0.0); _kopf_sb.weit = 32.0; _kopf_sb.los.connect(_kopf_steht)
	if hart(): _einmal("strom", "Diesmal jagt er Strom durch die Schlange!\nHalt den Kopf an und sei schnell oben.", 6.0)
	_einmal("schlange", "Kopirr ist jetzt eine Schlange. Halt den Kopf mit {gadget} an\nund lauf vom Schwanz aus über den Rücken nach oben.", 7.0)
func _kopf_steht() -> void: _kopf_sb.rest = 6.6; _strom_t = 0.0; if not _erklaert.has("ruf2"): _erklaert["ruf2"] = true; _ruf("Menno! Wieso geht das nicht weiter?")
func _schlange(dt: float, p: Nilo) -> void:
	_schutz -= dt; var war := _kopf_sb.steht; var d := _kopf_sb.dt(dt); var v := (8.4 if hart() else 7.3) + minf(_fertig_n, 30) * 0.05; _strom(dt, p); if war and _kopf_sb.rest < dt * 1.5: _schutz = 2.0
	_u += d * v / FELD
	if _u >= 1.0 and d > 0.0:                                          # neues Feld: Richtung waehlen, nie umkehren
		_u -= 1.0; _fertig_n += 1; var f := _feld(global_position) + _dir; global_position = _ort(f); _kaputt(f); var pf := _feld(p.global_position); var best := 1e9; var wahl := _dir
		for r: Vector2i in [_dir, Vector2i(_dir.y, -_dir.x), Vector2i(-_dir.y, _dir.x)]:
			var z := f + r; if absi(z.x) > 3 or absi(z.y) > 3: continue
			var w := Vector2(z - pf).length() + randf() * 1.4 + (2.5 if _felder.has(z) else 0.0); if w < best: best = w; wahl = r
		_dir = wahl
	var kopf := global_position + Vector3(_dir.x, 0, _dir.y) * FELD * _u; if d > 0.0 and (_pfad.is_empty() or _pfad[0].distance_to(kopf) > 0.2): _pfad.push_front(kopf); if _pfad.size() > 400: _pfad.resize(400)
	var rest := 0.0; var j := 0
	for i in _schl.size():
		var b: AnimatableBody3D = _schl[i].n; var soll := i * 2.05
		while j < _pfad.size() - 2 and rest + _pfad[j].distance_to(_pfad[j + 1]) < soll: rest += _pfad[j].distance_to(_pfad[j + 1]); j += 1
		var l := _pfad[j].distance_to(_pfad[j + 1]); var o := _pfad[j].lerp(_pfad[j + 1], clampf((soll - rest) / maxf(l, 0.001), 0.0, 1.0)); b.global_position = o; b.visible = absf(o.x - home.x) < 13.4 and absf(o.z - home.z) < 13.4; for c: CollisionShape3D in b.find_children("*", "CollisionShape3D", false, false): c.disabled = not b.visible
		if i == 0 and d > 0.0: b.rotation.y = lerp_angle(b.rotation.y, atan2(float(_dir.x), float(_dir.y)), 1.0 - exp(-dt * 12.0))
		if d <= 0.0 or not b.visible or Game.state != Game.State.PLAY: continue
		var q := p.global_position - o; var h: float = _schl[i].h; if absf(q.x) < 1.45 and absf(q.z) < 1.45 and q.y < h + 0.1:
			if q.y > h - 0.35: p.bounce(2.2); _weg_schieben(p, q)
			else: p.hurt(o, 9.0)
	if Engine.get_physics_frames() % 16 == 0 and d > 0.0: Sfx.at("spiel_punkt", kopf, 0, 0.05, 0.5)
func _weg_schieben(p: Nilo, q: Vector3) -> void: p.velocity += Vector3(q.x, 0, q.z).normalized() * 6.0; p._lock_air = 0.2
func _feld(q: Vector3) -> Vector2i: return Vector2i(clampi(roundi((q.x - home.x) / FELD), -3, 3), clampi(roundi((q.z - home.z) / FELD), -3, 3))
## Wo der Kopf war, ist die Dachplatte eine Weile kaputt und gibt Stromschlaege
func _kaputt(f: Vector2i) -> void:
	if _felder.has(f): _felder[f][1] = BRUCH; return
	var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(3.7, 0.08, 3.7); m.mesh = b; m.material_override = load("res://assets/materials/glitch_boese.tres"); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; get_parent().add_child(m); m.global_position = _ort(f) + Vector3.UP * 0.05; _felder[f] = [m, BRUCH]
func _felder_zeit(dt: float, p: Nilo) -> void:
	for f: Vector2i in _felder.keys():
		_felder[f][1] -= dt * (0.25 if _kopf_sb and is_instance_valid(_kopf_sb) and _kopf_sb.steht else 1.0); var m: MeshInstance3D = _felder[f][0]; if _felder[f][1] < 0.6: m.visible = fmod(_t, 0.2) < 0.1
		if _felder[f][1] <= 0.0: m.queue_free(); _felder.erase(f); continue
		var q := p.global_position - _ort(f); if _felder[f][1] < BRUCH - 0.7 and absf(q.x) < 1.75 and absf(q.z) < 1.75 and q.y < 0.15 and p.is_on_floor() and Game.state == Game.State.PLAY and st == K.SCHLANGE and not _kopf_sb.steht: p.hurt(_ort(f) - p.facing(), 6.0); Sfx.at("kurzschluss", p.global_position, -4)
const BRUCH := 7.5
## Beim zweiten Mal wehrt er sich: vom Schwanz her springt der Strom von Wuerfel zu Wuerfel nach vorn. Oben sein, bevor er ankommt!
var _strom_t := -1.0
func _strom(dt: float, p: Nilo) -> void:
	if _strom_t < 0.0: return
	if not _kopf_sb.steht or not hart(): _strom_t = -1.0; return
	var alt := _strom_t; _strom_t += dt; var bis := _schl.size() - int(maxf(0.0, _strom_t - 1.5) / 0.46); if _strom_t > 1.5 and bis != _schl.size() - int(maxf(0.0, alt - 1.5) / 0.46) and bis > 0 and bis < _schl.size(): var n: Node3D = _schl[bis].n; Fx.burst("funken", n.global_position + Vector3.UP * float(_schl[bis].h), 1.8); Sfx.at("kurzschluss", n.global_position, -6, 0.05, 1.3)
	for i in range(maxi(1, bis), _schl.size()):
		var n: Node3D = _schl[i].n; if n.visible and Engine.get_physics_frames() % 11 == i: Fx.burst("funken", n.global_position + Vector3(0, float(_schl[i].h), 0), 0.8)
		var q := p.global_position - n.global_position; if absf(q.x) < 1.3 and absf(q.z) < 1.3 and q.y > float(_schl[i].h) - 0.3 and q.y < float(_schl[i].h) + 0.35 and p.inv <= 0.0: p.hurt(n.global_position - p.facing(), 9.0)
func _schlange_aus() -> void:
	for s in _schl: Fx.burst("pixel", (s.n as Node3D).global_position + Vector3.UP, 1.2); (s.n as Node).queue_free()
	_schl.clear(); _kopf_sb = null; for f: Vector2i in _felder: (_felder[f][0] as Node).queue_free()
	_felder.clear(); _form.disabled = false; _m.visible = true

# ---------------------------------------------------------------- Runde 3: vier Kopirrs
func _vier_an() -> void:
	_zu(K.VIER); _groesse(KLEIN); Fx.burst("pixel", global_position + Vector3.UP * 2.0, 3.0); Sfx.play("pixel"); Sfx.at("kopirr_lach", global_position, 2); _einmal("vier", ("Fünf" if hart() else "Drei") + " davon sind nur Kopien!\nHalt sie mit {gadget} an. Der echte Kopirr bleibt ganz.", 7.0); _teile()
var _platz := 0
var _dreh := PI / 4
## Bei vieren stehen sie in den Ecken, bei sechsen laufen sie im Kreis
func ort_im_kreis(i: int) -> Vector3: var n := 6 if hart() else 4; var w := _dreh + TAU * i / n; return home + Vector3(sin(w), 0, cos(w)) * (8.4 if hart() else 10.8)
func _teile() -> void:
	for k in _kop: if is_instance_valid(k): k.queue_free()
	_kop.clear(); var n := 6 if hart() else 4; var pl: Array = range(n); pl.shuffle(); _platz = pl[0]; global_position.y = home.y; if not hart(): _dreh = PI / 4
	set_meta("nach", ort_im_kreis(_platz)); _n = 0; _t = 0.0; _takt = 1.6
	for i in n - 1: var k := Kopie.new(); k.boss = self; k.platz = pl[i + 1]; k.wartet = 1.5 + (0.32 if hart() else 0.45) * i; get_parent().add_child(k); k.global_position = global_position; k.reset_physics_interpolation(); _kop.append(k)
func _vier(dt: float, to: Vector3, p: Nilo) -> void:
	var d := _sb.dt(dt); for k in _kl.duplicate(): _klotz_faellt(k, dt, p)
	_kop = _kop.filter(func(k: Variant) -> bool: return is_instance_valid(k)); if d <= 0.0:
		if p.is_on_floor() and _drauf(p): _einmal("krone", "Jetzt drück in der Luft {pound} und stampf auf die Krone!", 4.0)
		return
	if hart(): _dreh += dt * 0.42 * (1.0 if fmod(_t, 9.0) < 4.5 else -1.0)
	var nach := ort_im_kreis(_platz); global_position = global_position.move_toward(nach, dt * 11.0); if global_position.distance_to(nach) < 0.05 and _n == 0: _n = 1
	_face(to, dt); if _n < 1: _play("lauf"); return
	_takt -= dt; if _takt < 0.0: _takt = 2.0 / _eile(); _neu("schuss", 1.2, "idle"); schiess(global_position, p)
	if hart(): _schuss -= dt; if hart() and _schuss < 0.0: _schuss = 3.4; _n2 += 1; _stein(p, {})
	if _t > (9.0 if hart() else 7.5): _teile(); Sfx.at("kopirr_lach", home, 1)                                  # alle Plaetze tauschen
	_schieb(p, to)
func _schieb(p: Nilo, to: Vector3) -> void:
	if Vector2(to.x, to.z).length() < _zyl.radius + 0.6 and to.y < _oben - 0.2: p.hurt(global_position, 8.0)
	elif p.is_on_floor() and _drauf(p): p.bounce(2.4); _weg_von(p, 9.0); Sfx.at("kopirr_lach", global_position, 0)
func schiess(von: Vector3, p: Nilo) -> void: var a := von + Vector3.UP * 1.3; var z := p.global_position + Vector3.UP * 0.5 + Vector3(p.velocity.x, 0, p.velocity.z) * 0.25; Pixelbolzen.los(get_parent(), a + (z - a).normalized() * 1.5, (z - a).normalized() * (14.0 if hart() else 12.5)); Sfx.at("spiel_schuss", a, 0, 0.06)
func _echt_steht() -> void:
	_sb.rest = 5.0 if hart() else 5.5; Sfx.at("kopirr_autsch", global_position, -2); _einmal("echt", "Das ist der echte! Spring rauf und stampf ihm auf die Krone.", 5.0); if not _kop.is_empty(): await get_tree().create_timer(4.2, false).timeout
	if st == K.VIER: _ruf("He, das ist geschummelt! Woher weißt du das?", 3.0)
func falsch(k: Kopie) -> void:
	_kop.erase(k); Fx.burst("pixel", k.global_position + Vector3.UP * 1.3, 2.6); Sfx.at("pixel", k.global_position, 2); Sfx.at("kopirr_lach", global_position, 0); Game.cam.shake(0.3); for i in 8: var w := TAU * i / 8.0; Pixelbolzen.los(get_parent(), k.global_position + Vector3(sin(w), 0.55, cos(w)) * Vector3(1.2, 1, 1.2), Vector3(sin(w), 0, cos(w)) * 7.5, Color(0.5, 1.6, 2.0))
	k.queue_free()

# ---------------------------------------------------------------- Treffer
func hit(kind: String, by: Node3D) -> void:
	if st in [K.DEAD, K.SLEEP, K.WAKE, K.HURT, K.WUT]: return
	if kind == "pound" and by is Nilo:
		var p := by as Nilo; match st:
			K.REGEN: if _drauf(p): _treffer()
			K.SCHLANGE:
				var q: Vector3 = p.global_position - (_schl[0].n as Node3D).global_position; if _kopf_sb.steht and absf(q.x) < 1.5 and absf(q.z) < 1.5 and q.y > _hoehe(0) - 0.5: _treffer()
			K.VIER: if _sb.steht and _drauf(p): _treffer()
		return
	if not kind in ["funke", "kugel"]: return
	_daneben += 1; if _daneben == 5: _daneben = 0; _sag("Das macht ihm nichts aus.\nDu musst ihm auf die Krone stampfen.")
func _treffer() -> void:
	hp -= 1; var kopf := st == K.SCHLANGE; if kopf: var o := (_schl[0].n as Node3D).global_position; _schlange_aus(); global_position = Vector3(o.x, home.y, o.z)
	_sb.frei(); for k in _kl.duplicate(): _klotz_weg(k)
	for k in _kop: if is_instance_valid(k): Fx.burst("pixel", k.global_position + Vector3.UP, 1.6); k.queue_free()
	_kop.clear(); _zu(K.HURT); _neu("autsch"); Fx.hitstop(0.13); Game.cam.shake(0.7); Game.buzz(120, 1.0); Sfx.play("stomp"); Sfx.at("kopirr_autsch", global_position, 3); Game.hud.boss(true, hp, NAME_, HP); Game.hint.emit(""); Fx.burst("pixel", global_position + Vector3.UP * _oben, 3.0)
	var p := Game.player; p.bounce(2.8, "bounce", "jump2"); _weg_von(p, 7.0); if hp > 0: Coin.spill(get_parent(), global_position + Vector3.UP * 3.0, 3, home.y)
func _platt(dt: float) -> void:
	global_position.y = move_toward(global_position.y, home.y, dt * 6.0); var k := 1.0 - 0.45 * maxf(0.0, 1.0 - _t * 1.6); _m.scale.y = _m.scale.x * k
	if _n == 0 and _t > 0.8:
		_n = 1; if hp <= 0: _aus(); return
		if not hart(): Game.player.heal(1); Fx.burst("glow", Game.player.global_position + Vector3.UP, 1.2); Sfx.play("light_on", -6)      # erst nach der ganzen Runde
	if _n == 1 and _t > 1.5: _zu(K.WUT); _neu("lach", 1.1); Sfx.at("kopirr_lach", global_position, 3); _ruf(["", "Aua! Jetzt hör ich auf, nett zu sein!", "Noch mal von vorne! Das eben zählt nicht!", "Und jetzt mit Strom! Hihihi!", "Na warte. Mal gucken, ob du mich jetzt findest!", "Dann mach ich eben noch mehr von mir!"][clampi(HP - hp, 0, 5)], 3.2)
func _raeum() -> void:
	for k in _kl.duplicate(): _klotz_weg(k)
	if not _schl.is_empty(): _schlange_aus()
	for k in _kop: if is_instance_valid(k): k.queue_free()
	_kop.clear(); _wellen.clear(); for b in get_tree().get_nodes_in_group("bolzen"): b.queue_free()
	_sb.frei(); _daneben = 0; _groesse(GR)
func _aus() -> void: Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music("", 0.6); _raeum(); st = K.DEAD; remove_from_group("hittable"); _groesse(KLEIN); _neu("autsch", 1.0, "schmoll"); await get_tree().create_timer(0.9, false).timeout; Coin.spill(get_parent(), global_position + Vector3.UP * 3.0, 16, home.y); beaten.emit()
func _reset() -> void: _raeum(); st = K.SLEEP; hp = (stufe() * -JE + HP + JE) if _tot else hp; _tot = false; global_position = home; _neu("idle"); Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music(Game.level.lied)

## Falscher Kopirr: sieht genauso aus, nur die Krone wackelt ab und zu
class Kopie extends AnimatableBody3D:
	var boss: Kopirr
	var platz := 0
	var wartet := 2.0
	var _t := 0.0
	var _yaw := 0.0
	var _m: Node3D
	var _a: AnimationPlayer
	var _sb: Standbild
	func _ready() -> void:
		collision_layer = 1 | 4; sync_to_physics = false; add_to_group("glatt"); add_to_group("fluechtig"); _m = Ent.glb("kopirr"); _m.scale = Vector3.ONE * Kopirr.KLEIN; add_child(_m); _a = _m.find_child("AnimationPlayer", true, false); _a.play("lauf"); Ent.cyl(self, 1.15 * Kopirr.KLEIN, 3.4 * Kopirr.KLEIN, 1.7 * Kopirr.KLEIN); _sb = Standbild.an(self, Vector3.UP * 1.4, 2.0); _sb.weit = 30.0; _sb.los.connect(func() -> void: get_tree().create_timer(0.45, false).timeout.connect(func() -> void: if is_instance_valid(boss) and boss.st == K.VIER: boss.falsch(self)))
	func _physics_process(dt: float) -> void:
		var p := Game.player; if p == null or Game.state == Game.State.CUTSCENE: return
		if _sb.steht: _m.visible = fmod(Time.get_ticks_msec() * 0.001, 0.09) < 0.055; return
		if boss._sb.steht: _a.speed_scale = 0.0; return                      # steht der echte still, stehen auch die Kopien
		_a.speed_scale = 1.0; _t += dt; var nach := boss.ort_im_kreis(platz); var to := p.global_position - global_position; global_position = global_position.move_toward(nach, dt * 11.0); _yaw = lerp_angle(_yaw, atan2(to.x, to.z), 1.0 - exp(-dt * 6.0)); _m.rotation.y = _yaw; if global_position.distance_to(nach) > 0.05: return
		if _a.current_animation == "lauf": _a.play("idle", 0.1)
		var z := fmod(_t + platz * 0.9, 2.6); _m.position.x = 0.10 * sin(_t * 70.0) if z < 0.12 else 0.0                      # daran erkennt man die Kopie
		wartet -= dt; if wartet <= 0.0: wartet = 2.1 if not boss.hart() else 2.5; _a.play("schuss", 0.05, 1.2); _a.queue("idle"); boss.schiess(global_position, p)
		if Vector2(to.x, to.z).length() < 1.15 * Kopirr.KLEIN + 0.6 and to.y < 2.5: p.hurt(global_position, 8.0)
