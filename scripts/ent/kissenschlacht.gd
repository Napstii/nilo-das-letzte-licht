class_name Kissenschlacht
extends Node3D
## Kissenschlacht auf dem breiten Bett. Nilo sammelt Kissen im Vorbeilaufen auf und wirft sie. Drueben tauchen die anderen hinter ihren Barrikaden auf und werfen zurueck.
## Zwei Runden: erst gegen drei, danach gegen alle fuenf. Wehtun kann hier nichts, aber wer zu oft getroffen wird, ist raus.
const OBEN := 1.62                       ## Hoehe der Matratze
const MITTE := 0.55                      ## bis hierher darf Nilo (z), dahinter liegt die Nackenrolle
class Werfer:
	var m: Node3D; var a: AnimationPlayer; var o: Vector3; var runter := 1.35; var k := 0.0; var auf := false; var t := 0.0; var treffer := 0; var aus := false; var warf := 0; var hand: Node3D; var zz := 0.0; var gross := 1.0; var dauer := 1.6; var name := ""
@export var runden := [["ufer3", "schlacht", ["volk23", "volk24", "volk18"], 5], ["ufer4", "schlacht_alle", ["volk23", "volk24", "volk18", "volk25", "volk22"], 4]]
var laeuft := false
var stufe := 0
var leben := 0
var _w: Array[Werfer] = []
var _kissen: Array[Node3D] = []          ## liegen auf dem Bett
var _wann: Array[float] = []
var _haelt: Node3D
var _flug: Array = []                    ## [Netz, von, nach, t, dauer, hoehe, ring, wer]
var _k: Schalter
var _wand: CollisionShape3D
var _t := 0.0
var _um := 0.0
var _salve := 9.0                       ## Meisterrunde: bis alle auf einmal werfen
const PL := [Vector3(-6.6, 0, 1.9), Vector3(-2.2, 0, 4.3), Vector3(2.4, 0, 2.2), Vector3(6.7, 0, 4.0), Vector3(0.2, 0, 3.2)]
const STAND := [Vector3(-5.0, 0, -3.1), Vector3(0.0, 0, -3.1), Vector3(5.0, 0, -3.1), Vector3(-2.6, 0, -4.9), Vector3(2.9, 0, -4.8)]
func gewonnen(i: int) -> bool: return Game.erledigt("traum", runden[i][0])
func _ready() -> void:
	add_child(Ent.glb("kampfbett")); for i in 3: var b := Ent.glb("barrikade"); b.position = Vector3(-5.0 + i * 5.0, OBEN - 0.08, -1.85); b.rotation.y = [0.1, -0.06, 0.04][i]; add_child(b)
	var ro := Ent.glb("nackenrolle"); ro.position = Vector3(0, OBEN - 0.06, 0); add_child(ro)
	_k = Schalter.new(); _k.model = "kissenknopf"; _k.gruppe = "-"; _k.position = Vector3(0, OBEN - 0.10, 4.4); add_child(_k); _k.gedrueckt.connect(los)
	var s := StaticBody3D.new(); s.collision_layer = 1; s.add_to_group("glatt"); add_child(s); _wand = Ent.box(s, Vector3(17.0, 9.0, 0.3), Vector3(0, OBEN + 4.5, MITTE - 0.15)); _wand.disabled = true
	for i in PL.size(): var q := Ent.glb("wurfkissen" if i % 2 == 0 else "wurfkissen_blau"); q.position = PL[i] + Vector3.UP * (OBEN + 0.16); q.rotation.y = i * 1.3; add_child(q); _kissen.append(q); _wann.append(0.0)
	stufe = 1 if gewonnen(0) else 0; _stell()
func _stell() -> void:
	for w in _w: w.m.queue_free()
	_w.clear(); var l: Array = runden[stufe][2]
	for i in l.size():
		var w := Werfer.new(); w.m = Ent.glb(l[i]); w.gross = 1.0 if l[i] != "volk22" else 0.85; w.m.scale = Vector3.ONE * w.gross; add_child(w.m); w.o = STAND[i] + Vector3.UP * (OBEN - 0.05); w.m.position = w.o; w.a = w.m.find_child("AnimationPlayer", true, false); w.a.play("idle"); w.a.advance(i * 0.4); w.t = 0.8 + i * 0.9; w.runter = 0.0; _w.append(w)
		w.hand = Ent.glb("wurfkissen" if i % 2 else "wurfkissen_blau"); w.hand.visible = false; w.hand.scale = Vector3.ONE * 0.9 / w.gross; w.hand.position = Vector3(0, 1.95 / w.gross, 0.1); w.m.add_child(w.hand)
func los() -> void:
	if laeuft: return
	var p := Game.player; if to_local(p.global_position).z < MITTE + 0.4: p.global_position = to_global(Vector3(clampf(to_local(p.global_position).x, -7, 7), OBEN + 0.1, MITTE + 1.0))
	stufe = 1 if gewonnen(0) else 0; _stell(); laeuft = true; leben = runden[stufe][3]; _um = 0.0; _salve = 11.0; _wand.disabled = false; p.wurf = _wirf; for i in _kissen.size(): _wann[i] = 0.0; _kissen[i].visible = true
	for w in _w: w.runter = 0.0
	Sfx.play("pfeif", -4); Game.hud.zaehler(0, _w.size()); Game.level.merk_text("schlacht_los", stufe)
	Game.cam.boss_focus = self; set_meta("mitte", to_global(Vector3(0, OBEN + 0.6, -2.5)))
func _ende(sieg: bool) -> void:
	laeuft = false; _wand.disabled = true; var p := Game.player; p.wurf = Callable(); if Game.cam.boss_focus == self: Game.cam.boss_focus = null
	if _haelt: _haelt.queue_free(); _haelt = null
	for f: Array in _flug: _loesch(f)
	_flug.clear(); _k.loese()
	if sieg:
		Sfx.play("bereit"); Fx.burst("konfetti", p.global_position + Vector3.UP, 1.6); for w in _w: w.a.play("jubel" if not w.aus else "schlaf", 0.2)
		Game.level.fertig(runden[stufe][1]); Game.level.merk_text("schlacht_sieg", stufe)
	else: Sfx.play("daneben", -3); Game.level.merk_text("schlacht_aus"); for w in _w: w.aus = false; w.treffer = 0; w.runter = 0.0; w.hand.visible = false; w.a.play("jubel", 0.2)
	await get_tree().create_timer(3.0, false).timeout
	if not laeuft and is_inside_tree(): stufe = 1 if gewonnen(0) else 0; _stell()
func _loesch(f: Array) -> void: (f[0] as Node).queue_free(); if f[6]: (f[6] as Node).queue_free()
## Nilo wirft: auf den, der gerade steht und am ehesten in Blickrichtung ist
func _wirf() -> bool:
	if _haelt == null: Sfx.play("leer", -10); return false
	var p := Game.player; var a := to_local(p.global_position + Vector3.UP * 1.2); var f := (global_basis.inverse() * p.facing()).normalized(); if f.z > -0.2: f = Vector3(f.x * 0.4, 0, -1).normalized()
	var best: Werfer = null; var wert := 0.55
	for w in _w:
		if w.aus or w.k < 0.55: continue
		var d := w.o - a; d.y = 0; var g := d.normalized().dot(f); if g > wert: wert = g; best = w
	var z := best.o + Vector3.UP * 0.9 if best else a + f * 7.0; if best == null: z.y = OBEN + 0.4
	var q := _haelt; _haelt = null; q.reparent(self); _flug.append([q, a, z, 0.0, 0.20 + a.distance_to(z) * 0.040, 0.7, null, "nilo"]); Sfx.play("wurf", -3, 0.06); return true
func _gegen(w: Werfer, vor: float) -> void:
	var p := Game.player; var z := to_local(p.global_position + p.velocity * Vector3(1, 0, 1) * vor); z.x = clampf(z.x, -7.9, 7.9); z.z = clampf(z.z, MITTE + 0.5, 5.3); z.y = OBEN + 0.02; _bogen(w, z)
func _bogen(w: Werfer, z: Vector3) -> void:
	var q := Ent.glb("wurfkissen"); add_child(q); var a := w.o + Vector3.UP * 1.9 * w.gross; q.position = a
	var r := MeshInstance3D.new(); var me := TorusMesh.new(); me.inner_radius = 0.72; me.outer_radius = 0.84; me.rings = 28; me.ring_segments = 5; r.mesh = me; r.scale.y = 0.25; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(0.86, 0.20, 0.32); r.material_override = m; r.position = z + Vector3.UP * 0.05; add_child(r)
	_flug.append([q, a, z, 0.0, 0.62 + a.distance_to(z) * 0.045, 2.6, r, "sie"]); Sfx.at("wurf", w.m.global_position, -5, 0.08, 0.9)
func _physics_process(dt: float) -> void:
	var p := Game.player; if p == null: return
	_t += dt; var l := to_local(p.global_position)
	if laeuft and (p._dead or l.length() > 26.0 or l.y < 0.2 or Game.state == Game.State.CUTSCENE): _ende(false); return      # weggelaufen, heruntergefallen, weggereist
	for i in _w.size():
		var w := _w[i]
		if w.aus:
			w.k = move_toward(w.k, 1.0, dt * 2.0); w.zz -= dt; if w.zz <= 0.0: w.zz = 1.4; Zz.los(w.m.global_position + Vector3.UP * 1.7 * w.gross)
		elif laeuft: _denk(w, dt, i)
		else: w.k = move_toward(w.k, 1.0, dt * 3.0)
		w.m.position = w.o - Vector3.UP * 1.45 * (1.0 - smoothstep(0.0, 1.0, w.k)) * w.gross; if not w.aus: var d := l - w.m.position; w.m.rotation.y = lerp_angle(w.m.rotation.y, atan2(d.x, d.z), 1.0 - exp(-dt * 7.0))
	for i in _kissen.size():
		var q := _kissen[i]; if not q.visible: _wann[i] -= dt; if _wann[i] <= 0.0: q.visible = true; q.scale = Vector3.ONE * 0.1; create_tween().tween_property(q, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if laeuft and q.visible and _haelt == null and Vector2(l.x - q.position.x, l.z - q.position.z).length() < 0.85 and absf(l.y - OBEN) < 0.8: _nimm(i)
	for f: Array in _flug.duplicate(): _flieg(f, dt)
	_um = maxf(0.0, _um - dt); if laeuft and stufe == 1: _wand_aus_kissen(dt)
## Alle stehen auf und werfen eine ganze Reihe; nur an einer Stelle bleibt eine Luecke
func _wand_aus_kissen(dt: float) -> void:
	var vor := _salve; _salve -= dt; if vor > 1.1 and _salve <= 1.1: Sfx.play("pfeif", -2, 0.0, 1.2); for w in _w: if not w.aus: w.auf = true; w.warf = 0; w.t = 1.5; w.hand.visible = true; w.a.play("jubel", 0.12)
	if _salve > 0.0: return
	_salve = 12.0; var da := _w.filter(func(w: Werfer) -> bool: return not w.aus); var luecke := randi_range(1, 6); var tiefe := clampf(to_local(Game.player.global_position).z, 1.6, 4.4)
	for i in 8:
		if i != luecke: _bogen(da[i % da.size()], Vector3(-7.35 + i * 2.1, OBEN + 0.02, tiefe))
	for w: Werfer in da: w.hand.visible = false; w.a.play("wave", 0.08)
func _nimm(i: int) -> void:
	var q := _kissen[i]; q.visible = false; _wann[i] = 2.2; _haelt = Ent.glb("wurfkissen" if i % 2 == 0 else "wurfkissen_blau"); Game.player.visual.add_child(_haelt); _haelt.position = Vector3(0, 1.42, 0.10); _haelt.rotation.y = PI / 2; Sfx.play("coin", -8, 0.0, 0.7); Game.buzz(12, 0.3)
func _denk(w: Werfer, dt: float, i: int) -> void:
	w.t -= dt; var schnell := 1.0 if stufe == 0 else 0.80
	if not w.auf:
		w.k = move_toward(w.k, 0.0, dt * 4.5)
		if w.t <= 0.0: w.auf = true; w.warf = 1 if w.gross == 1.0 else 3; w.t = 0.95 * schnell; w.hand.visible = true; w.a.play("jubel", 0.12)
		return
	w.k = move_toward(w.k, 1.0, dt * 4.5)
	if w.t <= 0.0 and w.warf > 0:
		w.warf -= 1; _gegen(w, 0.15 + 0.12 * w.warf); w.hand.visible = w.warf > 0; w.t = 0.24 if w.warf > 0 else 0.85 * schnell; w.a.play("wave", 0.08); return
	if w.t <= 0.0: w.auf = false; w.t = randf_range(0.9, 2.1) * schnell + i * 0.06; w.a.play("idle", 0.15)
func _flieg(f: Array, dt: float) -> void:
	f[3] += dt / float(f[4]); var k := minf(f[3], 1.0); var q: Node3D = f[0]; q.position = (f[1] as Vector3).lerp(f[2], k) + Vector3.UP * float(f[5]) * 4.0 * k * (1.0 - k); q.rotation += Vector3(7.0, 3.0, 1.0) * dt; var p := Game.player
	if f[7] == "sie":
		if q.global_position.distance_to(p.global_position + Vector3.UP * 0.6) < 0.85 and _um <= 0.0 and laeuft: _flug.erase(f); _platz(f); _autsch(f[1]); return
	else:
		for w in _w:
			if w.aus or w.k < 0.5: continue
			if q.position.distance_to(w.m.position + Vector3.UP * 0.9 * w.gross) < 1.05 * w.gross + 0.15: _flug.erase(f); _platz(f); _erwischt(w); return
	if f[3] >= 1.0: _flug.erase(f); _platz(f)
func _platz(f: Array) -> void: Fx.burst("stuff", (f[0] as Node3D).global_position, 1.0); Sfx.at("stomp", (f[0] as Node3D).global_position, -9, 0.1, 1.4); _loesch(f)
func _autsch(von: Vector3) -> void:
	_um = 1.0; leben -= 1; var p := Game.player; var d := (p.global_position - to_global(von)) * Vector3(1, 0, 1); p.velocity = d.normalized() * 5.0 + Vector3.UP * 5.0; p.play("hurt", 0.03); p._anim_hold = 0.35; Sfx.play("hurt", -6); Game.cam.shake(0.3); Game.buzz(50, 0.7)
	if leben <= 0: _ende(false)
	else: Game.level.merk_text("schlacht_treffer", leben)
func _erwischt(w: Werfer) -> void:
	w.treffer += 1; Sfx.at("bounce", w.m.global_position, -2, 0.08, 1.2); Game.buzz(25, 0.5); w.hand.visible = false; w.warf = 0
	if w.treffer < 3: w.a.play("sorge", 0.06); w.t = 0.45; w.auf = true; return
	w.aus = true; w.a.play("schlaf", 0.3); w.zz = 0.3; var weg := 0; for x in _w: weg += 1 if x.aus else 0
	Game.hud.zaehler(weg, _w.size()); if weg == _w.size(): _ende(true)
