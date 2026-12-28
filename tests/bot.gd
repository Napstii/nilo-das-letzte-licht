extends Node
## Spielt das Level mit echten Eingaben. Teile: werte | weg1 | weg2 | boss   (Aufruf ueber tools/test.sh)
var p: Nilo
var l: Level
var ok := 0
var bad := 0

func _ready() -> void:
	l = (load("res://scenes/level_01.tscn") as PackedScene).instantiate(); add_child(l); p = l.player
	await _f(30); var part := OS.get_cmdline_user_args()[0]; await call(part); print("ERGEBNIS %s ok=%d fehler=%d zeit=%.1fs" % [part, ok, bad, Game.play_time]); get_tree().quit(1 if bad else 0)
func _f(n: int) -> void: for i in n: await get_tree().physics_frame
func check(n: String, c: bool, info := "") -> void:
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
	rel("jump"); stop(); await _f(4); return Vector2(p.global_position.x - x, p.global_position.z - z).length() < 1.9 and not p._dead and p.is_on_floor()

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
	await put(-1, 1.9, 9); p.velocity.y = 9; press("throw"); await _f(1); rel("throw"); var top := p.global_position.y; var got := false
	for i in 80: Game.move_touch = Vector2(0, -1); await _f(1); top = maxf(top, p.global_position.y); got = got or not p.funke.bounce_ready
	stop(); check("Funke als Trittstein", got and top - 1.7 > 3.6, "Hoehe %.2f m" % (top - 1.7)); await _f(40)
	await put(0, 1.9, 11.5); press("jump"); await _f(12); rel("jump"); press("pound"); await _f(1); rel("pound"); var pl := false
	for i in 50: await _f(1); pl = pl or p.st == Nilo.S.POUND_LAND
	check("Stampfer landet", pl); await _f(30); p.inv = 0; p.hurt(p.global_position + Vector3.FORWARD); check("Treffer kostet Energie", p.hp == 2); await _f(80)
	await put(0, 3, 40); await _f(140); check("Sturz ins Meer setzt zurueck", p.global_position.y > 1.0 and not p._dead, str(p.global_position.round()))
	var t := TouchPad.new(); l.add_child(t); t.visible = true; t.size = Vector2(1600, 720); await _f(2); var e := InputEventScreenTouch.new(); e.index = 3; e.pressed = true; e.position = t._pos("jump"); t._input(e); check("Touch-Sprungknopf", Input.is_action_pressed("jump")); e.pressed = false; t._input(e); check("Touch loslassen", not Input.is_action_pressed("jump"))
	e.index = 4; e.pressed = true; e.position = Vector2(300, 500); t._input(e); var g := InputEventScreenDrag.new(); g.index = 4; g.position = Vector2(300, 400); t._input(g); check("Touch-Stick", Game.move_touch.y < -0.9, str(Game.move_touch)); t.release_all(); check("Stick loslassen", Game.move_touch == Vector2.ZERO)

func leg(n: String, r: bool) -> void: check(n, r, "bei %s" % p.global_position.snapped(Vector3.ONE * 0.1))
func weg1() -> void:
	p.inv = 9999; await put(0.3, 2.0, 10.5); leg("Strand queren", await go(0.5, -7.6)); leg("Bauklotz 1", await leap(0.2, -12.4)); leg("Bauklotz 2", await leap(-0.6, -16.2)); leg("Wiese", await leap(-0.8, -20.6))
	await go(-0.5, -28, 0.8); await go(-1.4, -31.6, 0.6); leg("Klotz am Huegel", await leap(-2.4, -34.2)); leg("Huegel", await leap(-6.2, -36.0, true)); await go(-9.0, -38.2, 0.4); await _f(10); check("Sache 1 eingesammelt", Game.items[0]); await go(-3.2, -34.6, 0.6); await go(2, -31, 0.8); await go(12, -34, 0.8); await go(18.0, -36.2, 0.6); var mp := l.find_child("Plattform1") as MovingPlatform
	for i in 900: await _f(1); if mp.position.distance_to(mp._o) < 0.4 and mp._t / mp.period * 2.0 - floor(mp._t / mp.period * 2.0 / 2) * 2 < 0.5: break
	leg("Auf die Plattform", await leap(mp.position.x, mp.position.z))
	for i in 900: steer(mp.position.x, mp.position.z, 0.2) if Vector2(mp.position.x - p.global_position.x, mp.position.z - p.global_position.z).length() > 0.5 else stop(); await _f(1); if mp.position.distance_to(mp._o + mp.travel) < 0.3: break
	leg("Muehleninsel", await leap(31.5, -47.0)); await go(38, -54, 0.8); await go(42.5, -57.3, 0.6); var y := p.global_position.y; press("jump"); await _f(3)
	for i in 130: steer(44.2, -57.0) if p.velocity.y < 12 else steer(50.4, -65.4); await _f(1); if i > 60 and p.is_on_floor(): break
	rel("jump"); check("Feder hebt auf die Nadel", p.global_position.y > y + 4 and not p._dead, "bei %s" % p.global_position.round()); await go(50.0, -65.6, 0.5); leg("Garnrolle", await leap(50.9, -67.7)); leg("Klotz mit Sache 2", await leap(53.2, -67.2)); await _f(15); check("Sache 2 eingesammelt", Game.items[1])
func weg2() -> void:
	p.inv = 9999; await put(48.6, 12.4, -67.6, 2.4 + PI); leg("Bleistift betreten", await go(47.2, -69.4, 0.5)); leg("Bleistift queren", await go(36.0, -80.8, 0.7)); await go(27, -84.5, 0.7); await go(19.4, -86, 0.5); await go(19.4, -82.4, 0.4)
	press("jump"); await _f(2); var side := 1.0; var n := 0
	for i in 420:
		Game.move_touch = Vector2.ZERO; steer(p.global_position.x + side * 3, -81.6)
		if p.st == Nilo.S.WALL: rel("jump"); await _f(2); press("jump"); await _f(1); side = -side; n += 1; await _f(10)
		if p.global_position.y > 16.7: break
		await _f(1)
	for i in 80: steer(16.0, -81.6); await _f(1)
	rel("jump"); stop(); check("Wandsprung-Schacht", Game.items[2], "%d Wandspruenge, bei %s" % [n, p.global_position.snapped(Vector3.ONE * 0.1)]); await put(12, 10.6, -89); await go(10.4, -91.2, 0.4); p.yaw = atan2(-2.2, -0.2); press("throw"); await _f(1); rel("throw"); await _f(140)
	check("Klingel laesst Bruecke erscheinen", (l.get_node("Klingel") as DeskBell).used); await go(6.4, -92.6, 0.5)
	for i in 6: var b := l.find_child("Bruecke%d" % i) as Node3D; leg("Bruecke %d" % i, await leap(b.position.x, b.position.z))
	leg("Knopfinsel", await leap(-20.4, -95.2)); await go(-25.5, -94.2, 0.6); await go(-29.0, -95.5, 0.5); await _f(10); check("Sache 4 eingesammelt", Game.items[3]); await go(-23.4, -99.0, 0.6); await go(-22.8, -100.6, 0.4)
	for i in 6:
		var b := l.find_child("Taktknopf%d" % i) as ButtonPlatform
		for k in 400: await _f(1); if fmod(l.beat_time + (0.0 if i % 2 == 0 else 2.4), 4.8) < 0.25 or (i > 0 and fmod(l.beat_time + (0.0 if i % 2 == 0 else 2.4), 4.8) > 4.35): break
		leg("Taktknopf %d" % i, await leap(b.position.x, b.position.z))
	for k in 5: await _f(1)
	leg("Turminsel", await leap(-10.2, -124.0, true))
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
	p.inv = 9999; await go(-7.8, -139.4, 0.5); await _f(5); check("Sache 5 eingesammelt", Game.items[4]); await go(-4, -137.6, 0.5); await _f(330); check("Aufwind traegt bis zur Galerie", l.ended, "bei %s" % p.global_position.round())
