class_name Traum
extends Welt
## Schlummerland: Decken und Matratzen auf Wolken. Miras Birnen leuchten ueberall, deshalb kann keiner mehr schlafen.
const NOETIG := 20
const TOR := 14                   ## so viele Lichter braucht der Weg zum Himmelbett

func _ready() -> void:
	lied = "traum"; tagzeit = "traum"; grund("traum"); start_yaw = PI; _boat_y = 4.6; ballons(true); stand(Game.light_count(welt), 0.0)
	story = StoryTraum.new(); add_child(story); story.setup(self)
	set_quality(Game.quality); Game.state = Game.State.PLAY; Game.cam.make_current(); Game.hud.iris_in(0.1)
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
		"murmel_los": _merk("Die Murmel rollt dir unter den Füßen weg.\nLauf gegen und spring rechtzeitig über die Balken!", 4.5)
		"wecker_noch": _merk("Der ist aus. " + ("Jetzt fehlt nur noch einer." if a == 1 else "Zwei laufen noch herum.") if a > 0 else "Alle drei Wecker sind aus. Endlich Ruhe!", 3.5)
		"brumm_los": _merk("Brummbert ist wach! Lock ihn in einen Klotzturm.\nWenn ihm schwindlig ist, spring ihm auf den Knopf.", 5.0)
		"brumm_treffer": _merk("Treffer! " + ("Noch zweimal. Jetzt hat er Kinder dabei." if a == 2 else "Einmal noch, aber jetzt ist er richtig sauer!"), 3.5)
		"brumm_wackelt": _merk("Er wackelt schon! Noch ein Turm, dann ist ihm schwindlig.", 3.0)
		"brumm_sieg": _merk("Brummbert hat ausgebrummt.", 4.0)
		"brumm_weg": _merk("Brummbert hat sich wieder hingelegt.\nEin Sprung auf den Knopf weckt ihn auf.", 4.0)
		"treppe_null": _merk("Da hat etwas nicht gestimmt.\nJetzt bist du wieder ganz unten.", 3.5)
		"treppe_noch": _merk("Noch einmal richtig, dann bist du oben!", 3.0)
		"metronom_aus": _merk("Das Metronom ist stehen geblieben.\nStampf noch mal auf den Knopf.", 3.5)
		"buch_nass": _merk("Die Seite ist ganz nass, da kannst du nicht stehen.\nBleib auf den Wellen und den Schiffen.", 3.0)
		"buch_ende": _merk("Zehn, neun, acht ... ach egal, sie fliegt schon!", 3.5)
		"schlacht_los": _merk("Lauf über ein Kissen, dann hebst du es auf.\nMit {throw} wirfst du es. Die roten Ringe zeigen dir,\nwo gleich eins von denen landet." if a == 0 else "Jetzt werfen fünf auf einmal!\nDu darfst nur viermal getroffen werden.", 6.0)
		"schlacht_treffer": _merk("Getroffen! %s" % ("Noch einmal, dann bist du raus." if a == 1 else "Das darf dir noch %s Mal passieren." % wort(a)), 2.5)
		"schlacht_aus": _merk("Du bist raus! Stampf auf den Knopf,\ndann fängt eine neue Runde an.", 4.5)
		"schlacht_sieg": _merk("Gewonnen! Die schlafen jetzt erst mal." if a == 0 else "Alle fünf liegen flach! Das hat hier\nnoch nie jemand geschafft.", 4.5)
