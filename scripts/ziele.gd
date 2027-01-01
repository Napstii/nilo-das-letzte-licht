class_name Ziele
## Was als Naechstes dran ist: ein Satz und der Ort dazu. Steht kurz im Bild, auf der Karte und im Pausenmenue; Funke fliegt in diese Richtung.

const WEIT := Vector3.INF                 ## kein bestimmter Ort
static var _etappe := 0                    ## Miras Inseln: bis zu welcher Laterne er schon gekommen ist
static func jetzt() -> Dictionary:
	var l := Game.level as Welt; if l == null or l.player == null: return {}
	var z: Dictionary = {}
	match l.welt:
		"insel": z = _insel(l as Level)
		"suess": z = _suess(l)
		"zirkus": z = _zirkus(l as Zirkus)
		"cyber": z = _cyber(l)
		"traum": z = _traum(l as Traum)
		"aqua": z = _aqua(l as Aqua)
	if not z.is_empty(): for b: Licht in l.lichter(): if b.ort().distance_to(z.ort) < 0.1 and not Game.has_light(l.welt, b.id): var i := Lichter.info(l.welt, b.id); z.wo = "Das nächste ist hier: " + (i.g as String)
	return z
## Satz und, wenn es um Lichter geht, die Gegend dazu
static func lang() -> String: var z := jetzt(); return z.get("text", "") + ("\n" + z.wo if z.has("wo") else "")
static func _z(t: String, ort := WEIT) -> Dictionary: return {"text": t, "ort": ort}
static func _bei(l: Node, n: String, ab := Vector3.ZERO) -> Vector3: var q := l.get_node_or_null(n) as Node3D; return q.global_position + ab if q else WEIT
static func _fehlt(k: int) -> String: return "ein Licht" if k == 1 else "%d Lichter" % k
static func _reihe(a: Array) -> String: return str(a[0]) if a.size() == 1 else "%s und %s" % [", ".join(a.slice(0, -1)), a[-1]]
static func _rest() -> Dictionary:
	var offen: Array = []; for w: String in Lichter.L: if (w in ["suess", "zirkus"] or Game.flags.has(w + "_da")) and Lichter.zahl(w) > 0 and Game.light_count(w) < Lichter.zahl(w): offen.append(w)
	if offen.is_empty(): return {}
	return _z("Wenn du magst, such noch die restlichen Lichter: %s." % _reihe(offen.map(func(w: String) -> String: return "%s %s" % [_fehlt(Lichter.zahl(w) - Game.light_count(w)), {"suess": "im Süßen Paradies", "zirkus": "im Zirkus Absurdio", "cyber": "auf der Bin-Bin-Insel", "traum": "im Schlummerland", "aqua": "im Aquarialand"}[w]])))
## Nach der Bin-Bin-Insel sind Schlummerland und Aquarialand gleichzeitig offen, die Reihenfolge bestimmt der Spieler
static func _wahl(ort: Vector3) -> Dictionary:
	var t := Game.flags.has("traum_fest"); var a := Game.flags.has("aqua_fest")
	for q: Array in [["traum", t, "gezeigt_traum"], ["aqua", a, "gezeigt_aqua"]]: if q[1] and int(Game.flags.get(q[2], 0)) < Lichter.noetig(q[0]): return _z("Fahr nach Hause und bring Mira die Lichter.", ort)
	if t and a: return {}
	if not t and not a and not Game.flags.has("traum_da") and not Game.flags.has("aqua_da"): return _z("Such dir aus, wohin du zuerst willst: ins Schlummerland oder ins Aquarialand.", ort)
	if not t and not a: return _z("Im Schlummerland und im Aquarialand brauchen sie dich noch. Such dir aus, wo du weitermachst.", ort)
	return _z("Flieg mit dem Boot ins Schlummerland. Da fehlen noch Lichter für den Leuchtturm." if not t else "Fahr mit dem Boot ins Aquarialand. Da fehlen noch Lichter für den Leuchtturm.", ort)
## Das naechste Licht, das er noch nicht hat. gesperrt: geht noch nicht; schwer: erst, wenn sonst nichts mehr da ist
static func licht(l: Welt, gesperrt: Array = [], schwer: Array = []) -> Vector3:
	var best := INF; var ort := WEIT; var o := l.player.global_position
	for b: Licht in l.lichter():
		if Game.has_light(l.welt, b.id) or b.id in gesperrt: continue
		var d := b.ort().distance_to(o) + (400.0 if b.id in schwer else 0.0) - (60.0 if b.da and b.quelle != "" else 0.0); if d < best: best = d; ort = b.ort()
	return ort

static func _insel(l: Level) -> Dictionary:
	if Game.intro_done:
		var ab := _bei(l, "Eimer")
		if not Game.flags.has("zehn"): var f := Lichter.noetig("suess") - Game.light_count("suess"); return _z("Steig in den Eimer am Kran und fahr ins Süße Paradies. Dort brauchst du noch %s." % _fehlt(f), ab) if f > 0 else _z("Bring Mira die Lichter.", _bei(l, "Eimer"))
		if not Game.flags.has("show"): return _z("Steig in den Eimer am Kran und fahr zum Zirkus Absurdio.", ab)
		if Game.flags.has("fernrohr") and not Game.flags.has("cyber_da"): return _z("Steig in den Eimer am Kran und flieg mit dem Boot in die dicke Wolke.", ab)
		if Game.flags.has("cyber_da") and not Game.flags.has("bin_fest"): return _z("Flieg mit dem Boot zurück auf die Bin-Bin-Insel. Die Einheiten brauchen dich noch.", ab)
		if Game.flags.has("besucher") and not Game.flags.has("rakete"): var wa := _wahl(ab); if not wa.is_empty(): return wa
		var r := _rest(); if not r.is_empty(): r.ort = ab
		return r
	var la: Array = []; for i in range(1, 7): la.append(l.get_node("Laterne%d" % i))
	var o := l.player.global_position; if o.z > -5.0: _etappe = 0
	for i in 6: if (la[i] as Checkpoint).lit or o.distance_to(la[i].global_position) < 9.0: _etappe = maxi(_etappe, i + 1)
	if _etappe >= 2 and _etappe < 3 and not Game.flags.has("feder"): return _z("Such den roten Knopf und stampf darauf.", _bei(l, "Knopf_Feder"))
	if _etappe >= 4 and _etappe < 5 and not Game.flags.has("bruecke"): return _z("Wirf Funke auf die Klingel, dann kommt die Brücke.", _bei(l, "Klingel"))
	if _etappe < 6: return _z("Lauf zum Leuchtturm und mach das Licht wieder an.", la[_etappe].global_position)
	if l._lift: return _z("Lass dich am Leuchtturm vom Wind nach oben tragen.", l._lift.global_position)
	return _z("Bommel steht vor dem Leuchtturm. Vertreib ihn da.", _bei(l, "Bommel"))

static func _suess(l: Welt) -> Dictionary:
	var n := Game.light_count("suess"); var boot := _bei(l, "Abreise")
	if not Game.n0l1: return _z("Schau dir die Maschine am Weg ins Dorf an.", _bei(l, "Schrott"))
	if not "kugeln" in Game.aufsaetze: return _z("Bring N0L1 zu seinem Aufsatz.", _bei(l, "Aufsatz_kugeln"))
	if n < Lichter.noetig("suess"): return _z("Finde noch %s für den Leuchtturm." % _fehlt(Lichter.noetig("suess") - n), licht(l, [], ["torte2", "torte3", "berg2"]))
	if not Game.flags.has("zehn"): return _z("Fahr mit dem Boot nach Hause und bring Mira die Lichter.", boot)
	if not Game.flags.has("show"): return _z("Fahr mit dem Boot zum Zirkus Absurdio.", boot)
	var wei := _weiter(boot); if not wei.is_empty(): return wei
	if n < Lichter.zahl("suess"): return _z("Finde die restlichen Lichter. Hier fehlt dir noch eins." if Lichter.zahl("suess") - n == 1 else "Finde die restlichen Lichter. Hier fehlen dir noch %d." % (Lichter.zahl("suess") - n), licht(l))
	return _z("Hier hast du alle Lichter gefunden. Mit dem Boot kannst du weiterfahren.", boot)

static func _zirkus(l: Zirkus) -> Dictionary:
	var n := Game.light_count("zirkus"); var boot := _bei(l, "Abreise"); var schwer := ["tor2", "zelt2", "zelt3", "trapez2", "rad2", "rad3", "karten3"]; var zu: Array = [] if l.vorhang.offen else ["zelt3"]; if n < 6: zu.append_array(["rad1", "rad2"])
	if not "hand" in Game.aufsaetze: return _z("Hol dir den Aufsatz vom Podest hinter dem Tor.", _bei(l, "Aufsatz_hand"))
	if not Game.has_light("zirkus", "zelt1"):
		if n < Zirkus.VORHANG: return _z("Finde noch %s, dann geht im großen Zelt das Licht an." % _fehlt(Zirkus.VORHANG - n), licht(l, zu + ["zelt1"], schwer))
		if not l.vorhang.offen: return _z("Zieh mit der Klatschhand an der Quaste neben dem Vorhang.", l.quaste.global_position)
		if l.kasimir.freund: return _z("Nimm das Licht in der Manege mit.", licht(l, l.lichter().map(func(b: Licht) -> String: return b.id).filter(func(i: String) -> bool: return i != "zelt1")))
		return _z("Mach Kasimir in der Manege wieder friedlich." if l.kasimir._seen else "Schau nach, wer da im großen Zelt sitzt.", l.kasimir.global_position)
	if n < Zirkus.NOETIG: return _z("Finde noch %s für die große Vorstellung." % _fehlt(Zirkus.NOETIG - n), licht(l, zu, schwer))
	if not Game.flags.has("show"): return _z("Geh zurück zu Direktor Firlefanz. Die Vorstellung kann losgehen!", _bei(l, "Firlefanz"))
	if not Game.flags.has("zirkus_fertig"): return _z("Fahr nach Hause und zeig Mira die Eintrittskarten.", boot)
	var wei := _weiter(boot); if not wei.is_empty(): return wei
	if n < Lichter.zahl("zirkus"): return _z("Finde die restlichen Lichter. Hier fehlt dir noch eins." if Lichter.zahl("zirkus") - n == 1 else "Finde die restlichen Lichter. Hier fehlen dir noch %d." % (Lichter.zahl("zirkus") - n), licht(l, [], schwer))
	return _z("Hier hast du alle Lichter gefunden. Mit dem Boot kannst du weiterfahren.", boot)

## Wer in einer frueheren Welt unterwegs ist, obwohl die Geschichte woanders weitergeht
static func _weiter(boot: Vector3) -> Dictionary:
	if Game.flags.has("rakete"): return {}
	if Game.flags.has("besucher"): return _wahl(boot)
	if not Game.flags.has("fernrohr"): return _z("Fahr nach Hause zu Mira. Sie hat auf dem Dachboden etwas gefunden.", boot) if Game.flags.has("zirkus_fertig") else {}
	if not Game.flags.has("cyber_da"): return _z("Flieg mit dem Boot in die dicke Wolke.", boot)
	return _z("Flieg mit dem Boot zurück auf die Bin-Bin-Insel.", boot) if not Game.flags.has("bin_fest") else _z("Fahr nach Hause und erzähl Mira von der Bin-Bin-Insel.", boot)

static func _cyber(l: Welt) -> Dictionary:
	var n := Game.light_count("cyber"); var boot := _bei(l, "Abreise"); var ruhig := Game.has_light("cyber", "turm1"); var turm := Game.flags.has("firewall")
	var zu: Array = [] if ruhig else ["turm1", "turm2"]; var schwer := ["db7", "see4", "wald5", "wind3", "taste3", "spiel2", "spiel4", "tafel2", "dach1", "lift1", "turm2"]
	if not "zeit" in Game.aufsaetze: return _z("Geh nach Norden in die Datenbank zu Frau Register. Sie hat etwas für N0L1.", _bei(l, "Zeitfund"))
	if not ruhig:
		if n < Cyber.FIREWALL: return _z("Finde noch %s, dann geht die Firewall am Serverturm auf." % _fehlt(Cyber.FIREWALL - n), licht(l, zu, schwer))
		var ko := l.get_node_or_null("Kopirr") as Kopirr; if ko and ko.freund: return _z("Nimm das Licht oben auf dem Serverturm mit.", licht(l, l.lichter().map(func(b: Licht) -> String: return b.id).filter(func(i: String) -> bool: return i != "turm1")) if l.player.global_position.y > 50.0 else _bei(l, "AufzugHoch"))
		if not turm: return _z("Geh zum Serverturm mitten in Electri*CITY. Die Einheiten machen dir die Firewall auf.", _bei(l, "Turmtuer"))
		return _z("Fang Kopirr oben auf dem Serverturm.", _bei(l, "Kopirr") if l.player.global_position.y > 50.0 else _bei(l, "AufzugHoch"))
	if n < Lichter.noetig("cyber"): return _z("Finde noch %s, dann laufen alle Einheiten wieder." % _fehlt(Lichter.noetig("cyber") - n), licht(l, zu, schwer))
	if not Game.flags.has("bin_fest"): return _z("Geh zur Spielhalle in Electri*CITY. Jojo wartet da auf dich.", _bei(l, "Jojo"))
	if not Game.flags.has("besucher"): return _z("Flieg nach Hause und erzähl Mira von der Bin-Bin-Insel.", boot)
	var wei := _weiter(boot); if not wei.is_empty(): return wei
	if n < Lichter.zahl("cyber"): return _z("Finde die restlichen Lichter. Hier fehlt dir noch eins." if Lichter.zahl("cyber") - n == 1 else "Finde die restlichen Lichter. Hier fehlen dir noch %d." % (Lichter.zahl("cyber") - n), licht(l, [], schwer))
	return _z("Hier hast du alle Lichter gefunden. Mit dem Boot kannst du weiterfliegen.", boot)

static func _traum(l: Traum) -> Dictionary:
	var n := Game.light_count("traum"); var boot := _bei(l, "Abreise"); var schwer := ["ufer4", "schaf3", "schaf4", "kind1", "kind3", "haus2", "haus4", "mond3", "mond5", "alb2", "alb3", "bett2", "rodel2"]
	if l.zimmer: for b: Licht in l.lichter(): if b.id == l.zimmer.gruppe and not Game.has_light("traum", b.id): return _z("Hol dir das Licht aus dem Traum.", b.ort())
	if not "schirm" in Game.aufsaetze: return _z("Hol dir den Nachtschirm aus der Kiste von Herrn Körnchen.", _bei(l, "Fund"))
	var ruhig := Game.erledigt("traum", "bett1"); var oben := Game.flags.has("bettor"); var zu: Array = ["bett1"] if ruhig else ["bett1", "bett2"]; if not oben: zu.append_array(["bett2", "rodel1", "rodel2"])
	if not Game.has_light("traum", "bett1"):
		if n < Traum.TOR: return _z("Finde noch %s, dann lassen dich die Wachen zum Himmelbett." % _fehlt(Traum.TOR - n), licht(l, zu, schwer))
		if not oben: return _z("Geh zu den Wachen an der Himmelstreppe, auf der anderen Seite vom Treppenhaus.", _bei(l, "Bettor"))
		if ruhig: return _z("Nimm das Licht vom Himmelbett mit.", _bei(l, "Daunela"))
		return _z("Bring Königin Daunela ins Bett." if l.daunela._seen else "Geh die Himmelstreppe hoch zu Königin Daunela.", _bei(l, "Daunela"))
	if n < Traum.NOETIG: return _z("Finde noch %s, dann wird es im Schlummerland wieder Nacht." % _fehlt(Traum.NOETIG - n), licht(l, zu, schwer))
	if not Game.flags.has("traum_fest"): return _z("Geh zu Herrn Körnchen. Gleich ist Schlafenszeit!", _bei(l, "Koernchen"))
	var wei := _weiter(boot); if not wei.is_empty(): return wei
	if n < Lichter.zahl("traum"): return _z("Finde die restlichen Lichter. Hier fehlt dir noch eins." if Lichter.zahl("traum") - n == 1 else "Finde die restlichen Lichter. Hier fehlen dir noch %d." % (Lichter.zahl("traum") - n), licht(l, [], schwer))
	return _z("Hier hast du alle Lichter gefunden. Mit dem Boot kannst du weiterfliegen.", boot)

static func _aqua(l: Aqua) -> Dictionary:
	var n := Game.light_count("aqua"); var boot := _bei(l, "Abreise"); var schwer := ["ober4", "kies4", "kies6", "burg3", "burg4", "burg6", "wald3", "wald5", "taucher2", "wels1", "filter5", "orgel2"]
	if not "hupe" in Game.aufsaetze: return _z("Hol dir die Blubberhupe aus der alten Truhe im Kiesgarten.", _bei(l, "Fund"))
	var rad := Game.flags.has("rad"); var ruhig := Game.erledigt("aqua", "orgel1"); var zu: Array = ["orgel1"]; if not ruhig: zu.append("orgel2")
	if not rad: zu.append_array(["filter1", "filter2", "filter3", "filter4", "filter5"])
	if not Game.has_light("aqua", "kies3"): zu.append("kies4")
	if not Game.has_light("aqua", "orgel1"):
		if n < Aqua.TOR and not rad: return _z("Finde noch %s, dann lässt sich das große Rad am Filterwerk drehen." % _fehlt(Aqua.TOR - n), licht(l, zu, schwer))
		if not rad: return _z("Schieb das große Rad an der Nordscheibe an. Dahinter liegt das Filterwerk.", _bei(l, "Filterrad"))
		if ruhig: return _z("Nimm Oktavias Licht mit.", _bei(l, "Oktavia"))
		return _z("Bring Oktavia dazu, mit dem Orgelspielen aufzuhören." if l.oktavia._seen else "Schwimm durch das Filterwerk bis ganz nach hinten, zu Oktavia.", _bei(l, "Oktavia"))
	if n < Aqua.NOETIG: return _z("Finde noch %s, dann springen die Pumpen wieder an." % _fehlt(Aqua.NOETIG - n), licht(l, zu, schwer))
	if not Game.flags.has("aqua_fest"): return _z("Sag Herrn Gluck auf der Futterinsel Bescheid. Das Licht reicht jetzt für die Pumpen!", _bei(l, "Gluck"))
	var wei := _weiter(boot); if not wei.is_empty(): return wei
	if n < Lichter.zahl("aqua"): return _z("Finde die restlichen Lichter. Hier fehlt dir noch eins." if Lichter.zahl("aqua") - n == 1 else "Finde die restlichen Lichter. Hier fehlen dir noch %d." % (Lichter.zahl("aqua") - n), licht(l, [], schwer))
	return _z("Hier hast du alle Lichter gefunden. Mit dem Boot kannst du weiterfahren.", boot)
