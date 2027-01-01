class_name Hauklotz
extends CharacterBody3D
## Hauklotz, der Hummer im Schlosshof. Vorn und oben nur Panzer. Haut er mit der Schere zu und Nilo ist nicht mehr da, steckt sie im Boden fest;
## dann schnell dahinter und mit dem Schwimmstoss in den weichen Schwanz. Drei Treffer. Mit jedem Treffer kann er mehr: Schwanzschlag rueckwaerts, Wirbel, Blasen nach oben.
enum Z { SCHLAF, DROH, LAUF, HAU, FEST, RUECK_AN, RUECK, DREH_AN, DREH, SPUCK, TREFFER, MATT }
const HALB := Vector2(14.5, 11.5)         ## halber Hof, darin bleibt er
const R := 1.5
@export var halb := HALB
var z := Z.SCHLAF
var leben := 3
var _m: Node3D
var _a: AnimationPlayer
var _cur := ""
var _t := 0.0
var _yaw := 0.0
var heim := Vector3.ZERO
var _links := true
var _ziel := Vector3.ZERO
var _plan: Array = []                  ## was er sich fuer diese Runde vorgenommen hat; der grosse Hieb am Ende bleibt stecken
var _richt := Vector3.ZERO
var _kreis: MeshInstance3D
var _oben := 0.0
var _hau_r := 0
var _blasen: Array = []                ## [Netz, Richtung, Zeit]
var _wirbel := 0.0
var _gross := false
func _ready() -> void:
	collision_layer = 1 | 4; collision_mask = 1; add_to_group("hittable"); add_to_group("glatt"); add_to_group("laeuft"); add_to_group("duenn"); set_meta("dash_r", 2.4); heim = global_position; _yaw = rotation.y; rotation = Vector3.ZERO; _m = Ent.glb("hauklotz"); add_child(_m); _m.rotation.y = _yaw; _a = _m.find_child("AnimationPlayer", true, false)
	var s := SphereShape3D.new(); s.radius = 1.25; var c := CollisionShape3D.new(); c.shape = s; c.position.y = 1.3; add_child(c)
	_kreis = MeshInstance3D.new(); var q := TorusMesh.new(); q.inner_radius = 1.45; q.outer_radius = 1.65; q.rings = 40; q.ring_segments = 8; _kreis.mesh = q; _kreis.scale.y = 0.25; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(1.0, 0.25, 0.15, 0.85); mt.emission_enabled = true; mt.emission = Color(1.0, 0.2, 0.1); mt.emission_energy_multiplier = 1.6; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _kreis.material_override = mt; _kreis.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _kreis.top_level = true; _kreis.visible = false; add_child(_kreis)
	_spiel("idle"); if Game.geloest("hauklotz"): _matt(true)
func laeuft() -> bool: return z != Z.SCHLAF and z != Z.MATT
func _spiel(n: String, tempo := 1.0, neu := false) -> void: if _cur != n or neu: _cur = n; _a.play(n, 0.12, tempo); if neu: _a.seek(0.0, true)
func vorn() -> Vector3: return Vector3(sin(_yaw), 0, cos(_yaw))
func schwanz() -> Vector3: return global_position - vorn() * 2.3 + Vector3.UP * 0.95
func mitte() -> Vector3: return global_position + Vector3.UP * 1.2 - vorn() * 0.7
func _los(n: Z) -> void: z = n; _t = 0.0
func _dreh(dt: float, nach: Vector3, schnell: float) -> void: var d := nach - global_position; _yaw = lerp_angle(_yaw, atan2(d.x, d.z), 1.0 - exp(-dt * schnell)); _m.rotation.y = _yaw
func _im_hof(p: Vector3, k := 1.0) -> bool: var d := p - heim; return absf(d.x) < halb.x + 2.5 * k and absf(d.z) < halb.y + 2.5 * k and d.y > -2.0 and d.y < 13.0
func hit(art: String, by: Node3D) -> void:
	if z == Z.MATT or z == Z.TREFFER or Game.state != Game.State.PLAY: return
	var p := by as Nilo; if p == null: p = Game.player
	var q := p.schwimm.mitte(); var hinten := (q - global_position).normalized().dot(vorn()) < -0.15
	if z == Z.FEST and art == "dash" and p.schwimm.schnell() and hinten and q.distance_to(schwanz()) < 2.3: _autsch(p)
	else:
		if z == Z.FEST and art == "dash" and (q - global_position).normalized().dot(vorn()) < 0.25: return      # seitlich gestreift: weiter nach hinten, der Stoss laeuft noch
		if art != "dash" or q.distance_to(mitte()) < 2.9: Sfx.at("kegel", global_position, -4, 0.05, 0.7); Fx.burst("spark", (q + mitte()) * 0.5, 0.6)
		if z == Z.FEST and not hinten: Game.level.merk_text("hauklotz_vorn")
		if art == "dash" and q.distance_to(mitte()) < 2.9: p.velocity = (q - mitte()).normalized() * 9.0; p.schwimm._stoss = 0.0
func _autsch(p: Nilo) -> void:
	leben -= 1; _kreis.visible = false; Game.hud.boss(true, leben, "HAUKLOTZ"); Fx.hitstop(0.09); Game.cam.shake(0.5); Game.buzz(160, 1.0); Sfx.at("slam", global_position, 0); Sfx.at("krabbel", global_position, 0, 0.0, 0.6); Fx.burst("stuff", schwanz(), 1.8); Fx.burst("blubber", schwanz(), 2.5); p.velocity = -vorn() * 8.0 + Vector3.UP * 5.0; p.schwimm._stoss = 0.0; p.inv = maxf(p.inv, 1.2)
	_spiel("treffer", 1.0, true); _plan.clear(); _los(Z.TREFFER)
	if leben <= 0: _ende()
func _ende() -> void:
	z = Z.MATT; Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music(Game.level.lied, 1.2); _spiel("treffer", 0.7, true); await get_tree().create_timer(0.9, false).timeout; _matt(false); Game.level.merk_text("hauklotz_matt"); Game.level.fertig("hauklotz")
## Besiegt sitzt er friedlich in der Ecke
func _matt(sofort: bool) -> void:
	z = Z.MATT; remove_from_group("hittable"); _spiel("matt"); _kreis.visible = false; for b in _blasen: (b[0] as Node3D).queue_free()
	_blasen.clear(); if sofort: global_position = heim + Vector3(-9.0, 0, -5.5); _yaw = 0.6; _m.rotation.y = _yaw
func _zurueck() -> void:
	z = Z.SCHLAF; leben = 3; _plan.clear(); _gross = false; _kreis.visible = false; Game.cam.boss_focus = null; Game.hud.boss(false, 0); Sfx.music(Game.level.lied, 1.2); _spiel("idle"); for b in _blasen: (b[0] as Node3D).queue_free()
	_blasen.clear()
func _kreis_an(o: Vector3, r: float) -> void: _kreis.visible = true; _kreis.global_position = Vector3(o.x, global_position.y + 0.10, o.z); _kreis.scale = Vector3(r / 1.55, 0.25, r / 1.55)
func _nahe(p: Nilo, o: Vector3, r: float) -> bool: return not p._dead and p.schwimm.mitte().distance_to(o) < r + 0.34
func _waehle(p: Nilo) -> void:
	var d := p.schwimm.mitte() - global_position
	if _oben > 1.6: _oben = 0.0; _los(Z.SPUCK); _spiel("droh", 1.0, true); return
	if _plan.is_empty(): _plan = [["dreh", "rueck", "hieb", "gross"], ["rueck", "hieb", "gross"], ["hieb", "hieb", "gross"]][leben - 1].duplicate()
	var was: String = _plan.pop_front()
	if was == "rueck": _los(Z.RUECK_AN); _spiel("droh", 1.2, true); return
	if was == "dreh": _los(Z.DREH_AN); _spiel("droh", 1.3, true); return
	_gross = was == "gross"; _links = Vector3(cos(_yaw), 0, -sin(_yaw)).dot(d) > 0.0; _los(Z.HAU); _spiel("hau_l" if _links else "hau_r", _takt(), true); Sfx.at("krabbel", global_position, -3, 0.05, 0.8 if not _gross else 0.55)
	if _gross: Sfx.at("roar", global_position, -11, 0.0, 1.7)
func _takt() -> float: return [1.45, 1.30, 1.15][leben - 1] if not _gross else 0.85
func _physics_process(dt: float) -> void:
	_blase(dt); var p := Game.player; if p == null or Game.state != Game.State.PLAY or z == Z.MATT: return
	var q := p.schwimm.mitte(); var d := q - global_position; var fl := Vector2(d.x, d.z).length(); _t += dt; var v := Vector3.ZERO
	if z == Z.SCHLAF:
		if _im_hof(p.global_position, -0.6) and d.y < 8.0 and not p._dead: _los(Z.DROH); _spiel("droh", 0.9, true); Sfx.at("roar", global_position, -5, 0.0, 1.5); Game.cam.boss_focus = self; Game.hud.boss(true, leben, "HAUKLOTZ"); Sfx.music("boss2", 0.5); Game.level.merk_text("hauklotz_los")
		return
	if p._dead or not _im_hof(p.global_position): _zurueck(); return
	_oben = _oben + dt if d.y > 4.0 and z == Z.LAUF else (_oben if d.y > 4.0 else 0.0)
	match z:
		Z.DROH: _dreh(dt, q, 5.0); if _t > 1.1: _los(Z.LAUF)
		Z.LAUF:
			_dreh(dt, q, [5.5, 4.5, 3.8][leben - 1]); _spiel("walk", 1.25); var ab := fl - 3.0; var ziel: Vector3 = vorn() * signf(ab) * ([5.4, 4.6, 4.0][leben - 1] if absf(ab) > 0.4 else 0.0); v = ziel + Vector3(cos(_yaw), 0, -sin(_yaw)) * sin(_t * 2.3) * 1.6
			if _t > [0.35, 0.55, 0.75][leben - 1] and (fl < 3.9 or _t > 2.6 or _oben > 1.6): _waehle(p)
		Z.HAU:
			var ts: float = 0.73 / _takt(); var kr := 2.5 if _gross else 1.7
			if _t < ts * 0.62: _dreh(dt, q, 7.0); var s := Vector3(cos(_yaw), 0, -sin(_yaw)); _ziel = global_position + vorn() * clampf(fl, 2.6, 4.2) + s * (1.1 if _links else -1.1); _kreis_an(_ziel, kr); v = vorn() * (2.5 if fl > 3.4 else 0.0)
			elif _t < ts: pass
			else:
				_kreis.visible = false; Game.cam.shake(0.3); Sfx.at("slam", _ziel, -3, 0.05); Fx.ring(_ziel + Vector3.UP * 0.1, 3.0, 0.5); Fx.burst("dust", _ziel, 1.6); Fx.burst("blubber", _ziel, 1.5)
				var o := Vector3(q.x - _ziel.x, 0, q.z - _ziel.z).length(); if o < kr + 0.2 and q.y - global_position.y < 2.6: p.hurt(_ziel, 9.0); _los(Z.LAUF); _plan = ["hieb", "gross"]      # getroffen: dann steckt auch nichts fest
				elif not _gross: _los(Z.LAUF); _t = 0.25                                  # kleiner Hieb: gleich kommt der naechste
				else: _los(Z.FEST); _spiel("fest_l" if _links else "fest_r", 1.0, true); if leben == 3: Game.level.merk_text("hauklotz_fest")
		Z.FEST:
			if p.schwimm.schnell() and q.distance_to(schwanz()) < 1.6 and (q - global_position).normalized().dot(vorn()) < -0.15: _autsch(p); return
			if _t > [1.7, 2.0, 2.5][leben - 1]: _los(Z.LAUF); Sfx.at("plopp", global_position, -3, 0.0, 0.7)
		Z.RUECK_AN:                                                           # dreht den Ruecken hin, dann schlaegt der Schwanz ihn rueckwaerts durch den Hof
			_dreh(dt, global_position - (q - global_position), 8.0); if _t > 0.75: _richt = -vorn(); _los(Z.RUECK); _spiel("rueck", 1.4); Sfx.at("stoss", global_position, 2, 0.0, 0.7)
		Z.RUECK:
			v = _richt * lerpf(19.0, 6.0, _t / 1.0); if Engine.get_physics_frames() % 5 == 0: Fx.burst("blubber", schwanz(), 1.0)
			if _nahe(p, schwanz(), 1.25) or _nahe(p, global_position + Vector3.UP * 1.3, 1.45): p.hurt(global_position, 11.0)
			if _t > 1.0 or is_on_wall() and _t > 0.15: if is_on_wall(): Game.cam.shake(0.35); Sfx.at("slam", global_position, -4)
			if _t > 1.0 or is_on_wall() and _t > 0.15: _los(Z.LAUF)
		Z.DREH_AN: _spiel("droh", 1.3); _kreis_an(global_position, 4.2); if _t > 0.85: _kreis.visible = false; _los(Z.DREH); _spiel("dreh", 1.5); _wirbel = 0.0
		Z.DREH:
			_wirbel += dt * 11.0; _m.rotation.y = _yaw + _wirbel; var zu := Vector3(d.x, 0, d.z).normalized(); _richt = _richt.lerp(zu, 1.0 - exp(-dt * 1.3)); v = _richt * 6.6; if Engine.get_physics_frames() % 7 == 0: Fx.burst("blubber", global_position + Vector3(cos(_wirbel), 0.4, sin(_wirbel)) * 2.6, 0.8)
			if fl < 3.0 and absf(d.y - 1.4) < 1.7 and not p._dead: p.hurt(global_position, 11.0)
			if _t > 3.0: _los(Z.LAUF); _yaw = wrapf(_yaw + _wirbel, -PI, PI)
		Z.SPUCK:
			_dreh(dt, q, 6.0); if _t > 0.6 and _hau_r == 0: _hau_r = 1; _spuck(q)
			if _t > 0.9 and _hau_r == 1: _hau_r = 2; _spuck(q + p.velocity * 0.35)
			if _t > 1.2 and _hau_r == 2: _hau_r = 3; _spuck(q + p.velocity * 0.7)
			if _t > 1.7: _hau_r = 0; _los(Z.LAUF)
		Z.TREFFER: if _t > 1.0: _los(Z.LAUF); Game.level.merk_text("hauklotz_wut", leben)
	if z in [Z.LAUF, Z.HAU, Z.DROH] and _nahe(p, global_position + Vector3.UP * 1.25, 1.15): p.hurt(global_position, 8.0)
	velocity = velocity.lerp(Vector3(v.x, 0, v.z), 1.0 - exp(-dt * (30.0 if z == Z.RUECK else 9.0))) + Vector3.DOWN * 0.0; velocity.y = -4.0 if not is_on_floor() else 0.0; move_and_slide()
	var o2 := global_position - heim; global_position.x = heim.x + clampf(o2.x, -halb.x + 2.4, halb.x - 2.4); global_position.z = heim.z + clampf(o2.z, -halb.y + 2.4, halb.y - 2.4)
## Wer oben haengen bleibt, bekommt Blasen nachgeschossen: sie tragen ihn nicht, sie schubsen
func _spuck(nach: Vector3) -> void:
	var b := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.55; s.height = 1.1; b.mesh = s; b.material_override = load("res://assets/materials/a_seifenblase.tres"); b.top_level = true; add_child(b); b.global_position = global_position + Vector3.UP * 2.2 + vorn() * 1.6; _blasen.append([b, (nach - b.global_position).normalized(), 0.0]); Sfx.at("plopp", b.global_position, 0, 0.1, 0.8)
func _blase(dt: float) -> void:
	for i in range(_blasen.size() - 1, -1, -1):
		var b: Array = _blasen[i]; var n: Node3D = b[0]; n.global_position += (b[1] as Vector3) * 12.0 * dt; b[2] += dt; var p := Game.player; var treff := p != null and not p._dead and Game.state == Game.State.PLAY and p.schwimm.mitte().distance_to(n.global_position) < 0.95
		if treff: p.hurt(n.global_position, 8.0)
		if treff or b[2] > 2.2: Fx.burst("blasen", n.global_position, 1.0); n.queue_free(); _blasen.remove_at(i)
