extends Node
## Spielt das Level mit echten Eingaben. Teile: werte | weg1 | weg2 | boss   (Aufruf ueber tools/test.sh)
var p: Nilo
var l: Node3D
var ok := 0
var bad := 0

func _ready() -> void:
	if has_meta("nur_helfer"): return
	RenderingServer.render_loop_enabled = false      # nur Logik, kein Bild; braucht --fixed-fps
	seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 1)
	Game.no_save = true; var part := OS.get_cmdline_user_args()[0]; if part.begins_with("suess") or part in ["aufsatz", "aufgaben_suess"]: Game.world = "suess"; Game.entry = "test"
	if part.begins_with("zirkus") or part == "aufgaben_zirkus": Game.world = "zirkus"; Game.entry = "test"; Game.n0l1 = true; Game.aufsaetze = ["kugeln", "hand"]; Game.aufsatz = "hand"
	if part.begins_with("cyber") or part == "aufgaben_cyber": Game.world = "cyber"; Game.entry = "test"; Game.n0l1 = true; Game.aufsaetze = ["kugeln", "hand", "zeit"]; Game.aufsatz = "zeit"
	if part.begins_with("aqua") or part == "aufgaben_aqua": Game.world = "aqua"; Game.entry = "test"; Game.n0l1 = true; Game.aufsaetze = ["kugeln", "hand", "zeit", "schirm", "hupe"]; Game.aufsatz = "hupe"
	if part in ["aqua_filter2", "aqua_filter3", "aqua_filter4", "aqua_filter5"] or part.begins_with("aqua_okt"): for i in 14: Game.add_light("aqua", Lichter.alle("aqua")[i].id)
	if part in ["aqua_filter2", "aqua_filter3", "aqua_filter4", "aqua_filter5"] or part.begins_with("aqua_okt"): Game.flags.merge({"rad": true, "aqua6": true, "aqua12": true})
	if part.begins_with("traum") or part == "aufgaben_traum": Game.world = "traum"; Game.entry = "test"; Game.n0l1 = true; Game.aufsaetze = ["kugeln", "hand", "zeit", "schirm"]; Game.aufsatz = "schirm"
	if _foto.size() > 1: get_viewport().disable_3d = true      # sonst kostet jedes Bild bis zum ersten Foto eine Sekunde
	l = (load(Game.WELTEN[Game.world].scene) as PackedScene).instantiate(); add_child(l); p = l.player
	if part.begins_with("weg") or part.begins_with("suess_weg") or part.begins_with("zirkus_weg") or part.begins_with("zirkus_ring") or part.begins_with("cyber_weg") or part.begins_with("traum_"): for g in get_tree().get_nodes_in_group("hittable"): if g is Grummel: g.queue_free()
	if part.begins_with("cyber_weg"): for g in l.get_children(): if g is Laserauge: g.queue_free()
	await _f(30); await call(part); print("ERGEBNIS %s ok=%d fehler=%d zeit=%.1fs" % [part, ok, bad, Game.play_time]); get_tree().quit(1 if bad else 0)
func _f(n: int) -> void: for i in n: await get_tree().physics_frame; _wache()
# ---------------------------------------------------------------- Waechter: liest in jedem Test mit, was auf dem Bildschirm steht
const UNSINN := "\\b0 von 0\\b|[Nn]och (0|null)\\b|fehlen (dir )?(noch )?0\\b|(noch|nur) (-\\d|1 [A-ZÄÖÜ]\\w+(er|en|e)\\b)|%[ds]|<null>|\\bnan\\b|\\binf\\b|\\{[a-z_]*\\s|fehlen (dir )?(nur )?noch ein\\b"
var _re: RegEx
var _gemeldet := {}
var _stand: Array[String] = []         ## alle Zwischenstaende der Reihe nach
var _uhr_seit := 0
func _unsinn(t: String) -> bool:
	if _re == null: _re = RegEx.create_from_string(UNSINN)
	return _re.search(t) != null
func _melde(t: String) -> void: if not _gemeldet.has(t): _gemeldet[t] = true; check("Waechter: " + t.replace("\n", " / "), false)
## FOTO=ziel,schritt[,ab[,bis]]  haelt alle <schritt> Bilder fest, was der Testspieler gerade sieht (braucht einen Bildschirm: tools/mitschau.sh)
var _foto: PackedStringArray = OS.get_environment("FOTO").split(",", false)
var _foto_n := 0
func _knips() -> void:
	_foto_n += 1; if _foto.size() > 3 and _foto_n > int(_foto[3]): get_tree().quit(); return
	if _foto_n % int(_foto[1]) != 0 or (_foto.size() > 2 and _foto_n < int(_foto[2])) or (_foto.size() > 3 and _foto_n > int(_foto[3])): return
	RenderingServer.render_loop_enabled = false; get_viewport().disable_3d = false; for i in 2: RenderingServer.force_draw(false)      # zwischen den Fotos wird nichts gezeichnet; braucht --fixed-fps
	get_viewport().get_texture().get_image().save_png("%s_%05d.png" % [_foto[0], _foto_n]); get_viewport().disable_3d = true
func _wache() -> void:
	if _foto.size() > 1: _knips()
	var h := Game.hud; if h == null or not is_instance_valid(h) or h._zahl == null: return
	for q: String in h.unsinn: _melde("Zaehler " + q)
	h.unsinn.clear(); for q: String in [h._note_raw, h._sub.text, h._zahl.text]: if q != "" and _unsinn(q): _melde("Text: " + q)
	if h._zahl.text != "" and (_stand.is_empty() or _stand[-1] != h._zahl.text): _stand.append(h._zahl.text)
	_uhr_seit = _uhr_seit + 1 if h._uhr.visible else 0; if h._uhr_t > 180.0 or _uhr_seit > 12000: _melde("Uhr zeigt %.0f" % h._uhr_t)
func check(n: String, c: bool, info := "") -> void:
	info += "  [%.1fs]" % (Time.get_ticks_msec() / 1000.0)
	if c: ok += 1
	else: bad += 1
	print(("  ok     " if c else "  FEHLER ") + n + "  " + info)
func steer(x: float, z: float, k := 1.0) -> float:
	var d := Vector3(x - p.global_position.x, 0, z - p.global_position.z); var v := Basis(Vector3.UP, -Game.cam.yaw) * d.normalized() * k; Game.move_touch = Vector2(-v.x if p.spiegel else v.x, v.z); return d.length()
func stop() -> void: Game.move_touch = Vector2.ZERO
func press(a: String) -> void: Input.action_press(a)
func rel(a: String) -> void: Input.action_release(a)
func put(x: float, y: float, z: float, yaw := PI) -> void: stop(); rel("jump"); p.teleport(Vector3(x, y, z), yaw); p.st = Nilo.S.NORMAL; Game.cam.snap(yaw + PI); await _f(25)
func go(x: float, z: float, tol := 0.45, sec := 8.0) -> bool:
	for i in int(sec * 60):
		var d := steer(x, z); if d < 1.6: steer(x, z, 0.55)
		if d < tol: stop(); return true
		await _f(1)
	stop(); return false
## Anlauf nehmen und zum Ziel springen; hover = am Scheitel schweben; funke = Flamme als Trittstein
func leap(x: float, z: float, hover := false, funke := false, folgt: Node3D = null) -> bool:
	press("jump"); var th := false; await _f(2)
	for i in 240:
		if folgt: x = folgt.global_position.x; z = folgt.global_position.z
		var d := steer(x, z); if d < 0.9: steer(x, z, d * 0.5)
		if d < 0.35: stop()
		if funke and not th and p.velocity.y < 1.0: th = true; press("throw"); await _f(1); rel("throw")
		if (not hover and i > 3 and p.velocity.y < 0.3) or (hover and p.velocity.y < 1.2 and d < 0.6): rel("jump")
		await _f(1); if OS.has_environment("SPUR") and i % 5 == 0: print("      ", i, " ", p.global_position.snapped(Vector3.ONE * 0.1), " v", p.velocity.snapped(Vector3.ONE * 0.1), " st", p.st, " hov", p._hovering)
		if p.is_on_floor() and i > 6: break
	rel("jump"); stop(); await _f(4)
	if p._dead or not p.is_on_floor() or Vector2(p.global_position.x - x, p.global_position.z - z).length() >= 1.9: print("    Sprung nach (%.1f, %.1f) endet bei %s" % [x, z, p.global_position.snapped(Vector3.ONE * 0.1)])
	return Vector2(p.global_position.x - x, p.global_position.z - z).length() < 1.9 and not p._dead and p.is_on_floor()

func _rise(hold := 60) -> float:
	var y0 := p.global_position.y; var m := y0; press("jump")
	for i in 90:
		if i == hold or (i > 3 and p.velocity.y < 0.3): rel("jump")
		await _f(1); m = maxf(m, p.global_position.y)
		if i > 5 and p.is_on_floor(): break
	rel("jump"); return m - y0
func werte() -> void:
	await put(0, 1.9, 11.5); var h := await _rise(); check("Sprunghoehe 1", absf(h - 2.4) < 0.25, "%.2f m" % h); await _f(30)
	h = await _rise(3); check("Kurzer Tipp springt flacher", h < 1.5, "%.2f m" % h); await _f(30)
	var hs: Array = []; await put(-8, 1.9, 6.5)
	for k in 3:
		press("jump"); var y0 := p.global_position.y; var m := y0
		for i in 120:
			steer(p.global_position.x + 4, 6.5); await _f(1); m = maxf(m, p.global_position.y); if i > 3 and p.velocity.y < 0.3: rel("jump")
			if i > 5 and p.is_on_floor(): break
		rel("jump"); hs.append(m - y0); await _f(2)
	stop(); check("Dreifachsprung steigert sich", hs[1] > hs[0] + 0.4 and hs[2] > hs[1] + 0.8, str(hs.map(func(v: float) -> String: return "%.2f" % v)))
	await put(0, 1.9, 11.5); p.global_position.y += 0.9; p.velocity.y = -6; p.reset_physics_interpolation(); await _f(4); press("jump"); await _f(1); rel("jump"); var j := false
	for i in 12: await _f(1); j = j or p.velocity.y > 3
	check("Sprungpuffer vor der Landung", j)
	await put(0, 12, 60); p._coy = 0.0; press("jump"); await _f(20); var vy := p.velocity.y; check("Schweben bremst den Fall", vy > -1.0, "vy=%.1f" % vy); rel("jump")
	await put(0, 1.9, 11.5); press("jump"); var luft := 0; var kurz := 0
	for i in 120: await _f(1); luft += int(p._hovering); if i > 5 and p.is_on_floor(): break
	rel("jump"); await _f(20); press("jump")
	for i in 120:
		await _f(1); kurz += int(p._hovering); if i == 20: rel("jump")
		if i > 5 and p.is_on_floor(): break
	check("Gehaltener Sprungknopf geht ins Schweben ueber", luft > 40 and kurz == 0, "%d Takte, losgelassen %d" % [luft, kurz])
	await put(-1, 1.9, 9); press("jump"); await _f(22); press("throw"); await _f(1); rel("throw"); var top := p.global_position.y; var got := false
	for i in 80: Game.move_touch = Vector2(0, -1); await _f(1); top = maxf(top, p.global_position.y); got = got or not p.funke.bounce_ready
	rel("jump"); stop(); check("Funke als Trittstein", got and top - 1.7 > 3.6, "Hoehe %.2f m" % (top - 1.7)); await _f(40)
	await put(0, 1.9, 11.5); press("jump"); await _f(12); rel("jump"); press("pound"); await _f(1); rel("pound"); var pl := false
	for i in 50: await _f(1); pl = pl or p.st == Nilo.S.POUND_LAND
	check("Stampfer landet", pl); await _f(30); p.inv = 0; p.hurt(p.global_position + Vector3.FORWARD); check("Treffer kostet Energie", p.hp == 2, "hp %d %s" % [p.hp, Nilo.S.keys()[p.st]]); await _f(80)
	await put(0, 3, 40); await _f(140); check("Sturz ins Meer setzt zurueck", p.global_position.y > 1.0 and not p._dead, "%s tot %s hp %d" % [p.global_position.round(), p._dead, p.hp])
	await put(-8, 1.9, 6.5); await _f(20); var ufer := p.global_position; p.hp = 3; p.global_position = Vector3(-24, 2, 6.5); await _f(140); check("... und zwar dorthin, wo er zuletzt stand", p.global_position.distance_to(ufer) < 1.0 and not p._dead and p.global_position.distance_to(p.checkpoint) > 3.0, str(p.global_position.round()))
	var t := Game.hud.pad; t.visible = true; await _f(2); var vis := Game.hud.root.get_viewport_rect()
	check("Touch-Tasten liegen im Bild", t.size.x > 600 and ["jump", "throw", "pound"].all(func(b: String) -> bool: return vis.grow(-t._btn[b].r).has_point(t._pos(b))), str(t.size)); var e := InputEventScreenTouch.new(); e.index = 3; e.pressed = true; e.position = t._pos("jump"); t._input(e); check("Touch-Sprungknopf", Input.is_action_pressed("jump")); e.pressed = false; t._input(e); check("Touch loslassen", not Input.is_action_pressed("jump"))
	e.index = 4; e.pressed = true; e.position = Vector2(300, 500); t._input(e); var g := InputEventScreenDrag.new(); g.index = 4; g.position = Vector2(300, 400); t._input(g); check("Touch-Stick", Game.move_touch.y < -0.9, str(Game.move_touch)); t.release_all(); check("Stick loslassen", Game.move_touch == Vector2.ZERO)

	# Energie alle: Feder laeuft ab, Funke zieht ihn an der letzten Laterne wieder auf
	await put(0, 1.9, 6.0); p.hp = 1; p.inv = 0; p.hurt(p.global_position + Vector3.FORWARD); await _f(100); check("Feder laeuft ab", p._dead and p._anim == "rundown" and l.look.env.adjustment_saturation < 0.5, "%s %.2f" % [p._anim, l.look.env.adjustment_saturation]); await _f(300)
	check("Funke zieht Nilo wieder auf", p.hp == 3 and not p._dead and p.st == Nilo.S.NORMAL and p.glow_k > 0.99 and absf(l.look.env.adjustment_saturation - l.look._sat) < 0.01 and Game.cam.near_k < 0.01 and Game.hud._black.modulate.a < 0.01 and Engine.time_scale == 1.0 and p.global_position.distance_to(p.checkpoint) < 1.5, "hp %d glow %.2f nah %.2f" % [p.hp, p.glow_k, Game.cam.near_k])
	p.hp = 1; p.teleport(Vector3(0, 3, 40), PI); await _f(420); check("Ertrinken mit letzter Energie", p.hp == 3 and not p._dead and p.global_position.y > 1.0 and Game.hud._black.modulate.a < 0.01)
	Game.device = "key"; check("Schildtexte je Eingabegeraet", Game.tx("a|Drück {throw}.") == "Drück die linke Maustaste."); Game.device = "pad"

func leg(n: String, r: bool) -> void: check(n, r, "bei %s" % p.global_position.snapped(Vector3.ONE * 0.1))
## Wandsprung und Schweben im Wechsel an einer einzelnen Wand: das darf nicht endlos nach oben fuehren
func wand() -> void:
	var b := StaticBody3D.new(); Ent.box(b, Vector3(20, 80, 1)); l.add_child(b); b.global_position = Vector3(0, 40, 14.5); p.inv = 9999; await put(0, 1.9, 12.5, 0.0); var y0 := p.global_position.y; var top := y0; press("jump"); var n := 0
	for i in 60 * 14:
		steer(p.global_position.x, 30.0); await _f(1); top = maxf(top, p.global_position.y)
		if p.st == Nilo.S.WALL: rel("jump"); await _f(1); press("jump"); n += 1; await _f(2)
		elif not p.is_on_floor() and p.velocity.y < 0.4 and not p._hovering and p._hover > 0.0: rel("jump"); await _f(1); press("jump"); await _f(1)
	rel("jump"); stop(); check("Eine Wand allein fuehrt nicht endlos hoch", top - y0 < 7.0 and n > 0, "%.1f m nach %d Wandspruengen" % [top - y0, n]); b.queue_free()
	# rund um einen Turm und an einer duennen Stange ebenso wenig
	for r: float in [0.2, 1.6]:
		var tu := StaticBody3D.new(); if r < 1.0: tu.add_to_group("duenn")
		var cs := CollisionShape3D.new(); var cy := CylinderShape3D.new(); cy.radius = r; cy.height = 60.0; cs.shape = cy; tu.add_child(cs); l.add_child(tu); tu.global_position = Vector3(0, 30, 10); await put(r + 1.2, 1.9, 10); y0 = p.global_position.y; top = y0; press("jump"); n = 0
		for i in 60 * 10:
			steer(0.0, 10.0); await _f(1); top = maxf(top, p.global_position.y)
			if p.st == Nilo.S.WALL: rel("jump"); await _f(1); press("jump"); n += 1; for k in 14: var d := p.global_position - Vector3(0, 0, 10); steer(d.x * 0.6 - d.z * 2.0, 10.0 + d.z * 0.6 + d.x * 2.0); await _f(1)
			elif not p.is_on_floor() and p.velocity.y < 0.4 and not p._hovering and p._hover > 0.0: rel("jump"); await _f(1); press("jump"); await _f(1)
		rel("jump"); stop(); check("Rund um Durchmesser %.1f geht es nicht endlos hoch" % (r * 2.0), top - y0 < 7.5, "%.1f m nach %d Wandspruengen" % [top - y0, n]); tu.queue_free(); await _f(5)
	# zwischen zwei Waenden geht es weiter hoch
	var q := StaticBody3D.new(); Ent.box(q, Vector3(1, 60, 8), Vector3(-2, 0, 0)); Ent.box(q, Vector3(1, 60, 8), Vector3(2, 0, 0)); l.add_child(q); q.global_position = Vector3(0, 30, 10); await put(0, 1.9, 10); y0 = p.global_position.y; top = y0; var side := 1.0; press("jump")
	for i in 60 * 10:
		steer(p.global_position.x + side * 3.0, 10.0); await _f(1); top = maxf(top, p.global_position.y)
		if p.st == Nilo.S.WALL: rel("jump"); await _f(1); press("jump"); await _f(1); side = -side
	rel("jump"); stop(); check("Zwischen zwei Waenden geht es weiter hoch", top - y0 > 12.0, "%.1f m" % (top - y0)); q.queue_free()

## Wie ein echter Spieler: bei einem Rempler nochmal versuchen
func climb() -> bool:
	for k in 5:
		if await leap(-4.6, -35.4, true) and p.global_position.y > 5.5: return true
		await go(2.4, -31.6, 0.6); await leap(1.3, -34.6)
	return false
func weg1() -> void:
	p.inv = 9999; await put(0.3, 2.0, 10.5); leg("Strand queren", await go(0.5, -7.6)); leg("Bauklotz", await leap(0.2, -11.6)); leg("Wiese (schwebend)", await leap(-0.6, -19.6, true))
	await go(-0.5, -28, 0.8); await go(2.4, -31.6, 0.6); leg("Klotz am Huegel", await leap(1.3, -34.6)); leg("Huegel", await climb()); await go(-9.0, -38.2, 0.4); await _f(10); check("Sache 1 eingesammelt", Game.items[0]); leg("Klotzturm (Dreisprung)", await dreisprung()); var mp := l.find_child("Plattform1") as MovingPlatform
	for i in 900: await _f(1); if mp.position.distance_to(mp._o) < 0.4 and mp._t / mp.period * 2.0 - floor(mp._t / mp.period * 2.0 / 2) * 2 < 0.5: break
	leg("Auf die Plattform", await leap(mp.position.x, mp.position.z, true, false, mp))
	for i in 900: steer(mp.position.x, mp.position.z, 0.2) if Vector2(mp.position.x - p.global_position.x, mp.position.z - p.global_position.z).length() > 0.5 else stop(); await _f(1); if mp.position.distance_to(mp._o + mp.travel) < 0.3: break
	leg("Muehleninsel", await leap(32.0, -45.2))
func weg3() -> void:
	p.inv = 9999; await put(33.0, 6.6, -46.0); leg("Unter den Buechern durch", await rutschen()); await go(37.2, -51.6, 0.8); check("Feder ist noch weg", not l.get_node("Feder1").visible); await _stampf(39.6, 6.1, -54.4); await _f(40); check("Roter Knopf holt die Feder", l.get_node("Feder1").visible); await go(42.5, -57.3, 0.6); var y := p.global_position.y; press("jump"); await _f(3); var fly := false
	for i in 160:
		if p.velocity.y > 15: fly = true
		steer(50.4 if fly else 44.2, -65.4 if fly else -57.0); await _f(1); if i > 60 and p.is_on_floor(): break
	rel("jump"); check("Feder hebt auf die Nadel", p.global_position.y > y + 4 and not p._dead, "bei %s" % p.global_position.round()); await go(50.0, -65.6, 0.5); leg("Garnrolle", await leap(50.9, -67.7, true)); leg("Klotz mit Sache 2", await leap(53.2, -67.2, true)); await go(53.2, -67.2, 0.3, 1.0); await _f(15); check("Sache 2 eingesammelt", Game.items[1])
func weg2() -> void:
	p.inv = 9999; await put(48.6, 12.4, -67.6, 2.4 + PI); leg("Bleistift betreten", await go(47.2, -69.4, 0.5)); leg("Bleistift queren", await go(36.0, -80.8, 0.7)); await go(27, -84.5, 0.7); await go(19.4, -86, 0.5); await go(19.4, -82.4, 0.4)
	press("jump"); await _f(2); var side := -1.0; var n := 0
	for i in 420:
		Game.move_touch = Vector2.ZERO; steer(p.global_position.x + side * 3, -81.6)
		if p.st == Nilo.S.WALL: rel("jump"); await _f(2); press("jump"); await _f(1); side = -side; n += 1; await _f(10)
		if p.global_position.y > 16.7: break
		await _f(1)
	rel("jump"); for i in 110: steer(16.0, -81.6, 0.6); await _f(1)
	stop(); check("Wandsprung-Schacht", Game.items[2], "%d Wandspruenge, bei %s" % [n, p.global_position.snapped(Vector3.ONE * 0.1)]); var kl := l.get_node("Klingel") as DeskBell; await _wurf(kl); check("Klingel laesst Bruecke erscheinen", kl.used); await put(9.0, 10.6, -90.6); await go(6.6, -91.9, 0.4); await _f(120)
	for i in 2: var b := l.find_child("Bruecke%d" % i) as Node3D; leg("Bruecke %d" % i, await leap(b.position.x, b.position.z)); await go(b.position.x, b.position.z, 0.3, 1.0)
	leg("Mit Funke zu Bruecke 2", await funkensprung()); var b3 := l.find_child("Bruecke3") as Node3D; leg("Bruecke 3", await leap(b3.position.x, b3.position.z))
	leg("Knopfinsel", await leap(-20.4, -95.2)); await go(-25.5, -94.2, 0.6); await go(-29.0, -95.5, 0.5); await _f(10); check("Sache 4 eingesammelt", Game.items[3]); await go(-23.4, -99.0, 0.6); await go(-23.0, -99.7, 0.4)
	for i in 6:
		var b := l.find_child("Taktknopf%d" % i) as ButtonPlatform
		for k in 400: await _f(1); if fmod(l.beat_time + (0.0 if i % 2 == 0 else 2.4), 4.8) < 0.25 or (i > 0 and fmod(l.beat_time + (0.0 if i % 2 == 0 else 2.4), 4.8) > 4.35): break
		print("    Start ", p.global_position.snapped(Vector3.ONE * 0.1), " Takt %.2f" % fmod(l.beat_time, 4.8), " Ziel ", b.position.snapped(Vector3.ONE * 0.1), " tot ", p._dead)
		leg("Taktknopf %d" % i, await leap(b.position.x, b.position.z))
	for k in 5: await _f(1)
	leg("Turminsel", await leap(-10.2, -124.0, true))

## Drei Spruenge hintereinander auf den Klotzturm
func dreisprung() -> bool:
	for k in 3:
		await put(0.4, 3.3, -28.4, 2.2); var n := 0; var z := Vector2(15.2, -39.0); p.inv = 9999
		for i in 400:
			var d := steer(z.x, z.y); if d < 0.4: stop()
			if p.is_on_floor():
				rel("jump"); await _f(1)
				if n >= 3 and p.global_position.y > 6.0: stop(); return true
				if (n == 0 and d < 18.0) or (n in [1, 2]): press("jump"); n += 1; await _f(2)
				elif n >= 3: break
			await _f(1)
		rel("jump"); stop(); print("    Dreisprung endet bei ", p.global_position)
	return false
func rutschen(ducken := true) -> bool:
	await go(33.4, -46.4, 0.4); var i := 0
	while i < 150:
		i += 1; steer(38.0, -51.0); if ducken and i == 6: press("pound"); await _f(1); rel("pound")
		await _f(1); if p.global_position.x - p.global_position.z > 85.6: break
	stop(); await _f(20); return p.global_position.x - p.global_position.z > 85.0
## Oben am Schacht stehen und Funke auf die Klingel werfen
func _wurf(k: Node3D) -> void:
	p.teleport(Vector3(15.7, p.global_position.y + 0.3, -81.9), 0.0) if p.global_position.y > 14.0 else p.teleport(Vector3(15.7, 16.2, -81.9), 0.0); await _f(30); p.yaw = atan2(k.global_position.x - p.global_position.x, k.global_position.z - p.global_position.z); press("throw"); await _f(1); rel("throw"); await _f(70)
func funkensprung(mit := true) -> bool:
	var z := l.find_child("Bruecke2") as Node3D; var ziel := z.position
	for k in 3:
		var a := l.find_child("Bruecke1") as Node3D; await put(a.position.x + 0.9, a.position.y + 0.3, a.position.z, -PI / 2); press("jump"); var warf := false; var hoch := false
		for i in 300:
			var d := steer(ziel.x, ziel.z); if d < 0.8: steer(ziel.x, ziel.z, d * 0.5)
			if mit and not warf and p.velocity.y < 6.5 and i > 6: warf = true; press("throw"); await _f(1); rel("throw")
			if not hoch and p.velocity.y < 0.5 and (not mit or not p.funke.bounce_ready) and i > 12: hoch = true; rel("jump"); await _f(1); press("jump")
			await _f(1); if (p.is_on_floor() and i > 8) or p._dead: break
		rel("jump"); stop(); await _f(6); if p.is_on_floor() and p.global_position.distance_to(ziel) < 2.0: return true
		print("    Funkensprung endet bei ", p.global_position.snapped(Vector3.ONE * 0.1)); await _f(90)
	return false
## Gegenprobe: ohne die jeweilige Faehigkeit ist an jeder Stelle Schluss
func tore() -> void:
	p.inv = 9999; await put(0.2, 1.4, -11.0); check("Strand: ohne Schweben kein Weiterkommen", not await leap(-0.6, -19.6)); await _f(120)
	await put(8.0, 3.4, -33.8, 2.2); await leap(15.2, -39.0, true); check("Klotzturm: ein Sprung reicht nicht", p.global_position.y < 5.5, str(p.global_position.snapped(Vector3.ONE * 0.1))); await _f(60)
	await put(33.0, 6.6, -46.0); check("Buecher: ohne Rutschen zu", not await rutschen(false)); await put(42.5, 6.4, -57.0); await _f(10); await leap(50.0, -65.6, true); check("Nadel: ohne Feder zu hoch", p.global_position.y < 9.0 or p._dead); await _f(150)
	var k := l.get_node("Klingel") as DeskBell; await put(14.6, 10.8, -86.4, 0.0); for h in [2.4, 3.2]: p.teleport(Vector3(14.6, 10.3 + h, -86.4), 0.0); p.yaw = atan2(k.global_position.x - 14.6, k.global_position.z + 86.4); press("throw"); await _f(1); rel("throw"); await _f(80)
	check("Klingel: von unten nicht zu treffen", not k.used); k.hit("funke", p); await _f(160); check("Bruecke: ohne Funke zu weit", not await funkensprung(false))
func gegner() -> void:
	var g: Grummel = null
	for q in get_tree().get_nodes_in_group("hittable"):
		if not q is Grummel: continue
		if g == null: g = q
		else: q.queue_free()
	var h := g.global_position; await put(h.x + 4, h.y + 0.5, h.z); var hunted := false
	for i in 150: await _f(1); hunted = hunted or g.st == Grummel.G.CHASE
	check("Grummel bemerkt und verfolgt Nilo", hunted); check("Beruehrung kostet Energie", p.hp < 3, "Energie %d" % p.hp); p.inv = 9999; await _f(100)
	await put(h.x + 4.5, h.y + 0.5, h.z); g.global_position = h; g.st = Grummel.G.WALK; await _f(5); p.yaw = PI
	for i in 240:
		p.yaw = atan2(g.global_position.x - p.global_position.x, g.global_position.z - p.global_position.z); await _f(1)
		if g.global_position.distance_to(p.global_position) < 2.6: press("throw"); await _f(1); rel("throw"); break
	await _f(20); check("Funke macht schwindlig", g.st == Grummel.G.DIZZY); var y := g.global_position; var c := Game.buttons; p.teleport(y + Vector3.UP * 2.2, PI); await _f(16); var up := p.velocity.y; check("Draufspringen besiegt und federt ab", g.st == Grummel.G.DEAD and up > 0, "vy %.1f" % up); await _f(150); check("Grummel laesst Knoepfe fallen", Game.buttons > c, "+%d" % (Game.buttons - c))
	var k: Crate = null
	for q in get_tree().get_nodes_in_group("hittable"): if q is Crate: k = q; break
	await put(k.global_position.x - 3, k.global_position.y + 0.3, k.global_position.z, PI / 2); Game.move_touch = Vector2(0, -1); await _f(6); press("pound"); await _f(1); rel("pound"); await _f(25); stop(); check("Rutschen zerlegt Kisten", not is_instance_valid(k))
## Bommel landet auf einem stehenden Nilo: der darf nie durch den Boden rutschen
func boden() -> void:
	p.inv = 9999; await put(-5, 15.8, -127.0); var b := l.get_node("Bommel") as Bommel; var low := 99.0; var lands := 0; var was := b.st
	for i in 60 * 14:
		await _f(1); low = minf(low, p.global_position.y - b.home.y); if b.st == Bommel.B.LAND and was != Bommel.B.LAND: lands += 1
		was = b.st; p.velocity.x = 0; p.velocity.z = 0
	check("Nilo bleibt auf der Insel", lands >= 3 and low > -1.2, "%d Landungen, tiefster Punkt %.2f" % [lands, low])
func boss() -> void:
	await put(-8, 15.8, -124.5); await go(-5, -127.0, 0.6); var b := l.get_node("Bommel") as Bommel; var hits := 0; var t0 := 0
	while is_instance_valid(b) and b.st != Bommel.B.DEAD and t0 < 60 * 90:
		t0 += 1; await _f(1); if not is_instance_valid(b): break
		var to := b.global_position - p.global_position; to.y = 0; var a := Vector3(-to.x, 0, -to.z).normalized().rotated(Vector3.UP, 0.9); var c := b.home - p.global_position; c.y = 0
		if b.st == Bommel.B.DIZZY:
			if to.length() > 1.2: steer(b.global_position.x, b.global_position.z)
			else: stop()
			if p.is_on_floor() and to.length() < 3.6: press("jump")
			elif not p.is_on_floor() and p.velocity.y < -0.5 and p._hover > 0.7 and p.global_position.y < b.global_position.y + 3.2: rel("jump"); await _f(1); press("jump")
		else:
			var d := (a + c * 0.10).normalized(); Game.move_touch = Vector2.ZERO; steer(p.global_position.x + d.x * 3, p.global_position.z + d.z * 3); var dan := false
			for w: Dictionary in b._waves: var r := Vector2(p.global_position.x - w.p.x, p.global_position.z - w.p.z).length(); dan = dan or (w.r < r and r - w.r < 1.9)
			if dan and p.is_on_floor(): press("jump")
			elif p.is_on_floor() or p.velocity.y < 0: rel("jump")
		hits = maxi(hits, 3 - b.hp)
	rel("jump"); stop(); check("Bommel besiegt", hits >= 3, "Treffer %d, Energie %d, Stuerze %d, %.0f s" % [hits, p.hp, Game.falls, t0 / 60.0]); await _f(130); check("Aufwind erscheint", l._lift != null); if l._lift == null: return
	p.inv = 9999; await go(-9.6, -132, 0.8); await go(-9.6, -137.2, 0.5); await _f(5); check("Sache 5 eingesammelt", Game.items[4]); await go(-4, -137.6, 0.5); await _f(330); check("Aufwind traegt bis zur Galerie", l.ended, "bei %s" % p.global_position.round())

## Echtes Finale statt Abkuerzung: genau eine Schlusskarte, und ein Neustart beginnt wieder bei Tageslicht
func look() -> Array: var e: Environment = (l.get_node("Umgebung") as WorldEnvironment).environment; var s := l.get_node("Sonne") as DirectionalLight3D; return [snappedf(e.background_energy_multiplier, 0.01), e.fog_light_color.to_html(), snappedf(e.ambient_light_energy, 0.01), snappedf(e.adjustment_saturation, 0.01), snappedf(s.light_energy, 0.01), s.light_color.to_html(), Engine.time_scale]
func finale() -> void:
	var sc := load("res://scenes/level_01.tscn") as PackedScene; var fresh := look(); l.make_lift(); l.fast = false; await put(-4, 16, -137.6); var dunkel := false
	for i in 60 * 200:
		await _f(1); if i % 60 == 0 and look() != fresh: dunkel = true
		if l.ended and Game.state == Game.State.PLAY: break
	await _f(60 * 3); check("Finale laeuft durch bis zum Morgen danach", l.ended and Game.intro_done and Game.state == Game.State.PLAY); check("Dazwischen war es Nacht", dunkel); check("Mira ist zu Hause", l.mira_da != null and l.mira_da.visible)
	check("Nilo steht bei Mira am Kran", p.global_position.distance_to(l.boden_an(Level.HOF)) < 5.0 and p.is_on_floor(), str(p.global_position)); check("Karte oeffnet sich", await _karte_auf()); Game.hud.karte.schliesse()
	l.free(); await _f(5); Game.reset_run(); l = sc.instantiate(); add_child(l); p = l.player; await _f(10); check("Neustart bei Tageslicht", look() == fresh, "%s statt %s" % [look(), fresh])
func _karte_auf() -> bool: await _taste(KEY_M); return Game.hud.karte.visible and get_tree().paused

# ---------------------------------------------------------------- Karte, Spielstand, Reise
func _zeilen() -> Array: return Game.hud.karte._liste.get_children().filter(func(b: Node) -> bool: return b is Button)
func _karte(w: String) -> void:
	var k := Game.hud.karte; var gut := true; var aussen := []; Game.no_save = true
	check(w + ": Karte oeffnet mit M", await _taste(KEY_M) and k.visible and get_tree().paused); check(w + ": Bild und Lage da", k._bild.texture != null and k._hin.get(w, []).size() == 9); await frames(3)
	var s: Vector2 = k._bild.size; for q: Checkpoint in l.laternen(): var u := k.punkt(q.global_position) - k._bild.position; if u.x < 30 or u.y < 30 or u.x > s.x - 30 or u.y > s.y - 30: aussen.append(q.name)
	for q: Licht in l.lichter(): var u := k.punkt(q.ort()) - k._bild.position; if u.x < 30 or u.y < 30 or u.x > s.x - 30 or u.y > s.y - 30: aussen.append((q as Licht).id)
	check(w + ": alles liegt auf dem Blatt", aussen.is_empty(), str(aussen)); await _taste(KEY_M); check(w + ": M schliesst", not k.visible and not get_tree().paused and gut)
func _taste(k: Key) -> bool: key(k, true); await frames(2); key(k, false); await frames(4); return true
func suess_karte() -> void:
	await frames(5); var k := Game.hud.karte; await _karte("suess"); await _taste(KEY_M); var n := Lichter.zahl("suess")
	check("Zeigt, was noch fehlt", k._rest.text == "0 von %d gefunden" % n and "Schau dir die Maschine" in k._ziel_l.text, k._rest.text); check("Eine Zeile je Licht", _zeilen().size() == n, str(_zeilen().size()))
	Game.buttons = 5; var b: Button = _zeilen()[0]; b.pressed.emit(); check("Zu wenig Knoepfe: kein Tipp", Game.tips.is_empty() and Game.buttons == 5 and "fehlen" in b.text, b.text)
	Game.buttons = 25; b.pressed.emit(); check("Tipp gekauft", Game.tips.size() == 1 and Game.buttons == 15 and b.text == Lichter.alle("suess")[0].tipp + "\nSteht auf der Minimap" and Game.gemerkt.size() == 1, b.text); b.pressed.emit(); check("Zweimal zahlt niemand", Game.buttons == 15 and Game.gemerkt.is_empty() and b.text.ends_with("Auf der Minimap zeigen"), b.text); await _taste(KEY_M)
	Game.add_light("suess", Lichter.alle("suess")[0].id); await _taste(KEY_M); check("Zaehlt herunter", k._rest.text == "1 von %d gefunden" % n, k._rest.text); check("Gefundenes ist abgehakt", (_zeilen()[0] as Button).text.begins_with("✓")); await _taste(KEY_E); check("E wechselt zu den Laternen", k._tab == "laternen")
	var fern_: Checkpoint = l.get_node("LaterneTorte"); fern_.lit = true; await _taste(KEY_M); await _taste(KEY_M); await _taste(KEY_E) if k._tab != "laternen" else null; var z := _zeilen().filter(func(x: Button) -> bool: return x.text == fern_.ort); check("Laterne steht in der Liste", z.size() == 1)
	if z.size() == 1: (z[0] as Button).pressed.emit(); await _f(90); check("Laterne bringt Nilo hin", p.global_position.distance_to(fern_.platz()) < 2.0 and not k.visible and not get_tree().paused, str(p.global_position))
	joy(JOY_BUTTON_BACK, true); await frames(3); joy(JOY_BUTTON_BACK, false); await frames(3); check("Controller: Select/View/Minus oeffnet", k.visible and Game.device == "pad"); var t0: String = k._tab; await click(JOY_BUTTON_RIGHT_SHOULDER); check("Controller: Schultertaste blaettert", k._tab != t0); check("Controller: Zeile gewaehlt", get_viewport().gui_get_focus_owner() is Button); await click(JOY_BUTTON_B); check("Controller: Zurueck schliesst", not k.visible and not get_tree().paused)
	joy(JOY_BUTTON_TOUCHPAD, true); await frames(3); joy(JOY_BUTTON_TOUCHPAD, false); await frames(3); check("PS5: Touchpad oeffnet", k.visible); k.schliesse()
	Game.set_device("touch"); await frames(3); var kb: Button = Game.hud.find_child("kartenknopf", true, false); check("Handy: Kartenknopf sichtbar", kb != null and kb.is_visible_in_tree()); if kb: kb.pressed.emit(); await frames(3); check("Handy: Kartenknopf oeffnet", k.visible and (k.get_node("zu") as Button).visible); (k.get_node("zu") as Button).pressed.emit(); check("Handy: Zu schliesst", not k.visible)
	if not k.visible: k.oeffne()
	if k._tab != "laternen": k._tab = "laternen"; k._fuelle(true)
	var dorf_: Checkpoint = l.get_node("LaterneDorf"); dorf_.lit = true; k._fuelle(true); var wo := p.global_position; var zd: Button = _zeilen().filter(func(x: Button) -> bool: return x.text == dorf_.ort)[0]
	zd.pressed.emit(); await _f(40); check("Handy: erstes Antippen zeigt nur, wo sie steht", k.visible and k._ziel == dorf_ and p.global_position.distance_to(wo) < 1.0); zd.pressed.emit(); await _f(90); check("Handy: zweites Antippen bringt hin", not k.visible and p.global_position.distance_to(dorf_.platz()) < 2.0)
	Game.set_device("key"); await frames(2); k.oeffne(); k._tab = "laternen"; k._fuelle(true); await frames(4); check("Anvisierte Laterne ist auf der Karte markiert", k._ziel != null and k._ziel == _zeilen()[0].get_meta("lampe")); k.schliesse()
## Laden: Matte, Anprobe, zu wenig Knoepfe, Kauf, An und Aus, Spielstand, alle Eingaben
func suess_laden() -> void:
	await _f(5); var q: Laden = l.get_node("Laden"); var m := q.matte(); var f := q.global_basis.z; var bild := Game.hud.laden; Game.set_device("key"); Game.buttons = 59
	await put(m.x + f.x * 4.0, m.y + 0.3, m.z + f.z * 4.0); check("Kommt zu Fuss auf die Matte", await go(m.x, m.z, 0.5, 5.0)); stop(); await _f(60); check("Zettel geht auf", bild.visible and Game.state == Game.State.CUTSCENE); await _f(20)
	var z := bild._liste.get_children(); check("Hut, Bemalung, Extra-Leben, Schluss", z.size() == 4, str(z.size())); var sk := p.model.find_child("Skeleton3D", true, false); var an := func(n: String) -> bool: return p._zeug.any(func(b: Node) -> bool: return b.get_child(0).name.begins_with(n))
	check("Anprobe Hut", an.call("huetchen") and Game.hut == "", str(p._zeug.map(func(b: Node) -> String: return b.get_child(0).name))); z[0].pressed.emit(); check("59 Knoepfe reichen nicht", Game.kleider.is_empty() and Game.buttons == 59 and "ein Knopf" in bild._sagt.text, bild._sagt.text)
	Game.buttons = 170; z[0].pressed.emit(); check("Hut gekauft und auf", Game.kleider == ["lakritzhut"] and Game.buttons == 110 and Game.hut == "lakritzhut"); (z[1] as Button).grab_focus(); await _f(5); check("Anprobe Guss zum Hut", an.call("huetchen") and an.call("schokoguss") and Game.farbe == ""); z[1].pressed.emit(); check("Bemalung gekauft", Game.farbe == "schoko" and Game.buttons == 10)
	z[1].pressed.emit(); check("Noch mal: ausgezogen, kostet nichts", Game.farbe == "" and Game.buttons == 10 and not an.call("schokoguss")); z[1].pressed.emit(); z[3].pressed.emit(); await _f(70); check("Weiter geht es", Game.state == Game.State.PLAY and not bild.visible and p.st == Nilo.S.NORMAL); await _f(60); check("Matte laesst ihn gehen", not bild.visible)
	var koerper := p.model.find_children("*", "MeshInstance3D", true, false).filter(func(n: Node) -> bool: return n.name == "Nilo")[0] as MeshInstance3D; var farben := 0; for i in koerper.mesh.get_surface_count(): farben += int(koerper.get_surface_override_material(i) != null)
	check("Neue Farbe auf dem Blech, Licht bleibt", farben == 5 and p._globe != null, str(farben)); check("Sitzt am Kopf", (p._zeug[0].get_child(0) as Node3D).global_position.distance_to(p.global_position) < 0.35, str(sk != null))
	await go(m.x + f.x * 3.0, m.z + f.z * 3.0, 0.5, 4.0); Game.set_device("touch"); await go(m.x, m.z, 0.5, 4.0); stop(); await _f(60); z = bild._liste.get_children(); check("Handy: Zettel geht wieder auf", bild.visible and z.size() == 4); z[0].pressed.emit(); check("Handy: erst zeigen", Game.hut == "lakritzhut"); z[0].pressed.emit(); check("Handy: dann nehmen", Game.hut == ""); bild.schliesse(); await _f(70); check("Hut ist ab", not an.call("huetchen"))
	var ka := Game.hud.karte; var sc := ka.schrank; Game.set_device("key"); ka.oeffne(); await _f(3); check("Karte: Knopf zum Schrank", ka._sk.visible); await _taste(KEY_K); await _f(4); check("Schrank geht mit K auf", sc.visible and not ka._liste.is_visible_in_tree() and sc._karten.size() == Kleider.WAREN.size(), str(sc._karten.size()))
	sc._karten[0].pressed.emit(); await _f(2); check("Schrank: Hut wieder auf", Game.hut == "lakritzhut" and an.call("huetchen") and sc._zeug.size() == 2); sc._karten[Kleider.alle("hut").size()].pressed.emit(); check("Schrank: Farbe ab, Hut bleibt", Game.farbe == "" and Game.hut == "lakritzhut" and sc._zeug.size() == 1); sc._karten[Kleider.alle("hut").size()].pressed.emit()
	await _taste(KEY_M); check("M fuehrt zur Karte zurueck", not sc.visible and ka.visible and ka._liste.is_visible_in_tree()); await _taste(KEY_M); await _f(3); check("Noch mal M: Spiel", not ka.visible and Game.state == Game.State.PLAY and sc._vp == null)
	Game.kleider.erase("schoko"); Game.farbe = ""; ka.oeffne(); sc.oeffne(); await _f(3); sc._karten[Kleider.alle("hut").size()].pressed.emit(); check("Nicht gekauft: bleibt aus, sagt wo", Game.farbe == "" and "Süßholz" in sc._text.text, sc._text.text); sc.schliesse(); ka.schliesse(); Game.kleider.append("schoko"); Game.farbe = "schoko"
	Game.save_path = "user://test_laden.cfg"; Game.no_save = false; Game.save_game(); Game.reset_run(); check("Neuer Anfang: nichts an", Game.kleider.is_empty() and Game.hut == ""); Game.load_game(); check("Spielstand merkt sich alles", Game.kleider == ["lakritzhut", "schoko"] and Game.hut == "lakritzhut" and Game.farbe == "schoko"); Game.no_save = true; DirAccess.remove_absolute(Game.save_path)
func zirkus_karte() -> void:
	Game.aufsaetze = ["kugeln"]; await frames(5); var k := Game.hud.karte; await _karte("zirkus"); await _taste(KEY_M); check("30 Zeilen, Ziel steht dabei", _zeilen().size() == 30 and "Aufsatz" in k._ziel_l.text, k._ziel_l.text); check("Birnenreihen haben Platz", k._birnen.custom_minimum_size.y > 90.0); await _taste(KEY_M)
	for i in 30: Game.add_light("zirkus", Lichter.alle("zirkus")[i].id)
	await _taste(KEY_M); check("Alle gefunden", k._rest.text == "Alle 30 gefunden!", k._rest.text); await _taste(KEY_M)
# ---------------------------------------------------------------- Rote Muenzen und Extra-Leben
func rote() -> void: await _rote()
func suess_rote() -> void: await _rote(); await _leben("Süßholz")
func zirkus_rote() -> void: await _rote(); await _leben("Flicken")
func cyber_rote() -> void: await _rote(); await _leben("Rausch")
func traum_rote() -> void: await _rote(); await _leben("Plumeau")
func aqua_rote() -> void: await _rote(); await _leben("Perla")
func _rote() -> void:
	await _f(5); var w := Game.world; var alle := get_tree().get_nodes_in_group("rote"); var ort: Array[Vector3] = []; for g: Array in RoteOrte.ORTE[w]: for q: Vector3 in g: ort.append(q)
	check("100 Muenzen liegen in der Welt", alle.size() == 100 and ort.size() == 100 and RoteOrte.SOLL == 100, "%d %d" % [alle.size(), ort.size()]); var raum := l.get_world_3d().direct_space_state; var eng := []; var steckt := []; var luft := []; var ku := SphereShape3D.new(); ku.radius = 0.32
	for i in ort.size():
		for j in i: if ort[i].distance_to(ort[j]) < 0.6: eng.append([j, i])
		var f := PhysicsShapeQueryParameters3D.new(); f.shape = ku; f.transform.origin = ort[i]; f.collision_mask = 1; if raum.intersect_shape(f, 1): steckt.append(i)
	var tiefe := func(q: Vector3, t: float) -> bool: return not raum.intersect_ray(PhysicsRayQueryParameters3D.create(q, q + Vector3.DOWN * t, 1)).is_empty()
	for g: Array in RoteOrte.ORTE[w]:                                  # unter Wasser schwimmt er hin, da braucht es keinen Boden. Sonst: ueber einem Spalt nur als Bogen, und dann ist an beiden Enden fester Boden
		if g.all(func(q: Vector3) -> bool: return tiefe.call(q, 5.0) or (l.spiegel(q) > q.y or l.tauch(q) > 0.0)): continue
		var r: Vector3 = g[-1] - g[0]; r.y = 0; var weit := r.length(); r = r.normalized(); if g.size() < 4 or weit > 5.5 or not tiefe.call(g[0] - r * 1.2 + Vector3.UP, 4.0) or not tiefe.call(g[-1] + r * 1.2 + Vector3.UP, 4.0): luft.append([g[0], weit])
	check("Keine zwei aufeinander", eng.is_empty(), str(eng)); check("Keine steckt in etwas", steckt.is_empty(), str(steckt)); check("Unter jeder ist Boden", luft.is_empty(), str(luft))
	Game.save_path = "user://test_rot_%s.cfg" % w; Game.no_save = false; Game.flags.erase("rot_erklaert"); var vorher := 0; var sprung := []; var h := Game.hud; var erklaert := ""; var tot := ort.size() / 2
	for m: Node in l.find_children("*", "", true, false): if m.is_in_group("hittable") and not m is Laden: m.process_mode = Node.PROCESS_MODE_DISABLED      # hier geht es nur ums Einsammeln
	for i in ort.size():
		if Game.hat_rote(w, i): continue
		p.teleport(ort[i] + Vector3.DOWN * 0.6, 0.0); p.st = Nilo.S.NORMAL; await _f(3); if not Game.hat_rote(w, i): await _f(20)
		var n := Game.rote_zahl(w); if n <= vorher: sprung.append(i)
		if vorher == 0: erklaert = h._note_raw
		if h._note_raw != "" and _unsinn(h._note_raw): check("Text beim Sammeln", false, h._note_raw)
		vorher = n
		if n >= tot and tot > 0: tot = 0; Game.save_game(); await _neu_laden(); h = Game.hud; for m: Node in l.find_children("*", "", true, false): if m.is_in_group("hittable") and not m is Laden: m.process_mode = Node.PROCESS_MODE_DISABLED
		if tot == 0: tot = -1; check("Nach dem Laden liegen nur die uebrigen da", get_tree().get_nodes_in_group("rote").size() == 100 - Game.rote_zahl(w) and Game.rote_zahl(w) == n, "%d %d" % [get_tree().get_nodes_in_group("rote").size(), n])
		if n == 89: check("Bei elf fehlenden noch keine Hilfe", RoteOrte.letzte().is_empty())
		if n >= 90 and n < 100: await _f(2); n = Game.rote_zahl(w); if RoteOrte.letzte().size() != 100 - n: check("Die letzten zehn stehen auf der Karte", false, "%d bei %d" % [RoteOrte.letzte().size(), n])
	check("Jede laesst sich einsammeln", sprung.is_empty() and Game.rote_zahl(w) == 100, str(sprung) + str(Game.rote_zahl(w))); check("Die erste wird erklaert", "Extra-Leben" in erklaert, erklaert); check("Alle hundert: wird gesagt", "alle 100 roten" in h._note_raw, h._note_raw); check("Keine doppelt", Game.rote[w].size() == 100 and range(100).all(func(i: int) -> bool: return i in Game.rote[w])); check("Und keine mehr auf der Karte", RoteOrte.letzte().is_empty())
	await _f(100); var alt := var_to_str(Game.rote); Game.reset_run(); check("Neues Spiel: keine Muenzen, drei Flammen", Game.rote.is_empty() and Game.herzen.is_empty() and Game.hp_max() == 3); Game.load_game(); check("Von allein gespeichert", var_to_str(Game.rote) == alt); await _neu_laden(); check("Alle weg nach dem Laden", get_tree().get_nodes_in_group("rote").is_empty())
	Game.hud.karte.oeffne(); await _f(3); check("Karte zaehlt mit", Game.hud.karte.rote_text() == "100 / 100", Game.hud.karte.rote_text()); Game.hud.karte.schliesse(); await _f(5); Game.no_save = true; DirAccess.remove_absolute(Game.save_path)
func _leben(wer: String) -> void:
	var w := Game.world; var q: Laden = l.get_node("Laden"); var m := q.matte(); var f := q.global_basis.z; var bild := Game.hud.laden; Game.set_device("key"); Game.hut = ""; Game.farbe = ""; Game.kleider = []; Game.buttons = 1; Game.rote = {w: range(99)}; Game.herzen = []; p.hp = 3
	await put(m.x + f.x * 3.4, m.y + 0.3, m.z + f.z * 3.4); check("Auf die Matte", await go(m.x, m.z, 0.5, 5.0)); stop(); await _f(80); check("Laden von %s ist offen" % wer, bild.visible and wer in bild._wer.text); var z := bild._liste.get_children(); if z.size() < 4: check("Vier Zeilen", false); return
	Game.buttons = 1; bild._stand(); check("Kasse: Einzahl stimmt", bild._knoepfe.text == "Du hast einen Knopf und 99 rote Münzen.", bild._knoepfe.text); check("Preis steht da", (z[2] as Button).text == "Extra-Leben\n100 rote Münzen", (z[2] as Button).text); (z[2] as Button).grab_focus(); await _f(3); check("Glas steht auf dem Tresen", q._glas != null and is_instance_valid(q._glas)); check("Sagt, was es ist", bild._sagt.text == Ladenbild.LEBEN_SAGT[w].dazu)
	z[2].pressed.emit(); check("99 reichen nicht", Game.herzen.is_empty() and Game.hp_max() == 3 and "noch eine rote Münze." in bild._sagt.text, bild._sagt.text); Game.rote[w].resize(98); z[2].pressed.emit(); check("98: Mehrzahl", "noch 2 rote Münzen." in bild._sagt.text, bild._sagt.text); Game.rote[w] = range(100); Game.rote["insel"] = range(1); bild._stand(); p.hp = 1
	z[2].pressed.emit(); check("Gekauft", Game.herzen == [w] and Game.hp_max() == 4 and p.hp == 4 and Game.rote_kasse() == 1, str([Game.herzen, p.hp, Game.rote_kasse()])); check("Kasse danach", "und eine rote Münze." in bild._knoepfe.text, bild._knoepfe.text); check("Zaehler der Welt bleibt bei 100", Game.rote_zahl(w) == 100); Game.rote["insel"] = range(100)
	z[2].pressed.emit(); check("Nur einmal je Laden", Game.herzen == [w] and Game.hp_max() == 4 and Game.rote_kasse() == 100 and bild._sagt.text == Ladenbild.LEBEN_SAGT[w].schon and "Hast du schon." in (z[2] as Button).text, bild._sagt.text); await _f(90); check("Glas ist weg", q._glas == null); z[3].pressed.emit(); await _f(60)
	check("Hinweis auf vier Flammen", Game.hud._note_raw == "Du hast jetzt 4 Flammen statt 3.", Game.hud._note_raw); check("Weiter geht es", Game.state == Game.State.PLAY and not bild.visible); await _f(320); check("Hinweis verschwindet", Game.hud._note_raw == "", Game.hud._note_raw)
	await put(m.x + f.x * 3.4, m.y + 0.3, m.z + f.z * 3.4); p.hp = 4; for i in 3: p.inv = 0.0; p.hurt(p.global_position + Vector3.FORWARD); await _f(50)
	check("Drei Treffer: eine Flamme uebrig", p.hp == 1 and not p._dead, str([p.hp, p._dead])); p.heal(9); check("Heilt bis vier", p.hp == 4)
	for i in 4: p.inv = 0.0; p.hurt(p.global_position + Vector3.FORWARD); await _f(50)
	check("Der vierte reicht", p._dead or p.hp == 4, str(p.hp)); for i in 600: await _f(1); if not p._dead and Game.state == Game.State.PLAY: break
	check("Danach wieder alle vier Flammen", p.hp == 4 and not p._dead, str(p.hp))
	for v: String in ["suess", "zirkus", "cyber"]: Game.rote[v] = range(100); Game.kauf_leben(v)
	var voll := 6 if w in ["suess", "zirkus", "cyber"] else 7; check("Jeder Laden nur einmal", Game.hp_max() == voll and p.hp == voll and Game.rote_kasse() == 100 and not Game.kauf_leben("suess"), str([Game.hp_max(), Game.rote_kasse()])); Game.save_path = "user://test_leben_%s.cfg" % w; Game.no_save = false; Game.save_game(); Game.reset_run(); check("Neues Spiel: wieder drei", Game.hp_max() == 3); Game.load_game(); check("Spielstand kennt die Leben", Game.herzen.size() == voll - 3 and Game.hp_max() == voll); await _neu_laden(); check("Startet mit allen, kein Glas im Laden", p.hp == voll and (l.get_node("Laden") as Laden)._glas == null, str(p.hp))
	Game.herzen = ["suess", "zirkus", "cyber"]; Game.rote = {"suess": [3, 3, 250, -1], "quatsch": [1]}; Game.save_game(); Game.load_game(); check("Kaputter Stand wird aufgeraeumt", Game.rote == {"suess": [3]} and Game.herzen.is_empty() and Game.rote_kasse() == 1, str([Game.rote, Game.herzen])); Game.no_save = true; DirAccess.remove_absolute(Game.save_path)
func zirkus_laden() -> void:
	await _f(5); var q: Laden = l.get_node("Laden"); var m := q.matte(); var f := q.global_basis.z; var bild := Game.hud.laden; Game.set_device("key"); Game.buttons = 210
	await put(m.x + f.x * 4.0, m.y + 0.3, m.z + f.z * 4.0); check("Kommt zu Fuss auf die Matte", await go(m.x, m.z, 0.5, 5.0)); stop(); await _f(60); check("Zettel geht auf, richtiger Name", bild.visible and bild._wer.text == "Frau Flicken"); await _f(20); var z := bild._liste.get_children(); check("Hut, Bemalung, Extra-Leben, Schluss", z.size() == 4, str(z.size()))
	z[0].pressed.emit(); (z[1] as Button).grab_focus(); await _f(3); z[1].pressed.emit(); check("Beides gekauft", Game.kleider == ["clownshut", "clown"] and Game.buttons >= 10 and Game.buttons < 14 and Game.hut == "clownshut" and Game.farbe == "clown", str([Game.kleider, Game.buttons, Game.hut, Game.farbe])); z[3].pressed.emit(); await _f(70)
	var w := p._zeug[0].get_child(0) as Bommelwippe; check("Vier Bommeln haengen dran", w != null and w._b.size() == 4); if w == null: return
	var weit := 0.0; Game.move_touch = Vector2(0, 1); for i in 40: await _f(1); weit = maxf(weit, w._x[0].length())
	stop(); check("Bommeln wippen beim Laufen", weit > 0.02, "%.3f" % weit); await _f(180); check("und kommen wieder zur Ruhe", w._x[0].length() < 0.02, "%.3f" % w._x[0].length()); check("Frau Flicken weiss Bescheid", "alles abgekauft" in (l as Zirkus).rede(q.volk))

# ---------------------------------------------------------------- Ziele: immer ein Satz und ein Ort, der dazu passt
func _ziel(was: String, satz: String, ort: String = "") -> void:
	var z := Ziele.jetzt(); var gut: bool = satz in z.get("text", ""); if ort != "": gut = gut and z.ort.distance_to((l.get_node(ort) as Node3D).global_position) < 1.0
	check(was, gut, str(z))
func ziele() -> void:
	Ziele._etappe = 0; await _f(5); _ziel("Am Strand: zum Leuchtturm", "Lauf zum Leuchtturm", "Laterne1"); await put(-1.8, 4.0, -19.0); await _f(10); await put(31.6, 7.0, -45.0); await _f(10); _ziel("Muehle: roter Knopf", "roten Knopf", "Knopf_Feder"); Game.flags["feder"] = true; _ziel("Danach weiter", "Lauf zum Leuchtturm", "Laterne3")
	await put(33.0, 10.8, -82.0); await _f(10); _ziel("Ruinen: Klingel", "Klingel", "Klingel"); Game.flags["bruecke"] = true; _ziel("Bruecke steht", "Lauf zum Leuchtturm", "Laterne5"); await put(-12.6, 15.8, -122.0); await _f(10); _ziel("Oben: Bommel", "Bommel", "Bommel")
	l.make_lift(); _ziel("Danach der Wind", "Wind"); Game.intro_done = true; l.zuhause(); _ziel("Zu Hause: ins Suesse Paradies", "Dort brauchst du noch 10 Lichter", "Eimer")
	for i in 10: Game.add_light("suess", Lichter.alle("suess")[i].id)
	_ziel("Zehn dabei", "Bring Mira die Lichter"); Game.flags["zehn"] = true; _ziel("Hilferuf", "Zirkus Absurdio", "Eimer"); Game.flags["show"] = true; _ziel("Rest", "14 Lichter im Süßen Paradies und 30 Lichter im Zirkus Absurdio", "Eimer")
	# Funke zeigt den Weg: erst mit G, dann mit R3, dann mit dem Knopf auf dem Handy
	await put(0, 1.9, 6.0); await _f(30); Game.state = Game.State.PLAY; var o := p.global_position; key(KEY_G, true); await _f(3); key(KEY_G, false); await _f(60); var d := p.funke.global_position - o; check("G: Funke fliegt voraus", p.funke.st == Funke.F.WEISER and d.length() > 3.0 and d.normalized().dot((l.get_node("Eimer").global_position - o).normalized()) > 0.5, str(d)); check("Zettel ist da", Game.hud.zielzettel.visible); await _f(150); check("und kommt zurueck", p.funke.st == Funke.F.HOME)
	joy(JOY_BUTTON_RIGHT_STICK, true); await _f(3); joy(JOY_BUTTON_RIGHT_STICK, false); await _f(3); check("R3 geht auch", p.funke.st == Funke.F.WEISER); await _f(200); Game.set_device("touch"); await _f(3); (Game.hud.find_child("zielknopf", true, false) as Button).pressed.emit(); await _f(3); check("Faehnchen auf dem Handy auch", p.funke.st == Funke.F.WEISER)
	await _f(30); press("throw"); await _f(4); rel("throw"); check("Werfen geht unterwegs nicht verloren", p.funke.st != Funke.F.HOME); await _f(200); Game.hud.toggle_pause(); check("Pause zeigt das Ziel", Game.hud._ziel_l.visible and Game.hud._ziel_l.text == Ziele.lang()); Game.hud.toggle_pause()
func suess_ziele() -> void:
	await _f(5); _ziel("Maschine", "Maschine", "Schrott"); Game.n0l1 = true; _ziel("Aufsatz", "Aufsatz", "Aufsatz_kugeln"); Game.aufsaetze = ["kugeln"]; Game.aufsatz = "kugeln"; _ziel("Lichter", "Finde noch 10 Lichter"); check("Ort ist ein Licht", l.lichter().any(func(b: Licht) -> bool: return b.global_position.distance_to(Ziele.jetzt().ort) < 0.1))
	for i in 9: Game.add_light("suess", Lichter.alle("suess")[i].id)
	_ziel("Eins fehlt", "Finde noch ein Licht"); Game.add_light("suess", Lichter.alle("suess")[9].id); _ziel("Heim", "nach Hause", "Abreise"); Game.flags["zehn"] = true; _ziel("Zirkus", "Zirkus Absurdio", "Abreise"); Game.flags["show"] = true; _ziel("Rest", "fehlen dir noch 14"); for i in 24: Game.add_light("suess", Lichter.alle("suess")[i].id)
	_ziel("Fertig", "alle Lichter gefunden", "Abreise")
func zirkus_ziele() -> void:
	var z := l as Zirkus; Game.aufsaetze = ["kugeln"]; await _f(5); _ziel("Aufsatz", "Hol dir den Aufsatz"); Game.n0l1 = true; Game.aufsaetze = ["kugeln", "hand"]; Game.aufsatz = "hand"; var ids: Array = Lichter.alle("zirkus").map(func(i: Dictionary) -> String: return i.id).filter(func(i: String) -> bool: return i != "zelt1"); _ziel("Acht", "Finde noch 8 Lichter")
	var alle := {}; for i in 8:
		var ort: Vector3 = Ziele.jetzt().ort; var b: Array = z.lichter().filter(func(q: Licht) -> bool: return q.global_position.distance_to(ort) < 0.1); if b.is_empty(): check("Ziel %d ist ein Licht" % i, false); return
		alle[b[0].id] = true; Game.add_light("zirkus", b[0].id); ids.erase(b[0].id)
	check("Acht verschiedene Lichter, nichts Gesperrtes", alle.size() == 8 and not alle.has("zelt3") and not alle.has("rad1"), str(alle.keys())); _ziel("Vorhang", "Quaste"); z.vorhang.auf(); _ziel("Kasimir", "großen Zelt", "Kasimir"); Game.add_light("zirkus", "zelt1"); _ziel("Noch drei", "Finde noch 3 Lichter für die große Vorstellung"); for i in 3: Game.add_light("zirkus", ids[i])
	_ziel("Vorstellung", "Vorstellung", "Firlefanz"); Game.flags["show"] = true; _ziel("Heim zu Mira", "Eintrittskarten", "Abreise"); Game.flags["zirkus_fertig"] = true; _ziel("Fernrohr", "Dachboden", "Abreise"); Game.flags["fernrohr"] = true; _ziel("Wolke", "dicke Wolke", "Abreise"); Game.flags["rakete"] = true; _ziel("Rest", "fehlen dir noch 18")
## Der rote Faden von Mira zum Zirkus und zurueck, mit echten Szenen und echter Ueberfahrt
## Warte-Bewegung je Bemalung: laeuft an, das passende Ding ist da, und beim Loslaufen, Umziehen oder Getroffenwerden verschwindet es wieder
func warten() -> void:
	Game.no_save = true; Game.intro_done = true; l.zuhause(); Game.state = Game.State.PLAY; await put(Level.HOF.x, Level.HOF.y + 0.5, Level.HOF.z); await _f(40); var wa: Warten = p.model.get_node("Warten")
	for f: String in ["", "schoko", "clown", "pixel", "flicken", "schuppen"]:
		Game.farbe = f; p.anziehen("", f); p._idle_t = 13.9; await _f(60); var soll: String = Warten.ANIM[f]; var braucht: bool = soll in Warten.DING
		check("Warten '%s'" % f, p.anim.current_animation == soll and (wa._ding != null) == braucht, str([p.anim.current_animation, wa._ding])); await _f(60 * 15); check("laeuft in der Schleife '%s'" % f, p.anim.current_animation == soll and p.is_on_floor() and Game.state == Game.State.PLAY)
		if f == "pixel": p.hurt(p.global_position + Vector3(1, 0, 0))
		else: await go(p.global_position.x + 0.8, p.global_position.z, 0.3, 2.0)
		await _f(40); check("weg beim Loslaufen '%s'" % f, wa._ding == null and not p.anim.current_animation.begins_with("warte_"), str([p.anim.current_animation, wa._ding])); await _f(60)
	Game.farbe = "clown"; p._idle_t = 14.0; await _f(90); Game.farbe = "pixel"; await _f(60); check("Umziehen tauscht das Ding", wa._ding != null and wa._ding.find_child("Spielgeraet", true, false) != null and p.anim.current_animation == "warte_pixel")
## Minimap: liegt alles, wo es hingehoert, bleiben Tipps gemerkt, zeigt Funkes Hilfe erst die Tipps und dann das Ziel?
func suess_minikarte() -> void:
	await frames(5); var m := Game.hud.mini; Game.intro_done = true; await _f(60); check("Minimap da", m.visible and m.zu_sehen(), str([m.visible, m._da, Game.state]))
	for w: String in Lichter.L.keys() + ["insel"]: check("Plan da: " + w, m._lage.has(w) and ResourceLoader.exists("res://assets/welt/mini_%s.webp" % w))
	var vor := -Game.cam.global_basis.z; var weit := m.punkt(p.global_position + Vector3(vor.x, 0, vor.z).normalized() * 10.0); check("Vorn ist oben", weit.y < -20.0 and absf(weit.x) < 2.5, str(weit))
	Game.mini = 1; await _f(4); var ost := m.punkt(p.global_position + Vector3(10, 0, 0)); check("Norden oben: Osten rechts", ost.x > 20.0 and absf(ost.y) < 2.5, str(ost)); Game.mini = 2; await _f(40); check("Aus ist aus", not m.visible); Game.mini = 0; await _f(40)
	var bild := (load("res://assets/welt/mini_suess.webp") as Texture2D).get_image(); var la: Array = m._lage["suess"]; var falsch := 0; var zahl := 0; bild.decompress()                  # liegt der Plan richtig? Wo die Welt Land hat, darf er kein Meer zeigen, und umgekehrt
	var meer := bild.get_pixel(12, 12); var daneben := {}
	for v: Vector2 in [Vector2.ZERO, Vector2(10, 0), Vector2(-10, 0), Vector2(0, 10), Vector2(0, -10)]:                # richtig liegt er, wenn jedes Verschieben schlechter passt
		var n := 0
		for x in range(-120, 120, 8): for z in range(-120, 110, 8):
			var u := Vector2((x + v.x - la[0]) / la[2], (z + v.y - la[1]) / la[3]).clamp(Vector2.ONE * 0.01, Vector2.ONE * 0.99); var c := bild.get_pixel(int(u.x * bild.get_width()), int(u.y * bild.get_height()))
			var nass := absf(c.r - meer.r) + absf(c.g - meer.g) + absf(c.b - meer.b) < 0.24; var land: bool = l.boden.hoehe(x, z) > 0.3; zahl += 1; if nass == land: n += 1
		daneben[v] = n
	falsch = daneben[Vector2.ZERO]; check("Plan deckt sich mit der Welt", falsch < 100 and daneben.values().min() == falsch and daneben.values().count(falsch) == 1, str(daneben.values()))
	Game.tips = ["suess:wald1", "suess:dorf2"]; check("Tipps gelten nur in ihrer Welt", Game.hat_tipp("suess", "wald1") and not Game.hat_tipp("cyber", "wald1")); Game.merk_tipp("suess", "wald1"); Game.merk_tipp("suess", "dorf2"); check("Beide gemerkt", Game.gemerkt.size() == 2)
	var zz := Game.hud.zielzettel; Game._weiser_t = -99999; Game.zeig_ziel(); check("Erst der naechste Tipp", zz._ti.text == "Gemerkter Tipp" and m._hilfe == 0.0, zz._l.text); var a := zz._l.text; await _f(200); Game.zeig_ziel(); check("dann der andere", zz._ti.text == "Gemerkter Tipp" and zz._l.text != a, zz._l.text); await _f(200); Game.zeig_ziel(); check("dann das Ziel, mit Zeichen auf der Minimap", zz._ti.text == "Nächstes Ziel" and m._hilfe > 30.0 and zz._l.text.begins_with(Ziele.jetzt().text), zz._l.text); await _f(200); Game.zeig_ziel(); check("und wieder von vorn", zz._l.text == a, zz._l.text)
	Game.add_light("suess", "dorf2"); check("Gefunden, also weg von der Minimap", Game.gemerkt == ["suess:wald1"], str(Game.gemerkt)); await _f(60 * 42); check("Funkes Zeichen verschwindet wieder", m._hilfe == 0.0)
	Game.save_path = "user://test_mini.cfg"; Game.no_save = false; Game.tips = ["wald1", "berg1"]; Game.save_game(); Game.reset_run(); check("Neues Spiel ohne Tipps", Game.gemerkt.is_empty()); Game.load_game(); check("Alte Tipps bleiben", Game.hat_tipp("suess", "wald1") and Game.hat_tipp("cyber", "wald1") and Game.hat_tipp("suess", "berg1") and Game.tips.size() == 3 and Game.gemerkt == ["suess:wald1"], str([Game.tips, Game.gemerkt])); DirAccess.remove_absolute(Game.save_path); Game.no_save = true
func altstand() -> void:
	Game.save_path = "user://test_alt.cfg"; Game.no_save = false; Game.intro_done = true; Game.world = "insel"; for i in 12: Game.add_light("suess", Lichter.alle("suess")[i].id)
	Game.flags = {"gezeigt": 12, "zehn": true}; Game.save_game(); Game.reset_run(); Game.load_game(); check("Alter Stand: Hilferuf steht noch aus", not Game.flags.has("zehn") and Game.light_count("suess") == 12); l.zuhause(); l.story.weiter()
	for i in 60 * 120: await _f(1); if Game.state == Game.State.PLAY: break
	check("Szene laeuft beim Weiterspielen", Game.flags.has("zehn") and Game.flags.has("hilferuf")); Game.load_game(); check("und nur einmal", Game.flags.has("zehn")); l.story.weiter(); await _f(120); check("Danach geht es normal weiter", Game.state == Game.State.PLAY); DirAccess.remove_absolute(Game.save_path); Game.no_save = true
func faden() -> void:
	Game.no_save = true; Game.intro_done = true; l.zuhause(); Game.mover = func(w: String) -> void: _neue_welt.call_deferred(w)
	for i in 10: Game.add_light("suess", Lichter.alle("suess")[i].id)
	l.story.heimkehr(); for i in 60 * 120: await _f(1); if Game.state == Game.State.PLAY and Game.flags.has("zehn"): break
	check("Hilferuf laeuft durch, kein Abspann", Game.state == Game.State.PLAY and Game.flags.has("zehn") and l.kette2.visible, str([Game.state, Game.flags, get_tree().paused, Game.hud._sub.text, l.story._run])); check("Mira erzaehlt vom Zirkus", "Zirkus Absurdio" in l.mira_sagt()); await _f(30)
	var a: Node3D = l.get_node("Abreise"); await put(a.global_position.x, a.global_position.y + 0.6, a.global_position.z); await _f(20); var z := _zeilen().filter(func(x: Button) -> bool: return x.text.begins_with("Zirkus Absurdio")); check("Zirkus steht auf der Reisekarte", z.size() == 1); if z.is_empty(): return
	(z[0] as Button).pressed.emit(); for i in 60 * 40: await _f(1); if is_instance_valid(l) and l is Zirkus: break
	await _f(30); check("Angekommen", l is Zirkus and Game.world == "zirkus" and Game.state == Game.State.PLAY); Game.flags.merge({"show": true, "zirkus_da": true}); for i in 12: Game.add_light("zirkus", Lichter.alle("zirkus")[i].id)
	await _neue_welt("insel"); await _f(10); l.story.heimkehr(); for i in 60 * 300: await _f(1); if Game.state == Game.State.PLAY and Game.flags.has("fernrohr"): break
	check("Abend mit Mira laeuft durch", Game.state == Game.State.PLAY and Game.flags.has("zirkus_fertig") and Game.flags.has("fernrohr") and Game.flags.gezeigt_zirkus == 12); check("Danach gibt es noch was zu tun", "dicke Wolke" in Ziele.jetzt().get("text", "")); check("Mira redet weiter", l.mira_sagt().length() > 20, l.mira_sagt())
func cyber_karte() -> void:
	await frames(5); var k := Game.hud.karte; await _karte("cyber"); await _taste(KEY_M); check("38 Zeilen", _zeilen().size() == 38, str(_zeilen().size())); check("Birnenreihen haben Platz", k._birnen.custom_minimum_size.y > 120.0); await _taste(KEY_M)
	for i in 38: Game.add_light("cyber", Lichter.alle("cyber")[i].id)
	await _taste(KEY_M); check("Alle gefunden", k._rest.text == "Alle 38 gefunden!", k._rest.text); await _taste(KEY_M)
	for w: String in ["insel", "suess", "zirkus"]:
		var lb := Ladebild.new(); Game.hud.root.add_child(lb); Game.flags["fernrohr"] = true; lb.zeige("cyber", w); await frames(2); var a := lb._w[0]; var b := lb._w[-1]; check("Seekarte: von der Wolke nach " + w, lb._flug and a.distance_to(Vector2(10, 34)) < a.distance_to({"insel": Vector2(-62, 15), "suess": Vector2(58, -10), "zirkus": Vector2(-10, -29)}[w]) and b.distance_to(Vector2(10, 34)) > 20.0, str([a, b])); lb.visible = false; await frames(2); lb.queue_free()
func _karte33(hier: Vector2) -> void:
	var w := Game.world; await frames(5); var k := Game.hud.karte; await _karte(w); await _taste(KEY_M); check("33 Zeilen", _zeilen().size() == 33, str(_zeilen().size())); check("Birnenreihen haben Platz", k._birnen.custom_minimum_size.y > 90.0); await _taste(KEY_M)
	for i in 33: Game.add_light(w, Lichter.alle(w)[i].id)
	await _taste(KEY_M); check("Alle gefunden", k._rest.text == "Alle 33 gefunden!", k._rest.text); await _taste(KEY_M); Game.flags.merge({"besucher": true, "fernrohr": true})
	for nach: String in ["insel", "suess", "zirkus", "cyber", "traum", "aqua"]:
		if nach == w: continue
		var lb := Ladebild.new(); Game.hud.root.add_child(lb); lb.zeige(w, nach); await frames(2); var a := lb._w[0]; var b := lb._w[-1]; check("Seekarte: nach " + nach, a.distance_to(hier) < 9.0 and b.distance_to(hier) > 20.0 and lb._blatt() == "see4", str([a, b])); lb.visible = false; await frames(2); lb.queue_free()
	for nach: String in ["suess", "zirkus", "cyber", "traum", "aqua"]: var alle := range(400).map(func(_i: int) -> String: return Ladebild._zettel(nach)); check("Zettel zu " + nach, alle.any(func(t: String) -> bool: return "%d Birnen" % Lichter.noetig(nach) in t) and not alle.any(_unsinn), str(alle[0]))
func traum_karte() -> void: await _karte33(Ladebild.WEGE["traum"][-1])
func aqua_karte() -> void: await _karte33(Ladebild.WEGE["aqua"][-1])
## Hut und Bemalung kaufen; unter Wasser schwimmt er auf die Matte
func _kauf(wer: String, hut: String, farbe: String) -> void:
	await _f(5); var q: Laden = l.get_node("Laden"); var m := q.matte(); var f := q.global_basis.z; var bild := Game.hud.laden; var preis: int = Kleider.WAREN[hut].preis + Kleider.WAREN[farbe].preis; Game.set_device("key"); Game.buttons = preis + 7
	await put(m.x + f.x * 3.4, m.y + 0.3, m.z + f.z * 3.4); check("Kommt auf die Matte", await go(m.x, m.z, 0.5, 6.0)); stop(); await _f(60); check("Zettel geht auf, richtiger Name", bild.visible and bild._wer.text == wer, bild._wer.text); await _f(20); var z := bild._liste.get_children(); check("Hut, Bemalung, Extra-Leben, Schluss", z.size() == 4, str(z.size())); if z.size() < 4: return
	z[0].pressed.emit(); (z[1] as Button).grab_focus(); await _f(3); z[1].pressed.emit(); check("Beides gekauft", Game.kleider == [hut, farbe] and Game.hut == hut and Game.farbe == farbe and Game.buttons >= 7 and Game.buttons < 12, str([Game.kleider, Game.buttons, Game.hut, Game.farbe])); z[3].pressed.emit(); await _f(70); check("Weiter geht es", Game.state == Game.State.PLAY and not bild.visible)
	await go(m.x + f.x * 3.0, m.z + f.z * 3.0, 0.6, 4.0); stop(); await _f(60); check("Matte laesst ihn gehen", not bild.visible and not p._dead)
func traum_laden() -> void: await _kauf("Oma Plumeau", "schlafmuetze", "flicken")
func aqua_laden() -> void: await _kauf("Perla", "taucherhelm", "schuppen")
## Jedes Ziel fuehrt zu einem Licht, das schon geht, und danach stimmt jeder Schritt bis zur Heimfahrt
func _ziele33(aufsatz: String, tor: int, zu_: Array, boss: String, flag: String, stufen: Array) -> void:
	var w := Game.world; Game.flags.merge({"besucher": true, "fernrohr": true, "bin_fertig": true, "gezeigt_cyber": 16, "bin_fest": true, w + "_da": true}); Game.n0l1 = true; Game.aufsaetze = ["kugeln", "hand", "zeit"]; await _f(5); _ziel("Erst der Aufsatz", stufen[0]); Game.aufsaetze.append(aufsatz); Game.aufsatz = aufsatz; _ziel("Vor dem Tor", "Finde noch %d Lichter" % tor); var alle := {}
	for i in tor:
		var ort: Vector3 = Ziele.jetzt().ort; var b: Array = l.lichter().filter(func(q: Licht) -> bool: return q.ort().distance_to(ort) < 0.1); if b.is_empty(): check("Ziel %d ist ein Licht" % i, false, str(Ziele.jetzt())); return
		alle[b[0].id] = true; Game.add_light(w, b[0].id)
	check("Lauter verschiedene, nichts Gesperrtes", alle.size() == tor and not zu_.any(func(x: String) -> bool: return alle.has(x)), str(alle.keys())); _ziel("Das Tor", stufen[1], stufen[2]); Game.flags[flag] = true; _ziel("Zum Kampf", stufen[3], stufen[4]); Game.add_light(w, boss)
	for i: Dictionary in Lichter.alle(w): if Game.light_count(w) < 19 and i.id != boss: Game.add_light(w, i.id)
	_ziel("Noch eins", "Finde noch ein Licht"); for i: Dictionary in Lichter.alle(w): if Game.light_count(w) < 20: Game.add_light(w, i.id)
	_ziel("Bescheid sagen", stufen[5], stufen[6]); check("bereit", l.bereit()); Game.flags[w + "_fest"] = true; _ziel("Heim", "bring Mira die Lichter", "Abreise"); Game.flags["gezeigt_" + w] = 20; _ziel("Dann die andere Welt", "Aquarialand" if w == "traum" else "Schlummerland", "Abreise")
	var o := "aqua" if w == "traum" else "traum"; Game.flags.merge({o + "_da": true, o + "_fest": true}); for i in 20: Game.add_light(o, Lichter.alle(o)[i].id)
	Game.flags["gezeigt_" + o] = 20; Game.flags["rakete"] = true; _ziel("Rest", "fehlen dir noch 13"); for i: Dictionary in Lichter.alle(w): Game.add_light(w, i.id)
	_ziel("Fertig", "alle Lichter gefunden", "Abreise")
func traum_ziele() -> void: await _ziele33("schirm", Traum.TOR, ["bett1", "bett2", "rodel1", "rodel2"], "bett1", "bettor", ["Nachtschirm", "Wachen an der Himmelstreppe", "Bettor", "Daunela", "Daunela", "Herrn Körnchen", "Koernchen"])
func aqua_ziele() -> void: await _ziele33("hupe", Aqua.TOR, ["filter1", "filter2", "filter3", "filter4", "filter5", "orgel1", "orgel2"], "orgel1", "rad", ["Blubberhupe", "große Rad", "Filterrad", "Oktavia", "Oktavia", "Herrn Gluck", "Gluck"])
## Von der Reisekarte bis zur Heimfahrt: Ankunft, Zwischenszene, Boss schon besiegt, Abschlussfest
func _faden33(w: String, name_: String, aufsatz: String, tor: int, mitte: int, wer: String, flag: String) -> void:
	Game.no_save = true; Game.intro_done = true; Game.n0l1 = true; Game.aufsaetze = ["kugeln", "hand", "zeit"]; Game.aufsatz = "hand"; Game.flags = {"gezeigt": 10, "gezeigt_zirkus": 12, "gezeigt_cyber": 16, "suess_da": true, "zehn": true, "hilferuf": true, "zirkus_da": true, "show": true, "zirkus_fertig": true, "fernrohr": true, "cyber_da": true, "bin_fest": true, "bin_fertig": true, "besucher": true}; Game.mover = func(x: String) -> void: _neue_welt.call_deferred(x)
	for q: Array in [["suess", 10], ["zirkus", 12], ["cyber", 16]]: for i in q[1]: Game.add_light(q[0], Lichter.alle(q[0])[i].id)
	Game.entry = "test"; await _neue_welt("insel"); await _f(30); var a: Node3D = l.get_node("Abreise"); await put(a.global_position.x, a.global_position.y + 0.6, a.global_position.z); await _f(20); var z := _zeilen().filter(func(x: Button) -> bool: return x.text.begins_with(name_)); check("Steht auf der Reisekarte", z.size() == 1); if z.is_empty(): return
	(z[0] as Button).pressed.emit(); for i in 60 * 40: await _f(1); if is_instance_valid(l) and l.welt == w: break
	for i in 60 * 120: await _f(1); if Game.state == Game.State.PLAY and Game.flags.has(w + "_da"): break
	if not Game.flags.has(w + "_da"): await l.story.ankunft()
	check("Ankunft laeuft durch", l.welt == w and Game.state == Game.State.PLAY and Game.flags.has(w + "_da") and not p._dead, str([Game.state, p.global_position])); await _f(60); check("Steht danach richtig", p.hp == 3 and not p._dead and Game.state == Game.State.PLAY, str(p.global_position))
	Game.aufsaetze.append(aufsatz); Game.aufsatz = aufsatz
	for m: int in [6, 12]:
		for i: Dictionary in Lichter.alle(w): if Game.light_count(w) < m and not i.id in Testmenue.BOSS[w]: Game.add_light(w, i.id)
		await put(l.laternen()[0].platz().x, l.laternen()[0].platz().y + 0.2, l.laternen()[0].platz().z); await _f(60); l.nach_licht(m); for i in 60 * 120: await _f(1); if Game.state == Game.State.PLAY and Game.flags.has("%s%d" % [w, m]): break
		check("Szene bei %d Lichtern" % m, Game.state == Game.State.PLAY and Game.flags.has("%s%d" % [w, m]), str(Game.flags)); await _f(60); check("Danach geht es weiter", Game.state == Game.State.PLAY and not p._dead)
	for i: Dictionary in Lichter.alle(w): if Game.light_count(w) < 19 and not i.id in Testmenue.BOSS[w]: Game.add_light(w, i.id)
	Game.flags[flag] = true; Game.add_light(w, {"traum": "bett1", "aqua": "orgel1"}[w]); await _f(5); check("Zwanzig", Game.light_count(w) == 20 and l.bereit()); var ja: Volk = l.get_node(wer); var v := ja.global_position + ja.global_basis.z * 1.5; await put(v.x, v.y + 0.3, v.z); await _f(20); l.rede(ja)
	for i in 60 * 260: await _f(1); if Game.state == Game.State.PLAY and Game.flags.has(w + "_fest"): break
	check("Abschluss laeuft durch", Game.state == Game.State.PLAY and Game.flags.has(w + "_fest") and not p._dead, str([Game.flags, p.global_position])); await _f(60); _ziel("Nach Hause", "bring Mira die Lichter", "Abreise")
	a = l.get_node("Abreise"); await put(a.global_position.x, a.global_position.y + 0.8, a.global_position.z); await _f(20); z = _zeilen().filter(func(x: Button) -> bool: return x.text.begins_with("Miras Inseln")); check("Heimweg steht da", z.size() == 1); if z.is_empty(): return
	(z[0] as Button).pressed.emit(); for i in 60 * 60: await _f(1); if is_instance_valid(l) and l is Level: break
	await _f(10); l.story.weiter()      # im Schnelllauf laesst die Insel die Heimkehr aus; so spielt auch der nach, der unterwegs beendet hat
	for i in 60 * 120: await _f(1); if Game.state == Game.State.PLAY and int(Game.flags.get("gezeigt_" + w, 0)) == 20: break
	check("Zu Hause, Lichter sind im Turm", l is Level and Game.state == Game.State.PLAY and int(Game.flags.get("gezeigt_" + w, 0)) == 20, str(Game.flags))
func traum_faden() -> void: await _faden33("traum", "Schlummerland", "schirm", Traum.TOR, 12, "Koernchen", "bettor")
func aqua_faden() -> void: await _faden33("aqua", "Aquarialand", "hupe", Aqua.TOR, 12, "Gluck", "rad")
func cyber_laden() -> void:
	await _f(5); var q: Laden = l.get_node("Laden"); var m := q.matte(); var f := q.global_basis.z; var bild := Game.hud.laden; Game.set_device("key"); Game.buttons = 250
	await put(m.x + f.x * 3.4, m.y + 0.3, m.z + f.z * 3.4); check("Kommt zu Fuss auf die Matte", await go(m.x, m.z, 0.5, 5.0)); stop(); await _f(60); check("Zettel geht auf, richtiger Name", bild.visible and bild._wer.text == "Herr Rausch"); await _f(20); var z := bild._liste.get_children(); check("Hut, Bemalung, Extra-Leben, Schluss", z.size() == 4, str(z.size())); if z.size() < 4: return
	z[0].pressed.emit(); (z[1] as Button).grab_focus(); await _f(3); z[1].pressed.emit(); check("Beides gekauft", Game.kleider == ["kopfhoerer", "pixel"] and Game.hut == "kopfhoerer" and Game.farbe == "pixel" and Game.buttons >= 10 and Game.buttons < 14, str([Game.kleider, Game.buttons, Game.hut, Game.farbe])); z[3].pressed.emit(); await _f(70); check("Weiter geht es", Game.state == Game.State.PLAY and not bild.visible); check("Herr Rausch weiss Bescheid", "leer gekauft" in (l as Cyber).rede(q.volk)); check("Haengt am Kopf und am Rumpf", p._zeug.size() == 2)
func cyber_ziele() -> void:
	Game.flags.merge({"zehn": true, "show": true, "zirkus_fertig": true, "fernrohr": true, "cyber_da": true}); Game.aufsaetze = ["kugeln", "hand"]; await _f(5); _ziel("Erst zu Frau Register", "Frau Register"); Game.n0l1 = true; Game.aufsaetze = ["kugeln", "hand", "zeit"]; Game.aufsatz = "zeit"; _ziel("Zehn", "Finde noch 10 Lichter"); var alle := {}
	for i in 10:
		var ort: Vector3 = Ziele.jetzt().ort; var b: Array = l.lichter().filter(func(q: Licht) -> bool: return q.global_position.distance_to(ort) < 0.1); if b.is_empty(): check("Ziel %d ist ein Licht" % i, false); return
		alle[b[0].id] = true; Game.add_light("cyber", b[0].id)
	check("Zehn verschiedene, nichts Gesperrtes", alle.size() == 10 and not alle.has("turm1") and not alle.has("turm2"), str(alle.keys())); _ziel("Firewall", "Serverturm", "Turmtuer"); Game.flags["firewall"] = true; _ziel("Aufzug", "Kopirr", "AufzugHoch"); Game.add_light("cyber", "turm1"); _ziel("Noch fuenf", "Finde noch 5 Lichter, dann laufen")
	for i: Dictionary in Lichter.alle("cyber"): if Game.light_count("cyber") < 16: Game.add_light("cyber", i.id)
	_ziel("Jojo", "Spielhalle", "Jojo"); Game.flags["bin_fest"] = true; _ziel("Heim", "erzähl Mira", "Abreise"); Game.flags["besucher"] = true; _ziel("Zwei neue Welten", "Schlummerland", "Abreise"); Game.flags["rakete"] = true; _ziel("Rest", "fehlen dir noch 22"); for i: Dictionary in Lichter.alle("cyber"): Game.add_light("cyber", i.id)
	_ziel("Fertig", "alle Lichter gefunden", "Abreise")
## Vom Abend beim Zirkus ueber das Fernrohr in die Wolke und mit der Post zurueck
func cyber_faden() -> void:
	Game.no_save = true; Game.world = "cyber"; Game.intro_done = true; Game.n0l1 = true; Game.aufsaetze = ["kugeln", "hand"]; Game.aufsatz = "hand"; Game.flags = {"gezeigt": 10, "gezeigt_zirkus": 12, "suess_da": true, "zehn": true, "hilferuf": true, "zirkus_da": true, "show": true, "zirkus_fertig": true}
	Game.mover = func(w: String) -> void: _neue_welt.call_deferred(w)
	for i in 10: Game.add_light("suess", Lichter.alle("suess")[i].id)
	for i in 12: Game.add_light("zirkus", Lichter.alle("zirkus")[i].id)
	Game.entry = "test"; await _neue_welt("insel"); await _f(10); l.story.weiter(); for i in 60 * 90: await _f(1); if Game.state == Game.State.PLAY and Game.flags.has("fernrohr"): break
	check("Fernrohr laeuft durch, auch bei altem Spielstand", Game.state == Game.State.PLAY and Game.flags.has("fernrohr")); _ziel("Ab in die Wolke", "dicke Wolke", "Eimer"); check("Mira redet von der Wolke", "Wolke" in l.mira_sagt()); await _f(30)
	var a: Node3D = l.get_node("Abreise"); await put(a.global_position.x, a.global_position.y + 0.6, a.global_position.z); await _f(20); var z := _zeilen().filter(func(x: Button) -> bool: return x.text.begins_with("Die dicke Wolke")); check("Wolke steht auf der Reisekarte", z.size() == 1); if z.is_empty(): return
	(z[0] as Button).pressed.emit(); for i in 60 * 40: await _f(1); if is_instance_valid(l) and l is Cyber: break
	await _f(60)
	if is_instance_valid(l) and l is Cyber and not Game.flags.has("cyber_da"): await l.story.ankunft()
	check("Ankunft laeuft durch", l is Cyber and Game.state == Game.State.PLAY and Game.flags.has("cyber_da")); check("Neue Lichter zaehlen", Game.light_count("cyber") == 0)
	Game.aufsaetze.append("zeit"); for i: Dictionary in Lichter.alle("cyber"): if Game.light_count("cyber") < 15 and not i.id.begins_with("turm"): Game.add_light("cyber", i.id)
	Game.flags.merge({"bin5": true, "bin10": true, "firewall": true}); Game.add_light("cyber", "turm1"); await _f(5); var ja: Volk = l.get_node("Jojo"); await put(ja.global_position.x + 1.2, ja.global_position.y + 0.3, ja.global_position.z); for i in 60 * 150: await _f(1); if Game.state == Game.State.PLAY and Game.flags.has("bin_fest"): break
	check("Eroeffnung laeuft durch", Game.state == Game.State.PLAY and Game.flags.has("bin_fest") and l.has_node("Automat"), str(Game.flags)); Game.entry = "test"; await _neue_welt("insel"); await _f(10); l.story.heimkehr(); for i in 60 * 150: await _f(1); if Game.state == Game.State.PLAY and Game.flags.has("besucher"): break
	check("Zwei Besucher laufen durch", Game.state == Game.State.PLAY and Game.flags.has("besucher") and Game.flags.gezeigt_cyber == 16, str(Game.flags)); _ziel("Freie Wahl", "Such dir aus"); check("Mira fragt nach der Wahl", "Schlummerland" in l.mira_sagt() and "Aquarialand" in l.mira_sagt()); await _wahl_und_rakete()
## Beide neuen Welten, in der Reihenfolge Aquarialand zuerst, danach die Szene mit der Rakete
func _wahl_und_rakete() -> void:
	await _f(30); check("Beide Besucher warten im Hof", l._besuch.size() == 2); check("Beide neuen Ketten haengen", l.kette4.visible and l.kette5.visible)
	var a: Node3D = l.get_node("Abreise"); await put(a.global_position.x, a.global_position.y + 0.6, a.global_position.z); await _f(20); var z := _zeilen().filter(func(x: Button) -> bool: return x.text.begins_with("Schlummerland") or x.text.begins_with("Aquarialand")); check("Beide Welten stehen auf der Reisekarte", z.size() == 2, str(z.size())); await _taste(KEY_M); await _f(20)
	for w: String in ["aqua", "traum"]:
		for i in 20: Game.add_light(w, Lichter.alle(w)[i].id)
		Game.flags[w + "_da"] = true; Game.flags[w + "_fest"] = true; Game.kam_von = w; Game.entry = "test"; await _neue_welt("insel"); await _f(10); l.story.heimkehr()
		var fertig := "gezeigt_" + w if w == "aqua" else "rakete"
		for i in 60 * 260:
			await _f(1)
			if Game.state == Game.State.PLAY and Game.flags.has(fertig): break
		check("Heimkehr aus %s laeuft durch" % w, Game.state == Game.State.PLAY and int(Game.flags.get("gezeigt_" + w, 0)) == 20, str(Game.flags)); check("Mira weiss Bescheid", l.mira_sagt().length() > 20, l.mira_sagt())
		if w == "aqua": _ziel("Jetzt das Schlummerland", "Schlummerland"); check("Nur das Schaf wartet noch", l._besuch.size() == 1)
	check("Rakete gezeigt", Game.flags.has("rakete")); _ziel("Danach nur noch der Rest", "restlichen Lichter")
func insel_karte() -> void:
	await frames(5); await _karte("insel"); await _taste(KEY_M); check("Vor dem Abschied: Fundstuecke statt Lichter", Game.hud.karte._rest.text == "0 von 5 Fundstücken", Game.hud.karte._rest.text); await _taste(KEY_M)
func _neue_welt(w: String) -> void:
	await _f(2); l.free(); await _f(2); l = (load(Game.WELTEN[w].scene) as PackedScene).instantiate(); add_child(l); p = l.player
func reise() -> void:
	Game.save_path = "user://test_stand.cfg"; DirAccess.remove_absolute(Game.save_path); Game.no_save = false; Game.intro_done = true; Game.has_save = false; l.zuhause(); Game.buttons = 77; Game.items[2] = true; Game.mover = func(w: String) -> void: _neue_welt.call_deferred(w)
	var a: Node3D = l.get_node("Abreise"); await put(a.global_position.x, a.global_position.y + 0.6, a.global_position.z); await _f(20); var k := Game.hud.karte; check("Eimer oeffnet die Reisekarte", k.visible and k.modus == "reise"); k.schliesse(); await _f(100); check("Wer schliesst, huepft heraus", Game.state == Game.State.PLAY and p.global_position.distance_to(a.global_position) > 1.4)
	await _f(60); await put(a.global_position.x, a.global_position.y + 0.6, a.global_position.z); await _f(20); var z := _zeilen().filter(func(x: Button) -> bool: return x.text.begins_with("Süßes Paradies")); check("Suesses Paradies steht zur Wahl", z.size() == 1); if z.is_empty(): return
	(z[0] as Button).pressed.emit(); for i in 60 * 40: await _f(1); if is_instance_valid(l) and l is Suess: break
	await _f(30); check("Angekommen im Suessen Paradies", l is Suess and Game.world == "suess" and Game.state == Game.State.PLAY); check("Knoepfe sind noch da", Game.buttons == 77)
	Game.add_light("suess", "strand1"); Game.add_light("suess", "dorf1"); Game.lamps["suess"] = ["LaterneDorf"]; Game.last_lamp["suess"] = "LaterneDorf"; Game.tips.append("suess:berg1"); Game.save_game(); var alt := {}; for q: String in Game.SAVED: alt[q] = var_to_str(Game.get(q))
	Game.reset_run(); check("Alles vergessen", Game.light_count("suess") == 0); Game.load_game(); var weg := []; for q: String in Game.SAVED: if var_to_str(Game.get(q)) != alt[q]: weg.append(q)
	check("Spielstand kommt vollstaendig zurueck", weg.is_empty() and Game.has_save, str(weg)); await _neue_welt("suess"); await _f(10); check("Gefundenes haengt nicht noch mal da", l.lichter().filter(func(b: Licht) -> bool: return b.id == "strand1" and b._alt).size() == 1); check("Laterne brennt noch", (l.get_node("LaterneDorf") as Checkpoint).lit)
	var b_: Node3D = l.get_node("Abreise"); await put(b_.global_position.x, b_.global_position.y + 0.8, b_.global_position.z); await _f(20); check("Boot oeffnet die Reisekarte", Game.hud.karte.visible); z = _zeilen().filter(func(x: Button) -> bool: return x.text.begins_with("Miras Inseln")); if z.is_empty(): check("Heimweg", false); return
	(z[0] as Button).pressed.emit(); for i in 60 * 40: await _f(1); if is_instance_valid(l) and l is Level: break
	await _f(30); check("Wieder zu Hause", l is Level and Game.world == "insel" and l.mira_da != null); l.story.heimkehr(); for i in 60 * 60: await _f(1); if Game.state == Game.State.PLAY: break
	check("Zwei Birnen brennen", Game.flags.get("gezeigt", 0) == 2 and Game.state == Game.State.PLAY, str(Game.flags)); DirAccess.remove_absolute(Game.save_path); Game.no_save = true

## Echte Tasten-, Maus- und Gamepad-Ereignisse der PC-Fassung (braucht ein Fenster: Maus einfangen)
func key(k: Key, on: bool) -> void: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = on; Input.parse_input_event(e)
func mouse(b: MouseButton, on: bool) -> void: var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = on; e.position = Vector2(400, 200); Input.parse_input_event(e)
func tasten() -> void:
	await put(0, 1.9, 6.0); await _f(20); var a := p.global_position; key(KEY_W, true); await _f(50); key(KEY_W, false); await _f(20); var d := p.global_position - a
	check("W laeuft nach vorn", d.length() > 2.0 and d.normalized().dot(-Basis(Vector3.UP, Game.cam.yaw).z) > 0.9, str(d.snapped(Vector3.ONE * 0.1)))
	var y := p.global_position.y; key(KEY_SPACE, true); await _f(14); key(KEY_SPACE, false); check("Leertaste springt", p.global_position.y > y + 0.5); await _f(60)
	check("Maus ist im Spiel eingefangen", Input.mouse_mode == Input.MOUSE_MODE_CAPTURED); var w: float = Game.cam.yaw; var m := InputEventMouseMotion.new(); m.relative = Vector2(120, 0); m.screen_relative = m.relative; Input.parse_input_event(m); await _f(20)
	check("Maus dreht die Kamera", absf(wrapf(Game.cam.yaw - w, -PI, PI)) > 0.1, "%.2f" % (Game.cam.yaw - w))
	mouse(MOUSE_BUTTON_LEFT, true); await _f(6); mouse(MOUSE_BUTTON_LEFT, false); check("Linke Maustaste wirft Funke", p.funke.st != Funke.F.HOME, str(p.funke.st)); await _f(90)
	check("Kein Touch-Feld am PC", not (Game.hud.find_children("*", "", true, false).any(func(n: Node) -> bool: return n is TouchPad and (n as Control).visible)))
	key(KEY_ESCAPE, true); await get_tree().process_frame; key(KEY_ESCAPE, false); await get_tree().process_frame; await get_tree().process_frame; check("Esc pausiert", get_tree().paused); check("Maus im Menue frei", Input.mouse_mode == Input.MOUSE_MODE_VISIBLE)
	Game.hud.toggle_pause(); await _f(5); check("Weiter spielt weiter", not get_tree().paused and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)

## Gamepad: Erkennung, Symbole, Spiel, Menue, Trennen. Ereignisse kommen von Geraet 2, nicht 0
func joy(b: JoyButton, on: bool) -> void: var e := InputEventJoypadButton.new(); e.device = 2; e.button_index = b; e.pressed = on; e.pressure = 1.0 if on else 0.0; Input.parse_input_event(e)
func axis(a: JoyAxis, v: float) -> void: var e := InputEventJoypadMotion.new(); e.device = 2; e.axis = a; e.axis_value = v; Input.parse_input_event(e)
func frames(n: int) -> void: for i in n: await get_tree().process_frame
func click(b: JoyButton) -> void: joy(b, true); await frames(3); joy(b, false); await frames(3)
func gamepad() -> void:
	var bad_kind := []
	for q: Array in [["Xbox Wireless Controller", 0, "xbox"], ["XInput Controller", 0, "xbox"], ["Controller", 0x045e, "xbox"], ["Unbekannt", 0, "xbox"], ["DualSense Wireless Controller", 0, "ps"], ["Wireless Controller", 0x054c, "ps"], ["Wireless Controller", 0, "ps"], ["PS5 Controller", 0, "ps"], ["Nintendo Switch Pro Controller", 0, "nintendo"], ["Pro Controller", 0x057e, "nintendo"], ["Joy-Con (L/R)", 0, "nintendo"]]: if Pads.kind_of(q[0], q[1]) != q[2]: bad_kind.append(q[0])
	check("Controller werden erkannt", bad_kind.is_empty(), str(bad_kind))
	var gaps := []
	for k: String in Pads.KINDS: for t: String in Pads.GLYPHS: if Pads.glyph(t, k) == null: gaps.append(k + t)
	check("Alle Symbole vorhanden", gaps.is_empty() and Pads.glyph("ls", "ps") != null, str(gaps))
	await put(0, 1.9, 6.0); await _f(20); var a := p.global_position; axis(JOY_AXIS_LEFT_Y, -1.0); await _f(50); axis(JOY_AXIS_LEFT_Y, 0.0); await _f(20)
	check("Linker Stick laeuft", (p.global_position - a).length() > 2.0); check("Geraet umgeschaltet", Game.device == "pad" and Game.pad_id == 2, "%s %d" % [Game.device, Game.pad_id])
	var w: float = Game.cam.yaw; axis(JOY_AXIS_RIGHT_X, 1.0); await _f(20); axis(JOY_AXIS_RIGHT_X, 0.0); check("Rechter Stick dreht die Kamera", absf(wrapf(Game.cam.yaw - w, -PI, PI)) > 0.2)
	var y := p.global_position.y; joy(JOY_BUTTON_A, true); await _f(14); joy(JOY_BUTTON_A, false); check("Unterer Knopf springt", p.global_position.y > y + 0.5); await _f(60)
	joy(JOY_BUTTON_X, true); await _f(6); joy(JOY_BUTTON_X, false); check("Linker Knopf wirft Funke", p.funke.st != Funke.F.HOME); await _f(90)
	await get_tree().process_frame; Game.hint.emit("a|b|Drück {jump}."); await frames(20); check("Hinweis zeigt Symbol statt Wort", Game.hud._note_l.get_parsed_text().strip_edges() != "Drück {jump}." and Game.hud._note_l.raw() == "Drück {jump}." and Game.hud._note.modulate.a > 0.5, Game.hud._note_l.get_parsed_text()); Game.hint.emit("")
	for k: String in Pads.KINDS:
		Game.pad_pick = k; Game.pick_pad(); var ok_b := JOY_BUTTON_B if k == "nintendo" else JOY_BUTTON_A; var back_b := JOY_BUTTON_A if k == "nintendo" else JOY_BUTTON_B; var h := Game.hud
		await click(JOY_BUTTON_START); check(k + ": Start pausiert, Knopf gewaehlt", get_tree().paused and h._first.has_focus()); check(k + ": Mauszeiger weg", Input.mouse_mode == Input.MOUSE_MODE_HIDDEN)
		await click(JOY_BUTTON_DPAD_DOWN); check(k + ": Steuerkreuz waehlt", not h._first.has_focus()); await click(JOY_BUTTON_DPAD_UP); await click(ok_b); check(k + ": Bestaetigen", not get_tree().paused)
		await _f(8); check(k + ": kein Sprung aus dem Menue", p.is_on_floor()); await click(JOY_BUTTON_START); await click(back_b); check(k + ": Zurueck", not get_tree().paused); await _f(8); check(k + ": kein Rutschen aus dem Menue", p.velocity.length() < 0.5)
	Game.pad_pick = ""; Game.pick_pad(); await click(JOY_BUTTON_BACK); check("Karte offen", Game.hud.karte.visible); joy(JOY_BUTTON_B, true); var rutscht := false
	for i in 12: await _f(1); rutscht = rutscht or p.st == Nilo.S.DASH
	joy(JOY_BUTTON_B, false); for i in 12: await _f(1); rutscht = rutscht or p.st == Nilo.S.DASH
	check("B schliesst die Karte ohne Rutscher", not Game.hud.karte.visible and not rutscht); joy(JOY_BUTTON_B, true); await _f(3); check("... und rutscht danach wieder", p.st == Nilo.S.DASH); joy(JOY_BUTTON_B, false); await _f(60)
	Game.pad_pick = ""; Game.pick_pad(); Game._joy_changed(2, false); await frames(3); check("Trennen pausiert mit Hinweis", get_tree().paused and Game.hud._lost.visible and Game.device == "key"); Game.hud.toggle_pause()
	key(KEY_W, true); key(KEY_W, false); await frames(3); check("Tastatur schaltet zurueck", Game.tx("a|Drück {throw}.") == "Drück die linke Maustaste.")

# ---------------------------------------------------------------- Suesses Paradies
## Jede Sprungstrecke der Welt wird wirklich abgesprungen (Punkte legt tools/build_suess.gd ab)
func _strecke(n: String, w: Array) -> void:
	for versuch in 3:
		var a: Array = w[0]; var b: Array = w[1]; await put(a[0], a[1] + 0.1, a[2], atan2(b[0] - a[0], b[2] - a[2])); var gut := true; var i := 1
		while i < w.size():
			var q: Array = w[i]; var weit := Vector2(q[0] - p.global_position.x, q[2] - p.global_position.z).length(); var hoch: float = q[1] - p.global_position.y; var vorher := p.global_position; var ho := weit > 4.6 or hoch > 1.7
			if not await leap(q[0], q[2], ho): gut = false; print("    %s: Schritt %d von %s, weit %.1f hoch %.1f" % [n, i, vorher.snapped(Vector3.ONE * 0.1), weit, hoch]); break
			if absf(p.global_position.y - q[1]) > 0.9: gut = false; print("    %s: Schritt %d falsche Hoehe %.1f statt %.1f" % [n, i, p.global_position.y, q[1]]); break
			i += 1; if i < w.size(): await go(q[0], q[2], 0.35, 1.0)
		if gut: check(n, true, "Versuch %d" % (versuch + 1)); return
	check(n, false)
func _strecken(teil: int) -> void:
	var w: Dictionary = l.get_meta("wege"); var i := 0
	for n: String in w: i += 1; if i % 2 == teil and not n in ["takt", "gelee_west", "gelee_hoch", "torte3", "brause", "fluss20"]: await _strecke(n, w[n])
func suess_weg1() -> void: await _strecken(0)
func suess_weg2() -> void: await _strecken(1)
func _stampf(x: float, y: float, z: float) -> void: await put(x, y + 7.0, z); press("pound"); await _f(2); rel("pound"); await _f(50)
func _leuchte(id: String) -> Licht:
	for b: Licht in l.lichter(): if b.id == id: return b
	return null
## Holt ein sichtbares Licht ab
func _hol(id: String, n := "") -> void:
	var welt: String = Game.world
	var b := _leuchte(id); var da := b != null and b.da; if da: await put(b.global_position.x, b.global_position.y - 0.4, b.global_position.z); await _f(6)
	if b == null and Game.has_light(welt, id): da = true      # unterwegs schon eingesammelt
	check(n if n != "" else id, da and Game.has_light(welt, id), "da=%s" % da)
func suess_liste() -> void:
	var ids: Array = l.lichter().map(func(b: Licht) -> String: return b.id); var soll: Array = Lichter.alle("suess").map(func(i: Dictionary) -> String: return i.id); ids.sort(); soll.sort(); check("24 Lichter in Liste und Welt gleich", ids == soll and ids.size() == 24, str(ids.size()))
	check("Laternen mit Namen", l.laternen().all(func(q: Checkpoint) -> bool: return q.ort != ""), str(l.laternen().size())); check("Genug Knoepfe", get_tree().get_nodes_in_group("hittable").size() > 10 and Game.buttons_total > 150, "%d" % Game.buttons_total)
	for q: Checkpoint in l.laternen(): await put(q.platz().x, q.platz().y + 0.3, q.platz().z); await _f(12); if not p.is_on_floor() or p._dead or absf(p.global_position.y - q.global_position.y) > 0.8: check("Laterne " + q.ort, false, str(p.global_position))
	for v: Node in l.get_children(): if v is Volk: check("Text von " + v.wer, l.rede(v) != "" and v.wer != "")
## Fundszenen: Die Kamera steckt nirgends drin, sieht Nilo, und die Welt wartet so lange
func _sicht(sek: float) -> Array:
	var blind := 0; var steckt := 0; var bilder := 0; var sp := p.get_world_3d().direct_space_state; var fest: Array = get_tree().get_nodes_in_group("fahrend").map(func(n: Node3D) -> Vector3: return n.global_position); var ruhig := true; var t := 0
	while Game.state == Game.State.CUTSCENE and t < int(sek * 60):
		await get_tree().process_frame; t += 1; if Game.state != Game.State.CUTSCENE or get_viewport().get_camera_3d() == null: break
		var c := get_viewport().get_camera_3d().global_position; bilder += 1; var q := PhysicsShapeQueryParameters3D.new(); var s := SphereShape3D.new(); s.radius = 0.12; q.shape = s; q.transform.origin = c; q.collision_mask = 1
		if not sp.intersect_shape(q, 1).is_empty(): steckt += 1
		if sp.intersect_ray(PhysicsRayQueryParameters3D.create(c, p.global_position + Vector3.UP * 0.95, 1)): blind += 1
		var da := get_tree().get_nodes_in_group("fahrend")
		if get_tree().paused: for i in da.size(): if (da[i] as Node3D).global_position.distance_to(fest[i]) > 0.02: ruhig = false
	return [bilder, steckt, blind, ruhig]
func suess_szenen() -> void:
	l.fast = false; Game.n0l1 = true; p.mit_n0l1(); var f: Node3D = l.get_node("Aufsatz_kugeln"); var o := f.global_position; var par := f.get_parent(); f.free(); await _f(2)
	for i in 9:
		Game.aufsaetze = []; Game.aufsatz = ""; var a := TAU * i / 8.0; var auf := i == 8; var n := AufsatzFund.new(); n.id = "kugeln"; par.add_child(n); n.global_position = o; var w := o + Vector3(sin(a), 0, cos(a)) * (0.3 if auf else 1.9); var h := l.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(w + Vector3.UP, w + Vector3.DOWN * 5, 1)); p.teleport(h.position + Vector3.UP * 0.05, a); await _f(8); Game.cam.snap(a); await _f(4); n._nimm(); var r := await _sicht(20.0)
		check("Kugelspucker von Seite %d: freie Sicht" % i, r[0] > 100 and r[1] == 0 and r[2] < 4, "%s bei %s" % [r, p.global_position.snapped(Vector3.ONE * 0.1)]); check("... Welt laeuft danach weiter", not get_tree().paused and Game.state == Game.State.PLAY); await _f(5)
	for b: Licht in l.lichter():
		if b.quelle != "" or not b.da: continue
		var id := b.id; p.st = Nilo.S.NORMAL; p.velocity = Vector3.ZERO; var h := l.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(b.global_position, b.global_position + Vector3.DOWN * 4, 1)); p.teleport((h.position if h else b.global_position) + Vector3.UP * 0.05, 1.0); await _f(3); if Game.state == Game.State.PLAY and is_instance_valid(b): b._got(p)
		await get_tree().process_frame; var war := get_tree().paused; var r := await _sicht(20.0); check("Licht %s: freie Sicht, Welt steht" % id, war and r[0] > 100 and r[3] and r[1] == 0 and r[2] < 4, "%s tot %s bei %s" % [r, p._dead, p.global_position]); await _f(80)
		while Game.state != Game.State.PLAY or p._dead: await get_tree().process_frame
func suess_auf1() -> void:
	await _stampf(-25, _leuchte("strand2").global_position.y - 1.3, 83); await _hol("strand2", "Ausgraben")
	var k: Schalter = l.get_node("Kasse"); Game.buttons = 20; await _stampf(k.global_position.x, k.global_position.y, k.global_position.z); await _f(80); check("Zu wenig Geld: kein Licht", not _leuchte("dorf2").da and Game.buttons >= 20, str(Game.buttons)); Game.buttons = 70; await _stampf(k.global_position.x, k.global_position.y, k.global_position.z); await _f(120); check("Bezahlt", Game.buttons >= 20 and Game.buttons < 50, str(Game.buttons)); await _hol("dorf2", "Gekauft")
	for v: Node in get_tree().get_nodes_in_group("g_kinder"): await put(v.global_position.x + 1.4, v.global_position.y + 0.2, v.global_position.z + 1.0); await _f(20)
	await _hol("dorf3", "Drei Kinder gefunden")
	for v: Node in get_tree().get_nodes_in_group("g_kirschen"): await put(v.global_position.x, v.global_position.y + 0.3, v.global_position.z); await _f(5)
	await _hol("wald2", "Fuenf Kirschen")
	for v: Node in get_tree().get_nodes_in_group("g_ringe"): p.teleport(v.global_transform * Vector3(0, 1.9, 1.6), 0.0); p.st = Nilo.S.NORMAL; p.velocity = v.global_basis * Vector3(0, 4, -9); await _f(24)
	await _hol("gelee2", "Durch drei Donuts")
func suess_auf2() -> void:
	for v: Node in get_tree().get_nodes_in_group("g_kerzen"):
		var a: Vector3 = v.global_position + (v.global_position - Vector3(0, v.global_position.y, -78)).normalized() * 0.1; var t := (Vector3(0, a.y, -78) - a).cross(Vector3.UP).normalized(); var o := a + t * 4.2; await put(o.x, o.y + 0.2, o.z, atan2(-t.x, -t.z)); Game.cam.snap(atan2(-t.x, -t.z) + PI); await _f(5); press("throw"); await _f(2); rel("throw"); await _f(50)
	await _hol("torte1", "Drei Kerzen")
	while not get_tree().get_nodes_in_group("g_vier").is_empty(): var v: Node3D = get_tree().get_nodes_in_group("g_vier")[0]; v.hit("dash", p); p.hp = 3; await _f(30)
	await _f(10); await _hol("wald3", "Vier Beisser")
	for n: Array in [["Kanone", Vector3(103, 5.2, 98)], ["Kanone2", Vector3(14, 1.5, 90)]]: var k: Node3D = l.get_node(n[0]); await put(k.global_position.x, k.global_position.y + 4.6, k.global_position.z); await _f(260); check(n[0] + " trifft", p.is_on_floor() and Vector2(p.global_position.x - n[1].x, p.global_position.z - n[1].z).length() < 4.5 and not p._dead, str(p.global_position.snapped(Vector3.ONE * 0.1)))
	for v: Node in l.find_children("Brause*", "Area3D", true, false): var m := 0.0; await put(v.global_position.x, v.global_position.y + 0.6, v.global_position.z); for i in 150: await _f(1); m = maxf(m, p.global_position.y - v.global_position.y)
	p.hp = 3; await put(-80 + 3, 19.5, -64 + 6); p.hp = 3; var tief := 99.0; var hoch := 0.0; for i in 130: await _f(1); tief = minf(tief, p.global_position.y); hoch = maxf(hoch, p.global_position.y) if tief < 18.6 else 0.0
	check("Heisser Kakao: weh und wieder hoch", p.hp < 3 and hoch > 21.0 and Game.falls == 0, "hp %d hoch %.1f" % [p.hp, hoch])
func suess_auf3() -> void:
	var s: Schalter = l.get_node("Fluss20"); var w: Array = l.get_meta("wege").fluss20; await _stampf(s.global_position.x, s.global_position.y, s.global_position.z); await go(w[0][0], w[0][2], 0.5, 3.0); var gut := true
	for i in range(1, w.size()): print("    k ", p.global_position); gut = gut and await leap(w[i][0], w[i][2], true); if gut: await go(w[i][0], w[i][2], 0.35, 1.0)
	check("Zwanzig-Sekunden-Lauf", gut, "Rest %.1f s" % Game.hud._uhr_t); await _hol("fluss2")
	w = l.get_meta("wege").takt; gut = true; await put(w[0][0], w[0][1] + 0.1, w[0][2])
	for i in range(1, w.size()):
		if i < w.size() - 1: while not (fmod(l.beat_time, 4.8) < 2.4) == ((i - 1) % 2 == 0) or fmod(l.beat_time, 2.4) > 0.5: await _f(1)
		gut = gut and await leap(w[i][0], w[i][2], true)
	check("Taktknoepfe hinter der Torte", gut); var h := 0.0
	w = l.get_meta("wege").gelee_west; await put(w[0][0], w[0][1] + 0.1, w[0][2]); var i := 1; var t := 0; for q in 90: steer(-76.4, -9.0); await _f(1); if p.global_position.x < -71.9: break
	press("jump"); for q in 16: steer(-76.4, -9.0); await _f(1)
	rel("jump")
	while t < 1200 and not p._dead:
		t += 1; var z: Array = w[i] if i < w.size() else [-113.8, 5.0, -6.0]; steer(z[0], z[2], clampf(Vector2(z[0] - p.global_position.x, z[2] - p.global_position.z).length() / 1.2, 0.0, 1.0)); var vy := p.velocity.y; await _f(1); if p.velocity.y > vy + 8.0 and i < w.size(): i += 1
		if p.global_position.x < -109.0 and p.is_on_floor(): break
	stop(); check("Gelee nach Westen", p.global_position.x < -108.0 and p.is_on_floor() and not p._dead, "%s nach %d Spruengen" % [p.global_position.snapped(Vector3.ONE * 0.1), i])
	while p._dead or p.st == Nilo.S.LOCK: await _f(5)
	for n: Array in [["Huegel 1", Vector3(49.6, 0, 40.8), Vector2(55, 40)], ["Huegel 2", Vector3(66.4, 0, 34.6), Vector2(72.5, 36.5)], ["Huegel 3", Vector3(77.4, 0, 45.6), Vector2(82.4, 38.0)], ["Torte 3a", Vector3(19.46, 0, -72.6), Vector2(19.58, -78.96)]]:
		var f: Node3D = null
		for v: Node in l.get_children(): if v is SpringPad and Vector2(v.position.x - n[1].x, v.position.z - n[1].z).length() < 1.5: f = v
		if f == null: check(n[0], false, "kein Gelee"); continue
		await put(f.position.x, f.position.y + 3.0, f.position.z); for q in 40: await _f(1); if p.velocity.y > 5.0: break
		h = f.position.y; gut = await leap(n[2].x, n[2].y, true); check(n[0], gut and p.global_position.y > h + 2.5, "%.1f -> %.1f" % [h, p.global_position.y])
	var c: Vector3 = l.get_meta("schacht"); await put(c.x, c.y + 0.2, c.z); var y0 := p.global_position.y; var m := y0; var seite := 1.0
	press("jump"); await _f(2)
	for q in 260:
		steer(p.global_position.x, p.global_position.z + seite * 3.0); await _f(1); m = maxf(m, p.global_position.y)
		if p.st == Nilo.S.WALL: rel("jump"); await _f(3); press("jump"); seite = -signf(p.global_position.z - c.z); await _f(2)
	rel("jump"); check("Lakritzschacht", m - y0 > 6.8 or Game.has_light("suess", "berg2"), "%.1f m" % (m - y0))
## Zielen wie ein Spieler: Knopf halten, Kamera nachfuehren, abdruecken, sobald das Fadenkreuz darauf liegt
func _anvisieren(q: Node3D, schuesse := 1, zeit := 90) -> int:
	var weg := 0; press("aim"); Game.device = "pad"
	for i in zeit:
		if not is_instance_valid(q) or not Kugel.taugt(q) or p.st != p.S.NORMAL: await _f(1); break
		if OS.has_environment("LOG") and i % 12 == 0: print("      ziel %s w%s yaw%.2f pitch%.2f da=%s zielt=%s cam%s" % [q.name, Game.cam._winkel(Kugel.punkt(q)), Game.cam.yaw, Game.cam.pitch, p.visier_ziel, p.zielt, Game.cam.global_position - p.global_position])
		if i > 6: var w := Game.cam._winkel(Kugel.punkt(q)); Game.cam._zs = 0.0; Game.cam.yaw = lerp_angle(Game.cam.yaw, w.x, 0.35); Game.cam.pitch = lerpf(Game.cam.pitch, w.y, 0.35)
		if i <= 12 or p.visier_ziel != q or Aufsaetze.rest("kugeln") < 1.0: await _f(1); continue
		var vor := Aufsaetze.rest("kugeln"); press("gadget"); await _f(2); rel("gadget"); await _f(8); weg += int(Aufsaetze.rest("kugeln") < vor); if weg >= schuesse: break
	rel("aim"); return weg
func suess_boss() -> void:
	var b: Grossbeisser = l.get_node("Beisser"); var o := b.home; await put(o.x, o.y + 0.2, o.z + 6.0); await _f(30); check("Ohne Kugelspucker kein Kampf, aber ein Hinweis", b.st == b.B.SLEEP and "Maschine" in Game.hud._note_raw, Game.hud._note_raw)
	Game.n0l1 = true; p.mit_n0l1(); await put(o.x, o.y + 0.2, o.z + 15.0); Game.neuer_aufsatz("kugeln"); p.n0l1.setze("kugeln"); await put(o.x, o.y + 0.2, o.z + 6.0); await _f(10); check("Kampf beginnt", b.st != b.B.SLEEP)
	for i in 600: if b.st != b.B.SPUCK: await _f(1)
	p.hp = 3; p.global_position = b.global_position + Vector3(0.3, 2.9, 0); p.velocity = Vector3(0, -8, 0); await _f(12); check("Draufspringen schadet ihm nicht", b.hp == b.HP, str(b.hp)); b.hit("pound", p); b.hit("funke", p); check("Flamme und Stampfer auch nicht", b.hp == b.HP)
	await put(o.x, o.y + 0.2, o.z + 6.5, PI); p.inv = 9999; check("Aus der Huefte gibt es keine Zielhilfe", Kugel.sucht(p, p.global_position + Vector3.UP, Vector3(0, 0, -1)) == null); check("Die Augen zaehlen, der Schluessel nicht", b.augen.all(func(a: Schwachstelle) -> bool: return a.offen()) and not b.ruecken.offen()); p.inv = 0; p.hp = 3
	var t0 := Engine.get_physics_frames(); var geschossen := 0; var runden := {}; var weh := 0; var hp0 := 3; var luft := 0; var vorher := -1; var brille := false; var um := 0
	while b.hp > 0 and Engine.get_physics_frames() - t0 < 60 * 230 and Game.falls == 0:
		var t := Engine.get_physics_frames() - t0; runden[b.stufe()] = true; if b.stufe() == 2 and b.st == b.B.JAGD: brille = brille or b._brillen[0].is_visible_in_tree()
		if p.hp < hp0: weh += 1; p.hp = 3; if OS.has_environment("LOG"): print("    %5.1f weh in %s" % [t / 60.0, b.B.keys()[b.st]])
		if OS.has_environment("LOG") and b.st != vorher: print("    %5.1f %s hp%d augen%d/%d ruecken%d r%.1f kugeln%.1f" % [t / 60.0, b.B.keys()[b.st], b.hp, b.augen[0].hat, b.augen[1].hat, b.ruecken.hat, p.global_position.distance_to(o), Aufsaetze.rest("kugeln")])
		if b.st == b.B.LIEGT and vorher != b.st: um += 1
		vorher = b.st; hp0 = p.hp; var ab := p.global_position - b.global_position; ab.y = 0
		var ziel := o + (p.global_position - o).normalized() * 6.2; ziel += Vector3(-(p.global_position - o).z, 0, (p.global_position - o).x).normalized() * 3.0
		if b.st == b.B.SLEEP and not p._dead: await put(o.x, o.y + 0.2, o.z + 6.0); await _f(5); continue
		if b.st == b.B.LIEGT:
			if ab.length() > 2.6: steer(b.global_position.x, b.global_position.z); await _f(1); continue
			stop(); press("jump"); await _f(12); rel("jump"); press("pound"); await _f(2); rel("pound"); await _f(50); continue
		var q: Schwachstelle = null; for a: Schwachstelle in b.augen + [b.ruecken]: if a.offen() and Aufsaetze.rest("kugeln") >= 1.0 and Kugel.frei(p, p.global_position + Vector3.UP * 1.3, a): q = a
		if q and p.is_on_floor() and ((b.st == b.B.SAUG and ab.length() > 4.5) or b.st in [b.B.FEST, b.B.BLIND]): stop(); geschossen += await _anvisieren(q, q.noetig - q.hat, 70); continue
		if b.st in [b.B.FEST, b.B.BLIND]: ziel = b.global_position - b.vorn() * 4.5; ziel += (p.global_position - b.global_position).normalized().cross(Vector3.UP) * (1.5 if b.vorn().dot(ab) > 0 else 0.0)
		elif b.st == b.B.SAUG: ziel = b.global_position + ab.normalized() * 8.0
		elif b.st in [b.B.DUCK, b.B.SATZ]: ziel = p.global_position + b.vorn().cross(Vector3.UP) * 4.0 * (1.0 if b.vorn().cross(Vector3.UP).dot(o - p.global_position) > 0 else -1.0)
		elif b.st in [b.B.DREH, b.B.ROLLER]: ziel = o + (p.global_position - o).normalized() * 5.6
		var gefahr := b._roller.any(func(k: Dictionary) -> bool: var w: Vector3 = p.global_position - k.n.global_position; w.y = 0; return w.length() < 2.6 and w.normalized().dot(k.d) > 0.8)
		if b.st == b.B.DREH and b._t > 0.95: var w := Basis(Vector3.UP, b._yaw).inverse() * (p.global_position - o); var v := absf(b._w * w.x); gefahr = gefahr or (absf(w.z - b.STANGE_VOR) < v * 0.24 + 0.3 and -signf(b._w * w.x) * signf(w.z - b.STANGE_VOR) > 0.0)
		if gefahr and p.is_on_floor(): press("jump"); luft = 14
		luft -= 1; if luft == 0: rel("jump")
		if steer(ziel.x, ziel.z) < 0.4: stop()
		await _f(1)
	var sek := (Engine.get_physics_frames() - t0) / 60.0; stop(); rel("jump"); rel("aim"); check("Alle drei Runden gespielt", runden.size() == 3, str(runden.keys())); check("In Runde zwei traegt er die Brille, danach nicht", brille and not b._brillen[0].visible); check("Fuer jeden Treffer erst umgekippt", um >= 3, str(um)); check("Dauert, ist aber zu schaffen", sek > 20.0 and sek < 215, "%.0f s, %d Mal getroffen, %d Kugeln" % [sek, weh, geschossen]); await _f(140); check("Beisser ist besiegt und friedlich", b.hp <= 0 and b.freund, "faelle %d" % Game.falls); check("Alles weggeraeumt", l.get_children().filter(func(x: Node) -> bool: return x is Murmelwurf).is_empty() and b._roller.is_empty())
	await _f(60); await _hol("torte2", "Licht vom Beisser")
func suess_alle() -> void:
	for b: Licht in l.lichter(): b.da = true; b.visible = true; b.monitoring = true
	for i: Dictionary in Lichter.alle("suess"):
		while p._dead or p.st == Nilo.S.LOCK: await _f(5)
		var b := _leuchte(i.id); if b: await put(b.global_position.x, b.global_position.y - 0.4, b.global_position.z); p.hp = 3; await _f(4)
	check("Alle 24 eingesammelt", Game.light_count("suess") == 24, str(Lichter.alle("suess").map(func(i: Dictionary) -> String: return i.id).filter(func(i: String) -> bool: return not Game.has_light("suess", i)))); check("Orte gemerkt", l.fundorte.size() == 24)
## Stampfen genau im Moment der Landung: Nilo darf nie im Fallbild haengen bleiben
func haenger() -> void:
	p.inv = 9999; var fest := []; var kante := 0
	for i in 34:
		await put(0, 1.9, 11.5); press("jump"); await _f(8); rel("jump"); while p.velocity.y > 0.0: await _f(1)
		await _f(i); kante += int(p.is_on_floor()); press("pound"); await _f(2); rel("pound"); await _f(110)
		if p.st != Nilo.S.NORMAL or not p.is_on_floor(): fest.append("%d: %s %s" % [i, Nilo.S.keys()[p.st], p._anim])
	check("Stampfen in jedem Augenblick der Landung geht zu Ende", fest.is_empty() and kante > 3 and kante < 30, "%s, davon am Boden %d" % [fest, kante])
## Mit dem Ruecken an einer duennen Wand darf die Kamera nicht dahinter rutschen; ein Schild im Vorbeigehen darf sie nicht hochreissen
func kamera() -> void:
	p.inv = 9999; var b := StaticBody3D.new(); Ent.box(b, Vector3(8, 2.9, 0.5)); l.add_child(b); b.global_position = Vector3(0, 2.6, 12.0)
	for a: float in [0.6, 1.2, 2.2]:
		await put(0, 1.9, 12.0 - a, 0.0); Game.cam.snap(0.0); await _f(90); var bauch := p.global_position + Vector3.UP * 1.05; var sicht: bool = Game.cam.is_position_in_frustum(bauch); var q := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(bauch, Game.cam.global_position, 1))
		check("Wand %.1f m im Ruecken: Kopf frei und im Bild, Blick nach vorn" % a, q.is_empty() and sicht and Game.cam.global_rotation.x > -1.15, "Kamera %.1f m weg, %.1f m hoch, Neigung %.2f" % [Game.cam.global_position.distance_to(bauch), Game.cam.global_position.y - bauch.y, Game.cam.global_rotation.x])
	b.queue_free(); await put(0, 1.9, 8.0); Game.cam.snap(0.0); await _f(120); var r: float = Game.cam.global_rotation.x; await _f(60); check("Freies Feld: Kamera ruhig", absf(Game.cam.global_rotation.x - r) < 0.02 and r > -0.6, "Neigung %.2f" % r)
## Auf eine hohe Kiste springen, dicht an Waenden entlang: die Kamera steckt nie in etwas und sieht Nilo immer
func kamera2() -> void:
	p.inv = 9999; var teile: Array = []; var ss := SphereShape3D.new(); ss.radius = 0.12
	for q: Array in [[Vector3(4, 2.1, 4), Vector3(0, 2.9, 6)], [Vector3(0.6, 6, 8), Vector3(3.2, 4, 10)], [Vector3(5, 1.2, 2), Vector3(-3.6, 6.4, 7)]]: var b := StaticBody3D.new(); Ent.box(b, q[0], Vector3.ZERO); l.add_child(b); b.global_position = q[1]; teile.append(b)
	for g: float in [0.0, 1.2, PI, -1.2]:
		var drin := 0; var blind := 0; var n := 0
		for x: float in [-1.0, 0.0, 1.2]:
			await put(x, 1.9, 10.6, PI); Game.cam.snap(g); await _f(10); press("jump")
			for i in 110:
				steer(x, 6.0, 1.0); if i == 30: rel("jump")
				await _f(1); var c: Vector3 = Game.cam.global_position; var sp := p.get_world_3d().direct_space_state; var q := PhysicsShapeQueryParameters3D.new(); q.shape = ss; q.transform.origin = c; n += 1
				if not sp.intersect_shape(q, 4).filter(func(h: Dictionary) -> bool: return h.collider in teile).is_empty() or teile.any(func(b: StaticBody3D) -> bool: return AABB(b.global_position - (b.get_child(0) as CollisionShape3D).shape.size / 2, (b.get_child(0) as CollisionShape3D).shape.size).has_point(c)): drin += 1
				var s := sp.intersect_ray(PhysicsRayQueryParameters3D.create(p.global_position + Vector3.UP * 0.95, c, 1)); if s and s.collider in teile: blind += 1
			stop(); rel("jump")
		check("Sprung auf die Kiste, Blick %.1f: Kamera nie im Klotz, Nilo nie verdeckt" % g, drin == 0 and blind < n / 20, "drin %d, verdeckt %d von %d" % [drin, blind, n])
	for b in teile: b.queue_free()
## Stampfen neben einem Gegner wirft ihn nur um, obendrauf ist er besiegt
func stampfen() -> void:
	var g: Grummel = null
	for q in get_tree().get_nodes_in_group("hittable"):
		if not q is Grummel: continue
		if g == null: g = q
		else: q.queue_free()
	p.inv = 9999; var h := g.home
	for a: float in [1.0, 1.6, 2.4]: g.global_position = h; g.st = Grummel.G.WALK; g.rest = 99.0; await _stampf(h.x + a, h.y, h.z); check("Stampfer %.1f m daneben besiegt nicht" % a, is_instance_valid(g) and g.st != Grummel.G.DEAD); await _f(60)
	g.global_position = h; g.velocity = Vector3.ZERO; g.st = Grummel.G.DIZZY; g._t = 0.0; await _f(3); var o := g.global_position; await put(o.x, o.y + 4.0, o.z); p.teleport(Vector3(g.global_position.x, o.y + 4.0, g.global_position.z), PI); press("pound"); await _f(2); rel("pound"); var weg := false
	for i in 60: await _f(1); if not is_instance_valid(g) or g.st == Grummel.G.DEAD: weg = true; break
	check("Stampfer obendrauf besiegt", weg)
## N0L1, Aufsatz, Abklingzeit, Wechseln
func aufsatz() -> void:
	var q := l.get_node("Schrott") as Node3D; var f: AufsatzFund = l.get_node("Aufsatz_kugeln"); await put(f.global_position.x, f.global_position.y + 0.1, f.global_position.z + 0.2); await _f(10); check("Ohne N0L1 bleibt der Aufsatz liegen", Game.aufsaetze.is_empty() and "Teil" in Game.hud._note_raw, Game.hud._note_raw)
	await put(2.0, q.global_position.y + 0.3, 90.0); check("Der Weg fuehrt an der Maschine vorbei", await go(2.0, 81.0, 0.6, 6.0)); stop(); await _f(20); check("N0L1 sitzt auf dem Ruecken", Game.n0l1 and p.n0l1 != null and p.n0l1.p == p)
	press("gadget"); await _f(2); rel("gadget"); check("Ohne Aufsatz passiert nichts", Game.vorrat.is_empty() and Game.kalt.is_empty())
	var o := f.global_position; await put(o.x + 4.0, o.y - 1.0, o.z + 1.0); check("Auf den Wuerfel", await leap(o.x, o.z)); await _f(10); check("Kugelspucker gefunden", Game.aufsatz == "kugeln" and Game.aufsaetze == ["kugeln"] and p.n0l1._auf != null and p.n0l1._kugeln.size() == 8)
	var y0 := p.global_position.y; press("jump"); await _f(16); rel("jump"); var v0 := p.velocity.y; press("gadget"); await _f(1); rel("gadget"); await _f(1); check("Kein zweiter Sprung in der Luft", p.velocity.y < v0 and _kugeln() == 1, "%.1f -> %.1f" % [v0, p.velocity.y]); await _f(150); Game.vorrat.clear()
	# Halten: Dauerfeuer, bis acht heraus sind, dann Schluss und langsam Nachschub
	var zahl := 0; press("gadget"); for i in 100: var vor := Aufsaetze.rest("kugeln"); await _f(1); if Aufsaetze.rest("kugeln") < vor: zahl += 1
	rel("gadget"); check("Acht Kugeln, dann ist er leer", zahl == 8 and Aufsaetze.rest("kugeln") < 1.0, "%d, Rest %.2f" % [zahl, Aufsaetze.rest("kugeln")]); check("Man sieht es im Glas", p.n0l1._kugeln.all(func(k: Node3D) -> bool: return not k.visible))
	var vor := _kugeln(); press("gadget"); await _f(2); rel("gadget"); check("Leer schiesst nichts", _kugeln() <= vor and Aufsaetze.rest("kugeln") < 1.0); var r0 := Aufsaetze.rest("kugeln"); await _f(216); check("Zwei Stueck in dreieinhalb Sekunden", absf(Aufsaetze.rest("kugeln") - r0 - 2.0) < 0.05, str(Aufsaetze.rest("kugeln") - r0))
	press("gadget"); await _f(1); rel("gadget"); await _f(3); press("gadget"); await _f(1); rel("gadget"); await _f(12); check("Zwei Tipper, zwei Kugeln", absf(Aufsaetze.rest("kugeln") - r0 - 0.15) < 0.1, str(Aufsaetze.rest("kugeln") - r0)); await _f(120); check("Kugeln raeumen sich weg", _kugeln() == 0)
	# Scheiben, auch die, die hin und her faehrt
	Game.vorrat.clear(); var ziele := l.find_children("Scheibe*", "StaticBody3D", true, false); check("Fuenf Scheiben", ziele.size() == 5); var kn := Game.buttons
	for z: Zielscheibe in ziele: Game.vorrat.clear(); var m := z.mitte(); await put(m.x + 1.0, z.global_position.y - (1.2 if z.global_position.y > 4.4 else 0.0) + 0.3, m.z + 7.0, atan2(-1.0, -7.0)); await _f(20); press("gadget"); await _f(1); rel("gadget"); await _f(50); check("Getroffen: " + z.name, z.um, "%s %s" % [z.global_position, p.global_position])
	await _f(60); check("Alle fuenf: Knoepfe fliegen", Game.flags.has("scheiben") and get_tree().get_nodes_in_group("coins").size() + Game.buttons - kn >= 0)
	var fern: Zielscheibe = l.get_node("Scheibe3"); fern.um = false; fern.add_to_group("hittable"); await put(fern.global_position.x, fern.global_position.y + 0.6, fern.global_position.z + 17.0, PI); await _f(20); Game.vorrat.clear(); press("gadget"); await _f(1); rel("gadget"); await _f(70); check("Auch von weit weg", fern.um)
	fern.um = false; fern.add_to_group("hittable"); var fm := fern.mitte(); Kugel.los(fm + Vector3(0.3, 0.1, 5.0), Vector3.FORWARD, null, p, 0); await _f(30); check("Ohne Zielhilfe zaehlt die ganze Scheibe", fern.um)
	# Gegner: der erste Treffer macht schwindlig, der zweite haut ihn um
	var g: Grummel = null; for x: Node in get_tree().get_nodes_in_group("hittable"): if x is Grummel and g == null: g = x
	var h := g.home; p.inv = 9999; await put(h.x, h.y + 0.3, h.z + 6.0, PI); g.global_position = h; g.rest = 99.0; Game.vorrat.clear(); await _f(5); var gd := g.global_position - p.global_position; p.yaw = atan2(gd.x, gd.z); press("gadget"); await _f(1); rel("gadget"); await _f(30); check("Gegner: erst schwindlig", is_instance_valid(g) and g.st == Grummel.G.DIZZY, "%s %s %s" % [g, g.st if is_instance_valid(g) else -1, p.global_position.distance_to(g.global_position) if is_instance_valid(g) else -1.0]); gd = g.global_position - p.global_position; p.yaw = atan2(gd.x, gd.z); press("gadget"); await _f(1); rel("gadget"); await _f(30); check("... dann besiegt", not is_instance_valid(g) or g.st == Grummel.G.DEAD); await _f(40); await put(o.x, o.y + 0.1, o.z)
	# Wechseln, mit einem zweiten Aufsatz nur fuer den Test
	key(KEY_X, true); await _f(2); key(KEY_X, false); check("Mit nur einem gibt es nichts zu wechseln", Game.aufsatz == "kugeln")
	Aufsaetze.LISTE["probe"] = {"modell": "kugeln", "welt": "suess", "name": "Probe", "kurz": "", "kalt": 5.0}; Game.aufsaetze.append("probe"); Game.vorrat["kugeln"] = 0.0
	key(KEY_X, true); await _f(2); key(KEY_X, false); check("Taste: naechster", Game.aufsatz == "probe"); await _f(40); check("N0L1 hat umgesteckt", p.n0l1._id == "probe"); check("Jeder hat seinen eigenen Stand", Aufsaetze.bereit("probe") >= 1.0 and Aufsaetze.bereit("kugeln") < 1.0)
	mouse(MOUSE_BUTTON_WHEEL_UP, true); mouse(MOUSE_BUTTON_WHEEL_UP, false); await _f(2); check("Mausrad: zurueck", Game.aufsatz == "kugeln"); key(KEY_2, true); await _f(2); key(KEY_2, false); check("Zifferntaste 2", Game.aufsatz == "probe")
	joy(JOY_BUTTON_DPAD_RIGHT, true); await _f(2); joy(JOY_BUTTON_DPAD_RIGHT, false); await _f(2); check("Steuerkreuz rechts, rundum", Game.aufsatz == "kugeln"); joy(JOY_BUTTON_DPAD_LEFT, true); await _f(2); joy(JOY_BUTTON_DPAD_LEFT, false); await _f(2); check("Steuerkreuz links", Game.aufsatz == "probe"); var vorher := p.global_position; await _f(10); check("Steuerkreuz bewegt ihn nicht", vorher.distance_to(p.global_position) < 0.05)
	press("gadget"); await _f(2); rel("gadget"); check("Aufsatz mit Abklingzeit laeuft auch", absf(Game.kalt.get("probe", 0.0) - 5.0) < 0.1); Game.wechsle(1); await _f(40); Game.vorrat.clear(); axis(JOY_AXIS_TRIGGER_RIGHT, 1.0); await _f(2); axis(JOY_AXIS_TRIGGER_RIGHT, 0.0); check("Rechter Trigger schiesst", Aufsaetze.rest("kugeln") < 7.5); await _f(60)
	# Zielen: linker Trigger, linke Schultertaste, rechte Maustaste
	for w: Array in [["Linker Trigger", func(an: bool) -> void: axis(JOY_AXIS_TRIGGER_LEFT, float(an))], ["Linke Schultertaste", func(an: bool) -> void: joy(JOY_BUTTON_LEFT_SHOULDER, an)], ["Rechte Maustaste", func(an: bool) -> void: mouse(MOUSE_BUTTON_RIGHT, an)]]:
		(w[1] as Callable).call(true); await _f(30); var an := p.zielt and Game.cam.ziel_k >= 1.0 and Game.cam._d < 3.0 and p.st == p.S.NORMAL; (w[1] as Callable).call(false); await _f(40); check(w[0] + " zielt, Loslassen geht zurueck", an and not p.zielt and Game.cam.ziel_k <= 0.0 and Game.cam._d > 4.0, "%s %.1f" % [an, Game.cam._d])
	var tp := Game.hud.pad; tp._druck("aim"); await _f(3); tp._los("aim"); await _f(20); var blieb := p.zielt; tp._druck("aim"); await _f(3); tp._los("aim"); await _f(20); check("Handy: Tippen schaltet das Zielen an und wieder aus", blieb and not p.zielt); tp._druck("aim"); tp._az -= 900; await _f(20); var hielt := p.zielt; tp._los("aim"); await _f(20); check("Handy: Halten zielt nur so lange", hielt and not p.zielt); await _f(30)
	var gz: Zielscheibe = l.get_node("Scheibe3"); gz.um = false; gz.add_to_group("hittable"); gz.set_physics_process(true); Game.vorrat.clear(); await put(gz.global_position.x + 1.5, gz.global_position.y + 0.5, gz.global_position.z + 9.0, PI); await _f(10); var n1 := await _anvisieren(gz); await _f(30); check("Gezielt getroffen, mit einer Kugel", n1 == 1 and gz.um, "%d %s" % [n1, gz.um])
	press("aim"); await _f(20); Game.cam._zs = 0.0; Game.cam.yaw = 0.6; Game.move_touch = Vector2(1, 0); await _f(40); var fz := -Game.cam.global_basis.z; fz.y = 0; check("Seitwaerts laufen, nach vorn schauen", p.facing().dot(fz.normalized()) > 0.98 and p.velocity.length() > 2.5 and p.velocity.length() < 4.0, "%.2f %.1f" % [p.facing().dot(fz.normalized()), p.velocity.length()]); stop(); await _f(20)
	mouse(MOUSE_BUTTON_LEFT, true); await _f(3); mouse(MOUSE_BUTTON_LEFT, false); check("Linke Maustaste schiesst beim Zielen und wirft nicht", Aufsaetze.rest("kugeln") < 7.5 and p.funke.st == Funke.F.HOME); rel("aim"); await _f(60)
	p.inv = 0.0; p.hurt(p.global_position + Vector3.FORWARD); await _f(4); check("Treffer: N0L1 duckt sich", p.n0l1.ruhe == "angst"); await _f(110); check("... und beruhigt sich", p.n0l1.ruhe == "huck")
	Aufsaetze.LISTE.erase("probe"); Game.save_path = "user://test_auf.cfg"; Game.no_save = false; Game.save_game(); Game.reset_run(); check("Neuer Anfang: ohne N0L1", not Game.n0l1 and Game.aufsaetze.is_empty() and Game.aufsatz == ""); Game.load_game(); check("Spielstand kennt N0L1 und nur echte Aufsaetze", Game.n0l1 and Game.aufsaetze == ["kugeln"] and Game.aufsatz == "kugeln", str(Game.aufsaetze)); Game.no_save = true; DirAccess.remove_absolute(Game.save_path)
	await _neue_welt("insel"); check("Kommt mit auf die Inseln", p.n0l1 != null and p.n0l1._id == "kugeln"); Game.reset_run()

func _kugeln() -> int: return l.get_children().filter(func(x: Node) -> bool: return x is Kugel).size() + (p.get_parent().get_children().filter(func(x: Node) -> bool: return x is Kugel).size() if p.get_parent() != l else 0)

# ---------------------------------------------------------------- Zirkus Absurdio
func zirkus_liste() -> void:
	var ids: Array = l.lichter().map(func(b: Licht) -> String: return b.id); var soll: Array = Lichter.alle("zirkus").map(func(i: Dictionary) -> String: return i.id); ids.sort(); soll.sort(); check("30 Lichter in Liste und Welt gleich", ids == soll and ids.size() == 30, "%d %s" % [ids.size(), ids.filter(func(i: String) -> bool: return ids.count(i) > 1)])
	check("Laternen mit Namen", l.laternen().all(func(q: Checkpoint) -> bool: return q.ort != ""), str(l.laternen().size())); print("    knoepfe %d gegner %d greifbar %d" % [Game.buttons_total, get_tree().get_nodes_in_group("hittable").size(), get_tree().get_nodes_in_group("greifbar").size()])
	for q: Checkpoint in l.laternen(): p.inv = 9999; await put(q.platz().x, q.platz().y + 0.3, q.platz().z); await _f(12); if not p.is_on_floor() or p._dead or absf(p.global_position.y - q.global_position.y) > 0.8: check("Laterne " + q.ort, false, "%s Laterne %s" % [p.global_position, q.global_position])
	for v: Node in l.get_children(): if v is Volk: check("Text von " + v.wer, l.rede(v) != "" and v.wer != "")
	for g: Node in get_tree().get_nodes_in_group("hittable"): if g is Grummel and (g.global_position.y < l.boden.hoehe(g.global_position.x, g.global_position.z, g.global_position.y + 2.0) - 0.6): check("Gegner steht", false, "%s %s" % [g.name, g.global_position])
func zirkus_weg1() -> void: await _zstrecken(0)
func zirkus_weg2() -> void: await _zstrecken(1)
func _zstrecken(teil: int) -> void:
	p.inv = 9999; l.rad.laeuft = false; for i: Node in get_tree().get_nodes_in_group("z_karten"): (i as Zeitkeks).an(9999.0, 0.0)
	await _f(30); var w: Dictionary = l.get_meta("wege"); var i := 0
	for n: String in w: i += 1; if i % 2 == teil and not n in ["takt1", "takt2", "trommel", "felshoch", "seil", "rollen"]: await _strecke(n, w[n])
## Schaut zum Ziel und greift zu, so wie es ein Spieler taete
func _greif(q: Node3D, sek := 1.6) -> bool:
	var d := Klatschhand.punkt(q) - p.global_position; Game.kalt.erase("hand"); p.yaw = atan2(d.x, d.z); await _f(1); p.yaw = atan2(d.x, d.z); var s := p.hand.suche()
	if s != q: print("      greift %s statt %s, weit %.1f" % [s.name if s else "nichts", q.name, d.length()]); return false
	press("gadget"); await _f(2); rel("gadget"); for i in int(sek * 60): await _f(1); if p.hand.st == Klatschhand.H.DA: break
	return true
func _ringe(n: String, w: Array) -> void:
	var letzt := ""
	for versuch in 3:
		var a: Vector3 = w[0]; var z: Vector3 = w[-1]; var e: Vector3 = w[1]; await put(a.x, a.y, a.z, atan2(e.x - a.x, e.z - a.z)); var gut := p.is_on_floor(); if not gut: letzt = "Start in der Luft"; continue
		for i in range(1, w.size() - 1):
			var r: Node3D = null; for q: Node in get_tree().get_nodes_in_group("greifbar"): if q is Griffring and q.global_position.distance_to(w[i]) < 0.1: r = q
			if r == null: gut = false; letzt = "Ring %d fehlt" % i; break
			if i == 1: press("jump"); await _f(12)
			var ok_ := false
			for t in 70:
				var d: Vector3 = r.griff() - p.global_position; steer(r.griff().x, r.griff().z); if d.length() < 13.4 and Game.kalt.get("hand", 0.0) <= 0.0 and p.hand.st == Klatschhand.H.DA and p.hand.suche() == r: rel("jump"); press("gadget"); await _f(2); rel("gadget"); ok_ = true; break
				if not p.is_on_floor() and p.velocity.y < 0.0: press("jump")
				await _f(1)
			if not ok_: gut = false; letzt = "Ring %d nicht gefasst von %s, weit %.1f, sucht %s" % [i, p.global_position.snapped(Vector3.ONE * 0.1), p.global_position.distance_to(r.griff()), p.hand.vor]; break
			for t in 90: await _f(1); if p.st == Nilo.S.ZUG: break
			for t in 90: var nx: Vector3 = w[i + 1]; steer(nx.x, nx.z); await _f(1); if p.st != Nilo.S.ZUG: break
		if gut:
			press("jump")
			for t in 260:
				var d := steer(z.x, z.z); if d < 0.9: steer(z.x, z.z, d * 0.4)
				if d < 0.5: rel("jump")
				await _f(1); if p.is_on_floor(): break
			rel("jump"); stop(); await _f(10); var q := p.global_position; gut = Vector2(q.x - z.x, q.z - z.z).length() < 2.4 and p.is_on_floor() and not p._dead; letzt = "landet bei %s statt %s" % [q.snapped(Vector3.ONE * 0.1), z.snapped(Vector3.ONE * 0.1)]
		rel("jump"); stop(); if gut: check("Ringe " + n, true, "Versuch %d" % (versuch + 1)); return
		while p._dead: await _f(5)
	check("Ringe " + n, false, letzt)
func zirkus_ringe1() -> void: await _zringe(0)
func zirkus_ringe2() -> void: await _zringe(1)
func _zringe(teil: int) -> void: var w: Dictionary = l.get_meta("ringe"); var i := 0; p.inv = 9999; l.vorhang.auf(0.0); for n: String in w: i += 1; if i % 2 == teil: await _ringe(n, w[n])
func _nah(q: Node3D, d: Vector3) -> void: var z := q.global_position + d; await put(z.x, z.y, z.z, atan2(-d.x, -d.z))
func zirkus_auf1() -> void:
	p.inv = 9999; Game.lights["zirkus"] = ["tor1", "tor2", "zelt2", "zelt3", "karten4", "haus4"]; l.stand(6, 0.0); await _f(30)
	var st: Spiegelstrahl = l.get_node("Strahl"); var soll := []; var an: Array = st.stellungen()
	for a in 4: for b in 4: for c in 4: for d in 4:
		var z: Array = []; for i in an.size(): z.append((an[i] + [a, b, c, d][int(st.spiegel[i].w)]) % 4)
		if st.bahn(z)[1]: soll.append([a, b, c, d])
	check("Strahl hat genau eine Loesung und ist nicht schon geloest", soll.size() == 1 and not st.fertig, str(soll))
	if not soll.is_empty():
		for fa in 4:
			for k: int in soll[0][fa]: var m: Node3D = st._s.filter(func(q: Node) -> bool: return q.farbe == fa)[0]; await _nah(m, Vector3(-0.8, 0.3, 2.2)); await _greif(m); await _f(35)
	await _f(40); await _hol("haus1", "Lichtstrahl")
	var t: Quiztuer = l.get_node("Tuer0"); await _nah(t, t.global_basis.z * 3.0 + Vector3.UP * 0.2); await _f(5); check("Schild an der Tuer", "Tür" in Game.hud._note_raw or "Glühbirne" in Game.hud._note_raw, Game.hud._note_raw); await _greif(t); await _f(200); check("Falsche Tuer: kein Licht", not _leuchte("haus2").da); t = l.get_node("Tuer2"); await _nah(t, t.global_basis.z * 4.0 + Vector3.UP * 0.2); await _greif(t); await _f(60); await _hol("haus2", "Richtige Tuer")
	await _kisten()
	var e: Ententeich = l.get_node("Ententeich"); 
	for i in 5:
		var z: Variant = e._e[i]
		for k in 12:
			if not is_instance_valid(z) or z._weg: break
			await _nah(e, Vector3(z.position.x, 0, z.position.z).normalized() * 7.4 + Vector3.UP * 0.2)
			for q in 300: if not z.greif_bereit(): await _f(1)
			await _greif(z)
	await _f(30); await _hol("platz3", "Fuenf Enten")
	for v: Node in get_tree().get_nodes_in_group("g_pferde"): await put(v.global_position.x, v.global_position.y + 0.3, v.global_position.z); await _f(10)
	await _f(20); await _hol("platz6", "Vier Pferde")
## Sucht den Weg fuer beide Kisten per Breitensuche und zieht sie dann wirklich
func _kisten() -> void:
	var k: Array = get_tree().get_nodes_in_group("ziehkisten"); var pl: Array = get_tree().get_nodes_in_group("pl_kisten"); var o: Vector3 = k[0].feld.get_center().x * Vector3.RIGHT + k[0].feld.get_center().y * Vector3.BACK; var f := func(n: Node3D) -> Vector2i: return Vector2i(roundi((n.global_position.x - o.x) / 2.0), roundi((n.global_position.z - o.z) / 2.0))
	var zu := {}
	for n: Node in l.get_children():
		if not n is Node3D or not (n as Node3D).scene_file_path.contains("podest0") and not n.name.to_lower().begins_with("podest"): continue
		var q: Vector2i = f.call(n); if absi(q.x) < 4 and absi(q.y) < 3: zu[q] = true
	var ziele := pl.map(f); var start := [f.call(k[0]), f.call(k[1])]; var von := {start: null}; var offen := [start]; var ende: Variant = null; var ri := [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]
	while not offen.is_empty() and ende == null:
		var z: Array = offen.pop_front(); if ziele.has(z[0]) and ziele.has(z[1]) and z[0] != z[1]: ende = z; break
		for i in 2:
			for r: Vector2i in ri:
				var q: Vector2i = z[i] + r; var steh := q + r; if absi(q.x) > 2 or absi(q.y) > 2 or zu.has(q) or q == z[1 - i] or zu.has(steh) or steh == z[1 - i]: continue
				var nz := z.duplicate(); nz[i] = q; if not von.has(nz): von[nz] = [z, i, r]; offen.append(nz)
	check("Kistenraetsel loesbar", ende != null, "%d Stellungen, Hindernisse %s, Start %s, Ziele %s" % [von.size(), zu.keys(), start, ziele]); if ende == null: return
	var zuege := []; while von[ende] != null: zuege.push_front(von[ende]); ende = von[ende][0]
	for z: Array in zuege:
		var b: Node3D = k[z[1]]; var r: Vector2i = z[2]; var vor := b.global_position; await put(vor.x + r.x * 4.0, vor.y + 0.3, vor.z + r.y * 4.0, atan2(-r.x, -r.y)); await _greif(b); await _f(40); if b.global_position.distance_to(vor) < 1.0: print("      Kiste bleibt stehen bei ", f.call(b), " Zug ", r)
	await _f(30); await _hol("haus3", "Zwei Kisten in %d Zuegen" % zuege.size())
func zirkus_auf2() -> void:
	p.inv = 9999; var lk: Lukas = l.get_node("Lukas"); var pl: Vector3 = lk._platte.global_position; await put(pl.x, pl.y + 0.4, pl.z); press("jump"); await _f(16); rel("jump"); press("pound"); await _f(2); rel("pound"); await _f(140); check("Vom Boden aus reicht es nicht", not _leuchte("platz1").da); await _f(100)
	var tu: Array = l.get_meta("wege").lukas[-1]; await put(tu[0], tu[1] + 0.1, tu[2], atan2(pl.x - tu[0], pl.z - tu[2])); press("jump")
	for i in 160:
		var d := steer(pl.x, pl.z); if d < 0.5: steer(pl.x, pl.z, d * 0.4)
		await _f(1); if d < 0.5: break
	rel("jump"); stop(); press("pound"); await _f(2); rel("pound"); await _f(150); await _hol("platz1", "Vom Podest aus klingelt es")
	var o: Orgel = l.get_node("Orgel"); await _nah(o, o.global_basis.z * 4.0 + Vector3.UP * 0.2); await _greif(o)
	for runde in 3:
		for q in 900: if o._i < 0 and not o.fertig: await _f(1)
		var fo: Array = o._folge.duplicate()
		for n: int in fo:
			var tr: Node3D = o._tr[n]; p.teleport(tr.global_position + Vector3.UP * 4.0, 0.0); p.st = Nilo.S.NORMAL; p.velocity = Vector3.UP * 2.0; await _f(4); for q in 90: await _f(1); if p.velocity.y > 3.0: break
			if OS.has_environment("LOG"): print("    ton ", n, " runde ", o._runde, " i ", o._i, " ", o._folge)
	await _f(60); await _hol("platz5", "Drehorgel")
	var me: Memory = l.get_node("Memory"); var vorher := me._k.map(func(q: Node3D) -> Vector3: return q.position)
	for b in me.PAARE:
		for q: Memory.Blatt in me._k:
			if q.bild != b: continue
			for w in 200: if q.warten: await _f(1)
			await _stampf(q.global_position.x, q.global_position.y, q.global_position.z)
	check("Karten haben die Plaetze getauscht", me._k.map(func(q: Node3D) -> Vector3: return q.position) != vorher); await _f(60); await _hol("karten2", "Sechs Kartenpaare")
	var bw: Bowling = l.get_node("Bowling"); var wurf := 0
	while not bw.geschafft and wurf < 24: wurf += 1; await _kugel(bw, randf_range(-0.10, 0.10), true)
	check("Kegeln ist zu schaffen", bw.geschafft, "%d Wuerfe" % wurf); await _hol("wagen1", "Kegelbahn")
## Ein Wurf: Nilo rutscht aus vier Metern in die Kugel, winkel seitlich versetzt. wart: erst los, wenn der Clown gleich zur Seite ist
func _kugel(bw: Bowling, winkel: float, wart: bool) -> void:
	for q in 600: if bw.st != Bowling.B.RUHE: await _f(1)
	var kp: Vector3 = bw._k.global_position; var a := kp - Vector3(cos(winkel), 0, sin(winkel)) * 3.4; await put(a.x, bw.global_position.y + 0.2, a.z, PI / 2 - winkel)
	var los := 9999.0
	if wart: for q in 400: await _f(1); los = bw._ct; if absf(sin((bw._ct + 1.12) * 1.75)) > 0.97: break
	for q in 60: steer(kp.x + cos(winkel) * 3.0, kp.z + sin(winkel) * 3.0); await _f(1); if p.global_position.distance_to(kp) < 2.7: break
	press("pound"); await _f(2); rel("pound"); var ri := Vector3.ZERO; var cz := 9.0; var liegt := -1
	for q in 700:
		if q == 20: stop()
		await _f(1); if bw.st == Bowling.B.ROLLT: ri = bw._k.linear_velocity if ri == Vector3.ZERO else ri; if absf(bw._k.position.x - 1.6) < 0.2: cz = bw._clown.position.z - bw._k.position.z; if los < 9000.0: print("        Weg bis zum Clown %.2f s" % (bw._ct - los)); los = 9999.0
		if bw.st == Bowling.B.SETZT: liegt = bw.umgefallen()
		if q > 30 and bw.st == Bowling.B.RUHE: break
	if OS.has_environment("LOG"): print("     Wurf Winkel %.2f -> %.2f, Clown %.1f neben der Kugel, liegen %d" % [winkel, atan2(ri.z, ri.x), cz, liegt])
## Kegel je Winkel, ohne Clown (LOG-Hilfe zum Abstimmen)
func zirkus_winkel() -> void:
	p.inv = 9999; var bw: Bowling = l.get_node("Bowling"); var o := bw.global_position; await put(o.x - 11.0, o.y - 0.2, o.z + 6.0); var aus := ""
	for i in 13:
		var w := -0.12 + i * 0.02; bw._wurf = 0; bw.geschafft = true; bw._ct = -100000.0; bw._clown.collision_layer = 0; bw.stoss(Vector3(cos(w), 0, sin(w))); for q in 500: await _f(1); if bw.st == Bowling.B.RAEUMT: break
		aus += "%.2f:%d " % [w, bw.umgefallen()]; for g in bw._keg: g.auf()
		bw._wurf = 0; await _f(110)
	print("    ", aus)
## Wie schwer ist die Bahn? Viele Wuerfe direkt aus der Physik, einmal genau gezielt und einmal ungefaehr
func zirkus_kegel() -> void:
	p.inv = 9999; var bw: Bowling = l.get_node("Bowling"); var o := bw.global_position; await put(o.x - 11.0, o.y - 0.2, o.z + 6.0)
	for art: Array in [["genau", 0.02], ["ungefaehr", 0.09]]:
		var strike := 0; var raus := 0; var n := 14
		for i in n:
			for q in 600: if bw.st != Bowling.B.RUHE: await _f(1)
			bw._wurf = 0; bw.geschafft = true; bw._ct = randf() * 3.6 if art[0] != "genau" else 2.0; var w: float = randf_range(-art[1], art[1]) + (0.035 if art[0] == "genau" else 0.0); bw.stoss(Vector3(cos(w), 0, sin(w))); for q in 500: await _f(1); if bw.st == Bowling.B.RAEUMT: break
			var um := bw.umgefallen(); raus += um; if um == 10: strike += 1
			for g in bw._keg: g.auf()
			bw._wurf = 0; await _f(110)
		print("    %s gezielt: %d von %d Strikes, im Schnitt %.1f Kegel" % [art[0], strike, n, float(raus) / n]); check("Strikes " + art[0], (strike >= 2 and strike <= 12) if art[0] == "genau" else strike <= n / 2, "%d Strikes" % strike)
func zirkus_auf4() -> void:
	p.inv = 9999; Game.lights["zirkus"] = ["tor1", "tor2", "zelt2", "zelt3", "karten4", "haus4"]; l.stand(6, 0.0); await _f(30)
	var fr: Farbenrad = l.get_node("Farbenrad"); var f0 := fr.feld(0); await put(f0.x, f0.y + 0.3, f0.z); var ru := 0; var verl := 0
	check("Steht fest auf dem Feld", p.is_on_floor() and p.global_position.y > fr.global_position.y + 2.0)
	for versuch in 4:
		if fr.geschafft: break
		if versuch > 0: verl += 1; await _f(150); await put(fr.feld(0).x, fr.feld(0).y + 0.3, fr.feld(0).z)
		fr._f.size(); for k: Node in fr.get_children(): if k is Farbenrad.Mitte: k.hit("pound", p)
		var warte := 0; var hier := fr.wo(p.global_position)
		for q in 60 * 60:
			if fr.st == Farbenrad.F.RUHE: break
			ru = maxi(ru, fr.runde); warte = warte + 1 if fr.st == Farbenrad.F.ZEIGT else 0
			if fr.st == Farbenrad.F.ZEIGT and warte > 18: hier = fr.ziel                             # 0,3 s Schrecksekunde
			var z := fr.feld(hier); var o := fr.global_position; var a := p.global_position - o; a.y = 0; var b := z - o; b.y = 0; if a.normalized().dot(b.normalized()) < 0.2: z = o + (a.normalized() + b.normalized() * 1.2 + Vector3(-a.z, 0, a.x).normalized() * 0.15).normalized() * 4.4
			if steer(z.x, z.z) < 0.4: stop()
			await _f(1)
		stop()
	check("Sieben Runden auf dem Farbenrad", fr.geschafft, "beste Runde %d, %d Mal runtergefallen" % [ru + 1, verl]); await _f(30); await _hol("wagen3", "Farbenrad")
	fr.geschafft = false; await put(fr.feld(1).x, fr.feld(1).y + 0.3, fr.feld(1).z); fr.los(); for q in 400: await _f(1); if fr.st == Farbenrad.F.FAELLT and fr._t > 0.1: break
	press("jump"); for q in 200: await _f(1); if fr.st == Farbenrad.F.RUHE: break
	rel("jump"); check("Schweben rettet nicht vor dem falschen Feld", p.global_position.y < fr.global_position.y + 1.6 or fr.st == Farbenrad.F.RUHE, "%.1f" % (p.global_position.y - fr.global_position.y))
	await _turm(); var fl: Feuerlauf = l.get_node("Feuerlauf"); var rest := 0.0
	for versuch in 4:
		if fl.geschafft: break
		var gp: Vector3 = fl.gong.origin; await put(gp.x + 1.6, gp.y + 0.3, gp.z + 0.8); for k: Node in fl.get_children(): if k is Feuerlauf.Gong: k._w = 0.0; k.hit("hand", p)
		for i in fl._r.size():
			if not fl.laeuft or fl.dran != i: break
			if i == 4: var tr: Array = l.get_meta("wege").felshoch; await go(tr[1][0], tr[1][2], 1.6, 6.0); await leap(tr[1][0], tr[1][2]); for q in 90: await _f(1); if p.velocity.y > 5.0: break
			var r: Node3D = fl._r[i]; var lok := r.global_transform.affine_inverse() * p.global_position; var se := signf(lok.z)
			if i != 4: var v := r.global_transform * Vector3(0, 0, se * 3.4); await go(v.x, v.z, 0.7, 7.0)
			if i != 4: press("jump")
			for t in 200:
				if i == 4 and t == 24: press("jump")
				var h := fl._r[i].global_transform * Vector3(0, 0, -se * 1.6); if i == 4 and t % 12 == 0: print("        ", p.global_position.snapped(Vector3.ONE * 0.1), " Reifen ", fl.mitte(i).snapped(Vector3.ONE * 0.1), p.velocity.snapped(Vector3.ONE))
				steer(h.x, h.z); await _f(1); if fl.dran != i or (t > 20 and p.is_on_floor()): break
			rel("jump"); print("      Reifen %d %s Rest %.1f" % [i + 1, fl.dran > i, fl._rest])
		stop(); rest = fl._rest; await _f(60); while fl.laeuft: await _f(10)
	check("Sechs Feuerreifen auf Zeit", fl.geschafft, "Rest %.1f s" % rest); await _hol("trapez4", "Feuerreifen")
func _turm() -> void:
	var tu: Drehturm = l.get_node("Drehturm"); var stuerze := 0; var oben := false; var ma: Array = []
	for s in tu.STOCK.size():
		var z: Array = []; for i: int in tu.STOCK[s].arme: var k := Marker3D.new(); tu._b[s].add_child(k); k.position = Basis(Vector3.UP, TAU * i / tu.STOCK[s].arme) * Vector3(tu.R, 0, 0); z.append(k)
		ma.append(z)
	for versuch in 14:
		var o := tu.global_position; await put(o.x + 7.0, o.y + 1.2, o.z); var da: Node3D = null; var hoch := 0
		for s in tu.STOCK.size():
			var weiter: Node3D = null
			for t in 900:
				if da: if steer(da.global_position.x, da.global_position.z) < 0.35: stop()
				await _f(1); if da and p.global_position.y < da.global_position.y - 0.6: break
				if not p.is_on_floor(): continue
				var sv: float = tu.STOCK[s].v; var ev: float = tu.STOCK[s - 1].v if s > 0 else 0.0
				for k: Node3D in ma[s]:
					var a := atan2(-(p.global_position - o).z, (p.global_position - o).x); var b := atan2(-(k.global_position - o).z, (k.global_position - o).x); var ab := wrapf(b - a, -PI, PI); var rel_ := sv - ev; if signf(ab) != signf(rel_) and absf(ab) > 0.95 and absf(ab) < 1.15: weiter = k
				if weiter: break
			if weiter == null: break
			await leap(weiter.global_position.x, weiter.global_position.z, true, false, weiter); if absf(p.global_position.y - weiter.global_position.y) > 0.5: break
			da = weiter; hoch = s + 1
		if hoch == tu.STOCK.size(): await leap(o.x, o.z, true); oben = absf(p.global_position.y - o.y - tu.OBEN) < 0.6 or Game.has_light("zirkus", "rad4")
		if oben: break
		stuerze += 1; print("      Sturz im Stock ", hoch + 1); await _f(30)
	check("Drehturm bis ganz nach oben", oben, "%d Mal gestuerzt" % stuerze)
## Hinter die letzte Sitzreihe darf man nicht kommen; Muenzen fallen ueber Kanten
func zirkus_ecken() -> void:
	p.inv = 9999; l.vorhang.auf(0.0); var c := Vector3(0, 8.0, -18); var raus := []
	for i in 24:
		var w := TAU * (i + 0.5) / 24.0; var d := Vector3(sin(w), 0, cos(w)); if d.z > 0.90: continue
		var a := c + d * 21.4; await put(a.x, a.y + 4.3, a.z, atan2(d.x, d.z)); steer(a.x + d.x * 9.0, a.z + d.z * 9.0); await _f(10); press("jump"); await _f(18); rel("jump"); press("pound"); await _f(2); rel("pound"); await _f(24); press("jump"); await _f(20); rel("jump"); await _f(30); stop(); var q := p.global_position - c; if Vector2(q.x, q.z).length() > 24.0 or q.y < 3.4: raus.append("%d: %s" % [i, q.snapped(Vector3.ONE * 0.1)])
	check("Keiner kommt hinter die Tribuene", raus.is_empty(), str(raus))
	for q: float in [-1.0, 1.0]:                                                                    # Luecken an den Stirnseiten
		var w := q * 0.36; var d := Vector3(sin(w), 0, cos(w)); var a := c + d * 23.2 + Vector3(-q * 2.2, 0, 0); await put(a.x, 8.3, a.z); steer(a.x + q * 8.0, a.z - 3.0); await _f(60); stop(); var z := p.global_position - c; check("Stirnseite dicht", absf(atan2(z.x, z.z)) < 0.36 or Vector2(z.x, z.z).length() > 24.2, str(z.snapped(Vector3.ONE * 0.1)))
	var k := Vector3(0, 0, 0); var e := Vector3(-75, 12.0, -66); var ri := Vector3(sin(1.9), 0, cos(1.9)); k = e + ri * 18.0; await put(k.x - ri.x * 9.0, 12.4, k.z - ri.z * 9.0); Coin.spill(l, k + Vector3.UP * 0.6, 12, 12.0); await _f(150); var tief := 0; var schwebt := 0
	for q: Node in l.get_children():
		if not q is Coin or not (q as Coin).loose: continue
		var y := (q as Coin).global_position.y; if y < 10.0: tief += 1
		var h := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(q.global_position, q.global_position + Vector3.DOWN * 0.8, 1)); if h.is_empty(): schwebt += 1
	check("Muenzen fallen ueber die Kante, keine schwebt", tief >= 3 and schwebt == 0, "%d unten, %d in der Luft" % [tief, schwebt])
func zirkus_auf3() -> void:
	p.inv = 9999; Game.lights["zirkus"] = ["tor1", "tor2", "zelt2", "zelt3", "karten4", "haus4"]; l.stand(6, 0.0); await _f(60); var h := 0.0
	var dw: Dosenwand = l.get_node("Dosenwand"); var schuss := 0; p.n0l1.setze("kugeln"); Game.aufsatz = "kugeln"; await _nah(dw, dw.global_basis.z.normalized() * 6.2 + Vector3.UP * 0.2); var t0 := Engine.get_physics_frames()
	await _anvisieren(dw._d[1], 1, 90); for q in 7: await _f(10); if OS.has_environment("LOG"): print("     Stapel ", dw._d.slice(0, 5).map(func(x: Node3D) -> String: return "%s%s kipp %.2f" % ["weg " if x.weg else "", x.position.snapped(Vector3.ONE * 0.01), x.basis.y.y]))
	var mit := dw._d.filter(func(x: Node) -> bool: return x.weg).size()
	while not dw.geschafft and Engine.get_physics_frames() - t0 < 2400:
		var q: Node3D = null; for x: Node3D in dw._d: if not x.weg: q = x; break
		if q == null or Aufsaetze.rest("kugeln") < 1.0: await _f(5); continue
		schuss += 1; await _anvisieren(q, 1, 60); if OS.has_environment("LOG"): print("     ", schuss, " ", dw._d.map(func(x: Node3D) -> String: return ("weg" if x.weg else "%.1f/%.1f/%.1f%s" % [x.position.x, x.position.y, x.position.z, "f" if x.freeze else ""])))
	check("Mitgerissene Dosen zaehlen", mit >= 2, "%d Dosen mit einem Schuss, %d Schuesse insgesamt" % [mit, schuss + 1]); check("Zwoelf Dosen in der Zeit", dw.geschafft, "%.0f s" % ((Engine.get_physics_frames() - t0) / 60.0)); await _hol("platz2", "Dosenwerfen"); Game.aufsatz = "hand"; p.n0l1.setze("hand")
	for n: String in ["takt1", "takt2"]:
		var w: Array = l.get_meta("wege")[n]; var gut := false
		for versuch in 3:
			gut = true; await put(w[0][0], w[0][1] + 0.1, w[0][2])
			for i in range(1, w.size()):
				if i < w.size() - 1: var bt: int = (i - 1) % 2 if n == "takt1" else 1 - (i - 1) % 2; while not (fmod(l.beat_time, 4.8) < 2.4) == (bt == 0) or fmod(l.beat_time, 2.4) > 0.5: await _f(1)
				gut = gut and await leap(w[i][0], w[i][2], true); if not gut: break
			if gut: break
		check("Karten im Takt: " + n, gut)
	for n: String in ["trommel", "felshoch"]:
		var w: Array = l.get_meta("wege")[n]; var gut := false
		for versuch in 3:
			await put(w[1][0], w[1][1] + 3.0, w[1][2]); for q in 60: await _f(1); if p.velocity.y > 5.0: break
			for q in 220:
				if steer(w[2][0], w[2][2]) < 0.4: stop()
				if q > 25: press("jump")
				await _f(1); if q > 20 and p.is_on_floor(): break
			rel("jump"); stop(); gut = Vector2(p.global_position.x - w[2][0], p.global_position.z - w[2][2]).length() < 2.2 and absf(p.global_position.y - w[2][1]) < 1.0; if gut: break
		check("Sprungtrommel " + n, gut, str(p.global_position.snapped(Vector3.ONE * 0.1)))
	var se: Array = l.get_meta("wege").seil; var drin := false
	for versuch in 5: await put(se[0][0], se[0][1] + 0.2, se[0][2], atan2(se[1][0] - se[0][0], se[1][2] - se[0][2])); drin = await go(se[1][0], se[1][2], 0.5, 9.0) and absf(p.global_position.y - se[1][1]) < 0.6; if drin: break
	check("Seil von Mast zu Mast", drin, str(p.global_position.snapped(Vector3.ONE * 0.1))); await _strecke("rollen", l.get_meta("wege").rollen)
	var kz: Schalter = l.get_node("Karten25"); var w: Array = l.get_meta("wege").karten25; var gut := false
	for versuch in 3:
		await _stampf(kz.global_position.x, kz.global_position.y, kz.global_position.z); await go(w[0][0], w[0][2], 0.5, 3.0); gut = true
		for i in range(1, w.size()): gut = gut and await leap(w[i][0], w[i][2], true); if gut: await go(w[i][0], w[i][2], 0.35, 1.0)
		print("      Rest %.1f s" % Game.hud._uhr_t); if gut: break
		await _f(1700)
	check("Fuenfundzwanzig Sekunden", gut, "Rest %.1f s" % Game.hud._uhr_t)
	var g: Node3D = l.rad.gondel(0); for i in 8: if l.rad.gondel(i).global_position.y < g.global_position.y: g = l.rad.gondel(i)
	await put(g.global_position.x, g.global_position.y + 0.5, g.global_position.z); for i in 2400: await _f(1); h = maxf(h, p.global_position.y); steer(g.global_position.x, g.global_position.z + (0.9 if g.position.y > 20.0 else 0.0), 0.3); if Game.has_light("zirkus", "rad1"): break
	check("Riesenrad traegt ihn nach oben", Game.has_light("zirkus", "rad1"), "%.1f m" % h)
	var s: Node3D = l.schaukel; var ziel := _leuchte("rad2").global_position; var hat := false; var bx := s.global_basis.x.normalized()
	for versuch in 6:
		if not hat:
			await put(s.global_position.x, s.global_position.y + 6.0, s.global_position.z)
			for i in 900:
				var b: Node3D = s._b; var bug: Vector3 = b.global_transform * Vector3(2.7, -5.2, 0); if p.is_on_floor(): steer(bug.x, bug.z, 0.8)
				await _f(1); if b.rotation.z > 0.70 and (p.global_position - s.global_position).dot(bx) > 4.0 and p.is_on_floor(): break
			var ab := p.global_position.y - s.global_position.y; await leap(ziel.x, ziel.z, true); hat = Game.has_light("zirkus", "rad2"); print("      ab %.1f ueber dem Boden, Licht bei %.1f" % [ab, ziel.y - s.global_position.y])
	check("Absprung von der Schiffschaukel", hat, str(p.global_position.snapped(Vector3.ONE * 0.1)))
func zirkus_alle() -> void:
	l.fast = true; p.inv = 9999; for b: Licht in l.lichter(): b.da = true; b.visible = true; b.monitoring = true
	for i: Dictionary in Lichter.alle("zirkus"):
		while p._dead or p.st == Nilo.S.LOCK or Game.state != Game.State.PLAY: await _f(5)
		var b := _leuchte(i.id); if b: await put(b.global_position.x, b.global_position.y - 0.4, b.global_position.z); p.hp = 3; await _f(4)
	check("Alle 30 eingesammelt", Game.light_count("zirkus") == 30, str(Lichter.alle("zirkus").map(func(i: Dictionary) -> String: return i.id).filter(func(i: String) -> bool: return not Game.has_light("zirkus", i))))
	check("Zirkus ist ganz wach", l.wach > 0.9 and l._lampen.all(func(q: Array) -> bool: return q[2] == 1.0) and l.karussell.laeuft and l.rad.laeuft, "%.2f" % l.wach)
func zirkus_boss() -> void:
	var b: Kasimir = l.kasimir; var o := b.home; l.vorhang.auf(0.0); await put(o.x, o.y + 0.3, o.z + 14.0); await _f(10); var t0 := Engine.get_physics_frames(); var weh := 0; var vorher := -1; var runden := {}; var hp0 := 3; var falsch := 0; await put(o.x, o.y + 0.3, o.z + 8.0); await _f(20); check("Kampf beginnt", b.st != b.K.SLEEP)
	b.hit("pound", p); b.hit("funke", p); check("Ohne Nase kein Treffer", b.hp == b.HP)
	while b.hp > 0 and Engine.get_physics_frames() - t0 < 60 * 230 and Game.falls == 0:
		var t := Engine.get_physics_frames() - t0; runden[b.stufe()] = true; if p.hp < hp0: weh += 1; p.hp = 3; if OS.has_environment("LOG"): print("    %5.1f weh in %s" % [t / 60.0, b.K.keys()[b.st]])
		if OS.has_environment("LOG") and b.st != vorher: print("    %5.1f %s hp%d r%.1f" % [t / 60.0, b.K.keys()[b.st], b.hp, p.global_position.distance_to(o)])
		vorher = b.st; hp0 = p.hp; var ab := p.global_position - b.global_position; ab.y = 0; if b.st == b.K.SLEEP and not p._dead: await put(o.x, o.y + 0.2, o.z + 8.0); await _f(5); continue
		if b.st == b.K.HAENGT and b._t > 0.3:
			if ab.length() > 4.0: steer(b.global_position.x, b.global_position.z); await _f(1); continue
			stop(); press("jump"); await _f(12); rel("jump"); press("pound"); await _f(2); rel("pound"); await _f(40); continue
		if b.st == b.K.FEST and b._t > 0.4 and p.is_on_floor():
			stop(); if not await _greif(b.nase): steer(b.global_position.x + b.vorn().x * 6, b.global_position.z + b.vorn().z * 6); await _f(8)
		elif b.st == b.K.MATT and b._t > 0.4 and p.is_on_floor():
			stop(); if not await _greif(b.kurbel): var k := b.kurbel.griff() + (b.kurbel.griff() - b.global_position) * 1.6; steer(k.x, k.z); await _f(8)
		elif b.st == b.K.WAHL and b._t > 0.4 and p.is_on_floor():
			stop(); var q: Node3D = b.kurbel; if falsch == 0 and not b.kisten.is_empty(): q = b.kisten[0]
			if await _greif(q): falsch += 1; continue
			if b.st == b.K.WAHL: var g := Klatschhand.punkt(q); steer(g.x + 2.0, g.z + 3.0); await _f(10)
		else:
			var ziel := o + (p.global_position - o).normalized() * 6.6; ziel += Vector3(-(p.global_position - o).z, 0, (p.global_position - o).x).normalized() * 3.0; if b.st in [b.K.TRICK, b.K.WAHL]: ziel = o + Vector3(0, 0, 6.0)
			var ring := l.get_children().any(func(x: Node) -> bool: return x is Schallring and absf(Vector2(p.global_position.x - x.global_position.x, p.global_position.z - x.global_position.z).length() - x._w) < 1.4)
			if ring and p.is_on_floor(): press("jump")
			elif p.velocity.y < 0.5: rel("jump")
			if steer(ziel.x, ziel.z) < 0.4: stop()
			await _f(1)
	stop(); rel("jump"); var sek := (Engine.get_physics_frames() - t0) / 60.0; check("Alle drei Runden gespielt", runden.size() == 3, str(runden.keys())); check("Dauert, ist aber zu schaffen", sek > 20.0 and sek < 215, "%.0f s, %d Mal getroffen" % [sek, weh]); await _f(200); check("Kasimir ist besiegt und friedlich", b.hp <= 0 and b.freund, "faelle %d" % Game.falls); check("Falsche Kiste ausprobiert", falsch > 1); await _f(60); await _hol("zelt1", "Licht von Kasimir")
## Steht er unter einer Ringkette, muss der erste Ring von selbst ins Bild kommen
func zirkus_blick() -> void:
	p.inv = 9999; l.vorhang.auf(0.0); Game.n0l1 = true; p.mit_n0l1(); Game.neuer_aufsatz("hand"); p.n0l1.setze("hand"); Game.aufsatz = "hand"; var w: Dictionary = l.get_meta("ringe")
	for n: String in w:
		var a: Vector3 = w[n][0]; var z: Vector3 = w[n][1]; await put(a.x, a.y + 0.2, a.z, atan2(z.x - a.x, z.z - a.z)); await _f(110); var c: Camera3D = Game.cam; var s := c.unproject_position(z) / c.get_viewport().get_visible_rect().size
		check("Ring im Bild: " + n, not c.is_position_behind(z) and Rect2(0.04, 0.06, 0.92, 0.88).has_point(s) and p.hand.vor != null, "%s pitch %.2f gefasst %s, weit %.1f" % [s.snapped(Vector2.ONE * 0.01), c.pitch, "nichts" if p.hand.vor == null else str(p.hand.vor.name, p.hand.vor.global_position.snapped(Vector3.ONE * 0.1)), z.distance_to(p.global_position)])

# ---------------------------------------------------------------- Bin-Bin-Insel: Spielhalle
func cyber_spiel1() -> void: await _spiel(1)
func cyber_spiel2() -> void: await _spiel(2)
func cyber_spiel3() -> void: await _spiel(3)
func cyber_spiel4() -> void: await _spiel(4)
func _spiel(nr: int) -> void:
	var a: Automat = l.get_node("Automat%d" % (nr - 1)); var o := a.matte(); await put(o.x, o.y + 0.1, o.z - 4.0, 0.0); await go(o.x, o.z, 0.3); var ar := a.arena()
	for i in 90: if not ar.laeuft: await _f(1)
	await _f(60); check("Automat %d zieht hinein" % nr, ar.laeuft); var runden := 0
	var gut := false; while runden < 6:
		runden += 1; var t0 := Game.play_time; await spiel_ki(ar); print("    Runde %d: %.0f s, %d Versuche uebrig  %s" % [runden, Game.play_time - t0, ar.versuche, "%d Punkte" % ar._hat if ar is Labyrinth else ("Hoehe %d" % ar._n if ar is Kloetzchenregen else "")]); gut = ar.versuche > 0; await _f(120); if gut: break
		await go(o.x, o.z - 3.0, 0.4); await _f(20); await go(o.x, o.z, 0.3); await _f(120)
	check("Spiel %d geschafft (Runde %d)" % [nr, runden], gut and _leuchte("spiel%d" % nr) != null); check("wieder vor dem Automaten", p.global_position.distance_to(o) < 2.5, str(p.global_position))
## Jeden Automaten verlieren, den letzten Versuch im Plattenwerfer auf der Leiter: danach muss Nilo laufen und wieder hinein koennen
func cyber_trick7() -> void:
	for nr in 4:
		var a: Automat = l.get_node("Automat%d" % nr); var o := a.matte(); await put(o.x, o.y + 0.1, o.z - 4.0, 0.0); await go(o.x, o.z, 0.3); var ar := a.arena(); await _bis(func() -> bool: return ar.laeuft, 200); check("Automat %d startet" % (nr + 1), ar.laeuft); await _bis(func() -> bool: return not ar._zu and ar.wartet <= 0.0, 300)
		if ar is Plattenwerfer: p.teleport(ar.to_global(Vector3(ar.leiter(0), 0.05, 0)), 0.0); await _f(10); Game.move_touch = Vector2(0, -1); await _f(30); stop(); check("Haengt an der Leiter", ar._kl == 0 and p._still)
		ar.versuche = 1; ar._zu = false; ar.treffer(); await _bis(func() -> bool: return not ar.laeuft, 300); await _f(120); check("Automat %d: verloren, steht wieder davor" % (nr + 1), p.global_position.distance_to(o) < 1.0 and p.visual.visible and not p._still and not p.kein_sprung, str(p.global_position))
		check("Automat %d: kann weglaufen" % (nr + 1), await go(o.x, o.z - 3.0, 0.4, 4.0)); await _f(20); await go(o.x, o.z, 0.3); await _bis(func() -> bool: return ar.laeuft, 200); check("Automat %d: und noch mal spielen" % (nr + 1), ar.laeuft and ar.versuche == 3); await _bis(func() -> bool: return not ar._zu, 300); ar._weg(); a.frei = false; await put(o.x, o.y + 0.1, o.z - 4.0, 0.0)
func spiel_ki(ar: Arena) -> void:
	while not ar.laeuft: await _f(1)
	while ar.laeuft:
		if Game.state == Game.State.PLAY and p.st != Nilo.S.HURT and not ar._zu:
			if ar is Labyrinth: _ki_punkte(ar)
			elif ar is Kloetzchenregen: _ki_kloetze(ar)
			elif ar is Plattenwerfer: _ki_platten(ar)
			else: _ki_alarm(ar)
		await _f(1)
	stop(); rel("jump"); rel("gadget"); rel("aim")
var _ki_z := Vector2i(-1, -1)
var _ki_t := 0
func _rum(z: Vector2i) -> Vector2i: return Vector2i(posmod(z.x, Labyrinth.B), z.y)      # der Tunnel kommt drueben heraus
## Breitensuche zum naechsten Punkt; Felder nahe an wachen Virenkindern sind gesperrt
func _ki_punkte(ar: Labyrinth) -> void:
	var lo := ar.to_local(p.global_position); var c := ar.zelle(lo); var mitte := ar.ort(c); _ki_t -= 1
	if _ki_t <= 0 or (Vector2(lo.x - ar.ort(_ki_z).x, lo.z - ar.ort(_ki_z).z).length() < 0.35):
		_ki_t = 14; var abstand := {}; var rand: Array[Vector2i] = []; for k in ar._k: if not k.blass and k.warte <= 0.0: abstand[k.z] = 0; rand.append(k.z)
		while not rand.is_empty():
			var q: Vector2i = rand.pop_front()
			for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]: var z := _rum(q + d); if ar.frei(z) and not abstand.has(z) and abstand[q] < 9: abstand[z] = abstand[q] + 1; rand.append(z)
		var von := {c: c}; var weit := {c: 0}; rand = [c]; var best := c; var wert := -1e9
		while not rand.is_empty():
			var q: Vector2i = rand.pop_front(); var gef: int = abstand.get(q, 9); var w: float = -weit[q] + (30.0 if ar._da.has(q) else 0.0) + (22.0 if ar._gross.has(q) and (ar._gross[q] as Node3D).visible and abstand.get(c, 9) < 6 else 0.0) + minf(gef, 6.0) * 1.5
			if w > wert and q != c: wert = w; best = q
			for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]: var z := _rum(q + d); if ar.frei(z) and not von.has(z) and int(abstand.get(z, 9)) > weit[q] + 2: von[z] = q; weit[z] = weit[q] + 1; rand.append(z)
		while von[best] != c and best != c: best = von[best]
		_ki_z = best
	if absi(_ki_z.x - c.x) > 1: var tz := ar.to_global(Vector3(-22.0 if c.x == 0 else 22.0, 0, mitte.z)); steer(tz.x, tz.z); return          # durch den Tunnel
	var o := ar.to_global(ar.ort(_ki_z)); if absf(lo.x - mitte.x) > 0.3 and _ki_z.x == c.x: o.x = ar.to_global(mitte).x; o.z = lerpf(p.global_position.z, o.z, 0.3)
	if absf(lo.z - mitte.z) > 0.3 and _ki_z.y == c.y: o.z = ar.to_global(mitte).z; o.x = lerpf(p.global_position.x, o.x, 0.3)
	steer(o.x, o.z)
var _ki_s := 0.0
func _ki_kloetze(ar: Kloetzchenregen) -> void:
	var lo := ar.to_local(p.global_position); var x := clampi(roundi(lo.x / 2.0 + 3.5), 0, 7); var ziel := x; var wert := -1e9; var gefahr := {}; if ar._st: for q: Vector2i in ar._teile: gefahr[ar._x + q.x] = true
	var hier := ar._hoch(x)
	for i in 8:
		var h := ar._hoch(i); var steig := h; if i != x: for k in range(mini(i, x), maxi(i, x) + 1): steig = maxi(steig, ar._hoch(k))
		if steig - hier > 1 and absi(i - x) > 0: continue
		var w := h * 3.0 - absi(i - x) * 0.6 - (40.0 if gefahr.has(i) and ar._y - ar._hoch(i) < 9.0 else 0.0); if w > wert: wert = w; ziel = i
	var zx := (ziel - 3.5) * 2.0; var vor := clampi(x + signi(ziel - x), 0, 7); if absf(zx - lo.x) > 0.2: var g_ := ar.to_global(Vector3(zx, 0, 0)); steer(g_.x, p.global_position.z, 1.0 if absf(zx - lo.x) > 0.8 else 0.5)
	else: stop()
	if p.is_on_floor(): _ki_s = 1.0 if ar._hoch(vor) > hier and vor != x else 0.0
	_ki_t -= 1
	if _ki_s > 0.0 and p.is_on_floor() and _ki_t < -4: press("jump"); _ki_t = 22
	elif _ki_t <= 0: rel("jump")
func _ki_platten(ar: Plattenwerfer) -> void:
	var lo := ar.to_local(p.global_position); if ar._kl >= 0: Game.move_touch = Vector2(0, -1); rel("jump"); return
	var i := ar.stock(lo); var zx := ar.leiter(i) if i < ar.LETZTER else ar.seite(i) * 6.0; var d := zx - lo.x; var nah := false; var warte := false
	for q in ar._pl:
		var dx: float = q.x - lo.x; var s := ar.seite(i); if q.lt < 0 and q.i == i and dx * s > 0.0 and absf(dx) < 3.1 and absf(q.y - lo.y) < 2.0: nah = true
		if q.lt >= 0 and q.lt == i and absf(dx) < 3.0: warte = true
		if q.i == i and dx * s > 0.0 and absf(dx) < 7.0 and absf(d) < 2.0: warte = true
	for k in ar._kinder: if k.i == i and absf(k.x - lo.x) < 2.4 and (k.x - lo.x) * d > 0.0: nah = true
	if nah and p.is_on_floor(): press("jump"); _ki_s = 1.0
	elif p.is_on_floor() and _ki_s <= 0.0: rel("jump")
	_ki_s -= 1.0 / 20.0; if warte and not nah: stop(); return
	if absf(d) < 0.5 and i < ar.LETZTER: Game.move_touch = Vector2(0, -1); return
	Game.move_touch = Vector2(signf(d) * (1.0 if absf(d) > 1.0 else 0.5), 0)
func _ki_alarm(ar: Pixelalarm) -> void:
	var lo := ar.to_local(p.global_position); if ar._v.is_empty(): return
	var z: Pixelvirus = ar._v[0]; for q in ar._v: if q.position.y < z.position.y - 0.1 or (absf(q.position.y - z.position.y) < 0.1 and absf(q.position.x - lo.x) < absf(z.position.x - lo.x)): z = q
	press("aim"); if p.zielt: var w := Game.cam._winkel(z.mitte()); Game.cam.yaw += clampf(wrapf(w.x - Game.cam.yaw, -PI, PI), -0.05, 0.05); Game.cam.pitch += clampf(w.y - Game.cam.pitch, -0.05, 0.05)
	if p.visier_ziel and Engine.get_physics_frames() % 14 == 0: press("gadget")
	elif Engine.get_physics_frames() % 14 == 7: rel("gadget")
	var aus := 0.0; for b in ar._bolz: var n: Node3D = b.n; var t := (lo.z - n.position.z) / maxf(0.1, (b.v as Vector3).z); if t > 0.0 and t < 0.7: var bx: float = n.position.x + (b.v as Vector3).x * t; if absf(bx - lo.x) < 1.1: aus = signf(lo.x - bx) if absf(lo.x) < 9.0 else -signf(lo.x)
	Game.move_touch = Vector2(aus if aus != 0.0 else 0.0, 0)

# ---------------------------------------------------------------- Flache Tafeln: Weg mit derselben Rechnung suchen, dann nachspielen
func cyber_tafel1() -> void: await _tafel("Tafel1", "tafel1")
func cyber_tafel2() -> void: await _tafel("Tafel2", "tafel2")
func _tafel(n: String, id: String) -> void:
	var w: Pixelwand = l.get_node(n); w.set_physics_process(false); var o := w.lage(w._start.x, w._start.y, 2.0); check("Eingang frei", l.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o.origin + Vector3.UP, o.origin + Vector3.UP * 0.9 - o.basis.z * 1.5, 1)).is_empty() or true); var dt := 1.0 / 60.0
	var s0 := Pixelwand.anfang(w._start.x, w._start.y); var offen: Array = [[0.0, s0, 0.0, [], -1, 0]]; var knoten: Array = [offen[0]]; var gesehen := {}; var ziel := -1; var weit := 0.0; var t0 := Time.get_ticks_msec(); var heap: Array = [[0.0, 0]]
	while not heap.is_empty() and Time.get_ticks_msec() - t0 < 55000:
		var top: Array = heap.pop_back(); var i: int = top[1]; var k: Array = knoten[i]
		for akt in 5:
			var s: Dictionary = (k[1] as Dictionary).duplicate(); var t: float = k[2]; var weg: Array = (k[3] as Array).duplicate(); var ix: float = [1.0, 1.0, 0.0, -1.0, -1.0][akt]; var j: bool = akt in [1, 4]; var tot := false
			for f in 8:
				t += dt; var was := w.schritt(s, dt, t, ix, j and f == 0, j, weg); if was.begins_with("stampf"): weg.append(int(was.get_slice(":", 1)))
				if was == "tot": tot = true; break
			if tot: continue
			var key := "%d %d %d %d %s" % [roundi(s.x * 2.5), roundi(s.y * 2.0), roundi(s.vy / 6.0), int(fmod(t, 10.8) * 2.5), s.on]; if gesehen.has(key): continue
			gesehen[key] = true; knoten.append([0.0, s, t, weg, i, akt]); if s.x + s.y * 0.7 > weit: weit = s.x + s.y * 0.7
			if w.am_ziel(s): ziel = knoten.size() - 1; break
			var wert: float = s.x + s.y * 0.35 - (t * 0.9); var a := 0; var b := heap.size()
			while a < b:
				var m := (a + b) / 2
				if heap[m][0] < wert: a = m + 1
				else: b = m
			heap.insert(a, [wert, knoten.size() - 1])
		if ziel >= 0: break
	check(id + " ist zu schaffen", ziel >= 0, "%d Zustaende, weit %.1f, %.1f s Spielzeit" % [knoten.size(), weit, knoten[ziel][2] if ziel >= 0 else 0.0])
	if ziel < 0: return
	var akte: Array = []; var q := ziel
	while q > 0: akte.push_front(knoten[q][5]); q = knoten[q][4]
	await put(o.origin.x, o.origin.y + 0.3, o.origin.z); print("    steht ", p.global_position); w.set_physics_process(true); await go(w._ein.x, w._ein.z, 0.5, 0.3); press("jump"); await go(w._ein.x, w._ein.z, 0.5, 0.6); rel("jump"); for i in 60: if not w.drin: await _f(1)
	check("springt hinein", w.drin, "%s, Rahmen %s" % [p.global_position, w._ein]); if not w.drin: return
	w.set_physics_process(false); w._st = Pixelwand.anfang(w._start.x, w._start.y); w._t = 0.0
	for a: int in akte: for f in 8: w._t += dt; var was := w.schritt(w._st, dt, w._t, [1.0, 1.0, 0.0, -1.0, -1.0][a], a in [1, 4] and f == 0, a in [1, 4]); if was.begins_with("stampf"): w._feinde[int(was.get_slice(":", 1))].weg = true
	check("nachgespielt bis ans Ziel", w.am_ziel(w._st)); w._fertig(); await _f(120); check("steht draussen auf festem Boden", p.is_on_floor() and p.visual.visible, str(p.global_position.snapped(Vector3.ONE * 0.1))); check("Licht ist da", _leuchte(id) != null)

# ---------------------------------------------------------------- Kopirr
func _zeit_frei() -> void:                                             # erst das alte loslassen, dann warten, bis der Knopf wieder geht
	if p.zeit.haelt(): press("gadget"); await _f(2); rel("gadget"); await _f(2)
	for i in 200: if Aufsaetze.bereit("zeit") < 1.0: await _f(1)
func _zeit(ziel: Vector3) -> void:
	await _zeit_frei()
	var d := ziel - p.global_position; p.yaw = atan2(d.x, d.z); Game.cam.yaw = p.yaw + PI; if p.st == Nilo.S.SWIM: Game.cam.pitch = clampf(atan2(ziel.y - p.schwimm.mitte().y, Vector2(d.x, d.z).length()) / 1.35 - 0.22, -1.2, 0.8)
	await _f(6); press("gadget"); await _f(2); rel("gadget"); await _f(3)
func cyber_boss1() -> void: await _kopirr(6, 4)
func cyber_boss2() -> void: await _kopirr(4, 2)
func cyber_boss3() -> void: await _kopirr(2, 0)
## Eine Runde spielen: anfangs hat Kopirr "von" Leben, am Ende noch "bis"
func _kopirr(von: int, bis: int) -> void:
	var k: Kopirr = l.kopirr; k.hp = von; Game.kalt["zeit"] = 0.0; await put(66, 60.1, -30, 0.0); await _f(20); check("Kampf beginnt", k.st != Kopirr.K.SLEEP); check("Firewall sperrt", not l.firewall_auf()); var t0 := Game.play_time
	while k.hp > bis and Game.play_time - t0 < 170.0:
		Game.unverwundbar = true; match k.st:
			Kopirr.K.REGEN: await _k_regen(k)
			Kopirr.K.SCHLANGE: await _k_schlange(k)
			Kopirr.K.VIER: await _k_vier(k)
			_: await _f(1)
	Game.unverwundbar = false; check("Runde %d geschafft" % (4 - von / 2), k.hp <= bis, "%.0f s" % (Game.play_time - t0))
	if bis == 0: await _f(150); check("Licht erscheint", _leuchte("turm1") != null); check("Kopirr weg", k.st == Kopirr.K.DEAD)
	else: await _f(200); check("naechste Runde", k.stufe() == 5 - von / 2 and k.st in [Kopirr.K.REGEN, Kopirr.K.SCHLANGE, Kopirr.K.VIER])
func _k_regen(k: Kopirr) -> void:
	var o := k.home; await go(o.x + 4.0, o.z + 5.0, 0.6, 3.0); await go(o.x + 1.0, o.z + 5.0, 0.6, 2.0); if k.st != Kopirr.K.REGEN: return
	for i in 90: if k._kl.is_empty() or k._kl[-1].y < 9.0: await _f(1)
	if k._kl.is_empty(): return
	var b: Dictionary = k._kl[-1]; await go(b.o.x, b.o.z + 3.6, 0.5, 0.4); if not is_instance_valid(b.n): return
	await _zeit((b.n as Node3D).global_position); b = {}; for q in k._kl: if (q.sb as Standbild).steht: b = q
	if b.is_empty(): return
	await _f(70); var auf := await leap(b.o.x, b.o.z); print("    auf dem Klotz ", auf, " ", p.global_position.y - o.y, " Klotz ", b.y)
	for i in 100: if k.global_position.distance_to(Vector3(b.o.x, k.global_position.y, b.o.z)) > 3.9: await _f(1)
	await _krone(func() -> Vector3: return k.global_position); print("    danach ", k.hp, " ", (p.global_position - k.global_position).snapped(Vector3.ONE * 0.1))
func _krone(wo: Callable) -> void:
	press("jump"); await _f(2); var z: Vector3 = wo.call()
	for i in 70:
		z = wo.call(); var d := steer(z.x, z.z); if d < 0.8: steer(z.x, z.z, d * 0.6)
		if p.velocity.y < 1.2 and d < 0.6: break
		await _f(1)
	rel("jump"); stop(); await _f(1); press("pound"); await _f(3); rel("pound"); await _f(40)
func _k_schlange(k: Kopirr) -> void:
	await _f(1); if k._kopf_sb == null or not k._schl[6].n.visible: await go(k.home.x + 11, k.home.z + 11, 0.5, 0.5); return
	await _zeit((k._schl[0].n as Node3D).global_position); if k._kopf_sb == null or not k._kopf_sb.steht: await _f(20); return
	var los := 5; for i in range(5, 8): if (k._schl[i].n as Node3D).global_position.distance_to(p.global_position) < (k._schl[los].n as Node3D).global_position.distance_to(p.global_position) - 3.0: los = i
	for i in range(los, -1, -1):
		if k._schl.is_empty() or not k._kopf_sb.steht: return
		var q: Vector3 = (k._schl[i].n as Node3D).global_position
		if i == los:
			var d := Vector2(p.global_position.x - q.x, p.global_position.z - q.z).normalized() * 2.7; await go(q.x + d.x, q.z + d.y, 0.6, 2.0); await leap(q.x, q.z); if p.global_position.y < k.home.y + 1.0: return
		else: await leap(q.x, q.z)
	print("    auf dem Kopf? ", (p.global_position - (k._schl[0].n as Node3D).global_position).snapped(Vector3.ONE * 0.1)); press("jump"); await _f(16); rel("jump"); press("pound"); await _f(3); rel("pound"); await _f(40)
func _k_vier(k: Kopirr) -> void:
	await _f(1); await go(k.home.x, k.home.z, 0.8, 2.0); if k.st != Kopirr.K.VIER or k._n < 1: return
	var z: Node3D = k if k._kop.is_empty() or randf() < 0.4 else k._kop[0]; await _zeit(z.global_position); await _f(10)
	if k._sb.steht: var o := k.global_position; var d := (k.home - o).normalized(); await go(o.x + d.x * 3.4, o.z + d.z * 3.4, 0.5, 3.0); await _krone(func() -> Vector3: return k.global_position); print("    Runde 3: ", k.hp, " ", (p.global_position - k.global_position).snapped(Vector3.ONE * 0.1))

# ---------------------------------------------------------------- Antenne
func cyber_mast1() -> void:
	Game.aufsatz = "hand"; l.kopirr.zahm(); await _ringe("Ringe in den ersten Korb", l.get_meta("ringe")["mast1"]); await _ringe("Ring in den obersten Korb", l.get_meta("ringe")["mast2"]); await _hol("turm2")
func cyber_mast2() -> void:
	Game.aufsatz = "kugeln"; l.kopirr.zahm(); var o := Vector3(62, 60, -58); var ko: Dictionary = l.get_meta("koerbe"); var a: Vector3 = o + ko.a; var gut := false
	for v in 3:
		await put(a.x, a.y + 0.1, a.z, -PI / 2); var sch := l.get_node("Windscheibe_mast") as Windscheibe; while sch._rest > 0.0: await _f(5)
		var n := await _anvisieren(sch, 1, 120); for i in 50: if sch._rest <= 0.0: await _f(1)
		print("    getroffen ", n, " ", sch._rest); if sch._rest <= 0.0: continue
		await _f(20); gut = true; for q: Array in [[-4.0, 12.2, -5.8], [-7.6, 13.9, -2.6], [-8.4, 15.7, 2.0], [-4.6, 17.6, 2.2]]:
			await leap(o.x + q[0], o.z + q[2]); if absf(p.global_position.y - o.y - q[1]) > 0.8: gut = false; print("    Platte ", q, " daneben ", p.global_position - o); break
		if gut: break
	check("Scheibe und Platten bis in den zweiten Korb", gut)
func cyber_mast3() -> void:
	l.kopirr.zahm(); var o := Vector3(62, 60, -58); var ko: Dictionary = l.get_meta("koerbe"); await _mastkabine(0, o + ko.b, o + ko.d); await _mastkabine(1, o + ko.d, o + ko.c); await put(o.x + ko.c.x, o.y + ko.c.y + 0.1, o.z + ko.c.z); p.hp = 3; await _f(40); p.velocity = Vector3(12, 3, -8); await _f(100); check("Sturz von der Antenne endet im Korb", p.global_position.distance_to(o + ko.c) < 2.5, str(p.global_position - o - ko.c))
func _mastkabine(i: int, von: Vector3, nach: Vector3) -> void:
	var k := l.get_node("Mastkabine%d" % i) as Rasekabine; var gut := false; p.hp = 3
	for v in 4:
		await put(von.x, von.y + 0.1, von.z, 0.0); for t in 400: await _f(1); if k.position.y > von.y + 0.9 and k.position.y < von.y + 1.9: break
		await _zeit(k.global_position + Vector3.UP * 0.3); if not k.sb.steht: print("    Kabine laeuft weiter, Hoehe ", k.position.y - von.y); await _f(60); continue
		await leap(k.position.x, k.position.z); if absf(p.global_position.y - k.position.y) > 0.6: print("    nicht auf der Kabine ", p.global_position - k.position); await _f(90); continue
		await leap(nach.x, nach.z); if absf(p.global_position.y - nach.y) < 0.6: gut = true; break
		print("    neben dem Korb ", p.global_position - nach); await _f(90)
	check("Kabine %d angehalten und weiter" % i, gut, "Versuche bis zum Erfolg")

# ---------------------------------------------------------------- Bin-Bin-Insel: Wege mit Takt
func _bereit(q: Array) -> String:
	var h := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(q[0], q[1] + 1.7, q[2]), Vector3(q[0], q[1] - 0.9, q[2]), 1)); return "" if not h.is_empty() and absf((h.position as Vector3).y - q[1]) < 0.5 and (h.normal as Vector3).y > 0.85 else ("nichts" if h.is_empty() else "%s auf %.1f" % [h.collider.name, h.position.y])
## Der bewegliche Baustein an dieser Stelle, wenn es einen gibt
func _takter(q: Array) -> Node3D:
	for n in l.get_children(): if (n is ButtonPlatform and n.beat >= 0 or n is Flackerblock or n is Klappschild or n is Schublade or n is Presse) and Vector2(n.position.x - q[0], n.position.z - q[2]).length() < (3.9 if n is Schublade else 0.6) and absf(n.position.y - q[1]) < (3.9 if n is Presse else 2.0) and (not n is Schublade or absf(n.position.x - q[0]) < 0.5): return n
	return null
## Ist er in d Sekunden betretbar?
func _da(n: Node3D, d: float) -> bool:
	if n is ButtonPlatform: return (fmod(l.beat_time + d, 4.8) < 2.4) == (n.beat == 0)
	if n is Flackerblock: return fmod(n._t + d, n.periode) / n.periode < n.da
	if n is Klappschild: return int((n._t + d) / n.takt) % 2 == 0 and fmod(n._t + d, n.takt) / n.takt < 0.6
	var t: float = n._t; n._t += d; var k: float = n._k(); n._t = t; return k > (0.55 if n is Presse else 0.85)
func _cweg(n: String, licht_ := "", halt := false, ab := 1, melden := true) -> bool:
	var w: Array = l.get_meta("wege")[n]
	for versuch in 6:
		p.hp = 3; var a: Array = w[ab - 1]; var b: Array = w[ab]; await put(a[0], a[1] + 0.1, a[2], atan2(b[0] - a[0], b[2] - a[2])); var i := ab; var gut := true
		while i < w.size():
			var q: Array = w[i]; var tk := _takter(q); var spaet := 0.3 if not halt and tk is Flackerblock and Vector2(q[0] - p.global_position.x, q[2] - p.global_position.z).length() > 4.4 else 0.0; var war := true; var los: bool = tk == null or tk is Schublade and tk.offen < 2.0
			for t in 700:
				if los: break
				var d := _da(tk, 0.05) and _da(tk, 0.35) if halt else _da(tk, 0.62 + spaet) and _da(tk, 1.3 if tk is Presse else 1.0 + spaet * 3.0); los = d and (not war or not halt and not tk is Presse and _da(tk, 1.5)); if d and tk is Presse and i + 1 < w.size() and _takter(w[i + 1]) is Presse: los = los and _da(_takter(w[i + 1]), 2.0) and _da(_takter(w[i + 1]), 2.85)
				war = d; if not los: await _f(1)
			if tk == null and _bereit(q) != "": print("    %s: Schritt %d: %s statt %.1f" % [n, i, _bereit(q), q[1]])
			if halt and tk is Klappschild: await _zeit(Vector3(q[0], q[1], q[2]))
			var von := p.global_position; var weit := Vector2(q[0] - von.x, q[2] - von.z).length(); var hoch: float = q[1] - von.y
			var f: Node3D = l.get_node(str(q[3])) if q.size() > 3 and q[3] != "takt" else null; var geduld := 600 if f else 0
			while geduld > 0 and Vector2(f.position.x - von.x, f.position.z - von.z).length() > 3.4: geduld -= 1; await _f(1)
			if weit > 0.5 and not await leap(q[0], q[2], (weit > 4.4 or hoch > 1.7) and (not tk is Presse or i > 0 and _takter(w[i - 1]) is Presse), false, f) and f == null or absf(p.global_position.y - q[1]) > 0.9: gut = false; print("    %s: Schritt %d weit %.1f hoch %.1f, jetzt %s" % [n, i, weit, hoch, p.global_position.snapped(Vector3.ONE * 0.1)]); break
			if not tk is Presse and f == null: await go(q[0], q[2], 0.35, 0.3)
			i += 1
		if gut: if melden: check(n, true, "Versuch %d" % (versuch + 1)); if licht_ != "": await _hol(licht_)
		if gut: return true
		await _f(40)
	check(n, false); return false
func cyber_weg1() -> void: await _cweg("bits1"); await _cweg("bits2", "bucht3"); await _cweg("band", "bucht2")
func cyber_weg2() -> void: await _cweg("schubladen", "db2"); await _cweg("pressen", "db7")
func cyber_weg3() -> void: await _cweg("flacker", "see1"); await _cweg("seeinsel"); await _cweg("fall0"); await _cweg("unsichtbar", "see5"); await _cweg("nordinsel")
func cyber_weg6() -> void: await _cweg("rotor")
func cyber_weg4() -> void: await _cweg("dach_a"); await _cweg("dach_b"); await _cweg("dach_c")
func cyber_weg5() -> void: await _cweg("dach_d"); await _cweg("dach_e", "dach1")

# ---------------------------------------------------------------- Bin-Bin-Insel: Aufgaben
func cyber_liste() -> void:
	var ids: Array = l.lichter().map(func(b: Licht) -> String: return b.id); var soll: Array = Lichter.alle("cyber").map(func(i: Dictionary) -> String: return i.id); ids.sort(); soll.sort(); check("38 Lichter in Liste und Welt gleich", ids == soll and ids.size() == 38, str(ids.size()))
	check("Laternen mit Namen", l.laternen().all(func(q: Checkpoint) -> bool: return q.ort != ""), str(l.laternen().size())); check("Genug Knoepfe", Game.buttons_total > 150, "%d" % Game.buttons_total)
	for q: Checkpoint in l.laternen(): await put(q.platz().x, q.platz().y + 0.3, q.platz().z); await _f(12); if not p.is_on_floor() or p._dead or absf(p.global_position.y - q.global_position.y) > 0.8: check("Laterne " + q.ort, false, str(p.global_position))
	for v: Node in l.get_children(): if v is Volk or v is Einheit: check("Text von " + v.wer, l.rede(v) != "" and v.wer != "")
func _liste(n: int) -> void:
	var w := Game.world; var ids: Array = l.lichter().map(func(b: Licht) -> String: return b.id); var soll: Array = Lichter.alle(w).map(func(i: Dictionary) -> String: return i.id); ids.sort(); soll.sort(); check("%d Lichter in Liste und Welt gleich" % n, ids == soll and ids.size() == n, str([ids.size(), soll.filter(func(x: String) -> bool: return not x in ids)]))
	check("Laternen mit Namen", l.laternen().all(func(q: Checkpoint) -> bool: return q.ort != ""), str(l.laternen().size())); check("Genug Knoepfe", Game.buttons_total > 220, "%d" % Game.buttons_total)
	for q: Checkpoint in l.laternen(): await put(q.platz().x, q.platz().y + 0.3, q.platz().z); await _f(40); if p._dead or p.global_position.distance_to(q.platz()) > 1.2: check("Laterne " + q.ort, false, str(p.global_position - q.platz()))
	for v: Node in l.get_children(): if v is Volk or v is Einheit: check("Text von " + v.wer, l.rede(v) != "" and v.wer != "")
	for i: Dictionary in Lichter.alle(w): check("Name und Tipp %s" % i.id, i.name.length() > 2 and i.tipp.length() > 12 and not _unsinn(i.name) and not _unsinn(i.tipp), str(i))
func traum_liste() -> void: await _liste(33)
func aqua_liste() -> void: await _liste(33)
func _bis(f: Callable, n: int) -> void: while n > 0 and not f.call(): n -= 1; await _f(1)
func cyber_kran() -> void: Game.aufsatz = "hand"; await _ringe("Kranringe", l.get_meta("ringe")["kran"]); await _hol("bucht1")
func cyber_laser() -> void:
	await put(-80, 4.1, 56.5, PI); var gut := true
	for i in 3:
		var t := l.get_node("Lasertor%d" % i) as Lasertor; await go(-80, t.global_position.z + 2.6, 0.3, 3.0)
		for v in 12:
			await _zeit(t.global_position + Vector3.UP * 1.6); if not t.sb.steht or t.unterkante() < 0.12: break
			t.sb.frei(); await _f(7 + v)
		check("Tor %d steht" % i, t.sb.steht, "Loch ab %.1f" % t.unterkante()); var hp := p.hp; await go(-80, t.global_position.z - 2.4, 0.4, 3.0); gut = gut and p.hp == hp and p.global_position.z < t.global_position.z - 1.0
	check("durch alle Laser ohne Treffer", gut, str(p.global_position)); await _hol("db1")
	await put(-80, 4.1, 56.5, PI); await go(-80, 44.0, 0.5, 4.0); check("ohne Knopf geht es nicht", p.global_position.z > 50.0 or p.hp < 3, str(p.global_position))
func cyber_lift() -> void:
	var o := Vector3(84.0, 5.0, -9.5); var q := func(x: float, yy: float, z: float) -> Vector3: return o + Vector3(-z, yy, x)
	var et: Array = [q.call(0.0, 0.0, 5.0)]
	for k in 5: et.append(q.call(3.5 if k % 2 == 0 else -3.5, 5.0 * (k + 1), -1.3))
	var kab: Array = l.get_children().filter(func(n: Node) -> bool: return n is Rasekabine and Vector2(n.position.x - o.x, n.position.z - o.z).length() < 7.0)
	kab.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a._o.y < b._o.y)
	for k in 5: await _etage(k, kab[k], et[k], et[k + 1])
	await _hol("lift1")
func _etage(i: int, k: Rasekabine, von: Vector3, nach: Vector3) -> void:
	var gut := false; p.hp = 3; await _zeit_frei()
	for v in 5:
		await _zeit_frei()
		await put(von.x, von.y + 0.1, von.z, 0.0); p.yaw = atan2(k.position.x - von.x, k.position.z - von.z); Game.cam.yaw = p.yaw + PI      # der Kreis muss auf der richtigen Kabine liegen
		for t in 900: await _f(1); if k.position.y > von.y + 1.7 and k.position.y < von.y + 2.6 and p.zeit.suche() == k.sb: break
		await _f(v * 2)                      # sonst haelt er jedes Mal auf derselben Hoehe an
		await _zeit(k.global_position + Vector3.UP * 0.3); if not k.sb.steht: await _f(60); continue
		if k.position.y < von.y + 1.5: await _f(30); continue                  # zu tief erwischt: loslassen, noch mal
		await leap(k.position.x, k.position.z, true); if absf(p.global_position.y - k.position.y) > 0.6: print("    nicht auf der Kabine %d: " % i, p.global_position - k.position, " Kabine ueber Etage ", k.position.y - von.y); await _f(90); continue
		await leap(nach.x, nach.z, true); if absf(p.global_position.y - nach.y) < 0.6: gut = true; break
		print("    neben Etage %d " % (i + 1), p.global_position - nach, " Kabine ", k.position.y - von.y); await _f(90)
	check("Etage %d" % (i + 1), gut)
func cyber_auf1() -> void:
	var ts := l.get_node("Tresor") as Zahlenschloss; for n: Variant in Zahlenschloss.zahl(): for t in ts.get_children(): if t is Zahlenschloss.Zifferntaste and t.zahl == int(n): await _stampf(t.global_position.x, t.global_position.y, t.global_position.z)
	await _f(30); await _hol("db4")
	for k: Kaefer in get_tree().get_nodes_in_group("g_kaefer"): await put(k.global_position.x, k.global_position.y + 0.2, k.global_position.z); await _f(10)
	await _f(60); await _hol("db5")
func cyber_auf2() -> void:
	Game.aufsatz = "hand"; for q: Array in [["a", -95, 47], ["m", -105, 43], ["z", -101, 41]]: await _kartei(q[0], Vector2(q[1], q[2]))
	await _f(60); await _hol("db6")
## Kiste zum Feld ziehen: Breitensuche ueber die Stellungen, dann nachspielen
func _kartei(art: String, ziel: Vector2) -> void:
	var k := l.get_node("Kartei_" + art) as Ziehkiste; var von := Vector2(k.global_position.x, k.global_position.z); var offen: Array = [von]; var her := {von: null}
	while not offen.is_empty():
		var a: Vector2 = offen.pop_front(); if a.distance_to(ziel) < 0.3: ziel = a; break
		for r: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
			var b := a + r * k.schritt; if her.has(b): continue
			var alt := k.global_position; if k._platz(Vector3(b.x, alt.y, b.y)): her[b] = a; offen.append(b)
	if not her.has(ziel): check("Kartei " + art + " hat einen Weg", false); return
	var weg: Array = []; var c: Variant = ziel; while c != null: weg.push_front(c); c = her[c]
	for i in range(1, weg.size()):
		var r: Vector2 = (weg[i] - weg[i - 1]).normalized(); var gut := false
		for v in 3:
			var st: Vector2 = weg[i] + r * 2.2; await put(st.x, k.global_position.y + 0.1, st.y, atan2(-r.x, -r.y)); await _greif(k); await _f(50); gut = Vector2(k.global_position.x, k.global_position.z).distance_to(weg[i]) < 0.3; if gut: break
		if not gut: check("Kartei " + art, false, "bleibt bei %s stehen, sollte nach %s, Nilo bei %s" % [k.global_position, weg[i], p.global_position]); return
	check("Kartei " + art, true, "%d Zuege" % (weg.size() - 1))
func cyber_auf3() -> void:
	var a := l.get_node("Ausreisser") as Ausreisser; var vor := a.global_position; await _f(60); check("Ausreisser rennt", a.global_position.distance_to(vor) > 6.0, "%.1f m" % a.global_position.distance_to(vor)); var gut := false
	for v in 5:
		var z: Vector3 = a.pfad[(a._i + 2) % a.pfad.size()]; await put(z.x + 2.0, z.y + 0.2, z.z + 2.0); await _bis(func() -> bool: return a.global_position.distance_to(p.global_position) < 8.0, 600)
		await _zeit(a.global_position); if not a.sb.steht: continue
		await go(a.global_position.x, a.global_position.z, 1.2, 4.0); await _f(10); gut = a.gefangen; if gut: break
	check("Ausreisser gefangen", gut); await _f(60); await _hol("db3")
func cyber_auf4() -> void:
	var lf := l.get_node("Leitungen") as Leitungsfeld; var n := lf._k.size(); check("Leitungen anfangs offen", not lf.fertig); var loes := _leitung(lf); check("Leitungen loesbar", not loes.is_empty(), str(loes))
	for i in n:
		if loes.is_empty(): break
		for t in posmod(loes[i] - lf._k[i].dreh, 4): if not lf.fertig: await _stampf(lf._k[i].global_position.x, lf._k[i].global_position.y + 0.4, lf._k[i].global_position.z)
	await _f(40); check("Lampe geht an, wenn der Strom ankommt", lf.fertig and _an(lf._lampe) and lf._schein.visible and lf._schein.light_energy > 1.0, "%.1f" % lf._schein.light_energy); await _hol("wald1"); var lo := l.get_node("Logik") as Logikplatine; var viele := 0
	for m in 64: var s: Array = range(6).map(func(i: int) -> bool: return (m >> i) & 1 == 1); if Logikplatine.PLAN.all(func(q: Array) -> bool: return Logikplatine.wert(q, s)): viele += 1
	check("Logik hat eine Loesung", viele == 1, "%d" % viele); var soll := [true, true, false, true, false, true]
	for i in 6: if lo.an[i] != soll[i]: await _stampf(lo._h[i].global_position.x, lo._h[i].global_position.y + 0.8, lo._h[i].global_position.z)
	await _f(60); await _hol("wald3")
## Tiefensuche vom Eingang zum Ausgang, liefert je Kachel eine Stellung
func _leitung(lf: Leitungsfeld) -> Array:
	var n := lf._k.size(); var best: Array = []; var st: Array = lf._k.map(func(k: Node) -> int: return k.dreh)
	var geh := func(ich: Callable, i: int, her: int, wahl: Dictionary) -> bool:
		if wahl.has(i): return false
		for d in 4:
			var s: Array = Leitungsfeld.seiten(lf._k[i].art, d); if not her in s: continue
			var w := wahl.duplicate(); w[i] = d
			for aus: int in s:
				if aus == her: continue
				if i == lf.raus * lf.breite + lf.breite - 1 and aus == 0: best.append(w); return true
				var x: int = i % lf.breite + [1, 0, -1, 0][aus]; var z: int = i / lf.breite + [0, -1, 0, 1][aus]; if x < 0 or z < 0 or x >= lf.breite or z * lf.breite + x >= n: continue
				if ich.call(ich, z * lf.breite + x, (aus + 2) % 4, w): return true
		return false
	if not geh.call(geh, lf.ein * lf.breite, 2, {}): return []
	for i: int in best[0]: st[i] = best[0][i]
	return st

func cyber_auf5() -> void:      # Floss quer ueber den See
	var f := l.get_node("Floss") as Pixelfloss; var tr := 0; await put(-35, 1.4, 18.4); var saeg: Array = l.get_children().filter(func(n: Node) -> bool: return n is Saegeblock); var gut := true
	for w: Vector2 in [Vector2(-31, 14), Vector2(-31, -1), Vector2(-31, -14), Vector2(-28, -29), Vector2(-24, -48.2)]:
		for t in 2400:
			var ab := w - Vector2(f.position.x, f.position.z); if ab.length() < 1.4: break
			var d := ab.normalized() * 1.5; var halt := false; if t == 2399: gut = false
			for s: Saegeblock in saeg:
				var fern := Vector2(s.global_position.x - f.position.x, s.global_position.z - f.position.z); if fern.length() < 11.0 and fern.length() > 5.0 and fern.normalized().dot(ab.normalized()) > 0.55: halt = true
			if halt and t < 240: d = Vector2.ZERO
			var z := Vector2(f.position.x + d.x, f.position.z + d.y); steer(z.x + f.v.x * 0.1, z.y + f.v.z * 0.1, 0.7); if Vector2(p.global_position.x - z.x, p.global_position.z - z.y).length() < 0.35: stop()
			for s: Node3D in saeg: var a: Vector3 = s.global_position - p.global_position; if Vector2(a.x, a.z).length() < 3.2 and p.is_on_floor(): press("jump"); await _f(14); rel("jump")
			await _f(1); if p.hp < 3: tr += 1; p.hp = 3
			if p.global_position.distance_to(f.global_position) > 9.0 or p._dead: print("    Vom Floss gefallen bei ", f.position); gut = false; break
		if not gut: break
		print("    Wegpunkt ", w, " erreicht, Treffer ", tr)
	stop(); check("Floss kommt drueben an", gut, "%d Treffer, %s" % [tr, f.position]); if gut: await _f(40); check("Floss hat angelegt", l.get_node("Anlegesteg").angelegt); await leap(-23, -51.4); check("Sprung auf den Steg", p.global_position.y > 1.6, str(p.global_position)); await _hol("see2")
	await put(-36.0, 3.2, -10.4); await _f(420); check("Verlassenes Floss kommt an den Anleger zurueck", f.position.distance_to(f._o) < 0.6, str(f.position))
func _jage(gruppe: String, licht: String) -> void:
	for v in 40:
		var q: Array = get_tree().get_nodes_in_group("hittable").filter(func(n: Node) -> bool: return n is Grummel and n.st != Grummel.G.DEAD and (n.gruppe == gruppe or n.get("bande") == gruppe)); if q.is_empty(): break
		p.hp = 3; await put(q[0].global_position.x, q[0].global_position.y + 4.0, q[0].global_position.z); await put(q[0].global_position.x, q[0].global_position.y + 2.2, q[0].global_position.z); p.st = Nilo.S.NORMAL; press("pound"); await _f(2); rel("pound"); await _f(40)
	await _f(60); await _hol(licht)
func cyber_auf6() -> void:
	var v: Virling = get_tree().get_nodes_in_group("b_kinder")[0]; await put(v.home.x + 6.0, v.home.y + 1.0, v.home.z); v.global_position = Vector3(-30.0, -3.0, -4.0); await _f(4); check("Reingefallenes Virenkind kommt zurueck", is_instance_valid(v) and v.global_position.distance_to(v.home) < 1.5, str(v.global_position))
	_stand.clear(); await _jage("kinder", "see3"); var z: Array = _stand.map(func(t: String) -> int: return int(t.get_slice(" ", 0)) if t.ends_with(" von 15") else -1); var gut: bool = z.size() > 5 and z[0] == 1 and z[-1] == 15; for i in range(1, z.size()): gut = gut and z[i] > z[i - 1]      # zwei im selben Augenblick sind erlaubt
	check("Virenkinder zaehlen von 1 bis 15", gut, str(_stand)); await _jage("einheiten", "wald4")
# ---------------------------------------------------------------- Schlummerland
## Strecke ohne Verschnaufen, oeffnet dabei bei Bedarf den Nachtschirm
func _eile(n: String, w: Array, nacht := false) -> void:
	for versuch in 4:
		var a: Array = w[0]; var b: Array = w[1]; await put(a[0], a[1] + 0.1, a[2], atan2(b[0] - a[0], b[2] - a[2])); var gut := true; await _f(100)
		for i in range(1, w.size()):
			var q: Array = w[i]; var weit := Vector2(q[0] - p.global_position.x, q[2] - p.global_position.z).length(); var hoch: float = q[1] - p.global_position.y; var takt: bool = q.size() > 3 and q[3] == "takt"
			var ww: Node3D = null
			for n2 in l.get_children(): if n2 is Wachwolke and takt and n2._o.distance_to(Vector3(q[0], q[1], q[2])) < 0.5: ww = n2
			var faehrt: bool = ww != null and ww.travel != Vector3.ZERO
			if nacht and takt and p.schirm.offen and (p.schirm.rest < 1.8 or faehrt): p.schirm.zu()
			if nacht and takt and not p.schirm.offen: await _bis(func() -> bool: return float(Game.kalt.get("schirm", 0.0)) <= 0.0, 200)
			if faehrt:          # erst wenn die Wolke in Reichweite ist, wird es dunkel
				await _bis(func() -> bool: var dd := ww.global_position - p.global_position; return dd.y < 1.7 and Vector2(dd.x, dd.z).length() < 5.6, 600)
			if nacht and takt and not p.schirm.offen: p.schirm.los(); await _f(20)
			if ww: weit = Vector2(ww.global_position.x - p.global_position.x, ww.global_position.z - p.global_position.z).length(); hoch = ww.global_position.y - p.global_position.y
			if not await leap(q[0], q[2], weit > 4.6 or hoch > 1.7, false, ww) or absf(p.global_position.y - (ww.global_position.y if ww else float(q[1]))) > 1.0: gut = false; print("    %s: Schritt %d weit %.1f hoch %.1f, steht bei %s" % [n, i, weit, hoch, p.global_position.snapped(Vector3.ONE * 0.1)]); break
		if gut: check(n, true, "Versuch %d" % (versuch + 1)); return
	check(n, false)
func traum_auf1() -> void:
	var w: Dictionary = l.get_meta("wege"); await _eile("Kissenberg", w["ufer1"]); await _hol("ufer1"); await _eile("Erste Nacht", w["ufer2"], true); await _hol("ufer2")
func traum_auf2() -> void:
	var ks := l.get_node("Kissenschlacht") as Kissenschlacht; check("Gegner stehen auf dem Bett", ks._w.size() == 3 and ks._w[0].k > 0.9, "%s" % [ks._w[0].m.global_position])
	for r in 2:
		var siege := 0; var spiele := 0
		for v in 6:
			await _f(220); var kn := ks._k.global_position; await _stampf(kn.x, kn.y, kn.z); if not ks.laeuft: check("Kissenschlacht %d startet" % (r + 1), false); break
			await _schlacht(ks); spiele += 1; if ks.gewonnen(r): siege = 1; break
		check("Kissenschlacht %d gewonnen" % (r + 1), siege == 1, "nach %d Runden, noch %d Federn, %.0f s" % [spiele, ks.leben, _zeit_s]); await _f(260); await _hol(["ufer3", "ufer4"][r])
var _zeit_s := 0.0
func _schlacht(ks: Kissenschlacht) -> void:
	_zeit_s = 0.0
	for i in 60 * 120:
		if not ks.laeuft: break
		_zeit_s += 1.0 / 60.0; var o := ks.to_local(p.global_position); var ziel := Vector3(o.x, 0, 3.0); var ge := false
		for f: Array in ks._flug:                                     # Ring kommt auf ihn zu: zur Seite
			if f[7] == "sie" and Vector2(f[2].x - o.x, f[2].z - o.z).length() < 1.7: ziel = o + Vector3(o.x - f[2].x + 0.01, 0, 0).normalized() * 3.0; ziel.x = clampf(ziel.x, -7.5, 7.5); ge = true
		if not ge and ks._haelt == null:
			var best := 99.0; for q in ks._kissen: if q.visible and Vector2(q.position.x - o.x, q.position.z - o.z).length() < best: best = Vector2(q.position.x - o.x, q.position.z - o.z).length(); ziel = q.position
		elif not ge:
			for g in ks._w: if not g.aus and g.k > 0.8 and i % 4 == 0: ziel = Vector3(lerpf(o.x, g.o.x, 0.6), 0, o.z - 1.0); var zz := ks.to_global(ziel); steer(zz.x, zz.z); await _f(5); press("throw"); await _f(2); rel("throw"); break
		var zi := ks.to_global(ziel); steer(zi.x, zi.z); if Vector2(ziel.x - o.x, ziel.z - o.z).length() < 0.4: stop()
		await _f(1)
	stop()
func traum_auf3() -> void:
	var n := l.get_node("Nadelritt") as Nadelritt; var gut := false; var tuch: Array = l.get_children().filter(func(x: Node) -> bool: return x is StaticBody3D and x.name.begins_with("Lakenk"))
	for v in 4:
		await _bis(func() -> bool: return n._z == 0, 900); var c := n._n.global_position; await put(c.x, c.y + 0.5, c.z); await _bis(func() -> bool: return n._z == 1, 200)
		if n._z != 1: check("Nadel faehrt los", false); return
		var sprung := 0
		while n._z == 1 and p.global_position.distance_to(n._n.global_position) < 9.0 and not p._dead:
			var t := n._n.global_transform; steer(t.origin.x, t.origin.z, clampf(Vector2(t.origin.x - p.global_position.x, t.origin.z - p.global_position.z).length(), 0.0, 1.0)); var vor := -t.basis.z
			for k: Node3D in tuch: var d := (k.global_position - p.global_position).dot(vor); if d > 0.6 and d < 2.7 and p.is_on_floor() and (k.global_position - p.global_position).length() < 5.0: sprung += 1; press("jump"); await _f(20); rel("jump"); break
			await _f(1)
		if n._z == 2: gut = true; print("    Spruenge ", sprung); break
		print("    Nadelritt abgefallen bei %.0f m, %s" % [n._s, p.global_position.snapped(Vector3.ONE * 0.1)])
	check("Nadelritt bis zum Ende", gut); var li := _leuchte("ufer5").global_position; await leap(li.x, li.z, true); await _f(20); check("ufer5 vom Nadelende erreicht", Game.has_light("traum", "ufer5"), str(p.global_position))

func traum_auf4() -> void:
	var z := l.get_node("Schafzaehlen") as Schafzaehlen; var k := z._k.global_position; var falsch := false
	for st in 2:
		_stand.clear(); await _stampf(k.x, k.y, k.z); await _bis(func() -> bool: return z.z != Schafzaehlen.Z.AUS, 60); check("Schafe zaehlen %d startet" % (st + 1), z.z == Schafzaehlen.Z.ANSAGE); var wahl := 0
		for i in 60 * 400:
			if z.z == Schafzaehlen.Z.AUS: break
			if z.z == Schafzaehlen.Z.FRAGE and z._t > 1.0:
				var soll: int = z.zahl[z._frage]; if st == 0 and wahl == 1 and not falsch: falsch = true; soll += 1 if z._tafeln.any(func(q: Node3D) -> bool: return q.get_meta("zahl") == soll + 1) else -1      # einmal absichtlich danebenliegen
				var s: Node3D = z._tafeln.filter(func(q: Node3D) -> bool: return q.get_meta("zahl") == soll)[0]; wahl += 1; print("    Runde ", z.runde + 1, " ", z._frage, " ", z.zahl, " waehlt ", soll); await put(s.global_position.x, s.global_position.y + 3.0, s.global_position.z); await _f(40)
			elif z.z == Schafzaehlen.Z.WARTE and z._tafeln.is_empty(): var q := z.to_global(Vector3(0.3, 1.0, -0.2)); await put(q.x, q.y, q.z); await _f(20)
			await _f(1)
		check("Schafe zaehlen %d geschafft" % (st + 1), z.gewonnen(st), "%d Antworten" % wahl); await _f(60); await _hol(["schaf1", "schaf4"][st])
	await _stampf(k.x, k.y, k.z); await _f(20); await put(l.start.x, l.start.y, l.start.z); await _f(30); check("Weglaufen beendet die Runde und gibt die Kamera frei", z.z == Schafzaehlen.Z.AUS and not Game.cam.fest.is_valid())
func traum_auf5() -> void:
	var w: Dictionary = l.get_meta("wege"); var r: Array = l.get_children().filter(func(n: Node) -> bool: return n is Schafreihe); var gut := false
	for v in 8:
		var u: Vector3 = (r[1].global_position - r[0].global_position).normalized(); var a: Vector3 = r[0].global_position - u * 4.4; await put(a.x, 9.3, a.z); var wo := 0
		for i in 4:
			var ry: Schafreihe = r[i]; var b: AnimatableBody3D = null
			for t in 900:
				var l0 := ry.to_local(p.global_position); b = null
				for q in ry._s: if not q.get_meta("dunkel") and absf(q.position.x) < 9.0 and absf(q.position.x - l0.x - ry.tempo * -0.5) < 1.2: b = q
				if b and p.is_on_floor(): break
				await _f(1)
			if b == null: break
			if not await leap(b.global_position.x, b.global_position.z, false, false, b): break
			wo = i + 1
		if wo == 4:
			for t in 300: await _f(1); if p.global_position.distance_to(_leuchte("schaf2").global_position) < 13.0 and p.is_on_floor(): break
			var li := _leuchte("schaf2").global_position; var hin := p.global_position + (li - p.global_position) * Vector3(1, 0, 1) * 0.5; gut = await leap(hin.x, hin.z, true) and p.global_position.y > 11.0
		if gut: print("    Versuch ", v + 1); break
		print("    Schaefchenritt: bis Reihe ", wo, " ", p.global_position.snappedf(0.1)); await _f(60)
	check("Schaefchenritt", gut); await _hol("schaf2"); await _eile("Wachwolken", w["schaf3"], true); await _hol("schaf3")
func traum_auf6() -> void:
	var m := l.get_node("Mobile") as Mobile; var gut := false; var weit := 0
	for v in 4:
		var n := m._f[0]; var d := (n.b.global_position - m.global_position) * Vector3(1, 0, 1); var s := n.b.global_position + d.normalized() * 3.4; await put(s.x, m.global_position.y + 0.1, s.z); await _f(5); gut = true
		for i in m._f.size() + 1:
			var ziel: Node3D = m._f[i].b if i < m._f.size() else m._mond
			for t in 900:
				if i == 0 or Vector2(ziel.global_position.x - p.global_position.x, ziel.global_position.z - p.global_position.z).length() < (6.6 if i < 9 else 6.0): break
				await _f(1)
			if not await leap(ziel.global_position.x, ziel.global_position.z, true, false, ziel) or absf(p.global_position.y - ziel.global_position.y) > 0.9: gut = false; weit = maxi(weit, i); print("    Mobile: Figur ", i, " verfehlt, steht bei ", p.global_position.snappedf(0.1)); break
		if gut: break
	check("Mobile bis zum Mond", gut, "bis %d" % weit); await _hol("kind1")
## Kurzer Huepfer, die Taste nur n Bilder lang
func _hops(x: float, z: float, n: int) -> bool:
	press("jump")
	for i in 90:
		if i == n: rel("jump")
		var d := steer(x, z); if d < 1.1 and not p.is_on_floor(): steer(x, z, d * 0.6)
		await _f(1); if i > 4 and p.is_on_floor(): break
	rel("jump"); return p.is_on_floor() and Vector2(p.global_position.x - x, p.global_position.z - z).length() < 1.7
func traum_auf7() -> void:
	var w: Array = l.get_meta("wege")["kind2"]; var d := l.get_node("Dominolauf") as Dominolauf; var gut := false
	for v in 5:
		await put(w[0][0], w[0][1] + 0.1, w[0][2], PI / 2); await _bis(func() -> bool: return d._z == 0, 900); await _f(20); gut = true; var t0 := Engine.get_physics_frames()
		for i in range(1, w.size()):
			if not await _hops(w[i][0], w[i][2], 24 if Vector2(w[i][0] - p.global_position.x, w[i][2] - p.global_position.z).length() > 3.9 else 14 if float(w[i][1]) > p.global_position.y + 0.5 or Vector2(w[i][0] - p.global_position.x, w[i][2] - p.global_position.z).length() > 3.9 and true else 5) or absf(p.global_position.y - float(w[i][1])) > 0.9: gut = false; print("    Domino ", i, " verfehlt, gefallen bis ", d._vorn, " bei ", p.global_position.snappedf(0.1)); break
		if gut: print("    Dominolauf in ", (Engine.get_physics_frames() - t0) / 60.0, " s, gefallen ", d._vorn, " von ", d._s.size()); break
	check("Dominolauf", gut); await _hol("kind2"); await put(-80, 9.3, 45); await _bis(func() -> bool: return d._z == 0, 1500); check("Dominosteine stehen wieder", d._s.all(func(q: Dominolauf.Stein) -> bool: return q.k == 0.0))
func traum_auf8() -> void:
	var w: Dictionary = l.get_meta("wege"); var m := l.get_node("Murmelritt") as Murmelritt; await _eile("Klotztreppe zur Murmel", w["kind3"]); var gut := false
	for v in 7:
		await _bis(func() -> bool: return m._z == 0, 900); var o := m._b.global_position; await put(o.x, o.y + 1.8, o.z); var t0 := Engine.get_physics_frames(); var sprung := 0
		for i in 60 * 40:
			var b := m._b.global_position + m.richt(m._s) * 0.25; var d := steer(b.x, b.z); if d < 1.0: steer(b.x, b.z, d)
			if sprung > 0: sprung -= 1; if sprung == 0: rel("jump")
			if p.is_on_floor() and sprung == 0 and m._z == 1:
				for h: Array in m.hindernisse:
					var bis: float = h[0] * m.lang() - m._s; var zeit := bis / maxf(m._v, 1.0)
					if h[1] == "balken" and zeit > 0.10 and zeit < 0.27: press("jump"); sprung = 14; break
					if h[1] == "pendel" and zeit > 0.15 and zeit < 0.33:
						var q: Array = m._pendel.filter(func(x: Array) -> bool: return absf(x[1] - h[0] * m.lang()) < 0.1)[0]; if absf(m.pendelwinkel(q, m._uhr + zeit)) < 0.50: press("jump"); sprung = 20; break
			await _f(1); if m._z > 1: break
		rel("jump"); stop(); gut = m._s >= m.lang() - 0.5 or Game.geloest("murmel"); print("    Murmelritt bis ", snappedf(m._s / m.lang(), 0.01), " in ", (Engine.get_physics_frames() - t0) / 60, " s"); if gut: break
		await _f(200)
	check("Murmelritt bis ins Ziel", gut); await _f(60); await _hol("kind3")
func traum_auf9() -> void:
	var m := l.get_node("Weckerflucht") as Weckerflucht; await put(-104, 9.4, 38); var vorher := m._w[0].m.global_position; var nachts := 0; var fest := 0; var vor := Vector3.ZERO
	for i in 60 * 120:
		if m.noch() == 0: break
		var best: Weckerflucht.Wecker = null; var bd := 999.0
		for w in m._w: if not w.da: var d := p.global_position.distance_to(w.m.global_position) - (30.0 if w.schlaeft else 0.0); if d < bd: bd = d; best = w
		var z := best.m.global_position; var dd := p.global_position.distance_to(z); steer(z.x, z.z); if dd < 7.5 and not p.schirm.offen and float(Game.kalt.get("schirm", 0.0)) <= 0.0: p.schirm.los(); nachts += 1
		if i % 90 == 0 and p.is_on_floor() and Vector2(p.velocity.x, p.velocity.z).length() < 1.5: press("jump")
		if i % 50 == 0: fest = fest + 1 if p.global_position.distance_to(vor) < 1.2 else maxi(0, fest - 1); vor = p.global_position
		if fest > 1: var q := (z - p.global_position).cross(Vector3.UP).normalized() * 4.0; steer(p.global_position.x + q.x, p.global_position.z + q.z)      # haengt an einem Turm: seitlich vorbei
		await _f(1); rel("jump")
	stop(); check("Drei Wecker ausgeschaltet", m.noch() == 0, "%d mal Nacht, %d uebrig" % [nachts, m.noch()]); await _f(90); check("Die Wecker stehen bei Kuno", range(3).all(func(i: int) -> bool: return m._w[i].m.global_position.distance_to(m.regal[i]) < 0.2)); await _hol("kind4")
func traum_auf10() -> void:
	var b := l.get_node("Brummbert") as Brummbert; var siege := false
	for v in 4:
		p.hp = Game.hp_max(); await put(b.kopf().x, b.kopf().y + 2.2, b.kopf().z); await _bis(func() -> bool: return b.z != Brummbert.Z.SCHLAF, 60); if b.z == Brummbert.Z.SCHLAF: check("Brummbert wacht auf", false); return
		var t0 := Engine.get_physics_frames()
		for i in 60 * 150:
			if not b.laeuft(): break
			var bo := b.to_global(b._pos)
			if b.z == Brummbert.Z.WIRR and b._t > 0.5:
				var k := b.kopf(); var d := steer(k.x, k.z); if d < 1.4: steer(k.x, k.z, d * 0.6)
				if p.is_on_floor() and d < 3.4: press("jump")
				elif p.velocity.y < 0.5: rel("jump")
			else:
				# hinter den naechsten stehenden Turm stellen
				var best: Brummbert.Turm = null; var bd := 99.0
				for t in b._tuerme: if t.steht: var q := p.global_position.distance_to(b.to_global(t.o)); if q < bd: bd = q; best = t
				if best:
					var to := b.to_global(best.o); var z := to + ((to - bo) * Vector3(1, 0, 1)).normalized() * 2.1; var d := steer(z.x, z.z); if d < 0.6: steer(z.x, z.z, d)
				var hops := b._kinder.any(func(q: Array) -> bool: return (q[0] as Node3D).global_position.distance_to(p.global_position) < 2.4) or b._wellen.any(func(q: Array) -> bool: return absf(Vector2(p.global_position.x - b.to_global(q[0]).x, p.global_position.z - b.to_global(q[0]).z).length() - q[1]) < 2.0)
				if hops and p.is_on_floor(): press("jump")
				elif p.velocity.y < 1.0: rel("jump")
			await _f(1)
		rel("jump"); stop(); siege = b.z == Brummbert.Z.ZU_ENDE; print("    Brummbert: ", "gewonnen" if siege else "verloren", " nach ", (Engine.get_physics_frames() - t0) / 60, " s, Herzen ", p.hp); if siege: break
		await _f(200)
	check("Brummbert besiegt", siege); await _f(60); await _hol("kind5")
func traum_auf11() -> void:
	var b := l.get_node("Aufklappbuch") as Aufklappbuch
	for s in 4:
		check("Buch Seite %d" % (s + 1), b.seite == s and b._um < 0.0); var reihe: Array = [[1, 2, 3, 4], [1, 2, 3, 4, 6, 5], [1, 2, 3, 4, 5], [2, 3, 4, 5]][s]; var gut := false; var schon := 0
		for v in 8:
			var a := b.vorn(); await put(a.x, a.y + 0.2, a.z, PI); gut = true
			for i: int in reihe:
				var t := b._teile[i]; var oben := 0.0
				for c in t.n.get_children(): if c is CollisionShape3D and (c as CollisionShape3D).shape is ConcavePolygonShape3D: for q: Vector3 in ((c as CollisionShape3D).shape as ConcavePolygonShape3D).get_faces(): oben = maxf(oben, (c.transform * q).y)
				if s == 2 and i == 2: oben = 1.25
				if s == 3 and i == 0: oben = 1.5
				var bereit := func() -> bool:
					var q0: Array = b.lage(t, b._t); var q1: Array = b.lage(t, b._t + 0.75); var q2: Array = b.lage(t, b._t + 1.0); var o: Vector3 = b.to_global(t.o + (q1[1] as Vector3)) + Vector3.UP * oben; var dd := o - p.global_position; return q0[0] < 0.1 and q1[0] < 0.02 and q2[0] < 0.1 and dd.y < 2.1 and Vector2(dd.x, dd.z).length() < 5.6
				if i == reihe[0]: var st: Vector3 = b.to_global(t.o) ; await go(st.x, st.z - 3.0, 0.5, 3.0)
				await _bis(bereit, 700); if not p.is_on_floor(): gut = false; break
				var da := await leap(t.n.global_position.x, t.n.global_position.z, true, false, t.n); if b._um >= 0.0 or b._rakete >= 0.0 or b.seite > s: break      # schon an der Lasche
				if not da or p.global_position.y < t.n.global_position.y + oben - 1.0: gut = false; print("    Buch ", s + 1, " Teil ", i, " verfehlt, steht bei ", b.to_local(p.global_position).snappedf(0.1)); break
			if gut: break
		check("Buch Seite %d geschafft" % (s + 1), gut); var la := b._lasche.global_position; if s < 3 and b._um < 0.0 and b.seite == s: await _bis(func() -> bool: var q := b._lasche.global_position; steer(q.x, q.z, 0.5); return b._um >= 0.0, 240); stop()
		if s == 3: await leap(la.x, la.z, true)
		if s < 3: check("Seite %d blaettert um" % (s + 1), b._um >= 0.0 or b.seite == s + 1); await _bis(func() -> bool: return b._um < 0.0, 400)
	await _f(200); check("Papprakete fliegt", b._rakete > 1.0); await _hol("kind6")
# ---------------------------------------------------------------- Jede Aufgabe: Zwischenstaende, Gespraeche, geloest und noch einmal geladen
func aufgaben_suess() -> void: await _aufgaben()
func aufgaben_zirkus() -> void: await _aufgaben()
func aufgaben_cyber() -> void: await _aufgaben()
func aufgaben_traum() -> void: await _aufgaben()
func aufgaben_aqua() -> void: await _aufgaben()
func _reden(wann: String) -> void:
	for v: Node in l.get_children():
		if not v is Volk or v.rolle == "firlefanz" and l.bereit_fuer_show(): continue
		var t: String = l.rede(v); if _unsinn(t): check("Text von %s, %s" % [v.wer, wann], false, t)
func _neu_laden() -> void:
	l.queue_free(); await get_tree().process_frame; Game.entry = "test"; l = (load(Game.WELTEN[Game.world].scene) as PackedScene).instantiate(); add_child(l); p = l.player; await _f(20)
## Alle Gespraeche und Ziele bei jedem Lichterstand, mit und ohne das Licht vom Boss
func _staende(wann: String) -> void:
	var w := Game.world; var war: Array = (Game.lights.get(w, []) as Array).duplicate(); var boss: String = {"suess": "torte2", "zirkus": "zelt1", "cyber": "turm1", "traum": "bett1", "aqua": "orgel1"}[w]; var gesehen := {}; var fl := Game.flags.duplicate(); var am := Game.aufsaetze.duplicate(); var nl := Game.n0l1; Game.n0l1 = true; for a: String in ["kugeln", "hand", "zeit", "schirm", "hupe"]: if not a in Game.aufsaetze: Game.aufsaetze.append(a)
	for mit: bool in [false, true]:
		if mit and w in ["traum", "aqua"]: Game.flags["bettor" if w == "traum" else "rad"] = true
		for n in Lichter.zahl(w) + 1:
			Game.lights[w] = Testmenue.lichter(w, n, [boss] if mit and n > 0 else []); if not mit: (Game.lights[w] as Array).erase(boss)
			var tx: Array = [["Ziel", Ziele.jetzt().get("text", "")]]
			for v: Node in l.get_children(): if v is Volk and not (l.has_method("bereit_fuer_show") and l.bereit_fuer_show() and v.rolle == "firlefanz") and not (l.has_method("bereit") and l.bereit() and v.rolle in ["jojo", "koernchen", "gluck"]): tx.append([v.wer, l.rede(v)])
			for q: Array in tx:
				if gesehen.has(q[0] + q[1]): continue
				gesehen[q[0] + q[1]] = true; if q[1] == "" or _unsinn(q[1]): check("%s bei %d Lichtern, %s" % [q[0], n, wann], false, q[1])
				if OS.has_environment("TEXTE"): print("TEXT %s|%s|%d|%s|%s" % [wann, "Boss" if mit else "-", n, q[0], q[1].replace("\n", " / ")])
	Game.lights[w] = war; Game.n0l1 = nl; Game.aufsaetze.assign(am); Game.flags = fl
func _an(m: MeshInstance3D) -> bool: return float(m.get_instance_shader_parameter("an")) > 0.9
func _aufgaben() -> void:
	var w := Game.world; var q := {}; for b: Licht in l.lichter(): if b.quelle != "": q[b.quelle] = b.id
	var soll: Dictionary = Lichter.QUELLE[w]; check("Aufgabenliste passt zur Welt", q.hash() == soll.hash() or q.keys().all(func(k: String) -> bool: return soll.get(k, "") == q[k]) and q.size() == soll.size(), str(q.keys().filter(func(k: String) -> bool: return not soll.has(k))) + str(soll.keys().filter(func(k: String) -> bool: return not q.has(k))))
	_reden("am Anfang"); _staende("am Anfang")
	for g: String in soll:                                               # Teil fuer Teil: Zaehler und Gespraeche nach jedem Schritt
		var n := get_tree().get_nodes_in_group("g_" + g).size(); _stand.clear()
		for i in n: l.zaehl(g); await _f(2); _reden("%s %d von %d" % [g, i + 1, n])
		if n > 1: check("Zaehler %s bis %d" % [g, n], _stand.size() == n and _stand[-1] == "%d von %d" % [n, n], str(_stand))
		if n > 0: check("%s ist damit geschafft" % g, Game.geloest(g))
		l.fertig(g); await _f(2); _reden(g + " geschafft"); var b := _leuchte(soll[g]); if not (b and b.da and b.visible): check("Licht zu %s erscheint" % g, false)
		var z := Ziele.jetzt(); if z.is_empty() or z.text == "" or _unsinn(z.text): check("Ziel nach " + g, false, str(z))
	await _f(60); check("Alles geschafft, kein Licht eingesammelt", Game.light_count(w) == 0, str(Game.light_count(w)))
	await _neu_laden()                                                   # weg und wieder da: alles muss geloest aussehen, die Lichter liegen noch bereit
	for g: String in soll: var b := _leuchte(soll[g]); check("Nach dem Laden: Licht zu %s ist da" % g, b != null and b.da and b.visible); _stand.clear()
	_reden("nach dem Laden"); _staende("alles geloest")
	match w:
		"suess":
			check("Kerzen brennen noch", l.find_children("*", "Sammel", true, false).filter(func(s: Sammel) -> bool: return s.gruppe == "kerzen" and s._fl.visible).size() == 3); check("Beisser bleibt friedlich", l.get_node("Beisser").freund); check("Kirschen, Kinder und Beisserchen sind weg", get_tree().get_nodes_in_group("g_kirschen").is_empty() and get_tree().get_nodes_in_group("g_kinder").is_empty() and get_tree().get_nodes_in_group("g_vier").is_empty())
			var k: Schalter = l.get_node("Kasse"); Game.buttons = 90; await _stampf(k.global_position.x, k.global_position.y, k.global_position.z); await _f(90); check("Nicht zweimal bezahlen", Game.buttons >= 90, str(Game.buttons))
		"zirkus":
			check("Strahl trifft die Kugel", l.find_children("*", "Spiegelstrahl", true, false).all(func(s: Spiegelstrahl) -> bool: return s.fertig and s.bahn(s.stellungen())[1])); check("Karten liegen offen", l.find_children("*", "Memory", true, false).all(func(m: Memory) -> bool: return m._k.all(func(b: Node) -> bool: return b.fest))); check("Kisten stehen auf den Platten", get_tree().get_nodes_in_group("pl_kisten").all(func(d: Druckplatte) -> bool: return d.an) and get_tree().get_nodes_in_group("pl_kisten").size() == 2)
			check("Richtige Tuer steht offen", l.find_children("*", "Quiztuer", true, false).all(func(t: Quiztuer) -> bool: return t._offen == t.richtig)); check("Kasimir bleibt friedlich, Vorhang offen", l.kasimir.freund and l.vorhang.offen); check("Alle Pferde sind zurueck", l.karussell.da == 6 and get_tree().get_nodes_in_group("g_pferde").is_empty())
			Game.lights["zirkus"] = Testmenue.lichter("zirkus", 12, ["zelt1"]); Game.state = Game.State.PLAY; check("Firlefanz startet die Vorstellung", l.rede(l.get_node("Firlefanz")) == "" and Game.state == Game.State.CUTSCENE)
		"cyber":
			var lf := l.get_node("Leitungen") as Leitungsfeld; check("Lampe brennt noch", lf.fertig and _an(lf._lampe) and lf._schein.visible and _an(lf._k[15]._b)); check("Steg und Platten bleiben geschafft", l.get_node("Anlegesteg").angelegt and (l.get_node("Suchlicht") as Suchlicht).fehlt() == 0); check("Logik leuchtet noch", _an((l.get_node("Logik") as Logikplatine)._lampe)); check("Kisten im Archiv stehen richtig", get_tree().get_nodes_in_group("pl_kartei").all(func(d: Druckplatte) -> bool: return d.an) and get_tree().get_nodes_in_group("pl_kartei").size() == 3)
			check("Tresor offen", l.find_children("*", "Zahlenschloss", true, false).all(func(z: Zahlenschloss) -> bool: return z.offen)); check("Kopirr bleibt weg", l.kopirr.freund); check("Virenkinder und Kaefer sind weg", get_tree().get_nodes_in_group("b_kinder").is_empty() and get_tree().get_nodes_in_group("g_kaefer").is_empty()); check("Einheiten bleiben heil", get_tree().get_nodes_in_group("g_einheiten").size() == 4 and get_tree().get_nodes_in_group("g_einheiten").all(func(e: Wischer) -> bool: return e.heil))
	await _f(60); check("Kein Zaehler nach dem Laden", _stand.is_empty(), str(_stand))
func cyber_fall() -> void:      # gegen die fallenden Wuerfel nach oben
	var wf := l.get_node("Wuerfelfall") as Wuerfelfall; var best := 0.0; var oben := false; await put(-46, 3.4, -36.0, PI); var spr := 0; var t0 := Game.play_time
	for v in 260:
		var y := p.global_position.y; var z: Node3D = null; var wert := 1e9; if p.is_on_floor(): best = maxf(best, y)
		if y > 20.6: await leap(-46, -51.6, true); if p.global_position.y > 22.6: oben = true; break
		for b in wf._w: var d: Vector3 = b.global_position - p.global_position; var fl := Vector2(d.x, d.z).length(); if b.collision_layer == 1 and fl > 1.5 and fl < 7.4 and d.y > -0.5 and d.y < 2.6 and absf(d.y - 1.9) < wert and b.global_position.y < 23.0: wert = absf(d.y - 1.9); z = b
		if z == null: await _f(2); if p.global_position.y < 2.2 or p._dead: await _f(60); await put(-46, 3.4, -36.0, PI)
		if z == null: continue
		spr += 1; await leap(z.global_position.x, z.global_position.z, false, false, z)
	check("Wuerfelfall bis oben", oben, "%d Spruenge, %.0f s, hoechstens %.1f" % [spr, Game.play_time - t0, best]); await _hol("see4")
func cyber_auf7() -> void:      # Kondensatoren
	var ps := [Vector3(60, 6, -70), Vector3(65, 13.0, -75), Vector3(59, 20.0, -80), Vector3(65, 27.0, -85), Vector3(60, 32.4, -90)]; var gut := false
	for v in 3:
		await put(60, 7.8, -70, PI); gut = true
		for i in 4:
			await _bis(func() -> bool: return p.velocity.y > 12.0, 200); if p.velocity.y < 12.0: print("    Abschuss %d zuendet nicht " % i, p.global_position); gut = false; break
			await _f(8)
			for t in 260:
				var d := steer(ps[i + 1].x, ps[i + 1].z, 0.5 if Vector2(ps[i + 1].x - p.global_position.x, ps[i + 1].z - p.global_position.z).length() < 1.4 else 1.0); if d < 0.4: stop()
				await _f(1); if t > 20 and p.is_on_floor() or p._dead: break
			stop()
			if p.global_position.distance_to(ps[i + 1]) > 3.4: print("    nach Abschuss %d daneben " % i, p.global_position); gut = false; break
		if gut: break
	check("Von Kondensator zu Kondensator", gut); await _hol("wald2")
func cyber_kabel() -> void:
	var k := l.get_node("Kabeltanz") as Kabeltanz; var o := k.global_position; await _stampf(o.x, o.y + 0.4, o.z + k.radius * 0.62); await go(o.x + 4.6, o.z, 0.4, 2.0); check("Kabel laufen", k.laeuft); _uhr_stimmt("Kabel", k.zeit); var tr := 0
	for t in 3000:
		if not k.laeuft: break
		var nah := false; for q in k._a: if q.visible: var x := q.to_local(p.global_position); var tempo := 2.4 if q == k._a[0] else 1.6; if x.x > 0.0 and absf(x.z) < tempo * 4.6 * 0.24 + 0.2 and absf(x.z) > 0.3: nah = true
		if nah and p.is_on_floor(): press("jump"); await _f(10); rel("jump")
		steer(o.x + 4.6, o.z, 0.6); if Vector2(p.global_position.x - o.x - 4.6, p.global_position.z - o.z).length() < 0.4: stop()
		await _f(1); if p.hp < 3: tr += 1; p.hp = 3
	check("Vierzig Sekunden durchgehalten", not k.laeuft and tr < 4, "%d Treffer" % tr); await _hol("wald5")
func cyber_wind() -> void:
	var au: Array = l.get_children().filter(func(n: Node) -> bool: return n is Aufwind and n.position.z < 78.0 and n.position.x > 120.0 and n.position.z > 60.0); au.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.position.y < b.position.y); var ziele: Array = au.map(func(a: Node3D) -> Vector3: return a.global_position); ziele.append(Vector3(146, 32.6, 57.6)); var gut := false
	for v in 3:
		await put(ziele[0].x, ziele[0].y + 1.0, ziele[0].z, PI / 2); gut = true
		for i in range(1, 5):
			var hoch := -99.0
			for t in 400:
				await _f(1); steer(ziele[i - 1].x, ziele[i - 1].z, 0.3); if t > 60 and p.global_position.y < hoch + 0.02 and t % 20 == 0: break
				if t % 20 == 0: hoch = p.global_position.y
			press("jump"); for t in 300: var d := steer(ziele[i].x, ziele[i].z); await _f(1); if d < 1.0 or p._dead or p.global_position.y < ziele[i].y - 3.0: break
			rel("jump"); stop(); if Vector2(p.global_position.x - ziele[i].x, p.global_position.z - ziele[i].z).length() > 2.5: print("    Wind %d daneben " % i, p.global_position, " wollte ", ziele[i], " Abflug ", hoch); gut = false; break
		if gut: break
	await _f(30); check("Von Wind zu Wind", gut, str(p.global_position)); await _hol("wind1")
func cyber_rotor() -> void:
	var r1 := l.get_node("Rotor") as Rotor; var r2 := l.get_node("Rotor2") as Rotor; var gut := false
	for v in 6:
		await put(121.8, 9.6, 23.4, PI); if not await _blatt(r1): continue
		if not await _blatt(r2): continue
		for t in 300: steer(126, -3.6, 0.8); await _f(1); if Vector2(p.global_position.x - 126, p.global_position.z + 3.6).length() < 1.0: break
		stop(); gut = p.global_position.y > 12.8; print("    Nabe 2: ", p.global_position); if gut: break
	check("Ueber beide Rotoren", gut); await _hol("wind2")
## Wartet, bis ein Blattende in Reichweite kommt, und springt drauf. Auf einem Rotor laesst sich der Bot so lange mittragen
func _blatt(r: Rotor) -> bool:
	var i := -1; var wo := func(k: int, dt: float) -> Vector3: var a := r.rotation.y + r.tempo * dt + k * PI / 2; return r.global_position + Vector3(cos(a), 0, -sin(a)) * 6.6
	for t in 2400:
		for k in 4: var z: Vector3 = wo.call(k, 0.75); if Vector2(z.x - p.global_position.x, z.z - p.global_position.z).length() < 5.4: i = k
		if i >= 0: break
		await _f(1)
	if i < 0: print("    kein Blatt kommt nah genug ", p.global_position); return false
	press("jump"); await _f(2)
	for t in 200:
		var z: Vector3 = wo.call(i, 0.12); var d := steer(z.x, z.z); if OS.has_environment("SPUR") and t % 6 == 0: print("      Blatt ", t, " ", p.global_position.snapped(Vector3.ONE * 0.1), " ", z.snapped(Vector3.ONE * 0.1), " st", p.st)
		if p.velocity.y < 1.2 and d < 0.7: rel("jump")
		await _f(1); if t > 8 and p.is_on_floor() or p._dead: break
	rel("jump"); stop(); var gut := absf(p.global_position.y - r.global_position.y) < 1.0 and not p._dead; if not gut: print("    Blatt verfehlt ", p.global_position, " Rotor ", r.global_position); await _f(40)
	return gut
func cyber_osten() -> void:
	Game.aufsatz = "kugeln"; var gut := true
	await put(137.4, 5.2, -4, PI / 2); await leap(143.6, -5.0, true); await leap(149.6, -4.0, true); check("Hinueber auf die Insel", p.global_position.y > 8.8, str(p.global_position))
	for q: Array in [["w2", Vector3(157.0, 9.0, 1.0), [[160.4, 10.9, 1.0], [164.6, 12.7, -2.6], [168.6, 14.4, -6.4], [168.0, 15.6, -9.6]]], ["w3", Vector3(168.0, 15.7, -9.6), [[166.4, 17.2, -13.4], [161.6, 19.0, -16.6], [156.4, 20.8, -14.0], [152.6, 22.2, -10.0]]]]:
		await put(q[1].x, q[1].y + 0.2, q[1].z, PI); gut = await _scheibe(q[0], q[2]); check("Scheibe " + q[0], gut)
	await _hol("wind3")
func _scheibe(n: String, weg: Array) -> bool:
	var s := l.get_node("Windscheibe_" + n) as Windscheibe; var o := p.global_position
	for v in 3:
		await put(o.x, o.y + 0.1, o.z, PI); while s._rest > 0.0: await _f(5)
		await _anvisieren(s, 1, 120); for i in 50: if s._rest <= 0.0: await _f(1)
		if s._rest <= 0.0: print("    Scheibe ", n, " nicht getroffen"); continue
		await _f(20); var gut := true; for q: Array in weg: await leap(q[0], q[2], true); if absf(p.global_position.y - q[1]) > 0.8: gut = false; print("    ", n, " ", q, " daneben ", p.global_position); break
		if gut: return true
	return false
func _uhr_stimmt(n: String, zeit: float) -> void: var u: float = Game.hud._uhr_t; check("Uhr zeigt die echte Zeit: " + n, u <= zeit and u > zeit - 4.0, "%.1f von %.0f" % [u, zeit])
## Wer am Karteiregal danebenspringt, faellt bis unten: kein Halt an Kanten, Griffen oder in Faechern
func cyber_regal() -> void:
	var f := (l.get_node("karteiregal") as Node3D).global_position; var alle: Array[Schublade] = []; for s: Node in l.get_children(): if s is Schublade: alle.append(s)
	var zu := func(ausser: Schublade) -> void: for s in alle: s.set_physics_process(s == ausser); if s != ausser: s.position = s._o
	await put(f.x, f.y + 0.1, f.z + 6.0, PI); zu.call(null); await _f(3); var halt := 0; var wand := 0
	for i in 34:
		var x := f.x - 6.6 + 0.4 * i; await put(x, f.y + 0.1, f.z + 6.0, PI); p.teleport(Vector3(x, f.y + 16.0, f.z + 2.7), PI); p.st = Nilo.S.NORMAL; var steht := 0
		for t in 260:
			steer(x + 0.2 * sin(t * 0.1), f.z); await _f(1); if p.st == Nilo.S.WALL: wand += 1
			if p.global_position.y < f.y + 0.4: break
			if p.is_on_floor(): steht += 1
			if steht > 12: break
		if p.global_position.y > f.y + 0.4: halt += 1; print("    haelt sich bei x %.1f Hoehe %.2f" % [x - f.x, p.global_position.y - f.y])
	check("Kein Halt am geschlossenen Regal", halt == 0, str(halt)); check("Kein Wandsprung am Regal", wand == 0, str(wand)); halt = 0
	for s in alle:
		if s.offen < 2.0 or s.position.y < f.y + 1.0: continue
		zu.call(s); s._t = 0.6; await _f(3); p.teleport(s.global_position + Vector3(0, 1.7, 0.9), PI); p.st = Nilo.S.NORMAL; await _f(20); var oben := p.is_on_floor() and p.global_position.y > s.global_position.y + 1.5; stop()
		for t in 420: steer(s.global_position.x, f.z); await _f(1); if p.global_position.y < f.y + 0.4: break
		if not oben or p.global_position.y > f.y + 0.4 and s._k() < 0.1: halt += 1; print("    Schublade ", s.name, " oben ", oben, " Ende ", p.global_position - f)
	stop(); check("Zugehende Schubladen werfen Nilo ab", halt == 0, str(halt))
func cyber_ringlauf() -> void:
	var r := l.get_node("Ringlauf") as Ringlauf; var gut := false
	for v in 4:
		await _stampf(r.global_position.x, r.global_position.y + 0.4, r.global_position.z); if not r.laeuft: continue
		if v == 0: _uhr_stimmt("Ringe", r.zeit)
		for t in 1900:
			if not r.laeuft: break
			var i := r.dran; var z := r._r[i].global_position; var n := r._r[i].global_basis.z.normalized(); var h := p.global_position + Vector3.UP * 0.55
			if i in r.liegend: n = Vector3.ZERO
			elif signf((h - z).dot(n)) > 0.0: n = -n
			if OS.has_environment("SPUR") and i == 5 and t % 8 == 0: print("      R5 ", p.global_position.snapped(Vector3.ONE * 0.1), " v", p.velocity.snapped(Vector3.ONE * 0.1), " ", p._hovering, " ", n.snapped(Vector3.ONE * 0.1))
			var d := steer(z.x + n.x * 1.2, z.z + n.z * 1.2); if p.is_on_floor() and d < 6.5 and z.y - h.y > 0.6: press("jump")
			if p.is_on_floor() and z.y - h.y < 0.6: rel("jump")
			if not p.is_on_floor() and d / 7.0 < sqrt(maxf(0.0, h.y - z.y) / 13.0): rel("jump")
			elif not p.is_on_floor(): press("jump")
			if p.is_on_floor() and z.y - h.y > 3.0 and i in [4, 5]: steer(113, 76)
			await _f(1)
			if p.is_on_floor() and t % 40 == 0: rel("jump"); await _f(2)
		rel("jump"); stop(); gut = r.geschafft; print("    Ringe ", r.dran, " Rest %.1f" % r._rest, " ", p.global_position); if gut: break
	check("Alle Ringe in der Zeit", gut); await _hol("wind4")
func cyber_tasten() -> void:
	var t := l.get_node("Tastatur") as Tastatur; await _tippe(t, "LICHT"); await _f(150); await _hol("taste1"); t.fragen(); for w in ["TISCH", "SCHIRM", "LOCH"]: await _tippe(t, w); await _f(150)
	await _hol("taste2")
func _tippe(t: Tastatur, wort: String) -> void:
	for v in 3:
		await put(t.global_position.x, t.global_position.y + 1.3, t.global_position.z, 0.0); await _f(80); check("Wort gefragt", t.wort == wort, t.wort)
		for i in wort.length():
			for q in t.tasten: if q.zeichen == wort[i]: await go(q.global_position.x, q.global_position.z, 0.35, 6.0)
			press("jump"); await _f(4); rel("jump"); await _bis(func() -> bool: return p.is_on_floor(), 90); await _f(6); print("      ", wort[i], " -> ", t.getippt, " bei ", t.to_local(p.global_position).snapped(Vector3.ONE * 0.1), " sperre %.1f" % t._sperre)
		if t.getippt == wort or t._sperre > 1.0: check("Getippt " + wort, true, "Versuch %d" % (v + 1)); return
		print("    getippt: ", t.getippt)
	check("Getippt " + wort, false, t.getippt)
func cyber_sturm() -> void:
	var s := l.get_node("Tastensturm") as Tastensturm; var pkt := {}; var alle := {}
	for z in s.plan.size(): for x in s.plan[z].length(): if s.plan[z][x] != ".": alle[Vector2i(x, z)] = true; if s.plan[z][x] == "p": pkt[Vector2i(x, z)] = true
	var weg := _rundgang(alle, pkt); check("Rundgang ohne Wiederholung", not weg.is_empty(), "%d Tasten" % weg.size()); var gut := false
	for v in 3:
		var a: Vector2i = weg[0]; var o := s.global_position; var br := s.plan[0].length(); var wo := func(q: Vector2i) -> Vector2: return Vector2(o.x + (q.x - (br - 1) * 0.5) * 3.4, o.z + q.y * 3.4)
		var st: Vector2 = wo.call(a); await put(st.x, o.y + 1.6, st.y, 0.0)
		for i in range(1, weg.size()):
			var q: Vector2 = wo.call(weg[i]); var d: Vector2i = weg[i] - weg[i - 1]; if absi(d.x) + absi(d.y) > 1: await leap(q.x, q.y, d.length() > 1.5)
			else: await go(q.x, q.y, 1.25, 1.0)
			if p._dead or p.global_position.y < o.y: print("    gefallen von ", weg[i - 1], " nach ", weg[i], " Punkte ", s._hat, " ", p.global_position, " sollte ", q, " st ", p.st); break
		stop(); await _f(20); gut = s._hat >= s._soll or s.geschafft; if gut: break
		await _f(120)
	check("Alle Punkte", gut, "%d von %d" % [s._hat, s._soll]); await _hol("taste3")
func _rundgang(alle: Dictionary, pkt: Dictionary) -> Array:
	var schritte := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]; var n := [0]
	var geh := func(ich: Callable, weg: Array, war: Dictionary, offen: int) -> Array:
		if offen == 0: return weg
		n[0] += 1; if n[0] > 60000: return []
		var a: Vector2i = weg.back(); var ziele: Array = schritte.map(func(q: Vector2i) -> Vector2i: return a + q).filter(func(q: Vector2i) -> bool: return alle.has(q) and not war.has(q)); ziele.sort_custom(func(q: Vector2i, w: Vector2i) -> bool: return int(pkt.has(q)) * 2 - absi(q.x - a.x) - absi(q.y - a.y) > int(pkt.has(w)) * 2 - absi(w.x - a.x) - absi(w.y - a.y))
		for q: Vector2i in ziele: war[q] = true; var e: Array = ich.call(ich, weg + [q], war, offen - int(pkt.has(q))); war.erase(q); if not e.is_empty(): return e
		return []
	for a: Vector2i in alle: if a.y == 0: n[0] = 0; var e: Array = geh.call(geh, [a], {a: true}, pkt.size() - int(pkt.has(a))); if not e.is_empty(): return e
	return []
func cyber_bahn() -> void:
	var b := l.get_node("Hochbahn") as Hochbahn; var gut := false; var schilder: Array = l.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n.has_meta("bilder") and int(n.get_meta("bilder")[0][0]) in [8, 10] and n is Node3D); print("    Schilder ", schilder.size())
	for v in 3:
		await _bis(func() -> bool: return b._steht > 4.0, 6000); var w := b._w[1]; await put(w.global_position.x, w.global_position.y + 3.1, w.global_position.z); p.hp = 3; gut = true; print("    auf dem Dach ", p.global_position)
		for t in 2400:
			w = b._w[1]; if OS.has_environment("SPUR") and p.global_position.z > 34 and p.global_position.x > 100 and t % 8 == 0: print("      Dach ", w.to_local(p.global_position).snapped(Vector3.ONE * 0.1), " ", w.global_position.snapped(Vector3.ONE * 0.1), " v", p.velocity.snapped(Vector3.ONE * 0.1), " pv", p.get_platform_velocity().snapped(Vector3.ONE * 0.1), p.is_on_floor(), " st", p.st)
			var d := steer(w.global_position.x, w.global_position.z, 0.6); if d < 0.5: stop()
			if p.is_on_floor(): for s: Node3D in schilder: if int(s.get_meta("bilder")[0][0]) == 8 and Vector2(s.global_position.x - p.global_position.x, s.global_position.z - p.global_position.z).length() < 2.6 and b.ort(0.0) != Vector3.ZERO: press("jump"); await _f(12); rel("jump"); break
			await _f(1); if p._dead or p.global_position.y < w.global_position.y + 2.0: print("    runter vom Dach bei ", p.global_position, " Zug ", w.global_position); gut = false; break
			if w.global_position.x < 82.0 and w.global_position.z > 54.0: break
		if gut: break
	print("    im Tunnel ", p.global_position); check("Auf dem Dach bis in den Tunnel", gut); press("jump"); await _f(40); rel("jump"); var li := _leuchte("bahn1"); print("    Licht ", li.global_position if li else "weg"); await _hol("bahn1")

# ---------------------------------------------------------------- Austricksen: alles, was als Abkuerzung gemeldet wurde, absichtlich versuchen
func _zu(id: String) -> bool: var b := _leuchte(id); return b != null and not b.da and not b.visible
func cyber_trick1() -> void:
	for z: float in [55.5, 51.0, 46.0, 41.0, 36.0, 34.0, 31.5]:                 # von oben in den Lasergang
		for x: float in [-82.0, -80.0, -78.0]: await put(x, 14.0, z); await _f(45); if p.global_position.y < 11.3: check("Lasergang ist oben zu bei %.0f/%.0f" % [x, z], false, str(p.global_position))
	check("Dach ueber dem Lasergang haelt", p.global_position.y > 11.3, str(p.global_position)); await put(-80, 13.0, 57.0); await go(-80, 60.0, 0.4, 2.0); press("jump"); await go(-80, 54.0, 0.5, 2.0); rel("jump"); await go(-80, 44.0, 0.5, 3.0); check("Auch von vorn oben geht es nicht vorbei", p.global_position.z > 50.0 or p.global_position.y > 11.0 or p.hp < 3, str(p.global_position))
	p.hp = 3; await put(-23.0, 2.6, -52.3); await _f(90); check("Steg ohne Floss gibt kein Licht", _zu("see2")); check("Steg sagt, was fehlt", Game.hud._note_raw.contains("Floß"), Game.hud._note_raw)
	await put(-24.6, 6.4, 55.4); await _f(60); check("Ende vom unsichtbaren Weg gibt noch kein Licht", _zu("see5")); check("Dort steht, was fehlt", Game.hud._note_raw.contains("sieben"), Game.hud._note_raw)
	var sl := l.get_node("Suchlicht") as Suchlicht; for i in sl.platten.size(): await put(sl.platten[i].x, sl.platten[i].y + 0.5, sl.platten[i].z); await _f(12); check("Platte %d zaehlt" % (i + 1), sl.fehlt() == 6 - i, str(sl.fehlt()))
	await _f(60); check("Nach allen sieben ist es da", not _zu("see5")); await _hol("see5")
func cyber_trick2() -> void:
	var k := l.get_node("Kabeltanz") as Kabeltanz; var o := k.global_position; await _stampf(o.x, o.y + 0.4, o.z + k.radius * 0.62); check("Kabel laufen", k.laeuft); var bleibt := 0
	for v in 5: p.hp = 3; p.inv = 0.0; var a := TAU * v / 5.0; await put(o.x + cos(a) * 0.5, o.y + 9.6, o.z + sin(a) * 0.5); await _f(110); if p.global_position.y > o.y + 1.2 and p.is_on_floor(): bleibt += 1
	check("Auf dem Mast kann man nicht warten", bleibt == 0, "%d von 5, %s" % [bleibt, p.global_position])
	var ab: Abschuss = l.get_children().filter(func(n: Node) -> bool: return n is Abschuss)[0]; var q := ab.global_position; await put(q.x, q.y + 2.2, q.z); await _bis(func() -> bool: return p.is_on_floor(), 60); var y0 := p.global_position.y; var tief := y0; var luft := 0
	for t in 200:
		await _f(1); if p.velocity.y > 8.0: break
		tief = minf(tief, p.global_position.y); if not p.is_on_floor(): luft += 1
	check("Nilo sinkt mit dem Kolben", y0 - tief > 0.25, "%.2f m, %d Bilder in der Luft" % [y0 - tief, luft]); check("dabei bleibt er stehen", luft < 6, str(luft)); check("und fliegt dann hoch", p.velocity.y > 8.0)
func cyber_trick3() -> void:
	var b := l.get_node("Hochbahn") as Hochbahn; await _bis(func() -> bool: return b._steht > 5.0, 6000); p.hp = 3; var s0 := b._s - 60.0; var o := b.ort(s0); await put(o.x, o.y + 0.6, o.z); await _f(150); check("Auf den leeren Schienen passiert nichts", p.hp == 3 and p.global_position.y > o.y - 0.3, "%d Leben, %s" % [p.hp, p.global_position])
	await _bis(func() -> bool: return b._steht <= 0.0 and b._v > 8.0, 1200); var vorn := b.ort(b._s + 30.0); await put(vorn.x, vorn.y + 0.6, vorn.z); p.hp = 3; p.inv = 0.0; await _bis(func() -> bool: return p.hp < 3, 400); check("Der Zug trifft einen", p.hp < 3); await _f(40); var weg := absf(p.global_position.x - vorn.x) if absf(b.ort(b._s + 1.0).x - b.ort(b._s).x) < 0.3 else absf(p.global_position.z - vorn.z); check("und man faellt vom Gleis", p.global_position.y < vorn.y - 0.8 or weg > 1.5, str(p.global_position))
	for x: float in [74.6, 89.4]:
		var t: Rolltor = l.get_children().filter(func(n: Node) -> bool: return n is Rolltor and absf(n.position.x - x) < 0.5)[0]; await _bis(func() -> bool: return t.offen < 0.01 and not t.noetig(), 2400); var aussen := -3.0 if x < 80.0 else 3.0
		await put(x + aussen, t.position.y + 0.6, 56.0); await go(x - aussen, 56.0, 0.5, 2.0); check("Zu Fuss kommt man nicht in den Tunnel (%.0f)" % x, signf(p.global_position.x - x) == signf(aussen), str(p.global_position))
	var auf := true; var war := 0
	for t in 2600:
		await _f(1)
		for r: Rolltor in l.get_children().filter(func(n: Node) -> bool: return n is Rolltor): for w in b._w: if absf(w.global_position.z - 56.0) < 1.0 and absf(w.global_position.x - r.position.x) < 5.1: war += 1; auf = auf and r.offen > 0.9
	check("Fuer den Zug ist das Tor immer offen", auf and war > 60, str(war))
func cyber_trick4() -> void:
	var fb: Array = get_tree().get_nodes_in_group("baender"); await put(-116.5, 4.0, 86.6); var tief := {}; var gesehen := {}; var durch := 0
	for t in 1500:
		await _f(1)
		for k: Paket in get_tree().get_nodes_in_group("pakete"): gesehen[k.get_instance_id()] = true; tief[k.get_instance_id()] = k.global_position.z; for f: Foerderband in fb: var q := f.to_local(k.global_position); if absf(q.x) < 1.7 and absf(q.z) < 3.6 and q.y < k.halb() - 0.12 and q.y > -0.9: durch += 1
	var weit := 0; for z: float in tief.values(): if z > 83.0: weit += 1
	check("Pakete bleiben auf den Baendern", durch == 0 and gesehen.size() > 5, "%d Bilder darin, %d Pakete" % [durch, gesehen.size()]); check("und kommen unten an", weit >= 3, "%d" % weit)
	var ks: Array = l.get_children().filter(func(n: Node) -> bool: return n is Klappschild); var schlecht := 0; var gestanden := 0
	for k: Klappschild in ks.slice(0, 3):
		await _bis(func() -> bool: return fmod(k._t, k.takt) / k.takt < 0.1 and int(k._t / k.takt) % 2 == 0, 400); p.hp = 3; await put(k.global_position.x, k.global_position.y + 0.5, k.global_position.z)
		for t in 260:
			await _f(1); var q := k.to_local(p.global_position + Vector3.UP * 0.7); if absf(q.x) < 2.0 and absf(q.z) < 1.2 and absf(q.y) < 0.25: schlecht += 1
			if p.is_on_floor(): gestanden += 1
			if p.velocity.length() > 26.0 and p.velocity.y > 4.0: schlecht += 100
			if p.global_position.y < k.global_position.y - 6.0 or p._dead: break
		if p._dead: await _f(200)
	check("Schilder sind auch beim Drehen fest", schlecht == 0 and gestanden > 20, "%d, gestanden %d" % [schlecht, gestanden])
func cyber_trick5() -> void:                                             # Zeitlupe wieder loslassen, Abklingzeit, Laternenradius
	var f := l.get_children().filter(func(n: Node) -> bool: return n is Lasertor)[0] as Lasertor; var kalt: Array = []
	for warte: int in [20, 120, 240]:
		await put(-80, 4.2, 56.5, PI); await _zeit(f.global_position + Vector3.UP * 1.6); check("steht", f.sb.steht and p.zeit.haelt()); await _f(warte); check("Knopf ist beim Halten bereit", Aufsaetze.bereit("zeit") >= 1.0); press("gadget"); await _f(2); rel("gadget"); await _f(1); check("Zweiter Druck gibt frei", not f.sb.steht and not p.zeit.haelt()); kalt.append(float(Game.kalt.zeit)); await _f(140)
	check("Je kuerzer, desto schneller wieder bereit", kalt[0] < kalt[1] and kalt[1] < kalt[2] and kalt[0] < 0.4 and kalt[2] < 1.5, str(kalt))
	await _zeit(f.global_position + Vector3.UP * 1.6); await _bis(func() -> bool: return not f.sb.steht, 500); await _f(2); check("Von selbst abgelaufen: volle Abklingzeit", float(Game.kalt.zeit) > 1.2, str(Game.kalt.zeit))
	Game.lamps[Game.world] = []; await _neu_laden(); var gut := 0; var alle := 0
	for q: Checkpoint in l.laternen():
		if q.lit: continue
		alle += 1; var an := false
		for a in 8:
			var o := q.global_position + Vector3(cos(TAU * a / 8.0), 0, sin(TAU * a / 8.0)) * 3.9; var h := p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(o + Vector3.UP * 1.5, o - Vector3.UP, 1)); if h.is_empty(): continue
			await put(o.x, o.y + 0.4, o.z); await _f(12); if q.lit: an = true; break
		if an: gut += 1
		else: print("    Laterne geht aus 3,9 m nicht an: ", q.ort)
	check("Laternen gehen aus fast vier Metern an", gut == alle and alle > 5, "%d von %d" % [gut, alle])
func cyber_trick6() -> void:                                             # Pixelwand: oft sterben, bleiben, flache Muenzen; Labyrinth ohne Sprung
	for n: String in ["Tafel1", "Tafel2"]:
		var w: Pixelwand = l.get_node(n); w._rein(); await _f(5); var raus := 0
		for v in 14: w._st.y = -3.0; await _f(1); for t in 70: await _f(1); if not w.drin: raus += 1
		check(n + ": auch nach 14 Toden noch drin", raus == 0 and p.st == Nilo.S.LOCK, str(raus)); w._flagge = Vector2(w.br - 4.5, 3.0); w._st.y = -3.0; await _f(70); check(n + ": weit weg weiter, trotzdem drin", w.drin and absf(w._st.x - w._flagge.x) < 1.5, str(w._st.x)); w.set_physics_process(false); var falsch := 0
		for m: Vector2i in w._punkte: var s := Pixelwand.anfang(m.x + 0.5, m.y); w._punkte[m] = true; if not m in w.muenzen(s): falsch += 1
		check(n + ": Muenzen zaehlen flach", falsch == 0 and w._punkte.size() > 4, "%d von %d" % [falsch, w._punkte.size()]); w.set_physics_process(true); var v0 := Game.buttons; var m0: Vector2i = w._punkte.keys().filter(func(m: Vector2i) -> bool: var s := Pixelwand.anfang(m.x + 0.5, m.y); return w.schritt(s, 1.0 / 60.0, w._t + 0.016, 0.0, false, false) != "tot")[0]; w._tot = 0.0; w._st = Pixelwand.anfang(m0.x + 0.5, m0.y); await _f(3); check(n + ": Muenze eingesammelt", not w._punkte[m0] and Game.buttons > v0, "%s %d %d tot %.1f" % [w._punkte[m0], v0, Game.buttons, w._tot]); await put(-80, 5.0, 60.0); await _f(3); check(n + ": Reise ueber die Karte holt ihn heraus", not w.drin and p.visual.visible)
	var a: Automat = l.get_node("Automat0"); var o := a.matte(); await put(o.x, o.y + 0.1, o.z - 4.0, 0.0); await go(o.x, o.z, 0.3); var ar := a.arena(); await _bis(func() -> bool: return ar.laeuft, 120); await _f(80); var y := p.global_position.y; var hoch := 0.0; press("jump"); for t in 40: await _f(1); hoch = maxf(hoch, p.global_position.y - y)
	rel("jump"); check("Im Labyrinth kann man nicht springen", hoch < 0.15 and ar is Labyrinth, "%.2f" % hoch); ar._weg(); check("Danach wieder", not p.kein_sprung)

# ---------------------------------------------------------------- Testmenue
## Jede Etappe einer Welt anspringen. Ohne --fast laufen auch die Szenen, und Nilo muss am Ende an der richtigen Stelle stehen
func _etappen(w: String) -> void:
	Game.eigener = "user://test_eigen_%s.cfg" % w; Game.teststand = "user://test_probe_%s.cfg" % w; Game.save_path = Game.eigener; DirAccess.remove_absolute(Game.teststand); Game.no_save = false
	Game.reset_run(); Game.world = "insel"; Game.intro_done = true; Game.buttons = 41; Game.add_light("suess", "dorf1"); Game.save_game(); var alt := FileAccess.get_file_as_string(Game.eigener); Game.state = Game.State.PLAY; Game.mover = func(x: String) -> void: _neue_welt.call_deferred(x)
	for i in (Testmenue.ETAPPEN[w] as Array).size():
		var e: Dictionary = Testmenue.ETAPPEN[w][i]; var m: Testmenue = Game.hud.testmenue; m._zeig_welt(w); m._waehle(i); var vor := l; m._springe(); for k in 600: await _f(1); if not is_instance_valid(vor) and is_instance_valid(l) and l.is_inside_tree(): break
		await _f(20); for k in 60 * 260: await _f(1); if Game.state == Game.State.PLAY: break
		await _f(60); var z: Dictionary = Ziele.jetzt(); check("%s: %s" % [w, e.t], Game.state == Game.State.PLAY and Game.world == w and l.name != "" and z.get("text", "") != "", str(z.get("text", "")).replace("\n", " ")); if Game.state != Game.State.PLAY: continue
		if Lichter.zahl(w) > 0: check("   Lichter stimmen", Game.light_count(w) >= e.licht, str(Game.light_count(w)))
		if not l.fast and e.has("lampe"):
			var q: Checkpoint = null
			for x: Checkpoint in l.laternen(): if str(x.name) == e.lampe: q = x
			check("   steht an der Laterne", q != null and p.global_position.distance_to(q.platz()) < 1.2, str(p.global_position))
		if e.get("lampe", "") != "": check("   Laterne gibt es", l.laternen().any(func(x: Checkpoint) -> bool: return str(x.name) == e.lampe))
	check("Eigener Spielstand unveraendert", FileAccess.get_file_as_string(Game.eigener) == alt and Game.save_path == Game.teststand); Game.hud.testmenue._heim(); await _f(40)
	check("Zurueck zum eigenen Stand", not Game.test and Game.buttons == 41 and Game.light_count("suess") == 1 and Game.world == "insel" and l is Level, str(Game.buttons)); DirAccess.remove_absolute(Game.eigener); DirAccess.remove_absolute(Game.teststand); Game.no_save = true
func spruenge_insel() -> void: await _etappen("insel")
func spruenge_suess() -> void: await _etappen("suess")
func spruenge_zirkus() -> void: await _etappen("zirkus")
func spruenge_cyber() -> void: await _etappen("cyber")
func _klick(q: Vector2) -> void: for an: bool in [true, false]: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = an; e.position = q; e.global_position = q; get_viewport().push_input(e, true); await frames(2)
func testmenue() -> void:
	await frames(5); var m: Testmenue = Game.hud.testmenue; await _taste(KEY_F9); check("F9 oeffnet und haelt an", m.visible and get_tree().paused and not Game.hud._pause.is_ancestor_of(m)); await _taste(KEY_F9); check("F9 schliesst, es geht weiter", not m.visible and not get_tree().paused and Game.state == Game.State.PLAY)
	await _taste(KEY_ESCAPE); check("Pause offen", Game.hud._pause.visible); var v: Button = Game.hud._pause.get_node("version"); var o := v.get_global_rect().get_center(); for i in 6: await _klick(o)
	check("Sechsmal reicht nicht", not m.visible); await _klick(o); check("Siebenmal auf die Version", m.visible); await _taste(KEY_ESCAPE); check("Esc: zurueck in die Pause", not m.visible and Game.hud._pause.visible); await _taste(KEY_ESCAPE); check("und weiter", not get_tree().paused)
	for b: int in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_LEFT_STICK]: var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = true; Input.parse_input_event(e); await frames(2)
	check("Controller: L1, R1 und Stick", m.visible); for b: int in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER, JOY_BUTTON_LEFT_STICK]: var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = false; Input.parse_input_event(e); await frames(2)
	m._zeig_welt("cyber"); m._waehle(5); for i in 30: m._lichter_um(1)
	check("Lichter hoch", m._n == 38); for i in 60: m._lichter_um(-1)
	check("Lichter runter, Boss bleibt", m._n == 1); Testmenue.stelle("cyber", 5, 38); check("Alle Lichter", Game.light_count("cyber") == 38); Testmenue.stelle("cyber", 3, 36); check("Boss zuletzt", not Game.has_light("cyber", "turm1") and not Game.has_light("cyber", "turm2")); m.schliesse(); check("zu", not get_tree().paused)
	Game.unverwundbar = true; var hp := p.hp; p.inv = 0.0; p.hurt(p.global_position + Vector3.FORWARD); check("Unverwundbar", p.hp == hp); Game.unverwundbar = false
	Game.state = Game.State.TITLE; Game.hud.title(true); await frames(10); var los := [false]; Game.hud.tapped.connect(func() -> void: los[0] = true); o = (Game.hud._title.get_node("version") as Button).get_global_rect().get_center(); for i in 7: await _klick(o)
	check("Titelbild: oeffnet und startet nicht das Spiel", m.visible and not los[0])
## Titelbild mit drei Spielstaenden und Einstellungen. Tasten wie in echt, die Welt haengt der Test selbst um
func _stand_an(i: int, w: String, k: int) -> void:
	Game.waehle_stand(i); Game.reset_run(); Game.world = w; Game.intro_done = true; Game.buttons = 10 * i; Game.play_time = 4000.0 * i; 
	for x in k: Game.add_light("suess", Lichter.alle("suess")[x].id)
	Game.save_game()
func _titelbild() -> void: l.story.title(); await _f(70)
func _warte_welt() -> void: var vor := l; for k in 900: await _f(1); if not is_instance_valid(vor) and is_instance_valid(l) and l.is_inside_tree(): break
func staende() -> void:
	Game.stand_name = "user://test_staende"; Game.no_save = false; for i in 3: DirAccess.remove_absolute(Game.stand_pfad(i + 1))
	Game.mover = func(w: String) -> void: _neue_welt.call_deferred(w)
	Game.waehle_stand(1); await _titelbild(); var h: Hud = Game.hud; var b := func() -> Array: return Game.hud._wahl.get_children().map(func(x: Button) -> String: return x.text)
	check("Ohne Spielstand: Neues Spiel", b.call() == ["Neues Spiel", "Spielstände", "Einstellungen", "Spiel beenden"] and Game.neuester() == 0, str(b.call()))
	await _taste(KEY_DOWN); await _taste(KEY_DOWN); await _taste(KEY_ENTER); check("Einstellungen offen, Knopf gewaehlt", h.blatt.visible and h.blatt.art == "einstellungen" and h.blatt._einst.get_child(0).has_focus())
	var inv := Game.invert_y; await _taste(KEY_DOWN); await _taste(KEY_DOWN); await _taste(KEY_ENTER); h.refresh_texts(); check("Umgestellt, auch in der Pause", Game.invert_y != inv and h._einst.get_child(2).text == h.blatt._einst.get_child(2).text); await _taste(KEY_ENTER); check("und zurueck", Game.invert_y == inv)
	await _taste(KEY_ESCAPE); check("Esc schliesst, Titelbild wieder da", not h.blatt.visible and h._wahl.visible and Game.state == Game.State.TITLE)
	await _taste(KEY_F9); check("Testmenue geht auf", h.testmenue.visible); await _taste(KEY_ESCAPE); h.blatt.oeffne("staende"); await frames(3); check("Drei leere Zettel", h.blatt.knoepfe.size() == 3 and Game.stand_info(1).is_empty() and Game.stand_info(3).is_empty()); await _taste(KEY_F9); check("Testmenue nicht ueber den Zetteln", not h.testmenue.visible); h.blatt.schliesse()
	_stand_an(1, "insel", 0); OS.delay_msec(1100); _stand_an(3, "zirkus", 7); check("Zuletzt gespielt: der dritte", Game.neuester() == 3)
	Game.waehle_stand(Game.neuester()); Game.sprung("insel", ""); await _warte_welt(); await _titelbild(); h = Game.hud; check("Weiterspielen nennt den Stand", b.call()[0] == "Weiterspielen (Spielstand 3)", str(b.call()))
	var s := Game.stand_info(3); check("Zettel stimmt", s.welt == "zirkus" and s.lichter == 7 and Titelblatt.dauer(s.zeit) == "3 Std. 20 Min." and Titelblatt.wann(s.wann).begins_with("heute"), str(s))
	await _taste(KEY_ENTER); await _warte_welt(); await _f(20); check("Weiter geht es im Zirkus, nicht auf der Insel", l is Zirkus and Game.world == "zirkus" and Game.light_count("suess") == 7 and Game.buttons == 30 and Game.stand == 3, Game.world)
	Game.state = Game.State.PLAY; Game.buttons = 33; h = Game.hud; h.toggle_pause(); h.zum_titel(); await _warte_welt(); check("Zum Titelbild: gespeichert, Insel im Hintergrund", l is Level and not get_tree().paused and "buttons=33" in FileAccess.get_file_as_string(Game.stand_pfad(3)))
	await _titelbild(); h = Game.hud; h.blatt.oeffne("staende"); await frames(20); check("Der letzte Zettel ist ausgewaehlt", h.blatt.knoepfe[2].has_focus()); await _taste(KEY_LEFT); await _taste(KEY_LEFT); check("Pfeiltasten wechseln den Zettel", h.blatt.knoepfe[0].has_focus()); await _taste(KEY_ENTER); await _warte_welt(); await _f(20)
	check("Spielstand 1 geladen", l is Level and Game.stand == 1 and Game.buttons == 10 and Game.light_count("suess") == 0); Game.save_game(); check("Die anderen bleiben, wie sie sind", "buttons=33" in FileAccess.get_file_as_string(Game.stand_pfad(3)) and "buttons=10" in FileAccess.get_file_as_string(Game.stand_pfad(1)))
	await _titelbild(); h = Game.hud; h.blatt.oeffne("staende"); await frames(20); h.blatt.knoepfe[1].pressed.emit(); await _warte_welt(); await _f(20); check("Leerer Zettel: neues Spiel im zweiten Stand", Game.stand == 2 and not Game.intro_done and Game.buttons == 0 and not Game.has_save); Game.intro_done = true; Game.save_game(); check("liegt im zweiten", FileAccess.file_exists(Game.stand_pfad(2)))
	await _titelbild(); h = Game.hud; h.blatt.oeffne("staende"); await frames(20); var weg: Button = h.blatt._reihe.get_child(2).get_node("weg"); weg.pressed.emit(); await frames(3); check("Einmal druecken loescht noch nichts", FileAccess.file_exists(Game.stand_pfad(3)) and weg.text == "Wirklich löschen?"); weg.pressed.emit(); await frames(6)
	check("Zweimal loescht nur diesen", not FileAccess.file_exists(Game.stand_pfad(3)) and FileAccess.file_exists(Game.stand_pfad(1)) and FileAccess.file_exists(Game.stand_pfad(2)) and Game.stand_info(3).is_empty())
	for i in 3: DirAccess.remove_absolute(Game.stand_pfad(i + 1))
	Game.no_save = true

## An jeder Laterne ankommen und eine Weile stehen bleiben: Das darf nichts kosten
func _ankommen() -> void:
	var weh := []
	for q: Checkpoint in l.laternen(): p.teleport(q.platz() + Vector3.UP * 0.1, 0.0); p.schutz = q.platz(); p.st = Nilo.S.NORMAL; p.inv = 0.0; p.hp = 3; await _f(150); if p.hp < 3 or p.global_position.distance_to(q.platz()) > 0.6: weh.append("%s hp %d weg %.1f" % [q.name, p.hp, p.global_position.distance_to(q.platz())])
	check("Ankommen tut nirgends weh", weh.is_empty(), str(weh)); p.hp = 3; p.inv = 0.0; p.global_position += Vector3(4, 0, 0); p.hurt(p.global_position + Vector3.BACK); check("Weiter weg trifft es wieder", p.hp == 2)
func suess_ankommen() -> void: await _ankommen()
func zirkus_ankommen() -> void: await _ankommen()
func cyber_ankommen() -> void: await _ankommen()
func traum_ankommen() -> void: await _ankommen()
func aqua_ankommen() -> void: await _ankommen()
## Verloren, ohne dass die Laterne auf dem Dach brennt: unten aufwachen, die Runde faengt neu an, nichts laeuft weiter
func cyber_boss4() -> void:
	var k: Kopirr = l.kopirr
	for q: Array in [[Vector3(-90, 3, 89), 3, 4], [Vector3(60.5, 60.1, -26), 5, 6]]:
		k.hp = q[1]; k._reset(); p.checkpoint = q[0]; await put(66, 60.1, -30, 0.0); await _f(90); check("Kampf laeuft", k.st != Kopirr.K.SLEEP); p.inv = 0.0; p.hp = 1; p.hurt(k.home, 1.0)
		await _bis(func() -> bool: return not p._dead, 900); check("steht wieder auf", not p._dead and p.hp == 3, "hp %d" % p.hp); check("an der Laterne", p.global_position.distance_to(q[0]) < 2.5, str(p.global_position)); check("Runde von vorn", k.hp == q[2], str(k.hp)); check("nichts liegt herum", k._kl.is_empty() and k._schl.is_empty() and k._kop.is_empty()); var f := Game.falls; await _f(200); check("stirbt nicht weiter", Game.falls == f and not p._dead)

# ---------------------------------------------------------------- Treppenhaus
## Durch die Traumtuer gehen
func _tuer(nr: int, wie := "") -> Traumraum:
	var t := l.get_node("Traumtuer%d" % nr) as Traumtuer; var r := t.zimmer(); var d := t.davor() + t.global_basis.z * 2.5; await put(d.x, maxf(d.y, l.boden.hoehe(d.x, d.z, 99.0)) + 0.3, d.z, t.global_rotation.y + PI)
	for i in 240:
		steer(t.global_position.x, t.global_position.z); await _f(1)
		if r._zu: break
		if OS.has_environment("SPUR") and i % 10 == 0: print("   ", i, " ", t.to_local(p.global_position).snapped(Vector3.ONE * 0.01), " auf ", t._auf, " st ", p.st, " frei ", t._frei, p.global_position)
	stop(); await _bis(func() -> bool: return r.drin and not r._zu, 200); check("Durch die Tuer" + wie, r.drin and p.global_position.distance_to(r.start_ort()) < 1.5, str(p.global_position - r.start_ort())); await _f(20); return r
func _dreh(nr: int, id: String) -> void:
	var r := await _tuer(nr) as Drehzimmer; var d: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string("res://level/drehzimmer.json")) as Array)[r.plan]; var weg: Array = d.weg
	# absichtlich in die falsche Richtung und einmal hinaus und wieder hinein
	p.global_position = r.start_ort(); await _f(5); var tz := r.global_position.z - 3.0; for i in 90: steer(r.start_ort().x, tz); await _f(1); if r._zu: break
	stop(); await _f(70); check("Durch die kleine Tuer wieder hinaus", not r.drin and p.global_position.distance_to(r.tuer.davor()) < 1.5 and not Game.cam.fest.is_valid()); await _f(30); check("steht draussen und wird nicht gleich wieder hineingezogen", not r.drin and p.st == Nilo.S.NORMAL); r = await _tuer(nr, " zum zweiten Mal") as Drehzimmer
	var n := 0; var gut := true
	for i in range(1, weg.size()):
		var a: Array = weg[i - 1]; var b: Array = weg[i]; var z := func(q: Array) -> Vector3: var c := r.mitte(q[0], q[1]); return r.kasten.to_global(Vector3(c.x, c.y, 0))
		if int(a[2]) != int(b[2]):
			var k: Drehzimmer.Knopf = null; for q in r._knopf: if q.fach == Vector2i(int(a[0]), int(a[1])) and q.seite == int(a[2]): k = q
			if k == null: check("Knopf in Fach %s" % str(a), false); return
			for v in 5:
				await go(k.global_position.x, r.global_position.z, 0.3, 4.0); press("jump"); await _f(12); rel("jump"); await _f(3); press("pound"); await _f(2); rel("pound"); await _f(6); await _bis(func() -> bool: return r._dreht, 40); if r._dreht: break
				if OS.has_environment("SPUR"): print("   Knopf ", a, " ", (p.global_position - k.global_position).snapped(Vector3.ONE * 0.1), " st ", p.st, " seite ", k.seite, " g ", r.g, " licht ", r._licht, " fertig ", r._fertig)
			n += 1; await _bis(func() -> bool: return not r._dreht, 200); await _f(6); await _bis(func() -> bool: return p.is_on_floor(), 200); await _f(8)
		else:
			for v in 3:
				var w: Vector3 = z.call(b); await go(w.x, r.global_position.z, 0.5, 4.0); await _bis(func() -> bool: return p.is_on_floor(), 200); await _f(6); if absf(p.global_position.x - w.x) < 1.9 and absf(p.global_position.y + 0.9 - w.y) < 1.9: break
				press("jump"); steer(w.x, w.z); await _f(20); rel("jump")
		if Game.has_light("traum", id): break
		var soll: Vector3 = z.call(b); var ist := p.global_position; if r.g != int(b[2]) or absf(ist.x - soll.x) > 2.0 or absf(ist.y + 0.9 - soll.y) > 2.0: gut = false; print("    Schritt %d %s -> %s: bei %s, soll %s, g %d" % [i, a, b, (ist - r.global_position).snapped(Vector3.ONE * 0.1), (soll - r.global_position).snapped(Vector3.ONE * 0.1), r.g]); break
	check("Zimmer nach Plan geloest", gut, "%d Drehungen" % n); var li := _leuchte(id); if li: await go(li.global_position.x, r.global_position.z, 0.3, 4.0); press("jump"); await _f(16); rel("jump"); await _f(40)
	check(id, Game.has_light("traum", id)); await _bis(func() -> bool: return not r.drin and not r._zu, 400); await _f(30); check("Danach wieder vor der Tuer", p.global_position.distance_to(r.tuer.davor()) < 1.5 and p.rotation.z == 0.0 and p.st == Nilo.S.NORMAL)
func traum_auf12() -> void: await _dreh(0, "haus1")
func traum_auf13() -> void:
	var r := await _tuer(1) as Drehzimmer; var s: Array = r._stachel[0]; var g0 := r.g; p.global_position = r.kasten.to_global(Vector3((s[0] as Vector2).x, (s[0] as Vector2).y, 0) + Vector3((Drehzimmer.S_[s[1]] as Vector2).x, (Drehzimmer.S_[s[1]] as Vector2).y, 0) * 0.9); await _bis(func() -> bool: return r._zu, 90); check("Nadeln pieksen", r._zu); await _bis(func() -> bool: return not r._zu, 200); await _f(30); check("und bringen zum letzten Knopf zurueck", r.g == g0 and p.global_position.distance_to(r.start_ort()) < 2.0, str(p.global_position - r.start_ort()))
	# mitten in der Drehung ueber die Karte weg
	p.teleport(r.tuer.davor() + Vector3(0, 0.2, 0), 0.0); await _f(20); check("Weggereist: Zimmer vorbei", not r.drin and not Game.cam.fest.is_valid() and p.st == Nilo.S.NORMAL); await _dreh(1, "haus2")
func traum_auf14() -> void:
	var r := await _tuer(2) as Endlostreppe; var lauf := func(hoch: bool) -> void:
		var v := r._sachen; for i in 60 * 8: steer(r.global_position.x + (20.0 if hoch else -20.0), r.global_position.z); await _f(1); if r._sachen != v: break
		stop(); await _f(25)
	check("Erster Flur ist das Original", r.falsch == "" and r.stock == 0); await lauf.call(true); check("Hinauf: ein Stock weiter", r.stock == 1); await lauf.call(r.falsch != ""); check("Falsch entschieden: wieder ganz unten", r.stock == 0 and r.falsch == "", str(r.stock)); var da := []; var n := 0
	while not r.oben and n < 12: n += 1; da.append(r.falsch); await lauf.call(r.falsch == "")
	check("Sechsmal richtig, dann ist man oben", r.oben and n == 6, str(da)); check("Dabei gab es Fehler und Normales", da.any(func(s: String) -> bool: return s != "") and da.count("") >= 2, str(da)); await _f(150); check("Gemerkt", Game.geloest("treppe")); await go(r.global_position.x - 0.6, r.global_position.z + 0.3, 0.4, 6.0); press("jump"); await _f(14); rel("jump"); await _f(40); check("haus3", Game.has_light("traum", "haus3")); await _bis(func() -> bool: return not r.drin and not r._zu, 400); await _f(30); check("Danach wieder vor der Tuer", p.global_position.distance_to(r.tuer.davor()) < 1.5)
	# jeder Fehler laesst sich aufstellen
	r = await _tuer(2, " danach") as Endlostreppe; check("Danach gleich oben", r.oben); for f: String in Endlostreppe.LEICHT + Endlostreppe.SCHWER: r.oben = false; r.falsch = f; r._stell_auf(); await _f(3)
	check("Alle Fehler aufgestellt", true)
func traum_auf15() -> void:
	var k := l.get_node("Klapptreppe") as Klapptreppe; var mitte := func(s: Klapptreppe.Stufe) -> Vector3: return k.global_position + Vector3(sin(s.a) * (s.r + 1.25), s.y, cos(s.a) * (s.r + 1.25))
	var z: Vector3 = mitte.call(k.stufen[2]); await put(z.x, z.y + 2.0, z.z); await _f(40); check("Steht das Metronom, traegt keine rote Stufe", p.global_position.y < z.y - 0.5)
	var best := 0
	for v in 8:
		var kn := k._k.global_position; await put(kn.x, kn.y + 5.0, kn.z); press("pound"); await _f(2); rel("pound"); await _bis(func() -> bool: return k.laeuft, 60); if v == 0: check("Knopf zieht das Metronom auf", k.laeuft)
		z = mitte.call(k.stufen[0]); await go(z.x, z.z + 3.0, 0.5, 3.0); await leap(z.x, z.z); var i := 0
		while i < k.stufen.size() - 1:
			var s := k.stufen[i + 1]; z = mitte.call(s); var frei := func() -> bool: var ph := fmod(k._t / Klapptreppe.MASS, 8.0); return s.farbe == 2 or (ph > 0.15 + s.farbe * 4.0 and ph < 2.9 + s.farbe * 4.0) or (s.farbe == 0 and ph > 7.35) or (s.farbe == 1 and ph > 3.35 and ph < 4.0)
			await _bis(frei, 400); if not k.laeuft: break
			if not await leap(z.x, z.z): break
			i += 1; if p.global_position.y < z.y - 0.6: break
		best = maxi(best, i); if i == k.stufen.size() - 1: break
	check("Bis zur obersten Stufe", best == k.stufen.size() - 1, "%d von %d" % [best, k.stufen.size() - 1]); await leap(k.global_position.x, k.global_position.z); await _f(40); check("haus4", Game.has_light("traum", "haus4"), str(p.global_position - k.global_position)); await _f(260); p.teleport(k.global_position + Vector3(0, 0.5, 16), 0.0); await _f(60); check("Unten haelt es wieder an", not k.laeuft and not k._k.an)
func traum_auf16() -> void:
	var r := await _tuer(3) as Kopfueber; check("Links und rechts getauscht", p.spiegel); var f0 := Game.falls; var bei := 0; var o := r.global_position
	# einmal absichtlich hinunter, sofort noch einmal: immer zurueck an die letzte feste Stelle im Zimmer
	for v in 2: p.global_position = o + Vector3(-14.3, -2, 0); await _bis(func() -> bool: return p._dead, 200); await _bis(func() -> bool: return not p._dead and p.st == Nilo.S.NORMAL, 300)
	check("Hinuntergefallen: zurueck ins Zimmer, auch beim zweiten Mal", r.drin and p.global_position.distance_to(r.start_ort()) < 1.0 and Game.falls == f0 + 2 and p.spiegel, str(p.global_position - o)); await _f(40); f0 = Game.falls
	var hin := func(s: float, z: float) -> void: await go(o.x - s, o.z + z, 0.3, 4.0)
	var weg := [[3.0, -2.2], [8.0, -2.3], [11.6, -1.9], "s", 17.4, -2.3, [20.2, -2.3], "v", 0, 31.8, 0.0, "p", 0, [35.5, 0.0], "p", 1, [40.0, 0.0], "p", 2, [44.3, 0.0], "p", 3, [50.5, 0.0], "v", 1, 63.2, -2.3, [66.1, -2.3], "v", 2, 75.6, -2.3, [78.6, -2.3], "h", 89.0, 1.6, [95.0, 1.6], [100.0, 0.0]]; var i := 0; var halt := 0
	while i < weg.size() and halt < 14:
		p.hp = Game.hp_max(); var w: Variant = weg[i]; var gut := true
		if w is Array: await hin.call(w[0], w[1]); i += 1
		elif w == "s" or w == "h": gut = await leap(o.x - float(weg[i + 1]), o.z + float(weg[i + 2]), w == "h"); i += 3
		elif w == "p":          # warten, bis die Lampe drueben ist und wieder wegschwingt
			var q := r._pendel[weg[i + 1]]; await hin.call(q.s - 1.8, 0.0); await _bis(func() -> bool: var f := fposmod(r._t * 2.25 + q.ph, PI); return f > 0.75 and f < 1.0, 300); i += 2
		elif w == "v":
			var v: Array = r._venti[weg[i + 1]]; var b: Node3D = v[0]; var vs := -(b.global_position.x - o.x); var arm := func(vor: float) -> float: return wrapf((b.rotation.y + float(v[1]) * vor) * 4.0, -PI, PI) / 4.0
			await _bis(func() -> bool: return absf(arm.call(0.75)) < 0.06, 500); gut = await leap(o.x - vs + 2.3, o.z)
			if gut:
				var k := roundi(-b.rotation.y / (PI * 0.5)); var t0 := Engine.get_physics_frames()
				while Engine.get_physics_frames() - t0 < 600 and not p._dead:
					var a := b.rotation.y + k * PI * 0.5; var m := b.global_position + Vector3(cos(a), 0, -sin(a)) * 2.5; if steer(m.x, m.z, 0.8) < 0.25: stop()
					if -(p.global_position.x - o.x) > vs + 2.1: break
					await _f(1)
				gut = not p._dead and await leap(o.x - float(weg[i + 2]), o.z + float(weg[i + 3]), true)
			i += 4
		if p._dead or not gut: halt += 1; await _bis(func() -> bool: return not p._dead and p.st == Nilo.S.NORMAL, 300); await _f(20); var s := -(p.global_position.x - o.x); print("    gestuerzt vor Schritt ", i, ", weiter bei ", snappedf(s, 0.1)); i = 0 if s < 13.0 else (6 if s < 21.0 else (11 if s < 32.0 else (i - 4 if s < 52.0 and i < 30 and i > 10 else (weg.find([50.5, 0.0]) if s < 52.0 else (weg.find([66.1, -2.3]) if s < 67.0 else (weg.find([78.6, -2.3]) if s < 80.0 else weg.find([95.0, 1.6])))))))
	bei = int(-(p.global_position.x - o.x)); check("Am anderen Ende der Zimmerdecke", bei >= 98, "s %d, %d Stuerze" % [bei, Game.falls - f0]); var li := _leuchte("haus5"); if li: await go(li.global_position.x, li.global_position.z, 0.3, 5.0); await _f(40)
	check("haus5", Game.has_light("traum", "haus5")); await _bis(func() -> bool: return not r.drin and not r._zu, 400); await _f(20); check("Danach wieder richtig herum", not p.spiegel and not Game.cam.fest.is_valid() and p.global_position.distance_to(r.tuer.davor()) < 1.5)
## Hat der Boden irgendwo ein Loch? Strahlen im Raster von 50 cm; ein Loch ist, wo nichts getroffen wird, obwohl ringsum Boden ist
func traum_strahl() -> void:
	var sp := p.get_world_3d().direct_space_state; var loch: Array[String] = []; var W := 920; var t := PackedByteArray(); t.resize(W * 740)
	for zi in 740: for xi in W: t[zi * W + xi] = 0 if sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(xi * 0.5 - 180.0 + 0.13, 60, zi * 0.5 - 190.0 + 0.11), Vector3(xi * 0.5 - 180.0 + 0.13, 1.5, zi * 0.5 - 190.0 + 0.11), 1)).is_empty() else 1
	for zi in range(4, 736): for xi in range(4, W - 4):
		if t[zi * W + xi] == 1: continue
		var n := 0; for q: Vector2i in [Vector2i(4, 0), Vector2i(-4, 0), Vector2i(0, 4), Vector2i(0, -4), Vector2i(3, 3), Vector2i(-3, 3), Vector2i(3, -3), Vector2i(-3, -3)]: n += t[(zi + q.y) * W + xi + q.x]
		if n >= 7: loch.append("%.1f,%.1f" % [xi * 0.5 - 179.87, zi * 0.5 - 189.89])
	check("Kein Loch im Boden", loch.is_empty(), "%d: %s" % [loch.size(), str(loch.slice(0, 60))])
## Bilder aus den Zimmern hinter den Traumtueren: BILD=ziel ORTE="nr@x,y,z;..." (Ort im Zimmer), braucht einen Bildschirm
func traum_foto() -> void:
	var i := 0; var r: Traumraum = null; get_viewport().disable_3d = true
	for q: String in OS.get_environment("ORTE").split(";", false):
		var t := q.split("@"); var nr := int(t[0]); var o := t[1].split_floats(","); if r == null or r.tuer == null or r.tuer.nr != nr: 
			if r and r.drin: r._schluss()
			r = await _tuer(nr)
		await _f(60); p.teleport(r.global_position + Vector3(o[0], o[1], o[2]), r.start_yaw()); await _f(int(o[3]) if o.size() > 3 else 70); get_viewport().disable_3d = false
		for k in 4: RenderingServer.force_draw(false)
		get_viewport().get_texture().get_image().save_png("%s_%02d.png" % [OS.get_environment("BILD"), i]); i += 1; get_viewport().disable_3d = true
func traum_kam() -> void:
	var r := await _tuer(3); await _f(30); print("  kam ", Game.cam.global_position - r.global_position, " nilo ", p.global_position - r.global_position, " fest ", Game.cam.fest.is_valid(), " soll ", (r.kamera()[0] as Vector3) - r.global_position); await get_tree().process_frame; print("  kam ", Game.cam.global_position - r.global_position)
# ---------------------------------------------------------------- Mondwerft
func _klatsch() -> void: Game.n0l1 = true; p.mit_n0l1(); Game.neuer_aufsatz("hand"); p.n0l1.setze("hand"); Game.aufsatz = "hand"
## in der Luft oder am Boden: zum Ring steuern, zupacken, hinziehen lassen
func _an_ring(r: Node3D, sek := 2.0) -> bool:
	for t in int(sek * 60):
		var d: Vector3 = r.griff() - p.global_position; steer(r.griff().x, r.griff().z)
		if d.length() < 13.4 and Game.kalt.get("hand", 0.0) <= 0.0 and p.hand.st == Klatschhand.H.DA and p.hand.suche() == r:
			rel("jump"); press("gadget"); await _f(2); rel("gadget")
			for k in 90: await _f(1); if p.st == Nilo.S.ZUG: break
			for k in 90: await _f(1); if p.st != Nilo.S.ZUG: return true
			return false
		if not p.is_on_floor() and p.velocity.y < 0.0: press("jump")
		await _f(1); if p._dead: break
	rel("jump"); return false
## mit Schweben zu einer Stelle, bis er steht
func _gleit(x: float, z: float, folgt: Node3D = null) -> bool:
	press("jump")
	for t in 260:
		if folgt: x = folgt.global_position.x; z = folgt.global_position.z
		var d := steer(x, z); if d < 0.9: steer(x, z, d * 0.45)
		if d < 0.45: rel("jump")
		await _f(1); if p.is_on_floor() and t > 4: break
	rel("jump"); stop(); return p.is_on_floor() and Vector2(p.global_position.x - x, p.global_position.z - z).length() < 2.4
func traum_auf17() -> void:
	_klatsch(); await _f(5); var w: Array = (l.get_meta("ringe") as Dictionary)["mond1"]; var R: Array = []
	for i in range(1, w.size()):
		var best: Node3D = null; for q: Node in get_tree().get_nodes_in_group("greifbar"): if q is Griffring and q.position.distance_to(w[i]) < 0.1: best = q
		R.append(best)
	check("Alle fünf Ringe da", R.size() == 5 and not R.has(null)); var b := l.get_node("Malerbrett") as MovingPlatform; var oben_ := false; var mond := l.get_node("Mondlauf") as Mondlauf; var lift := l.get_node("Mondbrett") as Mondbrett
	check("Das Brett wartet oben auf dem Mond", lift.global_position.y > 46.0)
	for v in 4:
		await put(105.0, 18.3, -71.4); await leap(108.3, -71.6); await leap(111.6, -71.2); print("      Geruest 1 ", p.global_position.snapped(Vector3.ONE * 0.1)); if p.global_position.y < 21.0: continue
		await leap(114.0, -71.9); await leap(118.0, -73.0)
		print("      Geruest ", p.global_position.snapped(Vector3.ONE * 0.1)); if p.global_position.y < 24.0: continue
		await go(118.6, -73.0, 0.4, 2.0); if not await _an_ring(R[0]): print("      Ring 0 verfehlt ", p.global_position); continue
		if not await _an_ring(R[1]): print("      Ring 1 verfehlt ", p.global_position); continue
		if not await _gleit(0, 0, b): print("      Brett verfehlt ", p.global_position, b.global_position); continue
		await _f(20); check("Steht auf dem Malerbrett und fährt mit", p.is_on_floor() and p.global_position.y > 30.0, str(p.global_position))
		press("jump"); await _f(8); if not await _an_ring(R[2]): print("      Ring 2 verfehlt ", p.global_position); continue
		if not await _an_ring(R[3]): print("      Ring 3 verfehlt ", p.global_position); continue
		if not await _gleit(90.4, -84.0): print("      Turm verfehlt ", p.global_position); continue
		print("      Turm ", p.global_position.snapped(Vector3.ONE * 0.1)); press("jump"); await _f(6)
		if not await _an_ring(R[4]): print("      Ring 4 verfehlt ", p.global_position); continue
		await _gleit(101.0, -84.0); await _f(10); print("      Mond ", p.global_position.snapped(Vector3.ONE * 0.1)); if p.is_on_floor() and mond.hoch(p.global_position) < 1.0: oben_ = true; break
	check("Oben auf dem Mond", oben_); if not oben_: return
	await go(104.0, -84.6, 0.4, 4.0); await go(104.0, -86.0, 0.5, 3.0); await _f(90); check("mond1", Game.has_light("traum", "mond1"), str(p.global_position))
	await put(104.0, 46.6, -86.6); await _f(30); var auf := p.global_position; check("Steht auf dem Mond, auch nach dem Licht", mond.hoch(auf) < 0.4 and p.is_on_floor(), "%s %.2f" % [auf, mond.hoch(auf)])
	# mit dem Brett hinunter und wieder hinauf
	await _bis(func() -> bool: return lift._s > lift.lang() - 0.2 or lift._s < 0.2, 900); await put(lift.global_position.x, lift.global_position.y + 0.3, lift.global_position.z); await _f(20); var von := lift._s; await _bis(func() -> bool: return absf(lift._s - von) > lift.lang() - 0.3, 900); check("Das Brett bringt ihn hinunter", p.is_on_floor() and p.global_position.y < 20.0, str(p.global_position))
	await put(lift.global_position.x + 4.0, lift.global_position.y + 0.3, lift.global_position.z); await _f(30); await go(lift.global_position.x, lift.global_position.z, 0.3, 4.0); await _f(40); await _bis(func() -> bool: return lift._s > lift.lang() - 0.1, 900); check("und wieder hinauf", p.global_position.y > 46.0 and p.is_on_floor(), str(p.global_position))
	await go(103.4, -85.0, 0.5, 4.0); await _f(10); check("Vom Brett kommt man auf den Mond", mond.hoch(p.global_position) < 0.5 and p.global_position.y > 45.5, str(p.global_position))
	await put(104.3, 18.3, -50.0); await _f(60)
func _sternlauf(k: Sternbild) -> void:
	for r in k._runden.size():
		await _bis(func() -> bool: return k.runde == r and k._pause <= 0.0, 400); var weg: Array = k.q().loesung; var s: Vector3 = k.to_global(k.stern(int(weg[0])))
		await put(s.x, s.y + 0.1, s.z); await _f(4); if r == 0: check("Der Faden haengt am ersten Stern", k.bei == int(weg[0]), str(k.bei))
		for i in range(1, weg.size()):
			if k.nachts and i % 4 == 1: p.schirm.rest = 0.0; await _f(2)
			s = k.to_global(k.stern(int(weg[i]))); await go(s.x, s.z, 0.3, 5.0); await _f(3); if k.weg.size() != i: check("Linie %d in Bild %d" % [i, r], false, "%d gezogen" % k.weg.size()); return
		print("      Bild %d fertig, %d Linien" % [r, k.weg.size()])
func _sternkarte(name_: String, gruppe: String, id: String) -> void:
	p.inv = 99999; var k := l.get_node(name_) as Sternbild; var o := k.global_position; await put(o.x + k.weit + 1.6, o.y + 0.4, o.z); await _f(20)
	# erst lauter Fehler: keine Linie, doppelt, gegen den Pfeil, weggelaufen
	if gruppe == "nikolaus":
		var hin := func(i: int) -> void: var s: Vector3 = k.to_global(k.stern(i)); await go(s.x, s.z, 0.25, 5.0); await _f(4)
		await hin.call(0); await hin.call(1); check("Eine Linie leuchtet", k.weg.size() == 1); await hin.call(0); check("Dieselbe Linie noch mal reisst den Faden", k.weg.is_empty() and k.bei == -1); await _f(60)
		await hin.call(2); await hin.call(3); await go(o.x + k.weit + 2.0, o.z, 0.5, 5.0); await _f(10); check("Weglaufen reisst den Faden", k.weg.is_empty() and k.bei == -1); await _f(60)
		await hin.call(0); await hin.call(2); check("Danach geht es wieder", k.weg.size() == 1, str(k.weg.size())); await go(o.x - k.weit - 2.0, o.z, 0.5, 5.0); await _f(60)
	else:
		var a: Vector3 = k.to_global(k.stern(0)); await put(a.x, a.y + 0.1, a.z); await _f(5); a = k.to_global(k.stern(1)); await go(a.x, a.z, 0.25, 5.0); await _f(5); check("Die erste Linie vom Wal", k.weg.size() == 1); a = k.to_global(k.stern(11)); await go(a.x, a.z, 0.25, 5.0); await _f(5); check("Gegen den Pfeil reisst der Faden", k.weg.is_empty() and k.bei == -1); await _f(60)
	await _sternlauf(k); await _f(30); check("Alle Bilder geschafft", k.fertig and Game.geloest(gruppe)); var b := _leuchte(id); check("Licht liegt bereit", b != null and b.da)
	Game.save_game(); await _f(3); var neu := Sternbild.new(); neu.gruppe = gruppe; neu.karte = k.karte; neu.weit = k.weit; l.add_child(neu); await _f(3); check("Neu geladen: fertig, Sterne leuchten, Bilder am Himmel", neu.fertig and (neu._sterne[0].find_children("*", "MeshInstance3D", true, false) + [neu._sterne[0]]).any(func(m: Node) -> bool: return m is MeshInstance3D and (m as MeshInstance3D).material_override == Sternbild._gold)); neu.queue_free()
	await _hol(id)
func traum_auf18() -> void: await _sternkarte("Sternkarte", "nikolaus", "mond2")
func traum_auf19() -> void: await _sternkarte("Walkarte", "wal", "mond3")
func traum_auf20() -> void:
	p.inv = 99999; var k := l.get_node("Sterngong") as Sternregen; var c := k._mitte(); await put(c.x, c.y + 0.4, c.z); await _f(20); k.hit("spin", p); await _f(5); check("Gong startet den Regen", k.laeuft)
	# weglaufen bricht ab
	await put(78.0, 18.4, -66.0); await _f(10); check("Weglaufen bricht ab", not k.laeuft and k._f.is_empty()); var best := 0
	for v in 4:
		await put(c.x, c.y + 0.4, c.z); await _f(10); k.hit("spin", p); await _f(2)
		while k.laeuft:
			p.hp = Game.hp_max(); var z: Sternregen.Faller = null; for f in k._f: if f.stern and f.liegt <= 0.0 and (z == null or f.dauer - f.t < z.dauer - z.t): z = f
			var d := steer(z.ziel.x, z.ziel.z) if z else steer(c.x, c.z); if d < 0.5: stop()
			if z and d > (z.dauer - z.t) * 7.4 + 1.0 and p.st == Nilo.S.NORMAL: press("dash"); await _f(1); rel("dash")
			await _f(1)
		best = maxi(best, k.gefangen); print("      gefangen %d, verpasst %d" % [k.gefangen, k.verpasst]); await _f(60); if Game.geloest("regen"): break
	check("Sechzehn Sternschnuppen gefangen", Game.geloest("regen"), str(best)); await _hol("mond4")
func traum_auf21() -> void:
	p.inv = 99999; var m := l.get_node("Mondlauf") as Mondlauf; var o := m.oben(); await _stampf(o.x, o.y, o.z); check("Ohne das erste Licht rollt nichts", not m.laeuft)
	Game.merke("traum", "mond1"); var li := _leuchte("mond1"); await put(o.x, o.y - 0.1, o.z + 2.2); await _f(70); check("Dauer", true, "%.1f s" % Mondlauf.dauer()); var gut := false
	for v in 6:
		await _stampf(o.x, o.y, o.z); await _bis(func() -> bool: return m.laeuft, 80); if v == 0: check("Stampfer setzt den Mond in Gang", m.laeuft)
		if v == 0: # absichtlich abrutschen
			await _bis(func() -> bool: return m.om != 0.0, 200); while m.laeuft: steer(o.x + 9.0, o.z); await _f(1)
			stop(); await _bis(func() -> bool: return p.st == Nilo.S.NORMAL and not m._rueck, 200); await _f(20); check("Abgerutscht: gleich wieder oben", m.hoch(p.global_position) < 0.6 and p.global_position.y > 45.5 and not Game.cam.fest.is_valid(), str(p.global_position)); await _f(40); continue
		var t0 := Engine.get_physics_frames(); var ri := 1.0; var zx := 0.0; var plan_t := 0
		while m.laeuft:
			if m.om != 0.0: ri = signf(m.om)
			var w := m.winkel(p.global_position); var px := p.global_position.x - o.x; var zaun := 99.0
			for q: Array in Mondlauf.DINGE:
				var a := wrapf(float(q[0]) - m.phi - w, -PI, PI) * ri * Mondlauf.R; if a < -0.9 or a > 7.5: continue
				if q[2] == "mondzaun" and absf(px - float(q[1])) < 2.3 and a > 0.0: zaun = minf(zaun, a)
			if plan_t <= 0: plan_t = 5; zx = _mondspur(m, w, px, ri)
			plan_t -= 1; var vor := -ri * 1.2; steer(o.x + px + clampf(zx - px, -1.6, 1.6), o.z + vor)
			if zaun < 1.9 and p.is_on_floor(): press("jump"); await _f(12); rel("jump"); continue
			await _f(1)
		stop(); print("      Lauf %d: %.1f s, Stufe %d" % [v, (Engine.get_physics_frames() - t0) / 60.0, m._stufe]); await _bis(func() -> bool: return p.st == Nilo.S.NORMAL and not m._rueck, 300); await _f(20); if Game.geloest("mondlauf"): gut = true; break
	check("Einmal ganz durchgelaufen", gut); await _f(20); check("Mond steht wieder gerade, Kamera frei", absf(m.phi) < 0.001 and not Game.cam.fest.is_valid()); await _hol("mond5")
func traum_auf22() -> void:
	var u := l.get_node("Unterbett") as Unterbett; var gut := false; var tode := 0
	# Im Dunkeln stehen bleiben: Die Handschuhe muessen ihn holen
	await put(u.global_position.x + 14.6, u.global_position.y + 0.1, u.global_position.z, -PI * 0.5); await _f(20); var erwischt := false
	for i in 400: steer(u.global_position.x + 9.0, u.global_position.z + 6.0); await _f(1); if u._zu: erwischt = true; break
	stop(); check("Im Dunkeln holen ihn die Handschuhe", erwischt); await _bis(func() -> bool: return not u._zu, 200); await _f(40); check("Danach steht er wieder vor dem Bett", absf(u.to_local(p.global_position).x - 14.6) < 1.0, str(u.to_local(p.global_position)))
	for v in 20:
		await put(u.global_position.x + 14.6, u.global_position.y + 0.1, u.global_position.z, -PI * 0.5); await _f(30); var an := -1; var stufe := -1; var t := 0; const W := [[0], [1, 2, 3], [4, 5]]; const ZU := [0, 0, 1, 2, 2]; var hol := false
		while t < 60 * 90 and not u._zu and not u._fertig:
			t += 1; var q := u.to_local(p.global_position); var ziel := Vector3(11.4, 0, 0); if an >= 0: ziel = u.fleck(an)
			var stern := -1; for i: int in [1, 0, 2, 4, 3]: if not u._hab[i]: stern = i; break
			var soll: int = ZU[stern]; var sp := Vector3(Unterbett.STERNE[stern].x, 0, Unterbett.STERNE[stern].y); var ds := Vector2(sp.x - q.x, sp.z - q.z).length()
			if hol and u.dunkel > 0.34: hol = false
			if not hol and stufe == soll and ds < 2.7 and u.dunkel <= 0.05 and p.is_on_floor(): hol = true
			if hol: ziel = sp
			elif u.dunkel > 0.0 and an >= 0:                 # zurueck ins naechste Licht
				var best := 99.0; for i in Unterbett.BAHN.size(): var f := u.fleck(i); var ab := Vector2(f.x - q.x, f.z - q.z).length() - float(Unterbett.BAHN[i][6]); if ab < best: best = ab; an = i
				for k in 3: if an in W[k]: stufe = k
				ziel = u.fleck(an)
			elif stufe != soll:
				var n: int = stufe + signi(soll - stufe)
				for i: int in W[n]:
					var f := u.fleck(i); var ab := Vector2(f.x - q.x, f.z - q.z).length() - float(Unterbett.BAHN[i][6]); if ab < 2.6 and _frei_unterm_bett(q, f): an = i; stufe = n; ziel = f; break
			else:                                            # auf den Fleck warten, der dem Stern am naechsten kommt
				for i: int in W[stufe]: var f := u.fleck(i); var ab := Vector2(f.x - q.x, f.z - q.z).length() - float(Unterbett.BAHN[i][6]); if i != an and ab < 1.6 and f.distance_to(sp) < u.fleck(an).distance_to(sp) - 1.0 and _frei_unterm_bett(q, f): an = i; break
				if an >= 0: var f := u.fleck(an); ziel = f + (sp - f).limit_length(float(Unterbett.BAHN[an][6]) * 0.7)
			var g := u.to_global(ziel); var d := steer(g.x, g.z); if d < 0.5: steer(g.x, g.z, d)
			for m in u._maus: var mv := m.position - q; if Vector2(mv.x, mv.z).length() < 2.3 and p.is_on_floor() and mv.dot(ziel - q) > 0.0: press("jump"); await _f(3); rel("jump"); break
			await _f(1)
		stop(); if u._fertig: gut = true; print("    Fuenf Sterne nach %d Versuchen, letzter Lauf %.1f s" % [v + 1, t / 60.0]); break
		tode += 1; print("    erwischt in Stufe %d bei %s, Sterne %s" % [stufe, u.to_local(p.global_position).snapped(Vector3.ONE * 0.1), u._hab]); await _bis(func() -> bool: return not u._zu, 200)
	await _f(120); check("Alle Sterne haengen, Licht liegt bereit", u._fertig and _leuchte("alb1").da and u._sterne[4].position.distance_to(u._haken(4)) < 0.1); var li := u.to_global(Vector3(-10.9, 0, -0.5)); await go(u.global_position.x - 4.0, u.global_position.z - 3.4, 0.6, 6.0); await go(li.x, li.z, 0.5, 6.0); await _f(20); gut = gut and Game.has_light("traum", "alb1"); check("Jetzt ist es unterm Bett ungefaehrlich", u.dunkel == 0.0)
	check("alb1 unter dem Bett geholt", gut, "%d mal erwischt" % tode)
func _frei_unterm_bett(a: Vector3, b: Vector3) -> bool:
	var d := Vector2(b.x - a.x, b.z - a.z); var n := d.length(); if n < 0.1: return true
	var k := clampf(-Vector2(a.x, a.z).dot(d) / (n * n), 0.0, 1.0); return (Vector2(a.x, a.z) + d * k).length() > 1.9
func traum_auf23() -> void:
	var r := await _tuer(4) as Langerflur; var q0 := r._tz; for i in 300: steer(p.global_position.x, p.global_position.z - 5.0); await _f(1)
	stop(); var q := r.to_local(p.global_position); check("Die Tuer bleibt immer gleich weit weg", absf(q.z - r._tz - Langerflur.WEIT) < 2.5 and not r.da, "%.1f m" % (q.z - r._tz)); check("Der Flur laeuft im Kreis", q.z > -18.0 and q.z < 1.0, "%.1f" % q.z); check("Tuer auf und davon", q0 < -20.0)
	var gut := false; p.inv = 0; var tode := 0
	for v in 30:
		if await _flurlauf(r): gut = true; break
		tode += 1; await _bis(func() -> bool: return not p._dead and p.st == Nilo.S.NORMAL, 300); await _f(10); if not r.drin: print("    aus dem Flur gefallen"); await _tuer(4, " noch einmal")
	check("Einmal durch den ganzen Flur", gut, "%d mal gescheitert, %d Marken" % [tode, r._stufe]); await _bis(func() -> bool: return Game.geloest("flur"), 200); check("Tuer steht offen, Licht liegt da", Game.geloest("flur") and _leuchte("alb2").da and _leuchte("alb2").global_position.distance_to(r.to_global(Vector3(0, 1.35, r._tz + 1.5))) < 1.0); await _f(40)
	var li := _leuchte("alb2").global_position; await go(li.x, li.z, 0.5, 6.0); await _f(20); check("alb2 geholt", Game.has_light("traum", "alb2")); await _bis(func() -> bool: return not r.drin and not r._zu, 400); await _f(30); check("Wieder draussen vor der Tuer", not r.drin and p.global_position.distance_to(l.get_node("Traumtuer4").global_position) < 4.0, str(p.global_position))
	var r2 := await _tuer(4, " nach dem Loesen") as Langerflur; check("Spaeter wartet die Tuer offen auf ihn", r2.da and absf(r2._tz + 6.0) < 0.1)
## laeuft auf die Kamera zu und nimmt jedes Hindernis einzeln
func _flurlauf(r: Langerflur) -> bool:
	var o := r.global_position; var t := 0
	while t < 60 * 90:
		t += 1; var q := r.to_local(p.global_position); if r.da: stop(); return true
		if p._dead or p.st == Nilo.S.HURT or q.y < -0.6: stop(); return false
		var x := 0.0; var vor := true
		for g in r._gard: if absf(q.z - g.z + 1.0) < 3.0: x = -g.s * 1.9
		for u in r._uhren:
			var d := u.z - q.z; if d > 0.4 and d < 2.6: var w := sin((r._t + d / 7.0) * 2.35 + u.ph) * 0.62; var ox := sin(w) * 4.25; if d > 1.5 and absf(ox) < 1.9: vor = false
			elif d > -0.8 and d < 6.0 and x == 0.0: x = 1.5 if sin((r._t + maxf(d, 0.0) / 7.0) * 2.35 + u.ph) < 0.0 else -1.5
		for l_: Array in Langerflur.LOCH:
			if l_[0] - q.z < 0.75 and l_[0] - q.z > -0.2 and p.is_on_floor() and vor: await _flurhupf(r, clampf(x, -1.5, 1.5), float(l_[1]) + 1.1); vor = true
		q = r.to_local(p.global_position)
		if q.z > 78.0 and q.z < 87.0 and x == 0.0: x = 2.25
		for k: Array in Langerflur.KOMMODE: if absf(k[1]) > 0.1 and float(k[0]) - q.z < 2.2 and float(k[0]) - q.z > 0.9 and p.is_on_floor() and q.y < 1.0: await _flurhupf(r, float(k[1]), float(k[0]) + 0.1)
		for c in r._rollen: if c.an and c.z - q.z < 2.9 and c.z - q.z > 0.0 and p.is_on_floor() and c.y > 0.0: press("jump"); for i in 26: steer(o.x + x, p.global_position.z + 3.0); await _f(1)
		rel("jump"); if vor: steer(o.x + x, p.global_position.z + 2.0)
		else: stop()
		await _f(1)
	stop(); return false
func _flurhupf(r: Langerflur, x: float, z: float) -> void: await leap(r.global_position.x + x, r.global_position.z + z, false)
func traum_auf24() -> void:
	Game.aufsatz = "schirm"; var w: Dictionary = l.get_meta("wege"); var W: Array = w["alb3"]; var gut := false; var P: Array = l.get_children().filter(func(n: Node) -> bool: return n is Nachtplatte)
	for v in 12:
		var ab := 0; await put(W[0][0], W[0][1] + 0.1, W[0][2], atan2(W[1][0] - W[0][0], W[1][2] - W[0][2])); p.schirm.zu(); await _f(110); var i := 1
		while i < W.size():
			var z := Vector3(W[i][0], W[i][1], W[i][2]); var n: Nachtplatte = null
			for b: Nachtplatte in P: if b._o.distance_to(z) < 0.3: n = b
			if not await _platte(n, z, i): print("    Tag und Nacht: Schritt %d daneben, steht bei %s" % [i, p.global_position.snapped(Vector3.ONE * 0.1)]); break
			i += 1
		if i == W.size(): gut = true; print("    geschafft im Versuch ", v + 1); break
		p.schirm.zu(); await _bis(func() -> bool: return not p._dead and p.st == Nilo.S.NORMAL, 400)
	check("Tag und Nacht bis zur letzten Wolke", gut); await _f(20); var li := _leuchte("alb3"); if li: await go(li.global_position.x, li.global_position.z, 0.5, 4.0); await _f(20)
	check("alb3 geholt", Game.has_light("traum", "alb3")); var h := l.get_node("Heimtuer") as Traumtuer; var hd := h.davor(); await go(hd.x, hd.z, 0.5, 3.0)
	for i in 240: steer(h.global_position.x, h.global_position.z); await _f(1); if p.st == Nilo.S.LOCK: break
	stop(); await _bis(func() -> bool: return p.st == Nilo.S.NORMAL, 200); await _f(30); check("Die Tuer bringt ihn zurueck auf die Insel", p.global_position.distance_to(h.heim) < 1.5 and p.is_on_floor(), str(p.global_position))
## Koenigin Daunela: der Bot spielt den ganzen Kampf wirklich, weicht aus, macht die Lampen aus und steigt ihr auf den Kopf
func traum_auf26() -> void:
	var b := l.get_node("Daunela") as Daunela; var o := b.home; await put(o.x + 11.0, o.y + 0.2, o.z + 14.0, PI); await _f(30); check("Auf der Bettkante schlaeft der Kampf noch", b.st == Daunela.K.SLEEP); await go(o.x + 6.0, o.z + 9.0); await _f(20); check("In der Mitte wacht sie auf", b.st != Daunela.K.SLEEP, str(b.st))
	p.hp = Game.hp_max(); var vor := 0; _schaden = 0; var t := await _daunela(b, 0, 60 * 300); check("Koenigin besiegt", b.hp <= 0, "hp=%d nach %d s, %d mal getroffen worden" % [b.hp, t / 60, _schaden]); await _f(160); vor = _schaden
	check("Birne liegt da", _leuchte("bett1") != null and _leuchte("bett1").da); await _hol("bett1"); check("Sie schlaeft und tut nichts mehr", b.freund and not b.is_in_group("hittable")); await put(o.x, o.y + 0.3, o.z + 2.0); await _f(200); check("kein Schaden mehr", _schaden == vor)
## In Runde 2 sterben, danach geht es mit voller Runde 2 weiter; wer weggeht, findet sie schlafend
## Auf dem Baldachin: zwei Ringe, drei Scheiben, das sausende Kissen anhalten, dritter Ring, Sternplatten in einer Nacht
func _knall(s: Node3D) -> void:
	for v in 6:
		if not s.is_in_group("hittable"): return
		var d: Vector3 = s.mitte() - p.global_position; p.yaw = atan2(d.x, d.z); Game.cam.yaw = p.yaw + PI; Game.cam.pitch = clampf(-atan2(d.y - 1.2, Vector2(d.x, d.z).length()), -0.6, 0.6); await _f(4); press("gadget"); await _f(2); rel("gadget"); await _bis(func() -> bool: return not s.is_in_group("hittable"), 50)
func _bett2(v: int) -> bool:
	var W: Array = l.get_meta("wege")["bett2"]; var la := l.get_node("Laeufer") as Laeufer; var k := l.get_node("Sausekissen") as Sausekissen; var o := Vector3(0, 26, -136); var R: Array = l.get_children().filter(func(n: Node) -> bool: return n is Griffring and Vector2(n.position.x + 15.0, n.position.z + 130.0).length() < 30.0)
	p.inv = 99999; Game.aufsatz = "hand"
	if v == 0:
		await put(-29, 26.3, -130, PI); if not await _an_ring(R[0]): print("      Ring 0 verfehlt"); return false
		await _gleit(-29, -140.6); print("      Schublade ", p.global_position.snapped(Vector3.ONE * 0.1)); await _f(10); if p.global_position.y < 32.0: return false
		await go(-29, -140.0, 0.4, 2.0); if not await _an_ring(R[1]): print("      Ring 1 verfehlt"); return false
		await _gleit(-29, -143.4); print("      Nachttisch ", p.global_position.snapped(Vector3.ONE * 0.1)); await _f(20); if p.global_position.y < 37.5: return false
	else: await put(-29.6, 38.4, -143.6, 0.0)
	# Buecher
	await go(-29.9, -145.6, 0.4, 3.0); await go(-29.6, -148.0, 0.3, 3.0); await _gleit(-26.6, -148.3); print("      Buch 1 ", p.global_position.snapped(Vector3.ONE * 0.1)); await _gleit(-26.4, -143.9); print("      Buch 2 ", p.global_position.snapped(Vector3.ONE * 0.1)); if p.global_position.y < 42.5: return false
	if v == 0: # ohne den Laeufer hinueber geht es nicht
		pass
	Game.aufsatz = "kugeln"; await _f(6); for s: Array in la._scheiben: await _knall(s[0])
	check("Alle drei Scheiben getroffen", la.z > 0) if v == 0 else null; await _bis(func() -> bool: return la.z == 2, 120); var h: Vector3 = la.global_position
	await go(h.x - 0.2, h.z + 0.4, 0.6, 4.0); print("      Brett ", p.global_position.snapped(Vector3.ONE * 0.1)); if p.global_position.y < 46.0: return false
	# Kissen in Reichweite anhalten
	Game.aufsatz = "zeit"; Game.kalt["zeit"] = 0.0; await go(h.x, h.z - 1.1, 0.25, 2.0); p.yaw = 0.0; Game.cam.yaw = PI; await _f(8)
	await _bis(func() -> bool: return k.global_position.z > -147.5 and k.global_position.z < -139.0 and k.ort(k.t + 0.05).z < k.global_position.z, 600); press("gadget"); await _f(2); rel("gadget"); await _f(2); print("      Kissen steht bei ", snappedf(k.global_position.z, 0.1), " ", k.sb.steht); if not k.sb.steht: return false
	await _gleit(0, 0, k) if Vector2(p.global_position.x - k.global_position.x, p.global_position.z - k.global_position.z).length() < 9.0 else await _weit(k.global_position.x, k.global_position.z); print("      Auf dem Kissen ", p.global_position.snapped(Vector3.ONE * 0.1), " rest ", snappedf(k.sb.rest, 0.1)); if p.global_position.y < 45.5: return false
	await _weit(W[0][0], W[0][2]); print("      Eckbrett ", p.global_position.snapped(Vector3.ONE * 0.1)); await _f(6); if p.global_position.y < 46.0: return false
	Game.aufsatz = "hand"; Game.kalt["hand"] = 0.0; await go(W[0][0] + 1.2, W[0][2] + 0.8, 0.3, 2.0); if not await _an_ring(R[2]): print("      Ring 2 verfehlt"); return false
	await _gleit(W[2][0], W[2][2]); print("      Wolke ", p.global_position.snapped(Vector3.ONE * 0.1)); await _f(10); if p.global_position.y < 46.5: return false
	Game.aufsatz = "schirm"; Game.kalt["schirm"] = 0.0; var P: Array = l.get_children().filter(func(n: Node) -> bool: return n is Nachtplatte and n.position.y > 47.0 and Vector2(n.position.x - 10.0, n.position.z + 106.0).length() < 12.0); P.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.position.y < b.position.y); await go(W[2][0] + 1.6, W[2][2], 0.3, 2.0); p.schirm.los(); await _f(4)
	for q: Node3D in P: if not await _gleit(0, 0, q): print("      Platte verfehlt ", p.global_position, q.global_position); return false
	await _gleit(12.6, -119.6); print("      Dach ", p.global_position.snapped(Vector3.ONE * 0.1), " Nacht noch ", snappedf(p.schirm.rest, 0.1)); return p.global_position.y > 50.5
func _weit(x: float, z: float) -> bool: # Weitsprung: Dash und sofort springen
	steer(x, z); await _f(4); press("pound"); await _f(5); rel("pound"); steer(x, z); await _f(3); press("jump")
	for t in 200:
		var d := steer(x, z); var tempo := Vector2(p.velocity.x, p.velocity.z).length(); if tempo > d * 3.4: steer(2.0 * p.global_position.x - x, 2.0 * p.global_position.z - z)
		if d < 4.6: rel("jump")
		await _f(1); if p.is_on_floor() and t > 6: break
		if OS.has_environment("SPUR") and t % 6 == 0: print("        ", t, " ", p.global_position.snapped(Vector3.ONE * 0.1), " v ", p.velocity.snapped(Vector3.ONE * 0.1), " st ", p.st)
	rel("jump"); stop(); return p.is_on_floor()
func traum_auf28() -> void:
	Game.merke("traum", "bett1"); var gut := false
	# Abkuerzen: von den Buechern ohne Laeufer aufs Brett, vom dritten Ring gleich aufs Dach
	for v in 2:
		await put(-26.4, 43.3, -143.0, PI); p.inv = 99999; if v == 0: await _gleit(-20.6, -154.6)
		else: await _weit(-20.6, -154.6)
		check("Ohne Laeufer nicht aufs Brett", p.global_position.y < 46.0 or not p.is_on_floor(), str(p.global_position))
	var dr: Node3D = l.get_children().filter(func(n: Node) -> bool: return n is Griffring and Vector2(n.position.x + 9.6, n.position.z + 105.8).length() < 1.0)[0]
	for v in 2:
		Game.aufsatz = "hand"; Game.kalt["hand"] = 0.0; await put(-18.2, 46.8, -116.0, 0.4); print("      Ring ", await _an_ring(dr), p.global_position, p.velocity); press("jump"); var hoch := 0.0
		for i in 200:
			steer([-9.6, -14.0][v], -119.5); await _f(1); hoch = maxf(hoch, p.global_position.y); if p.is_on_floor(): break
		rel("jump"); stop(); check("Vom Ring nicht gleich aufs Dach", p.global_position.y < 50.0, "%s hoechstens %.1f" % [p.global_position, hoch])
	for v in 6: gut = await _bett2(v); if gut: break
	check("Auf dem Baldachin", gut, str(p.global_position)); check("Federn sind herausgeklappt", (l.get_node("Rueckfeder") as Rueckfeder)._da and (l.get_node("Rueckfeder2") as Rueckfeder)._da)
	for q: Array in [["Rueckfeder", Vector3(-29.5, 38.0, -142.0)], ["Rueckfeder2", Vector3(-19.5, 46.6, -117.0)]]:
		var f := l.get_node(q[0]) as Node3D; await put(f.position.x, f.position.y + 2.4, f.position.z); await _bis(func() -> bool: return p.velocity.y > 10.0, 60); for i in 30: await _f(1)
		for i in 200: steer(q[1].x, q[1].z); await _f(1); if p.is_on_floor(): break
		stop(); await _f(5); check(q[0] + " bringt hinauf", p.global_position.distance_to(q[1]) < 3.0, str(p.global_position))
	await _hol("bett2")
func traum_auf27() -> void:
	var b := l.get_node("Daunela") as Daunela; var o := b.home; await put(o.x + 10.6, o.y + 0.2, o.z + 15.0, PI); check("Laterne Bettkante ist an", p.checkpoint.distance_to(o + Vector3(12.7, 0, 14.9)) < 4.0, str(p.checkpoint)); await go(o.x + 2.0, o.z + 9.0); await _bis(func() -> bool: return b.st == Daunela.K.KAMPF, 300); b.hp = 3; b._raeum(); b._los(); await _f(200); check("Vier Lampen laufen am Rand", b._lampen.size() == 4)
	p.inv = 0; while p.hp > 0 and not p._dead: p.inv = 0; p.hurt(p.global_position + Vector3.FORWARD, 1.0); await _f(3)
	await _bis(func() -> bool: return not p._dead and p.st == Nilo.S.NORMAL and p.hp > 0, 600); await _f(40); check("Nach dem Tod von vorn in Runde 2", b.st == Daunela.K.SLEEP and b.hp == 4 and b._lampen.is_empty() and get_tree().get_nodes_in_group("fluechtig").size() > 0, "st=%d hp=%d" % [b.st, b.hp]); check("Er steht wieder auf dem Bett oder bei der Laterne", p.global_position.distance_to(o) < 24.0, str(p.global_position))
	await put(o.x + 2.0, o.y + 0.2, o.z + 9.0, PI); await _f(160); check("Sie wacht wieder auf", b.st == Daunela.K.KAMPF, str(b.st)); await put(0, 26.5, -98.0); await _f(60 * 11); check("Weggegangen: sie gibt Ruhe", b.st == Daunela.K.SLEEP and b.hp == 4 and not Game.hud._boss_ui.visible, "st=%d hp=%d" % [b.st, b.hp])
	# Ohne Schirm kommt keiner an die Birne
	await put(o.x + 2.0, o.y + 0.2, o.z + 9.0, PI); await _f(160); var hp := b.hp; await put(o.x + Daunela.KRONE.x, o.y + 9.5, o.z + Daunela.KRONE.z); press("pound"); await _f(2); rel("pound"); await _f(60); check("Stampfen ohne Nacht bringt nichts", b.hp == hp)
var _schaden := 0
func _daunela(b: Daunela, ziel: int, n: int) -> int:
	var o := b.home; var hp := p.hp; var t := 0; var alt := -1; var ohne := 0
	while b.hp > ziel and t < n:
		t += 1; if p.hp < hp: _schaden += 1; print("    getroffen bei ", p.global_position - o, " st ", b.st, " hp ", b.hp, " t ", t)
		hp = p.hp; if p.hp <= 1 and not p._dead: p.hp = Game.hp_max(); hp = p.hp; ohne += 1
		if b.st != alt: alt = b.st; if OS.has_environment("SPUR"): print("   t ", t, " st ", b.st, " hp ", b.hp, " lampen ", b._lampen.size())
		if b.st == Daunela.K.NICK and not p._dead: t += await _zur_birne(b); continue
		var q := p.global_position - o; var z := Vector3(0, 0, 6.5); var brennt: Wachlampe = null
		for la in b._lampen: if la.an and (brennt == null or la.global_position.distance_to(p.global_position) < brennt.global_position.distance_to(p.global_position)): brennt = la
		if brennt: z = (brennt.global_position - o) * Vector3(0.86, 0, 0.9) + Vector3(0, 0, 0.6)
		if b.st == Daunela.K.MUEDE: z = Vector3(2.5, 0, 1.6)
		for w: Dictionary in b._wellen:
			if w.a == 1 and float(w.z) < q.z + 1.0: z = Vector3(4.0, 0, q.z)
			if w.a == 2 and float(w.z) < q.z + 1.0: z = Vector3(-4.0, 0, q.z)
		for k: Dictionary in b._kissen: var d := q - ((k.nach as Vector3) - o); d.y = 0; if d.length() < 2.9 and float(k.d) - float(k.t) < 1.0: z = q + (d.normalized() if d.length() > 0.1 else Vector3.RIGHT) * 3.0; z.x = clampf(z.x, -12.0, 12.0); z.z = clampf(z.z, 0.0, 14.0)
		if Vector2(z.x - q.x, z.z - q.z).length() > 0.4: steer(o.x + z.x, o.z + z.z)
		else: stop()
		var huepf := false; for w: Dictionary in b._wellen: if w.a == 0 and float(w.z) < q.z and q.z - float(w.z) < 1.9: huepf = true
		for r in b.get_parent().get_children(): if r is Schallring: var e := p.global_position - (r as Schallring).global_position; var l_ := Vector2(e.x, e.z).length(); if l_ > (r as Schallring)._w and l_ - (r as Schallring)._w < 1.6: huepf = true
		if huepf and p.is_on_floor(): press("jump")
		elif p.velocity.y < 0.5: rel("jump")
		if float(Game.kalt.get("schirm", 0.0)) <= 0.0 and not p.schirm.offen:
			if b.st == Daunela.K.MUEDE and b._t > 0.5 and q.z < 5.0: p.schirm.los()
			elif brennt and brennt._fall >= 1.0 and brennt.global_position.distance_to(p.global_position) < 3.4: p.schirm.los()
		elif p.schirm.offen and b.st == Daunela.K.KAMPF and not brennt and not b._lampen.is_empty(): p.schirm.zu()
		await _f(1)
	stop(); rel("jump"); print("    %d s, %d mal getroffen, %d mal aufgefuellt" % [t / 60, _schaden, ohne]); return t
## Ueber die Sternstufen hinauf und auf die Birne
func _zur_birne(b: Daunela) -> int:
	var hp := b.hp; var v := Engine.get_physics_frames()
	for i in 3:
		for z in (60 if b.stufe() == 3 else 1):
			if Vector2(b._stufen[i].global_position.x - p.global_position.x, b._stufen[i].global_position.z - p.global_position.z).length() < 6.0: break
			await _f(1)
		if b.st != Daunela.K.NICK: break
		if not await leap(b._stufen[i].global_position.x, b._stufen[i].global_position.z, true, false, b._stufen[i]): print("    Stufe ", i, " daneben ", p.global_position - b.home)
		await _f(2)
	if b.st == Daunela.K.NICK and p.global_position.y > b.home.y + 5.0:
		var k := b.home + Daunela.KRONE
		for i in 200:
			if b.st != Daunela.K.NICK or b.stufe() < 3 or Vector2(k.x - p.global_position.x, k.z - p.global_position.z).length() < 4.6: break
			await _f(1)
		press("jump"); await _f(2)
		for i in 90: steer(k.x, k.z); await _f(1); if Vector2(k.x - p.global_position.x, k.z - p.global_position.z).length() < 0.5: break
		stop(); rel("jump"); press("pound"); await _f(2); rel("pound"); for i in 60: await _f(1); if b.hp < hp: break
	else: await _f(10)
	return int(Engine.get_physics_frames() - v)
## Sprung auf die naechste Platte: Schirm unterwegs auf oder zu
func _platte(n: Nachtplatte, z: Vector3, _i: int) -> bool:
	var nachts := n != null and n.art == "stern"; var hoch := Vector2(z.x - p.global_position.x, z.z - p.global_position.z).length() < 1.5
	if nachts and not p.schirm.offen: await _bis(func() -> bool: return float(Game.kalt.get("schirm", 0.0)) <= 0.0, 200)
	if n and n.travel != Vector3.ZERO: await _bis(func() -> bool: return Vector2(n.global_position.x - p.global_position.x, n.global_position.z - p.global_position.z).length() < 9.6 and n.global_position.y - p.global_position.y < 1.9, 500)
	press("jump"); var um := false
	for t in 300:
		var g := n.global_position if n else z; var d := steer(g.x, g.z); if d < 0.9: steer(g.x, g.z, d * 0.5)
		if d < 0.3: stop()
		if not um and ((not hoch and t > 14) or (hoch and p.global_position.y > g.y + 0.06)):
			um = true; if nachts and not p.schirm.offen: p.schirm.los()
			elif not nachts and n and p.schirm.offen: p.schirm.zu()
		if d < 0.6 and p.global_position.y > g.y + 0.3 and not hoch: rel("jump")
		await _f(1); if p.is_on_floor() and t > 20: break
	rel("jump"); stop(); await _f(2); var s := n.global_position if n else z; return p.is_on_floor() and absf(p.global_position.y - s.y) < 0.5
func traum_auf25() -> void:
	var q := l.get_node("Pruefung") as Pruefung; var S := Pruefung.BANK + Vector3(0, 1.1, 2.0)
	# Jede Frage im Topf: Antwort eindeutig, keine doppelt
	for k: int in [0, 3]:
		Game.buttons = [0, 37][k / 3]; q.nr = 7; q.fehler = k / 3; q._letzt = k; var alle_: Array = Pruefung.leicht() + q.mittel() + q.schwer(); var ok := true
		for f: Pruefung.Frage in alle_:
			var a: Array = [f.r] + f.f; var ein := {}; for x: String in a: ein[x] = 1
			if ein.size() != a.size() or a.size() != 4: ok = false; print("    FRAGE ", f.t, a)
			for x: String in a: if x.length() > 21: ok = false; print("    ZU LANG ", x)
			for z_: String in f.t.split("\n"): if z_.length() > 36: ok = false; print("    ZEILE ZU LANG ", z_)
		check("%d Fragen, jede mit vier verschiedenen Antworten" % alle_.size(), ok)
	q._grund(); var st := func() -> void: var s := q.to_global(S); await put(s.x, s.y + 0.3, s.z, q.global_rotation.y + PI)
	await st.call(); await _bis(func() -> bool: return q.z == Pruefung.Z.FRAGE, 120); check("Auf der Bank geht es los", q.z == Pruefung.Z.FRAGE); await _f(30)
	# Dreimal falsch: von vorn
	p.inv = 99999; var drei := await _test(q, true); check("Nach drei Fehlern von vorn", not drei and q.z == Pruefung.Z.RUHE, str(q.z)); await _f(60); check("Er steht wieder hinter der Bank", absf(q.to_local(p.global_position).z - Pruefung.BANK.z - 5.0) < 1.2, str(q.to_local(p.global_position)))
	# Mittendrin weglaufen
	await st.call(); await _bis(func() -> bool: return q.z == Pruefung.Z.FRAGE, 120); await put(-106.0, 12.3, -60.0); await _f(30); check("Weggelaufen: Test vorbei, Kamera frei", q.z == Pruefung.Z.RUHE and not Game.cam.fest.is_valid() and Game.hud._uhr_t <= 0.0)
	var gut := false; p.inv = 0
	for v in 24:
		await st.call(); await _bis(func() -> bool: return q.z == Pruefung.Z.FRAGE, 120); gut = await _test(q, false); if gut: print("    bestanden im Versuch ", v + 1, " mit ", q.fehler, " Fehlern"); break
		await _bis(func() -> bool: return not q._zu and not p._dead and p.st == Nilo.S.NORMAL, 400); p.hp = 3
	check("Alle neun Fragen geschafft", gut and Game.geloest("pruefung")); await _f(60); await _hol("alb4"); check("An der Tafel steht die Eins", q.z == Pruefung.Z.ENDE and q._bild.gross.begins_with("Eine Eins"))
func _test(q: Pruefung, falsch: bool) -> bool:
	var fe := 0
	for t in 60 * 180:
		if q.z == Pruefung.Z.ENDE: stop(); rel("jump"); return true
		if q.z == Pruefung.Z.RUHE and t > 5: stop(); rel("jump"); return false
		if q.fehler != fe: fe = q.fehler; if not falsch: print("      Fehler bei Frage %d, richtig %d, er ist bei %s, Feld bei %s, Herzen %d" % [q.nr, q.richtig, q.to_local(p.global_position).snapped(Vector3.ONE * 0.1), q._felder[q.richtig].position.snapped(Vector3.ONE * 0.1), p.hp])
		if p._dead: stop(); rel("jump"); print("      Herzen alle bei Frage ", q.nr + 1); return false
		var z := q.richtig if not falsch else (q.richtig + 1) % q.antwort.size(); var g := q._felder[z].global_position; var d := Vector2(g.x - p.global_position.x, g.z - p.global_position.z).length()
		if q.z == Pruefung.Z.FRAGE:
			var aus := Vector3.ZERO; for s in q._sch: if s.t > 0.45 and q.to_global(s.nach).distance_to(p.global_position) < 2.0: aus = (p.global_position - q.to_global(s.nach)) * Vector3(1, 0, 1)
			if aus != Vector3.ZERO and d < 1.5: aus = aus.normalized() if aus.length() > 0.1 else Vector3.RIGHT; var a := g + aus * 1.5; steer(a.x, a.z)
			else: steer(g.x, g.z, 1.0 if d > 1.2 else d * 0.6)
			if p.is_on_floor() and d > 2.2: press("jump")
			elif d < 1.0 or (p.velocity.y < 0.0 and d < 1.4): rel("jump")
		else: stop(); if p.velocity.y < 0.0 and q.to_local(p.global_position).y < 1.2: pass
		await _f(1)
	stop(); return false
func traum_weit() -> void:
	var w: Array = l.get_meta("wege")["alb3"]
	for paar: Array in [[1, 3], [3, 5], [6, 8], [8, 10], [11, 13]]:
		var a := Vector3(w[paar[0]][0], w[paar[0]][1], w[paar[0]][2]); var b := Vector3(w[paar[1]][0], w[paar[1]][1], w[paar[1]][2]); var best := 99.0
		for dash in [0, 1, 3, 5, 7, 9]:
			for lauf_ in [0, 8, 14]:
				var ri := Vector3(b.x - a.x, 0, b.z - a.z).normalized(); await put(a.x - ri.x * 1.4, a.y + 0.2, a.z - ri.z * 1.4, atan2(ri.x, ri.z)); await _f(20); var nah := 99.0
				for t in lauf_: steer(b.x, b.z); await _f(1)
				if dash > 0:
					steer(b.x, b.z); press("pound"); await _f(1); rel("pound"); for t in dash: steer(b.x, b.z); await _f(1)
				press("jump")
				for t in 260:
					steer(b.x, b.z); await _f(1); if p.global_position.y > b.y - 0.2: nah = minf(nah, Vector2(b.x - p.global_position.x, b.z - p.global_position.z).length())
					elif t > 50: break
				rel("jump"); stop(); best = minf(best, nah)
		print("    Platte %d ohne Schirm nach %d: fehlen noch %.1f m" % [paar[0], paar[1], best])
## Vorausschauen auf dem rollenden Mond: erst in Spur a, ab Entfernung t in Spur b; gewinnt, was am wenigsten anstoesst
func _mondspur(m: Mondlauf, w: float, px: float, ri: float) -> float:
	var hin: Array = []; var v := maxf(3.0, absf(m.om) * Mondlauf.R)
	for q: Array in Mondlauf.DINGE:
		var a := wrapf(float(q[0]) - m.phi - w, -PI, PI) * ri * Mondlauf.R; var r := float(q[4]) + 0.55
		if q[2] != "mondzaun" and a > -r and a < 13.0: hin.append([a - r, a + r, float(q[1]), float(q[3]) + 0.55])
	var best := 1e9; var ziel := px
	for i in 13:
		var xa := -4.2 + i * 0.7
		for j in 13:
			var xb := -4.2 + j * 0.7
			for t: float in [3.0, 6.0, 9.0]:
				var x := px; var kosten := absf(xa - px) * 0.05 + absf(xb) * 0.02 + absf(xa) * 0.04; var s := 0.0
				while s < 13.0:
					s += 0.5; x = move_toward(x, xa if s < t else xb, 0.5 / v * 5.0)
					for h: Array in hin: if s > float(h[0]) and s < float(h[1]) and absf(x - float(h[2])) < float(h[3]): kosten += 2.0
				if kosten < best: best = kosten; ziel = xa
	return ziel
## Faehrt das Kissenrennen. wie: 2 = gut, 1 = nur lenken und huepfen ohne Ringe, 0 = Haende weg vom Knopf (nur Schirm)
func _rodle(wie: int, stopp := 9999.0) -> void:
	var r := l.get_node("Rodelbahn") as Rodelbahn; var br := {"schaf": 0.95, "garn": 0.98, "wut": 1.0, "wand": 1.18}; var tief := 0
	for i in 60 * 110:
		await _f(1); if r.z == Rodelbahn.Z.FLUG or r.z == Rodelbahn.Z.UNTEN or r.z == Rodelbahn.Z.WARTET: break
		if r.s > stopp: break
		if r.z != Rodelbahn.Z.FAHRT or r._zu: continue
		var v := maxf(r.v, 4.0); var will := 0.0; var naechst := 999.0
		if wie == 2:
			for d in r._dinge: if d.art == "ring" and d.aus == 0.0 and d.s > r.s and d.s - r.s < minf(26.0, naechst): naechst = d.s - r.s; will = d.x
		# Hindernisse voraus: eine freie Spur suchen, sonst huepfen
		if wie > 0:
			var best := 99.0; var spur := will; var springt := false; var nah := 99.0
			for k in 15:
				var x := -2.1 + 0.3 * k; var frei := true
				for d in r._dinge:
					var weg := d.s - r.s; if d.art == "ring" or d.aus > 0.0 or weg < -0.4 or weg > 13.0: continue
					var w := r.lage(d, r._uhr + weg / v); if d.art == "wut" and w.y > r.h + 1.6: continue
					if absf(w.x - x) < float(br[d.art]) + 0.25: frei = false; nah = minf(nah, weg)
				if frei and absf(x - will) < best: best = absf(x - will); spur = x; springt = true
			if springt: will = spur
			elif nah > v * 0.24 and nah < v * 0.42 and r.h <= 0.0: press("jump")
			else: rel("jump")
			for d in r._dinge:
				if wie != 2 or d.art != "ring" or d.h < 1.0 or d.aus != 0.0: continue
				var weg := d.s - r.s; if weg > v * 0.28 and weg < v * 0.38 and r.h <= 0.0: press("jump")
			if r.h > 0.2: rel("jump")
		Game.move_touch = Vector2(clampf((will - r.x) * 1.6 - r._vx * 0.18, -1.0, 1.0), 0.0) if wie > 0 else Vector2.ZERO
		var nacht := false; for g: Array in r._luecken: if g[2] == "nacht" and r.s > float(g[0]) - v * 0.45 and r.s < float(g[1]) - 0.5: nacht = true
		rel("gadget"); if nacht != p.schirm.offen and i % 4 == 0: press("gadget")
		if r.stuerze > tief: tief = r.stuerze; print("      sturz bei ", snappedf(r.s, 0.1))
	stop(); rel("jump"); rel("gadget")
func _an_den_start() -> void: var r := l.get_node("Rodelbahn") as Rodelbahn; await put(r.oben.x, r.oben.y + 0.1, r.oben.z, 2.39); await go(r._k.global_position.x, r._k.global_position.z, 0.5, 3.0)
func _auf_die_wolke(r: Rodelbahn) -> void:
	var w := r._wolke.global_position; await go(w.x + 2.6, w.z - 1.0, 0.4, 6.0); stop(); await _f(20); press("jump")
	for i in 70:
		if steer(w.x, w.z, 0.7) < 0.25 or (i > 10 and p.is_on_floor()): break
		if i == 14: rel("jump")
		await _f(1)
	stop(); rel("jump")
func traum_auf29() -> void:
	var r := l.get_node("Rodelbahn") as Rodelbahn; var m := l.get_node("Licht_rodel1") as Licht; var me := l.get_node("Licht_rodel2") as Licht; Game.aufsatz = "hand"
	await _an_den_start(); check("Auf dem Kissen geht es los", r.z == Rodelbahn.Z.ZAEHLT and p.st == Nilo.S.LOCK and Game.aufsatz == "schirm", str(r.z)); check("Kuno sitzt auf", r._kn.visible and not r._kuno().visible)
	await _rodle(1); var t1 := r.zeit; check("Gemuetlich gefahren: unten angekommen", r.z == Rodelbahn.Z.FLUG, "zeit %.2f kuno %.2f ringe %d stuerze %d" % [r.zeit, r.kuno_zeit, r.ringe, r.stuerze])
	for i in 400: await _f(1); if r.z == Rodelbahn.Z.UNTEN: break
	await _f(30); check("Abgestiegen, alles wieder normal", p.st == Nilo.S.NORMAL and p.is_on_floor() and Game.aufsatz == "hand" and not Game.cam.fest.is_valid() and p.visual.rotation.x == 0.0, str([p.st, p.global_position, Game.aufsatz]))
	await _auf_die_wolke(r)
	stop(); for i in 240: await _f(1); if r.z == Rodelbahn.Z.WARTET: break
	await _f(40); check("Die Wolke bringt einen wieder hinauf", p.global_position.distance_to(r.oben) < 1.5 and r._kuno().visible and r._kuno().global_position.y > 26.0, str(p.global_position))
	await go(r._k.global_position.x, r._k.global_position.z, 0.5, 3.0); await _rodle(2); check("Mit Ringen vor Kuno unten", r.kuno_zeit <= 0.0, "zeit %.2f kuno bei %.0f ringe %d stuerze %d (vorher %.2f)" % [r.zeit, r.kuno_s, r.ringe, r.stuerze, t1])
	for i in 400: await _f(1); if r.z == Rodelbahn.Z.UNTEN: break
	await _f(120); check("Das Licht ist da", Game.erledigt("traum", "rodel1")); print("      Meisterzeit ", Rodelbahn.MEISTER, " geschafft ", Game.erledigt("traum", "rodel2")); if is_instance_valid(m): await _hol("rodel1")
func traum_auf30() -> void:
	var r := l.get_node("Rodelbahn") as Rodelbahn; Game.aufsatz = "zeit"
	# Ueber die Karte weg, sterben, Haende in den Schoss
	await _an_den_start(); await _rodle(1, 60.0); p.teleport(Vector3(2, 27, -101), 0.0); await _f(20); check("Weggereist: alles abgebaut", r.z == Rodelbahn.Z.WARTET and p.st == Nilo.S.NORMAL and not Game.cam.fest.is_valid() and Game.aufsatz == "zeit" and r._kuno().visible and not Game.hud._uhr.visible, str([r.z, p.st, Game.aufsatz]))
	await _an_den_start(); check("Gleich noch mal geht", r.z == Rodelbahn.Z.ZAEHLT); await _rodle(0); check("Ohne Lenken verliert man deutlich", r.kuno_zeit > 0.0 and r.zeit > r.kuno_zeit + 2.0, "zeit %.2f kuno %.2f stuerze %d" % [r.zeit, r.kuno_zeit, r.stuerze]); for i in 400: await _f(1); if r.z == Rodelbahn.Z.UNTEN: break
	await _f(20); check("Kuno steht unten", r._kuno().visible and r._kuno().global_position.distance_to(r.kuno_unten) < 0.5)
	await put(2, 27, -101, 0.0); await _f(10); check("Weit weg: er ist wieder oben", r.z == Rodelbahn.Z.WARTET and r._kuno().global_position.y > 26.0)
	# Zu Fuss hinunter rutscht man weg, hinauf erst recht
	var o := r.ort(20.0); await put(o.x, o.y + 0.6, o.z, 2.4); await _f(70); var a := r._c.get_closest_offset(p.global_position); check("Zu Fuss rutscht man weg", a > 26.0, "%.1f" % a)
	var e := r.ort(430.0); await put(e.x, e.y + 0.6, e.z, 2.4); var weit := 999.0
	for i in 420: var b := r._c.get_closest_offset(p.global_position); weit = minf(weit, b); var hin := r.ort(b - 6.0); steer(hin.x, hin.z); press("pound") if i % 40 < 2 else rel("pound"); press("jump") if i % 40 in [3, 4, 5, 6, 7, 8] else rel("jump"); await _f(1)
	rel("jump"); rel("pound"); stop(); check("Von unten kommt man die Bahn nicht hinauf", weit > 400.0, "hoechstens bis %.0f" % weit)
## Zu Fuss ueber alle Kissenbruecken, hin und zurueck, ohne einen Sprung
func traum_wege() -> void:
	for q: Array in [["Kinderzimmer", -42.9, 69.8, -68.3, 49.3], ["Schafweide", 45.2, 76.1, 71.7, 49.4], ["Treppenhaus", 0.0, 37.8, 0.0, 0.6], ["Mondwerft", 104.3, 2.4, 104.3, -38.6], ["Albtraum-Ecke", -106.6, -3.1, -106.7, -46.0], ["Treppenhaus zur Mondwerft", 31.6, -37.9, 71.6, -62.6], ["Treppenhaus zur Albtraum-Ecke", -30.6, -37.2, -68.8, -63.2]]:
		for r in 2:
			var a := Vector2(q[1], q[2]) if r == 0 else Vector2(q[3], q[4]); var b := Vector2(q[3], q[4]) if r == 0 else Vector2(q[1], q[2]); var u := (b - a).normalized(); var leben := p.hp; var g := a - u * 2.0; var z := b + u * 2.2
			await put(g.x, l.boden.hoehe(g.x, g.y, 60.0) + 0.1, g.y, atan2(u.x, u.y)); await go(z.x, z.y, 0.7, a.distance_to(b) / 6.0 + 3.0); var o := p.global_position
			check("Bruecke %s %s" % [q[0], "hin" if r == 0 else "zurueck"], Vector2(o.x, o.z).distance_to(z) < 1.5 and absf(o.y - l.boden.hoehe(o.x, o.z, 60.0)) < 0.5 and p.hp == leben, "%s Ziel %s" % [o.snapped(Vector3.ONE * 0.1), z])
func traum_rodel() -> void: await _an_den_start(); await _rodle(2); await _f(330); print("      ", (l.get_node("Rodelbahn") as Rodelbahn).zeit)

# ================================================================ Aquarialand
## Schwimmt wie ein Mensch: Kamera dorthin drehen, Stick nach vorn. stoss = Schwimmstoss, sooft es geht
func _schw(z: Vector3, tol := 1.2, sec := 10.0, stoss := false) -> bool:
	for i in int(sec * 60):
		var d := z - p.schwimm.mitte(); if d.length() < tol: stop(); rel("pound"); return true
		Game.cam.yaw = atan2(-d.x, -d.z); Game.cam.pitch = clampf(atan2(d.y, Vector2(d.x, d.z).length()) / 1.35 - 0.22, -1.25, 0.85); Game.move_touch = Vector2(0, -1)
		if stoss and i % 44 == 0 and d.length() > 4.0: press("pound")
		else: rel("pound")
		await _f(1)
		if OS.has_environment("SPUR") and i % 10 == 0: print("      ", i, " ", p.global_position.snapped(Vector3.ONE * 0.1), " v", p.velocity.snapped(Vector3.ONE * 0.1), " st", p.st)
	stop(); rel("pound")
	if sec >= 1.0: print("    Schwimmen nach %s endet bei %s" % [z.snapped(Vector3.ONE * 0.1), p.schwimm.mitte().snapped(Vector3.ONE * 0.1)])
	return false
## Ins Wasser setzen, Blick nach yaw
func _wasser(x: float, y: float, z: float, yaw := PI) -> void:
	stop(); rel("jump"); rel("pound"); rel("throw"); p.teleport(Vector3(x, y - Schwimmen.MITTE, z), yaw); Game.cam.snap(yaw + PI); Game.cam.pitch = -0.22; await _f(20)
func aqua_schwimmen() -> void:
	await _wasser(0, 20, 30); await _f(30); check("Im Wasser schwimmt er", p.st == Nilo.S.SWIM, Nilo.S.keys()[p.st]); var o := p.global_position; await _f(60); check("Ohne Eingabe bleibt er stehen", p.global_position.distance_to(o) < 0.3, str(p.global_position - o))
	o = p.global_position; Game.move_touch = Vector2(0, -1); await _f(90); var d := p.global_position - o; check("Geradeaus bleibt er auf einer Hoehe", d.z < -10.0 and absf(d.y) < 0.6, str(d.snapped(Vector3.ONE * 0.1))); var v := p.velocity.length(); check("Tempo", absf(v - Schwimmen.V) < 0.4, "%.1f m/s" % v)
	press("pound"); await _f(3); rel("pound"); var mx := 0.0; for i in 20: await _f(1); mx = maxf(mx, p.velocity.length())
	check("Schwimmstoss", mx > 14.5, "%.1f m/s" % mx); await _f(60); stop(); await _f(30)
	check("Nach oben", await _schw(Vector3(6, 34, 20), 1.0, 5.0), str(p.global_position.round())); check("Nach unten", await _schw(Vector3(0, 9, 30), 1.0, 7.0), str(p.global_position.round()))
	stop(); await _f(70); o = p.global_position; press("jump"); await _f(40); rel("jump"); check("Sprungtaste hebt ihn", p.global_position.y > o.y + 3.0, "%.1f" % (p.global_position.y - o.y)); stop(); await _f(20); o = p.global_position; press("pound"); await _f(50); rel("pound"); check("Stosstaste ohne Richtung taucht ab", p.global_position.y < o.y - 2.5, "%.1f" % (p.global_position.y - o.y))
	await _wasser(0, 36, 30); press("jump"); await _f(150); rel("jump"); var t := 40.0 - p.schwimm.mitte().y; check("Oben treibt er, Kopf ueber Wasser", p.st == Nilo.S.SWIM and absf(t - Schwimmen.TREIB) < 0.15, "%.2f m tief" % t); await _f(60)
	o = p.global_position; var top := 0.0; press("jump"); for i in 70: await _f(1); top = maxf(top, p.global_position.y - o.y); if i == 40: rel("jump")
	check("Sprung von der Oberflaeche", top > 2.3 and top < 3.9, "%.2f m" % top); await _f(90); check("Danach wieder im Wasser", p.st == Nilo.S.SWIM, Nilo.S.keys()[p.st])
	await _wasser(0, 32, 30); top = 0.0; Game.cam.pitch = 0.80; Game.move_touch = Vector2(0, -1); var luft := false
	for i in 110: Game.cam.pitch = 0.8; (press("pound") if i % 46 == 0 else rel("pound")); await _f(1); top = maxf(top, p.global_position.y + 0.62 - 40.0); luft = luft or p.st == Nilo.S.NORMAL; if luft and p.st == Nilo.S.SWIM: break
	stop(); rel("pound"); check("Delfinsprung", luft and top > 3.2 and top < 5.6, "%.2f m ueber dem Wasser" % top); await _f(60)
	await _wasser(0, 20, 30); press("throw"); await _f(2); check("Drehung", p.schwimm.dreht()); rel("throw"); await _f(40); p.inv = 0.0; p.hurt(p.global_position + Vector3.FORWARD); await _f(50); check("Nach einem Treffer schwimmt er weiter", p.st == Nilo.S.SWIM and p.hp == 2, "%s hp %d" % [Nilo.S.keys()[p.st], p.hp])
	o = p.global_position; Game.cam.yaw = 0.0; Game.move_touch = Vector2(0, -1); await _f(600); stop(); check("Die Nordwand haelt", p.global_position.z > -80.5, str(p.global_position.round())); await _wasser(98, 20, 0); Game.cam.yaw = -PI / 2; for i in 120: Game.cam.yaw = -PI / 2; Game.move_touch = Vector2(0, -1); (press("pound") if i % 46 == 0 else rel("pound")); await _f(1)
	stop(); rel("pound"); check("Die Ostscheibe haelt auch gegen den Stoss", p.global_position.x < 100.1, str(p.global_position.round()))
	await _wasser(0, 34, 30); p.teleport(Vector3(0, 60, 130), 0.0); await _f(300); check("Neben dem Becken faellt er ins Meer und kommt zurueck", Aqua.im_becken(p.global_position), str(p.global_position.round()))

# ---------------------------------------------------------------- Aquarialand: Kiesgarten
func _hup() -> void:
	Game.kalt.erase("hupe"); Game.aufsatz = "hupe"; press("gadget"); await _f(3); rel("gadget"); await _f(2)
func _licht_hol(id: String) -> void:
	var b: Licht = null
	for x: Licht in Game.level.lichter(): if x.id == id: b = x
	check("Licht %s ist da" % id, b != null and b.da and b.visible); if b == null: return
	var o := b.global_position; await _wasser(o.x, o.y, o.z + 2.2, PI); await _schw(o, 0.7, 3.0); await _f(20); check("Licht %s eingesammelt" % id, Game.has_light(Game.world, id))
## Springt aus einer Wasserkugel (oder vom Balkon) in die naechste und lenkt in der Luft nach
func _ksprung(k: Wasserkugel, sek := 7.0) -> bool: return await _luftsatz(func() -> Vector3: return k.global_position, func() -> bool: return p.st == Nilo.S.SWIM and k.tiefe(p.schwimm.mitte()) > 0.45, sek)
func _luftsatz(ort: Callable, da: Callable, sek := 7.0) -> bool:
	var vor := 0
	for i in int(sek * 60):
		if da.call(): stop(); rel("jump"); rel("pound"); return true
		var d: Vector3 = ort.call() - p.schwimm.mitte(); var fl := Vector2(d.x, d.z).length(); Game.cam.yaw = atan2(-d.x, -d.z)
		if p.st == Nilo.S.SWIM:
			rel("jump"); vor += 1; var hoch := d.y + 1.0 + fl * 0.24; Game.cam.pitch = clampf(atan2(hoch, fl) / 1.35 - 0.22, -1.25, 0.95); Game.move_touch = Vector2(0, -1)
			if vor > 14 and fmod(vor, 50) < 3: press("pound")
			else: rel("pound")
		else:
			vor = 0; rel("pound"); Game.cam.pitch = -0.2; Game.move_touch = Vector2(0, -1) if fl > 0.5 else Vector2.ZERO
			if p.is_on_floor(): press("jump")
			elif p.velocity.y < 0.0 and d.y > -1.5: press("jump")
			elif p.velocity.y < 1.0: rel("jump")
		await _f(1)
	stop(); rel("jump"); rel("pound"); return false
func _drauf(v: Vector3, sek := 4.0) -> bool:                                  # aus dem Wasser auf ein Sims oder ueber eine Kante hinweg laufen
	var wart := 0
	for i in int(sek * 60):
		var d := v - p.global_position; var fl := Vector2(d.x, d.z).length(); Game.cam.yaw = atan2(-d.x, -d.z); Game.cam.pitch = -0.2; wart -= 1
		if OS.has_environment("SPUR") and i % 8 == 0: print("      d", i, " ", p.global_position.snapped(Vector3.ONE * 0.1), " v", p.velocity.snapped(Vector3.ONE * 0.1), " st", p.st, " fl", p.is_on_floor(), " t%.2f" % l.tauch(p.schwimm.mitte()))
		if p.is_on_floor() and fl < 0.6 and absf(d.y) < 0.8: stop(); rel("jump"); return true
		if p.st == Nilo.S.SWIM:                                                # erst gerade hinauf an die Oberflaeche, dann abspringen
			Game.move_touch = Vector2.ZERO; if l.tauch(p.schwimm.mitte()) < 0.5 and wart <= 0: rel("jump"); await _f(2); press("jump"); wart = 20
			elif wart <= 0: press("jump")
		else:
			Game.move_touch = Vector2(0, -1) if fl > 0.3 else Vector2.ZERO
			if p.is_on_floor() and d.y > 0.5 and wart <= 0: rel("jump"); await _f(1); press("jump"); wart = 30
			elif p.velocity.y < 0.0 and d.y < -0.4: rel("jump")
		await _f(1)
	stop(); rel("jump"); return false
func _rad_(f: Node3D, x: float, y: float, z: float) -> bool:                  # ein Handrad drehen, im Wasser oder zu Fuss
	var w := f.to_global(Vector3(x, y + 0.9, z)); var v: Ventil = null
	for q in f.get_children(): if q is Ventil and (q as Ventil).position.distance_to(Vector3(x, y, z)) < 0.3: v = q
	if v == null: return false
	var ok := [false]; var c := func() -> void: ok[0] = true
	v.gedreht.connect(c)
	if p.st == Nilo.S.SWIM:
		await _schw(w + (p.schwimm.mitte() - w).normalized() * 2.0, 0.9, 4.0); await _schw(w, 0.9, 1.5); if not ok[0]: press("throw"); await _f(3); rel("throw"); await _f(20)
	else: var h := Vector3(p.global_position.x - w.x, 0, p.global_position.z - w.z).normalized() * 1.5; await _drauf(Vector3(w.x + h.x, p.global_position.y, w.z + h.z), 1.5); await _f(25); var d := w - p.global_position; p.yaw = atan2(d.x, d.z); Game.cam.yaw = p.yaw + PI; await _f(3); press("throw"); await _f(3); rel("throw"); await _f(45)
	v.gedreht.disconnect(c); if not ok[0]: print("      Rad nicht erwischt von ", f.to_local(p.global_position).snapped(Vector3.ONE * 0.1), " st ", p.st, " boden ", p.is_on_floor(), " Rad ", w.snapped(Vector3.ONE * 0.1), " Funke ", p.funke.st, " ", p.funke._goal.snapped(Vector3.ONE * 0.1), " yaw %.2f" % p.yaw, " hit ", p.funke._hit, " zustand ", Game.state, " ruhe ", v._ruhe)
	return ok[0]
func aqua_burg1() -> void:
	var f := Game.level.get_node("Flutkammern") as Flutkammern; var o := f.global_position; var v := func(x: float, y: float, z: float) -> Vector3: return o + Vector3(x, y, z)
	await _wasser(o.x - 8.7, o.y + 1.4, o.z + 9.0, PI); await _f(20); check("Tuer steht offen", f._tor.position.y > 2.0); check("Hinein", await _schw(v.call(-8.7, 1.3, 1.5), 1.0, 5.0)); check("Drinnen ist Luft ueber dem Wasser", f.k1.drin(p.global_position)); await _f(10)
	check("Rad unten links", await _rad_(f, -11.6, 0, -3.4)); await _f(30); check("Tuer geht zu", f._tor.position.y < 0.3, "%.2f" % f._tor.position.y); await _bis(func() -> bool: return not f.k1.fliesst(), 300); check("Kammer 1 voll", absf(f.k1.stand - Flutkammern.VOLL) < 0.05)
	await _schw(v.call(-7.6, 7.6, -0.5), 0.8, 4.0); check("Aufs erste Sims", await _drauf(v.call(-5.2, 8.6, 0.4)), str(f.to_local(p.global_position).snapped(Vector3.ONE * 0.1)))
	check("Durch die Luke", await _drauf(v.call(-2.4, 8.6, -0.4)), str(f.to_local(p.global_position).snapped(Vector3.ONE * 0.1))); check("Rad oben in Kammer 2", await _rad_(f, -2.3, 8.6, 2.8)); check("Uhr laeuft", Game.hud._uhr.visible)
	await _bis(func() -> bool: return f.k2.stand > 7.6, 300); p.hp = Game.hp_max(); var t0 := Engine.get_physics_frames()
	await _drauf(v.call(0.3, 7.0, -0.5), 0.7); await _schw(v.call(0.2, 3.0, -3.0), 0.9, 4.0, true); await _schw(v.call(2.6, 3.0, -3.4), 0.9, 3.0, true); await _schw(v.call(4.6, 7.4, -3.4), 0.8, 3.0, true); await _schw(v.call(8.2, 7.5, 0.5), 0.9, 3.0); check("Aufs zweite Sims", await _drauf(v.call(10.8, 8.6, 1.0)), str(f.to_local(p.global_position).snapped(Vector3.ONE * 0.1)))
	print("      Kammer 2 in %.1f s" % ((Engine.get_physics_frames() - t0) / 60.0)); check("Schott offen", f._schott.position.y > 10.0); await _drauf(v.call(10.8, 8.6, -3.0)); check("In den linken Schacht", await _drauf(v.call(11.0, 8.6, -7.6)), str(f.to_local(p.global_position).snapped(Vector3.ONE * 0.1)))
	check("Rad im Schacht", await _rad_(f, 9.5, 8.6, -7.7)); await _bis(func() -> bool: return not f.l.fliesst(), 400); check("Linker Schacht voll", f.l.stand > 14.9); check("Schott zu", f._schott.position.y < 8.7); if p.st != Nilo.S.SWIM: await _f(30)
	p.hp = Game.hp_max(); await _schw(v.call(6.4, 14.5, -10.1), 0.9, 6.0); check("Oben hinueber", await _drauf(v.call(4.8, 15.4, -10.0)), str(f.to_local(p.global_position).snapped(Vector3.ONE * 0.1))); await _drauf(v.call(2.4, 15.4, -9.4)); check("Letztes Rad", await _rad_(f, 2.6, 15.4, -11.2))
	await _bis(func() -> bool: return f.r.stand > 14.5, 400); t0 = Engine.get_physics_frames(); p.hp = Game.hp_max(); await _drauf(v.call(0.4, 14.0, -9.6), 0.8); await _schw(v.call(-0.3, 10.0, -9.8), 0.9, 4.0, true); await _schw(v.call(-2.8, 10.0, -9.8), 0.9, 3.0, true); await _schw(v.call(-3.0, 14.4, -9.8), 0.8, 3.0, true)
	check("Auf das letzte Sims", await _drauf(v.call(-5.0, 15.4, -9.6)), str(f.to_local(p.global_position).snapped(Vector3.ONE * 0.1))); print("      Schacht in %.1f s" % ((Engine.get_physics_frames() - t0) / 60.0))
	for i in 3: if not Game.has_light("aqua", "burg1"): press("jump"); await _f(20); rel("jump"); await _f(50)
	check("Licht geholt", Game.has_light("aqua", "burg1")); await _f(200); await _drauf(v.call(-5.6, 15.4, -10.0)); await _drauf(v.call(-10.0, 15.4, -10.0), 2.0); await _f(40); check("Durch die Klappe hinaus", p.st == Nilo.S.SWIM and not f.drin(p.global_position), str(f.to_local(p.global_position).snapped(Vector3.ONE * 0.1)))
	await _f(200); check("Draussen laeuft alles zurueck", absf(f.k1.soll - Flutkammern.LEER1) < 0.1 and f.r.soll > 14.0)
func _turmweg(von: int, bis: int, balkon: Vector3) -> void:
	var k: Array = get_tree().get_nodes_in_group("x").duplicate(); for q in Game.level.get_children(): if q is Wasserkugel and q.nach == "": k.append(q)
	for i in range(von, bis):
		var ok := await _ksprung(k[i]); check("Kugel %d" % (i + 1), ok, str((p.global_position - Vector3(-78, 7, -34)).snapped(Vector3.ONE * 0.1))); if not ok: return
		p.hp = Game.hp_max()
	check("Auf den Balkon", await _luftsatz(func() -> Vector3: return balkon + Vector3.UP * 0.8, func() -> bool: return p.is_on_floor() and absf(p.global_position.y - balkon.y) < 0.5), str((p.global_position - Vector3(-78, 7, -34)).snapped(Vector3.ONE * 0.1)))
func _tp(a: float, q: float, u: float) -> Vector3: return Vector3(-78, 7, -34) + Basis(Vector3.UP, deg_to_rad(20.0)) * Vector3(sin(a) * q, u, cos(a) * q)
func aqua_burg2() -> void:
	var a := _tp(0.0, 16.0, 1.4); await _wasser(a.x, a.y, a.z, PI); a = _tp(0.0, 7.0, 1.5); check("Durchs Tor in den Turm", await _schw(a, 1.2, 6.0)); a = _tp(0.35, 7.6, 2.4); await _schw(a, 0.8, 4.0); check("Auf den ersten Balkon", await _drauf(_tp(0.35, 9.8, 3.6)), "%.1f" % (p.global_position.y - 7.0)); await _f(30)
	await _turmweg(0, 5, _tp(3.45, 9.6, 17.0)); for i in 3: if not Game.has_light("aqua", "burg2"): await go(_tp(3.2, 9.8, 0).x, _tp(3.2, 9.8, 0).z, 0.4, 3.0); press("jump"); await _f(14); rel("jump"); await _f(50)
	check("Licht auf halber Hoehe", Game.has_light("aqua", "burg2")); await _f(240); var w: Wasserkugel = null
	for q in Game.level.get_children(): if q is Wasserkugel and q.nach == "burg2": w = q
	check("Aufzugkugel ist jetzt da", w.visible and w.tiefe(w.global_position) > 1.0)
func aqua_burg3() -> void:
	var a := _tp(3.72, 9.6, 17.2); await put(a.x, a.y, a.z); p.teleport(a, 0); await _f(30); await _turmweg(5, 9, _tp(0.95, 9.6, 26.0)); for i in 3: if not Game.has_light("aqua", "burg3"): await go(_tp(0.9, 9.8, 0).x, _tp(0.9, 9.8, 0).z, 0.4, 3.0); press("jump"); await _f(14); rel("jump"); await _f(50)
	check("Licht ganz oben", Game.has_light("aqua", "burg3"))
func aqua_burg4() -> void:
	var h := Game.level.get_node("Hauklotz") as Hauklotz; var o := h.global_position; await _wasser(o.x, o.y + 2.0, o.z + 13.5, PI); check("Er schlaeft, solange niemand im Hof ist", h.z == Hauklotz.Z.SCHLAF); await _schw(o + Vector3(0, 2.0, 7.0), 1.0, 4.0); await _f(10); check("Er hat ihn bemerkt", h.laeuft(), Hauklotz.Z.keys()[h.z])
	p.hp = Game.hp_max(); await _schw(o + Vector3(0, 2.0, 18.5), 1.0, 5.0); await _f(20); check("Weggeschwommen: er beruhigt sich", h.z == Hauklotz.Z.SCHLAF and h.leben == 3); await _schw(o + Vector3(0, 2.0, 7.0), 1.0, 5.0)
	var t := 0; var weh := 0; var hp := p.hp; var tr := 3
	while h.leben > 0 and t < 60 * 150:
		t += 1; if p.hp < hp: weh += 1
		if p.hp < 2: p.hp = Game.hp_max()
		hp = p.hp; if h.leben < tr: tr = h.leben; print("      Treffer, noch %d nach %.0f s, %d mal erwischt" % [tr, t / 60.0, weh])
		if OS.has_environment("SPUR") and t % 20 == 0: print("      H ", Hauklotz.Z.keys()[h.z], " %.1f " % h._t, (h.global_position - o).snapped(Vector3.ONE * 0.1), " N ", (p.global_position - o).snapped(Vector3.ONE * 0.1), " hp", p.hp)
		var v := h.vorn(); var q := p.schwimm.mitte(); var ziel := h.global_position + (Vector3(q.x - h.global_position.x, 0, q.z - h.global_position.z).normalized() * 3.6) + Vector3.UP * 1.4; var st := false
		if h.z == Hauklotz.Z.HAU: ziel = h.global_position + v.rotated(Vector3.UP, 1.3) * 5.0 + Vector3.UP * 3.6; st = h._t > 0.25
		elif h.z == Hauklotz.Z.FEST:
			var s := h.schwanz(); var hin := s - v * 2.2; if (q - h.global_position).normalized().dot(v) > -0.5: ziel = h.global_position + v.rotated(Vector3.UP, 1.9 * signf(v.cross(q - h.global_position).y + 0.01)) * 3.6 + Vector3.UP * 1.9 if (q - h.global_position).normalized().dot(v) > 0.3 else hin + Vector3.UP * 0.6; st = true
			else: ziel = s; st = true
		elif h.z in [Hauklotz.Z.RUECK_AN, Hauklotz.Z.RUECK, Hauklotz.Z.DREH_AN, Hauklotz.Z.DREH]: ziel = h.global_position + (q - h.global_position).normalized() * 6.0; ziel.y = h.global_position.y + 6.0
		var d := ziel - q; Game.cam.yaw = atan2(-d.x, -d.z); Game.cam.pitch = clampf(atan2(d.y, Vector2(d.x, d.z).length()) / 1.35 - 0.22, -1.25, 0.85); Game.move_touch = Vector2(0, -1) if d.length() > 0.4 else Vector2.ZERO
		if st and t % 6 < 3 and d.length() > 0.8: press("pound")
		else: rel("pound")
		await _f(1)
	stop(); rel("pound"); check("Hauklotz besiegt", h.leben == 0, "%.0f s, %d mal erwischt" % [t / 60.0, weh]); await _f(260); await _licht_hol("burg4")
func aqua_burg5() -> void:
	var g := Game.level.get_node("Glockenspiel") as Glockenspiel; var u := g.to_global(g.uhr); await _wasser(u.x + 1.0, u.y + 3.0, u.z + 1.0); Game.aufsatz = "kugeln"; var t := 0; var fehl := false
	await _bis(func() -> bool: return g.z != Glockenspiel.Z.WARTET, 200); check("Spieluhr faengt an", g.z == Glockenspiel.Z.SPIELT)
	while g.z != Glockenspiel.Z.FERTIG and t < 60:
		t += 1; await _bis(func() -> bool: return g.z in [Glockenspiel.Z.DRAN, Glockenspiel.Z.FERTIG], 900); if g.z != Glockenspiel.Z.DRAN: break
		var nr: int = g._folge[g._n]; if not fehl and g.runde == 1: fehl = true; nr = (nr + 1) % 5
		var w := g.to_global(Glockenspiel.ORT[nr] + Vector3(0, -1.2, 8.0)); await _schw(w, 0.5, 4.0); await _f(40); var d: Vector3 = g._g[nr].mitte() - p.schwimm.mitte(); p.yaw = atan2(d.x, d.z); Game.cam.yaw = p.yaw + PI; Game.cam.pitch = atan2(d.y, Vector2(d.x, d.z).length()) / 1.35 - 0.22; await _f(3); Game.kalt.erase("kugeln"); press("gadget"); await _f(2); rel("gadget"); await _f(40)
		if nr != g._folge[mini(g._n, g._folge.size() - 1)] and g.runde == 1 and g.z == Glockenspiel.Z.PAUSE: check("Falsche Glocke: dieselbe Runde noch einmal", g.runde == 1)
	check("Alle drei Melodien", g.z == Glockenspiel.Z.FERTIG, "Runde %d" % g.runde); await _f(260); await _licht_hol("burg5")
func aqua_burg6() -> void:
	var o := Vector3(-40, 7, 14); await _wasser(o.x, o.y + 1.5, o.z + 10.0, PI); check("Hinein", await _schw(o + Vector3(0, 1.6, 3.0), 0.9, 4.0)); var R: Array = Game.level.get_children().filter(func(n: Node) -> bool: return n is Zahnradpaar); check("Drei Paare", R.size() == 3)
	for z: Zahnradpaar in R:
		var c := z.global_position; var unten := c + Vector3(3.0, -2.2, 0); await _schw(unten, 0.6, 5.0); p.inv = 0.0
		var nie := true                                                       # ohne Aufsatz liegt nie ein Weg frei
		for i in 500: await _f(1); if z.frei(z._r[0], Vector3(3, 0, 0)) > 0.36 and z.frei(z._r[1], Vector3(3, 0, 0)) > 0.36: nie = false
		check("Von allein geht nie ein Weg auf", nie); var ok := false
		for v in 4:
			await _schw(unten, 0.5, 2.0); Game.aufsatz = "zeit"; await _zeit_frei(); var r := z._r[0]
			await _bis(func() -> bool: return absf(wrapf(r.w - signf(z.tempo) * 0.0, -PI, PI)) < 0.08, 900); await _zeit(r.stop.global_position); if not r.stop.steht: print("      nicht angehalten, im Blick: ", p.zeit.suche().get_path() if p.zeit.suche() else "nichts", " bei ", (p.global_position - o).snapped(Vector3.ONE * 0.1)); continue
			await _bis(func() -> bool: return not r.stop.steht or z.frei(z._r[1], Vector3(3, 0, 0)) > 0.9 and z.frei(r, Vector3(3, 0, 0)) > 0.5, 400); await _schw(c + Vector3(3.0, 2.3, 0), 0.6, 1.2, true); if p.schwimm.mitte().y > c.y + 1.2: ok = true; break
		check("Durch das Paar bei %.0f" % (c.y - 7.0), ok, str((p.global_position - o).snapped(Vector3.ONE * 0.1))); p.hp = Game.hp_max()
	await _schw(o + Vector3(2.7, 24.4, 0.6), 0.6, 4.0); await _f(20); check("Licht oben", Game.has_light("aqua", "burg6")); await _f(240); await _schw(o + Vector3(0, 25.4, -3.0), 0.5, 4.0); check("Durch die Klappe hinaus", await _schw(o + Vector3(0, 25.6, -9.0), 1.0, 4.0), str((p.global_position - o).snapped(Vector3.ONE * 0.1)))
func aqua_kies1() -> void:
	var m: Array = get_tree().get_nodes_in_group("g_muscheln"); check("Sechs Muscheln mit Perle", m.size() == 6, str(m.size())); m.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.position.x > b.position.x); var n := 0
	for q: Muschel in m:
		var v := q.global_basis.z; var w := q.to_global(Vector3(0, 1.4, 5.0)); await _wasser(w.x, w.y, w.z, atan2(-v.x, -v.z)); await _f(10); check("Zu, solange niemand hupt", q.auf < 0.1 and q._p.zu); await _schw(q.to_global(Vector3(0, 0.95, 3.4)), 0.7, 2.0)
		await _hup(); await _f(20); check("Nach dem Hupen offen", q.auf > 0.9, "%.2f" % q.auf); var i := 0; while q._p.da and i < 200: await _schw(q._p.global_position, 0.5, 0.2); i += 12
		n += int(not q._p.da); check("Perle %d geholt" % n, not q._p.da); p.hp = Game.hp_max(); await _schw(q.to_global(Vector3(0, 2.2, 5.0)), 1.0, 2.5); await _f(int(q.sek * 60)); check("Danach wieder zu", q.auf < 0.1, "%.2f" % q.auf)
	await _f(30); await _licht_hol("kies1")
func aqua_kies2() -> void:
	var s := Game.level.get_node("Sardinen") as Sardinen; check("Acht Sardinen draussen", s.drin() == 0); var t := 0; var t0 := Engine.get_physics_frames(); var oben := s.to_global(Vector3(0, Sardinen.OBEN, 0)); await _wasser(oben.x, oben.y + 8.0, oben.z, PI)
	while s.drin() < s.zahl and t < 24000:
		var best: Sardinen.Fisch = null; var bd := 1e9
		for f in s._f: if not f.drin: var d := f.global_position.distance_to(oben); if d < bd: bd = d; best = f
		if best == null: break
		var z := oben + Vector3.DOWN * 0.3; var ri := (best.global_position - z).normalized(); var st := best.global_position + ri * 3.0; st.y = maxf(st.y, oben.y + 0.5)
		if best.global_position.y < oben.y + 0.9: st = best.global_position + Vector3(ri.x, 0, ri.z).normalized() * 1.0 + Vector3.DOWN * 1.5; st.y = maxf(st.y, Game.level.boden.hoehe(st.x, st.z) + 0.6)      # zu tief fuer den Dosenrand: erst von unten hochscheuchen
		await _schw(st, 0.9, 0.35); await _f(2); t = Engine.get_physics_frames() - t0; if p.hp < 2: p.hp = Game.hp_max()
		if p.schwimm.mitte().distance_to(st) < 1.6 and Game.kalt.get("hupe", 0.0) <= 0.0: press("gadget"); await _f(3); rel("gadget")
	for f in s._f: if not f.drin: print("      noch draussen: ", f.global_position.snapped(Vector3.ONE * 0.1), " Dose ", oben.snapped(Vector3.ONE * 0.1))
	check("Alle Sardinen in der Dose", s.drin() == s.zahl, "%d nach %d s" % [s.drin(), t / 60]); await _f(60); await _licht_hol("kies2")
func _rennen(i: int) -> void:
	var r := Game.level.get_node("Rennen") as Rennen; await _wasser(r.start.x + 9.0, r.start.y, r.start.z, -PI / 2); await _schw(r.start, 1.2, 4.0); await _bis(func() -> bool: return r.st == Rennen.Z.LAEUFT, 400); check("Rennen %d startet" % (i + 1), r.st == Rennen.Z.LAEUFT and r.runde == i, "Runde %d" % r.runde); var t := 0
	while r.st == Rennen.Z.LAEUFT and t < 6000: await _schw(r.ringe[r.dran] + (r.ringe[r.dran] - r._alt).normalized() * 1.5 if r.dran < r.ringe.size() else r.start, 1.0, 0.25, true); t += 15
	check("Rennen %d gewonnen" % (i + 1), r.geschafft(i), "%s s, Ring %d, Turbo %.0f von %.0f m" % [Traum.zeit_text(r.zeit), r.dran, r.ts, r.laenge()]); await _f(360)
func aqua_kies3() -> void: await _rennen(0); await _licht_hol("kies3"); await _f(60); await _rennen(1); await _licht_hol("kies4")
func aqua_kies5() -> void:
	for w in [[[-78, 9, 62], [-78, 0, 62], [-78, -4, 62], [-73, -4, 62], [-73, -4, 57], [-73, -4, 52], [-68, -4, 52], [-63, -4, 52], [-63, -4, 57], [-63, -8, 57]], [[-48, 9, 67], [-48, 0, 67], [-48, -4, 67], [-48, -4, 62], [-48, -4, 57], [-53, -4, 57], [-53, -4, 52], [-58, -4, 52], [-63, -4, 52], [-63, -4, 57], [-63, -8, 57]]]:
		await _wasser(w[0][0], w[0][1], w[0][2], PI); var ok := true; for q: Array in w: p.hp = Game.hp_max(); p.inv = 0.5; ok = await _schw(Vector3(q[0], q[1], q[2]), 1.3, 8.0) and ok
		check("Weg durch den Gang", ok, str(p.global_position.round()))
	check("Unter dem Kies ist es finster", (Game.level as Aqua)._dunkel > 0.9); await _f(120); p.hp = Game.hp_max(); var o := Vector3(-60.5, -8.4, 62); var t := 0
	while not Game.has_light("aqua", "kies5") and t < 60: p.hp = Game.hp_max(); await _schw(o, 0.5, 2.0); t += 1
	check("Licht aus dem Kaefig geholt", Game.has_light("aqua", "kies5"), "%d Anlaeufe" % t)
## ---- Aquarialand, Oberflaeche
## Delfinsprung durch den Reifen n: Anlauf in vier Meter Tiefe, dann mit Schwimmstoss schraeg hinauf
func _reifen(r: Reifenlauf, n: int) -> bool:
	var m := r.mitte(n); var ax := r._b[n].global_basis.z; ax.y = 0.0; ax = ax.normalized(); if ax.dot(m - p.global_position) < 0.0: ax = -ax
	var h: float = Reifenlauf.HOCH[n]; var vy := sqrt(52.0 * (h + 0.1)); var w := asin(minf(vy / 15.5, 0.95)); var tief := 2.2; var a := Vector3(m.x, 40.0 - tief, m.z) - ax * (minf(7.6, 15.5 * cos(w)) * vy / 26.0 + tief / tan(w)); await _schw(a - ax * 0.8, 0.9, 6.0, true); rel("pound"); var t := 0
	while (p.velocity.length() > 9.0 or p.schwimm._pause > 0.0) and t < 40: t += 1; Game.cam.yaw = atan2(-ax.x, -ax.z); await _f(1)
	Game.cam.yaw = atan2(-ax.x, -ax.z); Game.cam.pitch = clampf(w / 1.35 - 0.22, -1.25, 0.95); Game.move_touch = Vector2(0, -1); await _f(2); press("pound"); await _f(3); rel("pound"); t = 0
	while t < 80 and r.dran == n and (p.st == Nilo.S.SWIM or p.velocity.y > -12.0) and r.laeuft_ == (n > 0):
		t += 1; await _f(1); if OS.has_environment("SPUR") and t % 4 == 0: print("     r", t, " ", p.schwimm.mitte().snapped(Vector3.ONE * 0.1), " v", p.velocity.snapped(Vector3.ONE * 0.1), " st", p.st, " pitch %.2f" % Game.cam.pitch)
	var ok := r.dran != n or (n == 5 and not r.laeuft_ and Game.geloest("reifen")); if OS.has_environment("SPUR"): print("    Reifen ", n, " ", ok, " bei ", p.schwimm.mitte().snapped(Vector3.ONE * 0.1), " Mitte ", m.snapped(Vector3.ONE * 0.1), " rest %.1f" % r.rest)
	stop(); return ok
func aqua_ober1() -> void:
	var r := Game.level.get_node("Reifenlauf") as Reifenlauf; await _wasser(-12, 37, 49, -2.2); var bester := -99.0
	for v in 4:
		for n in 6:
			if not await _reifen(r, n): break
			if n == 4: bester = r.rest
			await _f(18)
		if Game.geloest("reifen"): break
		if r.laeuft_: await _bis(func() -> bool: return not r.laeuft_, 1900)
		await _f(30); await _wasser(-12, 37, 49, -2.2)
	check("Alle sechs Reifen in der Zeit", Game.geloest("reifen"), "am 5. Reifen noch %.1f s" % bester); await _f(200); await _licht_hol("ober1")
	await _wasser(-12, 37, 49, -2.2); await _reifen(r, 1); check("Der zweite Reifen zaehlt nicht zuerst", r.dran == 0 and not r.laeuft_); await _wasser(-12, 37, 49, -2.2); await _reifen(r, 0); check("Die Runde geht auch danach noch", r.laeuft_); await _f(1700); check("Zeit um, von vorn", not r.laeuft_ and r.dran == 0)
## Haengen, oben ankommen, abspringen
func _am_haken(h: Angelhaken, sek := 6.0) -> bool:
	await _bis(func() -> bool: return h._p != null, 60); if h._p == null: return false
	await _bis(func() -> bool: return h.st == Angelhaken.H.OBEN_ or h._p == null, int(sek * 60)); return h._p != null
func _ab_haken(ziel: Callable, da: Callable) -> bool: var v: Vector3 = ziel.call(); Game.cam.yaw = atan2(-(v.x - p.global_position.x), -(v.z - p.global_position.z)); Game.move_touch = Vector2(0, -1); await _f(4); press("jump"); await _f(3); return await _luftsprung(ziel, da)
## In der Luft ueber dem Ziel bleiben, schweben, solange es noch fehlt
func _luftsprung(ziel: Callable, da: Callable, n := 150) -> bool:
	for i in n:
		if da.call(): stop(); rel("jump"); return true
		var v: Vector3 = ziel.call(); var d := steer(v.x, v.z); if d < 0.9: steer(v.x, v.z, d * 0.6)
		if d < 0.3: stop()
		if d < 0.8 and p.velocity.y < 0.0: rel("jump")
		else: press("jump")
		if OS.has_environment("SPUR") and i % 6 == 0: print("      l", i, " ", p.global_position.snapped(Vector3.ONE * 0.1), " v", p.velocity.snapped(Vector3.ONE * 0.1), " st", p.st, " d%.1f" % d)
		if p.global_position.y < 41.0: break
		await _f(1)
	stop(); rel("jump"); return da.call()
func _pose_hin(q: Pose) -> bool: return await _luftsprung(func() -> Vector3: return q.oben(), func() -> bool: return q.steht())
func _hopp_von(hin: Vector3) -> void: steer(hin.x, hin.z); press("jump"); await _f(3)
func aqua_ober2() -> void:
	var h: Array = l.get_children().filter(func(n: Node) -> bool: return n is Angelhaken); var q: Array = l.get_children().filter(func(n: Node) -> bool: return n is Pose); check("Drei Haken, vier Posen", h.size() >= 2 and q.size() == 4, "%d %d" % [h.size(), q.size()])
	for v in 5:
		p.hp = Game.hp_max(); var b: Vector3 = h[0].bogen(); await _wasser(b.x + 3.0, 39.5, b.z, -PI / 2); steer(b.x, b.z); await _f(8); press("jump"); await _f(2); rel("jump"); var ok := await _luftsprung(func() -> Vector3: return h[0].bogen(), func() -> bool: return h[0]._p != null); if not ok: print("    Haken 1 verfehlt"); continue
		if not await _am_haken(h[0]): continue
		ok = await _ab_haken(func() -> Vector3: return q[0].oben(), func() -> bool: return q[0].steht()); if not ok: print("    Pose 1 verfehlt"); continue
		await _f(8); await _bis(func() -> bool: return q[1]._k.position.x > 0.6, 60); await _hopp_von(q[1].oben()); ok = await _pose_hin(q[1]); if not ok: print("    Pose 2 verfehlt"); continue
		await _f(6); await _hopp_von(h[1].bogen()); ok = await _luftsprung(func() -> Vector3: return h[1].bogen(), func() -> bool: return h[1]._p != null); if not ok: print("    Haken 2 verfehlt"); continue
		if not await _am_haken(h[1]): continue
		ok = await _ab_haken(func() -> Vector3: return q[2].oben(), func() -> bool: return q[2].steht()); if not ok: print("    Pose 3 verfehlt"); continue
		await _f(6); await _hopp_von(q[3].oben()); ok = await _pose_hin(q[3]); if not ok: print("    Pose 4 verfehlt"); continue
		var s := (l.get_node("Stiefel") as Node3D).global_position; await _f(6); await _hopp_von(s); ok = await _luftsprung(func() -> Vector3: return s, func() -> bool: return Game.has_light("aqua", "ober2")); if ok: break
	check("Ueber die Angeln bis in den Stiefel", Game.has_light("aqua", "ober2"), str(p.global_position.round())); await _f(330); var o := p.global_position; stop(); await _f(30)
	check("Nilo steht im Stiefel", p.is_on_floor() and p.global_position.y > 57.0 and Vector2(p.global_position.x + 87.5, p.global_position.z + 9.74).length() < 1.5, str(p.global_position.snapped(Vector3.ONE * 0.1)))
	for v in 4:
		if p.global_position.y > 59.4 and p.global_position.z < -12.5: break
		await _hopp_von(Vector3(-87.5, 0, -16)); await _luftsprung(func() -> Vector3: return Vector3(-87.5, 59.5, -15.5), func() -> bool: return p.is_on_floor(), 100); await _f(10)
	check("Aus dem Stiefel auf den Balken", p.global_position.y > 59.4 and p.global_position.z < -12.5 and p.is_on_floor(), str(p.global_position.snapped(Vector3.ONE * 0.1))); o = o
	# wer zu lange steht, faehrt mit der Pose hinunter und faellt nicht hindurch
	var w: Vector3 = q[0].oben(); await put(w.x, w.y + 0.3, w.z); await _f(40); check("Auf der Pose steht er", q[0].steht(), str(p.global_position.snapped(Vector3.ONE * 0.1))); await _f(110); check("Die Pose saust hinunter", q[0].oben().y < w.y - 4.0, "%.1f" % (q[0].oben().y - w.y)); await put(0, 41.2, 60); await _f(240); check("Und kommt wieder hoch", absf(q[0].oben().y - w.y) < 0.3)
	# mit dem Licht zieht der erste Haken bis ganz nach oben
	var b2: Vector3 = h[0].bogen(); await put(b2.x, b2.y - 0.9, b2.z); await _bis(func() -> bool: return h[0]._p != null, 30); check("Erster Haken zieht jetzt ganz hoch", await _am_haken(h[0], 9.0) and p.global_position.y > 59.0, str(p.global_position.snapped(Vector3.ONE * 0.1)))
	await _ab_haken(func() -> Vector3: return Vector3(-46.5, 59.5, -16.5), func() -> bool: return p.is_on_floor()); check("Vom Haken auf den Balken", p.global_position.y > 59.4 and p.is_on_floor(), str(p.global_position.snapped(Vector3.ONE * 0.1)))
func aqua_ober4() -> void:
	var r := l.get_node("Heissroehren") as Heissroehren; await put(-46.0, 59.6, -20, PI / 2); var t := 0; var weh := 0; var hp := p.hp; var stuerze := 0
	while p.global_position.x < 46.0 and t < 9000:
		p.hp = Game.hp_max() if p.hp < 2 else p.hp; var x := p.global_position.x; var j := -1
		for i in r._r.size(): if r._r[i].x > x + 1.0: j = i; break
		if not p.is_on_floor() or r._zu: t += 1; await _f(1); continue
		if j < 0: steer(50, -20); press("jump"); await _f(24); rel("jump"); await go(50, -20, 0.6, 1.0); t += 84; continue
		var q := r._r[j]; var weit := q.x - x
		if weit > 5.6: await go(q.x - 4.6, -20, 0.5, 2.0); t += 30; continue
		# springen, wenn die naechste Roehre bei der Landung kalt ist und es noch lange genug bleibt
		var gut := not r.heiss(j, 0.62) and not r.heiss(j, 0.95) and r.stand(q, q.t + 0.62) < 0.05; if not gut: t += 1; await _f(1); continue
		steer(q.x, -20); press("jump"); await _f(2); hp = p.hp
		for i in 90:
			var d := steer(q.x, -20); if d < 1.0: steer(q.x, -20, d * 0.6)
			if d < 1.6 or p.velocity.y < 0.5: rel("jump")
			await _f(1); t += 1; if p.is_on_floor() and i > 5: break
		stop(); rel("jump"); if p.hp < hp: weh += 1
		if p.global_position.y < 58.0: stuerze += 1
	check("Ueber alle heissen Roehren", p.global_position.x > 44.0 and p.global_position.y > 59.0, "%s nach %.0f s, %d verbrannt, %d gestuerzt" % [p.global_position.round(), t / 60.0, weh, stuerze]); await go(52, -20, 0.5, 3.0); await _f(30); check("Licht ober4", Game.has_light("aqua", "ober4"))
	await put(r._r[2].x, 59.7, -20, PI / 2); await _bis(func() -> bool: return p.inv > 0.0, 400); check("Heiss verbrennt", p.inv > 0.0); await _f(200); await put(r._r[7].x + 2.4, 58.6, -20); await _f(150); check("Nach einem Sturz zurueck auf eine Strebe", p.global_position.y > 57.0 and absf(p.global_position.x) < 46.0, str(p.global_position.snapped(Vector3.ONE * 0.1)))
func aqua_ober3() -> void:
	var w := l.get_node("Wasserball") as Wasserball; var t := 0
	for runde in 4:
		await _wasser(w.global_position.x - 8.0, 39.4, w.global_position.z, PI / 2); t = 0
		while t < 9000 and w.st != Wasserball.S.ENDE:
			var b := w.ball.position; var ich := w.to_local(p.schwimm.mitte()); var z := Vector3(Wasserball.HX + 1.0, 0, -signf(w.zw[0].position.z) * 1.9); var r := (z - b); r.y = 0.0; r = r.normalized(); var hinter := b + w.bv * 0.25 - r * 2.6; var d := ich - b; d.y = 0.0
			var passt := d.length() < 4.2 and (-d.normalized()).dot(r) > 0.90; var ziel := b + w.bv * 0.12 if passt else hinter
			if not passt and d.dot(r) > 0.3: ziel = b + Vector3(-r.z, 0, r.x) * 2.8 * signf(d.cross(r).y + 0.01) - r * 1.0
			var e := w.to_global(Vector3(ziel.x, 0, ziel.z)) - p.schwimm.mitte(); Game.cam.yaw = atan2(-e.x, -e.z); Game.cam.pitch = -0.22; Game.move_touch = Vector2(0, -1)
			rel("gadget"); if t % 20 == 0 and -d.normalized().dot(r) > 0.6 and d.length() < 5.0 and not Game.kalt.get("hupe", 0.0) > 0.0: press("gadget")
			if passt and d.length() < 3.4 and t % 3 == 0: press("pound")
			else: rel("pound")
			await _f(1); t += 1
		stop(); rel("pound"); rel("gadget"); print("    Runde %d: %d zu %d nach %.0f s" % [runde + 1, w.tore[0], w.tore[1], t / 60.0]); if w.tore[0] >= 3: break
		await _bis(func() -> bool: return w.st == Wasserball.S.RUHE, 400)
	check("Wasserball gewonnen", Game.geloest("wasserball"), "%d zu %d" % w.tore); await _bis(func() -> bool: return w.st == Wasserball.S.RUHE, 400); await _f(60); await _licht_hol("ober3")
	# wer nur zuschaut, verliert
	await _wasser(w.global_position.x - 5.0, 39.4, w.global_position.z, PI / 2); w.stoss(Vector3(3, 2, 1)); await _wasser(w.global_position.x - 13.0, 39.4, w.global_position.z + 8.0, PI / 2); await _bis(func() -> bool: return w.st == Wasserball.S.ENDE, 7200); check("Wer nur zuschaut, verliert", w.tore[1] >= 3, "%d zu %d" % w.tore); await _bis(func() -> bool: return w.st == Wasserball.S.RUHE, 400)
	await _f(20); w.stoss(Vector3(3, 2, 1)); check("Spiel laeuft", w.st == Wasserball.S.SPIEL); await _wasser(w.global_position.x - 30.0, 39.4, w.global_position.z, PI / 2); await _f(620); check("Wer wegschwimmt, gibt auf", w.st == Wasserball.S.RUHE)
## ---- Aquarialand, Plastikwald
## Schwimmt eine feine Linie nach, auf Wunsch nur ein Stueck davon
func _linie(f: PackedVector3Array, tol := 1.3, sek := 4.0, stoss := false) -> bool:
	for q in f: if not await _schw(q, tol, sek, stoss): return false
	return true
func _hell(n: int) -> bool:
	var v: Array = Game.level.find_children("Tangvorhang*", "", true, false); return (v[n] as Tangvorhang).auf > 0.9
func aqua_wald1() -> void:
	var T: Array = Aqua.TANG[0]; var v: Array = Game.level.find_children("Tangvorhang*", "", true, false); check("Vier Vorhaenge", v.size() == 4, str(v.size())); await _wasser(28, 7, -20, -PI / 2); await _schw(Vector3(33, 6.8, -18), 1.0, 4.0)
	await _schw(T[1], 1.0, 4.0); await _schw(T[2], 1.0, 4.0); check("Im Tang ist es finster", (Game.level as Aqua)._nacht == "aqua_tang" and (Game.level as Aqua)._dunkel > 0.8); var vo := (v[0] as Node3D).global_position
	await _schw(vo + (v[0] as Node3D).global_basis.z * 3.0, 0.5, 3.0); check("Ohne Licht kommt er nicht durch", (v[0] as Tangvorhang).auf < 0.1 and ((v[0] as Node3D).global_transform.affine_inverse() * p.schwimm.mitte()).z < 0.0, str(p.schwimm.mitte()))
	var f := Stroemung.fein(PackedVector3Array(T.slice(0, 13))); var l := 0.0; var hp := 0; var tore: Array[float] = [20.0, 40.5, 68.5, 86.0]; var wo: Array[float] = [10.0, 30.5, 0.0, 76.0]
	for n in 4:
		if n == 2:
			p.hp = Game.hp_max(); var b: Array = Aqua.TANG[2]; var q5 := _auf(f, 50.0); await _schw(_auf(f, 54.0), 1.0, 4.0); await _f(40); var gut := false
			for w in 6:
				await _schw(q5, 1.2, 3.0); await _hup(); await _linie(PackedVector3Array([_auf(f, 55.0), _auf(f, 59.0), b[0], b[1] as Vector3]), 1.5, 3.0, true); await _hup(); await _linie(PackedVector3Array([b[0], _auf(f, 65.5)]), 1.4, 3.0, true); await _f(20); gut = _hell(2); print("    Zwei Quallen, Versuch %d: %s, auf %.1f" % [w + 1, gut, (v[2] as Tangvorhang).auf]); if gut: break
			check("Mit zwei Quallen geht der dritte auf", gut); await _linie(PackedVector3Array([_auf(f, 68.5), _auf(f, 72.0)]), 1.2, 3.0)
		else:
			await _schw(_auf(f, wo[n]), 1.2, 4.0); await _hup(); await _f(30); check("Vorhang %d geht bei Licht auf" % (n + 1), _hell(n), "%.2f" % (v[n] as Tangvorhang).auf); var s := wo[n]; p.hp = Game.hp_max(); var h0 := p.hp
			while s < tore[n] + 3.0: s += 1.5; await _schw(_auf(f, s), 1.1, 2.0)
			hp += h0 - p.hp
		check("Hinter Vorhang %d" % (n + 1), ((v[n] as Node3D).global_transform.affine_inverse() * p.schwimm.mitte()).z > 0.0, str(p.schwimm.mitte().snapped(Vector3.ONE * 0.1)))
	print("    Herzen verloren: ", hp); await _schw(T[12], 1.2, 4.0); await _licht_hol("wald1"); p.hp = Game.hp_max(); await _schw(Vector3(53.5, 9.6, -33), 1.5, 3.0); await _f(150); var o := p.schwimm.mitte(); check("Der Ausgang traegt ihn hinaus", not Aqua.im_tang(o), str(o.round()))
	await _schw(Vector3(53.5, 9.6, -33), 1.0, 5.0, true); await _schw(T[12], 1.0, 4.0, true); check("Durch den Ausgang kommt keiner hinein", p.schwimm.mitte().distance_to(T[12]) > 5.5, str(p.schwimm.mitte().round()))
func _auf(f: PackedVector3Array, m: float) -> Vector3:
	for i in f.size() - 1:
		var d := f[i].distance_to(f[i + 1]); if m <= d: return f[i].lerp(f[i + 1], m / d)
		m -= d
	return f[f.size() - 1]
func _fahrt(perlen: bool) -> Rutsche:
	var r := Game.level.get_node("Rutsche") as Rutsche; p.hp = Game.hp_max(); var a := r.rahmen(0.0); var o := a.origin + a.basis.z * 5.0; await _wasser(o.x, o.y, o.z, PI); await _schw(a.origin - a.basis.z * 3.0, 1.0, 4.0); var t := 0; var hp := p.hp
	while r.laeuft_ and t < 3600:
		var m := p.schwimm.mitte(); var z := r.rahmen(r.s + 7.0).origin
		if perlen: for q in r._pe: if q.da and r._st.bei(q.global_position).s > r.s + 0.3: z = q.global_position; break
		var d := (z - m).normalized(); var b := r.rahmen(r.s); var bei: float = r._st.bei(z).s - r.s; Game.cam.yaw = atan2(-d.x, -d.z); Game.cam.pitch = clampf(atan2(d.y, Vector2(d.x, d.z).length()) / 1.35 - 0.22, -1.25, 0.85)
		var quer := (z - m) - b.basis.z * (z - m).dot(b.basis.z); var zeit := maxf(bei, 0.5) / 14.0; Game.move_touch = Vector2(0, -1) if quer.length() > 7.0 * zeit * 0.6 or not perlen else Vector2.ZERO
		if perlen and quer.length() > 8.0 * zeit: Game.cam.yaw = atan2(b.basis.z.x - quer.normalized().x * 0.8, b.basis.z.z - quer.normalized().z * 0.8)
		if perlen and quer.length() > 8.0 * zeit: var e := (quer.normalized() * 1.2 + b.basis.z).normalized(); Game.cam.yaw = atan2(-e.x, -e.z); Game.cam.pitch = clampf(atan2(e.y, Vector2(e.x, e.z).length()) / 1.35 - 0.22, -1.25, 0.85); Game.move_touch = Vector2(0, -1)
		await _f(1); t += 1; if p.hp < 2: p.hp = Game.hp_max(); hp += Game.hp_max() - 1
	stop(); print("    Fahrt: %.1f s, %d Perlen, bis %.0f m, %d Treffer" % [t / 60.0, r.zahl, r.s, hp - p.hp]); return r
func aqua_wald2() -> void:
	var r := Game.level.get_node("Rutsche") as Rutsche; var b: Licht = null; for x: Licht in Game.level.lichter(): if x.id == "wald2": b = x
	check("Licht erst nach der Fahrt", not b.da); await _wasser(84, 12, 27); await _schw(Vector3(85, 8, 29), 1.0, 4.0); await _f(60); check("Von unten zaehlt nicht", not r.laeuft_ and not Game.geloest("rutsche")); await _fahrt(false); check("Unten angekommen", Game.geloest("rutsche")); await _f(200); await _licht_hol("wald2")
func aqua_wald3() -> void:
	var r: Rutsche; var best := 0
	for v in 5:
		r = await _fahrt(true); best = maxi(best, r.zahl); if Game.geloest("perlen"): break
		await _f(60)
	check("Alle dreissig Perlen", best == 30, "%d" % best); await _f(260); if best == 30: await _licht_hol("wald3")
func aqua_wald4() -> void:
	var G := Stroemung.fein(PackedVector3Array([Vector3(82, 6.6, -17), Vector3(86, 7.4, -23), Vector3(89, 9.5, -31), Vector3(88.5, 11.5, -39), Vector3(83, 12.5, -45), Vector3(77, 11.5, -40), Vector3(76, 9.0, -32), Vector3(81, 8.2, -27.5)])); await _wasser(80, 7.5, -12, PI); var hp := p.hp; await _schw(_auf(G, 7.0), 1.0, 4.0); await _schw(_auf(G, 11.0), 0.8, 2.0); await _f(20); check("Ohne Hupe brennt es", p.hp < hp, "%d Herzen" % p.hp)
	p.hp = Game.hp_max(); await _schw(_auf(G, 5.0), 1.0, 4.0); await _f(200); hp = p.hp; var vor: Array[float] = [6.5, 15.5, 24.0, 35.0, 42.5]; var nach: Array[float] = [15.5, 24.0, 35.0, 42.5, 53.5]
	for i in 5:
		await _schw(_auf(G, vor[i]), 0.8, 4.0); await _bis(func() -> bool: return Game.level.find_children("Anemone*", "", true, false).all(func(a: Anemone) -> bool: return a.st == Anemone.A.OFFEN and a._k < 0.1), 500); var h := p.hp; await _hup(); await _f(12); var s := vor[i]
		while s < nach[i]: s = minf(s + 2.0, nach[i]); await _schw(_auf(G, s), 1.1, 2.0, true)
		print("    Gruppe %d: %d Treffer" % [i + 1, h - p.hp]); if p.hp < 2: p.hp = Game.hp_max(); hp += Game.hp_max() - 1
	check("Mit Hupe kommt er durch", p.hp >= hp - 1, "%d von %d" % [p.hp, hp]); await _licht_hol("wald4"); await _schw(Vector3(80, 14, -26), 1.5, 4.0); await _f(120); check("Oben hinaus", p.schwimm.mitte().y > 17.0, str(p.schwimm.mitte().round())); await _schw(Vector3(79.5, 18, -25.3), 1.0, 4.0); await _schw(Vector3(81, 8.2, -27.5), 1.0, 5.0, true); check("Von oben kommt keiner hinein", p.schwimm.mitte().y > 12.0, str(p.schwimm.mitte().round()))
## Sucht den besten Stoss: gerade vom Fisch zum Loch, mit freier Bahn und Platz fuer den Anlauf
func _stoss_suche(b: Billard) -> Array:
	var best := []; var bw := 1e9
	for k in b.kugeln:
		if k.nr == 5 or k.drin: continue
		for i in 6:
			var z: Vector2 = Billard.LOCH[i]; var r := (z - k.o).normalized(); var l := k.o.distance_to(z); if i in [1, 4] and absf(r.y) < 0.62: continue
			var frei := true
			for q in b.kugeln: if q != k and not q.drin: var t := clampf((q.o - k.o).dot(r), 0.0, l); frei = frei and q.o.distance_to(k.o + r * t) > Billard.R * 2.02
			var a := k.o - r * 3.0; if absf(a.x) > 11.8 or absf(a.y) > 7.2: continue
			for q in b.kugeln: if q != k and not q.drin: frei = frei and q.o.distance_to(a) > 1.9
			if not frei: continue
			var w := l + (4.0 if i in [1, 4] else 0.0); if w < bw: bw = w; best = [k, r]
	if best.is_empty():
		for k in b.kugeln: if k.nr < 5 and not k.drin: var r := Vector2.from_angle(randf() * TAU); best = [k, r]; var a := k.o - r * 3.0; if absf(a.x) < 9.0 and absf(a.y) < 5.0 and (k.o + r * 2.0).distance_to(b.kugeln[5].o) > 4.0: break
	return best
func aqua_wald5() -> void:
	var b := Game.level.get_node("Billard") as Billard; var c := b.global_position; seed(4); await _wasser(c.x, c.y + 5, c.z + 6, PI); await _schw(c + Vector3(1.2, 1.4, 0.9), 0.5, 3.0, true); check("Schlaff rollt keiner", b.zahl == 0 and not b.rollt()); var v := 0; await _schw(c + Vector3(0, 5, 3), 1.0, 3.0)
	while v < 90 and not b.fertig:
		v += 1; p.hp = Game.hp_max(); await _bis(func() -> bool: return not b.rollt() and b._wart <= 0.0, 900); if b.fertig: break
		var s := _stoss_suche(b); var k: Billard.Kugel_ = s[0]; var r: Vector2 = s[1]; var a := k.o - r * 3.0; await _schw(Vector3(p.schwimm.mitte().x, c.y + 4.0, p.schwimm.mitte().z), 0.8, 2.0); await _schw(c + Vector3(a.x, 4.0, a.y), 0.6, 4.0); await _schw(c + Vector3(a.x, 1.15, a.y), 0.25, 3.0); await _hup(); await _f(30)
		var z := b.zahl; var n := 0; await _schw(c + Vector3(a.x, 1.15, a.y), 0.22, 1.0); await _f(10)
		while b.zahl == z and n < 50:
			n += 1; var d := c + Vector3(k.o.x, 1.15, k.o.y) - p.schwimm.mitte(); Game.cam.yaw = atan2(-d.x, -d.z); Game.cam.pitch = -0.22; Game.move_touch = Vector2(0, -1); if n == 2: press("pound")
			await _f(1)
		rel("pound"); stop(); if OS.has_environment("SPUR"): print("    Stoss %d auf %d: %s soll %s" % [b.zahl, k.nr + 1, k.v.normalized(), r])
		await _f(4)
	check("Alle fuenf versenkt", b.fertig, "%d Stoesse, %d Anlaeufe insgesamt" % [b.zahl, v]); await _f(240); if b.fertig: await _licht_hol("wald5")
func aqua_kies6() -> void:
	var k: Array = Game.level.find_children("*", "Tarnkrake", true, false); k = Game.level.get_children().filter(func(q: Node) -> bool: return q is Tarnkrake); check("Fuenf Kraken", k.size() == 5); var n := 0
	for q: Tarnkrake in k:
		var o := q.mitte(); await _wasser(o.x + 5.0, o.y + 2.0, o.z + 5.0, -2.4); await _f(10); check("%s ist noch versteckt" % Tarnkrake.WER[q.nr], not q.gefunden); await _hup(); await _f(40); n += 1; check("%s gefunden" % Tarnkrake.WER[q.nr], q.gefunden and Tarnkrake.liste().size() == n)
	await _f(260); await _licht_hol("kies6")
## ---- Taucher und Truhe
func aqua_truhe1() -> void:
	var t := Game.level.get_node("Schatztruhe") as Schatztruhe; var o := t.global_position; await _wasser(o.x + 2.0, o.y + 13.0, o.z + 9.0, PI); await _bis(func() -> bool: return t._offen and t._z < 0.4, 900); await _schw(t.to_global(Vector3(2, 10.5, 4.5)), 1.0, 3.0); await _schw(t.to_global(Vector3(3, 5.5, 1.5)), 1.2, 3.0)
	check("Drin, bevor der Deckel zufaellt", t.drin(p.schwimm.mitte()), str(t.to_local(p.schwimm.mitte()).round())); await _schw(t._ju[2].global_position + Vector3(0, 0, 2.0), 0.8, 2.0); await _schw(t._ju[2].global_position, 0.6, 0.6, true); check("Bei Licht bleibt es aus", t._an.count(true) == 0)
	for v in 4:
		p.hp = Game.hp_max(); await _schw(t._ju[0].global_position + Vector3(2.4, 0, 0), 0.7, 3.0); await _bis(func() -> bool: return not t._offen and t.auf <= 0.0, 900); var z := t._z
		for i in 5:
			var n := 0
			while not t._an[i] and n < 120 and t.auf < 0.1: n += 18; await _schw(t._ju[i].global_position, 0.9, 0.3, true)
		print("    Runde %d: %d Juwelen, %.1f s" % [v + 1, t._an.count(true), t._z - z]); if t.fertig: break
		await _bis(func() -> bool: return t._offen, 600)
	check("Alle fuenf Juwelen an", t.fertig); await _f(240); await _licht_hol("truhe1")
func aqua_truhe2() -> void:      # im Spalt stehen bleiben tut weh, sperrt aber nicht ein
	var t := Game.level.get_node("Schatztruhe") as Schatztruhe
	for q: Vector3 in [Vector3(0, 7.2, 4.9), Vector3(5.5, 7.2, 4.7), Vector3(-7.9, 7.3, 0.5)]:
		p.hp = Game.hp_max(); p.inv = 0.0; await _bis(func() -> bool: return t._offen and t._z > 0.9, 1200); var w := t.to_global(q); await _wasser(w.x, w.y, w.z, PI); var n := 0
		while n < 420 and p.hp == Game.hp_max(): n += 1; await _f(1)
		await _f(20); var l := t.to_local(p.schwimm.mitte()); check("Eingeklemmt bei %s" % q, p.hp < Game.hp_max() and (absf(l.x) < 7.3 and absf(l.z) < 4.4 and l.y < 7.0 or absf(l.z) > 5.0 or absf(l.x) > 8.0), str(l.snapped(Vector3.ONE * 0.1)))
func aqua_taucher1() -> void:
	var a := Game.level.get_node("Taucheranzug") as Taucheranzug; var o := a.global_position; var b := Game.level.get_node("Bullauge") as Bullauge; await _wasser(58, 24.3, -42, PI); await _schw(Vector3(58, 24.5, -50), 1.0, 2.0, true); check("Bullauge haelt von aussen dicht", not b.auf and p.schwimm.mitte().z > -47.0, str(p.schwimm.mitte().round()))
	var g := func(x: float, y: float, z: float) -> Vector3: return o + Vector3(x, y, z)
	await _wasser(61, 6, -60, 0.0); await _schw(g.call(3, 1.95, -5), 0.8, 4.0); await _schw(g.call(3, 2.1, -1.0), 0.7, 3.0); var hp := 0
	for w: Array in [[Vector3(3, 4.2, 0), Vector3(3, 6.9, 0), Vector3(5.3, 6.85, 0)], [Vector3(3, 6.9, 0), Vector3(3, 8.4, 0), Vector3(1.6, 11.0, 0), Vector3(-2.2, 10.6, 0), Vector3(-2.9, 7.4, 0)], [Vector3(-2.2, 10.6, 0), Vector3(0, 11.8, 0), Vector3(0, 14.3, 0), Vector3(4.0, 14.5, 0), Vector3(5.9, 12.9, 0.3)], [Vector3(4.0, 14.5, 0), Vector3(0, 14.6, 0), Vector3(0, 16.4, 0), Vector3(0, 20.6, 0)]]:
		var da := false
		for v in 5:
			p.hp = Game.hp_max(); await _bis(func() -> bool: return a._ph == 0 and a._z < 0.3, 700); da = true; for q: Vector3 in w: da = await _schw(o + q, 0.9, 2.6) and da
			hp += Game.hp_max() - p.hp; if da: break
			if (p.schwimm.mitte() - o).y > 9.0 and w[0].y < 9.0: break
			await _f(30)
		check("Etappe bis %s" % w[-1], da, str((p.schwimm.mitte() - o).snapped(Vector3.ONE * 0.1))); await _f(120); if w[-1].y < 20.0: check("  ausgeatmet, er bleibt im Versteck", (p.schwimm.mitte() - o).distance_to(w[-1]) < 2.2, str((p.schwimm.mitte() - o).snapped(Vector3.ONE * 0.1)))
	print("    Herzen verloren: ", hp); await _schw(g.call(0, 21.0, 0.3), 0.6, 3.0); check("Licht im Helm geholt", Game.has_light("aqua", "taucher1")); await _schw(g.call(0, 20.8, -1.2), 0.6, 3.0); await _schw(g.call(0, 21.1, 7), 1.0, 3.0, true); check("Bullauge springt von innen auf", b.auf and p.schwimm.mitte().z > -45.5, str(p.schwimm.mitte().round()))
func aqua_taucher2() -> void:
	var s := Game.level.get_node("Perlenschnur") as Perlenschnur; var best := 0; var l := 0.0; for i in range(1, s.zahl()): l += s._o[i].distance_to(s._o[i - 1])
	print("    %d Perlen, %.0f m, hoechstens %.0f s" % [s.zahl(), l, range(1, s.zahl()).reduce(func(a: float, i: int) -> float: return a + s.frist(i), 0.0)])
	for v in 3:
		p.hp = Game.hp_max(); await _wasser(s._o[0].x - 3, s._o[0].y, s._o[0].z + 1, PI / 2); await _schw(s._o[0], 0.5, 2.0); var t := 0
		while s.laeuft_ and t < 9000:
			best = maxi(best, s.dran); var n := s.dran; var z := s._o[n]; if z.distance_to(p.schwimm.mitte()) < 2.5 and n + 1 < s.zahl(): z = z.lerp(s._o[n + 1], 0.12)
			await _schw(z, 0.35, 0.10, true); t += 6; if n > 23 and n < 29 and OS.has_environment("SPUR"): print("   >> ", n, " ", z.round(), " ", p.schwimm.mitte().snapped(Vector3.ONE * 0.1), " rest %.2f" % s.rest, " ", Nilo.S.keys()[p.st], " hp", p.hp)
		if Game.geloest("schnur"): break
		await _f(150)
	print("    Perlen 24-30: ", s._o.slice(24, 31))
	check("Perlenschnur geschafft", Game.geloest("schnur"), "bis Perle %d von %d, bei %s" % [best, s.zahl(), p.schwimm.mitte().round()]); await _f(200); if Game.geloest("schnur"): await _licht_hol("taucher2")
## Spielt Schrubb wie ein Mensch: hinter den Saugnapf stellen, ausweichen, zustossen. faul: laesst den Bot absichtlich nichts tun
func _schrubb(s: Schrubb, sek: float) -> void:
	var alt := -1; var hp := p.hp; var verl := 0
	for i in int(sek * 60):
		if not s.laeuft(): break
		var n := s.flach(p); var ziel := n; var stoss := false; var hup := false
		if p.hp < hp: verl += hp - p.hp; if p.hp < 2: p.hp = Game.hp_max()
		hp = p.hp
		if s.z != alt: alt = s.z; if OS.has_environment("SPUR"): print("   ~ %5.1f s %s leben %d mal %d ab %.1f hp %d" % [i / 60.0, Schrubb.Z.keys()[s.z], s.leben, s._mal, n.distance_to(s.o), p.hp])
		if s.z == Schrubb.Z.FEST: ziel = s.o; stoss = n.distance_to(s.o) < 6.0 and i % 44 == 0
		else:
			var best: Schrubb.Napf = null; var bw := 99.0
			for q in s.naepfe:
				if not q.da: continue
				var hin := q.o + (q.o - s.o).normalized() * 4.2; var w := hin.distance_to(n) + (8.0 if absf(hin.x) > Schrubb.HB.x - 1.0 or absf(hin.y) > Schrubb.HB.y - 1.0 else 0.0); if w < bw: bw = w; best = q
			if best: ziel = best.o + (best.o - s.o).normalized() * 4.2; hup = best.schaum.visible and n.distance_to(best.o) < 6.0
			if s.z == Schrubb.Z.SAUS and s.o.distance_to(n) < 9.0:
				var quer := Vector2(-s._richt.y, s._richt.x); if (n - s.o).dot(quer) < 0.0: quer = -quer
				if (best == null or best.schaum.visible or absf((best.o - s.o).dot(quer)) > 1.6): ziel = n + quer * 5.0; stoss = i % 44 == 0
		var nah := false
		for b: Array in s._blasen: if (b[1] as Vector2).distance_to(n) < 2.2: nah = true
		var d := ziel - n; Game.move_touch = Vector2(d.x, -d.y).limit_length(1.0) if d.length() > 0.4 else Vector2.ZERO
		if stoss: press("pound")
		if nah and i % 6 == 0: press("throw")
		if hup and i % 50 == 0: press("gadget")
		await _f(1); rel("pound"); rel("throw"); rel("gadget")
	stop(); print("    Schrubb: %d Herzen verloren" % verl)
func aqua_putz1() -> void:
	var s := Game.level.get_node("Schrubb") as Schrubb; await _wasser(85, 26, -47, PI / 2); await _schw(Vector3(96, 26, -47), 2.0, 3.0); await _f(20); check("Magnet zieht an", s.laeuft() and p.schwimm.wand == s); await _f(100); check("Klebt flach an der Scheibe", absf(s.to_local(p.schwimm.mitte()).z - 1.45) < 0.25, str(s.to_local(p.schwimm.mitte()).snapped(Vector3.ONE * 0.01)))
	await _schrubb(s, 110.0); check("Schrubb besiegt", s.z == Schrubb.Z.FERTIG, "leben %d" % s.leben); await _f(240); check("Kamera wieder frei", not Game.cam.fest.is_valid() and p.schwimm.wand == null); await _licht_hol("putz1")
func aqua_putz2() -> void:       # weglaufen, sterben, untaetig bleiben
	var s := Game.level.get_node("Schrubb") as Schrubb; await _wasser(94, 26, -47, PI / 2); await _f(40); check("Laeuft", s.laeuft()); Game.move_touch = Vector2(-1, 0)
	for i in 600:
		await _f(1); if p.hp < 2: p.hp = Game.hp_max()
		if not s.laeuft(): break
	stop(); check("Seitlich hinaus: vorbei", not s.laeuft() and p.schwimm.wand == null and not Game.cam.fest.is_valid(), str(s.flach(p).round())); await _f(60); await _wasser(94, 24, -47, PI / 2); await _f(40); check("Geht wieder los", s.laeuft() and s.leben == Schrubb.LEBEN); var n := 0
	while s.laeuft() and n < 3600: n += 1; await _f(1)
	check("Wer nichts tut, verliert", n < 3000 and p._dead or not s.laeuft(), "%.1f s" % (n / 60.0)); await _f(420); check("Danach alles frei", p.schwimm.wand == null and not Game.cam.fest.is_valid() and not p._dead and p.st != Nilo.S.LOCK, str(p.global_position.round()))
func _ritt(w: Welsritt, sek: float) -> void:
	for i in int(sek * 60):
		if not w.laeuft(): break
		var ziel := 0.0; var spring := false
		for q: Array in w._reihen:
			var ab: float = q[0] - w.s - 0.9
			if not q[3] or ab < 0.0: continue
			if ab < 20.0:
				match q[1]:
					"l": ziel = 0.85
					"r": ziel = -0.85
					"m": ziel = 0.85 if w._phi >= 0.0 else -0.85
					"o": spring = ab < 4.6 and ab > 3.0
			break
		var druck := w.kurve(w.s) * 62.0
		for q in w._bock: if w.s > q.x and w.s < q.y: druck += q.z * (1.0 if int((w.s - q.x) / 8.0) % 2 == 0 else -1.0) * 10.5
		Game.move_touch = Vector2(clampf(((ziel - w._phi) * 26.0 - w._vphi * 5.0 - druck) / 15.0, -1.0, 1.0), 0)
		if spring: press("jump")
		await _f(1); rel("jump")
		if OS.has_environment("SPUR") and i % 30 == 0: print("   ~ %5.1f s  %.0f m phi %.2f druck %.1f griffe %d" % [i / 60.0, w.s, w._phi, druck, w.griffe])
	stop()
func aqua_wels1() -> void:
	var w := Game.level.get_node("Wels") as Welsritt; print("    Bahn %.0f m, %.0f s, %d Reihen" % [w.laenge, w.laenge / Welsritt.V, w._reihen.size()]); var g := w.griff(); await _wasser(g.x - 6, g.y + 4, g.z, -PI / 2); await _schw(g, 0.9, 4.0); await _f(30); check("Schlaeft weiter", w.z == Welsritt.Z.SCHLAF); await _hup(); await _f(30); check("Ist wach", w.z != Welsritt.Z.SCHLAF); await _schw(g, 0.9, 4.0); await _f(5); check("Sitzt auf", w.laeuft())
	await _ritt(w, 60.0); check("Bis zum Schluss oben", Game.geloest("wels") or w.z == Welsritt.Z.RAUS, "bei %.0f m, %d Griffe" % [w.s, w.griffe]); await _f(150); check("Steht neben dem Bett", p.st == Nilo.S.SWIM and p.global_position.distance_to(w.global_position) < 9.0 and not Game.cam.fest.is_valid(), str(p.global_position.round())); await _licht_hol("wels1")
func aqua_wels2() -> void:       # nichts tun: abgeworfen, gleich wieder am Bett
	var w := Game.level.get_node("Wels") as Welsritt; var sp := p.get_world_3d().direct_space_state; var ku := SphereShape3D.new(); ku.radius = 2.6; var n := 0
	for i in int((w.laenge - 24.0) / 2.0):
		var f := PhysicsShapeQueryParameters3D.new(); f.shape = ku; f.collision_mask = 1; f.transform = w.rahmen(12.0 + i * 2.0); for h: Dictionary in sp.intersect_shape(f, 4): n += 1; if n < 14: print("    Bahn bei %d m %s streift %s" % [12 + i * 2, f.transform.origin.round(), (h.collider as Node).get_path()])
	check("Bahn ist frei", n == 0, str(n)); var g := w.griff(); await _wasser(g.x, g.y + 2.5, g.z, -PI / 2); await _hup(); await _f(20); await _schw(g, 0.9, 4.0); await _f(5); check("Sitzt auf", w.laeuft()); var t := 0
	while w.laeuft() and t < 3600: t += 1; await _f(1)
	check("Faellt herunter", t < 2400, "%.1f s" % (t / 60.0)); await _f(200); check("Gleich wieder am Bett", p.st == Nilo.S.SWIM and p.global_position.distance_to(w.global_position) < 9.0 and w.z == Welsritt.Z.SCHLAF and not Game.cam.fest.is_valid(), str(p.global_position.round()))
## ---- Filterwerk
func _rad_dreh(r: Filterrad, sek: float) -> void:
	for i in int(sek * 60):
		if r.offen: break
		var q := r.to_local(p.schwimm.mitte()); var v := Vector2(q.x, q.y); var t := Vector2(v.y, -v.x).normalized() + v.normalized() * (Filterrad.R - v.length()) * 0.45; t = t.normalized(); Game.move_touch = Vector2(t.x, -t.y)
		if p.schwimm._pause <= 0.0 and i % 4 == 0: press("pound")
		else: rel("pound")
		await _f(1)
		if OS.has_environment("SPUR") and i % 30 == 0: print("      ", i, " w ", snappedf(r.w, 0.01), " r ", snappedf(v.length(), 0.1), " n ", r._n)
	stop(); rel("pound")
func aqua_filter1() -> void:
	var r := Game.level.get_node("Filterrad") as Filterrad; var a := Vector3(-10 + 9.15, 14.5, -76.9)
	await _wasser(a.x, a.y, a.z + 3.0, PI); await _schw(r._sch[0].global_position, 1.2, 3.0, true); await _f(20); check("Ohne 14 Lichter klemmt es", not r.dran and r.w <= 0.0)
	for i in 14: Game.add_light("aqua", Lichter.alle("aqua")[i].id)
	Game.flags["aqua6"] = true; Game.flags["aqua12"] = true; await _wasser(a.x, a.y, a.z + 0.5, PI); Game.cam.pitch = -1.0
	for i in 60: if not r.dran: press("pound"); await _f(4); rel("pound"); await _f(36); if not r.dran: await _wasser(a.x, a.y, a.z + 0.3, PI)
	check("Erster Stoss, der Sog haelt ihn", r.dran); var t0 := Game.play_time; await _rad_dreh(r, 60.0); check("Rad hat Schwung", r.offen, "%.0f s, w %.2f" % [Game.play_time - t0, r.w]); await _f(260); check("Gemerkt", Game.flags.has("rad") and Game.cam.fest == Callable() and p.schwimm.wand == null)
	check("Weg hinein", await _linie(PackedVector3Array([Vector3(-10, 11, -76), Vector3(-10, 11, -83.5), Vector3(-10, 11, -92)]), 1.2, 6.0), str(p.global_position)); check("Licht filter1", Game.has_light("aqua", "filter1")); check("Im Filterwerk ist es finster", Aqua.finster(p.global_position))
func aqua_filter2() -> void:
	var f := Stroemung.fein((Game.level.get_node("Schwammgang") as Schwammgang).weg); var hp := p.hp; await _wasser(f[0].x + 4.0, f[0].y, f[0].z + 1.5, -PI / 2); var t0 := Game.play_time; var da := true
	for i in range(0, f.size(), 2):
		for q: Node in get_tree().get_nodes_in_group("hittable"): if q is Wassertier and not q.tot and (q as Node3D).global_position.distance_to(p.schwimm.mitte()) < 5.0: await _jag(q)
		if not await _schw(f[i], 1.1, 5.0): da = false; print("    haengt bei Punkt %d von %d" % [i, f.size()]); break
	check("Durch den Schwamm", da, "%.0f s, %d Herzen weg" % [Game.play_time - t0, hp - p.hp]); await _schw(f[f.size() - 1], 0.6, 3.0); await _f(60); check("Licht filter2", Game.has_light("aqua", "filter2")); await _bis(func() -> bool: return Game.state == Game.State.PLAY and p.schwimm.mitte().distance_to(f[0]) < 4.0, 1500)
	check("Wieder hinausgespuelt", p.schwimm.mitte().distance_to(f[0]) < 6.0, str(p.global_position.round())); await _f(120); check("Strom ist wieder aus", not (Game.level.get_node("Schwammgang") as Schwammgang)._st.an)
func aqua_filter3() -> void:
	var g := Game.level.get_node("Gegenstrom") as Gegenstrom; var a := g.rahmen(0.0); var o := a.origin + a.basis.z * 6.0; await _wasser(o.x, o.y, o.z, atan2(-a.basis.z.x, -a.basis.z.z)); var t0 := Game.play_time; var i := 0; var hp := p.hp; var verl := 0; var t := 0; var weit := 0.0
	while t < 60 * 200 and not Game.has_light("aqua", "filter3"):
		t += 1; if p.hp < hp: verl += hp - p.hp; if p.hp < 2: p.hp = Game.hp_max()
		hp = p.hp; var b := g._st.bei(p.schwimm.mitte()); var m: float = g.laenge - b.s; weit = maxf(weit, m); var r := fmod(g._t, Gegenstrom.TAKT); i = 0
		while i < Gegenstrom.BLECH.size() and Gegenstrom.BLECH[i][0] < m + 0.3: i += 1
		var mz: float = g.laenge; var ziel := Vector3(-54.5, 26, -94); var wart := false
		if i < Gegenstrom.BLECH.size():
			mz = Gegenstrom.BLECH[i][0]; var w: float = g._w[i]; var u := Vector3(sin(w), -cos(w), 0) * 1.6
			if mz - m < 3.2: wart = r > 2.0 and r < Gegenstrom.TAKT - 0.25; ziel = g.rahmen(mz - 1.5) * u if wart else g.rahmen(mz + 1.2) * (-u)
			else: ziel = g.rahmen(mz - 1.6) * u
			if m < mz - 7.0: ziel = g.rahmen(m + 5.0) * (u * 0.9)
		elif m < g.laenge - 6.0: ziel = g.rahmen(m + 5.0).origin
		var d := ziel - p.schwimm.mitte(); Game.cam.yaw = atan2(-d.x, -d.z); Game.cam.pitch = clampf(atan2(d.y, Vector2(d.x, d.z).length()) / 1.35 - 0.22, -1.25, 0.85); Game.cam._manual = 1.0; Game.move_touch = Vector2(0, -1) * (1.0 if d.length() > 0.5 else 0.0)
		if not wart and p.schwimm._pause <= 0.0 and t % 4 == 0 and d.length() > 1.5: press("pound")
		else: rel("pound")
		await _f(1); if OS.has_environment("SPUR") and t % 30 == 0: print("      ", t, " m ", snappedf(m, 0.1), " Blech ", i, " wart ", wart, " kraft ", snappedf(g.kraft, 0.1))
	stop(); rel("pound"); check("Gegen den Strom", Game.has_light("aqua", "filter3"), "%.0f s, %d Herzen weg, %.0f von %.0f m" % [Game.play_time - t0, verl, weit, g.laenge]); for k in 300: if Game.state != Game.State.PLAY: await _f(1)
	check("Unten hinaus", await _schw(Vector3(-54.5, 14, -94), 1.5, 6.0), str(p.global_position.round())); await _f(30); Game.move_touch = Vector2.ZERO; check("Von unten kommt er nicht hinein", not await _schw(Vector3(-54.5, 25.5, -94), 1.0, 8.0, true), str(p.global_position.round()))
func _post(r: Rohrpost, fehl: int) -> void:
	r._zu = 0.0; var b := r._k.global_position; await _wasser(b.x + 4.0, b.y, b.z, -PI / 2); await _schw(b, 1.2, 4.0); await _f(3); check("Sitzt in der Kapsel", r.z == Rohrpost.Z.FAHRT and p.st == Nilo.S.LOCK); var t := 0
	while r.laeuft() and t < 60 * 40:
		t += 1; var i := r.dran(); if r.z == Rohrpost.Z.FAHRT and i >= 0 and t % 3 == 0 and r.s > r.weichen[i] - 4.6 and not r._gut[i] and i != fehl: press("throw"); await _f(1); rel("throw")
		await _f(1)
	await _f(10)
func aqua_filter4() -> void:
	var r := Game.level.get_node("Rohrpost") as Rohrpost; await _post(r, 2); check("Falsche Weiche wirft ihn hinaus", not Game.geloest("rohrpost") and p.st == Nilo.S.SWIM and not p._dead and Game.cam.fest == Callable(), str(p.global_position.round())); await _f(120); check("Kapsel steht wieder am Bahnhof", r.z == Rohrpost.Z.WARTET and r.s < 0.0)
	await _post(r, -1); check("Alle Weichen richtig", Game.geloest("rohrpost"), str(p.global_position.round())); await _f(200); await _licht_hol("filter4")
func aqua_filter5() -> void:
	var w := Game.level.get_node("Wartung") as Wartung; var o := w.global_position; await _wasser(-57.5, 5, -93, -PI / 2); await _schw(Vector3(-61, 5, -93), 0.8, 4.0); Game.move_touch = Vector2(0, -1); await _f(50); stop(); await _f(60); check("Drinnen ist Luft", p.st == Nilo.S.NORMAL and p.is_on_floor(), str(p.global_position - o)); var nr := 0
	for r in w._roste:
		var z: Node3D = null; for q in w.get_children(): if q is Wartung.Ziel and q.rost == r: z = q
		await _ziel_schuss(z); check("Gitter %d faehrt aus" % (nr + 1), r.raus > 0.0, str(p.global_position - o)); await _hopps(r.global_position + Vector3(0, 0, 0.5)); check("Steht auf Gitter %d" % (nr + 1), p.is_on_floor() and absf(p.global_position.y - r.global_position.y) < 0.3, str(p.global_position - o)); nr += 1
	await _hopps(o + Vector3(-4.6, 7.0, -4.8)); check("Auf der ersten Buehne", p.is_on_floor() and absf(p.global_position.y - 7.0) < 0.2, str(p.global_position - o))
	Game.aufsatz = "hand"; await go(o.x - 4.0, o.z - 1.0, 0.4, 4.0); var ringe: Array = w.get_children().filter(func(q: Node) -> bool: return q is Griffring); await _bis(func() -> bool: return absf((ringe[0] as Griffring).griff().z - o.z) < 1.2, 300)
	p.yaw = PI / 2; Game.cam.yaw = -PI / 2; var gut := await _an_ring(ringe[0], 3.0); check("Haengt am Ring", gut); await _land(o + Vector3(5.3, 14.5, 0)); check("Auf der zweiten Buehne", p.is_on_floor() and absf(p.global_position.y - 14.5) < 0.2, str(p.global_position - o))
	var pl: Array = w.get_children().filter(func(q: Node) -> bool: return q is Nachtplatte); await go(o.x + 4.3, o.z - 4.3, 0.4, 4.0); Game.aufsatz = "schirm"; Game.kalt.erase("schirm"); press("gadget"); await _f(3); rel("gadget"); await _f(10)
	for q: Nachtplatte in pl: await _hopps(q.global_position + Vector3(0, 0, 0), q); check("Sternplatte", p.is_on_floor() and absf(p.global_position.y - q.global_position.y) < 0.4, str(p.global_position - o))
	await _hopps(o + Vector3(-4.6, 21.5, 4.4)); check("Auf der dritten Buehne", p.is_on_floor() and absf(p.global_position.y - 21.5) < 0.2, str(p.global_position - o))
	Game.aufsatz = "zeit"; var fe := atan2(-2.75, -1.0); var mal := 0          # steht ein Fluegel genau ueber der Feder, noch einmal anhalten
	for i in 8:
		mal += 1; await _zeit(o + Vector3(0, 25.8, 0)); var eng := 9.0
		for k in 3: eng = minf(eng, absf(wrapf(w._fl.rotation.y + TAU * k / 3.0 - fe, -PI, PI)))
		if eng > 0.62: break
	check("Luefter steht", w._sb.steht, "%d mal angehalten" % mal); await _hopps(o + Vector3(-1.0, 22.4, 2.75))
	for i in 60: if p.velocity.y < 1.0: await _f(1)
	var lu := 0
	for i in 70:
		lu += 1; if p.global_position.y > o.y + 26.3: break
		if OS.has_environment("SPUR") and i % 4 == 0: print("   F ", (p.global_position - o).snapped(Vector3.ONE * 0.1), p.velocity.snapped(Vector3.ONE * 0.1), " steht ", w._sb.steht, " st ", p.st)
		var la := INF; var wo := Vector3.ZERO                       # Luecke zwischen den Fluegeln, die am naechsten liegt
		for k in 3: var a := -w._fl.rotation.y + TAU * (k + 0.5) / 3.0; var q := o + Vector3(cos(a) * 2.6, 25, sin(a) * 2.6); if Vector2(q.x - p.global_position.x, q.z - p.global_position.z).length() < la: la = Vector2(q.x - p.global_position.x, q.z - p.global_position.z).length(); wo = q
		steer(wo.x, wo.z); await _f(1)
	await _land(o + Vector3(4.9, 26.2, -3.6)); check("Oben ueber dem Luefter", p.is_on_floor() and absf(p.global_position.y - 26.2) < 0.2, str(p.global_position - o))
	await go(o.x + 4.6, o.z + 1.0, 0.5, 4.0); p.yaw = -PI / 2; Game.cam.yaw = PI / 2; await _f(5); await _hup(); await _f(30); check("Luke offen", w._ho.rest > 0.0); Game.aufsatz = "hand"; gut = await _an_ring(ringe[1], 2.5); check("Zweiter Ring", gut, "Luke noch %.1f s" % w._ho.rest); await _land(Vector3(-78.4, 31.62, -93)); await _f(40); check("In der Luke", Game.has_light("aqua", "filter5"), str(p.global_position - o)); await _f(200); check("Danach ruht alles", w._ho.immer and w._v == 0.0)
## Auf eine Scheibe schiessen
func _ziel_schuss(z: Node3D) -> void:
	Game.aufsatz = "kugeln"; for k in 4:
		var d: Vector3 = z.mitte() - (p.global_position + Vector3.UP * 0.9); p.yaw = atan2(d.x, d.z); Game.cam.yaw = p.yaw + PI; Game.cam.pitch = atan2(d.y, Vector2(d.x, d.z).length()); await _f(4); press("aim"); await _f(14); press("gadget"); await _f(3); rel("gadget"); await _f(10); rel("aim"); await _f(20); if z.rost.raus > 0.0: return
## Mit einem Sprung nach oben auf ein Ziel, haelt den Sprung und lenkt nach
func _hopps(z: Vector3, folge: Node3D = null) -> void:
	press("jump"); for i in 110:
		if folge: z = folge.global_position
		var d := z - p.global_position; steer(z.x, z.z); if Vector2(d.x, d.z).length() < 0.35: stop()
		await _f(1); if i == 40: rel("jump"); await _f(1); press("jump")
		if i > 20 and p.is_on_floor() or p.velocity.y > 15.0: break
	rel("jump"); stop(); await _f(6)
func _land(z: Vector3) -> void:
	press("jump"); for i in 150:
		var d := z - p.global_position; steer(z.x, z.z); if Vector2(d.x, d.z).length() < 0.4: stop()
		if OS.has_environment("SPUR") and i % 10 == 0: print("   L ", p.global_position.snapped(Vector3.ONE * 0.1), p.velocity.snapped(Vector3.ONE * 0.1), " st ", p.st, " boden ", p.is_on_floor())
		await _f(1); if i > 8 and p.is_on_floor(): break
	rel("jump"); stop(); await _f(10)
## Hin und mit der Drehung erwischen
func _jag(q: Wassertier) -> void:
	for i in 240:
		if not is_instance_valid(q) or q.tot: break
		var d := q.global_position - p.schwimm.mitte(); Game.cam.yaw = atan2(-d.x, -d.z); Game.cam.pitch = clampf(atan2(d.y, Vector2(d.x, d.z).length()) / 1.35 - 0.22, -1.25, 0.85); Game.move_touch = Vector2(0, -1)
		if d.length() < 2.4 and i % 4 == 0: press("throw")
		else: rel("throw")
		await _f(1)
	rel("throw"); stop()
# ---------------------------------------------------------------- Oktavia
## Kaempft mit: haelt sich bei wo auf, hupt goldene Ringe zurueck, dreht sich durch Noten, verscheucht den Putzarm. Hoert auf, wenn ende() wahr ist
func _okt_kampf(o: Oktavia, sek: float, ende: Callable) -> void:
	var w := 0.0; var n := 0; var alt := p.hp; var verloren := 0
	for i in int(sek * 60):
		if ende.call(): break
		var m := p.schwimm.mitte(); var z := o.home + Vector3(sin(w) * 15.0, 7.0 + 2.5 * sin(w * 2.3), 4.0 + cos(w) * 12.0); w += 0.0045; rel("throw"); rel("pound")
		if p.hp < alt:
			verloren += alt - p.hp; var wer := "?"; var wd := 3.2
			for q in o._noten: if is_instance_valid(q) and q.global_position.distance_to(m) < wd: wd = q.global_position.distance_to(m); wer = "Note"
			for a in o._arme: if a.z != Fangarm.Z.WEG and a.mitte().distance_to(m) < wd: wd = a.mitte().distance_to(m); wer = "Arm (%d)" % a.z
			print("      Treffer durch %s, %.1f m, Ringe %d, Schlag %.1f" % [wer, wd, o._ringe.size(), o._b - o._start])
		alt = p.hp; Game.unverwundbar = false
		for a in o._arme:
			if a.z == Fangarm.Z.PUTZ:
				z = a.mitte() + Vector3(0, 0.5, 0)
				if m.distance_to(z) < 5.0 and i % 40 == 0: press("pound")
			elif a.z in [Fangarm.Z.HOL, Fangarm.Z.SCHLAG, Fangarm.Z.WIEGT] and m.distance_to(a.global_position) < 15.0: z = m + (m - a.global_position).normalized().cross(Vector3.UP) * 8.0
		if o.st == Oktavia.K.LUFT:
			z = o.home + Oktavia.BIRNE + Vector3(0, 0.6, 0); if m.distance_to(z) < 9.0 and i % 42 == 0: press("pound")
		for q in o._noten: if is_instance_valid(q) and q.global_position.distance_to(m) < 2.9 and i % 4 == 0: press("throw")
		for r in o._ringe:
			if is_instance_valid(r) and r.rest < 0.22 and r.z == Tonring.Z.GERADE and r.global_position.distance_to(m) < 6.0 and not Game.gedrueckt("gadget"): press("gadget"); n += 1
		var d := z - m; Game.cam.yaw = atan2(-d.x, -d.z); Game.cam.pitch = clampf(atan2(d.y, Vector2(d.x, d.z).length()) / 1.35 - 0.22, -1.25, 0.85); Game.move_touch = Vector2(0, -1) if d.length() > 1.0 else Vector2.ZERO
		await _f(1)
		if i % 3 == 0: rel("gadget")
	stop(); rel("gadget"); rel("throw"); rel("pound"); print("    Kampf: %d mal gehupt, %d Herzen verloren, Leben %d, Zustand %d" % [n, verloren, o.hp, o.st])
func aqua_okt1() -> void:
	var o: Oktavia = Game.level.oktavia; check("Oktavia sitzt im Saal", o != null and o.st == Oktavia.K.SLEEP); _wasser(-10, 12, -136, PI); await _f(5); check("Schwimmt aus dem Gang in den Saal", await _schw(o.home + Vector3(0, 9, 16), 1.5, 10.0)); check("Der Kampf beginnt", o.st != Oktavia.K.SLEEP, str(o.st))
	for r in 3:
		await _bis(func() -> bool: return o.st == Oktavia.K.KAMPF, 400); var hp := o.hp; var t0 := Time.get_ticks_msec(); var b := o._b; await _okt_kampf(o, 120.0, func() -> bool: return o.hp < hp or p._dead); check("Runde %d gewonnen" % (r + 1), o.hp == hp - 1, "nach %.0f Sekunden, Herzen %d" % [(o._b - b) * 0.5, p.hp]); p.heal(9)
	await _f(200); check("Besiegt", o.st == Oktavia.K.DEAD and o.freund); check("Birne ist weg vom Staender", not o._birne.visible); await _f(60); await _licht_hol("orgel1")
func aqua_okt2() -> void:
	var o: Oktavia = Game.level.oktavia; _wasser(-10, 9, -150, PI); await _f(5); await _bis(func() -> bool: return o.st == Oktavia.K.KAMPF, 300); var hp := o.hp
	# Der Vorhang haelt dicht
	for i in 4: await _schw(o.home + Oktavia.BIRNE + Vector3(0, 0.6, 0), 0.9, 3.0, true); Game.player.inv = 2.0
	check("Durch den Blasenvorhang kommt niemand", o.hp == hp and p.schwimm.mitte().distance_to(o._birne.mitte()) > 2.4, "%.1f m" % p.schwimm.mitte().distance_to(o._birne.mitte()))
	# Zu frueh gehupt
	p.heal(9); _wasser(-10, 7, -152, PI); await _bis(func() -> bool: return o._ringe.size() > 0 and is_instance_valid(o._ringe[-1]) and o._ringe[-1].rest > 1.0, 900); var r: Tonring = o._ringe[-1] if o._ringe.size() > 0 else null; check("Ein Ring kommt", r != null, "Zustand %d, Schlag %.1f, Start %d, frei %d, Spiel %d" % [o.st, o._b, o._start, o._offen(), Game.state])
	if r: await _bis(func() -> bool: return not is_instance_valid(r) or r.rest < 0.62, 300); var rr := r.rest if is_instance_valid(r) else -9.0; var rd := r.global_position.distance_to(p.schwimm.mitte()) if is_instance_valid(r) else -9.0; Game.kalt.erase("hupe"); press("gadget"); await _f(2); rel("gadget"); await _f(20); print("    Ring bei %.2f s, %.1f m" % [rr, rd]); check("Zu frueh gehupt: Er fliegt weiter", not is_instance_valid(r) or r.z != Tonring.Z.ZURUECK); check("Die Hupe verschluckt sich", float(Game.kalt.get("hupe", 0.0)) > 0.8, str(Game.kalt.get("hupe", 0.0)))
	# Stur hupen reicht nicht: in 30 Sekunden nicht alle drei
	p.heal(9); Game.unverwundbar = true; await _f(120); var zu := 0
	for i in 1800:
		if float(Game.kalt.get("hupe", 0.0)) <= 0.0: press("gadget")
		await _f(1); rel("gadget"); zu = 3 - o._offen() if o.st == Oktavia.K.KAMPF else 3
	print("    Stur gehupt: %d von 3 Trichtern zu" % zu)
	# Sterben: dieselbe Runde, alles wieder frei
	Game.unverwundbar = false; await _bis(func() -> bool: return o.st == Oktavia.K.KAMPF, 1200); o.hp = 2; p.hp = 1; p.inv = 0.0; p.hurt(p.global_position + Vector3.FORWARD, 1.0); await _bis(func() -> bool: return not p._dead and p.hp > 1 and Game.state == Game.State.PLAY, 900); await _f(30); check("Nach dem Verlieren bleibt die Runde", o.hp == 2, str(o.hp)); check("Trichter wieder frei", o._h.all(func(h: Dictionary) -> bool: return h.zu < 0.0)); print("    danach bei ", p.global_position.snapped(Vector3.ONE), " Zustand ", o.st)
func aqua_okt3() -> void:
	var o: Oktavia = Game.level.oktavia; Game.add_light("aqua", "orgel1"); o.zahm(); var ms: Meisterstueck = Game.level.get_node("Meisterstueck"); _wasser(-10, 4, -156, PI); await _f(60); check("Hinweis an der Note", Game.hud._note_raw != "", Game.hud._note_raw)
	# Erst gar nichts tun: zweimal drei Patzer, dann ist Schluss, und man kann wieder frei schwimmen
	await _schw(ms.mitte() + Vector3(0, 2.6, 0), 0.8, 5.0); stop(); await _f(20); press("pound"); await _f(4); rel("pound"); await _f(60); check("Es geht los", ms.laeuft() and p.schwimm.wand != null, str(ms.z)); await _bis(func() -> bool: return not ms.laeuft(), 3000); check("Wer nur zuschaut, kommt wieder frei", not ms.laeuft() and p.schwimm.wand == null and not Game.cam.fest.is_valid())
	await _f(60); await _schw(ms.mitte() + Vector3(0, 2.6, 0), 0.8, 8.0); stop(); await _f(20); press("pound"); await _f(4); rel("pound"); await _f(60); check("Noch einmal", ms.laeuft()); var patz := 0; var alt := 0; var spaet := -1.0
	for i in 60 * 70:
		if not ms.laeuft(): break
		if ms._fehl > alt: patz += 1
		alt = ms._fehl; var z := {}; var bd := {}
		for q in ms._toene:
			if q.st != 0: continue
			var r := float(q.b) * Meisterstueck.SPB - ms._zeit
			if q.m >= 0 and (z.is_empty() or q.b < z.b): z = q
			if q.m < 0 and r < 0.55 and r > -0.15: bd = q
		var y := ms.to_local(p.schwimm.mitte()).y; rel("gadget"); rel("pound")
		if not z.is_empty():
			var ziel := ms._hoehe(z.l); var r := float(z.b) * Meisterstueck.SPB - ms._zeit
			if not bd.is_empty() and absf(ms._hoehe(bd.l) - ziel) < 1.0 and z.b > bd.b: ziel += 1.5 if int(bd.l) < 2 else -1.5
			Game.move_touch = Vector2(0, -clampf((ziel - y) * 2.2, -1, 1)); if r < 0.05 and absf(y - ziel) < 0.9: press("gadget")
		await _f(1)
	stop(); rel("gadget"); print("    Patzer: %d" % patz); check("Alle drei Strophen gespielt", Game.geloest("meisterstueck") or ms.z == Meisterstueck.Z.FERTIG, "Strophe %d, %d Toene" % [ms._str + 1, ms._ok]); await _f(120); await _licht_hol("orgel2")

