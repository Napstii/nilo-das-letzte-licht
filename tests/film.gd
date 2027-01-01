extends "res://tests/bot.gd"
## Spielt echte Szenen in fester Spielzeit (--fixed-fps 60) und speichert Einzelbilder.
## Dazwischen wird nicht gezeichnet; das geht nur mit --fixed-fps und solange es keine GPU-Partikel gibt.
var out := ""
var n := 0
var tag := ""

func _ready() -> void:
	seed(1); Game.auto_quality = false; var a := OS.get_cmdline_user_args(); tag = a[0]; out = a[1]
	Game.no_save = true; if tag.begins_with("ende") or tag.split("_")[0] in ["morgen", "zehn", "zirkusabend", "heimkehr", "abfahrt", "sache", "sache2", "bommel", "feder", "spuri", "klingel", "ruecken"]: Game.entry = "test"
	if tag.begins_with("z") and tag[1] != "e" and not tag.begins_with("zi"): Game.world = "zirkus"; Game.entry = "test"
	if tag.begins_with("tr_"): Game.world = "traum"; Game.entry = "test"; Game.n0l1 = true; Game.aufsaetze = ["kugeln", "hand", "zeit", "schirm"]; Game.aufsatz = "schirm"; Game.flags.merge({"insel_da": true, "traum_da": true}); tag = tag.replace("tr_", "tr"); for i in 15: Game.add_light("traum", Lichter.alle("traum")[i].id)
	if tag.begins_with("aq_"): Game.world = "aqua"; Game.entry = "test"; Game.n0l1 = true; Game.aufsaetze = ["kugeln", "hand", "zeit", "schirm", "hupe"]; Game.aufsatz = "hupe"; Game.flags.merge({"insel_da": true, "aqua_da": true}); tag = tag.replace("aq_", "aq")
	if tag.begins_with("cy"): Game.world = "cyber"; Game.entry = "test"; Game.n0l1 = true; Game.aufsaetze = ["kugeln", "hand", "zeit"]; Game.aufsatz = "zeit"; Game.flags["insel_da"] = true
	var su: bool = tag.split("_")[0] in ["ankunft", "beisser", "fertig", "licht", "bummel", "spurs", "lasts", "murmeln", "broesel", "enten", "laden", "schrank", "schranklast", "anprobe", "beisskampf", "zielen", "seitlauf", "texte", "maschine", "kugelfund", "schuss", "scheiben", "ruecken2", "liste", "tipptipp"]; if su: Game.world = "suess"; Game.entry = "test"; Game.intro_done = true
	l = (load(Game.WELTEN[Game.world].scene) as PackedScene).instantiate(); add_child(l); p = l.player; _draw(false); await _f(3)
	if su: p.release(); p.glow_k = 1.0; p.funke.visible = true
	elif tag.begins_with("ende") or tag.split("_")[0] in ["morgen", "zehn", "zirkusabend", "heimkehr", "abfahrt", "rohr", "besuch", "geschafft", "rakete", "ballonfahrt", "inselbild"] or tag in ["sache", "sache2", "bommel", "feder", "spuri", "klingel", "ruecken"]: Game.hud._title.modulate.a = 0; Game.hud._title.position.x = 9999; Game.hud.black(0.0, 0.0); l.look.mood("insel"); p.release(); p.glow_k = 1.0; p.funke.visible = true; p.st = Nilo.S.NORMAL; Game.cam.make_current(); Game.state = Game.State.PLAY
	var tl := tag.split("_"); if tl.size() > 1: await call(tl[0], int(tl[1]))
	else: await call(tag)
	print("FILM ", tag, " bilder=", n); get_tree().quit()
## Mit WACHT=1 wird nicht gezeichnet, sondern nachgerechnet: Schwebt Funke in einer Zwischensequenz vor einem Gesicht?
var _wacht := OS.has_environment("WACHT")
var _wz := 0.0
var _wn := 0
var _wo := ""
func _process(dt: float) -> void:
	if not _wacht or p == null or Game.state != Game.State.CUTSCENE: return
	_wz += dt; var cam := get_viewport().get_camera_3d(); var f: Node3D = p.funke; if cam == null or f == null or not f.visible or Game.hud._black.modulate.a > 0.5: return
	var koepfe: Array = [["Nilo", p.global_position + Vector3.UP * 0.95 * p.visual.scale.y]] if p.visual.visible else []; var mi: Node3D = l.story.mira; if mi and mi.is_visible_in_tree(): koepfe.append(["Mira", mi.global_position + Vector3.UP * 1.45 * mi.global_basis.y.length()])
	for v: Node in l.find_children("*", "Volk", true, false): if (v as Node3D).is_visible_in_tree(): koepfe.append([str(v.name), (v as Node3D).global_position + Vector3.UP * 1.3 * (v as Node3D).global_basis.y.length()])
	var ff := _bild(cam, f.global_position); var treffer := ""
	for k: Array in koepfe:
		var q := _bild(cam, k[1]); if q.z < 0.4 or q.z > 14.0 or absf(q.x) > 0.95 or absf(q.y) > 0.6 or ff.z < 0.1 or ff.z > q.z - 0.15: continue
		if Vector2((ff.x - q.x) * 1.78, ff.y - q.y).length() < (0.16 / ff.z + 0.24 / q.z) / tan(deg_to_rad(cam.fov) * 0.5): treffer += " " + k[0]
	if treffer != "": _wn += 1; if treffer != _wo or _wn % 30 == 0: print("FILM   ", tag, " ", snappedf(_wz, 0.1), "s Funke vor", treffer, " | ", Game.hud._sub.text.left(50))
	_wo = treffer
func _bild(cam: Camera3D, x: Vector3) -> Vector3: var q := cam.global_transform.affine_inverse() * x; var h := -q.z * tan(deg_to_rad(cam.fov) * 0.5); return Vector3(q.x / maxf(h, 0.001) / 1.78 * 1.0, q.y / maxf(h, 0.001), -q.z)
func sec(s: float) -> void: for i in int(s * 60): await get_tree().process_frame
func snap() -> void:
	if _wacht: return
	for x: String in OS.get_environment("AUS").split(",", false): l.look.env.set(x + "_enabled", false)
	var t0 := Time.get_ticks_msec(); _draw(true)
	for i in 3: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s_%02d.png" % [out, tag, n]); n += 1; _draw(false); print("bild ", n, " bei ", t0, " ms, gezeichnet in ", Time.get_ticks_msec() - t0, " ms")
func _draw(on: bool) -> void: RenderingServer.render_loop_enabled = on; get_viewport().disable_3d = not on
func shots(t: Array) -> void: for s: float in t: await sec(s); await snap()

## Lange Szenen in Abschnitten filmen: <szene>_<teil>, jeder Teil spult ungezeichnet vor
func rolle(start: float, step: float, count: int) -> void:
	if _wacht:
		for i in 60 * 170: await get_tree().process_frame; if i > 120 and Game.state != Game.State.CUTSCENE: break
		return
	if OS.has_environment("AB"): var ab := int(OS.get_environment("AB")); start += step * ab; count = int(OS.get_environment("N")); if OS.has_environment("ST"): step = float(OS.get_environment("ST"))
	await sec(start); for i in count: await snap(); await sec(step)
func intro(teil := 0) -> void:
	await sec(1.5); if teil == 0: await snap()
	Game.hud.gewaehlt.emit("neu"); await rolle(1.2 + teil * 14.4, 1.2, 12)
func spiel() -> void:
	await put(0.3, 2.0, 10.5); await snap(); Game.move_touch = Vector2(0, -1); await shots([0.7]); press("jump"); await shots([0.22]); rel("jump"); await sec(0.8); stop()
	await put(-3, 3.4, -24, PI); Game.move_touch = Vector2(0.3, -1); await sec(0.4); press("pound"); await _f(1); rel("pound"); await shots([0.12]); stop(); await sec(1.0)
	await put(2, 3.4, -24, PI); press("throw"); await _f(1); await shots([0.2]); rel("throw"); await sec(1); press("jump"); await sec(0.7); rel("jump"); press("jump"); await shots([0.4]); rel("jump")
	Game.hud.toggle_pause(); await snap()
func sache() -> void: await put(-7, 6.4, -37.5, PI); await sec(0.3); Game.cam.snap(0.0); await go(-9.0, -38.2, 0.3, 2.0); await shots([1.2, 3.0, 4.0])
func kampf() -> void: p.inv = 9999; await put(-6, 15.8, -124.5); go(-5, -127.0, 0.6); await shots([2.0, 1.2, 1.5, 1.5])
func ende(teil := 0) -> void: l.get_node("Bommel").free(); await put(-4, 16, -130); l.story.ending(); await rolle(0.8 + teil * 19.2, 1.6, 12)
func sache2() -> void: await put(-7, 6.4, -37.5, PI); await sec(0.3); Game.cam.snap(0.0); await go(-9.0, -38.2, 0.3, 2.0); await rolle(0.1, 1.5, 12)
func bommel() -> void: await put(-6, 15.8, -124.5); go(-5, -126.0, 0.6); await rolle(1.0, 0.6, 9)
func feder() -> void: await put(0, 1.9, 6.0); p.hp = 1; p.inv = 0; p.hurt(p.global_position + Vector3.FORWARD); await rolle(0.35, 0.5, 14)
func posen() -> void:
	await put(0.3, 2.0, 11.5, 0.0); Game.state = Game.State.CUTSCENE; p.st = Nilo.S.LOCK; Game.hud._play_ui.visible = false; var o := p.global_position; l.story.c.fov = 34; l.story.c.make_current()
	for a: String in ["idle", "run", "jump", "hover", "dash", "wall", "throw", "pound", "sit", "win"]:
		p.play(a, 0.0); await sec(0.3); l.story.c.global_position = o + Vector3(1.9, 1.3, 3.0); l.story.c.look_at(o + Vector3.UP * 0.65); await snap()
func schlaf() -> void:
	await put(0.3, 2.0, 11.5, PI); Game.state = Game.State.CUTSCENE; p.st = Nilo.S.LOCK; Game.hud._play_ui.visible = false; var o := p.global_position; l.story.c.fov = 40; l.story.c.make_current(); p.play("sleep", 0.0); await sec(0.5)
	l.story.c.global_position = o + Vector3(2.7, 0.5, 0.9); l.story.c.look_at(o + Vector3(0, 0.25, 0.45)); await snap(); p.play("wake", 0.1); await sec(0.8); await snap()
## GPU-Last an typischen Stellen: Zeichenaufrufe und Dreiecke je Qualitaetsstufe
func lasts() -> void: await last()
func last() -> void:
	for q in [2, 1, 0]:
		Game.quality = q; Game.apply_quality()
		for v: Array in [["Strand", 0.3, 2.0, 10.5, PI], ["Wiese", 2, 3.4, -22, PI], ["Ruinen", 30, 10.6, -80, PI], ["Turm", -8, 15.8, -122, PI]] if Game.world == "insel" else [["Strand", -14, 2.4, 92, 0.0], ["Dorf", 0, 6.0, 44, 0.0], ["Wald", -52, 5.5, 36, 1.5], ["Werk", 50, 8.0, 20, 2.0], ["Torte", 10, 30.0, -60, PI]]:
			await put(v[1], v[2], v[3], v[4]); _draw(true)
			for i in 3: await RenderingServer.frame_post_draw
			print("LAST q%d %s aufrufe=%d dreiecke=%dk" % [q, v[0], Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000)]); _draw(false)
	n = 12

## Feste Blickwinkel im echten Spiel, zum Vergleich der Grafikstufen (Q=0..3)
func blick() -> void:
	if OS.has_environment("Q"): Game.quality = int(OS.get_environment("Q")); Game.apply_quality()
	Game.hud._play_ui.modulate.a = 0; Game.state = Game.State.CUTSCENE; Game.hud.black(0, 0); l.look.mood("insel"); var c: Cine = l.story.c; var o: Vector3 = l.start
	for v: Array in [[Vector3(1.9, 1.7, 11.0), Vector3(-0.6, 1.6, 4), "run", 8.5], [Vector3(-0.6, 4.4, -21.2), Vector3(1.4, 4.0, -34), "idle", -24.0], [Vector3(27, 13.0, -79), Vector3(18, 11, -92), "idle", -83.0]]:
		p.stage(Vector3(v[0].x + (0.5 if v[3] > 0 else 0.0), 6 if v[3] < 0 else 3, v[3]), PI); p.global_position.x = lerpf(v[0].x, v[1].x, 0.25); p.global_position = p.floor_point(); p.act(v[2]); await sec(0.4); c.shot(v[0], v[1], v[0], v[1], 1.0, 50); await sec(0.2); await snap()

## Spielansicht, Pausenmenue und Einstellungen (ohne --touch: PC-Fassung)
func menue() -> void:
	await sec(1.0); await snap(); Game.hud.toggle_pause(); await sec(0.6); await snap()

## Titelbild, Spielstaende, Einstellungen (KNOPF=pad fuer Controller)
func titel() -> void:
	Game.stand_name = "user://test_titel_%d" % OS.get_process_id(); Game.no_save = false; Game.mover = func(w: String) -> void: _neue_welt.call_deferred(w)
	if OS.has_environment("KNOPF"): Game.set_device("pad"); Game.hud.refresh_texts()
	await sec(1.5); await snap(); _stand_an(1, "cyber", 24); Game.play_time = 41000; Game.save_game(); _stand_an(2, "suess", 6); Game.hud.titel_knoepfe(); await sec(0.3); await snap(); Game.hud.blatt.oeffne("staende"); await sec(0.4); await snap(); Game.hud.blatt.schliesse(); Game.hud.blatt.oeffne("einstellungen"); await sec(0.3); await snap(); Game.hud.blatt.schliesse()
	Game.hud.starte(1); await _warte_welt(); for k in 60 * 90: await _f(1); if Game.state == Game.State.PLAY: break
	await sec(1.0); await snap(); print("FILM Welt ", Game.world, " Stand ", Game.stand); Game.hud.toggle_pause(); await sec(0.3); await snap(); Game.hud.zum_titel(); await _warte_welt(); await sec(2.5); await snap(); for i in 3: DirAccess.remove_absolute(Game.stand_pfad(i + 1))

## Texte und Menue je Controller
func pads() -> void:
	Game.state = Game.State.PLAY; Game.device = "pad"; Game.hud.title(false); Game.cam.make_current(); Game.hud.iris_in(0.1); await sec(1.0)
	for k: String in Pads.KINDS:
		Game.pad_pick = k; Game.pick_pad(); Game.hud.title(true); Game.hint.emit(["Drück beim Rennen {pound}, dann rutschst du.\nIn der Luft krachst du damit auf den Boden.\nKisten halten beides nicht aus.", "a|b|{ls} zum Laufen, {rs} zum Umschauen.\n{jump} zum Springen.", "Drück {throw}, dann fliegt Funke los.\nAuf ihm kannst du landen und gleich weiterspringen."][Pads.KINDS.find(k)]); Game.hud.skip_hint(); await sec(0.9); await snap()
		Game.hud.title(false); Game.hint.emit(""); await sec(0.8); Game.hud.toggle_pause(); await sec(0.4); await snap(); Game.hud.toggle_pause(); await sec(0.2)
	Game.set_device("key" if Game.desktop() else "touch"); Game.hud.toggle_pause(); Game.hud.pad_lost(); await sec(0.3); await snap()

# ---- Geschichte nach dem Vorspann ----
func morgen(teil := 0) -> void: l.get_node("Bommel").free(); await put(-4, 16, -130); l.story.begin(); l.story.morgen(); await rolle(1.0 + teil * 16.8, 2.1, 8)
func _lichter(k: int) -> void:
	Game.no_save = true; Game.intro_done = true
	for i: Dictionary in Lichter.alle("suess").slice(0, k): Game.add_light("suess", i.id)
	l.zuhause()
func heimkehr() -> void: _lichter(4); l.story.heimkehr(); await rolle(1.0, 1.5, 6)
func zirkusabend(teil := 0) -> void:
	_lichter(12)
	Game.flags.merge({"zehn": true, "show": true, "gezeigt": 12, "zirkus_da": true}); l.kette2.zeige(0); l.kette2_an(true); l.story.begin(); l.story.zirkusabend(l.boden_an(Level.HOF), 0, 14); await rolle(0.8 + teil * 21.6, 1.8, 12)
func zehn(teil := 0) -> void: _lichter(11); Game.flags["gezeigt"] = 3; l.story.heimkehr(); await rolle(4.6 + teil * 17.0, 2.1, 8)
func _bleib(_w: String) -> void: pass
func abfahrt() -> void: _lichter(0); Game.mover = _bleib; await put(9.6, 15.4, -134.6); l.story.abfahrt("suess"); await rolle(0.6, 1.2, 7)

# ---- Suesses Paradies ----
func ankunft(teil := 0) -> void: l.story.ankunft(); await rolle(1.6 + teil * 18.0, 2.25, 8)
func beisser() -> void:
	var b := l.get_node("Beisser") as Grossbeisser; b._seen = true; await put(b.global_position.x, b.global_position.y + 0.4, b.global_position.z + 9.0); await sec(0.5)
	if Game.state == Game.State.PLAY: l.story.boss_intro(b)
	await rolle(0.6, 0.8, 8)
func beisskampf() -> void:
	var b := l.get_node("Beisser") as Grossbeisser; b._seen = true; var o := b.global_position; p.inv = 9999; _mit(true); await put(o.x + 1.0, o.y + 0.3, o.z + 6.4); await sec(0.6); b.hp = int(OS.get_environment("HP_")) if OS.has_environment("HP_") else 3; b._brille(b.stufe() == 2); b._plan.clear(); Game.set_device("pad"); var sog := false
	var war := {}; var takt := 0; var zahl := {}
	for i in 60 * 50:
		if b.st == b.B.SAUG and not sog: p.global_position = o + Vector3(1.0, 0.1, 6.8)
		sog = b.st == b.B.SAUG; p.inv = 9999; var q: Schwachstelle = null; for a: Schwachstelle in b.augen + [b.ruecken]: if a.offen() and Kugel.frei(p, p.global_position + Vector3.UP * 1.3, a): q = a
		var darf := q != null and b.st in [b.B.SAUG, b.B.FEST, b.B.BLIND, b.B.DREH] and b._t > 0.5; if darf: press("aim"); stop()
		else:
			rel("aim")
			if b.st in [b.B.FEST, b.B.BLIND]: steer(b.global_position.x - b.vorn().x * 4.6 + b.vorn().z * 1.5, b.global_position.z - b.vorn().z * 4.6 - b.vorn().x * 1.5)
			elif b.st == b.B.LIEGT and b._t > 1.4: steer(b.global_position.x, b.global_position.z)
			elif b.st in [b.B.DUCK, b.B.SATZ]: steer(p.global_position.x + b.vorn().z * 4.0, p.global_position.z - b.vorn().x * 4.0)
			else: stop()
		if p.zielt and q and Game.cam.ziel_k > 0.9: var w := Game.cam._winkel(q.mitte()); Game.cam.yaw = lerp_angle(Game.cam.yaw, w.x, 0.12); Game.cam.pitch = lerpf(Game.cam.pitch, w.y, 0.12); takt += 1; if takt > 13 and p.visier_ziel == q: takt = 0; Game.vorrat["kugeln"] = maxf(2.0, Aufsaetze.rest("kugeln")); p._aufsatz(true)
		if b.st == b.B.LIEGT and b._t > 1.4 and p.is_on_floor() and Vector2(p.global_position.x - b.global_position.x, p.global_position.z - b.global_position.z).length() < 2.6: stop(); press("jump"); await sec(0.2); rel("jump"); press("pound"); await _f(2); rel("pound")
		var k := [b.st, p.zielt, int(b._t / 0.55)]; zahl[b.st] = zahl.get(b.st, 0); if not war.has(k) and zahl[b.st] < (4 if b.st in [b.B.SAUG, b.B.FEST, b.B.BLIND, b.B.LIEGT, b.B.HURT] else 1) and (not OS.has_environment("NUR") or b.B.keys()[b.st] in OS.get_environment("NUR").split(",")): war[k] = true; zahl[b.st] += 1; await snap()
		await sec(1.0 / 60.0)
		if b.st in [b.B.WUT, b.B.DEAD] and b._t > 0.6 or n >= 15: break
## Was die Dorfbewohner sagen, zum Nachlesen und fuer die Breite der Blasen
func texte() -> void:
	Game.intro_done = true; _mit(true); await put(3.0, 3.4, 66.0, PI); Game.set_device("touch"); Game.buttons = 5; await sec(0.3)
	for r: String in ["kruemel", "laden", "zimt", "opa", "anis", "nelke", "muskat", "ingwer", "kardamom"]:
		var v := Volk.new(); v.rolle = r; Game.hint.emit("@%s@%s" % [r.capitalize(), l.rede(v)]); v.free(); await sec(0.5); await snap()
	Game.hint.emit(Aufsaetze.LISTE.kugeln.hinweis); await sec(0.5); await snap()
## Seitwaerts, rueckwaerts und schraeg, von aussen gesehen
func seitlauf() -> void:
	_mit(true); await put(3.0, 3.4, 66.0, PI); Game.cam.snap(0.0); await sec(0.4); press("aim"); await sec(0.5); var c := Camera3D.new(); l.add_child(c); c.fov = 34
	for q: Vector2 in [Vector2.ZERO, Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1), Vector2(0.7, -0.7), Vector2(0.7, 0.7), Vector2.ZERO]:
		Game.move_touch = q; await sec(0.45); if n == 7: Game.cam.pitch = 0.5; await sec(0.4)
		c.global_position = p.global_position + Vector3(1.6, 1.2, -3.0); c.look_at(p.global_position + Vector3.UP * 0.65); Game.cam.live = true; c.make_current(); await _f(2); await snap(); Game.cam.make_current(); await _f(1)
	stop(); rel("aim")
## Zielen auf dem Uebungsplatz: anlegen, seitwaerts laufen, schiessen
func zielen() -> void:
	_mit(true); var z: Zielscheibe = l.get_node("Scheibe3"); await put(z.global_position.x + 2.0, z.global_position.y + 0.6, z.global_position.z + 8.0, PI); Game.cam.snap(0.0); if Game.desktop(): Game.set_device("pad")
	await sec(0.6); await snap(); press("aim"); await sec(0.12); await snap(); await sec(0.5); await snap(); Game.move_touch = Vector2(1, 0); await sec(0.5); await snap(); Game.move_touch = Vector2(-1, 0); await sec(0.6); await snap(); Game.move_touch = Vector2(0, 1); await sec(0.5); await snap(); stop(); await sec(0.4)
	for i in 30: if p.visier_ziel != z: var w := Game.cam._winkel(z.mitte()); Game.cam.yaw = w.x; Game.cam.pitch = w.y; await sec(0.05)
	press("gadget"); await _f(2); rel("gadget"); await sec(0.06); await snap(); await sec(0.16); await snap(); Game.cam.pitch = 0.55; await sec(0.4); await snap(); Game.cam.pitch = -0.7; await sec(0.4); await snap(); rel("aim"); await sec(0.7); await snap()
func anprobe() -> void:
	Game.buttons = 200; var q: Laden = l.get_node("Laden"); var m := q.matte(); var f := q.global_basis.z; await put(m.x + f.x * 5.0, m.y + 0.3, m.z + f.z * 5.0, atan2(-f.x, -f.z)); await snap(); Game.set_device("key"); await go(m.x, m.z, 0.4); stop(); await sec(1.6)
	var z := Game.hud.laden._liste; (z.get_child(1) as Button).grab_focus(); await sec(1.4); (z.get_child(0) as Button).pressed.emit(); await sec(0.8); await snap(); (z.get_child(1) as Button).pressed.emit(); await sec(2.2); await snap(); Game.hud.laden.schliesse(); await sec(1.2); await snap(); await go(m.x + f.x * 6.0, m.z + f.z * 6.0, 0.4, 2.0); await snap(); stop()
func schrank() -> void:
	Game.kleider.assign(["lakritzhut"]); Game.hut = "lakritzhut"; Game.farbe = ""; p.anziehen("lakritzhut", ""); var ka := Game.hud.karte; ka.oeffne(); ka.schrank.oeffne(); await sec(0.5); ka.schrank._karten[1].grab_focus(); await sec(0.4); await snap(); Game.kleider.append("schoko"); ka.schrank.schliesse(); ka.schrank.oeffne(); await sec(0.4); ka.schrank._karten[0].pressed.emit(); ka.schrank._karten[1].pressed.emit(); await sec(1.4); await snap()
## Schrank oft auf und zu: muss ohne Absturz durchlaufen
func schranklast() -> void:
	Game.kleider.assign(["lakritzhut", "schoko"]); var ka := Game.hud.karte; ka.oeffne(); await frames(20)
	print("FILM los ", Time.get_ticks_msec())
	for i in 24: ka.schrank.oeffne(); await frames(i % 4); ka.schrank._karten[0].pressed.emit(); ka.schrank._karten[1].pressed.emit(); await frames(i % 3); ka.schrank.schliesse(); if i % 3 == 0: await frames(1)
	ka.schliesse(); await frames(10); print("FILM schranklast fertig ", Time.get_ticks_msec())
func fertig() -> void: var b := l.get_node("Beisser") as Grossbeisser; b._seen = true; await put(b.global_position.x, b.global_position.y + 0.4, b.global_position.z + 6.0); Game.state = Game.State.CUTSCENE; b._seen = true; l.story.boss_down(b); await rolle(1.0, 1.4, 8)
func licht() -> void:
	var b := _leuchte("strand1")
	if OS.has_environment("NAME_"): get_tree().create_timer(1.6).timeout.connect(func() -> void: Game.hud.lichtkarte(OS.get_environment("NAME_"), "24 von 24"))
	await put(b.global_position.x + 1.3, b.global_position.y - 0.6, b.global_position.z); go(b.global_position.x, b.global_position.z, 0.2, 3.0); press("jump"); await rolle(0.1, 0.55, 8)
## Zu Fuss durch Strand und Wald: Spuren, Halme, Kamera
func bummel() -> void:
	await put(-14, 2.4, 92); Game.cam.snap(-1.2); for q: Array in [[-6, 88], [2, 84], [6, 90]]: go(q[0], q[1], 0.6, 5.0); await sec(1.1); await snap()
	await put(-52, 5.5, 36, -PI / 2); for q: Array in [[-60, 35], [-68, 32], [-74, 29]]: go(q[0], q[1], 0.6, 5.0); await sec(1.0); await snap()
## Spuren aus der Naehe: laufen, springen, stampfen; dann schaut eine eigene Kamera auf den Boden
func _spurbild(a: Vector2, b: Vector2) -> void:
	await put(a.x, 6.0, a.y); await _f(70); var t: int = l.spuren.anzahl(); go(b.x, b.y, 0.6, 4.0); await sec(1.2); await snap(); await sec(0.6); press("jump"); await sec(0.3); rel("jump"); await sec(0.9); stop()
	var c := Camera3D.new(); add_child(c); var m := p.global_position; var d := Vector3(a.x - b.x, 0, a.y - b.y).normalized(); c.fov = 50; c.global_position = m - d * 1.2 + Vector3.UP * 2.4 + d.cross(Vector3.UP) * 1.4; c.look_at(m + d * 2.0); c.make_current(); await _f(3); await snap(); print("SPUREN ", l.spuren.anzahl() - t, " art ", l.bodenart(p.global_position)); c.queue_free(); Game.cam.make_current()
func spurs() -> void: await _spurbild(Vector2(-14, 92), Vector2(-2, 86))
func spuri() -> void: await _spurbild(Vector2(-14, -5), Vector2(-2, -7))
## Feste Kamera fuer Einzelheiten
func _auge(von: Vector3, nach: Vector3, fov := 45.0) -> Camera3D: var c := Camera3D.new(); add_child(c); c.fov = fov; c.global_position = von; c.look_at(nach); c.make_current(); return c
func murmeln() -> void:
	var m := l.find_children("*", "", true, false).filter(func(q: Node) -> bool: return q is Murmelbahn)[0] as Murmelbahn; var e: Vector3 = m.weg[-1]; await put(m.weg[2].x - 1.0, m.weg[2].y + 1.0, m.weg[2].z + 6.5); p.visible = true
	_auge(m.weg[0] + Vector3(-9, 2.5, 8), m.weg[0] + Vector3(-1, -1.5, 1)); await rolle(2.5, 0.35, 4); _auge(e + Vector3(-7.5, 1.6, 9), e + Vector3(-0.5, -1.4, 0)); await rolle(5.0, 0.30, 8)
func broesel() -> void:
	var b := l.find_children("*", "", true, false).filter(func(q: Node) -> bool: return q is BroeselKeks)[1] as BroeselKeks; var o := b.global_position; await put(o.x + 0.4, o.y + 0.3, o.z + 0.2); _auge(o + Vector3(2.6, 2.2, 3.4), o + Vector3(0, -0.5, 0)); await rolle(0.25, 0.14, 9); await sec(1.9); await rolle(0.0, 0.16, 7)
func laden() -> void: Game.hud._fahrt.zeige("insel", "suess"); await sec(0.5); await snap(); Game.hud._fahrt.fortschritt(1.0); await rolle(0.6, 0.7, 2); Game.hud._fahrt.visible = false; await sec(0.1); Game.hud._fahrt.zeige("suess", "insel"); Game.hud._fahrt.fortschritt(1.0); await rolle(0.9, 0.7, 1)
func enten() -> void:
	var f := l.find_children("*", "", true, false).filter(func(q: Node) -> bool: return q is Fernsicht)[0] as Node3D
	for q: Node3D in f.get_children(): if "ente" in q.name.to_lower() or "ente" in q.scene_file_path or "wal" in q.scene_file_path: var c := _auge(q.global_position + Vector3(9, 8, 9), q.global_position, 60); await snap(); var a := q.global_position; await sec(0.8); await snap(); print("LAST ", q.scene_file_path, " faehrt ", (q.global_position - a).normalized().snapped(Vector3.ONE * 0.01), " schaut ", q.global_basis.z.normalized().snapped(Vector3.ONE * 0.01)); if n > 9: break
func klingel() -> void:
	l.get_node("Sache3").queue_free()
	var k := (l.get_node("Klingel") as Node3D).global_position; print("LAST klingel ", k); await put(14.6, 11.0, -86.4, 0.0); Game.cam.snap(atan2(14.6 - k.x, -86.4 - k.z)); await _f(40); await snap()
	await put(15.7, 16.4, -81.9, 0.0); print("LAST oben ", p.global_position); Game.cam.snap(atan2(p.global_position.x - k.x, p.global_position.z - k.z)); await _f(40); await snap(); Game.cam.snap(-PI / 2); await _f(20); await snap(); n = 12
func ruecken() -> void:
	var b := StaticBody3D.new(); Ent.box(b, Vector3(8, 2.9, 0.5)); var m := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(8, 2.9, 0.5); m.mesh = bm; b.add_child(m); l.add_child(b); b.global_position = Vector3(0, 2.6, 12.0); p.inv = 0
	for a: float in [0.6, 1.2]: await put(0, 1.9, 12.0 - a, 0.0); Game.cam.snap(0.0); await _f(90); await snap()
	n = 12
## N0L1: Fund am Strand, Aufsatz, Gebrauch, Anzeige
func maschine(teil := 0) -> void: await put(2.0, 2.2, 88.0); go(2.4, 82.0, 0.5); await rolle(0.4 + teil * 12.0, 1.0, 12)
func _mit(auf: bool) -> void: Game.n0l1 = true; p.mit_n0l1(); if auf: Game.neuer_aufsatz("kugeln"); p.n0l1.setze("kugeln")
func kugelfund() -> void: _mit(false); var f: Node3D = l.get_node("Aufsatz_kugeln"); await put(f.global_position.x + 0.3, f.global_position.y + 0.5, f.global_position.z + 0.3); await rolle(0.15, 0.62, 12)
func schuss() -> void:
	_mit(true); await put(-8.0, 3.6, 72.0, PI); Game.cam.snap(0.0); await sec(0.5)
	Game.set_device("touch" if "--touch" in OS.get_cmdline_user_args() else "pad"); await sec(0.6); await snap(); press("gadget"); await shots([0.05, 0.12, 0.25, 0.4]); rel("gadget"); Game.move_touch = Vector2(0, -1); await sec(0.4); press("gadget"); await shots([0.12, 0.3, 0.8]); rel("gadget"); stop()
	Aufsaetze.LISTE["probe"] = {"modell": "kugeln", "welt": "suess", "name": "Probe", "kurz": "", "kalt": 5.0}; Game.aufsaetze.append("probe"); Game.wechsle(1); await shots([0.3])
func scheiben() -> void: await put(-6.5, 3.6, 73.0, PI); Game.cam.snap(0.0); await rolle(1.0, 0.3, 2)
func ruecken2() -> void:
	_mit(true); await put(1.5, 3.0, 84.0, 0.0); Game.state = Game.State.CUTSCENE; Game.hud._play_ui.visible = false; var o := p.global_position; l.story.c.fov = 30; l.story.c.make_current()
	for a: Array in [["idle", Vector3(1.2, 1.2, -2.6)], ["idle", Vector3(1.6, 1.1, 2.6)], ["run", Vector3(2.0, 1.0, -2.0)], ["dash", Vector3(2.4, 1.0, 1.6)], ["sit", Vector3(2.2, 1.0, 2.0)], ["hover", Vector3(-2.0, 1.2, -2.2)]]:
		p.st = Nilo.S.LOCK; p.play(a[0], 0.0); await sec(0.4); l.story.c.shot(o + a[1], o + Vector3.UP * 0.6, o + a[1], o + Vector3.UP * 0.6, 1.0, 30, {"hand": 0.0}); await snap()
func liste() -> void:
	_mit(true); await put(1.5, 3.0, 76.0)
	for g: String in ["key", "pad"]: Game.set_device(g); Game.hud.toggle_pause(); await sec(0.2); await snap(); Game.hud.toggle_pause()
## Beide Szenen nach und nach frueher abbrechen: danach muss alles stehen wie nach dem ganzen Ablauf
func tipptipp() -> void:
	for warte: float in [0.3, 7.6, 12.0]:
		Game.reset_run(); Game.world = "suess"; await _neue_welt("suess"); p.release(); await put(2.0, 2.2, 88.0); Game.hud.black(0.0, 0.0); go(2.4, 82.0, 0.5); await sec(1.2 + warte); Game.hud.tapped.emit(); await sec(0.1); Game.hud.tapped.emit(); await sec(1.8); var a := p.global_position; await sec(1.0)
		print("  ", "ok    " if Game.state == Game.State.PLAY and Game.n0l1 and p.n0l1.p == p and p.n0l1.ruhe == "huck" and a.distance_to(p.global_position) < 0.02 and p.st == Nilo.S.NORMAL else "FEHLER", " Ueberspringen nach %.1f s " % warte, p.global_position.snapped(Vector3.ONE * 0.1))
		var f: Node3D = l.get_node("Aufsatz_kugeln"); await put(f.global_position.x, f.global_position.y + 0.4, f.global_position.z); await sec(0.4 + warte * 0.3); Game.hud.tapped.emit(); await sec(0.1); Game.hud.tapped.emit(); await sec(2.0)
		print("  ", "ok    " if Game.state == Game.State.PLAY and Game.aufsatz == "kugeln" and p.n0l1._id == "kugeln" and p.n0l1._auf.get_child_count() > 0 and get_tree().get_nodes_in_group("aufsatzfund").is_empty() else "FEHLER", " Aufsatz-Szene")

# ---------------------------------------------------------------- Zirkus Absurdio
func _zl(k: int) -> void:
	Game.lights = {"zirkus": []}; for i in k: Game.lights.zirkus.append(Lichter.alle("zirkus")[i].id)
	l.stand(k, 0.0)
func zankunft(teil := 0) -> void: _mit(false); l.story.ankunft(); await rolle(1.6 + teil * 18.0, 2.0, 9)
func zwach(teil := 0) -> void: _mit(true); _zl([3, 6, 8][teil]); await put([4.0, 0.0, 0.0][teil], [3.6, 4.0, 8.4][teil], [52.0, 40.0, 20.0][teil], PI); l.story.erwacht(l.get_node(l.STUFEN[[3, 6, 8][teil]][0]), [3, 6, 8][teil], l.STUFEN[[3, 6, 8][teil]][1]); await rolle(1.2, 2.2, 3)
func zboss(teil := 0) -> void: _mit(true); _zl(9); l.vorhang.auf(0.0); await put(0, 8.3, -5.0, PI); l.kasimir._seen = true; l.kasimir._meet(); l.kasimir._zu(Kasimir.K.SLEEP); l.story.boss_intro(l.kasimir); await rolle(0.9 + teil * 16.2, 1.8, 9)
func zdown(teil := 0) -> void: _mit(true); _zl(9); l.vorhang.auf(0.0); await put(0, 8.3, -10.0, PI); l.kasimir._seen = true; l.kasimir._aus(); await sec(0.2); await rolle(1.4 + teil * 21.6, 2.4, 9)
func zshow(teil := 0) -> void: _mit(true); _zl(14); Game.lights.zirkus.append("zelt1"); l.kasimir.zahm(); await put(0, 8.3, 14.0, PI); l.story.show(); await rolle(1.6 + teil * 22.5, 2.5, 9)
## Anzeigen: Zielzettel mit Funke, Pause, Karte, Laterne der Reise, Laden mit Anprobe, Ladebilder
func zbild(teil := 0) -> void:
	_mit(true); _zl(5); Game.flags.merge({"zehn": true, "zirkus_da": true}); await sec(0.3); Game.set_device("key")
	if teil == 0:
		await put(0, 3.8, 62, PI); await sec(1.0); Game.zeig_ziel(); await sec(1.3); await snap(); Game.hud.toggle_pause(); await sec(0.3); await snap(); Game.hud.toggle_pause(); await sec(0.2); Game.hud.karte.oeffne(); await sec(0.6); await snap(); Game.hud.karte.schliesse(); Game.set_device("touch"); await sec(0.3); Game.zeig_ziel(); await sec(1.0); await snap()
	elif teil == 1:
		var ui := func() -> void:                                # nur Papier, die Welt dahinter muss niemand zeichnen
			RenderingServer.render_loop_enabled = true; get_viewport().disable_3d = true
			for i in 3: await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_%02d.png" % [out, tag, n]); n += 1; print("ui ", n, " ", Time.get_ticks_msec())
		Game.hud.karte.oeffne("reise"); await sec(0.5); await ui.call(); Game.hud.karte.schliesse(); RenderingServer.render_loop_enabled = true; Game.state = Game.State.CUTSCENE
		for q: Array in [["insel", "zirkus"], ["zirkus", "suess"]]: Game.hud._fahrt.zeige(q[0], q[1]); await ui.call(); Game.hud._fahrt.fortschritt(1.0); await sec(1.4); await ui.call(); Game.hud._fahrt.visible = false; await frames(2)
	elif teil == 2:
		var q: Laden = l.get_node("Laden"); var m := q.matte(); Game.buttons = 500; await put(m.x, m.y + 0.2, m.z); await sec(2.0); var z := Game.hud.laden._liste.get_children(); (z[0] as Button).grab_focus(); await sec(1.0); await snap(); z[0].pressed.emit(); (z[1] as Button).grab_focus(); await sec(1.0); z[1].pressed.emit(); await sec(0.8); await snap(); Game.hud.laden.schliesse(); await sec(1.0); await put(m.x + 4, m.y + 0.3, m.z + 5, 0.6); Game.move_touch = Vector2(0.4, 1); await sec(0.35); await snap(); stop(); await sec(0.12); await snap()

# ---------------------------------------------------------------- Bin-Bin-Insel
## Kampf gegen Kopirr, eine Runde: der Bot spielt, alle 1,1 s ein Bild
func cyboss(teil := 0) -> void:
	l.fast = true; var k: Kopirr = l.kopirr; k.hp = 5 - teil * 2; await put(66, 60.1, -30, 0.0); Game.cam.snap(0.0); _cykampf(k); await rolle(1.8, 1.1, 9)
func _cykampf(k: Kopirr) -> void:
	while k.hp > 0:
		p.inv = 1.0; match k.st:
			Kopirr.K.REGEN: await _k_regen(k)
			Kopirr.K.SCHLANGE: await _k_schlange(k)
			Kopirr.K.VIER: await _k_vier(k)
			_: await _f(1)
## Zwischensequenzen der Bin-Bin-Insel, teil = Abschnitt
func _cylicht(k: int) -> void: Game.lights["cyber"] = Lichter.alle("cyber").slice(0, k).map(func(i: Dictionary) -> String: return i.id); l.stand(k, 0.0)
## Schlummerland: tr_intro_0 und so weiter
func _trlicht(k: int, dazu: Array = []) -> void: Game.lights["traum"] = (Lichter.alle("traum").slice(0, k).map(func(i: Dictionary) -> String: return i.id) + dazu); l.stand(k, 0.0)
func trankunft(teil := 0) -> void: _trlicht(0); Game.flags.erase("traum_da"); l.story.ankunft(); await rolle(1.4 + teil * 30.0, 2.45, 12)
func trrosa() -> void: _trlicht(6); await put(-20, 5.4, 80, 0.0); await sec(0.3); l.story.rosa(); await rolle(0.9, 2.3, 12)
func trwut() -> void: _trlicht(12); await put(-2, 5.4, 70, 0.0); await sec(0.3); l.story.wutruf(); await rolle(0.7, 2.1, 16)
func trnacht(teil := 0) -> void: _trlicht(19, ["bett1"]); l.daunela.zahm(); await put(2, 5.4, 108, 0.0); l.story.gute_nacht(); await rolle(1.4 + teil * 29.0, 2.4, 12)
func trwache() -> void: await put(0, 14.2, -50, PI); await sec(0.3); l.story.bettor(l.get_node("Bettor")); await rolle(0.6, 2.2, 12)
func trintro(teil := 0) -> void: var d: Daunela = l.daunela; d._seen = true; await put(d.home.x, d.home.y + 0.2, d.home.z + 8.0, PI); Game.state = Game.State.CUTSCENE; l.story.boss_intro(d); await rolle(0.8 + teil * 22.0, 2.0, 12)
func trdown(teil := 0) -> void: var d: Daunela = l.daunela; d._seen = true; await put(d.home.x, d.home.y + 0.2, d.home.z + 8.0, PI); Game.state = Game.State.CUTSCENE; d.st = Daunela.K.DEAD; d._sb.disabled = true; l.story.boss_down(d); await rolle(0.8 + teil * 26.0, 2.3, 12)
func cyankunft(teil := 0) -> void: Game.flags.erase("cyber_da"); l.story.ankunft(); await rolle(1.4 + teil * 30.0, 2.45, 12)
func cynach() -> void: _cylicht(5); await put(-90, 4.4, 40, 0.0); await sec(0.4); l.story.nachmacher(); await rolle(0.8, 2.2, 12)
func cydurch() -> void: _cylicht(10); await put(-20, 4.4, 60, 0.0); await sec(0.3); l.story.durchsage(); await rolle(0.8, 1.7, 9)
func cyfire() -> void: _cylicht(10); await put(62, 5.2, -23, PI); await sec(0.3); l.story.firewall(l.get_node("Turmtuer")); await rolle(0.6, 2.2, 12)
func cyintro(teil := 0) -> void: l.kopirr._seen = true; await put(62, 60.2, -32, PI); Game.state = Game.State.CUTSCENE; l.story.boss_intro(l.kopirr); await rolle(0.8 + teil * 22.0, 1.75, 12)
func cydown(teil := 0) -> void: _cylicht(12); l.kopirr._seen = true; await put(62, 60.2, -32, PI); Game.state = Game.State.CUTSCENE; l.kopirr.st = Kopirr.K.DEAD; l.story.boss_down(l.kopirr); await rolle(0.8 + teil * 30.0, 2.5, 12)
func cyfest(teil := 0) -> void: _cylicht(17); Game.lights.cyber.append("turm1"); l.kopirr.zahm(); await put(66, 5.2, 14, PI); l.story.eroeffnung(); await rolle(1.4 + teil * 30.0, 2.5, 12)
func _heimstand() -> void: Game.flags.merge({"zehn": true, "hilferuf": true, "show": true, "gezeigt": 12, "zirkus_da": true, "gezeigt_zirkus": 12, "zirkus_fertig": true}); Game.lights["suess"] = Lichter.alle("suess").slice(0, 12).map(func(i: Dictionary) -> String: return i.id); Game.lights["zirkus"] = Lichter.alle("zirkus").slice(0, 12).map(func(i: Dictionary) -> String: return i.id); Game.intro_done = true; l.zuhause(); l.kette2_an(true); l.kette3_an(true)
func rohr(teil := 0) -> void: _heimstand(); l.story.begin(); l.story.fernrohr(l.boden_an(Level.HOF)); await rolle(0.8 + teil * 30.0, 2.5, 12)
func besuch(teil := 0) -> void: _heimstand(); Game.flags.merge({"fernrohr": true, "cyber_da": true, "bin_fest": true}); Game.lights["cyber"] = Lichter.alle("cyber").slice(0, 17).map(func(i: Dictionary) -> String: return i.id); Game.kam_von = "cyber"; l.story.heimkehr(); await rolle(0.8 + teil * 30.0, 2.5, 12)
func _heimlicht(t: int, a: int) -> void: _heimstand(); Game.flags.merge({"fernrohr": true, "cyber_da": true, "bin_fest": true, "bin_fertig": true, "besucher": true, "traum_da": true, "gezeigt_cyber": 17}); Game.lights["cyber"] = Lichter.alle("cyber").slice(0, 17).map(func(i: Dictionary) -> String: return i.id); Game.lights["traum"] = Lichter.alle("traum").slice(0, t).map(func(i: Dictionary) -> String: return i.id); Game.lights["aqua"] = Lichter.alle("aqua").slice(0, a).map(func(i: Dictionary) -> String: return i.id); l.ketten()
func geschafft(teil := 0) -> void: _heimlicht(21 if teil == 0 else 0, 0 if teil == 0 else 22); Game.flags[["traum_fest", "aqua_fest"][teil]] = true; Game.kam_von = ["traum", "aqua"][teil]; l.story.heimkehr(); await rolle(4.6, 2.9, 12)
func inselbild() -> void:
	l.story._hoch_oben(); var i: Lichtinsel = l.story.insel; i.alle(1.0); l.look.mood("hoch"); l.story._stab.visible = false; Game.hud.visible = false; var o: Vector3 = i.global_position; l.story.begin(); l.story.c.make_current(); await sec(0.5)
	for q: Array in [[Vector3(78, -20, 74), Vector3(0, -14, 0)], [Vector3(62, -30, 66), Vector3(0, 0, 0)], [Vector3(31, 11, 30), Vector3(0, 15, 0)], [Vector3(-34, -62, 52), Vector3(0, -40, 0)], [Vector3(40, 17, 46), Vector3(0, 19, 0)], [Vector3(-95, 12, 70), Vector3(0, -6, 0)]]: l.story.c.shot(o + q[0], o + q[1], o + q[0], o + q[1], 1.0, 50, {"hand": 0.0}); await sec(0.4); await snap()
func rakete(teil := 0) -> void: _heimlicht(21, 22); Game.flags.merge({"traum_fest": true, "aqua_fest": true, "aqua_da": true, "gezeigt_traum": 21, "gezeigt_aqua": 22}); Game.kam_von = "aqua"; l.story.heimkehr(); await rolle(5.0 + teil * 30.0, 2.45, 12)
func ballonfahrt() -> void: _heimstand(); Game.flags["fernrohr"] = true; Game.mover = _bleib; await put(9.6, 15.4, -134.6); l.story.abfahrt("cyber"); await rolle(0.6, 0.8, 9)
## Papier der Bin-Bin-Insel: Karte, Reisekarte, Ladebilder, Laden, neue Sachen an Nilo
func cypapier(teil := 0) -> void:
	Game.flags.merge({"suess_da": true, "zehn": true, "zirkus_da": true, "show": true, "zirkus_fertig": true, "fernrohr": true, "cyber_da": true}); Game.intro_done = true; for i in 8: Game.add_light("cyber", Lichter.alle("cyber")[i * 3].id)
	Game.tips.assign(["cyber:bucht1", "cyber:turm2", "cyber:see4"]); await sec(0.3); Game.set_device("key")
	var ui := func() -> void:
		RenderingServer.render_loop_enabled = true; get_viewport().disable_3d = true
		for i in 3: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s_%02d.png" % [out, tag, n]); n += 1
	if teil == 0:
		await put(60, 5.2, 10, PI); await sec(0.6); Game.hud.karte.oeffne(); await sec(0.5); await ui.call(); Game.hud.karte._scroll.scroll_vertical = 99999; await sec(0.2); await ui.call(); Game.hud.karte.schliesse(); Game.world = "zirkus"; Game.hud.karte.oeffne("reise"); await sec(0.5); await ui.call(); Game.hud.karte.schliesse(); Game.world = "cyber"; Game.state = Game.State.CUTSCENE
		for q: Array in [["insel", "cyber"], ["cyber", "suess"], ["zirkus", "cyber"]]: Game.hud._fahrt.zeige(q[0], q[1]); Game.hud._fahrt.fortschritt(0.6); await sec(1.2); await ui.call(); Game.hud._fahrt.visible = false; await frames(2)
	else:
		var q: Laden = l.get_node("Laden"); var m := q.matte(); Game.buttons = 500; await put(m.x, m.y + 0.2, m.z); await sec(2.0); var z := Game.hud.laden._liste.get_children(); (z[0] as Button).grab_focus(); await sec(1.0); await snap(); z[0].pressed.emit(); (z[1] as Button).grab_focus(); await sec(1.0); z[1].pressed.emit(); await sec(0.8); await snap(); Game.hud.laden.schliesse(); await sec(1.0); var f := q.global_basis.z; await put(m.x + f.x * 5, m.y + 0.3, m.z + f.z * 5, 0.6); Game.move_touch = Vector2(0.4, 1); await sec(0.35); await snap(); stop(); await sec(0.12); await snap()

## Karten der beiden neuen Welten mit allen Laternen und der Haelfte der Lichter, Reisekarte, Ladebilder
func _papier33() -> void:
	var w := Game.world; Game.flags.merge({"suess_da": true, "zehn": true, "zirkus_da": true, "show": true, "zirkus_fertig": true, "fernrohr": true, "cyber_da": true, "bin_fest": true, "bin_fertig": true, "besucher": true, "traum_da": true, "aqua_da": true}); Game.intro_done = true; for i in Lichter.zahl(w): if i % 2 == 0: Game.add_light(w, Lichter.alle(w)[i].id)
	for i in Lichter.zahl(w): Game.tips.append(w + ":" + Lichter.alle(w)[i].id)
	for q: Checkpoint in l.laternen(): q.lit = true
	await sec(0.3); Game.set_device("key")
	var ui := func() -> void:
		RenderingServer.render_loop_enabled = true; get_viewport().disable_3d = true
		for i in 3: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s_%02d.png" % [out, tag, n]); n += 1; RenderingServer.render_loop_enabled = false
	await put(l.laternen()[0].platz().x, l.laternen()[0].platz().y + 0.2, l.laternen()[0].platz().z, PI); await sec(0.6); var k := Game.hud.karte; k.oeffne(); await sec(0.5); await ui.call()
	for t: float in [0.35, 0.99]: k._scroll.scroll_vertical = int(k._scroll.get_v_scroll_bar().max_value * t); await sec(0.2); await ui.call()
	k.schliesse(); await sec(0.3); k.oeffne("reise"); await sec(0.5); await ui.call(); k.schliesse(); Game.state = Game.State.CUTSCENE
	for q: String in (["insel", "suess", "zirkus", "cyber", "aqua"] if w == "traum" else ["insel"]): Game.hud._fahrt.zeige(w, q); Game.hud._fahrt.fortschritt(0.7); await sec(1.3); await ui.call(); Game.hud._fahrt.visible = false; await frames(2)
	RenderingServer.render_loop_enabled = true
func aqpapier() -> void: await _papier33()
func trpapier() -> void: await _papier33()

# ---------------------------------------------------------------- Aquarialand
func _aqlicht(k: int, dazu: Array = []) -> void: Game.lights["aqua"] = (Lichter.alle("aqua").slice(0, k).map(func(i: Dictionary) -> String: return i.id) + dazu); l.stand(k, 0.0)
func aqankunft(teil := 0) -> void: _aqlicht(0); Game.flags.erase("aqua_da"); l.story.ankunft(); await rolle(1.4 + teil * 30.0, 2.45, 12)
func aqklarer() -> void: _aqlicht(6); await put(0, 20, 30); l.story.klarer(); await rolle(1.0, 2.7, 16)
func aqmusik(teil := 0) -> void: _aqlicht(12); await put(0, 20, 30); l.story.musikstunde(); await rolle(1.0 + teil * 30.0, 2.45, 12)
func aqrad() -> void: _aqlicht(14); Game.flags["rad"] = true; await put(-10, 10, -64, PI); l.story.rad(l.get_node("Filterrad")); await rolle(0.6, 1.8, 12)
func aqintro(teil := 0) -> void: _aqlicht(16); await put(-10, 8, -160, PI); l.oktavia.st = Oktavia.K.WAKE; l.story.boss_intro(l.oktavia); await rolle(0.8 + teil * 29.0, 2.4, 12)
func aqdown(teil := 0) -> void: _aqlicht(16); await put(-10, 8, -160, PI); l.oktavia.st = Oktavia.K.DEAD; l.story.boss_down(l.oktavia); await rolle(0.8 + teil * 31.0, 2.55, 12)
func aqkonzert(teil := 0) -> void: _aqlicht(20, ["orgel1"]); Game.flags["rad"] = true; await put(0, 20, 30); l.oktavia.zahm(); l.story.konzert(); await rolle(0.8 + teil * 30.0, 2.45, 12)
## Handy-Anzeige: an Land, im Wasser, mit Schwung, mit der Hupe, im Filterwerk und im Orgelsaal
func aqfinger() -> void:
	_aqlicht(16); Game.intro_done = true; _mit(true); Game.set_device("touch"); await put(2, 41.2, 62, 0); await sec(1.2); await snap()
	await put(2, 9, 44, 0); await sec(0.8); Input.action_press("move_forward"); await sec(0.5); await snap(); press("pound"); await sec(0.22); await snap(); rel("pound"); Input.action_release("move_forward")
	await sec(0.5); press("gadget"); await sec(0.16); await snap(); rel("gadget"); await put(30, 7, 54, 0); await sec(0.8); await snap(); await put(-10, 5, -110, 0); await sec(0.8); await snap()
func aqabfahrt() -> void: await put(3, 41, 64, 0); l.story.abfahrt("insel"); await rolle(0.5, 0.5, 9)
