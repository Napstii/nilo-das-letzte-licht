class_name Lichter
## Alle Birnchen der grossen Lichterkette: Name, Gegend und ein Tipp fuer Miras Karte.

const L := {"insel": [], "suess": [
	{"id": "strand1", "g": "Zuckerstrand", "name": "Gleich das erste", "tipp": "Liegt auf den Butterkeksen am Strand. Man läuft fast dran vorbei."},
	{"id": "strand2", "g": "Zuckerstrand", "name": "Da, wo der Zucker bröselt", "tipp": "Am Strand ist eine Stelle aufgewühlt. Stampf mal drauf."},
	{"id": "strand3", "g": "Zuckerstrand", "name": "Drüben auf dem Eiland", "tipp": "Kleine Insel links vom Strand. Die Makronen schwimmen hin."},
	{"id": "strand4", "g": "Zuckerstrand", "name": "Einmal Knall, bitte", "tipp": "Kleine Insel rechts vom Strand. Zum Springen zu weit, aber da steht ja diese Kanone."},
	{"id": "dorf1", "g": "Lebkuchendorf", "name": "Baden verboten", "tipp": "Ganz oben auf dem Schokobrunnen."},
	{"id": "dorf2", "g": "Lebkuchendorf", "name": "Frau Zimts letzte Birne", "tipp": "Frau Zimt verkauft sie für 50 Knöpfe. Handeln zwecklos."},
	{"id": "dorf3", "g": "Lebkuchendorf", "name": "Drei kleine Lebkuchen", "tipp": "Opa Spekulatius sucht seine Enkel. Die verstecken sich gut."},
	{"id": "dorf4", "g": "Lebkuchendorf", "name": "Dem Nachbarn aufs Dach", "tipp": "Auf dem höchsten Haus im Dorf. Fang klein an."},
	{"id": "fluss1", "g": "Schokofluss", "name": "Kekse schwimmen doch", "tipp": "Hängt unter der Waffelbrücke. Zu Fuß kommt da keiner hin, auf dem Keks schon."},
	{"id": "fluss2", "g": "Schokofluss", "name": "Wer trödelt, badet", "tipp": "Stampf auf den Bonbonknopf am Ufer. Dann hast du zwanzig Sekunden."},
	{"id": "wald1", "g": "Zuckerwattewald", "name": "Klebrige Finger", "tipp": "Ganz oben an der größten Zuckerstange im Wald."},
	{"id": "wald2", "g": "Zuckerwattewald", "name": "Fünf Kirschen für Anis", "tipp": "Anis will backen. Die Kirschen liegen irgendwo im Wald."},
	{"id": "wald3", "g": "Zuckerwattewald", "name": "Vier mit Biss", "tipp": "Auf der Lichtung schnappen vier Beißer nach allem. Nach dir auch."},
	{"id": "wald4", "g": "Zuckerwattewald", "name": "Westlich vom Wald", "tipp": "Die kleine Insel im Westen. Wackelpudding schwimmt übrigens."},
	{"id": "gelee1", "g": "Geleehügel", "name": "Wackelt, hält aber", "tipp": "Ganz oben auf dem höchsten Geleehügel."},
	{"id": "gelee2", "g": "Geleehügel", "name": "Durch die Mitte", "tipp": "Drei Donuts stehen auf den Hügeln. Spring durch alle drei."},
	{"id": "gelee3", "g": "Geleehügel", "name": "Kohlensäure", "tipp": "Nelke hat die Brause offen stehen lassen. Der Strahl trägt dich."},
	{"id": "werk1", "g": "Waffelwerk", "name": "Frisch aus dem Eisen", "tipp": "Im Waffelwerk, noch über den Waffeln, die sich drehen."},
	{"id": "werk2", "g": "Waffelwerk", "name": "Murmelbahn", "tipp": "Am oberen Ende der Bahn, auf der die Riesenbonbons rollen."},
	{"id": "berg1", "g": "Schokoberg", "name": "Heiß und süß", "tipp": "Mitten im Krater. Die Kekse dort halten nur kurz."},
	{"id": "berg2", "g": "Schokoberg", "name": "Zwischen zwei Lakritzwänden", "tipp": "Am Schokoberg stehen zwei schwarze Wände dicht beieinander."},
	{"id": "torte1", "g": "Torte", "name": "Pusten verboten", "tipp": "Auf der Torte sind drei Kerzen aus. Das ist was für Funke."},
	{"id": "torte2", "g": "Torte", "name": "Was zwischen den Zähnen", "tipp": "Ganz oben auf der Torte sitzt der Beißer. Der hat eine verschluckt."},
	{"id": "torte3", "g": "Torte", "name": "Hinter der Torte", "tipp": "Eine kleine Insel im Norden. Die Knöpfe dorthin kommen und gehen."},
]}
const HEIMWEG := 10        ## ab so vielen Lichtern reicht es fuer den Leuchtturm, der Rest ist Zugabe
## Erst zaehlt nur, was man zum Weiterkommen braucht, danach alles
static func stand(w: String) -> String: var n := Game.light_count(w); return "%d / %d" % [n, HEIMWEG if n < HEIMWEG else zahl(w)]
static func alle(w: String) -> Array: return L.get(w, [])
static func zahl(w: String) -> int: return alle(w).size()
static func info(w: String, id: String) -> Dictionary:
	for i: Dictionary in alle(w): if i.id == id: return i
	return {"id": id, "g": "", "name": id, "tipp": ""}
