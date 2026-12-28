extends Node
## Spielt das Level mit echten Eingaben. Teile: werte | weg1 | weg2 | boss   (Aufruf ueber tools/test.sh)
var p: Nilo
var l: Level
var ok := 0
var bad := 0

func _ready() -> void:
	RenderingServer.render_loop_enabled = false      # nur Logik, kein Bild; braucht --fixed-fps
	seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 1)
	l = (load("res://scenes/level_01.tscn") as PackedScene).instantiate(); add_child(l); p = l.player
	var part := OS.get_cmdline_user_args()[0]
	if part.begins_with("weg"): for g in get_tree().get_nodes_in_group("hittable"): if g is Grummel: g.queue_free()
	await _f(30); await call(part); print("ERGEBNIS %s ok=%d fehler=%d zeit=%.1fs" % [part, ok, bad, Game.play_time]); get_tree().quit(1 if bad else 0)
func _f(n: int) -> void: for i in n: await get_tree().physics_frame
func check(n: String, c: bool, info := "") -> void:
	info += "  [%.1fs]" % (Time.get_ticks_msec() / 1000.0)
	if c: ok += 1
	else: bad += 1
	print(("  ok     " if c else "  FEHLER ") + n + "  " + info)
func steer(x: float, z: float, k := 1.0) -> float:
	var d := Vector3(x - p.global_position.x, 0, z - p.global_position.z); var v := Basis(Vector3.UP, -Game.cam.yaw) * d.normalized() * k; Game.move_touch = Vector2(v.x, v.z); return d.length()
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
func leap(x: float, z: float, hover := false, funke := false) -> bool:
	press("jump"); var re := false; var th := false; await _f(2)
	for i in 240:
		var d := steer(x, z); if d < 0.9: steer(x, z, d * 0.5)
		if d < 0.35: stop()
		if funke and not th and p.velocity.y < 1.0: th = true; press("throw"); await _f(1); rel("throw")
		if hover and not re and p.velocity.y < -0.5 and d > 1.0: re = true; rel("jump"); await _f(1); press("jump")
		if hover and re and d < 0.6: rel("jump")
		await _f(1); if p.is_on_floor() and i > 6: break
	rel("jump"); stop(); await _f(4)
	if p._dead or not p.is_on_floor() or Vector2(p.global_position.x - x, p.global_position.z - z).length() >= 1.9: print("    Sprung nach (%.1f, %.1f) endet bei %s" % [x, z, p.global_position.snapped(Vector3.ONE * 0.1)])
	return Vector2(p.global_position.x - x, p.global_position.z - z).length() < 1.9 and not p._dead and p.is_on_floor()

func _rise(hold := 60) -> float:
	var y0 := p.global_position.y; var m := y0; press("jump")
	for i in 90:
		if i == hold: rel("jump")
		await _f(1); m = maxf(m, p.global_position.y)
		if i > 5 and p.is_on_floor(): break
	rel("jump"); return m - y0
func werte() -> void:
	await put(0, 1.9, 11.5); var h := await _rise(); check("Sprunghoehe 1", absf(h - 2.4) < 0.25, "%.2f m" % h); await _f(30)
	h = await _rise(3); check("Kurzer Tipp springt flacher", h < 1.5, "%.2f m" % h); await _f(30)
	var hs: Array = []; await put(-8, 1.9, 6.5)
	for k in 3:
		press("jump"); var y0 := p.global_position.y; var m := y0
		for i in 120: steer(p.global_position.x + 4, 6.5 + sin(p.global_position.x) * 0.0); await _f(1); m = maxf(m, p.global_position.y); if i > 5 and p.is_on_floor(): break
		rel("jump"); hs.append(m - y0); await _f(2)
	stop(); check("Dreifachsprung steigert sich", hs[1] > hs[0] + 0.4 and hs[2] > hs[1] + 0.8, str(hs.map(func(v: float) -> String: return "%.2f" % v)))
	await put(0, 1.9, 11.5); p.global_position.y += 0.9; p.velocity.y = -6; p.reset_physics_interpolation(); await _f(4); press("jump"); await _f(1); rel("jump"); var j := false
	for i in 12: await _f(1); j = j or p.velocity.y > 3
	check("Sprungpuffer vor der Landung", j)
	await put(0, 12, 60); p._coy = 0.0; press("jump"); await _f(20); var vy := p.velocity.y; check("Schweben bremst den Fall", vy > -1.0, "vy=%.1f" % vy); rel("jump")
	await put(-1, 1.9, 9); press("jump"); await _f(22); press("throw"); await _f(1); rel("throw"); var top := p.global_position.y; var got := false
	for i in 80: Game.move_touch = Vector2(0, -1); await _f(1); top = maxf(top, p.global_position.y); got = got or not p.funke.bounce_ready
	rel("jump"); stop(); check("Funke als Trittstein", got and top - 1.7 > 3.6, "Hoehe %.2f m" % (top - 1.7)); await _f(40)
	await put(0, 1.9, 11.5); press("jump"); await _f(12); rel("jump"); press("pound"); await _f(1); rel("pound"); var pl := false
	for i in 50: await _f(1); pl = pl or p.st == Nilo.S.POUND_LAND
	check("Stampfer landet", pl); await _f(30); p.inv = 0; p.hurt(p.global_position + Vector3.FORWARD); check("Treffer kostet Energie", p.hp == 2); await _f(80)
	await put(0, 3, 40); await _f(140); check("Sturz ins Meer setzt zurueck", p.global_position.y > 1.0 and not p._dead, str(p.global_position.round()))
	var t := Game.hud.pad; t.visible = true; await _f(2); var vis := Game.hud.root.get_viewport_rect()
	check("Touch-Tasten liegen im Bild", t.size.x > 600 and ["jump", "throw", "pound"].all(func(b: String) -> bool: return vis.grow(-t._btn[b].r).has_point(t._pos(b))), str(t.size)); var e := InputEventScreenTouch.new(); e.index = 3; e.pressed = true; e.position = t._pos("jump"); t._input(e); check("Touch-Sprungknopf", Input.is_action_pressed("jump")); e.pressed = false; t._input(e); check("Touch loslassen", not Input.is_action_pressed("jump"))
	e.index = 4; e.pressed = true; e.position = Vector2(300, 500); t._input(e); var g := InputEventScreenDrag.new(); g.index = 4; g.position = Vector2(300, 400); t._input(g); check("Touch-Stick", Game.move_touch.y < -0.9, str(Game.move_touch)); t.release_all(); check("Stick loslassen", Game.move_touch == Vector2.ZERO)

	# Energie alle: Feder laeuft ab, Funke zieht ihn an der letzten Laterne wieder auf
	await put(0, 1.9, 6.0); p.hp = 1; p.inv = 0; p.hurt(p.global_position + Vector3.FORWARD); await _f(100); check("Feder laeuft ab", p._dead and p._anim == "rundown" and l.look.env.adjustment_saturation < 0.5, "%s %.2f" % [p._anim, l.look.env.adjustment_saturation]); await _f(300)
	check("Funke zieht Nilo wieder auf", p.hp == 3 and not p._dead and p.st == Nilo.S.NORMAL and p.glow_k > 0.99 and absf(l.look.env.adjustment_saturation - 0.98) < 0.01 and Game.cam.near_k < 0.01 and Game.hud._black.modulate.a < 0.01 and Engine.time_scale == 1.0 and p.global_position.distance_to(p.checkpoint) < 1.5, "hp %d glow %.2f nah %.2f" % [p.hp, p.glow_k, Game.cam.near_k])
	p.hp = 1; p.teleport(Vector3(0, 3, 40), PI); await _f(420); check("Ertrinken mit letzter Energie", p.hp == 3 and not p._dead and p.global_position.y > 1.0 and Game.hud._black.modulate.a < 0.01)
	Game.device = "key"; check("Schildtexte je Eingabegeraet", Game.tx("a|Drück {throw}.") == "Drück die linke Maustaste."); Game.device = "touch"

func leg(n: String, r: bool) -> void: check(n, r, "bei %s" % p.global_position.snapped(Vector3.ONE * 0.1))
## Wandsprung und Schweben im Wechsel an einer einzelnen Wand: das darf nicht endlos nach oben fuehren
func wand() -> void:
	var b := StaticBody3D.new(); Ent.box(b, Vector3(20, 80, 1)); l.add_child(b); b.global_position = Vector3(0, 40, 14.5); p.inv = 9999; await put(0, 1.9, 12.5, 0.0); var y0 := p.global_position.y; var top := y0; press("jump"); var n := 0
	for i in 60 * 14:
		steer(p.global_position.x, 30.0); await _f(1); top = maxf(top, p.global_position.y)
		if p.st == Nilo.S.WALL: rel("jump"); await _f(1); press("jump"); n += 1; await _f(2)
		elif not p.is_on_floor() and p.velocity.y < 0.4 and not p._hovering and p._hover > 0.0: rel("jump"); await _f(1); press("jump"); await _f(1)
	rel("jump"); stop(); check("Eine Wand allein fuehrt nicht endlos hoch", top - y0 < 7.0 and n > 0, "%.1f m nach %d Wandspruengen" % [top - y0, n]); b.queue_free()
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
	p.inv = 9999; await put(0.3, 2.0, 10.5); leg("Strand queren", await go(0.5, -7.6)); leg("Bauklotz 1", await leap(0.2, -12.4)); leg("Bauklotz 2", await leap(-0.6, -16.2)); leg("Wiese", await leap(-0.8, -20.6))
	await go(-0.5, -28, 0.8); await go(2.4, -31.6, 0.6); leg("Klotz am Huegel", await leap(1.3, -34.6)); leg("Huegel", await climb()); await go(-9.0, -38.2, 0.4); await _f(10); check("Sache 1 eingesammelt", Game.items[0]); await go(-2.5, -35, 0.6); await go(3, -32, 0.8); await go(12, -34, 0.8); await go(15.4, -39.3, 0.5); var mp := l.find_child("Plattform1") as MovingPlatform
	for i in 900: await _f(1); if mp.position.distance_to(mp._o) < 0.4 and mp._t / mp.period * 2.0 - floor(mp._t / mp.period * 2.0 / 2) * 2 < 0.5: break
	leg("Auf die Plattform", await leap(mp.position.x, mp.position.z))
	for i in 900: steer(mp.position.x, mp.position.z, 0.2) if Vector2(mp.position.x - p.global_position.x, mp.position.z - p.global_position.z).length() > 0.5 else stop(); await _f(1); if mp.position.distance_to(mp._o + mp.travel) < 0.3: break
	leg("Muehleninsel", await leap(32.0, -45.2))
func weg3() -> void:
	p.inv = 9999; await put(33, 6.4, -47.5)
	await go(38, -54, 0.8); await go(42.5, -57.3, 0.6); var y := p.global_position.y; press("jump"); await _f(3); var fly := false
	for i in 160:
		if p.velocity.y > 15: fly = true
		steer(50.4 if fly else 44.2, -65.4 if fly else -57.0); await _f(1); if i > 60 and p.is_on_floor(): break
	rel("jump"); check("Feder hebt auf die Nadel", p.global_position.y > y + 4 and not p._dead, "bei %s" % p.global_position.round()); await go(50.0, -65.6, 0.5); leg("Garnrolle", await leap(50.9, -67.7)); leg("Klotz mit Sache 2", await leap(53.2, -67.2)); await _f(15); check("Sache 2 eingesammelt", Game.items[1])
func weg2() -> void:
	p.inv = 9999; await put(48.6, 12.4, -67.6, 2.4 + PI); leg("Bleistift betreten", await go(47.2, -69.4, 0.5)); leg("Bleistift queren", await go(36.0, -80.8, 0.7)); await go(27, -84.5, 0.7); await go(19.4, -86, 0.5); await go(19.4, -82.4, 0.4)
	press("jump"); await _f(2); var side := -1.0; var n := 0
	for i in 420:
		Game.move_touch = Vector2.ZERO; steer(p.global_position.x + side * 3, -81.6)
		if p.st == Nilo.S.WALL: rel("jump"); await _f(2); press("jump"); await _f(1); side = -side; n += 1; await _f(10)
		if p.global_position.y > 16.7: break
		await _f(1)
	for i in 80: steer(16.0, -81.6); await _f(1)
	rel("jump"); stop(); check("Wandsprung-Schacht", Game.items[2], "%d Wandspruenge, bei %s" % [n, p.global_position.snapped(Vector3.ONE * 0.1)]); await put(12, 10.6, -89); await go(10.4, -91.2, 0.4); p.yaw = atan2(-2.2, -0.2); press("throw"); await _f(1); rel("throw"); await _f(140)
	check("Klingel laesst Bruecke erscheinen", (l.get_node("Klingel") as DeskBell).used); await go(6.4, -92.6, 0.5)
	for i in 6: var b := l.find_child("Bruecke%d" % i) as Node3D; leg("Bruecke %d" % i, await leap(b.position.x, b.position.z))
	leg("Knopfinsel", await leap(-20.4, -95.2)); await go(-25.5, -94.2, 0.6); await go(-29.0, -95.5, 0.5); await _f(10); check("Sache 4 eingesammelt", Game.items[3]); await go(-23.4, -99.0, 0.6); await go(-23.0, -99.7, 0.4)
	for i in 6:
		var b := l.find_child("Taktknopf%d" % i) as ButtonPlatform
		for k in 400: await _f(1); if fmod(l.beat_time + (0.0 if i % 2 == 0 else 2.4), 4.8) < 0.25 or (i > 0 and fmod(l.beat_time + (0.0 if i % 2 == 0 else 2.4), 4.8) > 4.35): break
		print("    Start ", p.global_position.snapped(Vector3.ONE * 0.1), " Takt %.2f" % fmod(l.beat_time, 4.8), " Ziel ", b.position.snapped(Vector3.ONE * 0.1), " tot ", p._dead)
		leg("Taktknopf %d" % i, await leap(b.position.x, b.position.z))
	for k in 5: await _f(1)
	leg("Turminsel", await leap(-10.2, -124.0, true))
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
	var sc := load("res://scenes/level_01.tscn") as PackedScene; var fresh := look(); l.make_lift(); l.fast = false; await put(-4, 16, -137.6)
	for i in 60 * 150:
		await _f(1); if l.ended and i % 30 == 0: break
	await _f(60 * 12); var b := Game.hud._end.find_children("*", "Button", true, false).size(); check("Finale laeuft durch", l.ended); check("Genau eine Schlusskarte", b >= 1 and Game.hud._end.find_children("*", "Label", true, false).filter(func(x: Label) -> bool: return x.text.begins_with("Fortsetzung")).size() == 1, "%d Knoepfe" % b)
	check("Es ist Nacht geworden", look() != fresh, str(look())); l.free(); await _f(5); Game.reset_run(); l = sc.instantiate(); add_child(l); p = l.player; await _f(10); check("Neustart bei Tageslicht", look() == fresh, "%s statt %s" % [look(), fresh])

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
	Game.pad_pick = ""; Game.pick_pad(); Game._joy_changed(2, false); await frames(3); check("Trennen pausiert mit Hinweis", get_tree().paused and Game.hud._lost.visible and Game.device == "key"); Game.hud.toggle_pause()
	key(KEY_W, true); key(KEY_W, false); await frames(3); check("Tastatur schaltet zurueck", Game.tx("a|Drück {throw}.") == "Drück die linke Maustaste.")
