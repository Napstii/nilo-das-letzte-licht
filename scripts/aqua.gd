class_name Aqua
extends Welt
## Aquarialand: ein riesiges Aquarium mitten im Meer. Gespielt wird fast nur unter Wasser. Miras Birnen haben den Filter verstopft, deshalb ist alles trueb.
const NOETIG := 20
const TOR := 14                   ## so viele Lichter braucht das grosse Rad am Filterwerk
const WASSER := 40.0
const RAND := 47.0
const BX := 100.0
const BZ := 80.0
var spiegel_netz: MeshInstance3D
var kugeln: Array[Wasserkugel] = []      ## schwebendes Wasser im trockenen Turm
var trocken: Array[Trockenraum] = []     ## Luft unter Wasser, mit eigenem Wasserstand

func _ready() -> void:
	lied = "aqua"; tagzeit = "aqua"; schwimmbar = true; grund("aqua"); start_yaw = PI; _boat_y = WASSER - 0.15; boat_at(Vector3(6.5, _boat_y, 70.0), 0.4); stand(Game.light_count(welt), 0.0)
	story = StoryAqua.new(); add_child(story); story.setup(self); oktavia = get_node_or_null("Oktavia"); if oktavia: oktavia.beaten.connect(_geschafft)
	var he := get_node_or_null("Pumpenhebel") as Node3D; if he: he.rotation.x = StoryAqua._hebel(Game.flags.has("aqua_fest"))
	set_quality(Game.quality)
	if fast: Game.state = Game.State.PLAY; Game.cam.make_current(); Game.hud.iris_in(0.1); Sfx.music(lied); return
	Game.hud.black(1.0, 0.0); await get_tree().process_frame
	if Game.entry in ["reise", "weiter"] and not Game.flags.has("aqua_da"): story.ankunft()
	elif Game.entry == "test": Game.hud.black(0.0, 0.0); Game.state = Game.State.PLAY; Game.cam.make_current(); Sfx.music(lied)
	else: await story.landen("", lied); nach_licht(0)      # wer vor einer der Szenen gespeichert hat, sieht sie jetzt
var oktavia: Node3D
func _geschafft() -> void:
	if fast: fertig("oktavia"); oktavia.zahm(); Sfx.music(lied)
	else: story.boss_down(oktavia)
func licht_gefunden(b: Licht, mesh: Node3D) -> void: super(b, mesh); stand(Game.light_count(welt), 0.0 if fast else 3.0)
func licht_zahl() -> String:
	var n := Game.light_count(welt); if n < TOR: return "%d von %d für das große Rad am Filterwerk" % [n, TOR]
	return "%d von %d" % [n, NOETIG if n < NOETIG else Lichter.zahl(welt)]
func bereit() -> bool: return not Game.flags.has("aqua_fest") and Game.light_count(welt) >= NOETIG and Game.has_light(welt, "orgel1")
## Darf gerade eine Szene dazwischenkommen? Nicht im Filterwerk, nicht beim Rennen und nicht mitten in einer Aufgabe
func _ruhe() -> bool: return Game.state == Game.State.PLAY and not player._dead and Game.cam.boss_focus == null and not Game.cam.fest.is_valid() and not beschaeftigt() and not finster(player.global_position) and (player.is_on_floor() or player.st == Nilo.S.SWIM)
## Aufgaben mit Uhr oder Gegnern melden sich hier an
func beschaeftigt() -> bool: return get_tree().get_nodes_in_group("laeuft").any(func(n: Node) -> bool: return n.laeuft())
var _wartet := false
func nach_licht(_n: int) -> void:
	if _wartet or Game.flags.has("aqua_fest"): return
	_wartet = true; await get_tree().create_timer(1.2).timeout
	while is_inside_tree() and _dran() != "" and not _ruhe(): await get_tree().create_timer(0.5).timeout
	_wartet = false; if not is_inside_tree(): return
	var s: StoryAqua = story
	match _dran():
		"konzert": s.konzert()
		"aqua12": Game.flags["aqua12"] = true; Game.flags["aqua6"] = true; Game.save_game(); s.musikstunde()
		"aqua6": Game.flags["aqua6"] = true; Game.save_game(); s.klarer()
func _dran() -> String:
	var n := Game.light_count(welt); if bereit(): return "konzert"
	if n >= 12 and not Game.flags.has("aqua12") and not Game.flags.has("rad"): return "aqua12"
	return "aqua6" if n >= 6 and n < 12 and not Game.flags.has("aqua6") else ""
func _exit_tree() -> void: RenderingServer.global_shader_parameter_set("wasser", Vector4(-500, 1, 0, 0)); Sfx.tauchen(false)
func _process(dt: float) -> void:
	beat_time += dt; schaukeln(); _bild(dt)
	if Game.state == Game.State.PLAY and player: Sfx.intensity(player.velocity.length() > 3.0)

# ---------------------------------------------------------------- Wasser
static func im_becken(p: Vector3) -> bool: return absf(p.x) < BX + 0.5 and absf(p.z) < BZ + 0.5
## Filterwerk und Orgelsaal haengen hinter der Nordwand und sind ganz voll
static func im_werk(p: Vector3) -> bool: return p.z <= -BZ - 0.5 and p.z > -215.0 and p.x > -80.0 and p.x < 62.0 and p.y < 38.0
## Hier kommt kein Tageslicht hin: Filterwerk und die Gaenge unter dem Kies
const TANG := [[Vector3(33, 6.8, -18), Vector3(40, 6.6, -17), Vector3(47, 7.4, -14), Vector3(53, 7.0, -8), Vector3(54, 7.6, -1), Vector3(50, 10, 4), Vector3(43, 12.5, 3), Vector3(38, 16, -4), Vector3(41, 17.2, -12), Vector3(48, 17, -18), Vector3(55, 14.6, -18), Vector3(59, 11.5, -23), Vector3(58, 9.5, -28), Vector3(53.5, 9.6, -33)], [Vector3(47, 7.4, -14), Vector3(46, 7.6, -20), Vector3(42, 8.4, -25)], [Vector3(41, 17.2, -12), Vector3(34, 18.2, -14), Vector3(28, 17.2, -10)]]
## Im Tangtunnel sieht man die Hand vor Augen nicht
static func im_tang(p: Vector3) -> bool:
	if p.x < 24.0 or p.x > 65.0 or p.z < -38.0 or p.z > 10.0: return false
	for w: Array in TANG:
		for i in w.size() - 1:
			if Geometry3D.get_closest_point_to_segment(p, w[i], w[i + 1]).distance_to(p) < 3.9: return true
	return p.distance_to(TANG[0][12]) < 5.3
static func finster(p: Vector3) -> bool: return im_werk(p) or im_tang(p) or p.y < 1.5 and im_becken(p) and p.x < -38.0 and p.z > 46.0
var _oben := Vector3.UP
func tauch(p: Vector3) -> float:
	_oben = Vector3.UP; var t := WASSER - p.y if im_becken(p) else (maxf(4.0, WASSER - p.y) if im_werk(p) else -99.0)
	var ra := raum(p); if ra: t = ra.pegel() - p.y
	for k in kugeln: var d := k.tiefe(p); if d > t: t = d; _oben = (p - k.global_position).normalized() if p.distance_to(k.global_position) > 0.05 else Vector3.UP
	return t
func ober(p: Vector3) -> Vector3: tauch(p); return _oben
func kamera_ort(o: Vector3) -> Vector3:
	if not im_becken(o) or player == null: return o
	var unten := tauch(player.global_position + Vector3.UP * 0.62) > 1.3; var s := spiegel(o); if absf(o.y - s) > 0.40: return o
	o.y = s + (-0.40 if unten else 0.40); return o
func tief(p: Vector3) -> float: return -1.3 if not im_becken(p) and not im_werk(p) else -99999.0
func spiegel(p: Vector3) -> float: var r := raum(p); return r.pegel() if r else (WASSER if im_becken(p) else -1.0)
## Die Welt, in der ein Ding steht, auch waehrend sie noch aufgebaut wird
static func um(n: Node) -> Aqua:
	while n != null and not n is Aqua: n = n.get_parent()
	return n as Aqua
func raum(p: Vector3) -> Trockenraum:
	for r in trocken: if r.drin(p): return r
	return null

# ---------------------------------------------------------------- Gespraeche
func _hat(id: String) -> bool: return Game.erledigt(welt, id)
static func _fehlt(k: int) -> String: return "ein Licht" if k <= 1 else "%s Lichter" % wort(k)
func rede(v: Volk) -> String:
	var n := Game.light_count(welt); var fehlt := TOR - n; var alle := n >= Lichter.zahl(welt); var fest := Game.flags.has("aqua_fest"); var ruhig := _hat("orgel1"); var hupe := "hupe" in Game.aufsaetze; var rad := Game.flags.has("rad")
	match v.rolle:
		"quack":
			if fest: return "Ich habe die Regeln überarbeitet. Regel eins\nheißt jetzt: Nass werden ist erlaubt." if not _hat("ober3") else "Die Zwicks üben heimlich Kopfbälle.\nVerrat denen nicht, dass ich es dir gesagt hab."
			if not hupe: return "Langsam gehen! Hier wird nicht gerannt!\nAch, du willst ins Wasser? Dann spring rein,\naber vom Rand, nicht vom Hochsitz."
			if not _hat("ober1"): return "Siehst du die Reifen da draußen? Da springt man\ndurch. Einer nach dem anderen und ohne Trödeln!"
			return "Hupen ist verboten, Regel drei! Na gut.\nBei dir mach ich eine Ausnahme." if n < 20 else "Ich pfeife heute mal gar nicht.\nEs macht ja keiner mehr was falsch."
		"gluck":
			if bereit(): nach_licht(0); return "Zwanzig Lichter! Und Oktavia auch! Ich muss sofort\ndie Pumpen, blubb, wo ist der Schalter?"
			if fest: return "Alles läuft! Ich hab sogar den Helm dicht gekriegt,\nguck! ... Blubb. Fast." if not alle else "Dreiunddreißig! So klar war das Wasser nicht mal,\nals es noch, blubb, im Hahn war!"
			if not hupe: return "Frau Tonkrug-Schmidt, unten, im Kiesgarten, die weiß,\nwo was zum Hupen liegt! Blubb. Moment, mein Helm\nist schon wieder voll."
			if ruhig: return "Oktavia ist ja gar nicht böse! Jetzt noch %s,\ndann springen die Pumpen wieder an." % _fehlt(NOETIG - n)
			if n >= TOR and not rad: return "Vierzehn Lichter! Das reicht für das große Rad,\nhinten an der Nordscheibe! Los, los, blubb, los!"
			if rad: return "Warst du schon ganz hinten im Filterwerk? Da kommt\ndie Musik her. Ich geh da nicht rein, ich roste!"
			return "Das Wasser wird schon klarer! Noch %s,\ndann, blubb, dreht sich das große Rad wieder." % _fehlt(fehlt) if n >= 6 else "Die Filter sind verstopft, mit Glühbirnen, lauter\nGlühbirnen! Hol sie raus, sonst sehen wir, blubb,\nbald die eigene Hand nicht mehr!"
		"tonkrug":
			if fest: return "Viertausendzweihundertelf Kiesel, und ich kann\njeden einzelnen sehen. Ist das nicht herrlich?"
			if not hupe: return "Ich bin die Bürgermeisterin. In der alten Truhe\nim Westen liegt eine Hupe, die darfst du haben.\nAber leg sie danach wieder ordentlich hin!"
			if not _hat("kies1"): return "Die Riesenmuscheln hinter dem Rathaus haben meine\nPerlen verschluckt. Hup sie mal an, aber kräftig."
			if not _hat("kies6"): return "Oktavias fünf Kinder verstecken sich überall.\nGestern habe ich aus Versehen eins mitgezählt.\nAls Kiesel!"
			return "Wer hat hier drei Kiesel verschoben?\nIch merke das, junger Mensch. Ich merke alles." if n < 14 else "Seit das Wasser klarer ist, finde ich ständig\nneue Kiesel. Ich muss noch mal von vorn zählen."
		"post":
			if fest: return "Ein Brief für dich! Von letztem März.\nDa steht, das Wasser wird trüb. Na, erledigt." if not _hat("filter4") else "Mit der Rohrpost bin ich jetzt doppelt so schnell.\nAlso ungefähr so schnell wie eine Muschel."
			if not _hat("kies5"): return "Zwei Briefe muss ich noch unter den Kies bringen,\ndurch die Rohre im Südwesten. Da unten wohnen aber\nSeeigel, und die öffnen alles."
			return "Ich bin die schnellste Post im ganzen Becken.\nEs gibt ja auch nur mich."
		"fritz":
			if fest: return "Blitzblank! Und jetzt? Ich putz schon seit gestern\nimmer denselben Stein."
			if not _hat("putz1"): return "Halt mal still, du hast da einen Fleck. So.\nAn der Ostscheibe spielt übrigens Schrubb verrückt,\nder putzt alles weg, was sich bewegt."
			return "Dass du Schrubb gestoppt hast, war super.\nJetzt darf ich die Ostscheibe ganz alleine putzen!"
		"kurt":
			if fest: return "Ich hab wieder Strömung im Büro!\nDie Zettel fliegen zwar weg, aber immerhin."
			if not _hat("wels1"): return "Guten Tag, Kurt, Strömungsamt. Zurzeit haben wir\nleider keine Strömung. Der Wels hat noch welche,\naber den krieg ich nicht wach."
			return "Auf dem Wels bist du geritten? Ohne Antrag?\nDas muss ich eigentlich aufschreiben."
		"sardinen":
			if _hat("kies2"): return "Hier ist es eng! Hier ist es ölig! Nimm\ndeine Flosse aus meinem Auge! Ach, ist das schön!"
			return "Unsere Dose! Da drüben! Acht von uns sind noch\nunterwegs, und die hören auf gar keinen! Nur vor Krach\nhaben die Angst!" if hupe else "Unsere Dose! Da drüben! Wer hat denn den Deckel\naufgelassen? Du! Nein, du! Nein, DU!"
		"laden": return ("Chéri, du hast mir den ganzen Laden leer gekauft.\nIch muss nachbestellen." if Kleider.von(welt).all(func(k: String) -> bool: return k in Game.kleider) else ("Endlich sieht man meine Auslage auch von Weitem!\nSchau dich um, mein Lieber." if fest else "Willkommen in Perlas Muschelbar. Fass bitte nichts an,\nwas du nicht auch kaufen möchtest."))
	return v.text

# ---------------------------------------------------------------- Hinweise
func _merk(t: String, sek := 3.5) -> void:
	if t == "": return
	Game.hint.emit(t); await get_tree().create_timer(sek, false).timeout; if Game.hud._note_raw == t: Game.hint.emit("")
func merk_text(was: String, a := 0, b := 0) -> void:
	match was:
		"haken": _merk("Erwischt! Oben hält die Schnur nur kurz.\nMit {jump} springst du ab.", 3.5)
		"tang_zu": _merk("Hier ist alles zugewachsen." + (" Die Blätter mögen\nkein Licht, und hier hängt eine Qualle mit Birne." if b == 1 else ("\nFür die Blätter müssen zwei Quallen zugleich leuchten." if a == 0 else "\nEine Qualle leuchtet schon. Eine fehlt noch!")), 4.0)
		"juwel_hell": _merk("Bei Licht bleiben sie stumpf.\nWarte drinnen, bis der Deckel zu ist.", 3.0)
		"truhe_klemmt": _merk("Eingeklemmt! Wenn der Deckel zugeht,\nbleib weg vom Rand.", 2.8)
		"bullauge_aussen": _merk("Von außen hält das Bullauge dicht.\nDer Eingang ist woanders.", 3.0)
		"meister_hupe": _merk("@Oktavia@Ohne Hupe? Für mein Meisterstück\nbrauchst du schon ein Instrument!", 3.4)
		"meister_an": _merk("Schwimm auf die Linie, auf der der nächste Ton kommt.\nBerührt er den goldenen Strich: {gadget}!", 4.5)
		"meister_patzer": _merk(["@Oktavia@Halt, halt, halt! Diese Strophe noch mal!", "@Oktavia@Meine Ohren! Von vorn, bitte!", "@Oktavia@Das war Kunst, aber die falsche. Noch mal!"][randi() % 3], 2.6)
		"meister_ab": _merk("@Oktavia@Dann eben später.\nIch bin ja immer hier.", 3.0)
		"schrubb_an": _merk("@Schrubb@SCHMUTZ! Du bist ja ganz voll Schmutz!\nAb an die Scheibe mit dir!", 3.2)
		"schrubb_fest": _merk("Er klebt am Saugnapf! Drück {pound}\nund stoß ihn an!", 2.6)
		"schrubb_los": _merk("Er hat sich losgerissen. Lock ihn gegen den nächsten!", 2.6)
		"schrubb_seife": _merk("Auf dem Schaum rutscht er einfach drüber.\nPust ihn mit der Hupe vom Saugnapf!", 3.2)
		"schrubb_treffer": _merk("@Schrubb@" + ["Jetzt läuft mir alles aus! Halt STILL!", "So, jetzt seif ich alles ein. ALLES!", "He! Ich putze hier! Dann eben mit Schaum!"][a - 1], 2.8)
		"schrubb_matt": _merk("@Schrubb@Oh. Da ist ja gar kein Fleck mehr.\nIst das schön. Ich putz nur noch kurz nach, ja?", 4.5)
		"schrubb_weg": _merk("Du bist weg von der Scheibe. Er wischt wieder vor sich hin.", 3.0)
		"wels_schlaeft": _merk("Der Wels schläft wie ein Stein.\nWeck ihn mit der Hupe!", 2.8)
		"wels_wach": _merk("Er ist wach! Schnell, pack den roten Griff!", 2.6)
		"wels_muede": _merk("Und schon schläft er wieder.", 2.2)
		"wels_los": _merk("Halt links und rechts das Gleichgewicht!\nÜber die Seeigelketten kommst du mit {jump}.", 3.6)
		"wels_bockt": _merk("Er bockt! Lenk dagegen!", 1.8)
		"wels_ab": _merk("Abgeworfen, nach %d von %d Sekunden." % [a, b] if b > 0 else "Fast abgerutscht! " + ("Noch ein Fehler, dann fliegst du." if a == 1 else "Bleib oben auf dem Rücken."), 2.6)
		"wels_igel": _merk("Autsch! " + ("Noch ein Fehler, dann fliegst du." if a == 1 else "Weich den Seeigeln aus."), 2.0)
		"wels_sieg": _merk("Du bist bis zum Schluss oben geblieben!\nDer Wels ist sofort wieder eingeschlafen.", 4.0)
		"rad_zu": _merk("Das Rad klemmt noch. " + ("Dir fehlt ein Licht," if a == 1 else "Dir fehlen %d Lichter," % a) + "\ndann hat es genug Kraft.", 3.2)
		"rad_stoss": _merk("So rührt sich das Rad nicht.\nDrück {pound} und stoß in eine Schaufel!", 2.8)
		"rad_los": _merk("Es dreht sich! Stoß immer von hinten in die Schaufeln,\nso wie die Pfeile zeigen, bis alle acht Klappen auf sind.", 4.0)
		"rad_falsch": _merk("Falsche Seite! Die Pfeile zeigen, wo es langgeht.", 2.2)
		"rad_weg": _merk("Ohne Schwung bleibt es wieder stehen.", 2.2)
		"strom_raus": _merk("Der Strom hat dich wieder hinausgespült,\nnach %d von %d Metern." % [a, b], 3.0)
		"schwamm_raus": _merk("Der Schwamm drückt sich aus. Festhalten!", 2.4)
		"post_los": _merk("Der Pfeil zeigt, wohin die Kapsel abbiegt.\nMit {throw} stellst du ihn um. Rote Klappe heißt raus!", 4.0)
		"post_falsch": _merk("Falsche Röhre, an Weiche %d von %d. Zurück zum Bahnhof!" % [a, b], 3.0)
		"post_da": _merk("Ohne Umweg angekommen!", 2.6)
		"schacht_ziel": _merk("Das Ding rührt sich erst,\nwenn du mit dem Kugelspucker drauf schießt.", 2.8)
		"schacht_luefter": _merk("Solange der Lüfter läuft, kommst du da nicht durch.\nHalt ihn mit dem Zeitknopf an!", 3.0)
		"schnur_los": _merk("Schnell, zur nächsten Perle!", 1.8)
		"schnur_weg": _merk("Zu langsam! %d von %d Perlen." % [a, b], 2.4)
		"rutsche_los": _merk("Festhalten! Bleib in der Röhre\nund nimm die Perlen mit.", 2.6)
		"rutsche_raus": _merk("Rausgefallen, nach %d von %d Metern.\nDer Einstieg ist oben an der Scheibe." % [a, b], 3.5)
		"perlen": _merk("Unten angekommen, mit %d von %d Perlen." % [a, b] if a > 0 else "Unten angekommen, aber ganz ohne Perlen.", 3.0)
		"billard_schlaff": _merk("So schlaff rollt er nicht.\nHup ihn zuerst auf!", 2.6)
		"billard_drin": _merk("Die %d ist drin! %s" % [a, "Noch einer." if b == 1 else "Noch %d." % b], 2.0)
		"billard_voll": _merk("Zwölf Stöße sind weg, und %s. Alles auf Anfang!" % ("keiner ist drin" if a == 0 else ("nur einer ist drin" if a == 1 else "nur %d sind drin" % a)), 3.4)
		"billard_acht": _merk("Die Acht darf nicht hinein! Alles auf Anfang.", 3.4)
		"billard_fertig": _merk("Alle fünf versenkt, mit %d Stößen!" % a, 3.5)
		"reifen_spaet": _merk("Zu langsam, %s. Noch mal von Reifen 1!" % ["ein Reifen war geschafft" if a == 1 else "%d von %d Reifen waren geschafft" % [a, b]][0], 3.0)
		"roehre_heiss": _merk("Autsch! Wenn eine Röhre rot glimmt,\nbrennt sie gleich.", 3.0)
		"ball_los": _merk("@Die Zwicks@Dein Tor ist im Westen! Da fliegt gleich was rein!", 3.0)
		"ball_weg": _merk("Wer das Feld verlässt, gibt auf.\nDer Ball liegt wieder in der Mitte.", 3.0)
		"ball_sieg": _merk("@Die Zwicks@%s!? Der Schiri war gekauft!" % ("%d zu %d" % [a, b]), 3.5)
		"ball_verloren": _merk("@Die Zwicks@%d zu %d für uns! Noch mal? Wir haben Zeit." % [b, a], 3.5)
		"glocken_los": _merk("Die Spieluhr spielt dir jetzt etwas vor.\nMerk dir, welche Glocke wann dran ist.", 3.0)
		"glocken_dran": _merk("Jetzt du! Schieß die Glocken\nin derselben Reihenfolge an.", 3.0)
		"glocken_kugel": _merk("So klingt sie nicht richtig.\nDu musst sie mit dem Kugelspucker treffen.", 3.5)
		"glocken_falsch": _merk("Falsche Glocke! Hör noch mal genau hin.", 2.0)
		"glocken_weiter": _merk("Richtig! Jetzt kommt " + ("die letzte Melodie." if a == 1 else "eine längere."), 2.4)
		"glocken_fertig": _merk("Fehlerfrei! Die Melodie kennt hier ab sofort jeder.", 3.5)
		"glocken_weg": _merk("Die Spieluhr hat aufgehört.\nSchwimm wieder zu ihr hin, dann fängt sie von vorn an.", 3.5)
		"hauklotz_los": _merk("@Hauklotz@Das ist MEIN Hof! Ich hau dich so platt,\ndass du durch den Briefschlitz passt!", 3.5)
		"hauklotz_fest": _merk("Seine Schere steckt fest! Schnell hinter ihn, dann\ndrück {pound} und stoß in den weichen Schwanz!", 2.6)
		"hauklotz_vorn": _merk("Vorn ist alles Panzer. Du musst hinter ihn.", 2.2)
		"hauklotz_wut": _merk("@Hauklotz@" + ("Au! Mein Pflaster! Jetzt reicht's aber!" if a == 2 else "Auf dieselbe Stelle! Das ist unfair!"), 2.6)
		"hauklotz_matt": _merk("@Hauklotz@Ist ja gut, ist ja gut! Nimm das Licht.\nUnd sag keinem, dass ich geweint hab.", 4.5)
		"ring_fehlt": _merk("Du hast einen Ring ausgelassen!\nDer nächste leuchtet blau.", 2.5)
		"turbo_weg": _merk("@Turbo@Hey, wo willst du denn hin?\nDas Rennen geht da lang!", 3.0)
		"turbo_sieg": _merk("@Turbo@" + (["Okay, okay, du warst schneller. Aber ich hab mich\nauch nur halb aufgezogen!", "Das gibt's doch nicht! Ich war ganz aufgezogen!\nDu bist echt der Schnellste hier."][a] if b == 1 else "Schon wieder du! Ich muss dringend\nmehr trainieren."), 4.5)
		"turbo_verloren": _merk("@Turbo@" + ("Erster! Mach dir nichts draus,\ngegen mich verliert hier jeder." if a == 0 else "Tja, ganz aufgezogen schlägt mich keiner.\nNoch mal?"), 4.0)
func tarnung_auf(nr: int, n: int) -> void: _merk("@%s@%s" % [Tarnkrake.WER[nr], Tarnkrake.SPRUCH[nr]] if n < 5 else "@%s@Jetzt hast du uns alle! Wir gehen nach Hause,\nMama spielt bestimmt noch." % Tarnkrake.WER[nr], 3.6)

# ---------------------------------------------------------------- Sicht
var klar := 0.0
var _unter := -1.0
var _dunkel := 0.0
var _nacht := "aqua_dunkel"
var _alt := Vector4(-9, -9, -9, -9)
func klar_soll(n: int) -> float: return 1.0 if Game.flags.has("aqua_fest") else 0.92 * pow(clampf(n / float(NOETIG), 0.0, 1.0), 0.7)
func stand(n: int, sek: float) -> void:
	Sfx.wach(lied, clampf((n - 2) / 14.0, 0.0, 1.0)); if sek <= 0.0: klar = klar_soll(n); return
	create_tween().tween_property(self, "klar", klar_soll(n), sek).set_trans(Tween.TRANS_SINE)
## Je nachdem, wo die Kamera ist: ueber Wasser Mittag, unter Wasser die Farbe des Beckens, im Filterwerk dunkel
func _bild(dt: float) -> void:
	var c := get_viewport().get_camera_3d(); if c == null: return
	var o := c.global_position; var u := 1.0 if tauch(o) > 0.0 else 0.0; var werk := 1.0 if finster(o) else 0.0; if werk > 0.0: _nacht = "aqua_tang" if im_tang(o) else "aqua_dunkel"
	elif u > 0.5:
		for q in get_tree().get_nodes_in_group("finster"): if q.finster(o): werk = 1.0; _nacht = "aqua_tang" if q is Schatztruhe else "aqua_dunkel"
	if u != _unter: Sfx.tauchen(u > 0.5)
	_dunkel = move_toward(_dunkel, werk, dt * 1.6) if _unter >= 0.0 else werk; _unter = u; var ra := raum(o); var s := ra.pegel() if ra else WASSER; var j := Vector4(u + (2.0 if ra else 0.0), klar, _dunkel, s); if j.is_equal_approx(_alt): return
	_alt = j; var z: Dictionary
	if u < 0.5: z = Look._voll("aqua" if ra == null else "aqua_innen")
	else: z = _misch(_misch(Look._voll("aqua_trueb"), Look._voll("aqua_klar"), klar), Look._voll(_nacht), _dunkel)
	if look._tw: look._tw.kill()
	look._apply(z); var w := _misch(Look._voll("aqua_trueb"), Look._voll("aqua_klar"), klar) if u < 0.5 else z; var f: Color = w.fog; look.env.fog_aerial_perspective = 0.0 if u > 0.5 else 0.45; look.env.fog_sun_scatter = 0.0 if u > 0.5 else 0.18; look.env.volumetric_fog_albedo = f.lerp(Color.WHITE, 0.25) if u > 0.5 else Color.WHITE
	RenderingServer.global_shader_parameter_set("wasser", Vector4(s, klar, 1.0 - _dunkel, u)); var l := f.srgb_to_linear(); RenderingServer.global_shader_parameter_set("wasser_trueb", Vector4(l.r, l.g, l.b, w.dens))
static func _misch(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var z := {}
	for q: String in b: z[q] = (a[q] as Vector3).slerp(b[q], k) if q == "dir" else lerp(a[q], b[q], k)
	return z
