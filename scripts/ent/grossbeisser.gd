class_name Grossbeisser
extends CharacterBody3D
## Boss auf der Torte. Er hat Schwachstellen, die nur gezielte Kaugummis aus dem Kugelspucker verkleben. Sind alle zu, kippt er um, und erst dann tut ihm etwas weh.
## Runde 1: beide Augen. Runde 2: Die Augen schuetzt eine Brille, also der Aufziehschluessel am Ruecken, wenn er sich im Guss festbeisst. Runde 3: erst die Augen, dann tappt er blind herum, dann der Schluessel.

signal beaten
enum B { SLEEP, WAKE, MITTE, JAGD, DUCK, SATZ, FEST, ROLLER, SPUCK, SAUG, DREH, SCHNAPP, BLIND, LIEGT, HURT, WUT, DEAD }
const SC := 2.9
const RAND := 8.3
const HP := 6
const NAME_ := "DER BEISSER"
const STANGE_VOR := 1.15       ## so weit vor seiner Mitte klemmt die Stange im Gebiss
var st := B.SLEEP
var hp := HP
var home := Vector3.ZERO
var freund := false
var _t := 0.0
var _n := 0
var _yaw := 0.0
var _m: Node3D
var _a: AnimationPlayer
var _cur := ""
var _d := Vector3.FORWARD
var _seen := false
var _klapp := 0.0
var _plan: Array = []
var _wuerfe: Array = []
var _roller: Array = []
var _stange: Node3D
var _w := 0.0
var _wind: CPUParticles3D
var _tot := false
var _erklaert := {}
var augen: Array[Schwachstelle] = []
var ruecken: Schwachstelle
var _brillen: Array[Node3D] = []
var _daneben := 0

func _ready() -> void:
	collision_layer = 4 | 1; collision_mask = 1; home = global_position; _m = Ent.glb("beisser"); _m.scale = Vector3.ONE * SC; add_child(_m); _a = _m.find_child("AnimationPlayer", true, false)
	var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 1.45; s.height = 2.4; c.shape = s; c.position.y = 1.2; add_child(c); set_meta("pound_r", 0.0); set_meta("dash_r", 0.0); _play("idle", 0.7); _mach_wind(); _mach_stellen()
	if Game.has_light(Game.world, "torte2"): zahm()
	else: add_to_group("hittable")
func zahm() -> void: _raeum(); freund = true; st = B.DEAD; remove_from_group("hittable"); _cur = ""; _play("happy", 0.8)
func _play(n: String, sp := 1.0) -> void: if _cur != n: _cur = n; _a.play(n, 0.12, sp)
func _neu(n: String, sp := 1.0) -> void: _cur = ""; _play(n, sp)
func stufe() -> int: return 3 - (hp - 1) / 2
func _eile() -> float: return 1.0 + 0.10 * (HP - hp)
## Augen, Schluessel und die beiden Glaeser der Schutzbrille haengen an ihren Knochen (Masse aus blender/suess.py)
func _am(knochen: String, ort: Vector3, n: Node3D, mass := 1.0) -> void:
	var sk := _m.find_child("Skeleton3D", true, false) as Skeleton3D; var b := BoneAttachment3D.new(); b.bone_name = knochen; sk.add_child(b); b.add_child(n); n.transform = sk.get_bone_global_rest(sk.find_bone(knochen)).affine_inverse() * Transform3D(Basis.from_scale(Vector3.ONE * mass), ort)
func _mach_stellen() -> void:
	for x: float in [0.17, -0.17]:
		var o := Vector3(x, 1.12, 0.0); var k := "aug.L" if x > 0.0 else "aug.R"; var a := Schwachstelle.new("kaugummifladen", 0.150, 0.52); a.frei = _auge_frei; a.voll.connect(_verklebt); a.prallt.connect(hit.bind("kugel", null)); _am(k, o, a); augen.append(a)
		var g := Ent.glb("schutzbrille"); g.visible = false; _am(k, o, g, 0.150); _brillen.append(g)
	ruecken = Schwachstelle.new("kaugummiklumpen", 0.120, 0.55); ruecken.noetig = 4; ruecken.frei = _ruecken_frei; ruecken.voll.connect(_verklebt); _am("key", Vector3(0, 0.40, -0.80), ruecken)
const _TAUB := [B.SLEEP, B.WAKE, B.LIEGT, B.HURT, B.WUT, B.DEAD]
func _auge_frei() -> bool: return not st in _TAUB and st != B.BLIND and stufe() != 2 and Game.state == Game.State.PLAY
func _ruecken_frei() -> bool: return Game.state == Game.State.PLAY and (st == B.BLIND if stufe() == 3 else stufe() == 2 and not st in _TAUB)
func offen() -> bool: return st == B.SAUG and _t > 0.45
func liegt() -> bool: return st == B.LIEGT
func _brille(an: bool) -> void:
	for a: Schwachstelle in augen: a.zu = an
	if _brillen[0].visible == an: return
	for g: Node3D in _brillen:
		g.visible = an; Fx.burst("spark", g.global_position, 0.8)
		if not an: var w := Ent.glb("schutzbrille"); get_parent().add_child(w); w.global_transform = g.global_transform; var z := w.global_position + Vector3(randf_range(-3, 3), -2.6, randf_range(-3, 3)); var t := w.create_tween().set_parallel(); t.tween_property(w, "global_position:x", z.x, 0.7); t.tween_property(w, "global_position:z", z.z, 0.7); t.tween_property(w, "global_position:y", z.y, 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK); t.tween_property(w, "rotation", w.rotation + Vector3(8, 4, 6), 0.7); t.chain().tween_property(w, "scale", Vector3.ONE * 0.01, 0.3).set_delay(0.8); t.chain().tween_callback(w.queue_free)
	Sfx.at("klammer" if an else "scheibe", global_position, 1, 0.0, 0.8)
func _leer() -> void: for a: Schwachstelle in augen + [ruecken]: a.leer()
func vorn() -> Vector3: return Vector3(sin(_yaw), 0, cos(_yaw))
func maul() -> Vector3: return global_position + vorn() * 1.1 + Vector3.UP * 1.35
func rand(q: Vector3) -> Vector3: var o := q - home; o.y = 0; return home + o.limit_length(7.4)
func boden(q: Vector3) -> Vector3: var h := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(q.x, home.y + 2.0, q.z), Vector3(q.x, home.y - 1.5, q.z), 1, [get_rid()])); return h.position if h else Vector3(q.x, home.y, q.z)
func _face(d: Vector3, dt: float) -> void: _yaw = lerp_angle(_yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 7.0)); _m.rotation.y = _yaw
func _zu(b: B) -> void: st = b; _t = 0.0; _n = 0
func _mach_wind() -> void:
	_wind = CPUParticles3D.new(); _wind.emitting = false; _wind.amount = 34; _wind.lifetime = 0.55; _wind.local_coords = true; _wind.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; _wind.emission_box_extents = Vector3(3.4, 1.5, 2.6); _wind.position = Vector3(0, 1.4, 7.4)
	_wind.direction = Vector3(0, 0, -1); _wind.spread = 0.0; _wind.gravity = Vector3.ZERO; _wind.initial_velocity_min = 9.0; _wind.initial_velocity_max = 13.0; _wind.particle_flag_align_y = true; _wind.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var b := BoxMesh.new(); b.size = Vector3(0.028, 1.1, 0.028); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.vertex_color_use_as_albedo = true; b.material = m; _wind.mesh = b
	var g := Gradient.new(); g.set_color(0, Color(1, 0.97, 0.92, 0.0)); g.set_color(1, Color(1, 0.97, 0.92, 0.0)); g.add_point(0.4, Color(1, 0.97, 0.92, 0.55)); _wind.color_ramp = g; var cv := Curve.new(); cv.add_point(Vector2(0, 1)); cv.add_point(Vector2(1, 0.35)); _wind.scale_amount_curve = cv; add_child(_wind)

func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	_t += dt; var to := p.global_position - global_position; var flat := Vector2(to.x, to.z).length(); var play := Game.state == Game.State.PLAY and not p._dead
	if st == B.DEAD: if freund: _face(to if flat < 9.0 else Vector3.BACK, dt); return
	if Game.state == Game.State.CUTSCENE: _t = 0.0; return
	if p._dead: _tot = true
	_wind.emitting = offen(); _wind.rotation.y = 0.0; _wind.transform = Transform3D(Basis(Vector3.UP, _yaw), Basis(Vector3.UP, _yaw) * Vector3(0, 1.4, 7.4))
	match st:
		B.SLEEP: if play and flat < 7.5 and absf(to.y) < 2.0 and p.is_on_floor(): _meet()
		B.WAKE: _face(to, dt); if _t > 0.8: _weiter()
		B.WUT: _face(to, dt); if _t > 1.15: _weiter()
		B.MITTE:
			var o := home - global_position; o.y = 0; _play("chase", 1.2); _klapper(dt)
			if o.length() < 0.35: global_position = home; _weiter()
			else: _face(o, dt); global_position += o.limit_length(9.0 * dt)
		B.JAGD: _jagd(dt, to, flat)
		B.DUCK: _face(to, dt * 1.3); _m.position.x = sin(_t * 55.0) * 0.04; if _t > 0.52 / _eile(): _m.position.x = 0.0; _d = vorn(); st = B.SATZ; _t = 0.0; _play("air", 1.2); Sfx.at("roar", global_position, -6, 0.05, 1.5); Sfx.at("spring", global_position, -3, 0.05, 0.6)
		B.SATZ:
			var k := _t / 0.42; global_position = rand(global_position + _d * 15.0 * dt) + Vector3.UP * sin(minf(k, 1.0) * PI) * 0.9
			if k >= 1.0:
				global_position.y = home.y; Fx.burst("land", global_position, 2.0); Sfx.at("slam", global_position, -8, 0.05, 1.3); Game.cam.shake(0.3); _neu("schnapp"); Sfx.at("klapper", global_position, 2, 0.0, 0.6)
				_zu(B.FEST); _play("fest"); Fx.burst("kruemel", global_position + vorn() * 1.2, 2.0); if stufe() == 2 and not _erklaert.has("fest"): _erklaert["fest"] = true; _sag("Er steckt fest! Hinten dreht sich sein Schlüssel.\nHalt {aim} und schieß ihn zu.")
		B.FEST: if _t > [3.0, 3.6, 3.0][stufe() - 1]: _neu("schnapp"); Sfx.at("plopp", global_position, 1, 0.0, 0.5); Fx.burst("kruemel", global_position + vorn() * 1.2, 1.6); _zu(B.SCHNAPP)
		B.ROLLER: _salve(dt, to)
		B.SPUCK: _spucken(dt, to, p)
		B.SAUG: _saugen(dt, to, flat, p, play)
		B.DREH: _kreisel(dt, p, play)
		B.SCHNAPP: if _t > 0.55: _weiter()
		B.BLIND: _tappt(dt)
		B.LIEGT: _strampelt()
		B.HURT: _platt()
	_rolle(dt, p, play)
	if not play or st == B.SLEEP: return
	var dy := p.global_position.y - global_position.y
	if st == B.LIEGT: pass
	elif flat < 1.9 and dy > 2.0 and dy < 3.7 and p.velocity.y < 0.5 and not (p.st in [Nilo.S.POUND, Nilo.S.POUND_UP] and st in [B.HURT, B.WUT]): p.bounce(2.4, "bounce", "jump2")
	elif flat < 1.9 and dy < 2.0 and st not in [B.HURT, B.WUT, B.SCHNAPP, B.FEST, B.BLIND]: p.hurt(global_position, 11.0); if st == B.SAUG: _wind.emitting = false; _neu("schnapp"); Sfx.at("klapper", global_position, 2, 0.0, 0.6); _zu(B.SCHNAPP)
	if flat > 22.0 or p.global_position.y < home.y - 5.0: _reset()

# ---------------------------------------------------------------- Ablauf
func wake() -> void: _zu(B.WAKE); _play("alert", 0.7)
func _meet() -> void:
	if not "kugeln" in Game.aufsaetze: _ohne(); return
	Game.cam.boss_focus = self; Game.hud.boss(true, hp, NAME_, HP)
	if _seen or Game.level.fast: wake(); Sfx.play("roar", 0.0, 0.05, 1.3); Sfx.music("boss", 0.4)
	else: _seen = true; Game.level.story.boss_intro(self)
func _weiter() -> void:
	if _plan.is_empty(): _plan = [[B.MITTE, B.SPUCK, B.SAUG], [B.JAGD, B.SPUCK, B.JAGD, B.ROLLER], [B.MITTE, B.DREH, B.SPUCK, B.SAUG, B.ROLLER]][stufe() - 1].duplicate()
	_zu(_plan.pop_front())
	match st:
		B.SPUCK: _play("idle", 1.4)
		B.SAUG: _neu("alert", 0.8); Sfx.at("hover", global_position, -2, 0.0, 0.5)
		B.ROLLER: _play("idle", 1.4)
		B.DREH: _greif()
	if stufe() != 2 and st in [B.SPUCK, B.SAUG] and not _erklaert.has("augen"): _erklaert["augen"] = true; _sag("Kaugummi in die Augen, dann sieht er nichts mehr!\nHalt {aim} und drück {gadget}.|Kaugummi in die Augen, dann sieht er nichts mehr!\nHalt {aim} und schieß mit der linken.|Kaugummi in die Augen, dann sieht er nichts mehr!\nHalt {aim} und drück {gadget}.", 7.0)
## Ohne Kugelspucker ist er nicht zu schlagen, also faengt er gar nicht erst an
func _ohne() -> void:
	if _t < 9.0 and _erklaert.has("ohne"): return
	_erklaert["ohne"] = true; _t = 0.0; Sfx.at("klapper", global_position, 0, 0.0, 0.6); _sag("Der hält den Mund fest zu.\n" + ("N0L1 braucht den Kugelspucker. Der liegt unten am Weg ins Dorf." if Game.n0l1 else "Am Weg ins Dorf liegt eine Maschine. Vielleicht kann die was."), 6.0)
func _sag(t: String, sek := 5.0) -> void:
	Game.hint.emit(t); var kopf := t.left(12); await get_tree().create_timer(sek).timeout; if Game.hud._note_raw.begins_with(kopf): Game.hint.emit("")
func _still(kopf: String) -> void: if Game.hud._note_raw.begins_with(kopf): Game.hint.emit("")
func _klapper(dt: float) -> void:
	_klapp += dt; if fmod(_klapp, 0.14) < dt: Sfx.at("klapper", global_position, -2, 0.08, 0.7); Fx.burst("dust", global_position - vorn(), 1.2)
func _jagd(dt: float, to: Vector3, flat: float) -> void:
	_play("chase", 1.2); _klapper(dt); _yaw = rotate_toward(_yaw, atan2(to.x, to.z), dt * 2.6 * _eile()); _m.rotation.y = _yaw
	global_position = rand(global_position + vorn() * 5.6 * _eile() * dt); global_position.y = home.y
	if (flat < 4.4 and _t > 0.7) or _t > 2.8: st = B.DUCK; _t = 0.0; _neu("crouch", 1.3)
## Drei bis fuenf Murmelbonbons dorthin, wo Nilo gleich ist
func _spucken(dt: float, to: Vector3, p: Nilo) -> void:
	_face(to, dt); _wuerfe = _wuerfe.filter(func(x: Variant) -> bool: return is_instance_valid(x)); var zahl := 2 + stufe(); var takt := 0.86 / _eile()
	if _n < zahl and _t > 0.35 + _n * takt:
		_n += 1; _neu("spuck", 1.3); var z := p.global_position + Vector3(p.velocity.x, 0, p.velocity.z) * 0.62; get_tree().create_timer(0.16).timeout.connect(_schuss.bind(z))
	if _n >= zahl and _t > 0.35 + zahl * takt + 1.1: _weiter()
func _schuss(z: Vector3) -> void:
	if st not in [B.SPUCK, B.SAUG]: return
	var k := Murmelwurf.new(); k.boss = self; get_parent().add_child(k); z = rand(z); z.y = home.y; k.wirf(maul(), z, 0.95 / (1.0 + 0.04 * (HP - hp)), 3.2); _wuerfe.append(k); Sfx.at("throw", global_position, 0, 0.05, 0.55); Sfx.at("bounce", global_position, -4, 0.05, 0.6)
## Mund auf, Luft holen. Nilo rutscht mit und muss dagegen anlaufen. Dafuer haelt er still
func _saugen(dt: float, to: Vector3, flat: float, p: Nilo, play: bool) -> void:
	_yaw = rotate_toward(_yaw, atan2(to.x, to.z), dt * 1.5); _m.rotation.y = _yaw
	if _t < 0.45: return
	_play("saug"); if fmod(_t, 0.5) < dt: Sfx.at("whoosh", global_position, -3, 0.03, 0.45)
	if play and flat < 11.0: p.sog = -to.normalized() * [2.4, 3.2, 3.9][stufe() - 1] * smoothstep(0.45, 1.0, _t) * (1.0 if p.is_on_floor() else 0.7); p.sog.y = 0
	if _t > [4.4, 4.0, 3.8][stufe() - 1]: _klappt_zu()
func _klappt_zu() -> void: _wind.emitting = false; _neu("schnapp"); Sfx.at("klapper", global_position, 2, 0.0, 0.6); _zu(B.SCHNAPP)

# ---------------------------------------------------------------- Schwachstellen
func _verklebt() -> void:
	Fx.hitstop(0.05); Game.cam.shake(0.3); Game.buzz(60, 0.7); Sfx.at("dehn", global_position, 0, 0.0, 1.1); _daneben = 0
	if ruecken.fertig(): _kippt()
	elif augen.all(func(a: Schwachstelle) -> bool: return a.fertig()):
		if stufe() == 1: _kippt()
		else: _blind()
func _blind() -> void:
	_weg_stange(); _wind.emitting = false; _zu(B.BLIND); _play("blind"); _still("Kaugummi in"); _w = 1.0 if randf() < 0.5 else -1.0; _yaw += PI * 0.6 * _w; Sfx.at("roar", global_position, -3, 0.0, 1.5); if not _erklaert.has("blind"): _erklaert["blind"] = true; _sag("Er sieht nichts mehr. Jetzt der Schlüssel am Rücken!")
## Tappt in Bogen umher und zeigt dabei immer wieder den Ruecken
func _tappt(dt: float) -> void:
	_play("blind"); var p := Game.player; var weg := global_position - p.global_position; weg.y = 0; var mitte := home - global_position; mitte.y = 0; var hin := weg.normalized() + mitte * 0.22 + weg.cross(Vector3.UP).normalized() * sin(_t * 1.7) * 0.9
	_yaw = rotate_toward(_yaw, atan2(hin.x, hin.z), dt * 2.4); _m.rotation.y = _yaw; global_position = rand(global_position + vorn() * 1.9 * dt); global_position.y = home.y; if fmod(_t, 0.45) < dt: Sfx.at("klapper", global_position, -4, 0.1, 0.8)
	if _t > 9.0: _still("Er sieht"); _leer(); _neu("alert", 0.8); _zu(B.SCHNAPP); _plan.clear()
func _kippt() -> void:
	_weg_stange(); _wind.emitting = false; _plan.clear(); _still("Kaugummi in"); _still("Er steckt"); _still("Er sieht"); _m.position.x = 0.0; global_position.y = home.y; _zu(B.LIEGT); _neu("kipp"); Sfx.at("ratchet", global_position, 2, 0.0, 1.6); set_meta("pound_r", 3.4); set_meta("dash_r", 2.5); if not _erklaert.has("liegt"): _erklaert["liegt"] = true; _sag("Umgekippt! Jetzt drauf:\nStampfen, Rutschen oder Funke.", 5.0)
func _strampelt() -> void:
	if _n == 0 and _t > 0.42: _n = 1; Sfx.at("slam", global_position, -4, 0.05, 1.1); Fx.burst("land", global_position, 2.2); Game.cam.shake(0.45)
	if _t > 0.68: _play("liegt"); if fmod(_t, 0.4) < 0.017: Sfx.at("klapper", global_position, -5, 0.1, 1.2)
	if _t > [6.0, 5.4, 5.0][stufe() - 1]: _fest(); _still("Umgekippt"); _leer(); _neu("schnapp"); _zu(B.SCHNAPP)
func _fest() -> void: set_meta("pound_r", 0.0); set_meta("dash_r", 0.0)

# ---------------------------------------------------------------- Rollende Murmeln
func _salve(dt: float, to: Vector3) -> void:
	_face(to, dt); var zahl := 2
	if _n < zahl and _t > 0.55 + _n * 0.95:
		_n += 1; _neu("spuck", 1.3); Sfx.at("throw", global_position, 0, 0.05, 0.8); Sfx.at("klapper", global_position, 0, 0.0, 1.1)
		for i in 11:
			var a := _yaw + (i - 5) * 0.235 + (0.1175 if _n % 2 == 0 else 0.0); var k := Ent.glb("murmelbonbon"); k.scale = Vector3.ONE * 0.27; get_parent().add_child(k); var d := Vector3(sin(a), 0, cos(a)); k.global_position = global_position + d * 1.7 + Vector3.UP * 0.9; k.rotation.y = a - PI / 2; _roller.append({"n": k, "d": d, "y": 2.0})
	if _t > 0.55 + zahl * 0.95 + 0.6: _weiter()
func _rolle(dt: float, p: Nilo, play: bool) -> void:
	for k: Dictionary in _roller.duplicate():
		var n: Node3D = k.n; k.y -= 22.0 * dt; n.global_position += k.d * (7.4 + stufe() * 0.5) * dt + Vector3.UP * k.y * dt; n.rotate(k.d.cross(Vector3.DOWN), dt * 14.0); var o := n.global_position - home
		if Vector2(o.x, o.z).length() < 9.3 and o.y < 0.27: n.global_position.y = home.y + 0.27; k.y = 0.0
		var q := p.global_position - n.global_position
		if play and Vector2(q.x, q.z).length() < 0.62 and q.y < 0.12 and q.y > -1.3: p.hurt(n.global_position - k.d); k.y = 5.0
		if o.y < -9.0: n.queue_free(); _roller.erase(k)

# ---------------------------------------------------------------- Zuckerstange
func _greif() -> void:
	_stange = Ent.glb("beissstange"); _stange.scale = Vector3(1.14, 1.0, 1.0); _m.get_parent().add_child(_stange); _stange.top_level = true; _stange.global_position = home + Vector3.UP * 11.0; _w = 0.0; _neu("alert", 0.7); Sfx.play("whoosh", -2, 0.0, 0.7)
func _dreh_dauer() -> float: return 6.6
func _kreisel(dt: float, p: Nilo, play: bool) -> void:
	var halt := home + vorn() * STANGE_VOR + Vector3.UP * 0.58; var voll := 1.75 * (1.0 if hp == 2 else 1.18)
	if _t < 0.95:
		var to := p.global_position - global_position; _face(to, dt); var k := smoothstep(0.0, 1.0, clampf((_t - 0.25) / 0.45, 0, 1)); _stange.global_position = (home + vorn() * STANGE_VOR + Vector3.UP * 9.0).lerp(halt, k * k); _stange.rotation = Vector3(0, _yaw, (1.0 - k) * 2.4)
		if _t > 0.70 and _n == 0: _n = 1; _play("dreh"); Sfx.at("klapper", global_position, 3, 0.0, 0.5); Game.cam.shake(0.3); Fx.burst("dust", halt, 1.6)
		return
	var e := _t - 0.95; var mitte := _dreh_dauer() * 0.5; var zielw := voll if e < mitte - 0.35 else -voll * 1.08
	if e > mitte - 0.35 and _n == 1: _n = 2; Sfx.at("shake", global_position, -1, 0.0, 1.4); Fx.burst("dust", home, 2.4)
	if e > _dreh_dauer() - 0.5: zielw = 0.0
	_w = move_toward(_w, zielw, dt * 4.2); _yaw += _w * dt; _m.rotation.y = _yaw; _stange.global_position = halt; _stange.rotation = Vector3(0, _yaw, 0); if fmod(e, 0.42) < dt: Sfx.at("whoosh", global_position, -7, 0.05, 0.8)
	var q := Basis(Vector3.UP, _yaw).inverse() * (p.global_position - home)
	if play and absf(q.z - STANGE_VOR) < 0.46 and absf(q.x) < 8.6 and q.y < 0.70 and q.y > -1.0 and absf(_w) > 0.5: p.hurt(p.global_position - Basis(Vector3.UP, _yaw) * Vector3(0, 0, signf(_w * q.x) * -1.0), 8.0)
	if e > _dreh_dauer(): _weg_stange(); _weiter()
func _weg_stange() -> void:
	if _stange == null: return
	var s := _stange; _stange = null; var t := s.create_tween().set_parallel(); var d := vorn(); t.tween_property(s, "global_position", s.global_position + d * 26.0 + Vector3.UP * 5.0, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); t.tween_property(s, "rotation:x", 14.0, 0.9); t.tween_property(s, "scale", Vector3.ONE * 0.02, 0.25).set_delay(0.7); t.chain().tween_callback(s.queue_free); Sfx.at("throw", global_position, 0, 0.0, 0.6)

# ---------------------------------------------------------------- Treffer
func hit(kind: String, by: Node3D) -> void:
	if st == B.LIEGT and _t > 0.3 and kind in ["pound", "dash", "funke"]: _treffer(); return
	if st == B.DEAD or not kind in ["funke", "kugel"]: return
	Sfx.at("tick", global_position, -4, 0.1, 0.7); if by or kind == "kugel": Fx.burst("spark", by.global_position if kind == "funke" else maul(), 0.6)
	if kind == "kugel" and not st in _TAUB: _daneben += 1; if _daneben == 6: _daneben = 0; _sag("Der Schlüssel am Rücken! Weich ihm aus, wenn er springt,\ndann steckt er fest." if stufe() == 2 else "Am Zahnfleisch bleibt nichts kleben.\nHalt {aim} und ziel auf %s." % ("den Schlüssel" if st == B.BLIND else "die Augen"))
func _treffer() -> void:
	hp -= 1; _fest(); _zu(B.HURT); _neu("platt"); Fx.hitstop(0.13); Game.cam.shake(0.7); Game.buzz(120, 1.0); Sfx.play("klapper", 3, 0.0, 0.45); Sfx.play("stomp"); Sfx.play("roar", -3, 0.05, 1.7); Game.hud.boss(true, hp, NAME_, HP); _still("Umgekippt"); Fx.burst("land", global_position, 2.0); Fx.burst("gummi", global_position + Vector3.UP * 1.2, 2.4)
	var p := Game.player; if p.st != Nilo.S.DASH: p.bounce(2.6, "bounce", "jump2")
	if hp > 0: Coin.spill(get_parent(), global_position + Vector3.UP * 1.6, 3, home.y)
func _platt() -> void:
	if _n == 0 and _t > 0.55:
		_n = 1; _leer(); if hp <= 0: _aus(); return
		if hp % 2 == 0: Game.player.heal(1); Fx.burst("glow", Game.player.global_position + Vector3.UP, 1.2); Sfx.play("light_on", -6)
	if _n == 1 and _t > 1.35:
		_plan.clear()
		if hp % 2 == 0: ruecken.noetig = 4 if stufe() == 2 else 3; _zu(B.WUT); _neu("wut"); Sfx.play("roar", 0, 0.0, 1.2); Game.cam.shake(0.5); Game.buzz(150, 0.8); _brille(stufe() == 2)
		else: _weiter()
func _raeum() -> void:
	for k: Dictionary in _roller: if is_instance_valid(k.n): k.n.queue_free()
	_roller.clear(); for x: Variant in _wuerfe: if is_instance_valid(x): (x as Node).queue_free()
	_wuerfe.clear(); _daneben = 0; _fest(); for a: Schwachstelle in augen + [ruecken]: a.leer(false)
	_weg_stange(); _plan.clear(); if _wind: _wind.emitting = false
func _aus() -> void:
	Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music("", 0.6); _raeum(); st = B.DEAD; remove_from_group("hittable"); _play("dizzy"); await get_tree().create_timer(0.8).timeout; Coin.spill(get_parent(), global_position + Vector3.UP * 1.6, 14, home.y); beaten.emit()
## Runtergefallen: Die Runde faengt neu an. Lampe aus: der ganze Kampf
func _reset() -> void:
	_raeum(); st = B.SLEEP; hp = HP if _tot else ceili(hp / 2.0) * 2
	for i in 2: _brillen[i].visible = stufe() == 2; augen[i].zu = stufe() == 2
	_tot = false; global_position = home; _m.position.x = 0.0; _neu("idle", 0.7); Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music(Game.level.lied)
