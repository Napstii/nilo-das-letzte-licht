class_name Grossbeisser
extends CharacterBody3D
## Boss auf der Torte. Er spuckt Nuesse, die er nicht aufkriegt. Reisst er den Mund auf, muss Kaugummi hinein (Kugelspucker): Dann kriegt er ihn nicht mehr zu, und die Nuss passt.
## Drei Runden zu je zwei Treffern: Nuesse und Sog, dann Verfolgung und Kernsalven, dann kreiselt er mit einer Zuckerstange.

signal beaten
enum B { SLEEP, WAKE, MITTE, JAGD, DUCK, SATZ, KERNE, SPUCK, SAUG, KLEBT, DREH, SCHNAPP, HURT, WUT, DEAD }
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
var _nuesse: Array = []
var _kerne: Array = []
var _stange: Node3D
var _w := 0.0
var _wind: CPUParticles3D
var _im_mund: Knacknuss
var _tot := false
var _erklaert := {}
var _gummi := 0                ## Kugeln im Mund
var _faeden: Node3D
var _fg := 0.0
var _halt: BoneAttachment3D

func _ready() -> void:
	collision_layer = 4 | 1; collision_mask = 1; home = global_position; _m = Ent.glb("beisser"); _m.scale = Vector3.ONE * SC; add_child(_m); _a = _m.find_child("AnimationPlayer", true, false)
	var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 1.45; s.height = 2.4; c.shape = s; c.position.y = 1.2; add_child(c); set_meta("pound_r", 0.0); set_meta("dash_r", 0.0); _play("idle", 0.7); _mach_wind()
	if Game.has_light(Game.world, "torte2"): zahm()
	else: add_to_group("hittable")
func zahm() -> void: _raeum(); freund = true; st = B.DEAD; remove_from_group("hittable"); _cur = ""; _play("happy", 0.8)
func _play(n: String, sp := 1.0) -> void: if _cur != n: _cur = n; _a.play(n, 0.12, sp)
func _neu(n: String, sp := 1.0) -> void: _cur = ""; _play(n, sp)
func stufe() -> int: return 3 - (hp - 1) / 2
func _eile() -> float: return 1.0 + 0.10 * (HP - hp)
func offen() -> bool: return st == B.SAUG and _t > 0.45
func klebt() -> bool: return st == B.KLEBT
func brauch() -> int: return 2 + stufe()      ## so viele Kugeln, bis er festklebt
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
	_kleb(dt)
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
				if _n >= 1 or stufe() == 3: _zu(B.SCHNAPP)
				else: _zu(B.JAGD); _n = 1
		B.KERNE: _salve(dt, to)
		B.SPUCK: _spucken(dt, to, p)
		B.SAUG: _saugen(dt, to, flat, p, play)
		B.KLEBT: _klemmt(dt, to)
		B.DREH: _kreisel(dt, p, play)
		B.SCHNAPP: if _t > 0.55: _weiter()
		B.HURT: _knirsch()
	_rolle(dt, p, play)
	if not play or st == B.SLEEP: return
	var dy := p.global_position.y - global_position.y
	if flat < 1.9 and dy > 2.0 and dy < 3.7 and p.velocity.y < 0.5: p.bounce(2.4, "bounce", "jump2")
	elif flat < 1.9 and dy < 2.0 and st not in [B.HURT, B.WUT, B.SCHNAPP, B.KLEBT]: p.hurt(global_position, 11.0); if st == B.SAUG: _wind.emitting = false; _neu("schnapp"); Sfx.at("klapper", global_position, 2, 0.0, 0.6); _zu(B.SCHNAPP)
	if flat > 22.0 or p.global_position.y < home.y - 5.0: _reset()

# ---------------------------------------------------------------- Ablauf
func wake() -> void: _zu(B.WAKE); _play("alert", 0.7)
func _meet() -> void:
	if not "kugeln" in Game.aufsaetze: _ohne(); return
	Game.cam.boss_focus = self; Game.hud.boss(true, hp, NAME_, HP)
	if _seen or Game.level.fast: wake(); Sfx.play("roar", 0.0, 0.05, 1.3); Sfx.music("boss", 0.4)
	else: _seen = true; Game.level.story.boss_intro(self)
func _weiter() -> void:
	if _plan.is_empty(): _plan = [[B.MITTE, B.SPUCK, B.SAUG], [B.JAGD, B.KERNE, B.SPUCK, B.SAUG], [B.MITTE, B.DREH, B.KERNE, B.SPUCK, B.SAUG]][stufe() - 1].duplicate()
	_zu(_plan.pop_front())
	match st:
		B.SPUCK: _play("idle", 1.4)
		B.SAUG: _gummi = 0; _neu("alert", 0.8); Sfx.at("hover", global_position, -2, 0.0, 0.5)
		B.KERNE: _play("idle", 1.4)
		B.DREH: _greif()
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
## Drei bis fuenf Nuesse dorthin, wo Nilo gleich ist. Die letzte ist ihm zu hart, die bleibt liegen
func _spucken(dt: float, to: Vector3, p: Nilo) -> void:
	_face(to, dt); _nuesse = _nuesse.filter(func(x: Variant) -> bool: return is_instance_valid(x)); var zahl := 2 + stufe(); var takt := 0.78 / _eile()
	if _n < zahl and _t > 0.35 + _n * takt:
		_n += 1; _neu("spuck", 1.3); var letzte := _n == zahl; var z := p.global_position + Vector3(p.velocity.x, 0, p.velocity.z) * (0.0 if letzte else 0.62)
		if letzte: var h := to; h.y = 0; z = global_position + h.normalized() * clampf(h.length() * 0.62, 3.0, 5.2)
		var alte := _nuesse.filter(func(x: Knacknuss) -> bool: return x.st == Knacknuss.N.LIEGT); if letzte and alte.size() >= 2: (alte[0] as Knacknuss).knack(); _nuesse.erase(alte[0])
		get_tree().create_timer(0.16).timeout.connect(_schuss.bind(z, letzte))
	if _n >= zahl and _t > 0.35 + zahl * takt + 0.75: _weiter()
func _schuss(z: Vector3, letzte: bool) -> void:
	if st not in [B.SPUCK, B.SAUG, B.KLEBT]: return
	var k := Knacknuss.new(); k.boss = self; k.bleibt = letzte; get_parent().add_child(k); z = rand(z); z.y = home.y; k.wirf(maul(), z, 0.95 / (1.0 + 0.04 * (HP - hp)), 3.2); _nuesse.append(k); Sfx.at("throw", global_position, 0, 0.05, 0.55); Sfx.at("bounce", global_position, -4, 0.05, 0.6)
## Mund auf, Luft holen. Nilo rutscht mit, und die Nuss liegt genau davor
func _saugen(dt: float, to: Vector3, flat: float, p: Nilo, play: bool) -> void:
	_yaw = rotate_toward(_yaw, atan2(to.x, to.z), dt * 1.5); _m.rotation.y = _yaw
	if _t < 0.45: return
	_play("saug"); if fmod(_t, 0.5) < dt: Sfx.at("whoosh", global_position, -3, 0.03, 0.45)
	if not _erklaert.has("auf") and play: _erklaert["auf"] = true; _sag("Mund auf! Kaugummi rein, dann klemmt er.\n{gadget} gedrückt halten.")
	if play and flat < 11.0: p.sog = -to.normalized() * [2.4, 3.2, 3.9][stufe() - 1] * smoothstep(0.45, 1.0, _t) * (1.0 if p.is_on_floor() else 0.7); p.sog.y = 0
	if _t > [4.4, 4.0, 3.8][stufe() - 1]: _klappt_zu()
func _klappt_zu() -> void: _gummi = 0; _wind.emitting = false; _neu("schnapp"); Sfx.at("klapper", global_position, 2, 0.0, 0.6); _zu(B.SCHNAPP); _plan = [B.KERNE, B.SPUCK, B.SAUG] if stufe() == 3 else []
## Die Nuss kam, bevor Kaugummi drin war: Er beisst zu, und sie fliegt zurueck
func zu_schnell() -> void: klonk(); _klappt_zu(); _sag("Zugeschnappt! Erst Kaugummi, dann die Nuss.", 4.0)

# ---------------------------------------------------------------- Kaugummi
func _gummi_rein() -> void:
	_gummi += 1; _fg = 1.0; Sfx.at("klatsch", global_position, 1, 0.0, 0.8 + 0.12 * _gummi); Fx.burst("gummi", maul() + vorn() * 0.2, 1.8); Game.cam.shake(0.08)
	if _gummi < brauch(): return
	_zu(B.KLEBT); _wind.emitting = false; _play("klebt"); Fx.hitstop(0.08); Game.cam.shake(0.45); Game.buzz(80, 0.8); Sfx.play("dehn", 0); _still("Mund auf"); if not _erklaert.has("nuss"): _erklaert["nuss"] = true; _sag("Er kriegt ihn nicht mehr zu. Jetzt die Nuss!\nFunke, Rutschen oder noch ein Kaugummi.")
func _klemmt(dt: float, to: Vector3) -> void:
	_face(to, dt * 0.25); _play("klebt"); if fmod(_t, 0.7) < dt: Sfx.at("dehn", global_position, -6, 0.12, 1.25)
	if _t > [5.6, 5.0, 4.6][stufe() - 1]: Fx.burst("gummi", maul(), 2.0); Sfx.at("plopp", global_position, 2, 0.0, 0.5); _still("Er kriegt"); _klappt_zu()
## Faeden zwischen den Zaehnen: mit jeder Kugel dicker
func _kleb(dt: float) -> void:
	_fg = maxf(0.0, _fg - dt * 5.0); var da := _gummi > 0 and st in [B.SAUG, B.KLEBT]
	if _faeden == null:
		if not da: return
		var sk := _m.find_child("Skeleton3D", true, false) as Skeleton3D; _halt = BoneAttachment3D.new(); _halt.bone_name = "body"; sk.add_child(_halt); _faeden = Ent.glb("kaugummi"); _halt.add_child(_faeden); _faeden.transform = sk.get_bone_global_rest(sk.find_bone("body")).affine_inverse()
	_faeden.visible = da; if not da: return
	var k := 1.0 if st == B.KLEBT else 0.35 + 0.45 * float(_gummi) / brauch(); var g := 1.0 + 0.25 * sin(_fg * PI); var sk := _halt.get_parent() as Skeleton3D
	_faeden.transform = sk.get_bone_global_rest(sk.find_bone("body")).affine_inverse() * Transform3D(Basis.from_scale(Vector3(1.0, 1.0 + (0.28 if st == B.SAUG else 0.05 * sin(_t * 18.0)), 1.0)), Vector3(0, -0.42 * ((0.28 if st == B.SAUG else 0.05 * sin(_t * 18.0))), 0)) * Transform3D(Basis.from_scale(Vector3(lerpf(0.75, 1.0, k) * g, 1.0, 1.0)), Vector3.ZERO)

# ---------------------------------------------------------------- Kernsalven
func _salve(dt: float, to: Vector3) -> void:
	_face(to, dt); var zahl := 2
	if _n < zahl and _t > 0.55 + _n * 0.95:
		_n += 1; _neu("spuck", 1.3); Sfx.at("throw", global_position, 0, 0.05, 0.8); Sfx.at("klapper", global_position, 0, 0.0, 1.1)
		for i in 11:
			var a := _yaw + (i - 5) * 0.235 + (0.1175 if _n % 2 == 0 else 0.0); var k := Ent.glb("nusskern"); k.scale = Vector3.ONE * 1.6; get_parent().add_child(k); var d := Vector3(sin(a), 0, cos(a)); k.global_position = global_position + d * 1.7 + Vector3.UP * 0.9; k.rotation.y = a - PI / 2; _kerne.append({"n": k, "d": d, "y": 2.0})
	if _t > 0.55 + zahl * 0.95 + 0.6: _weiter()
func _rolle(dt: float, p: Nilo, play: bool) -> void:
	for k: Dictionary in _kerne.duplicate():
		var n: Node3D = k.n; k.y -= 22.0 * dt; n.global_position += k.d * (7.4 + stufe() * 0.5) * dt + Vector3.UP * k.y * dt; n.rotate(k.d.cross(Vector3.DOWN), dt * 14.0); var o := n.global_position - home
		if Vector2(o.x, o.z).length() < 9.3 and o.y < 0.24: n.global_position.y = home.y + 0.24; k.y = 0.0
		var q := p.global_position - n.global_position
		if play and Vector2(q.x, q.z).length() < 0.62 and q.y < 0.12 and q.y > -1.3: p.hurt(n.global_position - k.d); k.y = 5.0
		if o.y < -9.0: n.queue_free(); _kerne.erase(k)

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
	for x: Variant in _nuesse:                                         # liegt noch eine im Weg, haut die Stange sie entzwei
		if is_instance_valid(x) and x.st == Knacknuss.N.LIEGT and absf((Basis(Vector3.UP, _yaw).inverse() * (x.global_position - home)).z - STANGE_VOR) < 0.6: (x as Knacknuss).knack()
	if e > _dreh_dauer(): _weg_stange(); _weiter()
func _weg_stange() -> void:
	if _stange == null: return
	var s := _stange; _stange = null; var t := s.create_tween().set_parallel(); var d := vorn(); t.tween_property(s, "global_position", s.global_position + d * 26.0 + Vector3.UP * 5.0, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); t.tween_property(s, "rotation:x", 14.0, 0.9); t.tween_property(s, "scale", Vector3.ONE * 0.02, 0.25).set_delay(0.7); t.chain().tween_callback(s.queue_free); Sfx.at("throw", global_position, 0, 0.0, 0.6)

# ---------------------------------------------------------------- Treffer
func hit(kind: String, by: Node3D) -> void:
	if kind == "kugel" and offen(): _gummi_rein(); return
	if kind in ["funke", "kugel"] and st != B.DEAD: Sfx.at("tick", global_position, -4, 0.1, 0.7); Fx.burst("spark", by.global_position if kind == "funke" else maul(), 0.6)
func klonk() -> void: Sfx.at("tick", global_position, 2, 0.05, 0.5); Fx.burst("spark", maul() + vorn() * 0.4, 1.2)
func treffer(k: Knacknuss) -> void:
	if st != B.KLEBT: k.knack(); return
	hp -= 1; _im_mund = k; k.global_position = maul(); _zu(B.HURT); _neu("stuck", 1.6); _wind.emitting = false; Fx.hitstop(0.13); Game.cam.shake(0.7); Game.buzz(120, 1.0); Sfx.play("klapper", 3, 0.0, 0.45); Sfx.play("stomp"); Game.hud.boss(true, hp, NAME_, HP); _still("Er kriegt"); _gummi = 0; Fx.burst("gummi", maul(), 1.6)
## Erst klemmt die Nuss zwischen den Zaehnen, dann knackt sie
func _knirsch() -> void:
	if _im_mund and is_instance_valid(_im_mund): _im_mund.global_position = maul() + Vector3(sin(_t * 60.0) * 0.04, 0, 0)
	if _n == 0 and _t > 0.62:
		_n = 1; if _im_mund and is_instance_valid(_im_mund): _im_mund.knack()
		_im_mund = null; _neu("squash"); Fx.burst("kruemel", maul(), 2.4); Game.cam.shake(0.6); Sfx.play("roar", -3, 0.05, 1.7); if hp > 0: Coin.spill(get_parent(), global_position + Vector3.UP * 1.6, 3, home.y)
		if hp <= 0: _aus(); return
		if hp % 2 == 0: Game.player.heal(1); Fx.burst("glow", Game.player.global_position + Vector3.UP, 1.2); Sfx.play("light_on", -6)
	if _n == 1 and _t > 1.35:
		_plan.clear()
		if hp % 2 == 0: _zu(B.WUT); _neu("wut"); Sfx.play("roar", 0, 0.0, 1.2); Game.cam.shake(0.5); Game.buzz(150, 0.8)
		else: _weiter()
func _raeum() -> void:
	for k: Dictionary in _kerne: if is_instance_valid(k.n): k.n.queue_free()
	_kerne.clear(); for x: Variant in _nuesse: if is_instance_valid(x): (x as Node).queue_free()
	_nuesse.clear(); _im_mund = null; _gummi = 0; if _faeden: _faeden.visible = false
	_weg_stange(); _plan.clear(); if _wind: _wind.emitting = false
func _aus() -> void:
	Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music("", 0.6); _raeum(); st = B.DEAD; remove_from_group("hittable"); _play("dizzy"); await get_tree().create_timer(0.8).timeout; Coin.spill(get_parent(), global_position + Vector3.UP * 1.6, 14, home.y); beaten.emit()
## Runtergefallen: Die Runde faengt neu an. Lampe aus: der ganze Kampf
func _reset() -> void: _raeum(); st = B.SLEEP; hp = HP if _tot else ceili(hp / 2.0) * 2; _tot = false; global_position = home; _m.position.x = 0.0; _neu("idle", 0.7); Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music(Game.level.lied)
