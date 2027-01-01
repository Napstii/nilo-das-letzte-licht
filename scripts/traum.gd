class_name Traum
extends Welt
## Schlummerland: Decken und Matratzen auf Wolken. Miras Birnen leuchten ueberall, deshalb kann keiner mehr schlafen.
const NOETIG := 20
const TOR := 14                   ## so viele Lichter braucht der Weg zum Himmelbett

func _ready() -> void:
	lied = "traum"; tagzeit = "traum"; grund("traum"); start_yaw = PI; _boat_y = 4.6; ballons(true); boat_at(Vector3(3.9, 4.6, 134.6), 0.0); stand(Game.light_count(welt), 0.0)
	story = StoryTraum.new(); add_child(story); story.setup(self); daunela = get_node_or_null("Daunela") as Daunela; if daunela: daunela.beaten.connect(_geschafft)
	set_quality(Game.quality)
	if fast: Game.state = Game.State.PLAY; Game.cam.make_current(); Game.hud.iris_in(0.1); Sfx.music(lied); return
	Game.hud.black(1.0, 0.0); await get_tree().process_frame
	if Game.entry in ["reise", "weiter"] and not Game.flags.has("traum_da"): story.ankunft()
	elif Game.entry == "test": Game.hud.black(0.0, 0.0); Game.state = Game.State.PLAY; Game.cam.make_current()
	else:
		await story.landen("", lied); nach_licht(0)      # wer vor einer der Szenen gespeichert hat, sieht sie jetzt
var daunela: Daunela
## Kuno gibt es nur einmal: Zu sehen ist immer nur der in der Naehe
func _ein_kuno() -> void:
	if Game.state != Game.State.PLAY or player == null: return
	var a := get_node_or_null("Kuno") as Volk; var b := get_node_or_null("KunoOben") as Volk; if a == null or b == null: return
	var nah := player.global_position.distance_squared_to(a.global_position) < player.global_position.distance_squared_to(b.global_position); a._m.visible = nah; b._m.visible = not nah
func _geschafft() -> void:
	if fast: fertig("daunela"); daunela.zahm(); Sfx.music(lied)
	else: story.boss_down(daunela)
## Die Himmelstreppe: erst mit vierzehn Lichtern haengen die Wachen die Kordel aus
func bettor(t: Bettor) -> void:
	Game.flags["bettor"] = true; Game.save_game(); if fast: t.auf()
	else: story.bettor(t)
func _process(dt: float) -> void: beat_time += dt; schaukeln(); _ein_kuno(); _leiern(); if Game.state == Game.State.PLAY and player: Sfx.intensity(Vector2(player.velocity.x, player.velocity.z).length() > 2.5)
## Je naeher an der Albtraum-Ecke, desto schiefer laeuft die Spieluhr
func _leiern() -> void:
	if player == null: return
	var p := player.global_position; var d := Vector2(p.x + 106.7, p.z + 76.6).length(); Sfx.schief(smoothstep(62.0, 34.0, d) if p.y > -60.0 else 0.0)

# ---------------------------------------------------------------- Es wird Abend
var abend := 0.0
## 0 = viel zu hell, 1 = Abendrot, 2 = Nacht. Jedes Licht macht es ein Stueck dunkler. Nacht wird es nur in der Szene gute_nacht;
## gespielt wird immer vor dem Schlafengehen, denn Sternplatten soll es nur unter dem Schirm geben
func abend_soll(n: int) -> float: return 1.0 if Game.flags.has("traum_fest") else pow(clampf(n / float(NOETIG), 0.0, 1.0), 0.6)
func stand(n: int, sek: float) -> void: abend_an(abend_soll(n), sek); Sfx.wach(lied, clampf((n - 2) / 14.0, 0.0, 1.0))
func abend_an(z: float, sek: float) -> void:
	if sek <= 0.0: _abend(z)
	else: create_tween().tween_method(_abend, abend, z, sek).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
func _abend(v: float) -> void:
	abend = v; RenderingServer.global_shader_parameter_set("abend", v); if v <= 1.0: look.misch("traum", "traum_abend", v)
	else: look.misch("traum_abend", "traum_nacht", v - 1.0)

var zimmer: Traumraum                 ## hier ist Nilo gerade drin
func tief(p: Vector3) -> float:
	if p.y > -60.0: return 0.0
	return zimmer.tiefe() if zimmer else -99999.0
func karten_ort() -> Vector3: return zimmer.tuer.davor() if zimmer and zimmer.tuer else super()      # in den Zimmern: vor der Tuer, durch die er kam
func nass(_p: Vector3) -> String: return "wolke"
## Decken und Laken geben unter den Fuessen nach; nur auf der Weide waechst Gras
func bodenart(p: Vector3) -> int: return Boden.NICHTS if boden == null or p.y < -60.0 else (Boden.WIESE if Vector2(p.x - 106.7, p.z - 39.4).length() < 44.0 or Vector2(p.x - 165.0, p.z - 73.0).length() < 14.0 else Boden.STOFF)
func spiegel(p: Vector3) -> float: return 1.0 if p.y > -60.0 else p.y
func licht_gefunden(b: Licht, mesh: Node3D) -> void: super(b, mesh); stand(Game.light_count(welt), 0.0 if fast else 3.0)

func licht_zahl() -> String:
	var n := Game.light_count(welt); if n < TOR: return "%d von %d für die Wachen am Himmelbett" % [n, TOR]
	return "%d von %d" % [n, NOETIG if n < NOETIG else Lichter.zahl(welt)]
func bereit() -> bool: return not Game.flags.has("traum_fest") and Game.light_count(welt) >= NOETIG and Game.has_light(welt, "bett1")
## Darf gerade eine Szene dazwischenkommen?
func _ruhe() -> bool: return Game.state == Game.State.PLAY and zimmer == null and player.is_on_floor() and not player._dead and Game.cam.boss_focus == null and player.global_position.y > -50.0 and not Game.cam.fest.is_valid()
## Bei sechs und zwoelf Lichtern eine kurze Szene, mit zwanzig und der schlafenden Koenigin die grosse Nacht
var _wartet := false
func nach_licht(_n: int) -> void:
	if _wartet or Game.flags.has("traum_fest"): return
	_wartet = true; await get_tree().create_timer(1.2).timeout
	while is_inside_tree() and _dran() != "" and not _ruhe(): await get_tree().create_timer(0.5).timeout
	_wartet = false; if not is_inside_tree(): return
	var s: StoryTraum = story
	match _dran():
		"nacht": s.gute_nacht()
		"traum12": Game.flags["traum12"] = true; Game.flags["traum6"] = true; Game.save_game(); s.wutruf()
		"traum6": Game.flags["traum6"] = true; Game.save_game(); s.rosa()
func _dran() -> String:
	var n := Game.light_count(welt); if bereit(): return "nacht"
	if n >= 12 and not Game.flags.has("traum12") and not Game.flags.has("bettor"): return "traum12"
	return "traum6" if n >= 6 and n < 12 and not Game.flags.has("traum6") else ""

static func komma(cs: int) -> String: return ("%.2f" % (cs / 100.0)).replace(".", ",")
## Stoppuhr beim Rodeln: 0:07,3
static func zeit_text(t: float) -> String: return "%d:%02d,%d" % [int(t / 60.0), int(t) % 60, int(t * 10.0) % 10]
# ---------------------------------------------------------------- Gespraeche
func _hat(id: String) -> bool: return Game.erledigt(welt, id)
static func _fehlt(k: int) -> String: return "ein Licht" if k <= 1 else "%s Lichter" % wort(k)
func rede(v: Volk) -> String:
	var n := Game.light_count(welt); var fehlt := TOR - n
	var fest := Game.flags.has("traum_fest"); var ruhig := _hat("bett1"); var schirm := "schirm" in Game.aufsaetze
	match v.rolle:
		"koernchen":
			if bereit(): nach_licht(0); return "Mit der Königin sind es zwanzig Lichter!\nIch hol nur schnell meinen Sand."
			if fest: return "Zwanzig Uhr schlafen, sieben Uhr aufstehen.\nDazwischen habe ich endlich auch mal frei." if n < Lichter.zahl(welt) else "Dreiunddreißig von dreiunddreißig Birnen sind weg!\nDas trage ich mit Goldstift in den Plan ein."
			if not schirm: return "In der Kiste da drüben im Westen liegt mein Nachtschirm.\nNimm ihn ruhig, ich hab ihn sowieso nur dreimal benutzt."
			if ruhig: return "Die Königin schläft! Jetzt noch %s,\ndann kann ich endlich wieder Sand streuen." % _fehlt(NOETIG - n)
			if n >= TOR: return "Die Wachen stehen auf der anderen Seite vom Treppenhaus,\nimmer geradeaus nach Norden. Grüß die Königin von mir.\nAber aus sicherer Entfernung!"
			if n >= 6: return "Der Himmel ist schon ein bisschen rosa!\nNoch %s, dann lassen dich die Wachen hoch." % _fehlt(TOR - n)
			return "Geh ruhig überall hin, wo es hell ist.\nWir brauchen zwanzig Lichter weniger, dann wird es\nhier wieder dunkel genug zum Schlafen."
		"lotte":
			if fest: return "Kommst du noch mal zur Kissenschlacht?\nAusgeschlafen werf ich viel besser!" if not _hat("ufer4") else "Ich hab heute zehn Stunden am Stück geschlafen.\nLina auch. Sagt sie."
			if not _hat("ufer3"): return "Lina hat mir auf die Nase geatmet! Jetzt machen wir\neine Kissenschlacht, und wer verliert, der hat Schuld.\nStampf auf den Knopf am Bett, dann geht es los!"
			if not _hat("ufer4"): return "Das war doch nur zum Aufwärmen! Diesmal machen\nalle mit, auch die vom Nachbarbett."
			return "Gegen dich spielen wir nicht mehr. Du bist so wach,\ndas ist richtig gemein!"
		"lina":
			if fest: return "Lotte schnarcht doch. Ich hab es jetzt\nmit eigenen Ohren gehört."
			if not _hat("ufer3"): return "Ich hab gar nicht geatmet! Also, doch.\nAber nicht ihr auf die Nase!"
			if not _hat("ufer4"): return "Lotte will noch mal. Lotte will IMMER noch mal."
			return "Lotte hat gesagt, dass sie gar nicht müde ist.\nDabei hat sie gestern ihren Kakao gekämmt."
		"nr48":
			if fest: return "Gestern bin ich bis sieben gekommen!\nNormal schlafen alle spätestens bei dreißig."
			if not _hat("schaf1"): return "Stell dich in die Bude und stampf auf den Knopf,\ndann springen die Schafe. Du musst sie für mich\nzählen, ich komm immer nur bis ... chrrr ..."
			if not _hat("schaf4"): return "Traust du dich an alle achtundvierzig? Das hat noch nie\njemand geschafft, normal schlafen alle bei drei ...\nchrrr ... ßig."
			return "Du bist beim Zählen kein einziges Mal eingeschlafen.\nBist du vielleicht gar kein ... chrrr ... Schaf?"
		"bodo":
			if fest and _hat("alb1"): return "Nachts lass ich jetzt immer einen Stern an.\nEiner reicht. Na gut, zwei."
			if not _hat("alb1"): return "Psst! Nicht so laut. Da unten ist es total dunkel,\nund meine fünf Leuchtsterne sind alle weggerollt.\nHolst du sie mir? Aber bleib bloß im Licht!"
			return "Danke noch mal. Ich bin ja das Monster unterm Bett,\naber unterm Bett ist es echt gruselig."
		"anton":
			if fest: return "Da war wieder dieses Licht, ganz hinten.\nIch hab die längste Leiter genommen. Keine Chance."
			if not _hat("mond2"): return "Ich flick hier die Sterne. Kann aber nichts sehen\nbei dem Licht. Lauf du mal die Sternbilder ab,\nin einem Zug, ohne eine Linie doppelt."
			if not _hat("mond4"): return "Die Sternbilder hängen. Mir fehlt Nachschub.\nHau auf den Gong und fang, was runterkommt."
			if not _hat("mond3"): return "Eins hab ich noch. Den Wal, den großen.\nDa beiß ich mir seit elf Jahren die Zähne dran aus."
			if not _hat("mond5"): return "Mein Mond eiert. Einer muss mal drauf laufen,\ndamit er sich einrollt. Ich bin zu schwer."
			return "Läuft alles. Mehr sag ich nicht,\nsonst geht wieder was kaputt."
		"laden": return "Jetzt hast du alles, was ich habe, Schätzchen.\nSetz dich doch trotzdem ein bisschen zu mir." if Kleider.von(welt).all(func(k: String) -> bool: return k in Game.kleider) else ("So gut hab ich seit Jahren nicht geschlafen, Schätzchen!\nProbier die Mütze auf, die hält die Ohren warm." if fest else "Du siehst aber müde aus, Schätzchen. Stell dich auf\ndie Matte und probier mal die lange Mütze,\ndie hab ich selbst gestrickt.")
		"wache0": return ("Guten Abend! Die Königin hat ausgeschlafen\nund ist jetzt viel netter. Meistens." if fest else "Halt! Hier geht es zur Königin.\nKomm wieder, wenn es nicht mehr so grell ist!") if fest or not Game.flags.has("bettor") else "Chrrr ... keiner kommt hier ... chrrr ..."
		"wache1": return ("Ab vierzehn Lichtern hängen wir die Kordel aus.\n%s noch." % ("Eins fehlt dir" if fehlt == 1 else "%s fehlen dir" % wort(fehlt).capitalize())) if not Game.flags.has("bettor") else "Chrrr ... Losungswort ... chrrr ..."
		"kuno":
			if fest: return "Ich hab heute Morgen alle geweckt! Um fünf vor sieben!\nDie haben vielleicht geschimpft. Herrlich!"
			if not _hat("kind4"): return "Ich hab seit neun Tagen keinen mehr geweckt. Und jetzt\nsind mir auch noch drei kleine Wecker ausgebüxt!\nDie schlafen aber ein, sobald es dunkel wird."
			return "Da stehen sie ja alle drei wieder! Danke.\n" + ("Ich geh nachher rodeln, oben beim Himmelbett.\nKommst du mit?" if Game.flags.has("bettor") else "Ich drück sie heute Abend extra nicht so fest.")
		"kuno_rodel":
			var z := float(Game.flags.get("rodel_zeit", 0.0)); if Game.has_light(welt, "rodel2"): return "%s Sekunden! Ich hab extra noch mal nachgerechnet.\nDu stehst jetzt ganz oben auf der Liste." % komma(roundi(z * 100.0))
			if Game.has_light(welt, "rodel1"): return "Mein Rekord steht bei %s Sekunden.\nDu hast bis jetzt %s geschafft. Noch eine Runde?" % [komma(roundi(Rodelbahn.MEISTER * 100.0)), komma(roundi(z * 100.0))]
			return "Ich muss sowieso die ganze Nacht wach bleiben,\nalso rodel ich. Setz dich auf das rote Kissen, dann fahren wir um die Wette!" if z <= 0.0 else "Willst du noch mal? Das rote Kissen\nliegt schon wieder oben."
	return v.text
# ---------------------------------------------------------------- Hinweise
func _merk(t: String, sek := 3.5) -> void:
	if t == "": return
	Game.hint.emit(t); await get_tree().create_timer(sek, false).timeout; if Game.hud._note_raw == t: Game.hint.emit("")
const ZAEHL := {"alle": ["Zähl alle Schafe, die über den Zaun springen.\nWer vorher umdreht, zählt nicht mit.", "sind gesprungen"], "schwarz": ["Und jetzt zähl nur die schwarzen Schafe.", "schwarze waren dabei"], "muetze": ["Diesmal zählst du die Schafe mit Mütze.\nAber sie kommen von beiden Seiten!", "hatten eine Mütze auf"]}
func merk_text(was: String, a := 0, b := 0) -> void:
	match was:
		"schaf_ansage": _merk("@Nummer 48@" + ("Jetzt kommen alle! Zähl gleichzeitig die schwarzen\nund die mit Mütze. Ich frag dich nach beidem." if a == 1 else ZAEHL[["alle", "schwarz", "muetze"][b]][0]), 3.3)
		"schaf_frage_alle": _merk("@Nummer 48@Und, wie viele sind gesprungen?\nHüpf auf das Schaf mit der richtigen Zahl.", 7.0)
		"schaf_frage_schwarz": _merk("@Nummer 48@Wie viele schwarze waren dabei?\nHüpf auf das Schaf mit der richtigen Zahl.", 7.0)
		"schaf_frage_muetze": _merk("@Nummer 48@Und wie viele hatten eine Mütze auf?\nHüpf auf das Schaf mit der richtigen Zahl.", 7.0)
		"schaf_falsch_alle": _merk("@Nummer 48@Leider falsch, es waren %d.\nVersuchen wir die Runde noch mal." % a, 2.5)
		"schaf_falsch_schwarz": _merk("@Nummer 48@Nein, %d schwarze waren es.\nWir machen die Runde noch mal." % a, 2.5)
		"schaf_falsch_muetze": _merk("@Nummer 48@Knapp daneben, %d hatten eine Mütze.\nNoch mal von vorn." % a, 2.5)
		"schaf_richtig": _merk("@Nummer 48@Stimmt genau!" + (" Und jetzt das andere." if a == 0 else "\nDie nächste Runde wird schwieriger."), 2.5)
		"schaf_fertig": _merk("@Nummer 48@" + ("Alles richtig! Ich bin dabei dreimal eingenickt." if a == 0 else "Beides richtig, bei achtundvierzig Schafen!\nDas schaffe nicht mal ich."), 4.5)
		"schaf_zurueck": _merk("Stell dich wieder in die Zählbude,\ndann geht es weiter.", 5.0)
		"schaf_weg": _merk("Von hier aus kannst du nicht zählen.\nStampf in der Bude wieder auf den Knopf.", 4.0)
		"bett_hand": _merk("Im Dunkeln packen dich die Handschuhe.\nBleib in den Lichtflecken, sie drehen sich mit der Lampe.", 4.5)
		"bodo_los": _merk("@Bodo@Meine fünf Leuchtsterne sind überall hingerollt!\nIch trau mich nicht hin, da ist es so dunkel.", 5.0)
		"bodo_noch": _merk("@Bodo@" + ("Jetzt fehlt nur noch einer!" if a == 1 else "Super, den ersten hast du! Dann sind es noch %s." % wort(a)), 3.0)
		"bodo_fertig": _merk("@Bodo@Alle fünf! Jetzt kann ich wieder schlafen.\nDie Glühbirne kannst du mitnehmen.", 5.0)
		"flur_weg": _merk("Komisch, die Tür kommt überhaupt nicht näher.\nSie läuft vor dir weg!", 4.0)
		"flur_tipp": _merk("Die Tür ist schüchtern. Wenn du von ihr weggehst,\nkommt sie dir hinterher.", 5.0)
		"flur_da": _merk("Sie ist dir den ganzen Weg nachgelaufen.\nDreh dich mal um!", 4.0)
		"test_los": _merk("Spring auf die Bank, dann fängt der Test an. Stell dich auf die\nrichtige Antwort oder stampf drauf. Nach drei Fehlern geht es von vorn los.", 7.0)
		"test_weg": _merk("Wer mitten im Test geht, fängt von vorn an.\nSetz dich wieder auf die Bank, wenn du so weit bist.", 4.5)
		"test_durch": _merk("Durchgefallen! Setz dich wieder auf die Bank,\ndann gibt es neue Fragen.", 4.5)
		"test_eins": _merk("Alle neun geschafft" + (", und das ohne einen Fehler!" if a == 0 else (" mit nur einem Fehler!" if a == 1 else "! Zwei Fehler sind erlaubt.")), 4.5)
		"rueckfeder": if not Game.flags.has("rueckfeder_text"): Game.flags["rueckfeder_text"] = true; _merk("Unten ist eine Feder herausgesprungen. Falls du runterfällst,\nbist du damit gleich wieder hier oben.", 4.5)
		"rodel_schirm": _merk("@Kuno@Ohne Nachtschirm lass ich dich nicht auf die Bahn.\nDa fehlen drei Stücke, die gibt es nur nachts.", 4.0)
		"rodel_los": _merk("Lenk nach links und rechts, zum Hüpfen drück {jump}.\nDunkle Nähte halten nur bei Nacht, gelbe nur bei Licht!", 5.0)
		"rodel_luecke": _merk("Über die dunklen Nähte kommst du nur mit offenem Nachtschirm.", 3.0)
		"rodel_luecke_tag": _merk("Die gelben Nähte halten nur bei Licht. Klapp den Schirm vorher zu!", 3.0)
		"rodel_sieg": _merk("@Kuno@%s Sekunden, und du warst vor mir unten!\n%s" % [komma(a), "Und mein Rekord ist auch futsch. Ich glaub, ich spinne!" if b <= 0 else "Mein Rekord hält aber noch. Da fehlen dir %s Sekunden." % komma(b)], 6.0)
		"rodel_verloren": _merk("@Kuno@Erster! Du hast %s Sekunden gebraucht.\nFahr durch mehr Ringe, dann wirst du schneller." % komma(a), 6.0)
		"murmel_los": _merk("Die Murmel rollt dir unter den Füßen weg.\nLauf gegen und spring rechtzeitig über die Balken!", 4.5)
		"wecker_noch": _merk("Der ist aus. " + ("Jetzt fehlt nur noch einer." if a == 1 else "Zwei laufen noch herum.") if a > 0 else "Alle drei Wecker sind aus. Endlich Ruhe!", 3.5)
		"brumm_los": _merk("Brummbert ist wach! Lock ihn in einen Klotzturm.\nWenn ihm schwindlig ist, spring ihm auf den Knopf.", 5.0)
		"brumm_treffer": _merk("Treffer! " + ("Noch zweimal. Jetzt hat er Kinder dabei." if a == 2 else "Einmal noch, aber jetzt ist er richtig sauer!"), 3.5)
		"brumm_wackelt": _merk("Er wackelt schon! Noch ein Turm, dann ist ihm schwindlig.", 3.0)
		"brumm_sieg": _merk("Brummbert hat ausgebrummt.", 4.0)
		"brumm_weg": _merk("Brummbert hat sich wieder hingelegt.\nEin Sprung auf den Knopf weckt ihn auf.", 4.0)
		"treppe_null": _merk("Da hat etwas nicht gestimmt.\nJetzt bist du wieder ganz unten.", 3.5)
		"treppe_noch": _merk("Noch einmal richtig, dann bist du oben!", 3.0)
		"stern_los": _merk("Lauf jetzt von Stern zu Stern. Am Ende müssen\nalle %d Linien leuchten, und keine darf doppelt dran sein." % a, 4.0)
		"stern_keine": _merk("Zwischen den beiden Sternen ist gar keine Linie.\nFang noch mal von vorn an.", 3.5)
		"stern_doppelt": _merk("Über die Linie bist du schon gelaufen.\nFang noch mal von vorn an.", 3.5)
		"stern_pfeil": _merk("Auf der Linie liegt ein roter Pfeil.\nDa darfst du nur in Pfeilrichtung laufen.", 3.5)
		"stern_ende": _merk("Hier geht es nicht mehr weiter, und %s\nFang noch mal von vorn an." % ("eine Linie fehlt noch." if a == 1 else "%s Linien fehlen noch." % wort(a)), 3.5)
		"stern_weg": _merk("Der Faden ist gerissen, weil du von der Karte\ngegangen bist. Fang noch mal von vorn an.", 3.5)
		"stern_runde": _merk("Geschafft! " + ("Ein Sternbild kommt noch." if a == 1 else "%s Sternbilder kommen noch." % wort(a).capitalize()), 2.6)
		"stern_fertig": _merk("@Anton@Alle drei hängen! So schnell war ich\nin meinem ganzen Leben nicht.", 4.5)
		"wal_fertig": _merk("@Anton@Der Wal! Da oben ist er wirklich!\nIch hab elf Jahre dran gesessen.", 4.5)
		"regen_los": _merk("Fang die Sternschnuppen! Stell dich in die goldenen Kreise.\nDu brauchst %d. Bei Rot fällt etwas anderes herunter." % a, 4.0)
		"regen_daneben": _merk("Daneben! " + ("Jetzt muss jede sitzen." if a == 0 else "Eine darf dir noch entwischen." if a == 1 else "%s dürfen dir noch entwischen." % wort(a).capitalize()), 2.0)
		"regen_aus": _merk("%s Sternschnuppen waren es, sechzehn brauchst du.\nHau noch mal auf den Gong." % (wort(a).capitalize() if a <= 12 else str(a)) if a != 1 else "Eine Sternschnuppe war es, sechzehn brauchst du.\nHau noch mal auf den Gong.", 4.5)
		"regen_weg": _merk("Die Sternschnuppen fallen nur auf dem Platz beim Gong.\nHau noch mal drauf, dann geht es von vorn los.", 4.5)
		"regen_sieg": _merk("Sechzehn Sternschnuppen! Anton hat wieder\ngenug zum Flicken.", 4.0)
		"mond_erst": _merk("Hol dir erst das Licht hier oben.\nDanach kannst du den Mond rollen lassen.", 3.5)
		"mond_los": _merk("Gleich rollt der Mond los! Lauf gegen und\nspring über die Zäune. Runterfallen darfst du nicht.", 3.5)
		"mond_wende": _merk("Jetzt andersherum!" if a == 1 else "Und noch mal andersherum, jetzt richtig schnell!", 2.2)
		"mond_sieg": _merk("Der Mond steht wieder still,\nund du stehst immer noch oben!", 4.0)
		"mond_runter": _merk("Abgerutscht! Stampf auf den Knopf,\nwenn du es noch mal versuchen willst.", 3.5)
		"metronom_aus": _merk("Das Metronom ist stehen geblieben.\nStampf noch mal auf den Knopf.", 3.5)
		"buch_nass": _merk("Die Seite ist ganz nass, da kannst du nicht stehen.\nBleib auf den Wellen und den Schiffen.", 3.0)
		"buch_ende": _merk("Zehn, neun, acht ... ach egal, sie fliegt schon!", 3.5)
		"schlacht_los": _merk("Lauf über ein Kissen, dann hebst du es auf.\nMit {throw} wirfst du es. Die roten Ringe zeigen dir,\nwo gleich eins von denen landet." if a == 0 else "Jetzt werfen fünf auf einmal!\nDu darfst nur viermal getroffen werden.", 6.0)
		"schlacht_treffer": _merk("Getroffen! %s" % ("Noch einmal, dann bist du raus." if a == 1 else "Das darf dir noch %s Mal passieren." % wort(a)), 2.5)
		"schlacht_aus": _merk("Du bist raus! Stampf auf den Knopf,\ndann fängt eine neue Runde an.", 4.5)
		"schlacht_sieg": _merk("Gewonnen! Die schlafen jetzt erst mal." if a == 0 else "Alle fünf liegen flach! Das hat hier\nnoch nie jemand geschafft.", 4.5)
