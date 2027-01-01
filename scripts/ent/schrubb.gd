class_name Schrubb
extends Node3D
## Schrubb, der Scheibenputzer. Sein Magnet zieht Nilo an die Scheibe, und dort schwimmt man flach wie auf einem Blatt Papier. Er holt aus und saust geradeaus los:
## Liegt ein Saugnapf im Weg, bleibt er daran kleben, und nur dann tut ihm der Schwimmstoss weh. Runde zwei mit zwei Anlaeufen und Schaumblasen,
## in Runde drei hat er die Saugnaepfe eingeseift (erst hupen, dann locken), und in der letzten rutschen sie dazu auf und ab. Knoten liegt auf der Scheibe: x entlang, y hinauf, z ins Becken.
enum Z { WILD, AN, LAUERN, ZIEL, SAUS, FEST, TREFF, FERTIG }
const HB := Vector2(19.0, 10.0)
const LEBEN := 4
const PX := 8.0                         ## Bildpunkte je Meter in der Wischmaske
const TIEF := 0.80                      ## so weit steht sein Koerper vor der Scheibe
const ORTE: Array[Vector2] = [Vector2(-12.5, 4.6), Vector2(11.5, 5.6), Vector2(-6.0, -4.6), Vector2(6.5, -5.4), Vector2(0.3, 4.4)]
const RAND_AB := 2.8                    ## so weit muss man ueber den Rand hinaus, um loszukommen
class Napf extends Node3D:
	var o := Vector2.ZERO; var da := true; var seife := 0.0; var schaum: Node3D; var n: Node3D; var chef: Schrubb
	func _ready() -> void:
		n = Ent.glb("saugnapf"); n.rotation.x = PI / 2; add_child(n); var q := Ent.glb("schrubb"); schaum = q.find_child("schaum", true, false); schaum.get_parent().remove_child(schaum); schaum.owner = null; q.queue_free(); add_child(schaum); schaum.position = Vector3(0, -1.0, 1.45); schaum.scale = Vector3(0.92, 0.95, 1.0); schaum.visible = false; add_to_group("hupbar"); set_meta("dick", 1.0)
	func zeig(an: bool) -> void:
		if da == an: return
		da = an; var t := create_tween(); t.tween_property(n, "scale", Vector3.ONE if an else Vector3.ONE * 0.02, 0.35 if an else 0.2).set_trans(Tween.TRANS_BACK if an else Tween.TRANS_QUAD); Sfx.at("plopp", global_position, -4, 0.08); if not an: seif(false)
	func seif(an: bool) -> void:
		if schaum.visible == an: return
		if an: schaum.visible = true; schaum.scale = Vector3.ONE * 0.1; create_tween().tween_property(schaum, "scale", Vector3(0.92, 0.95, 1.0), 0.4).set_trans(Tween.TRANS_BACK)
		else: Fx.burst("blubber", to_global(Vector3(0, 0, 1)), 2.4); schaum.visible = false
	func hupe(_von: Vector3, d: float) -> void:
		if d > 7.0 or not schaum.visible or not da: return
		seif(false); seife = 6.5; Sfx.at("plopp", global_position, 0, 0.0, 1.3)
var z := Z.WILD
var leben := LEBEN
var o := Vector2.ZERO                   ## Mitte seines Koerpers auf der Scheibe
var naepfe: Array[Napf] = []
var _v := Vector2.ZERO
var _t := 0.0
var _w := 0.0
var _mal := 0
var _richt := Vector2.RIGHT
var _m: Node3D
var _dr: Node3D
var _augen: Node3D
var _brauen: Node3D
var _schaum: Node3D
var _pfeil: MeshInstance3D
var _blasen: Array = []                 ## [Netz, Ort, Tempo, Zeit]
var _an: Napf
var _bild: Image
var _tex: ImageTexture
var _bt := 0.0
var _nass := false
var _kc := Vector2.ZERO
var _kd := 19.0
var _kk := 0.0
var _kv := Vector3.ZERO
var _kl := Vector3.ZERO
var _quiet := 0.0
var _t_ges := 0.0
var _sm: ShaderMaterial
## Der Algenfleck liegt vor der Scheibe, aber hinter dem Wasserspiegel: Von oben gesehen muss das Wasser darueber liegen
func _process(_dt: float) -> void: var k := get_viewport().get_camera_3d(); _sm.render_priority = -1 if k and k.global_position.y > Aqua.WASSER else 1
func _ready() -> void:
	add_to_group("laeuft"); _dr = Node3D.new(); add_child(_dr); _m = Ent.glb("schrubb"); _m.position = Vector3(0, -1.12, 0); _dr.add_child(_m); _augen = _m.find_child("augen", true, false); _brauen = _m.find_child("brauen", true, false); _schaum = _m.find_child("schaum", true, false)
	for q in ORTE: var n := Napf.new(); n.o = q; n.chef = self; n.position = Vector3(q.x, q.y, 0.02); add_child(n); naepfe.append(n)
	_bild = Image.create(int(HB.x * PX * 2), int(HB.y * PX * 2), false, Image.FORMAT_L8); _tex = ImageTexture.create_from_image(_bild); var q := MeshInstance3D.new(); var f := QuadMesh.new(); f.size = HB * 2.0; q.mesh = f; q.position.z = 0.05; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/schlieren.gdshader"); sm.set_shader_parameter("maske", _tex); sm.set_shader_parameter("noise_t", load("res://assets/textures/noise.png")); sm.set_shader_parameter("halb", HB); sm.render_priority = 1; _sm = sm; q.material_override = sm; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(q)
	_pfeil = MeshInstance3D.new(); var pq := QuadMesh.new(); pq.size = Vector2(1.0, 1.0); _pfeil.mesh = pq; var pm := StandardMaterial3D.new(); pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; pm.albedo_color = Color(1.0, 0.30, 0.18, 0.34); _pfeil.material_override = pm; _pfeil.visible = false; _pfeil.position.z = 0.3; _pfeil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_pfeil)
	if Game.geloest("schrubb"): z = Z.FERTIG; _bild.fill(Color.WHITE); _tex.update(_bild)
	_setz(0.0)
func laeuft() -> bool: return z != Z.WILD and z != Z.FERTIG
func mitte() -> Vector3: return to_global(Vector3(o.x, o.y, 1.0))
func _los(n: Z) -> void: z = n; _t = 0.0
func flach(p: Nilo) -> Vector2: var q := to_local(p.schwimm.mitte()); return Vector2(q.x, q.y)
## Wischt die Stelle blank, ueber die er gerade faehrt
func _wisch(dt: float) -> void:
	_bt -= dt; if _bt > 0.0: return
	_bt = 0.05; var q := Vector2((o.x + HB.x) * PX, (HB.y - o.y) * PX); var w := _dr.rotation.z
	for y in range(-9, 10):      # ein schraeger Schwammabdruck, Zeile fuer Zeile
		var l := 1.65 * PX - maxf(0.0, absf(y) - 6.0) * 2.0; _bild.fill_rect(Rect2i(roundi(q.x - l + y * sin(w)), roundi(q.y + y), roundi(l * 2.0), 1), Color.WHITE)
	_tex.update(_bild)
## Kippt beim Fahren in die Richtung und zittert, wenn er ausholt
func _setz(dt: float) -> void:
	var kipp := clampf(-_v.x * 0.022, -0.42, 0.42) * (1.0 if z != Z.FEST else 0.0); var zitt := 0.0
	if z == Z.ZIEL: kipp = _richt.x * 0.30; zitt = 0.05
	elif z == Z.FEST: zitt = 0.10 * sin(_t * 31.0); kipp = zitt; zitt = 0.03
	_dr.rotation.z = lerp_angle(_dr.rotation.z, kipp, 1.0 - exp(-dt * 12.0)) if dt > 0.0 else kipp; _dr.position = Vector3(o.x + randf_range(-zitt, zitt), o.y + randf_range(-zitt, zitt), TIEF)
	var froh := z == Z.FERTIG; _brauen.position.y = lerpf(_brauen.position.y, (0.24 if froh or z == Z.FEST else 0.0), 0.2); _brauen.rotation.z = 0.0
	var b := Vector2.ZERO; var p := Game.player; if p and laeuft() and z != Z.FEST: b = (flach(p) - o).limit_length(1.0) * 0.05
	_augen.position = _augen.position.lerp(Vector3(b.x, b.y, 0), 0.3); _schaum.visible = _v.length() > 1.5 or froh; _schaum.scale = Vector3.ONE * (1.0 + 0.05 * sin(_t * 23.0))
func _quietsch(k: float) -> void:
	_quiet -= get_physics_process_delta_time(); if _quiet > 0.0 or _v.length() < 3.0: return
	_quiet = randf_range(0.45, 0.9) / k; Sfx.at("quietsch", mitte(), -9 if z != Z.SAUS else -3, 0.12, 0.8 + k * 0.25)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null or p.global_position.distance_to(global_position) > 75.0: return
	_t += dt; var n := flach(p); var tief := to_local(p.schwimm.mitte()).z; var ab := n - o
	for i in naepfe.size():      # in der letzten Runde rutschen die Saugnaepfe auf und ab
		var q := naepfe[i]; if q != _an: q.o.y = lerpf(q.o.y, ORTE[i].y + (2.6 * sin(_t_ges * 0.9 + i * 1.9) * (1.0 if absf(ORTE[i].y) < 5.0 else 0.7) if leben == 1 and laeuft() else 0.0), 1.0 - exp(-dt * 3.0)); q.position.y = q.o.y
	_t_ges += dt
	for q in naepfe:
		if q.da and leben <= 2 and laeuft() and not q.schaum.visible: q.seife -= dt; if q.seife <= 0.0 and q != _an: q.seif(true)
	match z:
		Z.FERTIG: _bahn(dt, 0.55); _quietsch(0.7)
		Z.WILD:
			_bahn(dt, 1.0); _wisch(dt); _quietsch(1.0)
			if p.st == Nilo.S.SWIM and not p._dead and Game.state == Game.State.PLAY and tief < 7.5 and tief > 0.0 and absf(n.x) < HB.x - 1.0 and absf(n.y) < HB.y - 0.5: _anziehen(p)
		Z.AN: _v = _v.move_toward(Vector2.ZERO, dt * 30.0); o += _v * dt; if _t > 1.3: _mal = 0; _los(Z.LAUERN)
		Z.LAUERN:
			var ziel := n - ab.normalized() * 9.5 if ab.length() > 0.5 else n + Vector2(9.5, 0); ziel = ziel.clamp(-HB + Vector2(1.8, 1.6), HB - Vector2(1.8, 1.6)); _v = _v.move_toward((ziel - o).limit_length(1.0) * (6.5 + (LEBEN - leben)), dt * 34.0); o += _v * dt; _wisch(dt)
			if _t > (0.40 if _mal > 0 else [0.70, 0.85, 0.95, 1.15][leben - 1]): _richt = ab.normalized() if ab.length() > 0.1 else Vector2.RIGHT; _v = Vector2.ZERO; Sfx.at("servo", mitte(), 0, 0.0, 0.7); _los(Z.ZIEL)
		Z.ZIEL:
			var w: float = [0.58, 0.62, 0.68, 0.80][leben - 1]; if _t < w - 0.20 and ab.length() > 0.5: _richt = _richt.slerp(ab.normalized(), 1.0 - exp(-dt * 9.0)).normalized()
			_strahl(w); if _t > w: _pfeil.visible = false; _v = _richt * [20.0, 19.0, 17.5, 15.5][leben - 1]; _mal += 1; _nass = false; Sfx.at("whoosh", mitte(), 0, 0.05, 0.75); _los(Z.SAUS)
		Z.SAUS: _sausen(dt)
		Z.FEST:
			if leben < LEBEN and _t > 0.45 and _t - dt <= 0.45 or leben <= 2 and _t > 1.7 and _t - dt <= 1.7: _kranz([12, 11, 8][leben - 1])
			if int(_t * 2.0) != int((_t - dt) * 2.0): Fx.burst("blubber", mitte(), 1.0)
			if _t > [2.8, 3.0, 3.4, 4.0][leben - 1]: _an.zeig(false); _an = null; _mal = 0; _los(Z.LAUERN); Sfx.at("plopp", mitte(), 2, 0.0, 0.7); Game.level.merk_text("schrubb_los")
		Z.TREFF: _v = _v.move_toward(Vector2.ZERO, dt * 14.0); o = (o + _v * dt).clamp(-HB + Vector2(1.7, 1.5), HB - Vector2(1.7, 1.5)); _dr.rotation.z += dt * 9.0; if _t > 1.5: _mal = 0; _los(Z.LAUERN)
	if z != Z.TREFF: _setz(dt)
	else: _dr.position = Vector3(o.x, o.y, TIEF)
	_fliegen(dt, p, n); if not laeuft(): return
	if p._dead: _vorbei(false); return
	if absf(n.x) > HB.x + RAND_AB or absf(n.y) > HB.y + RAND_AB: _vorbei(true); return
	if Game.state != Game.State.PLAY: return
	if z != Z.AN and z != Z.TREFF and absf(ab.x) < 2.0 and absf(ab.y) < 1.72:
		if z == Z.FEST and p.schwimm.schnell(): _treffer(p, ab)
		elif z != Z.FEST: p.hurt(to_global(Vector3(o.x, o.y, p.schwimm.wand_ab)), 11.0)
## Ohne Gegner wischt er in wilden Schlangenlinien, geputzt und froh in ruhigen Bahnen
func _bahn(dt: float, k: float) -> void:
	var ziel := Vector2(sin(_t * 0.83 * k) * (HB.x - 2.2), sin(_t * 1.37 * k + 0.6) * (HB.y - 1.8)); if z == Z.FERTIG: ziel = Vector2(sin(_t * 0.11) * (HB.x - 3.0), sin(_t * 0.9) * (HB.y - 2.0))
	_v = _v.lerp((ziel - o) * 4.0, 1.0 - exp(-dt * 6.0)).limit_length(15.0 * k); o += _v * dt
func _anziehen(p: Nilo) -> void:
	leben = LEBEN; _mal = 0; _los(Z.AN); p.schwimm.wand = self; Sfx.at("magnet", mitte(), 2); Game.cam.shake(0.15); Game.buzz(60, 0.7); Game.level.merk_text("schrubb_an"); Game.hud.boss(true, LEBEN, "SCHRUBB", LEBEN); Sfx.music("boss", 0.6)
	_kc = flach(p).lerp(o, 0.4); _kd = 22.0; _kk = 0.0; var c := Game.cam.global_transform; _kv = c.origin; _kl = c.origin - c.basis.z * 12.0; Game.cam.fest = _kamera; for q in naepfe: q.zeig(true); q.seif(false)
## Blick von innen auf die Scheibe, beide immer im Bild
func _kamera() -> Array:
	var dt := get_process_delta_time(); var n := flach(Game.player); var d := (n - o).abs(); _kk = minf(1.0, _kk + dt / 1.0); var c := n.lerp(o, 0.42); c = c.clamp(n - Vector2(7.5, 4.0), n + Vector2(7.5, 4.0)); _kc = _kc.lerp(c, 1.0 - exp(-dt * 3.6))
	_kd = lerpf(_kd, clampf(9.5 + maxf(d.x * 0.56, d.y * 0.95), 13.5, 21.0), 1.0 - exp(-dt * 1.8)); var e := smoothstep(0.0, 1.0, _kk); return [_kv.lerp(to_global(Vector3(_kc.x, _kc.y + 1.2, _kd)), e), _kl.lerp(to_global(Vector3(_kc.x, _kc.y, 0)), e), 50.0]
func _strahl(w: float) -> void:
	var la := 0.0; while la < 46.0 and absf(o.x + _richt.x * la) < HB.x and absf(o.y + _richt.y * la) < HB.y: la += 0.5
	_pfeil.visible = true; _pfeil.scale = Vector3(la, 2.3, 1); _pfeil.position = Vector3(o.x + _richt.x * la * 0.5, o.y + _richt.y * la * 0.5, 0.30); _pfeil.rotation.z = _richt.angle(); (_pfeil.material_override as StandardMaterial3D).albedo_color.a = 0.14 + 0.26 * clampf(_t / w, 0.0, 1.0)
func _sausen(dt: float) -> void:
	o += _v * dt; _wisch(0.06); _quietsch(1.6)
	for q in naepfe:
		if not q.da or q.o.distance_to(o) > 1.75: continue
		if q.schaum.visible:
			if not _nass: _nass = true; Sfx.at("quietsch", mitte(), 2, 0.0, 1.5); Fx.burst("blubber", mitte(), 2.0); Game.level.merk_text("schrubb_seife")
			continue
		_an = q; o = q.o; _v = Vector2.ZERO; _los(Z.FEST); Sfx.at("plopp", mitte(), 4, 0.0, 0.6); Sfx.at("gummi", mitte(), 0); Game.cam.shake(0.35); Game.buzz(80, 0.9); Fx.ring(mitte(), 3.0, 0.4, Color(0.8, 1.0, 1.0)); Game.level.merk_text("schrubb_fest"); return
	if absf(o.x) > HB.x - 1.6 or absf(o.y) > HB.y - 1.4:
		o = o.clamp(-HB + Vector2(1.6, 1.4), HB - Vector2(1.6, 1.4)); Sfx.at("klopf", mitte(), 0, 0.05, 0.6); Game.cam.shake(0.12); _v = Vector2.ZERO
		if leben < LEBEN: _spritz(3 if leben == 3 else 5)
		if _mal >= mini(3, LEBEN + 1 - leben): _mal = 0; if naepfe.filter(func(q: Napf) -> bool: return q.da).size() < 2: for q in naepfe: q.zeig(true)
		_los(Z.LAUERN)
func _spritz(k: int) -> void:
	var d := (flach(Game.player) - o).normalized(); Sfx.at("blubb", mitte(), -2, 0.1, 0.8); for i in k: _blase(d.rotated((i - (k - 1) * 0.5) * 0.42) * (5.2 + 0.4 * (LEBEN - leben)))
## Haengt er fest, spuckt er vor Wut einen ganzen Kranz: hindurch kommt man nur mit einer Drehung oder mit Geduld
func _kranz(k: int) -> void: Sfx.at("blubb", mitte(), 2, 0.1, 0.6); Sfx.at("roar", mitte(), -6, 0.05, 1.5); var a := randf() * TAU; for i in k: _blase(Vector2.from_angle(a + TAU * i / k) * 4.4)
func _blase(v: Vector2) -> void:
	var b := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.62; s.height = 1.24; b.mesh = s; b.material_override = load("res://assets/materials/a_seifenblase.tres"); add_child(b); b.position = Vector3(o.x, o.y, 1.4); _blasen.append([b, o + v * 0.25, v, 0.0])
func _fliegen(dt: float, p: Nilo, n: Vector2) -> void:
	for b: Array in _blasen.duplicate():
		b[3] += dt; b[1] += b[2] * dt; var m := b[0] as MeshInstance3D; m.position = Vector3(b[1].x, b[1].y + 0.12 * sin(b[3] * 5.0), 1.4); m.scale = Vector3.ONE * minf(1.0, 0.3 + b[3] * 2.5); var nah: float = (b[1] as Vector2).distance_to(n); var weg: bool = b[3] > 4.5 or not laeuft() or absf(b[1].x) > HB.x + 1.0 or absf(b[1].y) > HB.y + 1.0
		if nah < 0.62 + Schwimmen.DREH_R * 0.8 and p.schwimm.dreht(): weg = true
		elif nah < 0.98 and Game.state == Game.State.PLAY: weg = true; p.hurt(m.global_position, 7.0)
		if weg: _blasen.erase(b); Fx.burst("blubber", m.global_position, 1.0); Sfx.at("blubb", m.global_position, -6, 0.2, 1.3); m.queue_free()
func _treffer(p: Nilo, ab: Vector2) -> void:
	leben -= 1; Game.hud.boss(true, leben, "SCHRUBB", LEBEN); Fx.hitstop(0.09); Game.cam.shake(0.5); Game.buzz(140, 1.0); Sfx.at("slam", mitte(), 0); Sfx.at("gummi", mitte(), 2, 0.0, 0.6); Fx.burst("stuff", mitte(), 1.4); Fx.burst("blubber", mitte(), 2.4); var d := ab.normalized(); p.velocity = global_basis * Vector3(d.x, d.y, 0) * 11.0; p.schwimm._stoss = 0.0; p.inv = maxf(p.inv, 0.8)
	_an.zeig(false); _an = null; _v = -d * 13.0; _los(Z.TREFF); if leben <= 0: _sieg(); return
	Game.level.merk_text("schrubb_treffer", leben); for q in naepfe: q.zeig(true); q.seife = 0.0
func _sieg() -> void:
	z = Z.FERTIG; _t = 0.0; Game.player.schwimm.wand = null; Game.hud.boss(false, 0); Sfx.music(Game.level.lied, 1.2); Sfx.at("win", mitte(), 0) if false else Sfx.at("richtig", mitte(), 2); for q in naepfe: q.zeig(false)
	_dr.rotation.z = wrapf(_dr.rotation.z, -PI, PI); Fx.burst("konfetti", mitte(), 1.6); Game.level.merk_text("schrubb_matt"); create_tween().tween_method(_putz, 0.0, 1.0, 1.6); await get_tree().create_timer(1.9, false).timeout; _kamera_los(); if not Game.geloest("schrubb"): Game.level.fertig("schrubb")
## Ein letzter Schwung von links nach rechts, und die ganze Scheibe ist blank
func _putz(k: float) -> void: _bild.fill_rect(Rect2i(0, 0, int(_bild.get_width() * k), _bild.get_height()), Color.WHITE); _tex.update(_bild)
func _kamera_los() -> void:
	if Game.cam.fest == Callable(self, "_kamera"): Game.cam.fest = Callable(); Game.cam.snap(global_rotation.y); Game.cam.pitch = -0.22
func _vorbei(sagen: bool) -> void:
	z = Z.WILD; _t = 0.0; _an = null; _pfeil.visible = false; _v = Vector2.ZERO; Game.hud.boss(false, 0); Sfx.music(Game.level.lied, 1.2); Game.player.schwimm.wand = null; for q in naepfe: q.zeig(true); q.seif(false)
	_kamera_los(); if sagen: Game.level.merk_text("schrubb_weg")
