class_name Cyber
extends Welt
## Bin-Bin-Insel: eine Insel wie eine 1 und eine 0, dazwischen der Glitch-Ecksee, in der Null die Stadt Electri*CITY.

const FIREWALL := 10              ## so viele Lichter braucht der Serverturm
const NOETIG := 16
var kopirr: Kopirr

func _ready() -> void:
	lied = "cyber"; tagzeit = "cyber"; grund("cyber"); start_yaw = PI; _boat_y = 0.3; boat_at(Vector3(-86, 0.3, 101.0), -PI / 2); look.mood("cyber"); _bilder(); ballons(true); if Game.flags.has("bin_fest"): fest_da()
	stand(Game.light_count(welt), 0.0)
	set_quality(Game.quality); story = StoryCyber.new(); add_child(story); story.setup(self); kopirr = get_node_or_null("Kopirr") as Kopirr; if kopirr: kopirr.beaten.connect(_geschafft)
	if fast: Game.state = Game.State.PLAY; Game.cam.make_current(); Game.hud.iris_in(0.1); Sfx.music(lied); return
	Game.hud.black(1.0, 0.0); await get_tree().process_frame
	if Game.entry in ["reise", "weiter"] and not Game.flags.has("cyber_da"): story.ankunft()
	elif Game.entry == "test": Game.hud.black(0.0, 0.0); Game.state = Game.State.PLAY; Game.cam.make_current()
	else: story.landen("", lied)
func _process(dt: float) -> void: beat_time += dt; schaukeln(); if Game.state == Game.State.PLAY and player: Sfx.intensity(Vector2(player.velocity.x, player.velocity.z).length() > 2.5)

# ---------------------------------------------------------------- See und Wolken
func im_see(p: Vector3) -> bool: return boden.art(p.x, p.z) == Boden.GLITCH
## Wer im Kampf vom Serverturm faellt, landet wieder oben
func turm_kampf() -> bool: return kopirr != null and Game.cam.boss_focus == kopirr
func tief(p: Vector3) -> float:
	if turm_kampf(): return 54.0
	if am_mast(): return player._sicher.y - 9.0
	return -99999.0 if p.y < -60.0 else (1.0 if im_see(p) else -2.6)
## Wer von der Antenne faellt, kommt im letzten Korb wieder zu sich
func am_mast() -> bool: return player != null and player._sicher != Vector3.INF and player._sicher.y > 66.0 and Vector2(player._sicher.x - 62.0, player._sicher.z + 58.0).length() < 14.0
func pixelig(p: Vector3) -> bool: return im_see(p) or turm_kampf() or am_mast()
func nass(p: Vector3) -> String: return "pixel" if im_see(p) else "wolke"
func spiegel(p: Vector3) -> float: return p.y if turm_kampf() or am_mast() else 1.0 if im_see(p) else -1.6

# ---------------------------------------------------------------- Mit jedem Licht wird es ruhiger
func stand(n: int, sek: float) -> void:
	var k := clampf(1.0 - 0.75 * n / float(NOETIG), 0.18, 1.0); var alt: float = get_meta("glitch_k", 1.0); set_meta("glitch_k", k)
	if sek <= 0.0: RenderingServer.global_shader_parameter_set("glitch_k", k)
	else: create_tween().tween_method(func(v: float) -> void: RenderingServer.global_shader_parameter_set("glitch_k", v), alt, k, sek)
	for e: Einheit in get_tree().get_nodes_in_group("einheiten"): e.stand(n, sek > 0.0)
	Sfx.wach(lied, clampf((n - 2) / 10.0, 0.0, 1.0))
func licht_gefunden(b: Licht, mesh: Node3D) -> void: super(b, mesh); stand(Game.light_count(welt), 0.0 if fast else 3.0)
func licht_zahl() -> String:
	var n := Game.light_count(welt); if n < FIREWALL: return "%d von %d für die Firewall" % [n, FIREWALL]
	return "%d von %d" % [n, NOETIG if n < NOETIG else Lichter.zahl(welt)]
func firewall_auf() -> bool: return Game.light_count(welt) >= FIREWALL

## Was auf den Bildschirmen laeuft, steht als Angabe am Haus: je Bildschirm [Feld, Takt, Anzahl]
func _bilder() -> void:
	for m: MeshInstance3D in find_children("schirm*", "MeshInstance3D", true, false):
		var q: Node = m.get_parent()
		while q != self and not q.has_meta("bilder"): q = q.get_parent()
		if q == self: continue
		var b: Array = q.get_meta("bilder"); var i := int(str(m.name).trim_prefix("schirm")); if i < b.size(): m.set_instance_shader_parameter("bild", float(b[i][0])); m.set_instance_shader_parameter("takt", float(b[i][1])); m.set_instance_shader_parameter("zahl", float(b[i][2])); m.set_instance_shader_parameter("weit", float(b[i][3]) if b[i].size() > 3 else 1.0)

# ---------------------------------------------------------------- Serverturm
func firewall(t: Turmtuer) -> void:
	if not firewall_auf(): _merk("Die Firewall lässt dich noch nicht durch.\nDie Einheiten brauchen erst noch %s." % _fehlt(FIREWALL - Game.light_count(welt)), 4.5); return
	Game.flags["firewall"] = true; Game.save_game(); if fast or not story.has_method("firewall"): t.auf()
	else: story.firewall(t)
## Kurze Szenen bei 5 und 10 Lichtern, bei 16 die Eroeffnung
func nach_licht(n: int) -> void:
	var s: StoryCyber = story; if Game.flags.has("bin_fest"): return
	if bereit(): await get_tree().create_timer(1.2).timeout; if Game.state == Game.State.PLAY: s.eroeffnung()
	if bereit(): return
	if n >= FIREWALL and not Game.flags.has("bin10"): Game.flags["bin10"] = true; Game.save_game(); await get_tree().create_timer(0.8).timeout; if Game.state == Game.State.PLAY and not _hat("turm1"): s.durchsage(); return
	if n >= 5 and n < FIREWALL and not Game.flags.has("bin5"): await get_tree().create_timer(1.6).timeout; if Game.state == Game.State.PLAY and player.is_on_floor() and Game.cam.boss_focus == null: Game.flags["bin5"] = true; Game.save_game(); s.nachmacher()
func bereit() -> bool: return not Game.flags.has("bin_fest") and Game.light_count(welt) >= NOETIG and Game.has_light(welt, "turm1")
## Nach der Eroeffnung steht Kopirrs Automat vor der Spielhalle, und er gleich daneben
func fest_da() -> void:
	if has_node("Automat"): return
	var o := StoryCyber.PLATZ + Vector3(0, 0, 2.6); var b := StaticBody3D.new(); b.name = "Automat"; b.add_to_group("glatt"); add_child(b); b.position = o; b.rotation.y = PI; b.add_child(StoryCyber.automat()); Ent.box(b, Vector3(2.3, 3.9, 2.0), Vector3(0, 1.95, 0))
	var k := Volk.new(); k.modell = "kopirr"; k.gross = 0.55; k.form = 11; k.wer = "Kopirr"; k.rolle = "kopirr"; k.name = "KopirrDa"; k.position = o + Vector3(2.4, 0, -0.6); k.rotation.y = PI - 0.3; add_child(k)
	for n in find_children("Gegner_*", "", false, false) + find_children("Laserauge*", "", false, false): if (n as Node3D).global_position.distance_to(StoryCyber.PLATZ) < 20.0 and str(n.get("gruppe")) in ["", "<null>"]: n.queue_free()
func _geschafft() -> void:
	if fast: fertig("kopirr"); kopirr.zahm(); Sfx.music(lied)
	else: story.boss_down(kopirr)

# ---------------------------------------------------------------- Aufgaben
func zeitlauf(gruppe: String, zeit: float) -> void:
	Game.hud.uhr(zeit); var n := get_tree().get_nodes_in_group("z_" + gruppe); for i in n.size(): (n[i] as Zeitkeks).an(zeit, 0.15 + i * 0.12)
func _merk(t: String, sek := 4.0) -> void:
	if t == "": return
	Game.hint.emit(t); await get_tree().create_timer(sek).timeout; if Game.hud._note_raw == t: Game.hint.emit("")
func merk_text(was: String, a := 0, b := 0) -> void:
	match was:
		"schloss": _merk("Falsche Zahl. Jeder Bildschirm in der Datenbank zeigt\neine Ziffer und darunter, an welcher Stelle sie kommt.", 5.0)
		"bot": _merk("Du hast den Paketroboter erwischt!")
		"kinder": if not Game.flags.has("kinder_text"): Game.flags["kinder_text"] = true; _merk("Aus einem Virenkind werden zwei kleine!\nHüpf denen auch noch auf den Kopf, dann sind sie weg.", 4.5)
		"ringe": _merk("Die Zeit ist um. Du hast %d von %d Ringen geschafft.\nStampf wieder auf den Knopf, dann geht es von vorne los." % [a, b], 5.0)
		"kabel": _merk("Das war noch nicht lang genug. Stampf wieder auf den Knopf,\ndann fangen die Kabel von vorne an.", 5.0)
		"steg": _merk("Hier legt nur das Floß an. Fahr damit bis an den Steg,\ndann bekommst du das Licht.", 5.0)
		"weg": _merk("Hier liegt erst etwas, wenn du auf jeder der sieben\nunsichtbaren Platten gestanden hast.", 5.0)
		"sturm": _merk("Die Tasten sind alle wieder da. Du kannst es gleich\nnoch mal versuchen.", 4.0)
		"spiel": _merk("Das waren alle drei Versuche. Stell dich einfach wieder\nvor den Automaten, wenn du noch mal willst.", 4.5)
		"wischer": if not Game.flags.has("wischer_text"): Game.flags["wischer_text"] = true; _merk("@Einheit@Neustart fertig. Oh, hallo!\nEntschuldigung, ich habe eben komplett gesponnen.", 4.5)

# ---------------------------------------------------------------- Gespraeche
## Aufgabe erledigt; das Licht darf noch daliegen
func _hat(id: String) -> bool: return Game.erledigt(welt, id)
func _fehlt(k: int) -> String: return "ein Licht" if k <= 1 else "%d Lichter" % k
func rede(v: Volk) -> String:
	var n := Game.light_count(welt); var ruhig := _hat("turm1"); var fest := Game.flags.has("bin_fest")
	match v.rolle:
		"blinkert":
			if fest: return "Guten Abend, Nilo! Alle Einheiten laufen, keine Störung.\nIch habe heute zum ersten Mal seit Wochen frei."
			if ruhig and n >= NOETIG and not Game.has_light(welt, "turm1"): return "Der Virus ist geschnappt!\nOben auf dem Serverturm liegt noch ein Licht.\nHolst du das bitte noch?"
			if ruhig: return "Der Virus ist geschnappt!\nWir brauchen nur noch %s, dann laufen\nalle Einheiten wieder." % _fehlt(NOETIG - n) if n < NOETIG else "Komm in die Stadt, vor der Spielhalle wartet alles auf dich!"
			if not "zeit" in Game.aufsaetze: return "Geh bitte zuerst zu Frau Register in die Datenbank,\nimmer geradeaus nach Norden.\nSie hat etwas für deinen kleinen Roboter."
			if n >= FIREWALL: return "Wir sind wieder genug Einheiten!\nDie Firewall am Serverturm ist offen.\nDu findest ihn mitten in Electri*CITY."
			return "Bitte sammel die Lichter weiter ein!\nUns %s, dann bekommen wir\ndie Firewall am Serverturm auf." % ("fehlt nur noch ein Licht" if FIREWALL - n == 1 else "fehlen noch %d Lichter" % (FIREWALL - n))
		"klaus": return "Hast du irgendwo ein Kabel gesehen? Zwei Meter, grau?\nIch bin gestern nur kurz einkaufen gewesen,\nund jetzt ist es weg." if not ruhig else "Mein Kabel ist wieder da! Dieser Kopirr hat es\nals Springseil benutzt. Kannst du dir das vorstellen?"
		"register":
			if fest: return "Unter V steht jetzt nur noch, was mit V anfängt.\nIch habe alles zweimal nachgesehen."
			if not "zeit" in Game.aufsaetze: return "Nicht anfassen! Ach so, du bist wegen der Lichter hier.\nDann nimm den Knopf da vorne. Damit bleiben Sachen\nfünf Sekunden lang stehen. Hier rennt ja sonst alles weg."
			if not _hat("db1"): return "Der Lasergang da drüben sollte eigentlich nur Diebe\nabhalten. Jetzt komme ich selbst nicht mehr durch.\nHalt die Laser mit dem Knopf an."
			if not _hat("db6"): return "Hinter mir stehen drei Kisten falsch herum im Gang.\nA gehört auf A, M auf M und Z auf Z.\nDas kann doch nicht so schwer sein!"
			var k := offen("kaefer"); if not _hat("db5") and k < 5: return "Das hast du gut gemacht! %s.\nIrgendwo hier in der Datenbank." % ("Ein Käfer fehlt noch" if k == 1 else "Es fehlen noch %s Käfer" % wort(k))
			if not _hat("db5"): return "Mir sind fünf Datenkäfer weggekrabbelt.\nDie fressen Löcher in die Akten!\nSammelst du sie bitte ein?"
			if not _hat("db4"): return "Den Tresor da hinten kriege ich nicht mehr auf.\nDie vier Ziffern dafür hängen auf den Bildschirmen\nin den Gängen, aber ich weiß nicht mehr, wo."
			if not _hat("db2") or not _hat("db7"): return "Den Tresor hast du auch aufbekommen, sehr gut!\nJetzt müsste nur noch jemand ganz oben nachsehen.\nIch habe es leider nicht so mit dem Klettern."
			return "Hier ist es endlich wieder ordentlich.\nTritt dir bitte die Füße ab, wenn du reinkommst."
		"ulla": return "Halt mal den Roboter an! Der rennt seit gestern mit\nmeinem Paket im Kreis und hört überhaupt nicht zu." if not _hat("db3") else "Danke, das Paket ist angekommen.\nEs waren Socken drin. Ich habe gar keine Füße."
		"volta":
			if not _hat("wald1"): return "Hi, ich bin Volta! Ich will die große Lampe zum Laufen\nbringen. Stampf auf die Kacheln, dann drehen sie sich.\nDer Strom muss vom Akku bis zur Lampe kommen."
			if not _hat("wald3"): return "Im Osten steht noch meine Logikplatine.\nBei UND müssen beide an sein, bei ODER reicht einer,\nund NICHT macht aus an einfach aus."
			var e := offen("einheiten"); if not _hat("wald4") and e < 4: return "Du kriegst das super hin! %s.\nEinfach wieder auf den Kopf hüpfen." % ("Eine Einheit spinnt noch" if e == 1 else "%s Einheiten spinnen noch" % wort(e).capitalize())
			if not _hat("wald4"): return "Hier rennen vier Antivirus-Einheiten rum und spinnen.\nHüpf ihnen auf den Kopf, da sitzt der Knopf\nzum Neustarten."
			return "Zieh mich mal hinten auf, wenn du Zeit hast.\nIch bastel gerade an einem Toaster, der Musik macht."
		"wendel": return "Früher hab ich hier das Wetter gezeigt. Jetzt zeig ich\nnur noch Wind, Wind und Wind. Spring in den Luftstrom\nund halt {jump} gedrückt, dann schwebst du weit." if not _hat("wind1") else "Morgen wird es windig. Übermorgen auch.\nEigentlich immer, wir haben halt sehr viele Lüfter."
		"tippi":
			if not _hat("taste1"): return "Willkommen auf dem Tastenfeld! Spring auf die Buchstaben,\ndann stehen sie oben auf dem Bildschirm.\nAber bitte ohne Tippfehler, da bin ich empfindlich."
			var fr := ($Tastatur as Tastatur).stufe; if not _hat("taste2") and fr in [2, 3]: return "Richtig! Die zweite Frage steht schon oben." if fr == 2 else "Jetzt kommt die letzte Frage.\nLies sie dir in Ruhe durch."
			if not _hat("taste2"): (($Tastatur) as Tastatur).fragen(); return "Prima, alles richtig geschrieben!\nDann habe ich jetzt drei Rätsel für dich.\nDie erste Frage steht schon oben, spring einfach die Antwort."
			return "Du kannst ja richtig gut buchstabieren!\nTipp ruhig weiter, was dir einfällt."
		"laden": return "Du hast den ganzen Laden leer gekauft!\nKomm trotzdem gern vorbei, ich spiel dir was vor." if Kleider.von(welt).all(func(k: String) -> bool: return k in Game.kleider) else "Hör mal, die Kopfhörer hier leuchten im Takt!\nStell dich auf die Matte und probier sie auf.\nIch hab früher auch mal in einer Band gespielt."
		"jojo":
			if bereit(): (story as StoryCyber).eroeffnung(); return ""
			if ruhig and not fest: return "Du hast den Virus geschnappt? Echt jetzt?\nSobald alle Einheiten wieder laufen, gibt es hier\nvor der Spielhalle ein Fest!"
			if fest: return "Kopirr wohnt jetzt bei uns! Der kann ALLE Spiele,\naber er schummelt. Ich hab ihn schon dreimal erwischt!"
			if ["spiel1", "spiel2", "spiel3", "spiel4"].all(func(q: String) -> bool: return _hat(q)): return "Du hast alle vier geschafft! ALLE!\nDas muss ich sofort Tippi erzählen!"
			return "Hallo hallo hallo! Willst du spielen? Stell dich vor einen\nAutomaten, dann saugt der dich rein. Ist gar nicht\nschlimm, mir passiert das jeden Tag!"
		"tv": return "Ich habe neunundneunzig Programme, und auf allen\nkommt nur noch dieser Virus." if not ruhig else "Endlich läuft wieder was anderes!\nGleich kommt eine Sendung über Schnecken."
		"roller": return "Die Hochbahn fährt immer im Kreis.\nWenn du auf dem Dach mitfährst, zieh bei den Schildern\nden Kopf ein. Von mir hast du das aber nicht."
		"kopirr": return "Noch eine Runde, noch eine Runde!\nDiesmal schummel ich auch nur ein bisschen. Versprochen!"
	return v.text
