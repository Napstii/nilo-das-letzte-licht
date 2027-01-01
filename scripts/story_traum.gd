class_name StoryTraum
extends Buehne
## Zwischensequenzen im Schlummerland

# ---------------------------------------------------------------- Die zwei Bettpfosten vor der Himmelstreppe
func bettor(t: Bettor) -> void:
	begin(); var o := t.global_position; var g := _fest(o + Vector3(0.0, 0, 4.4)); var a := t.wache[0]; var b := t.wache[1]; _weg(o, 14.0); _an(a, a.global_position, 0.25, "idle"); _an(b, b.global_position, -0.25, "gaehn"); p.stage(g, PI); p.act("idle"); p.funke.stage(g + Vector3(-1.0, 1.4, 0.4), 5.0, true)
	c.shot(g + Vector3(1.8, 1.5, 3.4), o + Vector3(0, 1.9, 0), g + Vector3(1.3, 1.4, 2.5), o + Vector3(0, 2.0, 0), 5.0, 46, {"blur": 0.05, "fill": 0.4}); await w(0.5); a.play("talk"); await say("Halt! Zur Königin darf keiner hoch, sie ... ach, du bist das mit den Glühbirnen!", 0.2, "wache")
	c.shot(b.global_position + Vector3(-1.5, 2.2, 3.0), b.global_position + Vector3(0, 2.2, 0), b.global_position + Vector3(-1.2, 2.2, 2.6), b.global_position + Vector3(0, 2.25, 0), 7.0, 38, {"blur": 0.09, "fill": 0.5}); a.play("idle"); b.play("talk"); await say("Vierzehn Stück hat er schon weggeräumt. Dann darf er auch zu ihr ins Bett.", 0.2, "wache2"); b.play("gaehn"); await w(0.7)
	c.shot(g + Vector3(-1.4, 1.1, -1.9), g + Vector3.UP * 0.95, g + Vector3(-1.1, 1.05, -1.6), g + Vector3.UP * 0.95, 4.0, 40, {"blur": 0.12, "fill": 0.5}); await say("Ist sie denn sehr sauer?", 0.3)
	c.shot(a.global_position + Vector3(1.6, 2.2, 2.9), a.global_position + Vector3(0, 2.2, 0), a.global_position + Vector3(1.3, 2.2, 2.5), a.global_position + Vector3(0, 2.25, 0), 7.0, 38, {"blur": 0.09, "fill": 0.5}); a.play("talk"); await say("Sie wirft mit Kissen. Und wehe, du sagst ihr, dass sie müde aussieht!", 0.3, "wache")
	c.shot(o + Vector3(0.6, 1.6, 6.6), o + Vector3(0, 1.7, 0), o + Vector3(0.3, 2.6, 7.6), o + Vector3(0, 4.4, -8.0), 5.6, 52); a.play("idle"); b.play("idle"); await w(0.3); t.auf(0.8); await w(1.3); a.play("schlaf"); b.play("schlaf"); snd("gaehn", -4, 0.7); await w(1.1)
	c.shot(g + Vector3(1.2, 1.15, -2.0), g + Vector3.UP * 0.95, g + Vector3(1.0, 1.1, -1.8), g + Vector3.UP * 0.95, 2.8, 40, {"blur": 0.12, "fill": 0.5}); p.act("notice", 0.1); await say("Schlafen die jetzt im Stehen?", 0.3); _heim(); p.stage(g, PI); Game.cam.snap(0.0); finish(0.8)

# ---------------------------------------------------------------- Koenigin Daunela
func boss_intro(b: Daunela) -> void:
	begin(); var o := b.home; var g := o + Vector3(0.6, 0, 7.2); var k := o + Daunela.SITZ + Vector3(0, 5.7, 0.9); p.stage(g, PI); p.act("idle"); p.funke.stage(g + Vector3(-1.1, 1.5, 0.3), 5.0, true); Sfx.music("", 0.5); b._neu("gaehn", 0.8, "idle"); snd("daunela_gaehn", 2)
	c.shot(g + Vector3(1.9, 0.8, 3.4), k + Vector3(0, -1.2, 0), g + Vector3(1.5, 1.0, 2.6), k + Vector3(0, -0.6, 0), 4.2, 54, {"blur": 0.03}); await w(3.0); b._neu("wach", 1.0, "redet"); snd("daunela_wut", 0); await w(0.4)
	c.shot(k + Vector3(2.6, -0.9, 8.0), k, k + Vector3(2.0, -0.6, 7.0), k + Vector3(0, 0.1, 0), 6.0, 44, {"blur": 0.05, "fill": 0.35}); await say("Huch! Wer steht denn da mit Schuhen auf meinem Bett?", 0.3, "daunela"); b._neu("idle")
	c.shot(g + Vector3(-1.5, 1.1, -2.0), g + Vector3.UP * 0.95, g + Vector3(-1.2, 1.05, -1.7), g + Vector3.UP * 0.95, 5.2, 40, {"blur": 0.12, "fill": 0.5}); await say("Ich bin Nilo. In deiner Krone steckt eine von unseren Glühbirnen.", 0.4)
	c.shot(k + Vector3(-2.8, 2.4, 6.0), k + Vector3(0, 2.6, -0.4), k + Vector3(-2.2, 1.0, 7.2), k + Vector3(0, 0.3, 0), 8.0, 42, {"blur": 0.06, "fill": 0.35}); b._neu("redet"); await say("Die gehört jetzt mir! Seit ich die habe, ist es immer hell, und ich muss nie wieder ins Bett.", 0.3, "daunela"); b._neu("idle")
	c.shot(g + Vector3(1.4, 1.1, -2.0), g + Vector3.UP * 0.95, g + Vector3(1.1, 1.05, -1.7), g + Vector3.UP * 0.95, 4.2, 40, {"blur": 0.12, "fill": 0.5}); await say("Du sitzt doch im Bett. Und gegähnt hast du auch gerade.", 0.4)
	b._neu("wut"); snd("daunela_wut", 2); c.shot(k + Vector3(1.6, -2.6, 6.2), k + Vector3(-0.3, 0.2, 0), k + Vector3(1.2, -2.4, 5.4), k + Vector3(-0.3, 0.3, 0), 3.2, 56, {"ease": "out", "roll0": -3.0, "roll1": 1.0}); c.kick(0.6); await say("Hab ich NICHT! Ich bin überhaupt nicht müde!", 0.0, "daunela")
	Game.hud.card("KÖNIGIN DAUNELA", "Will auf keinen Fall schlafen"); Sfx.music("daunela", 0.3); await w(2.1); Game.cam.snap(0.0); b.wake(); finish(0.7)
func boss_down(b: Daunela) -> void:
	begin(); b._raeum(); var o := b.home; var g := o + Vector3(1.2, 0, 0.9); var k := o + Daunela.SITZ + Vector3(0, 5.7, 0.9); p.stage(g, PI); p.act("idle"); p.funke.stage(g + Vector3(0.9, 1.5, 0.5), 5.0, true); Sfx.music("memory", 1.0); b._neu("gaehn", 0.9, "idle"); snd("daunela_gaehn", 2)
	c.shot(k + Vector3(2.8, -0.8, 8.4), k, k + Vector3(2.2, -0.6, 7.4), k, 6.4, 44, {"blur": 0.05, "fill": 0.35}); await w(2.5); b._neu("redet"); await say("Na gut. Ein ganz kleines bisschen müde vielleicht.", 0.4, "daunela"); b._neu("idle")
	c.shot(g + Vector3(-1.5, 1.1, -2.0), g + Vector3.UP * 0.95, g + Vector3(-1.2, 1.05, -1.7), g + Vector3.UP * 0.95, 4.4, 40, {"blur": 0.12, "fill": 0.5}); await say("Warum legst du dich dann nicht einfach hin?", 0.4)
	c.shot(k + Vector3(-1.9, 0.2, 5.6), k, k + Vector3(-1.5, 0.3, 4.8), k, 9.0, 40, {"blur": 0.08, "fill": 0.4}); b._neu("redet"); await say("Weil ich dann alles verpasse! Immer wenn ich schlafe, passiert was Tolles, und am nächsten Morgen erzählen es mir alle.", 0.6, "daunela"); b._neu("idle")
	c.shot(g + Vector3(1.5, 1.1, -2.0), g + Vector3.UP * 0.95, g + Vector3(1.2, 1.05, -1.7), g + Vector3.UP * 0.95, 6.4, 40, {"blur": 0.12, "fill": 0.5}); await say("Ihr habt doch einen Wecker! Kuno langweilt sich sowieso. Der holt dich, sobald was los ist.", 0.4)
	c.shot(k + Vector3(2.2, 0.0, 6.0), k, k + Vector3(1.9, 0.1, 5.4), k, 6.6, 42, {"blur": 0.07, "fill": 0.4}); b._neu("redet"); await say("Auch mitten in der Nacht?", 0.2, "daunela"); b._neu("idle"); await say("Auch mitten in der Nacht.", 0.3); b._neu("gaehn", 1.0); snd("daunela_gaehn", 0); await w(1.5)
	# Sie legt sich hin, dabei rutscht die Birne aus der Krone
	c.shot(o + Vector3(6.5, 5.0, 7.5), o + Vector3(0, 2.6, -5.0), o + Vector3(5.2, 4.2, 5.8), o + Vector3(0, 1.8, -5.0), 6.8, 46, {"blur": 0.04, "fill": 0.3}); b._neu("legt", 1.0, "liegt"); await say("Aber nur fünf Minuten ...", 0.0, "daunela"); await w(1.0); b._birne.visible = false; b._schein.light_energy = 0.0; snd("plopp", 0); l.fertig("daunela"); await w(1.2); snd("daunela_schnarch", 0); await w(1.6)
	c.shot(g + Vector3(-1.1, 1.1, 2.6), g + Vector3(0.2, 1.0, -1.0), g + Vector3(-0.9, 1.0, 2.2), g + Vector3(0.2, 1.0, -1.0), 3.4, 42, {"blur": 0.08, "fill": 0.5}); p.act("win", 0.15); await say("Gute Nacht, Königin.", 0.5); b.zahm(); _abbau(); Sfx.music(l.lied, 1.5); p.stage(g, PI); Game.cam.snap(0.0); Game.save_game(); finish(1.0)
