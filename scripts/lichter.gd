class_name Lichter
## Alle Birnchen der grossen Lichterkette: Name, Gegend und ein Tipp fuer Miras Karte.

const L := {"insel": [], "suess": [
	{"id": "strand1", "g": "Zuckerstrand", "name": "Auf den Butterkeksen", "tipp": "Spring am Strand die großen Butterkekse hoch."},
	{"id": "strand2", "g": "Zuckerstrand", "name": "Im Zucker vergraben", "tipp": "Am Strand ist etwas vergraben. Stampf dort, wo der Zucker aufgewühlt ist."},
	{"id": "strand3", "g": "Zuckerstrand", "name": "Die Insel links vom Strand", "tipp": "Auf der kleinen Insel links vom Strand. Über die Makronen kommst du hin."},
	{"id": "strand4", "g": "Zuckerstrand", "name": "Flug mit der Kanone", "tipp": "Auf der kleinen Insel rechts vom Strand. Die Kanone schießt dich hin."},
	{"id": "dorf1", "g": "Lebkuchendorf", "name": "Auf dem Schokobrunnen", "tipp": "Kletter im Dorf ganz nach oben auf den Schokobrunnen."},
	{"id": "dorf2", "g": "Lebkuchendorf", "name": "Frau Zimts Glühbirne", "tipp": "Frau Zimt im Dorf verkauft sie dir für 50 Knöpfe."},
	{"id": "dorf3", "g": "Lebkuchendorf", "name": "Verstecken mit den Enkeln", "tipp": "Hilf Opa Spekulatius, seine drei Enkel zu finden."},
	{"id": "dorf4", "g": "Lebkuchendorf", "name": "Auf dem höchsten Dach", "tipp": "Auf dem höchsten Haus im Dorf. Fang auf den niedrigen Sachen daneben an."},
	{"id": "fluss1", "g": "Schokofluss", "name": "Unter der Waffelbrücke", "tipp": "Fahr auf dem großen Keks unter der Waffelbrücke durch."},
	{"id": "fluss2", "g": "Schokofluss", "name": "Zwanzig Sekunden", "tipp": "Stampf auf den Bonbonknopf am Ufer. Dann hast du zwanzig Sekunden Zeit."},
	{"id": "wald1", "g": "Zuckerwattewald", "name": "Die größte Zuckerstange", "tipp": "Ganz oben an der größten Zuckerstange im Wald."},
	{"id": "wald2", "g": "Zuckerwattewald", "name": "Fünf Kirschen für Anis", "tipp": "Such im Wald fünf Kirschen für Anis."},
	{"id": "wald3", "g": "Zuckerwattewald", "name": "Vier kleine Beißer", "tipp": "Besiege die vier Beißer auf der Lichtung im Wald."},
	{"id": "wald4", "g": "Zuckerwattewald", "name": "Die Insel im Westen", "tipp": "Auf der kleinen Insel westlich vom Wald. Der Wackelpudding schwimmt und trägt dich."},
	{"id": "gelee1", "g": "Geleehügel", "name": "Der höchste Geleehügel", "tipp": "Kletter auf den höchsten Geleehügel."},
	{"id": "gelee2", "g": "Geleehügel", "name": "Drei Donuts", "tipp": "Spring durch die drei Donuts, die auf den Hügeln stehen."},
	{"id": "gelee3", "g": "Geleehügel", "name": "Nelkes Brauseflasche", "tipp": "Lass dich bei Nelke vom Brausestrahl nach oben tragen."},
	{"id": "werk1", "g": "Waffelwerk", "name": "Über den Waffeln", "tipp": "Im Waffelwerk, ganz oben über den drehenden Waffeln."},
	{"id": "werk2", "g": "Waffelwerk", "name": "Murmelbahn", "tipp": "Lauf die Bahn hoch und weich den rollenden Bonbons aus."},
	{"id": "berg1", "g": "Schokoberg", "name": "Im Krater", "tipp": "Mitten im Krater vom Schokoberg. Die Kekse dort gehen schnell unter."},
	{"id": "berg2", "g": "Schokoberg", "name": "Zwischen den Lakritzwänden", "tipp": "Spring am Schokoberg zwischen den beiden Lakritzwänden hoch."},
	{"id": "torte1", "g": "Torte", "name": "Drei Kerzen", "tipp": "Zünde mit Funke die drei Kerzen auf der Torte an."},
	{"id": "torte2", "g": "Torte", "name": "Der Beißer", "tipp": "Besiege den Beißer ganz oben auf der Torte."},
	{"id": "torte3", "g": "Torte", "name": "Die Insel hinter der Torte", "tipp": "Auf der kleinen Insel im Norden. Die Knöpfe auf dem Weg dorthin verschwinden immer wieder."},
]}
const HEIMWEG := 10        ## ab so vielen Lichtern reicht es fuer den Leuchtturm, der Rest ist Zugabe
## Erst zaehlt nur, was man zum Weiterkommen braucht, danach alles
static func stand(w: String) -> String: var n := Game.light_count(w); return "%d / %d" % [n, HEIMWEG if n < HEIMWEG else zahl(w)]
static func alle(w: String) -> Array: return L.get(w, [])
static func zahl(w: String) -> int: return alle(w).size()
static func info(w: String, id: String) -> Dictionary:
	for i: Dictionary in alle(w): if i.id == id: return i
	return {"id": id, "g": "", "name": id, "tipp": ""}
