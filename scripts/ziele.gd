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
	if not z.is_empty(): for b: Licht in l.lichter(): if b.global_position.distance_to(z.ort) < 0.1 and not Game.has_light(l.welt, b.id): var i := Lichter.info(l.welt, b.id); z.wo = "Das nächste ist hier: " + (i.g as String)
	return z
## Satz und, wenn es um Lichter geht, die Gegend dazu
static func lang() -> String: var z := jetzt(); return z.get("text", "") + ("\n" + z.wo if z.has("wo") else "")
static func _z(t: String, ort := WEIT) -> Dictionary: return {"text": t, "ort": ort}
static func _bei(l: Node, n: String, ab := Vector3.ZERO) -> Vector3: var q := l.get_node_or_null(n) as Node3D; return q.global_position + ab if q else WEIT
static func _fehlt(k: int) -> String: return "ein Licht" if k == 1 else "%d Lichter" % k
static func _rest() -> Dictionary:
	var offen: Array = []; for w: String in Lichter.L: if (w != "cyber" or Game.flags.has("cyber_da")) and Lichter.zahl(w) > 0 and Game.light_count(w) < Lichter.zahl(w): offen.append(w)
	if offen.is_empty(): return {}
	return _z("Wenn du magst, such noch die restlichen Lichter: %s." % " und ".join(offen.map(func(w: String) -> String: return "%s %s" % [_fehlt(Lichter.zahl(w) - Game.light_count(w)), {"suess": "im Süßen Paradies", "zirkus": "im Zirkus Absurdio", "cyber": "auf der Bin-Bin-Insel"}[w]])))
## Das naechste Licht, das er noch nicht hat. gesperrt: geht noch nicht; schwer: erst, wenn sonst nichts mehr da ist
static func licht(l: Welt, gesperrt: Array = [], schwer: Array = []) -> Vector3:
	var best := INF; var ort := WEIT; var o := l.player.global_position
	for b: Licht in l.lichter():
		if Game.has_light(l.welt, b.id) or b.id in gesperrt: continue
		var d := b.global_position.distance_to(o) + (400.0 if b.id in schwer else 0.0) - (60.0 if b.da and b.quelle != "" else 0.0); if d < best: best = d; ort = b.global_position
	return ort

static func _insel(l: Level) -> Dictionary:
	if Game.intro_done:
		var ab := _bei(l, "Eimer")
		if not Game.flags.has("zehn"): var f := Lichter.noetig("suess") - Game.light_count("suess"); return _z("Steig in den Eimer am Kran und fahr ins Süße Paradies. Dort brauchst du noch %s." % _fehlt(f), ab) if f > 0 else _z("Bring Mira die Lichter.", _bei(l, "Eimer"))
		if not Game.flags.has("show"): return _z("Steig in den Eimer am Kran und fahr zum Zirkus Absurdio.", ab)
		if Game.flags.has("fernrohr") and not Game.flags.has("cyber_da"): return _z("Steig in den Eimer am Kran und flieg mit dem Boot in die dicke Wolke.", ab)
		if Game.flags.has("cyber_da") and not Game.flags.has("bin_fest"): return _z("Flieg mit dem Boot zurück auf die Bin-Bin-Insel. Die Einheiten brauchen dich noch.", ab)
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
	if Game.flags.has("bin_fertig"): return {}
	if not Game.flags.has("fernrohr"): return _z("Fahr nach Hause zu Mira. Sie hat auf dem Dachboden etwas gefunden.", boot) if Game.flags.has("zirkus_fertig") else {}
	if not Game.flags.has("cyber_da"): return _z("Flieg mit dem Boot in die dicke Wolke.", boot)
	return _z("Flieg mit dem Boot zurück auf die Bin-Bin-Insel.", boot) if not Game.flags.has("bin_fest") else _z("Fahr nach Hause und bring Mira ihre Post.", boot)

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
	if not Game.flags.has("bin_fertig"): return _z("Flieg nach Hause und bring Mira ihre Post.", boot)
	if n < Lichter.zahl("cyber"): return _z("Finde die restlichen Lichter. Hier fehlt dir noch eins." if Lichter.zahl("cyber") - n == 1 else "Finde die restlichen Lichter. Hier fehlen dir noch %d." % (Lichter.zahl("cyber") - n), licht(l, [], schwer))
	return _z("Hier hast du alle Lichter gefunden. Mit dem Boot kannst du weiterfliegen.", boot)
