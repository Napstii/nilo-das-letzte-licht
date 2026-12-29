class_name StoryZirkus
extends Regie
## Zirkus Absurdio: der Direktor am Tor, das Aufwachen, Kasimir und die grosse Vorstellung.

const MITTE := Vector3(0, 8.05, -18)          ## Mitte der Manege
var _spot: SpotLight3D
var _saal: OmniLight3D
var _da: Array[Node3D] = []                   ## nur fuer die Vorstellung aufgebaut
var _tw: Array[Tween] = []

func ankunft() -> void:
	begin(); Game.hud.black(1.0, 0.0); Sfx.music("zirkus", 1.5); var f := Vector3(0, 0, -1); var o := Vector3(9, -0.12, 176); p.play("sit", 0.0); var bt := im_boot(o, o + f * 42.0, 18.0); p.funke.stage(o + Vector3(0, 1.4, -1.5), 4.0, true)
	c.shot(o + Vector3(-3.4, 1.8, 5.4), o + Vector3(0.4, 1.5, -10), o + Vector3(-2.6, 2.1, -9.0), o + Vector3(-3.0, 7.0, -60), 6.6, 44, {"blur": 0.03, "hand": 1.4}); Game.hud.black(0.0, 1.4); await w(1.9); await say("Ist das der Zirkus? Da ist ja alles dunkel.", 0.6)
	c.shot(Vector3(-20, 9.0, 98), Vector3(0, 9.0, 60), Vector3(-7, 13.0, 104), Vector3(0, 13.0, 30), 5.4, 48, {"blur": 0.02}); await w(0.9); Game.hud.card("ZIRKUS ABSURDIO", "Hier geht gerade gar nichts mehr"); await w(4.3)
	# Der Direktor am Tor blinkt immer noch
	if bt: bt.kill()
	var k: Volk = l.get_node("Firlefanz"); var kp := k.global_position; var g := _fest(kp + Vector3(1.5, 0, 3.6)); var d := kp - g; d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP); p.stage(g, atan2(d.x, d.z)); p.act("walk"); p.funke.stage(g + Vector3(0.7, 1.5, 0.3), 5.0, true); l.boat_at(Vector3(8.6, -0.12, 108.4), -PI / 2); l.lantern(0.0)
	k._yaw = atan2(-d.x, -d.z); k._heim = k._yaw; k.play("wave"); var lam := OmniLight3D.new(); lam.omni_range = 7.0; lam.light_color = Color(1.0, 0.72, 0.38); lam.light_energy = 0.0; l.add_child(lam); lam.global_position = kp - d * 0.9 + s * 0.8 + Vector3.UP * 2.0; var bl := create_tween(); for i in [0.12, 0.12, 0.12, 0.5, 0.5, 0.5, 0.12, 0.12, 0.12]: bl.tween_property(lam, "light_energy", 2.6, 0.05); bl.tween_interval(i); bl.tween_property(lam, "light_energy", 0.2, 0.08); bl.tween_interval(0.13)
	bl.tween_property(lam, "light_energy", 0.9, 0.3)
	c.shot(g - d * 3.6 + s * 1.6 + Vector3.UP * 1.9, kp + Vector3.UP * 1.3, g - d * 2.3 + s * 1.2 + Vector3.UP * 1.6, kp + Vector3.UP * 1.2, 3.4, 42, {"blur": 0.06, "fill": 0.35}); p.act("idle"); await w(2.5); snd("alert", -6, 1.2); await w(0.7)
	c.shot(kp - d * 3.2 - s * 1.2 + Vector3.UP * 1.6, kp + Vector3.UP * 1.42, kp - d * 2.8 - s * 1.0 + Vector3.UP * 1.6, kp + Vector3.UP * 1.45, 6.5, 40, {"blur": 0.11, "fill": 0.5}); k.play("jubel"); await w(0.4); await say("Endlich! Seit drei Wochen blinke ich hier mit der Lampe, und du bist der Erste, der kommt!", 0.1, "firlefanz")
	c.shot(g + d * 1.9 + s * 0.8 + Vector3.UP * 1.05, g + Vector3.UP * 0.92, g + d * 1.6 + s * 0.7 + Vector3.UP * 1.05, g + Vector3.UP * 0.94, 4.0, 40, {"blur": 0.12, "fill": 0.4}); await say("Dann warst du das mit dem Blinken! Was ist denn passiert?", 0.2)
	c.shot(kp - d * 2.8 + s * 0.9 + Vector3.UP * 1.5, kp + Vector3.UP * 1.36, kp - d * 2.5 + s * 1.1 + Vector3.UP * 1.5, kp + Vector3.UP * 1.38, 7.5, 40, {"blur": 0.11, "fill": 0.5}); k.play("sorge"); await say("Bei uns sind Glühbirnen vom Himmel gefallen, mitten in die Leitungen. Seitdem geht hier kein Licht mehr an!", 0.3, "firlefanz")
	c.shot(g - d * 2.4 - s * 1.5 + Vector3.UP * 1.6, (g + kp) / 2 + Vector3.UP * 1.0, g - d * 2.0 - s * 1.3 + Vector3.UP * 1.5, (g + kp) / 2 + Vector3.UP * 1.05, 14.0, 42, {"blur": 0.07, "fill": 0.45}); p.act("achseln", 0.2); await say("Oh, die sind von unserem Leuchtturm. Ich sammle sie gerade alle wieder ein.", 0.2); k.play("jubel"); await say("Wirklich? Wenn die weg sind, geht bei uns bestimmt alles wieder an!", 0.2, "firlefanz"); k.play("talk"); await say("Pass aber im großen Zelt auf. Da sitzt jemand im Dunkeln und wirft mit Bällen.", 0.3, "firlefanz")
	var q := l.get_node_or_null("Aufsatz_hand") as Node3D
	if q: var h := q.global_position; c.shot(h + Vector3(2.4, 1.6, 4.4), h + Vector3.UP * 0.5, h + Vector3(1.6, 1.2, 3.2), h + Vector3.UP * 0.6, 4.6, 40, {"blur": 0.07, "fill": 0.4}); snd("bereit", -6); await w(0.4); await say("Nimm das Ding da vorne mit. Damit kommst du bei uns fast überall hoch.", 0.4, "firlefanz")
	k.play("idle"); lam.queue_free(); bl.kill(); Game.flags["zirkus_da"] = true; Game.save_game(); p.stage(g, atan2(d.x, d.z)); Game.cam.snap(p.yaw + PI); finish(1.2)

## Ab genug Lichtern geht wieder etwas an: kurzer Blick darauf
func erwacht(n: Node3D, stufe: int, t: String) -> void:
	begin(); p.stage(p.global_position, p.yaw); p.play("idle", 0.2); var o := n.global_position; var hoch: float = {3: 4.2, 6: 13.0, 8: 4.6}[stufe]; var weit: float = {3: 15.0, 6: 34.0, 8: 19.0}[stufe]; var d := Vector3(0.55, 0, 1).normalized() if stufe != 6 else Vector3(1.0, 0, 0.35).normalized(); var s := d.cross(Vector3.UP); var z := o + Vector3.UP * hoch
	c.shot(o + d * weit + s * 5.0 + Vector3.UP * hoch * 0.75, z, o + d * weit * 0.86 - s * 3.0 + Vector3.UP * hoch * 0.95, z + Vector3.UP * 0.4, 4.6, 46, {"blur": 0.02}); snd("glocke", -8, 0.8); await w(0.5); snd("orgelton", -4, 1.5); for i in 4: snd("tick", -8, 0.8 + i * 0.12); await w(0.16)
	var teile := t.split("\n"); await say(teile[0], 1.4); finish(0.9)
	if teile.size() > 1: await get_tree().create_timer(0.8).timeout; if Game.state == Game.State.PLAY: Game.hint.emit(teile[1]); await get_tree().create_timer(5.0).timeout; if Game.hud._note_raw == teile[1]: Game.hint.emit("")

# ---------------------------------------------------------------- Kasimir
func boss_intro(b: Kasimir) -> void:
	begin(); p.stage(p.floor_point(), p.yaw); p.play("idle", 0.2); var o := b.global_position; var d := p.global_position - o; d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP); Sfx.music("", 0.4); p.yaw = atan2(-d.x, -d.z); var g := p.global_position; b._yaw = atan2(d.x, d.z); b._m.rotation.y = b._yaw
	c.shot(g - d * 2.6 + s * 1.3 + Vector3.UP * 1.5, o + Vector3.UP * 1.5, g - d * 1.6 + s * 1.0 + Vector3.UP * 1.2, o + Vector3.UP * 1.5, 3.2, 44, {"blur": 0.05}); await w(0.8); b._neu("ruettel"); snd("kiste", -2, 0.8); await w(0.9); b._neu("ruettel", 1.4); snd("kiste", 0, 0.9); await w(0.8)
	c.shot(o + d * 9.0 - s * 1.6 + Vector3.UP * 1.0, o + Vector3.UP * 2.0, o + d * 11.0 - s * 2.0 + Vector3.UP * 1.0, o + Vector3.UP * 4.6, 1.7, 56, {"ease": "out", "roll0": -3.0, "roll1": 1.0}); _licht(o + Vector3.UP * 5.6, 16.0, 11.0, true, SEITLICH); b.wake(); snd("lach", 2); c.kick(1.0); Game.buzz(200, 0.8); p.act("schreck", 0.05); await w(1.5); b._neu("rede")
	c.shot(o + d * 7.6 + s * 1.8 + Vector3.UP * 4.6, o + Vector3.UP * 5.9, o + d * 7.0 + s * 1.4 + Vector3.UP * 4.9, o + Vector3.UP * 6.0, 5.4, 42, {"blur": 0.06, "fill": 0.3}); await say("Drei Wochen sitze ich schon in dieser Kiste, und keiner kommt gucken!", 0.2, "kasimir")
	c.shot(g + d * -1.9 - s * 0.9 + Vector3.UP * 1.1, g + Vector3.UP * 0.95, g - d * 1.6 - s * 0.7 + Vector3.UP * 1.05, g + Vector3.UP * 0.95, 3.0, 42, {"blur": 0.10, "fill": 0.5}); p.act("idle", 0.2); await say("Ich wusste gar nicht, dass hier jemand ist.", 0.2)
	c.shot(o + d * 7.4 - s * 1.9 + Vector3.UP * 4.4, o + Vector3.UP * 5.9, o + d * 6.4 - s * 1.5 + Vector3.UP * 4.8, o + Vector3.UP * 6.0, 8.4, 42, {"blur": 0.06, "fill": 0.3}); await say("Siehst du! Der Direktor hat mich nämlich nicht mal aufs Plakat geschrieben!", 0.1, "kasimir"); b._neu("lach"); snd("lach", 1); await say("Jetzt gibt es eben gar keine Vorstellung mehr!", 0.2, "kasimir")
	c.shot(o + d * 11.5 + Vector3.UP * 0.7, o + Vector3.UP * 3.9, o + d * 10.4 + Vector3.UP * 0.7, o + Vector3.UP * 4.0, 2.4, 54, {"ease": "out"}); Game.hud.card("KASIMIR SPRINGTEUFEL", "Der Mann in der Kiste"); Sfx.music("boss2", 0.3); b._neu("idle"); await w(2.2); _aus(); b._zu(Kasimir.K.WAKE); finish(0.7)
func boss_down(b: Kasimir) -> void:
	begin(); b._raeum(); b.global_position = b.home; var o := b.home; var d := Vector3(0.25, 0, 1).normalized(); var s := d.cross(Vector3.UP); var g := o + d * 4.6; p.stage(g, atan2(-d.x, -d.z)); p.act("idle"); p.funke.stage(g + s * 0.8 + Vector3.UP * 1.6, 5.0, true); b._yaw = atan2(d.x, d.z); b._m.rotation.y = b._yaw; b._m.scale = Vector3.ONE * Kasimir.SC; b._neu("traurig"); Sfx.music("memory", 1.0); _licht(o + Vector3.UP * 4.0, 18.0, 9.0, true, SEITLICH)
	c.shot(g + d * 4.6 + s * 2.6 + Vector3.UP * 2.2, o + Vector3.UP * 3.4, g + d * 3.8 + s * 2.1 + Vector3.UP * 2.0, o + Vector3.UP * 3.6, 9.0, 48, {"blur": 0.05, "fill": 0.3}); await w(1.2); await say("Ich wollte doch auch nur mitmachen. Zwanzig Jahre bin ich schon hier!", 0.3, "kasimir"); await say("Hast du dem Direktor das denn mal gesagt?", 0.5)
	# Der Direktor kommt angerannt
	var k: Volk = l.get_node("Firlefanz"); var kh := k.global_position; var kr := k.rotation; var ky := k._heim; k.set_process(false); var a := MITTE + Vector3(-2.0, 0, 16.0); var e := g - s * 1.7 + d * 0.3; e.y = MITTE.y; var ri := e - a; k._m.rotation.y = atan2(ri.x, ri.z); k.global_position = a; k.play("walk", 1.7); var t := create_tween(); t.tween_property(k, "global_position", e, 2.3)
	c.shot(a + Vector3(2.6, 1.1, -6.6), a + Vector3.UP * 1.1, a + Vector3(2.2, 1.2, -8.4), e + Vector3.UP * 1.2, 2.5, 44, {"blur": 0.05}); for i in 9: snd("step_sand%d" % (i % 2), -4); await w(0.25)
	t.kill(); k.global_position = e; k._m.rotation.y = atan2(o.x - e.x, o.z - e.z); k.play("sorge"); var kk := e + Vector3.UP * 1.25
	c.shot(kk - d * 3.0 + s * 0.5 + Vector3.UP * 0.2, kk + Vector3.UP * 0.1, kk - d * 2.6 + s * 0.4 + Vector3.UP * 0.2, kk + Vector3.UP * 0.12, 8.2, 42, {"blur": 0.09, "fill": 0.5}); await say("Kasimir! Du bist das hier drin? Ich dachte, du hast Urlaub!", 0.2, "firlefanz"); k.play("talk"); await say("Ich habe dich doch nicht gestrichen. Dein Name hat nur nicht mehr aufs Plakat gepasst!", 0.2, "firlefanz")
	c.shot(o + d * 7.4 - s * 1.6 + Vector3.UP * 4.4, o + Vector3.UP * 5.9, o + d * 6.6 - s * 1.3 + Vector3.UP * 4.7, o + Vector3.UP * 6.0, 4.0, 42, {"blur": 0.06, "fill": 0.3}); b._neu("rede", 0.8); await say("Ach so. Und warum hängst du dann kein größeres auf?", 0.4, "kasimir")
	c.shot(g - d * 2.9 - s * 3.4 + Vector3.UP * 1.5, e + Vector3.UP * 1.1, g - d * 2.6 - s * 3.0 + Vector3.UP * 1.45, e + Vector3.UP * 1.1, 6.4, 44, {"blur": 0.07, "fill": 0.5}); k.play("idle"); await w(0.7); await say("Das ist eine gute Idee. Ich male gleich heute noch ein neues.", 0.3, "firlefanz")
	b._neu("froh"); snd("spring", -2, 1.3); Sfx.music(l.lied, 1.5); l.fertig("kasimir"); b.zahm(); c.shot(o + d * 13.0 + s * 3.8 + Vector3.UP * 2.4, o + Vector3.UP * 3.7, o + d * 11.4 + s * 3.0 + Vector3.UP * 2.4, o + Vector3.UP * 3.9, 6.0, 48, {"blur": 0.05, "fill": 0.2}); p.play("idle", 0.2); await w(0.4); await say("Dann räume ich hier mal auf. Die Birne da gehört bestimmt dir, die lag in meiner Kiste.", 0.5, "kasimir")
	k.global_position = kh; k.rotation = kr; k._heim = ky; k.set_process(true); k.play("idle"); _aus(); finish(1.0)

# ---------------------------------------------------------------- Die grosse Vorstellung
const SEITLICH := Vector3(-8.0, 11.5, 11.0)              ## von vorn faellt der Schatten der Kappe mitten durch Kasimirs Gesicht
func _licht(auf: Vector3, winkel := 13.0, e := 15.0, schatten := true, von := Vector3(0, 15.5, 7.0)) -> void:
	if _spot == null: _spot = SpotLight3D.new(); _spot.spot_range = 30.0; _spot.light_color = Color(1.0, 0.92, 0.76); _spot.spot_attenuation = 0.5; l.add_child(_spot)
	_spot.global_position = MITTE + von; _spot.look_at(auf); _spot.spot_angle = winkel; _spot.light_energy = e; _spot.shadow_enabled = schatten and Look.plus()
func _aus() -> void: if _spot: _spot.queue_free(); _spot = null
## Saallicht aus, nur der Scheinwerfer bleibt
func _dunkel(an: bool) -> void:
	l.look.mood("manege" if an else "zirkus", 0.4)
	if _saal == null: _saal = OmniLight3D.new(); _saal.omni_range = 27.0; _saal.omni_attenuation = 0.6; _saal.light_color = Color(1.0, 0.82, 0.62); _saal.light_energy = 0.0; l.add_child(_saal); _saal.global_position = MITTE + Vector3(0, 7.5, 0)
	create_tween().tween_property(_saal, "light_energy", 0.0 if an else 2.4, 0.4)
	for q: Array in (l as Zirkus)._schein: if (q[0] as Node3D).global_position.distance_to(MITTE) < 26.0: create_tween().tween_property(q[0], "light_energy", q[2] * (0.10 if an else 1.0), 0.4)
func _gast(modell: String, ort: Vector3, yaw: float, gross := 1.0, an := "idle") -> Node3D:
	var n := Ent.glb(modell); l.add_child(n); n.global_position = ort; n.rotation.y = yaw; n.scale = Vector3.ONE * gross; _da.append(n); var a := n.find_child("AnimationPlayer", true, false) as AnimationPlayer; if a and a.has_animation(an): a.play(an, -1, randf_range(0.85, 1.15)); a.advance(randf() * 0.8)
	return n
func _alle(an: String) -> void:
	for n in _da: if is_instance_valid(n) and n.has_meta("gast"): _spiel(n, an)
func _spiel(n: Node3D, an: String, sp := 1.0) -> void: var a := n.find_child("AnimationPlayer", true, false) as AnimationPlayer; if a and a.has_animation(an): a.play(an, 0.2, sp * randf_range(0.9, 1.1))
func _publikum() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 5; var reihen := [[15.2, 0.92], [17.1, 1.92], [19.1, 2.92]]; var wer := ["volk0", "volk5", "volk1", "volk7", "volk2", "kegler", "volk3", "volk8", "ballonhund", "volk6"]; var i := 0; var dicht := 9.0 if Look.plus() else 15.0
	for r in 3:
		var w_ := 32.0 + r * 4.0
		while w_ < 329.0:
			if absf(w_ - 62.0) > 7.0 or r > 0: var a := deg_to_rad(w_); var n := _gast(wer[(i * 7 + r * 3) % wer.size()], MITTE + Vector3(sin(a) * reihen[r][0], reihen[r][1], cos(a) * reihen[r][0]), a + PI, rng.randf_range(0.85, 1.05)); n.set_meta("gast", true); i += 1
			w_ += dicht * rng.randf_range(0.85, 1.4)
func _konfetti(n := 3) -> void: for i in n: Fx.burst("konfetti", MITTE + Vector3(randf_range(-7, 7), randf_range(5.0, 9.0), randf_range(-6, 7)), 1.6)
func show() -> void:
	begin(); var z := l as Zirkus; await dip(1.0, 0.6); Sfx.music("", 0.8)
	# Aufbau im Dunkeln: Zuschauer, Darsteller, Nilo in der ersten Reihe
	z.fest_da = true; z.vorhang.auf(0.0);
	var f: Volk = l.get_node("Firlefanz"); var fh := f.global_position; var fy := f._heim; f.set_process(false); f.global_position = MITTE + Vector3(0, 0, 3.0); f._m.rotation.y = 0.35; f.play("idle"); var ka := z.kasimir; ka.set_physics_process(false); ka.global_position = MITTE + Vector3(0, 0, -5.0); ka._m.rotation.y = 0.15; ka._yaw = 0.15; ka._neu("zu")
	_publikum(); var ns := deg_to_rad(62.0); var g := MITTE + Vector3(sin(ns) * 15.0, 0.92, cos(ns) * 15.0); p.stage(g, ns + PI); p.global_position = g; p.act("sit"); p.funke.stage(g + Vector3(-0.5, 1.5, 0.4), 5.0, true); _dunkel(true); _licht(f.global_position + Vector3.UP * 1.0, 9.0)
	snd("wirbel", 0); await w(0.7); c.shot(MITTE + Vector3(-3.4, 1.0, 12.5), MITTE + Vector3(0, 2.4, 3.0), MITTE + Vector3(-1.6, 1.3, 9.0), MITTE + Vector3(0, 1.7, 3.0), 6.6, 44, {"blur": 0.05}); Game.hud.black(0.0, 0.8); await w(1.3); f.play("wave"); await say("Meine Damen und Herren, liebe Kinder! Herzlich willkommen im Zirkus Absurdio!", 0.2, "firlefanz"); snd("applaus", -4); _alle("jubel"); await w(0.9); f.play("talk")
	c.shot(MITTE + Vector3(1.6, 1.5, 5.8), MITTE + Vector3(0, 1.35, 3.0), MITTE + Vector3(1.2, 1.5, 5.4), MITTE + Vector3(0, 1.4, 3.0), 6.4, 40, {"blur": 0.10, "fill": 0.3}); _alle("idle"); await say("Drei Wochen lang war es hier stockdunkel. Dass wir heute spielen können, haben wir Nilo zu verdanken!", 0.2, "firlefanz")
	var nd := Vector3(sin(ns), 0, cos(ns)); var nq := nd.cross(Vector3.UP); _licht(g + Vector3.UP * 0.6, 7.0, 16.0); p.act("wave_sit", 0.2); c.shot(g - nd * 3.0 + nq * 0.9 + Vector3.UP * 0.7, g + Vector3.UP * 0.7, g - nd * 2.4 + nq * 0.6 + Vector3.UP * 0.75, g + Vector3.UP * 0.75, 3.6, 42, {"blur": 0.08}); snd("applaus", -1); _alle("jubel"); await w(3.0)
	# Mimi und die Pferde
	Sfx.play("mus_tusch"); Game.hud.flash(Color(1.0, 0.9, 0.6), 0.3); f.global_position = MITTE + Vector3(-9.6, 0, 1.0); f._m.rotation.y = PI / 2; f.play("jubel"); var pf: Array[Node3D] = []; for i in 5: pf.append(_gast("pferd", MITTE, 0.0, 1.15))
	var mi := _gast("volk6", MITTE, 0.0, 0.95, "wave"); _dunkel(false); _licht(MITTE + Vector3.UP * 0.5, 34.0, 10.0); var los := create_tween(); _tw.append(los); los.tween_method(_reiten.bind(pf, mi), 0.0, 9.0, 9.0)
	c.shot(MITTE + Vector3(-1.5, 0.8, 2.5), MITTE + Vector3(-7, 1.7, -5), MITTE + Vector3(1.5, 1.2, 2.0), MITTE + Vector3(9, 1.7, -3), 3.3, 52, {"ease": "lin"}); await w(3.2)
	c.shot(MITTE + Vector3(9.5, 6.4, 11.0), MITTE + Vector3(0, 0.8, 0), MITTE + Vector3(-1.0, 7.4, 13.5), MITTE + Vector3(0, 1.0, -1), 4.2, 46); snd("applaus", -5); await w(4.0); los.kill(); for i in 5: pf[i].global_position = MITTE + Vector3(-9.0 + i * 1.5, 1.02, -8.6 + absf(i - 2.0) * 0.3); pf[i].rotation.y = 0.2
	# Kasimir
	mi.global_position = MITTE + Vector3(8.0, 0, -1.0); mi.rotation.y = -0.7; _dunkel(true); f.global_position = MITTE + Vector3(-3.6, 0, 1.6); f._m.rotation.y = 0.5; f.play("talk"); _licht(MITTE + Vector3(-3.6, 1, 1.6), 9.0); c.shot(MITTE + Vector3(-1.0, 1.5, 6.6), MITTE + Vector3(-2.8, 1.7, 0), MITTE + Vector3(-1.4, 1.5, 6.0), MITTE + Vector3(-2.8, 1.8, 0), 6.4, 44, {"blur": 0.06, "fill": 0.2}); await w(0.3); await say("Und jetzt kommt jemand, der leider nicht aufs Plakat gepasst hat.", 0.1, "firlefanz"); snd("wirbel", 2); await say("Begrüßen Sie mit mir Kasimir Springteufel!", 0.2, "firlefanz"); f.global_position = MITTE + Vector3(-9.0, 0, 2.0); f.play("jubel")
	var ko := ka.global_position; _licht(ko + Vector3.UP * 4.0, 17.0, 17.0, false); c.shot(ko + Vector3(-2.2, 0.9, 9.4), ko + Vector3.UP * 2.0, ko + Vector3(-3.0, 1.1, 12.0), ko + Vector3.UP * 4.8, 2.0, 54, {"ease": "out"}); await w(0.35); ka._neu("spring"); snd("spring", 2, 0.8); snd("becken", -3); c.kick(0.7); _konfetti(2); _alle("jubel"); await w(0.9); ka._neu("jong"); ka._mach_baelle(4); var ba := create_tween(); _tw.append(ba); ba.tween_method(func(k: float) -> void: ka._t = k; ka._baelle_dreh(0.016), 0.0, 11.0, 11.0); await w(0.7)
	c.shot(ko + Vector3(3.2, 3.4, 9.6), ko + Vector3.UP * 5.8, ko + Vector3(2.2, 4.0, 8.6), ko + Vector3.UP * 6.0, 4.6, 48, {"blur": 0.03}); await say("Vier Bälle! Guckt mal, ich kann vier auf einmal!", 0.7, "kasimir")
	c.shot(g - nd * 2.2 - nq * 1.0 + Vector3.UP * 0.7, g + Vector3.UP * 0.7, g - nd * 1.9 - nq * 0.8 + Vector3.UP * 0.75, g + Vector3.UP * 0.75, 2.8, 42, {"blur": 0.09, "fill": 0.6}); p.act("wave_sit", 0.2); snd("nilo_happy", -3); snd("applaus", -3); await w(2.4)
	# Schlussbild
	Sfx.play("mus_tusch"); _dunkel(false); _licht(MITTE, 38.0, 6.0); f.global_position = MITTE + Vector3(-2.6, 0, 2.4); f._m.rotation.y = 0.15; f.play("wave"); mi.global_position = MITTE + Vector3(2.6, 0, 2.4); mi.rotation.y = -0.15; _spiel(mi, "wave"); p.stage(MITTE + Vector3(0, 0, 3.4), 0.0); p.global_position = MITTE + Vector3(0, 0, 3.4); p.act("win", 0.1); p.funke.stage(MITTE + Vector3(0.9, 1.7, 3.6), 5.0, true)
	c.shot(MITTE + Vector3(0, 1.6, 8.6), MITTE + Vector3(0, 1.9, 1.0), MITTE + Vector3(0, 4.6, 17.0), MITTE + Vector3(0, 3.4, -2.0), 6.4, 46, {"ease": "out"}); snd("applaus", 1); _alle("jubel"); for i in 9: _konfetti(2); await w(0.55)
	await dip(1.0, 0.8); _abbau(); f.global_position = fh; f._heim = fy; f.rotation.y = 0.0; f._yaw = fy; f.set_process(true); ka.set_physics_process(true); ka.zahm(); for q: Array in z._schein: (q[0] as OmniLight3D).light_energy = q[2] * q[3]
	z.stand(Game.light_count(l.welt), 0.0); Sfx.music(l.lied, 1.2)
	# Vor dem Tor: zwei Karten fuer Mira
	var kp := fh; g = _fest(kp + Vector3(1.5, 0, 2.6)); var d := kp - g; d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP); p.stage(g, atan2(d.x, d.z)); p.act("idle"); p.funke.stage(g - s * 1.1 + d * 0.4 + Vector3.UP * 1.3, 5.0, true); f._heim = atan2(-d.x, -d.z); f._yaw = f._heim; f.play("talk"); Game.hud.black(0.0, 0.8)
	c.shot(g - d * 2.2 + s * 1.5 + Vector3.UP * 1.6, (g + kp) / 2 + Vector3.UP * 1.05, g - d * 1.8 + s * 1.3 + Vector3.UP * 1.5, (g + kp) / 2 + Vector3.UP * 1.1, 16.0, 42, {"blur": 0.07, "fill": 0.4}); await w(0.8); await say("Hast du gesehen, wie voll es war? So viele Leute hatten wir noch nie!", 0.2, "firlefanz"); await say("Kasimir war super! Mira wäre bestimmt auch gern dabei gewesen.", 0.2); f.play("jubel"); await say("Dann nimm die zwei Karten hier mit, erste Reihe. Beim nächsten Mal kommt ihr zusammen!", 0.3, "firlefanz"); var kt := karten(); p.act("win", 0.15); snd("nilo_happy", -4); await say("Au ja! Ich fahre gleich nach Hause und zeige sie ihr.", 0.4)
	kt.queue_free(); f.play("idle"); f._heim = fy; Game.flags["show"] = true; Game.save_game(); Game.changed.emit(); p.stage(g, atan2(-d.x, -d.z)); Game.cam.snap(p.yaw + PI); finish(1.0)
func _abbau() -> void:
	for t in _tw: if t: t.kill()
	_tw.clear(); for n in _da: if is_instance_valid(n): n.queue_free()
	_da.clear(); _aus(); if _saal: _saal.queue_free(); _saal = null
## Pferde galoppieren im Kreis, Mimi steht auf dem ersten
func _reiten(t: float, pf: Array[Node3D], mi: Node3D) -> void:
	for i in pf.size():
		var a := t * 0.95 - i * 0.62; var q := MITTE + Vector3(sin(a) * 9.2, 0, cos(a) * 9.2); var h := absf(sin(t * 7.0 + i * 1.3)); pf[i].global_position = q + Vector3.UP * (1.02 + h * 0.38); pf[i].rotation = Vector3(-0.16 * cos(t * 7.0 + i * 1.3), a + PI / 2, 0)
		if i == 0: mi.global_position = pf[0].global_position + Vector3.UP * 0.72; mi.rotation.y = a + PI / 2 + 0.7
func _fest(v: Vector3) -> Vector3:
	var h := l.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(v + Vector3.UP * 1.6, v + Vector3.DOWN * 4.0, 1)); return Vector3(v.x, h.position.y, v.z) if h else v
