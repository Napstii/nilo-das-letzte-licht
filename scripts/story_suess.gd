class_name StorySuess
extends Regie
## Ankunft im Suessen Paradies, der Beisser und die Heimfahrt.

func _landeplatz() -> Vector3: return l.start
func ankunft() -> void:
	begin(); Game.hud.black(1.0, 0.0); l.look.mood("suess"); Sfx.music("suess", 1.5); var f := Vector3(0, 0, -1); var o := Vector3(9, -0.12, 176); p.play("sit", 0.0); var bt := im_boot(o, o + f * 40.0, 17.0); p.funke.stage(o + Vector3(0, 1.4, -1.5), 4.0, true)
	c.shot(o + Vector3(3.2, 1.9, 5.2), o + Vector3(-1.0, 1.4, -10), o + Vector3(2.4, 2.1, -9.0), o + Vector3(-4.0, 6.5, -60), 6.4, 44, {"blur": 0.03, "hand": 1.4}); Game.hud.black(0.0, 1.2); await w(1.6); await say("Mmh, hier riecht es nach Kuchen!", 0.4)
	c.shot(Vector3(-30, 9.0, 62), Vector3(0, 5.0, 38), Vector3(-18, 13.0, 66), Vector3(2, 16.0, -40), 5.2, 46, {"blur": 0.02}); await w(5.0)
	c.shot(Vector3(26, 44, -40), Vector3(0, 28, -78), Vector3(-16, 48, -36), Vector3(0, 30, -78), 4.6, 42, {"blur": 0.02}); Game.hud.card("SÜSSES PARADIES", "Die Insel aus Süßigkeiten"); await w(4.4)
	# Krümel am Strand
	if bt: bt.kill()
	p.stage(l.start, PI); p.stage(p.floor_point(), PI); var g := p.global_position; var k: Volk = l.get_node("Kruemel"); var kp := k.global_position; var d := (kp - g); d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP); p.yaw = atan2(d.x, d.z); p.act("idle"); p.funke.stage(g + Vector3(0.7, 1.5, 0.3), 5.0, true); l.boat_at(Vector3(8.6, -0.12, 108.4), -PI / 2)
	c.shot(g - d * 2.2 + s * 1.1 + Vector3.UP * 1.5, kp + Vector3.UP * 0.8, g - d * 1.8 + s * 0.9 + Vector3.UP * 1.4, kp + Vector3.UP * 0.85, 7.6, 42, {"blur": 0.08}); k.play("wave"); await w(0.7); await say("Hallo! Wer bist du denn?", 0.2, "kruemel"); await say("Ich bin Nilo. Ich suche Glühbirnen für unseren Leuchtturm.", 0.2)
	c.shot(kp - d * 1.7 - s * 0.7 + Vector3.UP * 0.85, kp + Vector3.UP * 0.86, kp - d * 1.45 - s * 0.6 + Vector3.UP * 0.88, kp + Vector3.UP * 0.88, 10.0, 38, {"blur": 0.13}); k.play("talk"); await say("Ach, die gehören euch? Bei uns sind ganz viele vom Himmel gefallen!", 0.0, "kruemel"); k.play("sorge"); await say("Eine hat der Beißer verschluckt. Seitdem hat er total schlechte Laune.", 0.3, "kruemel")
	c.shot(g + d * 1.7 - s * 0.7 + Vector3.UP * 1.05, g + Vector3.UP * 0.95, g + d * 1.45 - s * 0.6 + Vector3.UP * 1.05, g + Vector3.UP * 0.96, 4.2, 40, {"blur": 0.12}); p.play("idle", 0.2); await say("Oje, der Arme! Vielleicht kann ich ihm ja helfen.", 0.3); k.play("idle")
	Game.flags["suess_da"] = true; Game.save_game(); p.stage(l.start, PI); Game.cam.snap(0.0); finish(1.2); await get_tree().create_timer(0.8).timeout; Game.hint.emit("Drück {map}, um die Karte zu öffnen.\nDort siehst du auch, wie viele Lichter dir noch fehlen.")
	await get_tree().create_timer(7.0).timeout; if Game.hud._note_raw.begins_with("Drück {map}"): Game.hint.emit("")
func boss_intro(b: Grossbeisser) -> void:
	begin(); p.stage(p.floor_point(), p.yaw); p.play("idle", 0.2); var o := b.global_position; var d := p.global_position - o; d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP); Sfx.music("", 0.3); p.yaw = atan2(-d.x, -d.z)
	c.shot(o + d * 6.6 + s * 1.4 + Vector3.UP * 0.7, o + Vector3.UP * 1.3, o + d * 5.4 + s * 1.0 + Vector3.UP * 0.8, o + Vector3.UP * 1.7, 1.8, 40, {"blur": 0.05}); await w(1.2); b.wake(); snd("alert", -2, 0.6); await w(0.5)
	snd("roar", 0.0, 1.35); for i in 4: snd("klapper", 1.0, 0.7 + i * 0.05); await w(0.06)
	c.shot(o + d * 4.8 - s * 0.7 + Vector3.UP * 0.6, o + Vector3.UP * 2.1, o + d * 5.8 - s * 0.9 + Vector3.UP * 0.5, o + Vector3.UP * 2.2, 2.3, 46, {"ease": "out", "roll0": -3.0, "roll1": 2.0}); c.kick(0.9); Game.buzz(200, 0.8); Game.hud.card("DER BEISSER", "Er hat richtig schlechte Laune"); Sfx.music("boss", 0.3); await w(2.4); finish(0.7)
func boss_down(b: Grossbeisser) -> void:
	begin(); p.stage(p.floor_point(), p.yaw); var g := p.global_position; var o := b.global_position; if o.distance_to(b.home) > 5.0: b.global_position = b.home; o = b.home
	var d := g - o; d.y = 0; if d.length() < 4.0: d = (d.normalized() if d.length() > 0.2 else Vector3.BACK) * 4.0; p.stage(o + d, 0.0); g = p.global_position
	d = d.normalized(); var s := d.cross(Vector3.UP); p.yaw = atan2(-d.x, -d.z); p.act("idle"); b._yaw = atan2(d.x, d.z); b._m.rotation.y = b._yaw; b._cur = ""; b._play("sad"); Sfx.music("memory", 1.0)
	c.shot(o + d * 8.8 + s * 2.6 + Vector3.UP * 1.5, o + d * 0.8 + Vector3.UP * 1.9, o + d * 7.6 + s * 2.2 + Vector3.UP * 1.3, o + d * 0.8 + Vector3.UP * 1.9, 7.2, 42, {"blur": 0.07}); await w(0.9); await say("Warte mal, tut dir ein Zahn weh?", 0.3); p.act("offer", 0.2); await say("Mach mal den Mund auf, ich schau nach.", 0.2)
	b._play("alert", 0.8); snd("ratchet", 0.0, 0.7); await w(0.7); snd("spring", 0.0, 1.5); var gold: Node3D = b._m.find_child("goldzahn", true, false); Fx.burst("glow", o + d * 2.0 + Vector3.UP * 1.6, 2.0); Game.hud.flash(Color(1.0, 0.85, 0.55), 0.4); l.fertig("beisser_gross"); b.zahm()
	c.shot(o + d * 8.4 - s * 2.6 + Vector3.UP * 1.6, o + d * 0.6 + Vector3.UP * 2.0, o + d * 7.4 - s * 2.2 + Vector3.UP * 1.5, o + d * 0.6 + Vector3.UP * 2.0, 5.8, 42, {"blur": 0.09}); snd("nilo_happy", -5); await w(0.6); await say("Da steckte die Glühbirne fest! Jetzt geht es dir besser, oder?", 0.6); if gold: gold.visible = true
	Sfx.music(l.lied, 1.5); finish(1.0)

# ---------------------------------------------------------------- N0L1
## Eine kaputte Maschine liegt im Zucker. Nilo klopft, nichts. Kaum dreht er sich um, hat er sie auf dem Ruecken
func n0l1_szene(q: Schrott) -> void:
	begin(); var n := q.n; var o := q.global_position; var d := p.global_position - o; d.y = 0; d = d.normalized() if d.length() > 0.3 else Vector3.BACK; if d.z < 0.2: d = Vector3(d.x, 0, 0.6).normalized()
	var s := d.cross(Vector3.UP); var g := o + d * 0.72; g = _fest(g); var weg_ := atan2(d.x, d.z); q.rotation.y = weg_; p.stage(g, weg_ + PI); p.funke.stage(g + s * 0.7 + Vector3.UP * 1.5, 5.0, true); n.auge_an = 0.0; n.schleife("kaputt", 0.0); Sfx.music("", 1.2)
	# 1: Er beugt sich drueber und klopft an
	c.shot(o - d * 1.5 + s * 0.75 + Vector3.UP * 0.62, g + Vector3.UP * 0.56, o - d * 1.25 + s * 0.6 + Vector3.UP * 0.58, g + Vector3.UP * 0.56, 3.4, 44, {"blur": 0.08, "fill": 0.4}); p.act("klopf", 0.2)
	await w(0.98); for i in 3: snd("klopf", -3, 1.0 + i * 0.05); await w(0.24)
	await w(0.5); await say("Schade, die ist kaputt.", 0.3)
	# 2: Er geht. Hinter ihm geht ein Auge auf
	var z := _fest(g + d * 1.55); p.yaw = weg_; p.play("walk", 0.2, 0.95); var t := create_tween(); t.tween_property(p, "global_position", z, 1.35)
	c.shot(z + d * 1.9 + s * 1.15 + Vector3.UP * 0.92, o - s * 0.10 + Vector3.UP * 0.55, z + d * 1.6 + s * 1.05 + Vector3.UP * 0.88, o - s * 0.10 + Vector3.UP * 0.58, 4.6, 34, {"blur": 0.07, "fill": 0.4}); await w(1.3); p.play("idle", 0.2); snd("n0l1_an", -3); n.spiel("wach", 0.0); n.ruhe = "steh"; create_tween().tween_property(n, "auge_an", 1.0, 0.5); await w(0.5)
	snd("servo", -9); await w(0.6); snd("servo", -9, 1.2); await w(0.6)
	c.shot(o + d * 1.25 + s * 0.05 + Vector3.UP * 0.62, o - s * 0.12 + Vector3.UP * 0.60, o + d * 1.0 - s * 0.02 + Vector3.UP * 0.66, o - s * 0.13 + Vector3.UP * 0.66, 1.9, 42, {"blur": 0.14, "fill": 0.5}); snd("servo", -8, 1.4); await w(0.9); snd("alert", -8, 1.5); await w(0.5)
	# 3: Auf Greifern hinterher, Sprung, zugepackt
	if t: t.kill()
	n.top_level = true; n.global_transform = Transform3D(Basis(Vector3.UP, weg_), o); n.schleife("krabbel", 0.15); var v := z - d * 1.0; t = create_tween(); t.tween_method(func(k: float) -> void: n.global_position = _fest(o.lerp(v, k)), 0.0, 1.0, 0.95).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	c.shot(_fest(v + s * 2.3 - d * 0.9) + Vector3.UP * 0.42, v + Vector3.UP * 0.40, _fest(v + s * 2.1 + d * 0.5) + Vector3.UP * 0.50, z + Vector3.UP * 0.55, 1.5, 44, {"blur": 0.06, "ease": "lin", "fill": 0.3}); for i in 7: snd("krabbel", -5, 1.0 + 0.04 * (i % 3)); await w(0.135)
	if t: t.kill()
	n.global_position = _fest(v); n.spiel("sprung", 0.05); snd("servo", -6, 0.8); await w(0.42); snd("whoosh", -6, 1.4); var a := n.global_position; t = create_tween(); t.tween_method(func(k: float) -> void: n.global_position = a.lerp(z, k) + Vector3.UP * sin(k * PI) * 0.30, 0.0, 1.0, 0.24); await w(0.24)
	if t: t.kill()
	_ansetzen(n); n.spiel("klammern", 0.05); snd("klammer", 2.0); Game.buzz(120, 0.9); p.stage(z, weg_); p.act("schreck", 0.04); Fx.burst("funken", z + Vector3.UP * 0.6 - d * 0.3); c.shot(z + d * 2.3 - s * 0.9 + Vector3.UP * 0.75, z + Vector3.UP * 0.72, z + d * 2.0 - s * 0.7 + Vector3.UP * 0.75, z + Vector3.UP * 0.70, 3.2, 42, {"blur": 0.09, "fill": 0.4}); c.kick(0.8); await w(0.75)
	p.act("abschuetteln", 0.08); n.schleife("angst", 0.2); for i in 6: snd("shake" if i % 2 == 0 else "krabbel", -9, 0.9 + 0.05 * i); await w(0.25)
	await w(0.35)
	# 4: Es redet
	p.act("schulter", 0.3); n.spiel("vor", 0.2); n.ruhe = "rede"; snd("servo", -8, 1.1); Sfx.music(l.lied, 2.5); var e := z + Vector3.UP * 0.86
	e -= s * 0.12; c.shot(z + d * 1.75 - s * 0.62 + Vector3.UP * 0.96, e, z + d * 1.45 - s * 0.50 + Vector3.UP * 0.94, e + Vector3.UP * 0.02, 9.0, 38, {"blur": 0.11, "fill": 0.45}); await w(0.55); await say("Hallo!", 0.35, "n0l1"); n.schleife("hoer"); await say("Hilfe! Was machst du da auf meinem Rücken?", 0.1); n.schleife("rede"); await say("Keine Angst, ich tu dir nichts! Ich heiße N0L1.", 0.2, "n0l1")
	c.shot(z - d * 1.55 + s * 0.85 + Vector3.UP * 0.80, z + Vector3.UP * 0.58, z - d * 1.30 + s * 0.65 + Vector3.UP * 0.72, z + Vector3.UP * 0.54, 5.2, 40, {"blur": 0.10, "fill": 0.55}); await say("Ich bin ein Werkzeugroboter. Leider habe ich alle meine Aufsätze verloren.", 0.2, "n0l1")
	var f := get_tree().get_first_node_in_group("aufsatzfund") as Node3D
	if f:
		var h := f.global_position; var u := (z - h); u.y = 0; u = u.normalized(); var us := u.cross(Vector3.UP); c.shot(h + u * 6.0 + us * 1.4 + Vector3.UP * 1.9, h + Vector3.UP * 0.6, h + u * 4.2 + us * 0.9 + Vector3.UP * 1.4, h + Vector3.UP * 0.7, 4.2, 40, {"blur": 0.06}); snd("bereit", -4); await say("Da vorne liegt einer! Kannst du mich hinbringen?", 0.2, "n0l1")
	_ansetzen(n); n.schleife("huck", 0.3); p.stage(z, weg_ + PI); Game.cam.snap(weg_); Game.n0l1 = true; Game.changed.emit(); Game.save_game(); finish(1.0); q.queue_free(); Sfx.music(l.lied)
func _ansetzen(n: N0l1) -> void:
	if n.p: return
	n.top_level = false; p.mit_n0l1(n)
func _fest(v: Vector3) -> Vector3:
	var h := l.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(v + Vector3.UP * 1.2, v + Vector3.DOWN * 3.0, 1)); return Vector3(v.x, h.position.y, v.z) if h else v
## Wer schon laenger hier spielt, erfaehrt so von der Maschine am Strand
func n0l1_hinweis() -> void:
	await get_tree().create_timer(2.2).timeout; if Game.n0l1 or Game.state != Game.State.PLAY: return
	Game.hint.emit("Am Weg vom Strand ins Dorf liegt eine Maschine.\nSchau sie dir mal an!"); await get_tree().create_timer(6.5).timeout; if Game.hud._note_raw.begins_with("Am Weg vom"): Game.hint.emit("")
