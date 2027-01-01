class_name Rodelbahn
extends Node3D
## Kissenrennen: 480 Meter Satinbahn vom Himmelbett hinunter zum Kissenufer, gegen Kuno Wecker. Lenken, huepfen, durch die Ringe;
## drei Luecken halten nur bei Nacht, eine nur bei Tag. Wer zu Fuss auf die Bahn steigt, rutscht weg.
@export var daten := "res://level/rodel.json"
@export var gruppe := "rodel"
@export var landung := Vector3.ZERO        ## oben auf dem Landekissen
@export var aus := Vector3.ZERO            ## hier steigt Nilo ab
@export var kuno_unten := Vector3.ZERO
@export var lift := Vector3.ZERO           ## Wolke, die wieder hinaufbringt
@export var oben := Vector3.ZERO           ## Platz auf dem Podest
const V0 := 12.4
const KUNO_V := 12.75
const MEISTER := 35.0                      ## Kunos Bestzeit in Sekunden
const HALB := 2.25
const SITZ := 0.33
const START := 2.6
const G := 21.0
const HOPP := 7.7
## [Strecke in Metern, Art, seitlich, Hoehe oder Takt]. Ringe zaehlen 0 = auf der Bahn, 1.5 = nur im Sprung
const PLAN := [
	[20.0, "ring", 0.0, 0.0], [33.0, "ring", -1.3, 0.0], [45.0, "schaf", 1.0], [53.0, "ring", 1.3, 0.0], [64.0, "garn", 0.0, 0.0], [76.0, "schafe", 0.0], [76.5, "ring", 0.0, 1.5], [90.0, "wut", -1.1, 0.0], [95.0, "wut", 1.1, 0.5], [104.0, "ring", -1.4, 0.0], [113.0, "wand", -1], [124.0, "ring", 1.4, 0.0], [133.0, "garn", 0.0, 1.5], [142.0, "ring", 0.0, 0.0],
	[159.5, "ring", 0.0, 0.0], [178.0, "schaf", -0.2], [184.0, "ring", -1.5, 0.0], [193.0, "wand", 1], [203.0, "garn", 0.0, 0.0], [207.0, "garn", 0.0, 3.1], [214.0, "ring", 1.0, 0.0], [231.5, "ring", -0.8, 0.0], [261.5, "ring", 0.8, 0.0],
	[281.0, "schafe", 0.0], [281.5, "ring", -0.6, 1.5], [293.0, "wut", 0.0, 0.0], [299.0, "wand", -1], [306.0, "wand", 1], [314.0, "ring", -1.4, 0.0], [323.0, "garn", 0.0, 0.0], [327.0, "garn", 0.0, 2.0], [331.0, "garn", 0.0, 4.0], [342.0, "ring", 1.5, 0.0], [352.0, "schafe", 0.0], [360.0, "schafe", 0.0], [368.0, "wut", -1.2, 0.0], [368.0, "wut", 1.2, 0.5], [377.0, "ring", 0.0, 0.0],
	[394.5, "ring", 0.0, 1.5], [411.0, "wand", 1], [416.0, "schaf", -1.2], [422.0, "ring", -1.5, 0.0], [430.0, "garn", 0.0, 0.0], [432.5, "wut", 0.0, 0.3], [440.0, "schafe", 0.0], [440.5, "ring", 0.0, 1.5], [451.0, "ring", 0.0, 0.0]]
## Nilos Lied, Ton fuer Ton bei jedem Ring (Halbtoene ueber a')
const LIED := [5, 7, 9, 7, 5, 4, 5, 9, 12, 10, 10, 9, 10, 12, 7, 9, 10, 9]
enum Z { WARTET, ZAEHLT, FAHRT, FLUG, UNTEN, WEG }
class Ding:
	var art := ""; var s := 0.0; var x := 0.0; var h := 0.0; var takt := 0.0; var m: Node3D; var aus := 0.0; var da := 0.0; var spiel: AnimationPlayer
var z := Z.WARTET
var s := START
var v := 0.0
var x := -1.15
var h := 0.0
var zeit := 0.0
var ringe := 0
var kuno_s := START
var kuno_zeit := 0.0
var bestzeit := 0.0
var stuerze := 0
var _c := Curve3D.new()
var _neig := PackedFloat32Array()
var _ds := 1.5
var _luecken: Array = []
var _l := 0.0
var _vx := 0.0
var _vh := 0.0
var _schub := 0.0
var _dreh := 0.0
var _nick := 0.0
var _rollt := 0.0
var _buf := 0.0
var _t := 0.0
var _uhr := 0.0
var _s_alt := START
var _x_alt := 0.0
var _h_alt := 0.0
var _fall := false
var _zu := false
var _ort := Vector3.INF                    ## hier hat die Bahn Nilo zuletzt hingesetzt
var _alt := ""
var _k: Node3D
var _kk: Node3D
var _kn: Node3D
var _kspiel: AnimationPlayer
var _kx := 1.15
var _kh := 0.0
var _kflug := -1.0
var _volk: Volk
var _volk_ort := Transform3D()
var _dinge: Array[Ding] = []
var _ton: AudioStreamPlayer
var _wolke: Node3D
var _auf := 0.0
var _kam := 0.0
var _gefallen := 0.0

func _ready() -> void:
	add_to_group("rodelbahn"); var q: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(daten)); _c.bake_interval = 0.3; for a: Array in q.bahn: _c.add_point(Vector3(a[0], a[1], a[2])); _neig.append(a[3])
	_luecken = q.luecken; _l = _c.get_baked_length(); _ds = _l / (_neig.size() - 1)
	for i in 6: var b := Ent.glb("rodel%d" % i); add_child(b); for k: Node in b.find_children("*", "StaticBody3D", true, false): k.add_to_group("fluechtig"); k.add_to_group("glatt")
	for i in _luecken.size():
		var t := Ent.glb("rodelstueck%d" % i); add_child(t); add_child(Ent.glb("rodelnaht%d" % i)); for k: Node in t.find_children("*", "StaticBody3D", true, false): k.free()
	for a: Array in PLAN:
		if a[1] == "schafe": for k in 3: _ding(a[0] + 0.35 * (k % 2), "schaf", -1.5 + 1.5 * k, 0.0)
		elif a[1] == "wand": for k in 2: _ding(a[0], "wand", float(a[2]) * (0.55 + 1.35 * k), 0.0)
		else: _ding(a[0], a[1], a[2], a[3] if a.size() > 3 else 0.0)
	_k = Ent.glb("rodelkissen"); _kk = Ent.glb("rodelkissen1"); _kn = Ent.glb("volk21"); add_child(_k); add_child(_kk); _kk.add_child(_kn); _kn.position = Vector3(0, 0.30, 0); _kn.visible = false; _kspiel = _kn.find_child("AnimationPlayer", true, false)
	_ton = AudioStreamPlayer.new(); _ton.stream = (load("res://assets/audio/rodeln.ogg") as AudioStreamOggVorbis).duplicate(); (_ton.stream as AudioStreamOggVorbis).loop = true; _ton.volume_db = -60.0; add_child(_ton)
	_wolke = Node3D.new(); add_child(_wolke); _wolke.add_child(Ent.glb("rodelwolke")); var wk := Ent.glb("rodelkissen1"); wk.position.y = 0.62; _wolke.add_child(wk); var wb := StaticBody3D.new(); wb.add_to_group("glatt"); _wolke.add_child(wb); Ent.cyl(wb, 1.0, 0.95, 0.475); _wolke.global_position = lift; _wolken(Game.flags.has("rodel_unten")); _stelle()
func _wolken(da: bool) -> void:
	_wolke.visible = da; for c: Node in _wolke.find_children("*", "CollisionShape3D", true, false): (c as CollisionShape3D).set_deferred("disabled", not da)
func _ding(wo: float, art: String, quer: float, mehr: float) -> void:
	var d := Ding.new(); d.art = art; d.s = wo; d.x = quer; add_child(Node3D.new()); d.m = get_child(get_child_count() - 1)
	match art:
		"ring": d.h = mehr; d.m.add_child(Ent.glb("traumring")); d.m.get_child(0).position.y = 1.05; d.m.get_child(0).scale = Vector3.ONE * 0.72
		"schaf": var m := Ent.glb("schaf" if int(wo + quer * 2.0) % 3 else "schaf_schwarz"); d.m.add_child(m); m.rotation.y = PI + quer * 0.5; d.spiel = m.find_child("AnimationPlayer", true, false); d.spiel.play("schlaf"); d.spiel.seek(fmod(wo, 2.0))
		"garn": d.takt = mehr; var m := Ent.glb("garnrolle%d" % (int(wo) % 3)); var r := Node3D.new(); d.m.add_child(r); r.add_child(m); m.rotation.x = PI * 0.5; m.scale = Vector3.ONE * 0.58; m.position.z = -0.58
		"wut": d.takt = mehr; var m := Ent.glb("wutkissen"); d.m.add_child(m); m.rotation.y = PI; m.scale = Vector3.ONE * 1.1; d.spiel = m.find_child("AnimationPlayer", true, false); d.spiel.play("chase")
		"wand": var m := Ent.glb("bettkissen%d" % (int(wo + quer) % 3)); d.m.add_child(m); m.scale = Vector3(0.52, 0.62, 0.74); m.rotation = Vector3(PI * 0.5, 0, 0); m.position.y = 0.88
	_dinge.append(d)

# ---------------------------------------------------------------- Die Bahn
func lang() -> float: return _l
func ort(a: float) -> Vector3:
	if a < 0.0: return _c.sample_baked(0.0) + richt(0.0) * a
	if a > _l: return _c.sample_baked(_l) + richt(_l) * (a - _l)
	return _c.sample_baked(a)
func richt(a: float) -> Vector3: var e := clampf(a, 0.9, _l - 0.9); return (_c.sample_baked(e + 0.9) - _c.sample_baked(e - 0.9)).normalized()
func neigung(a: float) -> float: var i := clampf(a / _ds, 0.0, _neig.size() - 1.001); return lerpf(_neig[int(i)], _neig[int(i) + 1], i - int(i))
## Kruemmung, + = Rechtskurve
func kurve(a: float) -> float: var p := richt(a - 1.6); var q := richt(a + 1.6); return p.cross(q).dot(Vector3.DOWN) / 3.2
## Querschnitt der Wanne: so hoch liegt sie neben der Mitte
static func wanne(q: float) -> float:
	var a := absf(q); var st := [[0.0, 0.0], [1.0, 0.02], [1.9, 0.18], [2.55, 0.62], [2.8, 1.1]]; for i in 4: if a <= float(st[i + 1][0]): return lerpf(st[i][1], st[i + 1][1], (a - float(st[i][0])) / (float(st[i + 1][0]) - float(st[i][0])))
	return 1.1
## Achsen an einer Stelle: x = rechts, y = oben, z = Fahrtrichtung mal -1
func achsen(a: float) -> Basis: var t := richt(a); var r := t.cross(Vector3.UP).normalized(); var u := r.cross(t); var w := neigung(a); return Basis(r * cos(w) - u * sin(w), u * cos(w) + r * sin(w), -t)
func punkt(a: float, quer: float, hoch := 0.0) -> Vector3: var b := achsen(a); return ort(a) + b.x * quer + b.y * (wanne(quer) + hoch)
func luecke(a: float) -> int:
	for i in _luecken.size(): if a > float(_luecken[i][0]) and a < float(_luecken[i][1]): return i
	return -1
## Traegt das Stueck in dieser Luecke gerade?
func fest(i: int) -> bool: return i < 0 or (Nacht.r > 1.5 if _luecken[i][2] == "nacht" else Nacht.r < 1.5)

# ---------------------------------------------------------------- Ablauf
func _stelle() -> void:
	_setz(_k, START, -1.15, 0.0, 0.0, 0.0); _setz(_kk, START, 1.15, 0.0, 0.0, 0.0); for d in _dinge: d.aus = 0.0; d.m.visible = true; d.m.scale = Vector3.ONE; _leg(d)
func _setz(n: Node3D, a: float, quer: float, hoch: float, dreh: float, kipp: float) -> void:
	var b := achsen(a); var st := clampf((wanne(quer + 0.3) - wanne(quer - 0.3)) / 0.6, -0.9, 0.9) * (1.0 if hoch < 0.2 else 0.3); n.global_transform = Transform3D(Basis(-b.x, b.y, -b.z) * Basis(Vector3.UP, dreh) * Basis(Vector3.BACK, -st * 0.8 + kipp), punkt(a, quer, maxf(hoch, 0.0)) + b.y * minf(hoch, 0.0))
## Wo ein Hindernis gerade ist: Querlage und Hoehe ueber der Bahn
func lage(d: Ding, t: float) -> Vector2:
	if d.art == "garn": return Vector2(1.55 * sin(t * 1.9 + d.takt), 0.0)
	if d.art == "wut": var k := fmod(t / 1.25 + d.takt, 1.0); return Vector2(d.x, 0.0 if k < 0.35 else 2.7 * 4.0 * ((k - 0.35) / 0.65) * (1.0 - (k - 0.35) / 0.65))
	return Vector2(d.x, d.h)
func _leg(d: Ding) -> void:
	var w := lage(d, _uhr); var b := achsen(d.s); d.m.global_transform = Transform3D(Basis(-b.x, b.y, -b.z).scaled_local(d.m.scale), punkt(d.s, w.x, w.y))
	if d.art == "garn": (d.m.get_child(0) as Node3D).position.y = 0.58; (d.m.get_child(0) as Node3D).rotation.z = w.x / 0.58
func _kuno() -> Volk:
	if _volk == null: for n: Node in get_tree().get_nodes_in_group("volk"): if (n as Volk).rolle == "kuno_rodel": _volk = n; _volk_ort = _volk.global_transform
	return _volk
func _kuno_da(da: bool, wo := Transform3D()) -> void:
	var k := _kuno(); if k == null: return
	k.visible = da; k.process_mode = Node.PROCESS_MODE_INHERIT if da else Node.PROCESS_MODE_DISABLED; for c: Node in k.find_children("*", "CollisionShape3D", true, false): (c as CollisionShape3D).set_deferred("disabled", not da)
	if da: k.global_transform = wo; k._heim = wo.basis.get_euler().y; k.reset_physics_interpolation()
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	var nah := p.global_position.distance_to(ort(s)) < 90.0 or z != Z.WARTET; if nah: _uhr += dt; _dinge_los(dt)
	match z:
		Z.WARTET, Z.UNTEN: _warte(dt, p)
		Z.ZAEHLT, Z.FAHRT:
			if p._dead or Game.state == Game.State.CUTSCENE or p.global_position.distance_to(_ort) > 1.2: abbruch(); return
			if z == Z.ZAEHLT: _zaehle(dt, p)
			elif not _zu: _fahre(dt, p)
		Z.FLUG: _fliege(dt, p)
	if z != Z.WARTET and z != Z.ZAEHLT: _kuno_los(dt)
func _dinge_los(dt: float) -> void:
	for d in _dinge:
		if d.art in ["garn", "wut"] and d.aus <= 0.0: _leg(d)
		elif d.art == "ring" and d.aus > 0.0: d.aus += dt; d.m.scale = Vector3.ONE * clampf(1.0 + d.aus * 2.2 if d.aus < 0.16 else 1.35 - (d.aus - 0.16) * 6.0, 0.01, 2.0); d.m.visible = d.m.scale.x > 0.02
		elif d.art != "ring" and d.aus > 0.0: d.aus += dt; d.m.global_position += (achsen(d.s).y * (7.0 - d.aus * 18.0) + richt(d.s) * 7.0) * dt; d.m.rotate_object_local(Vector3.RIGHT, dt * 9.0); d.m.visible = d.aus < 1.1
## Zu Fuss: auf dem Satin haelt sich keiner. Am Kissen: aufsitzen. Auf der Wolke: hinauf
func _warte(dt: float, p: Nilo) -> void:
	if p._dead or Game.state != Game.State.PLAY or p.st in [Nilo.S.LOCK, Nilo.S.LIFT]: _auf = 0.0; return
	if _wolke.visible:
		var d := p.global_position - _wolke.global_position; _auf = _auf + dt if Vector2(d.x, d.z).length() < 1.1 and d.y > 0.6 and d.y < 2.0 and p.is_on_floor() else 0.0; if _auf > 0.45: _hinauf(p); return
	if z == Z.UNTEN and p.global_position.distance_to(landung) > 70.0: _wieder_oben()
	if z == Z.WARTET and p.is_on_floor() and p.global_position.distance_to(_k.global_position + Vector3.UP * 0.3) < 1.05: _aufsitzen(p); return
	if p.global_position.y < 7.5 or p.global_position.y > 31.0: return
	var a := _c.get_closest_offset(p.global_position); if a < 7.0 or a > _l - 1.0: return
	var o := p.global_position - ort(a); if Vector2(o.x, o.z).length() < 2.9 and o.y > -0.6 and o.y < 3.0: p.sog = richt(a) * 13.0 * smoothstep(7.0, 10.0, a); if Engine.get_physics_frames() % 9 == 0 and p.is_on_floor(): Fx.burst("dust", p.global_position, 0.5)
func _wieder_oben() -> void: z = Z.WARTET; kuno_s = START; _kflug = -1.0; _kn.visible = false; _stelle(); _kuno_da(true, _volk_ort)
func _aufsitzen(p: Nilo) -> void:
	if not "schirm" in Game.aufsaetze:
		_t -= 1.0 / 60.0; if _t <= 0.0: _t = 4.0; Game.level.merk_text("rodel_schirm")
		return
	_kuno(); z = Z.ZAEHLT; _t = 0.0; zeit = 0.0; s = START; x = -1.15; h = 0.0; v = 0.0; _vx = 0.0; _vh = 0.0; _schub = 0.0; _dreh = 0.0; ringe = 0; stuerze = 0; kuno_s = START; kuno_zeit = 0.0; _kx = 1.15; _kflug = -1.0; _fall = false; _zu = false; _s_alt = s; _x_alt = x; _h_alt = 0.0; _kam = 0.0; _stelle()
	_alt = Game.aufsatz; Game.aufsatz = "schirm"; Game.changed.emit(); p.stage(punkt(START, x, SITZ), 0.0); p.act("rodel", 0.12); _kn.visible = true; _kspiel.play("klingel", 0.1); _kuno_da(false); _sitz(p); Game.cam.fest = _blick; Game.level.merk_text("rodel_los"); Sfx.play("rodel_hopp", -3)
func _sitz(p: Nilo) -> void:
	_setz(_k, s, x, h, _dreh, clampf(-_vx * 0.035, -0.22, 0.22)); _k.rotate_object_local(Vector3.RIGHT, _nick); var t := _k.global_transform; p.global_position = t * Vector3(0, SITZ, 0.16); _ort = p.global_position; var e := t.basis.get_euler(EULER_ORDER_YXZ); p.yaw = e.y; p.visual.rotation = Vector3(e.x, e.y, e.z)
func _zaehle(dt: float, p: Nilo) -> void:
	var war := _t; _t += dt; _sitz(p); var n := int(_t / 0.75); if n != int(war / 0.75) or war == 0.0: if n < 3: Sfx.play("tick", 0, 0.0, 0.9); Game.hud.rennen(str(3 - n), "")
	if _t < 2.25: return
	z = Z.FAHRT; v = 3.0; Sfx.play("glocke", -2); Game.hud.rennen("Los!", ""); _ton.volume_db = -30.0; _ton.play(); Game.buzz(60, 0.7); Fx.burst("daunen", p.global_position, 1.0); _kspiel.play("idle", 0.3)
func _fahre(dt: float, p: Nilo) -> void:
	if Game.state != Game.State.PLAY: return
	if Game.aufsatz != "schirm": Game.aufsatz = "schirm"; Game.changed.emit()
	if Game.frisch("gadget"):
		if p.schirm.offen or float(Game.kalt.get("schirm", 0.0)) <= 0.0: p.schirm.los()
		else: Sfx.play("leer", -9)
	_s_alt = s; _x_alt = x; _h_alt = h; zeit += dt; _buf = 0.14 if Game.frisch("jump") else maxf(0.0, _buf - dt); var ein := Game.move_input().x; var boden := h <= 0.0 and not _fall; var kr := kurve(s)
	# Tempo: Grundfahrt, Schwung aus den Ringen, zaehes Anfahren
	_schub = maxf(0.0, _schub - dt * 2.9); var soll := V0 + _schub; v = move_toward(v, soll, dt * (7.5 if v < soll else 6.0)); var ds := v * dt / maxf(0.75, 1.0 - kr * x); s += ds
	# Seitwaerts: lenken, Fliehkraft, Wanne zieht zur Mitte
	var steil := (wanne(x + 0.1) - wanne(x - 0.1)) / 0.2; _vx += (ein * 31.0 * (1.0 if boden else 0.55) - kr * v * v * 0.55 - (steil * 9.0 if boden else 0.0)) * dt; _vx *= exp(-dt * 4.3); x += _vx * dt
	if absf(x) > HALB: x = HALB * signf(x); if absf(_vx) > 3.4: v *= 0.90; Sfx.play("rodel_bums", -7); Fx.burst("stuff", p.global_position, 0.6); Game.buzz(25, 0.4); _vx *= -0.35
	# Hoch: huepfen, Luecken
	if boden and _buf > 0.0 and _dreh == 0.0: _buf = 0.0; _vh = HOPP; h = 0.001; boden = false; Sfx.play("rodel_hopp", -5); p.play("rodel_hoch", 0.08)
	if not boden or _fall:
		_vh -= G * dt; h += _vh * dt; var lo := luecke(s)
		if h <= 0.0 and not _fall:
			if fest(lo): h = 0.0; _vh = 0.0; Sfx.play("rodel_bums", -13, 0.08, 1.2); Fx.burst("dust", p.global_position, 0.7); p.play("rodel", 0.1)
			else: _stuerz(p)
	elif not fest(luecke(s)): _stuerz(p)
	if _fall and h < -7.0: _zurueck(p); return
	_nick = lerpf(_nick, clampf(-_vh * 0.035, -0.3, 0.45) if h > 0.0 or _fall else 0.0, 1.0 - exp(-dt * 9.0)); if _dreh != 0.0: _dreh = move_toward(_dreh, 0.0, dt * 11.0)
	if _gefallen > 0.0: _gefallen -= dt
	for d in _dinge: _triff(d, p)
	_sitz(p); p.visual.rotation.z += sin(_uhr * 31.0) * 0.012 * v / V0; _ton.volume_db = lerpf(_ton.volume_db, -40.0 if h > 0.05 else -15.0 + (v - V0) * 0.5, 1.0 - exp(-dt * 12.0)); _ton.pitch_scale = clampf(0.55 + v / V0 * 0.45, 0.5, 1.5)
	if h <= 0.0 and Engine.get_physics_frames() % 5 == 0: Fx.burst("dust", punkt(s - 0.9, x), 0.5 + _schub * 0.06)
	var vor := kuno_s - s; Game.hud.rennen(Traum.zeit_text(zeit), "Kuno ist %d Meter %s" % [maxi(1, roundi(absf(vor))), "vor dir" if vor > 0.0 else "hinter dir"] if kuno_zeit <= 0.0 else "Kuno ist schon unten"); Game.cam.shake(0.02 * _schub * dt)
	if s >= _l: _abflug(p)
func _stuerz(p: Nilo) -> void: _fall = true; h = minf(h, -0.01); _vh = minf(_vh, -1.0); stuerze += 1; p.play("rodel_hoch", 0.1); Sfx.play("rutsch", -4)
## Ins Wolkenmeer geplumpst: ein Stueck vor der Luecke geht es weiter, die Uhr laeuft
func _zurueck(p: Nilo) -> void:
	_zu = true; p.schirm.einpacken(); Game.kalt["schirm"] = 0.0; await Game.hud.iris_out(0.22); if z != Z.FAHRT: Game.hud.iris_in(0.2); return
	var i := 0; for k in _luecken.size(): if s > float(_luecken[k][0]): i = k
	s = float(_luecken[i][0]) - 22.0; if i == 2: s = float(_luecken[1][0]) - 22.0      # die beiden liegen zu dicht beisammen, da gehoert die erste mit dazu
	x = 0.0; h = 0.0; v = 7.0; _vx = 0.0; _vh = 0.0; _schub = 0.0; _fall = false; _nick = 0.0; _s_alt = s; _x_alt = x; _h_alt = h; p.play("rodel", 0.0); _sitz(p); _ort = p.global_position; p.reset_physics_interpolation(); zeit += 0.3; _zu = false; Game.hud.iris_in(0.25); Game.level.merk_text("rodel_luecke_tag" if _luecken[i][2] == "tag" else "rodel_luecke")
func _triff(d: Ding, p: Nilo) -> void:
	if d.aus > 0.0 or absf(d.s - s) > 3.0: return
	var w := lage(d, _uhr)
	if d.art == "ring":
		if _s_alt <= d.s and s > d.s and absf(w.x - x) < 1.45 and absf(w.y - maxf(h, 0.0)) < 1.15: d.aus = 0.01; ringe += 1; _schub = minf(_schub + 4.2, 8.5); v += 2.2; Sfx.play("spieluhr", 0, 0.0, pow(2.0, (LIED[(ringe - 1) % LIED.size()]) / 12.0)); Sfx.play("rodel_ring", -6); Fx.burst("spark", d.m.to_global(Vector3.UP), 1.4); Game.buzz(25, 0.5); Game.cam.shake(0.08)
		return
	var lo: float = {"schaf": 0.95, "garn": 0.75, "wut": 0.55, "wand": 0.45}[d.art]; var br: float = {"schaf": 0.95, "garn": 0.98, "wut": 1.0, "wand": 1.18}[d.art]; var ho: float = {"schaf": 0.62, "garn": 0.95, "wut": 1.15, "wand": 9.0}[d.art]
	if absf(d.s - s) > lo + 0.35 or absf(w.x - x) > br or h > w.y + ho or h + 1.25 < w.y or _gefallen > 0.0: return
	d.aus = 0.01; _gefallen = 0.9; v = maxf(3.5, v * 0.30); _schub = 0.0; _dreh = TAU; _vx += signf(x - w.x + 0.01) * 4.0; Sfx.play("rodel_bums", 0, 0.05, 0.9); Sfx.play({"schaf": "maeh", "garn": "klopf", "wut": "stomp", "wand": "kissen"}.get(d.art, "klopf"), -3); Fx.burst("daunen", p.global_position + Vector3.UP * 0.5, 1.6); Game.cam.shake(0.35); Game.buzz(70, 0.9); p.play("rodel_hoch", 0.06); get_tree().create_timer(0.55, false).timeout.connect(func() -> void: if z == Z.FAHRT and h <= 0.0: p.play("rodel", 0.15))
# ---------------------------------------------------------------- Schanze, Landung, Abrechnung
func _abflug(p: Nilo) -> void:
	z = Z.FLUG; _t = 0.0; bestzeit = float(Game.flags.get("rodel_zeit", 999.0)); Sfx.play("rodel_hopp", 0, 0.0, 0.8); p.schirm.einpacken(); p.play("rodel_hoch", 0.08); _ton.stop(); Game.hud.rennen(Traum.zeit_text(zeit), ""); _ort = p.global_position
const FLUGZEIT := 1.25
func _bogen(von: Vector3, k: float, nach: Vector3) -> Vector3: return von.lerp(nach, k) + Vector3.UP * 3.4 * 4.0 * k * (1.0 - k)
func _fliege(dt: float, p: Nilo) -> void:
	var war := _t; _t += dt; var k := minf(_t / FLUGZEIT, 1.0); var von := punkt(_l, x)
	if war < FLUGZEIT:
		var o := _bogen(von, k, landung); var r := landung - von; _k.global_transform = Transform3D(Basis(Vector3.UP, atan2(r.x, r.z)) * Basis(Vector3.RIGHT, lerpf(-0.45, 0.5, k)), o); p.global_position = o + _k.global_basis * Vector3(0, SITZ + 0.9 * sin(k * PI), 0.16); p.yaw = atan2(r.x, r.z); p.visual.rotation = Vector3(lerpf(-0.3, 0.2, k), p.yaw, 0.0); _ort = p.global_position
		if k >= 1.0: Sfx.play("rodel_plumps", 2); Fx.burst("daunen", landung + Vector3.UP * 0.4, 3.0); Fx.burst("dust", landung, 2.0); Game.cam.shake(0.4); Game.buzz(90, 1.0); p.play("jump2", 0.1); _k.visible = false; _werte()
		return
	var q := minf((_t - FLUGZEIT) / 0.62, 1.0); p.global_position = landung.lerp(aus, q) + Vector3.UP * (1.7 * 4.0 * q * (1.0 - q)); p.visual.rotation = Vector3(0, p.yaw, 0)
	if q >= 1.0: z = Z.UNTEN; Game.cam.fest = Callable(); _frei(p); p.reset_physics_interpolation(); Game.cam.snap(atan2(aus.x - landung.x, aus.z - landung.z) + PI * 0.75); Fx.burst("land", aus, 0.8); Sfx.play("land", -6)
func _werte() -> void:
	var gut := kuno_zeit <= 0.0; var ms := zeit <= MEISTER; Game.flags["rodel_unten"] = true; var neu := zeit < bestzeit; if neu: Game.flags["rodel_zeit"] = snappedf(zeit, 0.01)
	_wolken(true); Game.level.merk_text("rodel_sieg" if gut else "rodel_verloren", roundi(zeit * 100.0), roundi((zeit - MEISTER) * 100.0)); if gut: Sfx.play("bereit"); Fx.burst("konfetti", landung + Vector3.UP * 2.0, 1.8); Game.level.fertig(gruppe)
	else: Sfx.play("daneben", -3)
	if ms: Game.level.fertig("rodel_meister")
	Game.save_game(); get_tree().create_timer(4.5, false).timeout.connect(func() -> void: if z != Z.FAHRT and z != Z.ZAEHLT: Game.hud.rennen("", ""))
func _frei(p: Nilo) -> void:
	p.visual.rotation = Vector3(0, p.yaw, 0); p.velocity = Vector3.ZERO; if p.st == Nilo.S.LOCK and not p._dead: p.release()
	if _alt != "" and Game.aufsatz == "schirm": Game.aufsatz = _alt; Game.changed.emit()
	_alt = ""; _ton.stop()
## Ueber die Karte weg, Energie alle, Szene: alles zurueck auf Anfang
func abbruch() -> void:
	var p := Game.player; if Game.cam.fest == _blick: Game.cam.fest = Callable(); Game.cam.snap(p.yaw + PI)
	p.visual.rotation = Vector3(0, p.yaw, 0); p._still = false; if p.st == Nilo.S.LOCK and not p._dead and Game.state == Game.State.PLAY: p.st = Nilo.S.NORMAL
	if _alt != "" and Game.aufsatz == "schirm": Game.aufsatz = _alt; Game.changed.emit()
	_alt = ""; _ton.stop(); Game.hud.rennen("", ""); _zu = false; _k.visible = true; _wieder_oben()
func _exit_tree() -> void: if Game.cam and is_instance_valid(Game.cam) and Game.cam.fest == _blick: Game.cam.fest = Callable()

# ---------------------------------------------------------------- Kuno
func _kuno_los(dt: float) -> void:
	if _kflug >= 0.0:
		if _kflug > 2.0: return
		_kflug += dt / FLUGZEIT; var k := minf(_kflug, 1.0); var nach := landung + Vector3(1.9, 0.1, 0.4); _kk.global_position = _bogen(punkt(_l, _kx), k, nach); _kk.rotation = Vector3(lerpf(-0.4, 0.4, k), atan2(nach.x - ort(_l).x, nach.z - ort(_l).z), 0)
		if k >= 1.0: _kflug = 3.0; Sfx.at("rodel_plumps", nach, 0); Fx.burst("daunen", nach + Vector3.UP * 0.4, 2.2); _kn.visible = false; _kk.visible = false; _kuno_da(true, Transform3D(Basis(Vector3.UP, atan2(aus.x - kuno_unten.x, aus.z - kuno_unten.z)), kuno_unten)); if _volk: _volk.play("jubel" if z == Z.FAHRT else "sorge"); _volk._cur = ""
		return
	kuno_s += KUNO_V * minf(1.0, 0.25 + zeit * 0.5) * (1.0 + 0.05 * sin(zeit * 0.55)) * dt; var nx := 1.4 * sin(kuno_s * 0.045); _kh = 0.0
	for d in _dinge:
		if d.art == "ring" or d.s < kuno_s - 1.0 or d.s > kuno_s + 8.0: continue
		if d.art == "wand": nx = -signf(d.x) * 1.35
		elif d.art in ["garn", "schaf"]: var w := (kuno_s - d.s + 4.5) / 9.0; if w > 0.0 and w < 1.0: _kh = maxf(_kh, 1.5 * 4.0 * w * (1.0 - w))
	for g: Array in _luecken: var w := (kuno_s - float(g[0]) + 1.5) / (float(g[1]) - float(g[0]) + 3.0); if w > 0.0 and w < 1.0: _kh = maxf(_kh, 3.4 * 4.0 * w * (1.0 - w)); if w > 0.02 and w < 0.06: Sfx.at("glocke", _kk.global_position, -4, 0.0, 1.3)
	if z == Z.FAHRT and absf(kuno_s - s) < 2.6 and absf(nx - x) < 1.5: nx = clampf(x + (1.6 if _kx > x else -1.6), -1.9, 1.9)
	elif z == Z.FAHRT and kuno_s < s and kuno_s > s - 11.0: nx = 2.1 * (signf(_kx) if absf(_kx) > 1.2 else (-1.0 if x > 0.0 else 1.0))      # nicht zwischen Kamera und Nilo
	_kx = lerpf(_kx, nx, 1.0 - exp(-dt * 3.0)); _kk.visible = true; _setz(_kk, minf(kuno_s, _l), _kx, _kh, 0.0, clampf((_kx - nx) * 0.2, -0.3, 0.3)); _kspiel.play("klingel" if _kh > 0.4 else "idle", 0.15); if kuno_s >= _l and kuno_zeit <= 0.0: kuno_zeit = zeit; _kflug = 0.0

# ---------------------------------------------------------------- Zurueck hinauf
func _hinauf(p: Nilo) -> void:
	z = Z.WEG; _auf = 0.0; p.stop_all(); p.st = Nilo.S.LOCK; p._still = true; p.play("sit_floor", 0.2); Sfx.play("rodel_hopp", -4); var t := create_tween(); var von := p.global_position; var wo := _wolke.global_position
	t.tween_method(func(k: float) -> void: _wolke.global_position = wo + Vector3.UP * 5.0 * k * k; p.global_position = von + Vector3.UP * 5.0 * k * k, 0.0, 1.0, 0.95)
	await get_tree().create_timer(0.6, false).timeout; await Game.hud.iris_out(0.35); t.kill(); _wolke.global_position = wo; if p._dead: z = Z.UNTEN; return
	_k.visible = true; _wieder_oben(); var g := atan2(richt(0.0).x, richt(0.0).z); p.teleport(oben, g); p.release(); Game.cam.snap(g + PI); Game.hud.rennen("", ""); Game.hud.iris_in(0.4)

# ---------------------------------------------------------------- Blick
func _blick() -> Array:
	var f := Engine.get_physics_interpolation_fraction(); var dt := get_process_delta_time()
	if z == Z.FLUG or z == Z.UNTEN:
		_kam = minf(1.0, _kam + dt * 1.6); var q := Game.player.get_global_transform_interpolated().origin; var r := (landung - ort(_l)) * Vector3(1, 0, 1); var sei := r.normalized().cross(Vector3.UP); return [landung + sei * 10.5 + Vector3.UP * 3.4 + r.normalized() * 3.0, q.lerp(landung, 0.35) + Vector3.UP * 0.6, 58.0]
	if z == Z.ZAEHLT:
		if _t < 1.15: var q := _t / 1.15; var b := achsen(START + 5.0); return [ort(START + lerpf(5.6, 4.6, q)) + b.x * lerpf(-1.1, 0.5, q) + b.y * lerpf(0.9, 1.25, q), ort(START) + b.y * 0.95, 56.0]      # erst die beiden von vorn, dann ueber die Schulter
		var k := smoothstep(1.15, 2.25, _t); var c := achsen(START); return [ort(START - lerpf(3.9, 3.2, k)) + c.x * x * 0.62 + Vector3.UP * 1.55, ort(START + 6.0) + achsen(START + 6.0).x * x * 0.45 + Vector3.UP * 0.9, 64.0, -neigung(START) * 0.28]
	var a := lerpf(_s_alt, s, f); var qx := lerpf(_x_alt, x, f); var weit := smoothstep(START, 15.0, a); _kam = lerpf(_kam, _schub, 1.0 - exp(-dt * 4.0)); var hinten := a - lerpf(3.2, 6.9, weit); var ba := achsen(hinten); var bv := achsen(a + 6.0)
	return [ort(hinten) + ba.x.lerp(ba.x * Vector3(1, 0, 1), 0.6) * qx * 0.62 + Vector3.UP * lerpf(1.55, 3.35, weit), ort(a + 6.0) + bv.x * qx * 0.45 + Vector3.UP * (0.9 + 0.12 * maxf(h, 0.0)), 64.0 + _kam * 1.7, -neigung(a) * 0.28]
