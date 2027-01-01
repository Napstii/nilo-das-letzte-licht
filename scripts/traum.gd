class_name Traum
extends Welt
## Schlummerland: Decken und Matratzen auf Wolken. Miras Birnen leuchten ueberall, deshalb kann keiner mehr schlafen.
const NOETIG := 20
const TOR := 14                   ## so viele Lichter braucht der Weg zum Himmelbett

func _ready() -> void:
	lied = "traum"; tagzeit = "traum"; grund("traum"); start_yaw = PI; _boat_y = 4.6; ballons(true); stand(Game.light_count(welt), 0.0)
	story = StoryTraum.new(); add_child(story); story.setup(self); daunela = get_node_or_null("Daunela") as Daunela; if daunela: daunela.beaten.connect(_geschafft)
	set_quality(Game.quality); Game.state = Game.State.PLAY; Game.cam.make_current(); Game.hud.iris_in(0.1)
var daunela: Daunela
func _geschafft() -> void:
	if fast: fertig("daunela"); daunela.zahm(); Sfx.music(lied)
	else: story.boss_down(daunela)
## Die Himmelstreppe: erst mit vierzehn Lichtern haengen die Wachen die Kordel aus
func bettor(t: Bettor) -> void:
	Game.flags["bettor"] = true; Game.save_game(); if fast: t.auf()
	else: story.bettor(t)
func _process(dt: float) -> void: beat_time += dt; schaukeln(); if Game.state == Game.State.PLAY and player: Sfx.intensity(Vector2(player.velocity.x, player.velocity.z).length() > 2.5)

# ---------------------------------------------------------------- Es wird Abend
var abend := 0.0
## 0 = viel zu hell, 1 = Abendrot, 2 = Nacht. Jedes Licht macht es ein Stueck dunkler; Nacht wird es erst, wenn die Koenigin schlaeft
func abend_soll(n: int) -> float: return 2.0 if Game.flags.has("traum_fest") else clampf(n / float(NOETIG), 0.0, 1.0)
func stand(n: int, sek: float) -> void: abend_an(abend_soll(n), sek)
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
func nass(_p: Vector3) -> String: return "wolke"
func spiegel(p: Vector3) -> float: return 1.0 if p.y > -60.0 else p.y
func licht_gefunden(b: Licht, mesh: Node3D) -> void: super(b, mesh); stand(Game.light_count(welt), 0.0 if fast else 3.0)

static func komma(cs: int) -> String: return ("%.2f" % (cs / 100.0)).replace(".", ",")
## Stoppuhr beim Rodeln: 0:07,3
static func zeit_text(t: float) -> String: return "%d:%02d,%d" % [int(t / 60.0), int(t) % 60, int(t * 10.0) % 10]
# ---------------------------------------------------------------- Gespraeche
func rede(v: Volk) -> String:
	var n := Game.light_count(welt); var fehlt := TOR - n
	match v.rolle:
		"wache0": return "Halt! Hier geht es zur Königin.\nKomm wieder, wenn es nicht mehr so grell ist!" if not Game.flags.has("bettor") else "Chrrr ... keiner kommt hier ... chrrr ..."
		"wache1": return ("Ab vierzehn Lichtern hängen wir die Kordel aus.\n%s noch." % ("Eins fehlt dir" if fehlt == 1 else "%s fehlen dir" % wort(fehlt).capitalize())) if not Game.flags.has("bettor") else "Chrrr ... Losungswort ... chrrr ..."
		"kuno":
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
