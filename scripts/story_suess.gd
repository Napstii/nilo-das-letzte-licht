class_name StorySuess
extends Regie
## Ankunft im Suessen Paradies, der Beisser und die Heimfahrt.

func _landeplatz() -> Vector3: return l.start
func ankunft() -> void:
	begin(); Game.hud.black(1.0, 0.0); l.look.mood("suess"); Sfx.music("suess", 1.5); var f := Vector3(0, 0, -1); var o := Vector3(9, -0.12, 176); p.play("sit", 0.0); var bt := im_boot(o, o + f * 40.0, 17.0); p.funke.stage(o + Vector3(0, 1.4, -1.5), 4.0, true)
	c.shot(o + Vector3(3.2, 1.9, 5.2), o + Vector3(-1.0, 1.4, -10), o + Vector3(2.4, 2.1, -9.0), o + Vector3(-4.0, 6.5, -60), 6.4, 44, {"blur": 0.03, "hand": 1.4}); Game.hud.black(0.0, 1.2); await w(1.6); await say("Es riecht nach Geburtstag.", 0.4)
	c.shot(Vector3(-30, 9.0, 62), Vector3(0, 5.0, 38), Vector3(-18, 13.0, 66), Vector3(2, 16.0, -40), 5.2, 46, {"blur": 0.02}); await w(5.0)
	c.shot(Vector3(26, 44, -40), Vector3(0, 28, -78), Vector3(-16, 48, -36), Vector3(0, 30, -78), 4.6, 42, {"blur": 0.02}); Game.hud.card("SÜSSES PARADIES", "Bitte nichts anlecken"); await w(4.4)
	# Krümel am Strand
	if bt: bt.kill()
	p.stage(l.start, PI); p.stage(p.floor_point(), PI); var g := p.global_position; var k: Volk = l.get_node("Kruemel"); var kp := k.global_position; var d := (kp - g); d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP); p.yaw = atan2(d.x, d.z); p.act("idle"); p.funke.stage(g + Vector3(0.7, 1.5, 0.3), 5.0, true); l.boat_at(Vector3(8.6, -0.12, 108.4), -PI / 2)
	c.shot(g - d * 2.2 + s * 1.1 + Vector3.UP * 1.5, kp + Vector3.UP * 0.8, g - d * 1.8 + s * 0.9 + Vector3.UP * 1.4, kp + Vector3.UP * 0.85, 4.8, 42, {"blur": 0.08}); k.play("wave"); await w(0.7); await say("Du klebst ja gar nicht!", 0.2, "kruemel"); await say("Ich bin aus Blech.", 0.2)
	c.shot(kp - d * 1.7 - s * 0.7 + Vector3.UP * 0.85, kp + Vector3.UP * 0.86, kp - d * 1.45 - s * 0.6 + Vector3.UP * 0.88, kp + Vector3.UP * 0.88, 5.0, 38, {"blur": 0.13}); k.play("talk"); await say("Vom Himmel sind so Glühdinger gefallen. Vierundzwanzig, ich hab gezählt.", 0.0, "kruemel"); k.play("sorge"); await say("Eins hat der Beißer verschluckt. Der ist seitdem unausstehlich.", 0.3, "kruemel")
	c.shot(g + d * 1.7 - s * 0.7 + Vector3.UP * 1.05, g + Vector3.UP * 0.95, g + d * 1.45 - s * 0.6 + Vector3.UP * 1.05, g + Vector3.UP * 0.96, 3.0, 40, {"blur": 0.12}); p.play("idle", 0.2); await say("Dann meinte Mira doch nicht meine Zähne.", 0.3); k.play("idle")
	Game.flags["suess_da"] = true; Game.save_game(); p.stage(l.start, PI); Game.cam.snap(0.0); finish(1.2); await get_tree().create_timer(0.8).timeout; Game.hint.emit("Drück {map}, dann siehst du Miras Karte.\nDarauf steht auch, wie viele Lichter hier noch fehlen.")
	await get_tree().create_timer(7.0).timeout; if Game.hud._note_raw.begins_with("Drück {map}"): Game.hint.emit("")
## Wiederkommen oder Weiterspielen: kurz, ohne grosse Szene
func landen() -> void:
	Game.state = Game.State.CUTSCENE; Game.hud.black(1.0, 0.0); l.look.mood("suess"); var h := l.start; var y := PI
	if Game.entry == "weiter":
		for q: Checkpoint in l.laternen(): if str(q.name) == Game.last_lamp.get("suess", ""): h = q.platz(); y = q.face
	p.checkpoint = h; p.checkpoint_yaw = y; p.teleport(h + Vector3.UP * 0.1, y); Game.cam.make_current(); Game.cam.snap(y + PI); Sfx.music("suess", 0.8); await get_tree().create_timer(0.35).timeout; Game.hud.black(0.0, 0.8); Game.state = Game.State.PLAY
func boss_intro(b: Grossbeisser) -> void:
	begin(); p.stage(p.floor_point(), p.yaw); p.play("idle", 0.2); var o := b.global_position; var d := p.global_position - o; d.y = 0; d = d.normalized(); var s := d.cross(Vector3.UP); Sfx.music("", 0.3); p.yaw = atan2(-d.x, -d.z)
	c.shot(o + d * 6.6 + s * 1.4 + Vector3.UP * 0.7, o + Vector3.UP * 1.3, o + d * 5.4 + s * 1.0 + Vector3.UP * 0.8, o + Vector3.UP * 1.7, 1.8, 40, {"blur": 0.05}); await w(1.2); b.wake(); snd("alert", -2, 0.6); await w(0.5)
	snd("roar", 0.0, 1.35); for i in 4: snd("klapper", 1.0, 0.7 + i * 0.05); await w(0.06)
	c.shot(o + d * 4.8 - s * 0.7 + Vector3.UP * 0.6, o + Vector3.UP * 2.1, o + d * 5.8 - s * 0.9 + Vector3.UP * 0.5, o + Vector3.UP * 2.2, 2.3, 46, {"ease": "out", "roll0": -3.0, "roll1": 2.0}); c.kick(0.9); Game.buzz(200, 0.8); Game.hud.card("DER BEISSER", "Hat was zwischen den Zähnen"); Sfx.music("boss", 0.3); await w(2.4); finish(0.7)
func boss_down(b: Grossbeisser) -> void:
	begin(); p.stage(p.floor_point(), p.yaw); var g := p.global_position; var o := b.global_position; if o.distance_to(b.home) > 5.0: b.global_position = b.home; o = b.home
	var d := g - o; d.y = 0; if d.length() < 4.0: d = (d.normalized() if d.length() > 0.2 else Vector3.BACK) * 4.0; p.stage(o + d, 0.0); g = p.global_position
	d = d.normalized(); var s := d.cross(Vector3.UP); p.yaw = atan2(-d.x, -d.z); p.act("idle"); b._yaw = atan2(d.x, d.z); b._m.rotation.y = b._yaw; b._cur = ""; b._play("sad"); Sfx.music("memory", 1.0)
	c.shot(o + d * 6.2 + s * 1.6 + Vector3.UP * 1.0, o + Vector3.UP * 1.4, o + d * 5.2 + s * 1.2 + Vector3.UP * 0.9, o + Vector3.UP * 1.4, 4.4, 42, {"blur": 0.07}); await w(0.9); await say("Du kaust ja nur auf einer Seite.", 0.3); p.act("offer", 0.2); await say("Mach mal auf. Weiter.", 0.2)
	b._play("alert", 0.8); snd("ratchet", 0.0, 0.7); await w(0.7); snd("spring", 0.0, 1.5); var gold: Node3D = b._m.find_child("goldzahn", true, false); Fx.burst("glow", o + d * 2.0 + Vector3.UP * 1.6, 2.0); Game.hud.flash(Color(1.0, 0.85, 0.55), 0.4); l.fertig("beisser_gross"); b.zahm()
	c.shot(o + d * 5.0 - s * 1.4 + Vector3.UP * 1.5, o + Vector3.UP * 1.5, o + d * 4.4 - s * 1.1 + Vector3.UP * 1.4, o + Vector3.UP * 1.5, 3.6, 40, {"blur": 0.09}); snd("nilo_happy", -5); await w(0.6); await say("Er hatte bloß was zwischen den Zähnen.", 0.6); if gold: gold.visible = true
	Sfx.music(l.lied, 1.5); finish(1.0)
