class_name StoryCyber
extends Regie
## Bin-Bin-Insel: Ankunft in der Wolke, Wachtmeister Blinkert, Kopirr und das Fest vor der Spielhalle.

const DACH := Vector3(62, 60, -39)
var _alt := {}                                ## Bewohner, die gerade mitspielen: Knoten -> [Ort, Blick]
var _da: Array[Node] = []                     ## nur fuer eine Szene aufgebaut
var _tw: Array[Tween] = []

# ---------------------------------------------------------------- Mitspieler
func _an(k: Volk, ort: Vector3, yaw: float, a := "idle") -> Volk:
	if not _alt.has(k): _alt[k] = [k.global_position, k._heim, k.process_mode]
	k.set_process(false); k.process_mode = Node.PROCESS_MODE_ALWAYS; k._a.active = true; k.global_position = ort; _dreh(k, yaw); k._cur = ""; k.play(a); return k
func _holen(n: String, ort: Vector3, yaw: float, a := "idle") -> Volk: return _an(l.get_node(n) as Volk, ort, yaw, a)
func _dreh(k: Volk, yaw: float) -> void: k._heim = yaw; k._yaw = yaw; k._m.rotation.y = yaw
func _heim() -> void:
	for k: Volk in _alt: var q: Array = _alt[k]; k.global_position = q[0]; _dreh(k, q[1]); k.process_mode = q[2]; k.set_process(true); k._cur = ""; k.play(k.laune)
	_alt.clear()
	for n in _weggeraeumt: if is_instance_valid(n): n.visible = true
	_weggeraeumt.clear()
func _gast(modell: String, ort: Vector3, yaw: float, gross := 1.0, an := "") -> Node3D:
	var n := Ent.glb(modell); l.add_child(n); n.global_position = ort; n.rotation.y = yaw; n.scale = Vector3.ONE * gross; _da.append(n); if an != "": _spiel(n, an)
	return n
## Kopirrs Automat; auf dem Bildschirm grinst er selbst
static func automat() -> Node3D:
	var n := Ent.glb("kopirr_automat"); var m := n.find_child("schirm0", true, false) as MeshInstance3D
	if m: m.set_instance_shader_parameter("bild", 12.0); m.set_instance_shader_parameter("takt", 0.7); m.set_instance_shader_parameter("zahl", 2.0)
	return n
func _spiel(n: Node3D, a: String, sp := 1.0, dann := "") -> void:
	var q := n.find_child("AnimationPlayer", true, false) as AnimationPlayer; if q == null or not q.has_animation(a): return
	q.stop(true); q.play(a, 0.1, sp); if dann != "": q.queue(dann)
func _abbau() -> void:
	for t in _tw: if t: t.kill()
	_tw.clear(); for n in _da: if is_instance_valid(n): n.queue_free()
	_da.clear()
## Gegner in der Naehe verschwinden fuer die Dauer der Szene
var _weggeraeumt: Array[Node3D] = []
func _weg(ort: Vector3, r: float) -> void:
	for n in l.find_children("*", "Node3D", true, false):
		if (n is Laserauge or n is Virling or n is Wischer or n is Popup_) and n.global_position.distance_to(ort) < r and n.visible: _weggeraeumt.append(n); n.visible = false
func _fest(v: Vector3) -> Vector3:
	var h := l.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(v + Vector3.UP * 1.6, v + Vector3.DOWN * 4.0, 1)); return Vector3(v.x, h.position.y, v.z) if h else v
func _licht(ort: Vector3, farbe: Color, e := 2.0, weit := 8.0) -> OmniLight3D: var o := OmniLight3D.new(); o.omni_range = weit; o.light_color = farbe; o.light_energy = e; l.add_child(o); o.global_position = ort; _da.append(o); return o
static func _zu(a: Vector3, b: Vector3) -> float: return atan2(b.x - a.x, b.z - a.z)
## Kopirr teilt sich vor laufender Kamera
func _puff(ort: Vector3, k := 1.6) -> void: Fx.burst("pixel", ort, k); snd("pixel", 0)

# ---------------------------------------------------------------- Ankunft
func ankunft() -> void:
	begin(); Game.hud.black(1.0, 0.0); Sfx.music("cyber", 1.5); l.ballons(true); var o := Vector3(-34, 25, 216); var z := Vector3(-60, 13, 134); var f := (z - o).normalized(); var s := f.cross(Vector3.UP).normalized(); var bt := im_boot(o, z, 21.0); p.funke.stage(o + f * 3.0 + Vector3.UP * 1.9, 3.0, true)
	var rel := Basis(Vector3.UP, atan2(f.x, f.z)); c.shot(rel * Vector3(-3.4, 0.9, 5.6), rel * Vector3(0.0, 1.9, 0.0), rel * Vector3(-2.3, 1.1, 4.6), rel * Vector3(0.0, 1.45, 0.0), 4.6, 46, {"on": l.boat, "blur": 0.04, "hand": 1.3, "fill": 0.6}); Game.hud.black(0.0, 1.2); await w(1.3); await say("Hier drin ist es ja mitten in der Nacht!", 0.5); p.act("look", 0.3); p.funke.stage(o + f * 13.0 + Vector3.UP * 1.6, 3.0)
	c.shot(rel * Vector3(2.6, 2.9, -8.4), rel * Vector3(0.6, 2.8, 4.0), rel * Vector3(3.6, 3.7, -9.2), rel * Vector3(1.2, 1.6, 6.0), 5.4, 54, {"on": l.boat}); await w(0.9); await say("Funke, guck mal! Da unten ist eine richtige Stadt!", 0.8)
	c.shot(Vector3(-150, 62, 128), Vector3(-10, 4, -10), Vector3(-118, 52, 140), Vector3(6, 8, -14), 6.0, 50); await w(0.8); Game.hud.card("BIN-BIN-INSEL", "Mitten in der Datenwolke"); await w(4.6)
	# Wachtmeister Blinkert am Anleger haengt
	if bt: bt.kill()
	l.boat_at(Vector3(-86, 0.3, 101.0), -PI / 2); l.lantern(0.0); var k: Volk = l.get_node("Blinkert"); var kp := _fest(Vector3(-88.4, 3, 84.0)); var g := _fest(Vector3(-86.6, 3, 87.6)); var d := kp - g; d.y = 0; d = d.normalized(); s = d.cross(Vector3.UP); _an(k, kp, _zu(kp, g), "haenger"); p.stage(g, _zu(g, kp)); p.act("idle"); p.funke.stage(g - s * 1.0 + Vector3.UP * 1.5, 5.0, true)
	c.shot(g - d * 3.4 + s * 1.7 + Vector3.UP * 1.9, kp + Vector3.UP * 1.3, g - d * 2.2 + s * 1.2 + Vector3.UP * 1.6, kp + Vector3.UP * 1.25, 5.0, 42, {"blur": 0.06, "fill": 0.5}); await w(0.8); snd("kurzschluss", -10); await say("Ha-ha-ha-halt! Wer-wer-wer sind Sie-sie-sie?", 0.4, "blinkert")
	c.shot(kp + d * 0.3 + s * 1.4 + Vector3.UP * 1.3, g + Vector3.UP * 0.92, kp + s * 1.2 + Vector3.UP * 1.25, g + Vector3.UP * 0.95, 3.6, 38, {"blur": 0.12, "fill": 0.5}); p.act("notice", 0.1); await w(0.3); await say("Ich bin Nilo. Geht es dir nicht gut?", 0.3)
	c.shot(kp - d * 2.9 - s * 0.9 + Vector3.UP * 1.55, kp + Vector3.UP * 1.25, kp - d * 2.5 - s * 0.7 + Vector3.UP * 1.5, kp + Vector3.UP * 1.3, 12.0, 40, {"blur": 0.10, "fill": 0.55}); await say("Mo-mo-moment bitte-bitte.", 0.0, "blinkert"); snd("klopf", 0); k.play("idle"); Fx.burst("funken", kp + Vector3.UP * 2.1, 0.8); await w(0.5); k.play("talk"); await say("So, jetzt geht es wieder. Wachtmeister Blinkert, Antivirus-Einheit null.", 0.2, "blinkert"); k.play("sorge"); await say("Tut mir leid, wir hängen hier zurzeit alle. Das kommt von diesen Glühbirnen.", 0.3, "blinkert")
	c.shot(g + d * 1.7 - s * 0.9 + Vector3.UP * 1.05, g + Vector3.UP * 0.92, g + d * 1.4 - s * 0.7 + Vector3.UP * 1.05, g + Vector3.UP * 0.94, 3.6, 40, {"blur": 0.12, "fill": 0.5}); p.act("schreck", 0.1); await say("Glühbirnen? Die gehören bestimmt zu unserem Leuchtturm!", 0.3)
	c.shot(kp - d * 2.6 + s * 1.0 + Vector3.UP * 1.45, kp + Vector3.UP * 1.3, kp - d * 2.3 + s * 0.9 + Vector3.UP * 1.45, kp + Vector3.UP * 1.32, 11.5, 40, {"blur": 0.10, "fill": 0.55}); k.play("talk"); await say("Die sind beim Sturm durch die Wolke gefallen. Sobald eine in der Nähe ist, spinnen meine Leute.", 0.2, "blinkert"); await say("Und keiner passt mehr auf den Virus auf! Der kopiert uns die halbe Stadt voll.", 0.3, "blinkert")
	# Kopirr sieht von einem Dach aus zu
	var v := Vector3(47.0, 22.2, 33.6); var ko := _gast("kopirr", v, 0.35, 0.62, "wink"); var kl := _licht(v + Vector3(1.6, 3.2, 3.6), Color(1.0, 0.55, 0.85), 3.0, 9.0); c.shot(v + Vector3(2.6, 1.5, 7.4), v + Vector3.UP * 1.3, v + Vector3(2.0, 1.4, 6.0), v + Vector3.UP * 1.4, 6.6, 44, {"blur": 0.05}); await w(0.5); snd("kopirr_ruf", -2); await say("Hallo! Hallo! Jetzt sind wir schon drei!", 0.0, "kopirr"); _spiel(ko, "lach"); snd("kopirr_lach", -2)
	for i in 2: var q := v + Vector3(-2.3 + 4.6 * i, 0, -0.6); _puff(q + Vector3.UP * 1.2, 1.4); _gast("kopirr", q, 0.35, 0.62, "lach"); await w(0.35)
	await w(1.3); kl.light_energy = 0.0; _abbau(); p.funke.stage(g + s * 1.0 + d * 0.3 + Vector3.UP * 1.3, 5.0, true)      # rechts neben Nilo, nicht zwischen Kamera und Blinkert
	c.shot(g - d * 2.3 - s * 1.6 + Vector3.UP * 1.6, (g + kp) / 2 + Vector3.UP * 1.05, g - d * 1.9 - s * 1.3 + Vector3.UP * 1.5, (g + kp) / 2 + Vector3.UP * 1.1, 17.0, 42, {"blur": 0.07, "fill": 0.55}); p.act("idle", 0.2); k.play("idle"); await say("Dann sammle ich die Birnen ein, die brauche ich sowieso. Und ihr könnt wieder arbeiten!", 0.3); k.play("jubel"); await say("Das würdest du machen? Das wäre großartig!", 0.2, "blinkert"); k.play("talk"); await say("Geh am besten zuerst zu Frau Register in die Datenbank, immer geradeaus nach Norden.", 0.2, "blinkert"); await say("Sie hat ein Gerät, das zu deinem kleinen Roboter passt.", 0.3, "blinkert")
	Game.flags["cyber_da"] = true; Game.save_game(); Game.changed.emit(); p.stage(g, _zu(g, kp)); Game.cam.snap(p.yaw + PI); _heim(); finish(1.0)

# ---------------------------------------------------------------- Unterwegs
## Nach fuenf Lichtern taucht Kopirr neben Nilo auf und macht ihn nach
func nachmacher() -> void:
	begin(); var g := p.floor_point(); var fw := freier_winkel(g, Game.cam.yaw + 0.5, [Vector3(1.0, 1.5, 5.2), Vector3(-1.6, 1.3, 3.6)]); var yaw: float = fw.yaw; var nk: float = fw.k; var r := Basis(Vector3.UP, yaw); var a := g + r * Vector3(-0.9, 0, 0); a = _fest(a); var b := _fest(g + r * Vector3(1.15, 0, -0.1)); if absf(b.y - g.y) > 1.2: b.y = g.y
	if absf(a.y - g.y) > 0.6: a = g; b = g + r * Vector3(1.7, 0, 0)
	p.stage(a, yaw); p.play("idle", 0.2); p.funke.stage(a + r * Vector3(-0.7, 1.4, 0.2), 5.0); Sfx.music("", 0.8)
	c.shot(g + r * Vector3(1.0 * nk, 1.5, 5.2 * nk), g + Vector3.UP * 0.95, g + r * Vector3(0.6 * nk, 1.3, 4.5 * nk), g + Vector3.UP * 0.95, 9.0, 44, {"blur": 0.07, "fill": 0.5}); await w(0.6); _puff(b + Vector3.UP * 0.9, 1.6); var ko := _gast("kopirr", b, yaw - 0.5, 0.42, "wink"); p.act("schreck", 0.05); snd("kopirr_ruf", 0); await w(0.7); p.yaw = yaw + 1.1; p.play("idle", 0.2); _spiel(ko, "talk"); ko.rotation.y = yaw - 1.0
	await say("He du! Du klaust mir ja die ganzen Birnen!", 0.2, "kopirr"); await say("Die gehören dir doch gar nicht. Bist du der Virus?", 0.3)
	c.shot(g + r * Vector3(0.3 * nk, 0.95, 3.6 * nk), b + Vector3.UP * 0.75, g + r * Vector3(0.6 * nk, 0.95, 3.1 * nk), b + Vector3.UP * 0.75, 9.0, 40, {"blur": 0.10, "fill": 0.55}); _spiel(ko, "jubel"); await say("Ich bin Kopirr! Und jetzt pass mal auf, das kann ich richtig gut.", 0.1, "kopirr")
	_puff(b + Vector3.UP * 0.6, 1.6); ko.visible = false; var n := _doppelt(b, yaw - 0.2); await w(0.5); _spiel(n, "wave"); await say("Hallo, ich bin Nilo und sammle Birnen!", 0.3, "kopirr")
	c.shot(g + r * Vector3(-0.2 * nk, 1.15, 4.6 * nk), g + Vector3.UP * 0.85, g + r * Vector3(0.1 * nk, 1.1, 4.0 * nk), g + Vector3.UP * 0.9, 10.0, 42, {"blur": 0.08, "fill": 0.5}); p.act("achseln", 0.2); await say("So rede ich doch gar nicht!", 0.2); p.play("idle", 0.3); _spiel(n, "win"); snd("kopirr_lach", 0); await say("Doch, ganz genau so! Komm auf den höchsten Turm, dann spielen wir weiter!", 0.3, "kopirr"); _puff(b + Vector3.UP * 0.6, 2.0); n.visible = false; await w(1.0)
	_abbau(); Sfx.music(l.lied, 1.0); Game.cam.snap(yaw + PI * 0.0); finish(0.9)
## Nilo in falschen Farben
func _doppelt(ort: Vector3, yaw: float) -> Node3D:
	var n := _gast("nilo", ort, yaw, p.model.scale.x, "idle"); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(1.0, 0.12, 0.75, 0.34); m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	for q: Node in n.find_children("*", "MeshInstance3D", true, false): (q as MeshInstance3D).material_overlay = m
	return n
## Zehn Lichter: Durchsage vom Serverturm
func durchsage() -> void:
	begin(); p.stage(p.global_position, p.yaw); p.play("idle", 0.2); var t := Vector3(62, 5, -29.4); snd("glocke", -8, 1.3)
	c.shot(Vector3(63, 14, 34), Vector3(62, 26, -40), Vector3(62.6, 11, 24), Vector3(62, 42, -40), 5.4, 56); await w(0.5); await say("Achtung, eine Durchsage! Hier spricht Wachtmeister Blinkert!", 0.4, "blinkert")
	for e: Einheit in get_tree().get_nodes_in_group("einheiten"): if e.global_position.distance_to(t) < 12.0: _an(e, e.global_position, 0.0, "jubel")
	var k := _holen("Blinkert", Vector3(63.8, 5, -25.0), 0.0, "talk"); c.shot(Vector3(65.6, 6.5, -18.6), Vector3(62.4, 6.6, -28), Vector3(64.6, 6.4, -20.4), Vector3(62.6, 6.5, -28), 6.8, 44, {"blur": 0.04, "fill": 0.4}); await say("Wir sind wieder genug Einheiten für die Firewall. Nilo, komm bitte zum Serverturm!", 0.5, "blinkert"); k.play("idle"); _heim(); finish(0.9)

# ---------------------------------------------------------------- Vor dem Turm
func firewall(t: Turmtuer) -> void:
	begin(); var o := t.global_position; var g := _fest(o + Vector3(0.6, 0, 6.2)); p.stage(g, PI); p.act("idle"); p.funke.stage(g + Vector3(-0.9, 1.3, 0.5), 5.0, true); var kp := _fest(o + Vector3(-1.9, 0, 4.4)); var k := _holen("Blinkert", kp, _zu(kp, g), "talk"); var ein: Array[Volk] = []
	for i in 3: var q := Vector3(o.x - 2.2 + 2.2 * i, g.y, o.z + 1.7); ein.append(_holen("Einheit%d" % [7, 9, 8][i], q, PI, "idle"))
	c.shot(g + Vector3(2.9, 1.9, 3.0), kp + Vector3(0.6, 1.2, 0), g + Vector3(2.3, 1.7, 2.3), kp + Vector3(0.6, 1.25, 0), 9.5, 44, {"blur": 0.06, "fill": 0.55}); await w(0.5); await say("Da bist du ja! Wir schalten die Firewall jetzt alle zusammen ab.", 0.2, "blinkert"); await say("Der Virus sitzt oben auf dem Dach. Pass auf, der schummelt!", 0.3, "blinkert")
	c.shot(g + Vector3(-1.5, 1.1, -1.9), g + Vector3.UP * 0.95, g + Vector3(-1.2, 1.05, -1.6), g + Vector3.UP * 0.95, 3.0, 40, {"blur": 0.12, "fill": 0.55}); await say("Kommst du nicht mit hoch?", 0.2)
	c.shot(kp + Vector3(1.6, 1.5, 2.2), kp + Vector3.UP * 1.25, kp + Vector3(1.3, 1.45, 1.9), kp + Vector3.UP * 1.28, 7.6, 40, {"blur": 0.10, "fill": 0.55}); k.play("sorge"); await say("Lieber nicht. Gestern hat er mich viermal kopiert, und keiner wusste mehr, wer der echte Blinkert ist.", 0.3, "blinkert"); _dreh(k, PI); k.play("talk")
	c.shot(o + Vector3(1.5, 1.5, 8.6), o + Vector3(0, 2.2, 0), o + Vector3(0.9, 1.7, 7.6), o + Vector3(0, 2.5, 0), 6.0, 50); await say("Alle bereit? Eins, zwei, drei!", 0.0, "blinkert"); for e in ein: e.play("jubel")
	k.play("jubel"); t.auf(); c.kick(0.6); Game.buzz(120, 0.7); await w(2.2); p.act("win", 0.15); snd("nilo_happy", -4); await w(0.9); _heim(); p.stage(g, PI); Game.cam.snap(0.0); finish(0.9)

# ---------------------------------------------------------------- Kopirr auf dem Dach
func boss_intro(b: Kopirr) -> void:
	begin(); var o := b.home; var g := o + Vector3(0, 0, 7.4); var d := Vector3.BACK; var s := d.cross(Vector3.UP); p.stage(g, PI); p.play("idle", 0.2); p.funke.stage(g + Vector3(-1.1, 1.5, 0.3), 5.0, true); Sfx.music("", 0.5); b.global_position = o; b._yaw = 0.5; b._m.rotation.y = 0.5; b._neu("tanz")
	c.shot(g + Vector3(1.6, 1.5, 3.2), o + Vector3.UP * 2.1, g + Vector3(1.1, 1.2, 1.9), o + Vector3.UP * 2.2, 3.4, 48, {"blur": 0.05}); await w(1.6); snd("kopirr_ruf", 2); b._neu("jubel"); b._yaw = 0.0; b._m.rotation.y = 0.0; await w(0.9)
	c.shot(o + Vector3(-1.9, 1.5, 7.2), o + Vector3.UP * 2.3, o + Vector3(-1.5, 1.7, 6.2), o + Vector3.UP * 2.4, 4.6, 46, {"blur": 0.06, "fill": 0.3}); await say("Da bist du ja! Ich warte schon den ganzen Tag auf dich!", 0.3, "kopirr")
	c.shot(g + Vector3(-1.6, 1.1, -2.0), g + Vector3.UP * 0.95, g + Vector3(-1.3, 1.05, -1.7), g + Vector3.UP * 0.95, 5.2, 40, {"blur": 0.12, "fill": 0.5}); p.act("idle", 0.2); await say("Du musst damit aufhören! Die Leute finden ihre eigenen Häuser nicht mehr.", 0.4)
	b._neu("talk"); c.shot(o + Vector3(2.2, 1.6, 7.4), o + Vector3.UP * 2.2, o + Vector3(1.4, 1.8, 6.6), o + Vector3.UP * 2.3, 5.0, 48, {"blur": 0.05, "fill": 0.3}); await say("Wieso? Es gibt doch jetzt von allem zwei, das ist doppelt so gut! Guck!", 0.0, "kopirr"); b._neu("wurf", 1.0, "lach")
	c.shot(o + Vector3(0.8, 2.4, 11.0), o + Vector3.UP * 1.9, o + Vector3(0.2, 3.6, 13.2), o + Vector3.UP * 1.6, 4.0, 52, {"ease": "out"}); for i in 6: var q := o + Vector3([-3.6, 3.6, -6.6, 6.6, -9.2, 9.2][i], 0, [-0.6, -0.6, 0.6, 0.6, 2.4, 2.4][i]); _puff(q + Vector3.UP * 1.4, 1.5); _gast("kopirr", q, -q.x * 0.03 + 1.8 * 0.03, 0.8, "lach"); await w(0.17)
	snd("kopirr_lach", 3); await w(1.6)
	c.shot(g + Vector3(1.4, 1.2, 1.9), g + Vector3(0, 1.0, -1.0), g + Vector3(1.2, 1.2, 1.7), g + Vector3(0, 1.0, -1.0), 3.4, 46, {"blur": 0.05, "fill": 0.5}); p.act("schreck", 0.1); await say("Hör auf, das sind schon viel zu viele!", 0.2)
	for n in _da: if n is Node3D: Fx.burst("pixel", (n as Node3D).global_position + Vector3.UP * 1.2, 0.9)
	snd("pixel", 0); _abbau(); b._neu("talk"); c.shot(o + Vector3(-1.6, 1.4, 6.8), o + Vector3.UP * 2.3, o + Vector3(-1.2, 1.5, 6.0), o + Vector3.UP * 2.4, 6.0, 44, {"blur": 0.07, "fill": 0.3}); await say("Dann musst du mich eben besiegen! Aber ich mache die Regeln, und ich fange an!", 0.2, "kopirr")
	c.shot(o + Vector3(1.6, 0.6, 6.3), o + Vector3(-0.5, 2.3, 0), o + Vector3(1.2, 0.7, 5.5), o + Vector3(-0.5, 2.4, 0), 2.3, 56, {"ease": "out", "roll0": -3.0, "roll1": 1.0}); Game.hud.card("KOPIRR", "Macht einfach alles nach"); Sfx.music("kopirr", 0.3); b._neu("lach"); snd("kopirr_lach", 2); c.kick(0.7); await w(2.1); Game.cam.snap(0.0); b.wake(); finish(0.7)

func boss_down(b: Kopirr) -> void:
	begin(); b._raeum(); b._groesse(Kopirr.KLEIN); var o := b.home; b.global_position = o; b._yaw = 0.0; b._m.rotation.y = 0.0; b._neu("schmoll"); var g := o + Vector3(0.9, 0, 3.4); p.stage(g, _zu(g, o)); p.act("idle"); p.funke.stage(g + Vector3(-1.5, 1.2, 0.7), 5.0, true); Sfx.music("memory", 1.0); var h := o + Vector3.UP * 1.25
	c.shot(o + Vector3(3.6, 2.1, 6.2), o + Vector3(0.3, 1.0, 1.0), o + Vector3(2.9, 1.8, 5.4), o + Vector3(0.3, 1.0, 0.8), 4.4, 44, {"blur": 0.06, "fill": 0.4}); await w(1.1); await say("Das war gemein! Du hast mich einfach angehalten, das gilt nicht!", 0.2, "kopirr")
	c.shot(g + Vector3(-1.9, 1.15, -1.5), g + Vector3.UP * 0.95, g + Vector3(-1.6, 1.1, -1.3), g + Vector3.UP * 0.95, 3.6, 40, {"blur": 0.12, "fill": 0.5}); await say("Du hast doch die ganze Zeit geschummelt!", 0.3)
	c.shot(o + Vector3(-1.5, 1.3, 4.0), h, o + Vector3(-1.2, 1.25, 3.4), h, 8.0, 40, {"blur": 0.10, "fill": 0.5}); await say("Weil sonst nie einer mitmacht. Immer wenn ich komme, rennen alle weg.", 0.3, "kopirr"); await say("Da habe ich eben mich selbst kopiert, damit wir wenigstens zu zweit sind.", 0.7, "kopirr")
	# Blinkert und Frau Register kommen mit dem Aufzug
	var ka := o + Vector3(6.4, 0, 1.2); var kr := o + Vector3(8.2, 0, 2.6); var ke := o + Vector3(-2.7, 0, 1.6); var re := o + Vector3(-3.0, 0, 3.6); ka = o + Vector3(-9.0, 0, 5.0); kr = o + Vector3(-10.6, 0, 6.4); var k := _holen("Blinkert", ka, _zu(ka, ke), "walk"); var r := _holen("Register", kr, _zu(kr, re), "walk"); var t := create_tween().set_parallel(); _tw.append(t); t.tween_property(k, "global_position", ke, 2.4); t.tween_property(r, "global_position", re, 2.8); snd("bahn", -6)
	c.shot(ka + Vector3(8.2, 1.6, 4.6), ka + Vector3(1.4, 1.2, 0), ka + Vector3(9.6, 1.5, 3.8), ke + Vector3.UP * 1.2, 3.2, 46, {"blur": 0.04, "fill": 0.3}); for i in 9: snd("step_blech%d" % (i % 3), -6); await w(0.28)
	t.kill(); k.global_position = ke; r.global_position = re; _dreh(k, _zu(ke, o)); _dreh(r, _zu(re, o)); k.play("talk"); r.play("idle"); var km := ke + Vector3.UP * 1.3
	c.shot(ke + Vector3(2.3, 1.55, 0.35), km, ke + Vector3(1.95, 1.5, 0.2), km, 3.6, 42, {"blur": 0.08, "fill": 0.55}); await say("Hände hoch! Virus, du bist verhaftet!", 0.1, "blinkert"); b._neu("autsch", 1.0, "schmoll")
	c.shot(re + Vector3(2.2, 1.6, -0.7), re + Vector3.UP * 1.25, re + Vector3(1.8, 1.55, -0.65), re + Vector3.UP * 1.28, 11.0, 42, {"blur": 0.08, "fill": 0.6}); r.play("talk"); await say("Jetzt warten Sie doch mal, Herr Wachtmeister! Ich habe endlich seine Karteikarte gefunden.", 0.2, "register"); await say("Er stand unter V, direkt bei den Viren. Da hat er aber überhaupt nichts zu suchen!", 0.2, "register")
	var ca := _karte(re + Vector3(0.62, 0.98, -0.42), re + Vector3(2.0, 1.5, -0.95)); snd("karte", -2); c.shot(re + Vector3(2.0, 1.55, -0.95), re + Vector3(0.45, 1.12, -0.34), re + Vector3(1.75, 1.45, -0.85), re + Vector3(0.52, 1.02, -0.36), 4.6, 42, {"blur": 0.05, "fill": 0.9}); await say("Hier steht es schwarz auf weiß: Kopirr, Videospiel, für zwei Spieler.", 0.7, "register"); ca.visible = false
	c.shot(o + Vector3(1.3, 1.2, 3.6), h, o + Vector3(1.0, 1.15, 3.0), h, 5.0, 38, {"blur": 0.11, "fill": 0.55}); b._neu("idle"); await w(0.5); await say("Ein Spiel? Ich bin ein richtiges Spiel?", 0.3, "kopirr"); b._neu("jubel"); snd("kopirr_ruf", 0); await say("Für zwei? Dann muss ja immer jemand mitmachen!", 0.3, "kopirr")
	Sfx.music(l.lied, 1.5); g = o + Vector3(2.4, 0, 1.3); p.stage(g, -0.75); p.funke.stage(g + Vector3(0.9, 1.5, 0.0), 5.0, true); k.global_position = o + Vector3(-2.2, 0, 1.1); _dreh(k, 0.75); r.global_position = o + Vector3(-3.7, 0, 2.0); _dreh(r, 0.75); r.play("jubel")
	c.shot(o + Vector3(0.7, 2.0, 8.0), o + Vector3(-0.6, 1.0, 1.0), o + Vector3(0.2, 1.8, 7.1), o + Vector3(-0.6, 1.05, 1.0), 13.0, 44, {"blur": 0.05, "fill": 0.5}); p.act("win", 0.15); snd("nilo_happy", -4); await say("Dann gehörst du in die Spielhalle! Jojo freut sich bestimmt riesig.", 0.3); k.play("sorge"); await say("Na gut. Aber vorher räumst du die drei Hauptstraßen wieder weg, die du kopiert hast!", 0.2, "blinkert"); b._neu("talk"); await say("Mach ich! Die Birne hier kannst du haben, die war mein Nachtlicht.", 0.3, "kopirr")
	_puff(o + Vector3.UP, 2.2); snd("kopirr_lach", -2); l.fertig("kopirr"); b.zahm(); _abbau(); await w(1.4); _heim(); Game.save_game(); finish(1.0)
## Karteikarte in der Luft vor Frau Registers Hand
func _karte(ort: Vector3, zu: Vector3) -> Node3D:
	var n := Node3D.new(); l.add_child(n); n.global_position = ort; n.look_at(zu, Vector3.UP, true); _da.append(n); var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.78, 0.50, 0.012); m.mesh = b; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(0.93, 0.88, 0.74); mt.roughness = 0.9; m.material_override = mt; n.add_child(m)
	var zeilen: Array = [["KOPIRR", 0.15, 76, Color(0.12, 0.10, 0.16)], ["Virus", 0.03, 58, Color(0.45, 0.42, 0.42)], ["Videospiel", -0.09, 62, Color(0.75, 0.10, 0.16)], ["2 Spieler", -0.19, 44, Color(0.12, 0.10, 0.16)]]
	for q: Array in zeilen: var t := Label3D.new(); t.text = q[0]; t.font = Game.hud.f_big if q[2] > 70 else Game.hud.f_hand; t.font_size = q[2]; t.pixel_size = 0.0018; t.outline_size = 0; t.modulate = q[3]; t.position = Vector3(0, q[1], 0.009); t.shaded = true; n.add_child(t)
	var st := MeshInstance3D.new(); var sb := BoxMesh.new(); sb.size = Vector3(0.20, 0.010, 0.004); st.mesh = sb; var sm := StandardMaterial3D.new(); sm.albedo_color = Color(0.75, 0.10, 0.16); st.material_override = sm; st.position = Vector3(0, 0.028, 0.010); st.rotation.z = 0.06; n.add_child(st); return n

# ---------------------------------------------------------------- Eroeffnung vor der Spielhalle
const PLATZ := Vector3(77.0, 5.0, 17.6)
func eroeffnung() -> void:
	begin(); await dip(1.0, 0.6); Sfx.music("", 0.8); var au := automat(); l.add_child(au); au.global_position = PLATZ + Vector3(0, 0, 2.6); au.rotation.y = PI; _da.append(au); _weg(PLATZ, 26.0); var tu := _gast("tuch_automat", PLATZ + Vector3(0, 0, 2.6), PI); _licht(PLATZ + Vector3(4.2, 5.4, -3.4), Color(1.0, 0.82, 0.62), 2.6, 11.0); _licht(PLATZ + Vector3(-6, 3.4, 0), Color(1.0, 0.25, 0.7), 2.4, 9.0); _licht(PLATZ + Vector3(6, 3.4, 0), Color(0.2, 0.75, 1.0), 2.4, 9.0)
	var bo := _gast("kopirr", PLATZ + Vector3(2.5, 0, 1.9), PI - 0.25, 0.55, "idle"); var j := _holen("Jojo", PLATZ + Vector3(-3.1, 0, 1.0), PI + 0.2, "talk"); var g := _fest(PLATZ + Vector3(0.6, 0, -1.6)); p.stage(g, 0.0); p.act("idle"); p.funke.stage(g + Vector3(0.8, 1.5, 0.2), 5.0, true)
	var gaeste := {"Blinkert": Vector3(-3.4, 0, -1.2), "Register": Vector3(2.7, 0, -1.4), "Volta": Vector3(-1.4, 0, -2.5), "Tippi": Vector3(4.6, 0, 0.2), "Klaus": Vector3(-5.0, 0, 0.6), "Wendel": Vector3(5.8, 0, -1.9), "Bote": Vector3(-6.4, 0, -0.7), "Einheit3": Vector3(7.2, 0, 0.0), "Einheit2": Vector3(-7.4, 0, 1.2), "Einheit1": Vector3(-4.7, 0, -2.6)}; var alle: Array[Volk] = [j]
	for n: String in gaeste: var q: Vector3 = PLATZ + gaeste[n]; q.y = 5.0; alle.append(_holen(n, q, _zu(q, PLATZ + Vector3(0, 0, 2.4)), "idle"))
	c.shot(PLATZ + Vector3(-9.5, 5.6, -3.4), PLATZ + Vector3(0, 1.4, 1.0), PLATZ + Vector3(-5.6, 2.9, -3.6), PLATZ + Vector3(0, 1.6, 1.6), 6.6, 48, {"blur": 0.02}); Game.hud.black(0.0, 0.8); await w(1.4); j.play("jubel"); await say("Kommt alle her! Ich zähle bis drei, und dann ziehe ich das Tuch weg!", 0.2, "jojo")
	c.shot(PLATZ + Vector3(-0.4, 1.7, -3.4), PLATZ + Vector3(0.0, 1.9, 2.4), PLATZ + Vector3(-0.2, 1.7, -2.5), PLATZ + Vector3(0.0, 2.0, 2.4), 3.6, 50); snd("wirbel", -2); await say("Eins, zwei, drei!", 0.0, "jojo"); snd("whoosh", 2); var zieh := create_tween().set_parallel(); _tw.append(zieh); zieh.tween_property(tu, "global_position:y", tu.global_position.y + 3.2, 0.26).set_ease(Tween.EASE_OUT); zieh.tween_property(tu, "global_position:x", tu.global_position.x - 6.0, 0.45).set_delay(0.12).set_ease(Tween.EASE_IN); zieh.tween_property(tu, "scale", Vector3(1.15, 0.30, 1.15), 0.55); zieh.tween_property(tu, "rotation:z", 0.7, 0.55)
	await w(0.5); tu.visible = false; Sfx.play("mus_tusch"); Fx.burst("konfetti", PLATZ + Vector3(0, 4.4, 1.6), 1.6); Game.hud.flash(Color(1.0, 0.6, 0.9), 0.25); for k in alle: k.play("jubel")
	snd("applaus", -2); await w(1.8)
	c.shot(PLATZ + Vector3(1.0, 1.4, -1.6), PLATZ + Vector3(2.4, 1.3, 1.9), PLATZ + Vector3(1.3, 1.35, -1.0), PLATZ + Vector3(2.4, 1.3, 1.9), 5.6, 42, {"blur": 0.08, "fill": 0.5}); _spiel(bo, "jubel"); snd("kopirr_ruf", 0); await say("Da steht ja mein Name drauf! Ist der ganz allein für mich?", 0.3, "kopirr")
	var rg := l.get_node("Register") as Volk; c.shot(PLATZ + Vector3(1.2, 1.6, -4.0), rg.global_position + Vector3.UP * 1.25, PLATZ + Vector3(0.9, 1.6, -3.8), rg.global_position + Vector3.UP * 1.28, 5.0, 42, {"blur": 0.08, "fill": 0.55}); _dreh(rg, PI + 0.7); rg.play("talk"); await say("Selbstverständlich. Bei mir bekommt jeder seinen festen Platz.", 0.4, "register")
	# Die erste Runde
	var bl := l.get_node("Blinkert") as Volk; var bp := PLATZ + Vector3(-0.55, 0, 0.75); bl.global_position = bp; _dreh(bl, 0.0); bl.play("talk"); bo.global_position = PLATZ + Vector3(1.0, 0, 0.9); bo.rotation.y = -0.1; j.global_position = PLATZ + Vector3(-2.4, 0, 0.9); _dreh(j, 1.0); _spiel(bo, "talk"); Sfx.music("spiel", 0.5); rg.global_position = PLATZ + Vector3(-3.9, 0, -0.5); _dreh(rg, 0.9); var zs := _fest(PLATZ + Vector3(2.9, 0, 0.5)); p.stage(zs, -1.2); p.funke.stage(zs + Vector3(0.9, 1.5, 0.3), 5.0, true)
	c.shot(PLATZ + Vector3(1.2, 2.3, -3.6), PLATZ + Vector3(0.4, 1.45, 1.2), PLATZ + Vector3(0.9, 2.1, -3.0), PLATZ + Vector3(0.4, 1.45, 1.2), 11.0, 44, {"blur": 0.05, "fill": 0.45}); await say("Ich spiele zuerst. Ich muss ja prüfen, ob das Gerät auch sicher ist.", 0.2, "blinkert"); for i in 5: snd("spiel_punkt", -6, 0.9 + i * 0.08); await w(0.17)
	snd("spiel_aus", -4); _spiel(bo, "lach"); await say("Gewonnen! Eins zu null für mich!", 0.2, "kopirr"); bl.play("sorge"); await say("Das ging viel zu schnell! Ich will noch mal!", 0.3, "blinkert")
	# Alle tanzen
	for k in alle: k.play("jubel")
	_spiel(bo, "tanz"); p.stage(g, PI); p.act("win", 0.15); snd("nilo_happy", -3); snd("applaus", 0); c.shot(PLATZ + Vector3(-2.4, 1.6, -4.0), PLATZ + Vector3(1.0, 1.4, 0.4), PLATZ + Vector3(1.6, 2.2, -4.0), PLATZ + Vector3(0.0, 1.6, 0.6), 4.6, 54, {"blur": 0.02}); for i in 6: Fx.burst("konfetti", PLATZ + Vector3(randf_range(-6, 6), 5.0, randf_range(-2, 2)), 1.2); await w(0.7)
	c.shot(Vector3(64, 9, 30), Vector3(63, 24, -30), Vector3(64, 24, 46), Vector3(62, 34, -34), 5.0, 54, {"ease": "io"}); await w(4.6)
	# Post fuer Mira
	var u := l.get_node("Bote") as Volk; g = PLATZ + Vector3(0.4, 0, -2.6); g.y = 5.0; p.stage(g, -0.9); p.act("idle"); rg.global_position = PLATZ + Vector3(3.6, 0, -0.6); _dreh(rg, PI + 0.7); var up := g + Vector3(-1.75, 0, -0.5); u.global_position = up; (l.get_node("Volta") as Volk).global_position = PLATZ + Vector3(5.4, 0, -1.2); (l.get_node("Einheit1") as Volk).global_position = PLATZ + Vector3(6.4, 0, 1.0); bo.global_position = PLATZ + Vector3(2.4, 0, 2.0); _dreh(u, _zu(up, g)); u.play("talk"); p.yaw = _zu(g, up); p.funke.stage(g + Vector3(0.7, 1.5, 0.5), 5.0, true); for k in alle: if k != u: k.play("idle")
	var d := (up - g).normalized(); var s := d.cross(Vector3.UP); c.shot((g + up) / 2 - s * 3.3 + Vector3.UP * 1.5, (g + up) / 2 + Vector3.UP * 1.0, (g + up) / 2 - s * 2.9 + Vector3.UP * 1.4, (g + up) / 2 + Vector3.UP * 1.0, 6.4, 42, {"blur": 0.07, "fill": 0.55}); await say("Warte mal! Du hast doch gesagt, du kommst von einem Leuchtturm, oder?", 0.2, "ulla"); await say("Ja, da wohne ich mit Mira. Warum?", 0.2)
	c.shot(up - d * 2.2 - s * 0.9 + Vector3.UP * 1.0, up + Vector3.UP * 0.68, up - d * 1.9 - s * 0.8 + Vector3.UP * 0.95, up + Vector3.UP * 0.66, 10.5, 40, {"blur": 0.10, "fill": 0.55}); u.play("jubel"); await say("Mira! Genau die suche ich! Für die liegt bei uns seit Jahren eine Postkarte.", 0.2, "ulla"); u.play("talk"); await say("Da steht nur Mira, Leuchtturm drauf, und keiner von uns wusste, wo das ist.", 0.3, "ulla")
	var ka := _postkarte(); p.act("offer", 0.2, 1.2, 0.55); snd("karte", -3); snd("nilo_happy", -5); var g2 := p.global_position; c.shot(g2 + d * 2.3 + s * 0.8 + Vector3.UP * 1.05, g2 + Vector3.UP * 1.1, g2 + d * 1.9 + s * 0.7 + Vector3.UP * 1.05, g2 + Vector3.UP * 1.15, 5.0, 42, {"blur": 0.09, "fill": 0.6}); await say("Die nehme ich ihr mit! Sie bekommt sonst nie Post.", 0.8)
	await dip(1.0, 0.7); ka.queue_free(); _abbau(); _heim(); Game.flags["bin_fest"] = true; Game.save_game(); l.fest_da(); Game.changed.emit(); Sfx.music(l.lied, 1.2); p.stage(_fest(PLATZ + Vector3(0.6, 0, -1.6)), 0.0); Game.cam.snap(PI); Game.hud.black(0.0, 0.6); finish(0.0)
