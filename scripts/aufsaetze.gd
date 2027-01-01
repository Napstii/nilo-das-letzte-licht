class_name Aufsaetze
## Aufsaetze fuer N0L1. Entweder mit Vorrat (vorrat, nach = Sekunden je Stueck, takt) oder mit Abklingzeit (kalt).
## In jeder Welt liegt einer, ausgeruestet ist immer genau einer.
## Neuer Aufsatz: Modell assets/models/aufsatz_<id>.glb, Bild assets/ui/aufsatz_<id>.png, Eintrag hier, Wirkung in Nilo._aufsatz()
static var LISTE := {
	"kugeln": {"welt": "suess", "name": "Kugelspucker", "kurz": "Schießt acht Kaugummis und lädt langsam nach", "vorrat": 8, "nach": 1.8, "takt": 0.17, "mitte": Vector3(0.25, -0.22, -0.02),
		"fund": "Super, mein Kugelspucker! Damit kannst du acht Kaugummis schießen, dann muss ich nachladen.", "hinweis": "Halt {aim} gedrückt, um zu zielen.\nDrück {gadget}, um auf die Scheiben zu schießen.|Halt {aim} gedrückt, um zu zielen.\nMit der linken Maustaste schießt du auf die Scheiben.|Halt {aim} gedrückt, um zu zielen.\nDrück {gadget}, um auf die Scheiben zu schießen."},
	"hand": {"welt": "zirkus", "name": "Klatschhand", "kurz": "Greift nach Ringen, Seilen und Kisten", "kalt": 1.0, "mitte": Vector3(0.25, -0.22, -0.02),
		"fund": "Meine Klatschhand! Damit kann ich nach allem greifen, was weit weg ist. An den Ringen ziehe ich dich sogar hoch.", "hinweis": "Schau zum Ring über dem Graben.\nSobald du den türkisen Kreis siehst, drück {gadget}."},
	"zeit": {"welt": "cyber", "name": "Zeitlupen-Knopf", "kurz": "Hält eine Sache fünf Sekunden lang an. Noch mal drücken lässt sie wieder los", "kalt": 1.5, "mitte": Vector3(0.25, -0.24, -0.02),
		"fund": "Mein Zeitlupen-Knopf! Damit halte ich eine Sache an, die sich bewegt. Nach fünf Sekunden läuft sie wieder los, oder sobald du noch mal drückst.", "hinweis": "Schau die Laser an.\nSobald du den Kreis siehst, drück {gadget}. Dann stehen sie fünf Sekunden still."},
	"schirm": {"welt": "traum", "name": "Nachtschirm", "kurz": "Macht es um dich herum sechs Sekunden lang Nacht. Noch mal drücken klappt ihn zu", "kalt": 1.5, "mitte": Vector3(0.25, -0.30, -0.02),
		"fund": "Mein Nachtschirm! Wenn ich ihn aufspanne, wird es um dich herum Nacht, sechs Sekunden lang.", "hinweis": "Drück {gadget}, dann ist es kurz Nacht.\nAuf den Sternen kannst du nur stehen, solange es dunkel ist."},
	"hupe": {"welt": "aqua", "name": "Blubberhupe", "kurz": "Hupt zwölf Meter weit. Muscheln klappen auf, Fische reißen aus", "kalt": 0.8, "mitte": Vector3(0.25, -0.20, -0.02),
		"fund": "Meine Blubberhupe! Wenn ich auf den Ball drücke, hört das unter Wasser jeder. Muscheln gehen davon auf.", "hinweis": "Schwimm zur Muschel und drück {gadget}.\nSie bleibt fünf Sekunden offen."},
}
## Alle Aufsaetze, die es bis zu dieser Welt gibt. Von Schlummerland und Aquarialand kennt jede nur ihren eigenen
static func alle(w: String) -> Array:
	var a: Array = ["kugeln", "hand", "zeit"]
	for id: String in LISTE: if LISTE[id].welt == w and not id in a: a.append(id)
	return a
static func modell(id: String) -> Node3D: return Ent.glb("aufsatz_" + str(LISTE[id].get("modell", id)))
## Wie viel noch drin ist; die Nachkommastelle ist das Stueck, das gerade nachkommt
static func rest(id: String) -> float: return float(Game.vorrat.get(id, LISTE[id].get("vorrat", 0)))
## 0 = leer oder frisch benutzt, 1 = bereit
static func bereit(id: String) -> float:
	if id == "": return 1.0
	if haelt(id) > 0.0: return 1.0
	if LISTE[id].has("vorrat"): return minf(rest(id), 1.0)
	return clampf(1.0 - float(Game.kalt.get(id, 0.0)) / float(LISTE[id].kalt), 0.0, 1.0)
## Zeitlupen-Knopf: Rest der Zeit (0..1), solange gerade etwas steht. Dann heisst der Knopf "loslassen"
static func haelt(id: String) -> float:
	if id == "schirm" and is_instance_valid(Game.player): return clampf(Game.player.schirm.rest / Nachtschirm.DAUER, 0.01, 1.0) if Game.player.schirm.offen else 0.0
	var z: Zeitknopf = Game.player.zeit if id == "zeit" and is_instance_valid(Game.player) else null; return clampf(z.jetzt.rest / Standbild.DAUER, 0.01, 1.0) if z and z.haelt() else 0.0
## Runde Plakette mit Bild und Ring, der sich beim Abklingen fuellt. Dieselbe fuer PC, Controller und Handy
static func plakette(c: Control, id: String, o: Vector2, r: float, grund: Color, an := false, a := 1.0) -> void:
	var k := bereit(id); var hell := Color(0.93, 0.89, 0.79, a); var tinte := Color(0.13, 0.12, 0.14, a); var tuerkis := Color(0.36, 0.95, 0.84, a)
	c.draw_circle(o + Vector2(0, 5), r, Color(0, 0, 0, 0.25 * a), true, -1, true); c.draw_circle(o, r, tinte, true, -1, true); c.draw_circle(o, r - 9.0, Color(grund.lightened(0.18 if an else 0.0), a), true, -1, true)
	if id == "":
		c.draw_circle(o, r - 9.0, Color(0.07, 0.10, 0.12, 0.85 * a), true, -1, true)
		for i in 10: c.draw_arc(o, r - 5.0, i * TAU / 10.0, (i + 0.55) * TAU / 10.0, 6, Color(hell, 0.45 * a), 3.0, true)
		return
	var s := Vector2.ONE * r * 1.72; c.draw_texture_rect(bild(id), Rect2(o - s * 0.5, s), false, Color(1, 1, 1, a) if k >= 1.0 else Color(0.72, 0.70, 0.74, 0.9 * a))
	if LISTE[id].has("vorrat"):                                                                   # ein Stueck Ring je Kugel, das naechste waechst nach
		var z: int = LISTE[id].vorrat; var v := rest(id); var w := TAU / z
		for i in z:
			var von := -PI / 2 + i * w + 0.07; var bis := von + w - 0.14; c.draw_arc(o, r - 4.5, von, bis, 9, Color(hell, 0.22 * a), 5.0, true); var f_ := clampf(v - i, 0.0, 1.0)
			if f_ > 0.06: c.draw_arc(o, r - 4.5, von, lerpf(von, bis, f_), 9, hell if f_ >= 1.0 else tuerkis, 5.0, true)
		return
	var h := haelt(id); if h > 0.0: c.draw_arc(o, r - 4.5, 0, TAU, 56, Color(hell, 0.22 * a), 5.0, true); c.draw_arc(o, r - 4.5, -PI / 2, -PI / 2 + TAU * h, 56, Color(1.0, 0.42, 0.46, a), 6.0, true); return
	if k >= 1.0: c.draw_arc(o, r - 4.5, 0, TAU, 56, hell, 4.0, true); return
	var f := PackedVector2Array([o]); var n := maxi(3, int(30 * (1.0 - k)))                      # der dunkle Keil schrumpft im Uhrzeigersinn weg
	for i in n + 1: f.append(o + Vector2.UP.rotated(TAU * lerpf(k, 1.0, float(i) / n)) * (r - 9.0))
	if k < 0.985: c.draw_colored_polygon(f, Color(0.05, 0.05, 0.08, 0.62 * a))
	c.draw_arc(o, r - 4.5, 0, TAU, 56, Color(hell, 0.22 * a), 4.0, true); if k > 0.01: c.draw_arc(o, r - 4.5, -PI / 2, -PI / 2 + TAU * k, 56, tuerkis, 5.0, true)
static var _bilder := {}
## Die Bilder muessen hier liegen bleiben: Wer sie nur zum Zeichnen laedt, verliert sie gleich wieder und malt ein weisses Feld
static func bild(id: String) -> Texture2D:
	if not _bilder.has(id): _bilder[id] = load("res://assets/ui/aufsatz_%s.png" % LISTE[id].get("modell", id))
	return _bilder[id]
