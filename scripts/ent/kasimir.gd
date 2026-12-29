class_name Kasimir
extends CharacterBody3D
## Springteufel in der Manege. Ohne Klatschhand ist ihm nicht beizukommen.
## Runde 1: Er jongliert und schlaegt zu, dann stecken seine Haende im Saegemehl fest. An der Nase ziehen, loslassen, draufspringen.
## Runde 2: Er huepft in der Kiste herum. Wird ihm schwindelig, an der Kurbel ziehen, dann springt der Deckel auf.
## Runde 3: Huetchenspiel mit drei Kisten. Wer ihn findet, bekommt ihn noch einmal an der Nase zu fassen.
signal beaten
enum K { SLEEP, WAKE, JONG, AUSHOL, FEST, ZIEH, SCHNALZ, HAENGT, HURT, WUT, ZU, HUEPF, MATT, KURBEL, TRICK, WAHL, DEAD }
const SC := 2.6
const HP := 3
const NAME_ := "KASIMIR SPRINGTEUFEL"
const RAND := 8.2
const _BESCHAEFTIGT := [K.SLEEP, K.WAKE, K.HURT, K.DEAD, K.HAENGT]
var st := K.SLEEP
var hp := HP
var home := Vector3.ZERO
var freund := false
var nase: Griffstelle
var kurbel: Griffstelle
var kisten: Array = []            ## die beiden Attrappen
var _t := 0.0
var _n := 0
var _yaw := 0.0
var _m: Node3D
var _a: AnimationPlayer
var _cur := ""
var _seen := false
var _tot := false
var _erklaert := {}
var _wuerfe: Array = []
var _baelle: Array[Node3D] = []
var _von := Vector3.ZERO
var _nach := Vector3.ZERO
var _tausch: Array = []           ## laufende Vertauschung im Huetchenspiel
var _plaetze: Array = []
var _daneben := 0
var _form: CollisionShape3D

func _ready() -> void:
	collision_layer = 4 | 1; collision_mask = 1; home = global_position; _m = Ent.glb("kasimir"); _m.scale = Vector3.ONE * SC; add_child(_m); _a = _m.find_child("AnimationPlayer", true, false); _form = Ent.box(self, Vector3(1.12, 1.08, 1.12) * SC, Vector3(0, 0.56 * SC, 0)); set_meta("pound_r", 0.0); set_meta("dash_r", 0.0); set_meta("kein_ziel", true); _play("zu")
	nase = Griffstelle.new(0.85); nase.frei = func() -> bool: return st == K.FEST and _t > 0.1
	nase.gepackt.connect(_nase_fest); nase.gezogen.connect(_nase_los); _am("nase_2", Vector3(0, 1.72, 0.44), nase)
	kurbel = Griffstelle.new(0.5); kurbel.frei = func() -> bool: return (st == K.MATT and _t > 0.2) or (st == K.WAHL and _t > 0.15)
	kurbel.gepackt.connect(_kurbel_fest); kurbel.gezogen.connect(_kurbel_los); _am("kurbel", Vector3(0.86, 0.62, 0.10), kurbel)
	if Game.has_light(Game.world, "zelt1"): zahm()
	else: add_to_group("hittable")
func zahm() -> void: _raeum(); freund = true; st = K.DEAD; remove_from_group("hittable"); global_position = home; _cur = ""; _play("froh", 0.8)
func _am(knochen: String, ort: Vector3, n: Node3D) -> void: var sk := _m.find_child("Skeleton3D", true, false) as Skeleton3D; var b := BoneAttachment3D.new(); b.bone_name = knochen; sk.add_child(b); b.add_child(n); n.transform = sk.get_bone_global_rest(sk.find_bone(knochen)).affine_inverse() * Transform3D(Basis.IDENTITY, ort)
func _play(n: String, sp := 1.0) -> void: if _cur != n: _cur = n; _a.play(n, 0.12, sp)
func _neu(n: String, sp := 1.0) -> void: _cur = ""; _a.stop(true); _play(n, sp)
func stufe() -> int: return clampi(HP + 1 - hp, 1, 3)
func _eile() -> float: return 1.0 + 0.16 * (HP - hp)
func vorn() -> Vector3: return Vector3(sin(_yaw), 0, cos(_yaw))
func rand(q: Vector3) -> Vector3: var o := q - home; o.y = 0; return home + o.limit_length(RAND)
func boden(q: Vector3) -> Vector3: return Vector3(q.x, home.y, q.z)
func _face(d: Vector3, dt: float) -> void: _yaw = lerp_angle(_yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 7.0)); _m.rotation.y = _yaw
func _zu(b: K) -> void: st = b; _t = 0.0; _n = 0
func _sag(t: String, sek := 5.0) -> void: Game.hint.emit(t); var kopf := t.left(12); await get_tree().create_timer(sek).timeout; if Game.hud._note_raw.begins_with(kopf): Game.hint.emit("")
func _einmal(k: String, t: String, sek := 6.0) -> void: if not _erklaert.has(k): _erklaert[k] = true; _sag(t, sek)

## Scheinwerfer, der ihm im Kampf folgt. Beim Kistentausch leuchtet er die ganze Manege aus, sonst wuerde er die richtige Kiste verraten
var _sw: SpotLight3D
func _scheinwerfer(dt: float, to: Vector3) -> void:
	var an := Game.cam.boss_focus == self and st != K.DEAD and Game.state != Game.State.CUTSCENE
	if not an: if _sw: _sw.queue_free(); _sw = null
	if not an: return
	var tausch := st in [K.TRICK, K.WAHL]; var tief := tausch or st in [K.ZU, K.HUEPF]; set_meta("kopf", 2.6 if tief else 6.9); set_meta("ruhe", st == K.WAHL)
	if tausch: set_meta("mitte", home + Vector3(0, 0, -2.0))
	elif has_meta("mitte"): remove_meta("mitte")
	var auf := home + Vector3.UP * 1.2 if tausch else (global_position + Vector3.UP * 1.8 if tief else nase.global_position); var vor := Vector3(to.x, 0, to.z).normalized() * 13.0
	if _sw == null: _sw = SpotLight3D.new(); _sw.top_level = true; _sw.spot_range = 26.0; _sw.spot_attenuation = 0.6; _sw.light_color = Color(1.0, 0.93, 0.80); _sw.light_specular = 0.4; _sw.set_meta("auf", auf); _sw.set_meta("vor", vor); _sw.spot_angle = 20.0; add_child(_sw)
	var k := 1.0 - exp(-dt * 5.0); auf = (_sw.get_meta("auf") as Vector3).lerp(auf, k); vor = (_sw.get_meta("vor") as Vector3).lerp(vor, k * 0.4); _sw.set_meta("auf", auf); _sw.set_meta("vor", vor)
	_sw.global_position = home + Vector3.UP * 7.0 + vor; _sw.look_at(auf, Vector3.FORWARD if absf(vor.x) + absf(vor.z) < 0.5 else Vector3.UP); _sw.spot_angle = lerpf(_sw.spot_angle, 34.0 if tausch else 20.0, k); _sw.light_energy = lerpf(_sw.light_energy, 6.0 if tausch else 11.0, k)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	_scheinwerfer(dt, p.global_position - global_position)
	_t += dt; var to := p.global_position - global_position; var flat := Vector2(to.x, to.z).length(); var play := Game.state == Game.State.PLAY and not p._dead
	if st == K.DEAD: if freund: _face(to if flat < 10.0 else Vector3.BACK, dt); return
	if Game.state == Game.State.CUTSCENE: _t = 0.0; return
	if p._dead: _tot = true
	match st:
		K.SLEEP: if play and flat < 10.8 and absf(to.y) < 2.0 and p.is_on_floor(): _meet()
		K.WAKE: _face(to, dt); if _t > 1.0: _weiter()
		K.JONG: _jongliert(dt, to, p)
		K.AUSHOL: _schlaegt(dt, to, p)
		K.FEST:
			_play("fest"); if _t > 0.35: _einmal("fest", "Seine Hände stecken fest!\nPack ihn mit der Klatschhand an der Nase.")
			if _t > [5.0, 4.4, 4.2][stufe() - 1]: _neu("schnalz", 1.4); Sfx.at("plopp", global_position, 1, 0.0, 0.5); _zu(K.SCHNALZ); _n = 9
		K.ZIEH: if _t > 2.0: _zu(K.WUT); _neu("idle")
		K.SCHNALZ:
			if _n == 9 and _t > 0.8: _weiter()
			elif _n != 9 and _t > 0.95: _haengt()
		K.HAENGT: if _t > [6.0, 5.4, 5.0][stufe() - 1]: _fest(); _neu("spring", 1.2); Sfx.at("spring", global_position, 1, 0.0, 0.8); _zu(K.WUT)
		K.HURT: _platt()
		K.WUT: _face(to, dt); if _t > 1.0: _weiter()
		K.ZU: _face(to, dt); if _t > 0.7: _hops(p)
		K.HUEPF: _huepft(dt, p)
		K.MATT:
			_play("ruettel", 0.55); if _n == 0: _n = 1; Sfx.at("dizzy", global_position, 0)
			_einmal("matt", "Ihm ist schwindelig!\nZieh mit der Klatschhand an der Kurbel.", 6.0); if _t > 4.6: _zu(K.ZU)
		K.KURBEL: if _t > 2.4: _zu(K.WUT)
		K.TRICK: _trick(dt)
		K.WAHL: if _t > 9.0: _mischen()
	_baelle_dreh(dt)
	if not play or st == K.SLEEP: return
	var dy := p.global_position.y - global_position.y
	if st == K.HAENGT or st == K.HURT: pass
	elif flat < 1.75 and dy > 2.3 and dy < 3.8 and p.velocity.y < 0.5: p.bounce(2.6, "bounce", "jump2"); p.velocity += Vector3(to.x, 0, to.z).normalized() * 7.0 if flat > 0.2 else vorn() * 7.0; p._lock_air = 0.3
	if flat > 25.0 or p.global_position.y < home.y - 5.0: _reset()

# ---------------------------------------------------------------- Ablauf
func wake() -> void: _zu(K.WAKE); _neu("spring"); Sfx.at("spring", global_position, 3, 0.0, 0.7)
func _meet() -> void:
	Game.cam.boss_focus = self; Game.hud.boss(true, hp, NAME_, HP)
	if _seen or Game.level.fast:
		Sfx.music("boss2", 0.4); if stufe() == 2: _zu(K.ZU)
		elif stufe() == 3: _starte_trick()
		else: wake()
	else: _seen = true; Game.level.story.boss_intro(self)
func _weiter() -> void:
	match stufe():
		1: _zu(K.JONG); _neu("jong"); _mach_baelle(3);
		2: _zu(K.ZU); if _cur != "zu": _neu("duck"); Sfx.at("tuer", global_position, 1, 0.0, 0.7); _a.queue("zu")
		3: _starte_trick()
## Baelle kreisen ueber seinen Haenden, dann fliegen sie einzeln
func _mach_baelle(n: int) -> void:
	for b in _baelle: b.queue_free()
	_baelle.clear(); for i in n: var b := Ent.glb("kegelkugel"); b.scale = Vector3.ONE * 0.72; get_parent().add_child(b); _baelle.append(b)
	_baelle_dreh(0.0); for b in _baelle: b.reset_physics_interpolation()
func _baelle_dreh(dt: float) -> void:
	for i in _baelle.size(): var a := _t * 7.0 + TAU * i / _baelle.size(); _baelle[i].global_position = global_position + Basis(Vector3.UP, _yaw) * Vector3(cos(a) * 1.7, 5.6 + sin(a) * 1.5, 1.7); _baelle[i].rotate_y(dt * 6.0)
func _jongliert(dt: float, to: Vector3, p: Nilo) -> void:
	_face(to, dt); var takt := 0.78 / _eile(); _wuerfe = _wuerfe.filter(func(x: Variant) -> bool: return is_instance_valid(x))
	if _n < 5 and _t > 1.0 + _n * takt:
		_n += 1; _neu("wurf", 1.25); var z := p.global_position + Vector3(p.velocity.x, 0, p.velocity.z) * 0.6; get_tree().create_timer(0.2).timeout.connect(_schuss.bind(z)); if _n > 2 and not _baelle.is_empty(): _baelle.pop_back().queue_free()
	if _n >= 5 and _t > 1.0 + 5 * takt + 0.7: _zu(K.AUSHOL); _play("lach"); Sfx.at("lach", global_position, 2, 0.0)
func _schuss(z: Vector3) -> void:
	if st != K.JONG: return
	var k := Murmelwurf.new(); k.modell = "kegelkugel"; k.boss = self; get_parent().add_child(k); z = rand(z); z.y = home.y; k.wirf(global_position + vorn() * 2.0 + Vector3.UP * 4.6, z, 0.95 / _eile(), 2.8); _wuerfe.append(k); Sfx.at("throw", global_position, 0, 0.05, 0.6)
## Springt mit der Kiste heran, holt aus und schlaegt beide Haende in den Boden
func _schlaegt(dt: float, to: Vector3, _p: Nilo) -> void:
	if _t < 0.75: _face(to, dt); return
	if _n == 0: _n = 1; _von = global_position; var d := Vector3(to.x, 0, to.z); _nach = rand(global_position + d.normalized() * clampf(d.length() - 4.2, 0.0, 6.0)); _nach.y = home.y; _neu("idle"); Sfx.at("spring", global_position, 0, 0.05, 0.6)
	var k := clampf((_t - 0.75) / 0.5, 0.0, 1.0); if k < 1.0: global_position = _von.lerp(_nach, k) + Vector3.UP * sin(k * PI) * 1.4; _face(to, dt); return
	global_position = _nach; if _n == 1: _n = 2; _neu("hau", 1.0); Fx.burst("land", global_position, 2.0); Sfx.at("slam", global_position, -8, 0.05, 1.3); Game.cam.shake(0.25)
	var h := _t - 1.25; if h < 0.42: _face(to, dt * 0.7)
	if h > 0.56 and _n == 2:
		_n = 3; var o := global_position + vorn() * 2.6; Sfx.at("slam", o, 1, 0.03); Fx.burst("land", o, 2.6); Game.cam.shake(0.65); Game.buzz(90, 0.9); Schallring.los(get_parent(), Vector3(o.x, home.y, o.z), 8.5, 7.2); var q := Game.player.global_position - o; if Vector2(q.x, q.z).length() < 1.9 and q.y < 1.6: Game.player.hurt(global_position, 10.0)
	if h > 0.70: _zu(K.FEST)

# ---------------------------------------------------------------- Nase
func _nase_fest() -> void: _zu(K.ZIEH); _neu("zieh", 1.1); Sfx.at("dehn", global_position, 2, 0.0, 0.8); Game.buzz(200, 0.5); var h := "Seine Hände"; if Game.hud._note_raw.begins_with(h): Game.hint.emit("")
func _nase_los() -> void:
	if st != K.ZIEH: return
	_zu(K.SCHNALZ); _neu("schnalz"); Sfx.at("spring", global_position, 4, 0.0, 1.4); Sfx.at("hand_klatsch", nase.griff(), 2, 0.0, 0.8); Fx.burst("spark", nase.griff(), 2.0); Fx.hitstop(0.06); Game.cam.shake(0.4)
func _haengt() -> void:
	_zu(K.HAENGT); _neu("haeng"); Sfx.at("dizzy", global_position, 1); set_meta("pound_r", 4.6); set_meta("dash_r", 3.4); _einmal("haengt", "Jetzt hängt er schlapp da!\nStampf auf ihn drauf oder wirf Funke nach ihm.", 5.0)
func _fest() -> void: set_meta("pound_r", 0.0); set_meta("dash_r", 0.0)

# ---------------------------------------------------------------- Runde 2: Kiste huepft
func _hops(p: Nilo) -> void:
	_zu(K.HUEPF); _neu("huepf", 1.0); _von = global_position; var z := p.global_position + Vector3(p.velocity.x, 0, p.velocity.z) * 0.35; _nach = rand(global_position + (z - global_position).limit_length(6.5)); _nach.y = home.y; Sfx.at("ratchet", global_position, 0, 0.0, 1.2)
var _huepfer := 0
func _huepft(dt: float, p: Nilo) -> void:
	var k := clampf((_t - 0.16) / 0.42, 0.0, 1.0); global_position = _von.lerp(_nach, k); _yaw += dt * 3.0 * k; _m.rotation.y = _yaw
	if k >= 1.0 and _n == 0:
		_n = 1; _huepfer += 1; Sfx.at("slam", global_position, -2, 0.05, 1.2); Fx.burst("land", global_position, 2.4); Game.cam.shake(0.45); Game.buzz(60, 0.8); Schallring.los(get_parent(), global_position, 6.5, 7.6); var q := p.global_position - global_position
		if Vector2(q.x, q.z).length() < 2.1 and q.y < 2.0: p.hurt(global_position, 11.0)
	if _t > 0.95:
		if _huepfer >= 5: _huepfer = 0; _zu(K.MATT); _yaw = snappedf(_yaw, 0.01)
		else: _hops(p)
func _kurbel_fest() -> void:
	if st == K.WAHL: _raeum_kisten(true)
	_zu(K.KURBEL); _neu("kurbel"); Sfx.at("ratchet", global_position, 2, 0.0, 0.8)
func _kurbel_los() -> void:
	if st != K.KURBEL: return
	_neu("spring", 1.1); Sfx.at("spring", global_position, 4, 0.0, 0.6); Fx.burst("konfetti", global_position + Vector3.UP * 3.0, 2.0); Game.cam.shake(0.5); if stufe() == 2: _zu(K.SCHNALZ)
	else: _zu(K.AUSHOL); _t = -0.7

# ---------------------------------------------------------------- Runde 3: Huetchenspiel
func _starte_trick() -> void:
	_zu(K.TRICK); if _cur != "zu": _neu("duck"); _a.queue("zu"); Sfx.at("tuer", global_position, 1, 0.0, 0.7)
	_raeum_kisten(false); for i in 2: var q := Attrappe.new(); q.boss = self; get_parent().add_child(q); q.global_position = home + Vector3(-4.6 if i == 0 else 4.6, 12.0, -2.0); q.rotation.y = 0.0; q.reset_physics_interpolation(); kisten.append(q)
	_plaetze = [home + Vector3(-4.6, 0, -2.0), home + Vector3(0, 0, -2.0), home + Vector3(4.6, 0, -2.0)]; _von = global_position; _tausch = []; _einmal("trick", "Drei Kisten, aber nur in einer steckt Kasimir.\nBehalt sie im Auge!", 6.0)
var _wer: Array = []              ## Kiste auf Platz 0, 1, 2
func _mischen() -> void: _zu(K.TRICK); _t = 1.7; _tausch = []; Sfx.at("lach", home, 0, 0.0, 1.2)
func _trick(dt: float) -> void:
	if _t < 1.6:
		var k := clampf(_t / 0.9, 0.0, 1.0); global_position = _von.lerp(_plaetze[1], smoothstep(0.0, 1.0, k)); _yaw = lerp_angle(_yaw, 0.0, dt * 6.0); _m.rotation.y = _yaw
		for i in kisten.size(): var a: Node3D = kisten[i]; var war := a.global_position.y; a.global_position = _plaetze[i * 2] + Vector3.UP * maxf(0.0, 12.0 - pow(maxf(_t - 0.3, 0.0), 2.0) * 22.0); if war > home.y + 0.01 and a.global_position.y <= home.y + 0.01: Sfx.at("slam", a.global_position, -4, 0.05, 1.3); Fx.burst("land", a.global_position, 2.2); Game.cam.shake(0.3)
		if kisten.size() == 2: _wer = [kisten[0], self, kisten[1]]
		return
	if _tausch.is_empty():
		if _n >= 7: _zu(K.WAHL); _play("ruettel", 0.7); _einmal("wahl", "In welcher Kiste sitzt er?\nZieh dort an der Kurbel.", 6.0); return
		var a := ([[0, 1], [1, 2], [0, 2]][randi() % 3] if _wer.size() > 2 else [0, 1]) as Array; _n += 1; _tausch = [a[0], a[1], 0.0, maxf(0.38, 0.72 - _n * 0.05)]; Sfx.at("whoosh", home, -4, 0.08, 1.2)
	_tausch[2] += dt / float(_tausch[3]); var k := minf(_tausch[2], 1.0); var w := smoothstep(0.0, 1.0, k); var i: int = _tausch[0]; var j: int = _tausch[1]
	for q: Array in [[i, j, 1.0], [j, i, -1.0]]: var a: Vector3 = _plaetze[q[0]]; var b: Vector3 = _plaetze[q[1]]; (_wer[q[0]] as Node3D).global_position = a.lerp(b, w) + Vector3(0, 0, sin(w * PI) * 2.6 * q[2])
	if k >= 1.0: var h: Variant = _wer[i]; _wer[i] = _wer[j]; _wer[j] = h; _tausch = []
func falsch(a: Attrappe) -> void:
	kisten.erase(a); Sfx.at("spring", a.global_position, 3, 0.0, 0.8); Fx.burst("konfetti", a.global_position + Vector3.UP * 2.5, 2.2); Fx.burst("land", a.global_position, 2.5); Sfx.at("knall", a.global_position, -4, 0.0, 1.2); Sfx.at("lach", global_position, 2, 0.0); Game.cam.shake(0.5); Schallring.los(get_parent(), a.global_position, 8.0, 7.6, Color(1.0, 0.4, 0.4)); a.queue_free()
	var i := _wer.find(a); if i >= 0: _wer.remove_at(i); _plaetze.remove_at(i)
	_t = 0.2
func _raeum_kisten(knall: bool) -> void:
	for a: Variant in kisten: if is_instance_valid(a) and knall: Fx.burst("dust", (a as Node3D).global_position + Vector3.UP, 2.5)
	for a: Variant in kisten: if is_instance_valid(a): (a as Node).queue_free()
	kisten.clear()

# ---------------------------------------------------------------- Treffer
func hit(kind: String, by: Node3D) -> void:
	if st == K.HAENGT and _t > 0.25 and kind in ["pound", "dash", "funke"]: _treffer(); return
	if st in [K.DEAD, K.SLEEP] or not kind in ["funke", "kugel"]: return
	Sfx.at("tick", global_position, -4, 0.1, 0.7); if by: Fx.burst("spark", by.global_position, 0.6)
	_daneben += 1; if _daneben == 5: _daneben = 0; _sag("Das macht ihm nichts aus.\nWarte, bis du seine Nase packen kannst." if stufe() != 2 else "Das macht ihm nichts aus.\nWarte, bis er müde wird, und zieh an der Kurbel.")
func _treffer() -> void:
	hp -= 1; _fest(); _zu(K.HURT); _neu("schnalz", 1.2); Fx.hitstop(0.13); Game.cam.shake(0.7); Game.buzz(120, 1.0); Sfx.play("stomp"); Sfx.play("spring", 2, 0.0, 0.5); Game.hud.boss(true, hp, NAME_, HP); if Game.hud._note_raw.begins_with("Jetzt hängt"): Game.hint.emit("")
	Fx.burst("land", global_position, 2.0); Fx.burst("konfetti", global_position + Vector3.UP * 2.6, 1.6); var p := Game.player; if p.st != Nilo.S.DASH: p.bounce(2.8, "bounce", "jump2")
	if hp > 0: Coin.spill(get_parent(), global_position + Vector3.UP * 3.0, 3, home.y)
func _platt() -> void:
	if _n == 0 and _t > 0.7:
		_n = 1; if hp <= 0: _aus(); return
		Game.player.heal(1); Fx.burst("glow", Game.player.global_position + Vector3.UP, 1.2); Sfx.play("light_on", -6)
	if _n == 1 and _t > 1.3: _huepfer = 0; _zu(K.WUT); _neu("lach"); Sfx.at("lach", global_position, 3, 0.0, 0.9)
func _raeum() -> void:
	for b in _baelle: b.queue_free()
	_baelle.clear(); for x: Variant in _wuerfe: if is_instance_valid(x): (x as Node).queue_free()
	_wuerfe.clear(); _raeum_kisten(false); _tausch = []; _huepfer = 0; _daneben = 0; _fest()
func _aus() -> void: Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music("", 0.6); _raeum(); st = K.DEAD; remove_from_group("hittable"); _neu("haeng"); await get_tree().create_timer(0.8).timeout; Coin.spill(get_parent(), global_position + Vector3.UP * 3.0, 16, home.y); beaten.emit()
func _reset() -> void: _raeum(); st = K.SLEEP; hp = HP if _tot else hp; _tot = false; global_position = home; _yaw = 0.0; _m.rotation.y = 0.0; _neu("zu"); Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music(Game.level.lied)

class Attrappe extends AnimatableBody3D:
	var boss: Kasimir
	var _z := 0.0
	var _m: Node3D
	var _zu := false
	func _ready() -> void: sync_to_physics = false; collision_layer = 1; add_to_group("greifbar"); _m = Ent.glb("kasimir_kiste"); _m.scale = Vector3.ONE * Kasimir.SC; add_child(_m); Ent.box(self, Vector3(1.12, 1.08, 1.12) * Kasimir.SC, Vector3(0, 0.56 * Kasimir.SC, 0))
	func griff() -> Vector3: return global_position + global_basis * (Vector3(0.86, 0.62, 0.10) * Kasimir.SC)
	func art_griff() -> String: return "ziehen"
	func haltezeit() -> float: return 0.5
	func greif_bereit() -> bool: return boss.st == Kasimir.K.WAHL and not _zu
	func angefasst() -> void: Sfx.at("ratchet", global_position, 2, 0.0, 0.8); var k := _m.get_node("kurbel") as Node3D; create_tween().tween_property(k, "rotation:x", TAU * 1.5, 0.5)
	func gegriffen(_p: Nilo) -> void: if not _zu: _zu = true; boss.falsch(self)
