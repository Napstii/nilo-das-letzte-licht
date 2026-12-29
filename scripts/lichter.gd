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
], "zirkus": [
	{"id": "tor1", "g": "Zirkustor", "name": "Auf dem Podestturm", "tipp": "Gleich hinter dem Zirkustor. Die Klatschhand zieht dich am Ring nach oben."},
	{"id": "tor2", "g": "Zirkustor", "name": "Der Clown auf dem Tor", "tipp": "Ganz oben auf dem Zirkustor, über dem Clownsgesicht. Zieh dich von Ring zu Ring."},
	{"id": "platz1", "g": "Festplatz", "name": "Hau den Lukas", "tipp": "Lass bei Bruno die Glocke läuten. Aus größerer Höhe stampft es sich besser."},
	{"id": "platz2", "g": "Festplatz", "name": "Dosenwerfen", "tipp": "Räum an der Dosenbude alle zwölf Dosen ab, bevor die Zeit um ist. Was von allein umfällt, zählt auch."},
	{"id": "platz3", "g": "Festplatz", "name": "Entenangeln", "tipp": "Hol mit der Klatschhand alle fünf Enten aus dem Becken."},
	{"id": "platz4", "g": "Festplatz", "name": "Auf dem Karusselldach", "tipp": "Ganz oben auf dem Karussell. Der Ballonring daneben hilft dir hoch."},
	{"id": "platz5", "g": "Festplatz", "name": "Die Drehorgel", "tipp": "Zieh an der Kurbel der Orgel und spring die Töne auf den Trommeln nach."},
	{"id": "platz6", "g": "Festplatz", "name": "Vier weggelaufene Pferde", "tipp": "Vier Karussellpferde sind weggelaufen. Sie stehen überall auf der Insel verteilt."},
	{"id": "rad1", "g": "Riesenrad", "name": "Ganz oben auf dem Riesenrad", "tipp": "Fahr mit einer Gondel bis nach oben. Das Rad dreht sich, sobald sechs Lichter an sind."},
	{"id": "rad2", "g": "Riesenrad", "name": "Absprung von der Schiffschaukel", "tipp": "Warte vorn auf der Schiffschaukel, bis sie ganz oben ist, und spring dann ab."},
	{"id": "rad3", "g": "Riesenrad", "name": "Über die Rollen", "tipp": "Auf der kleinen Insel im Südwesten. Lauf auf den rollenden Trommeln gegen die Drehrichtung."},
	{"id": "rad4", "g": "Riesenrad", "name": "Der Drehturm", "tipp": "Nördlich vom Riesenrad. Spring von Brett zu Brett bis ganz nach oben und duck dich nicht vor den Boxhandschuhen, sondern spring drüber."},
	{"id": "haus1", "g": "Spiegelgarten", "name": "Der Lichtstrahl", "tipp": "Dreh auf der Bühne im Spiegelgarten die Spiegel, bis der Strahl die Discokugel trifft. Verfolg ihn am besten vom Scheinwerfer aus."},
	{"id": "haus2", "g": "Spiegelgarten", "name": "Drei Türen", "tipp": "Nur auf einem der drei Schilder steht die Wahrheit. Lies sie alle, bevor du eine Tür öffnest."},
	{"id": "haus3", "g": "Spiegelgarten", "name": "Zwei schwere Kisten", "tipp": "Zieh die beiden Kisten mit der Klatschhand auf die Bodenplatten."},
	{"id": "haus4", "g": "Spiegelgarten", "name": "Die Insel im Südosten", "tipp": "Auf der kleinen Insel im Südosten. Drei Ballonringe führen über das Wasser."},
	{"id": "karten1", "g": "Kartenberg", "name": "Karten im Takt", "tipp": "Am Kartenberg tauchen rote und schwarze Karten abwechselnd auf. Kletter mit ihnen hoch."},
	{"id": "karten2", "g": "Kartenberg", "name": "Kartenpaare", "tipp": "Ganz oben auf dem Kartenberg liegen zwölf Karten. Stampf darauf, finde die Paare und merk dir, welche den Platz tauschen."},
	{"id": "karten3", "g": "Kartenberg", "name": "Fünfundzwanzig Sekunden", "tipp": "Stampf am Fuß des Kartenbergs auf den Knopf. Dann führen Karten übers Wasser, aber nur kurz."},
	{"id": "karten4", "g": "Kartenberg", "name": "Das Kartenhaus", "tipp": "Auf der Spitze vom Kartenhaus."},
	{"id": "wagen1", "g": "Wagenlager", "name": "Alle zehn", "tipp": "Wirf auf der Kegelbahn mit zwei Würfen alle zehn Kegel um. Warte ab, bis der Clown aus dem Weg ist, und ziel genau."},
	{"id": "wagen2", "g": "Wagenlager", "name": "Über die Wagendächer", "tipp": "Kletter auf die Wagen hinter dem Zelt und lass dich von der Trommel nach oben werfen."},
	{"id": "wagen3", "g": "Wagenlager", "name": "Das Farbenrad", "tipp": "Mitten im Wagenlager. Stell dich sieben Mal rechtzeitig auf die Farbe, die der Würfel zeigt."},
	{"id": "trapez1", "g": "Trapezschlucht", "name": "Über die Schlucht", "tipp": "Schwing dich an drei Ringen über den Kanal."},
	{"id": "trapez2", "g": "Trapezschlucht", "name": "Der schwankende Weg", "tipp": "Vom hinteren Felsen aus geht es an wandernden Ringen immer höher. Gar nicht so einfach!"},
	{"id": "trapez3", "g": "Trapezschlucht", "name": "Der Seiltanz", "tipp": "Lauf bei Mimi über das Seil und weich den Sandsäcken aus."},
	{"id": "trapez4", "g": "Trapezschlucht", "name": "Feuerreifen auf Zeit", "tipp": "Schlag an der Trapezschlucht auf den Gong und spring der Reihe nach durch sechs brennende Reifen."},
	{"id": "zelt1", "g": "Großes Zelt", "name": "Kasimir Springteufel", "tipp": "In der Manege. Der Vorhang geht auf, sobald acht Lichter an sind."},
	{"id": "zelt2", "g": "Großes Zelt", "name": "Die Zeltspitze", "tipp": "Auf der Spitze vom großen Zelt. Die Ringe auf der Westseite bringen dich aufs Dach."},
	{"id": "zelt3", "g": "Großes Zelt", "name": "Unter der Kuppel", "tipp": "Hoch oben unter der Zeltkuppel. Kletter über die Sitzreihen und nimm die Ringe."},
]}
const NOETIG := {"suess": 10, "zirkus": 12}        ## ab so vielen Lichtern geht die Geschichte weiter, der Rest ist Zugabe
static func noetig(w: String) -> int: return NOETIG.get(w, 0)
## Erst zaehlt nur, was man zum Weiterkommen braucht, danach alles
static func stand(w: String) -> String: var n := Game.light_count(w); return "%d / %d" % [n, noetig(w) if n < noetig(w) else zahl(w)]
static func alle(w: String) -> Array: return L.get(w, [])
static func zahl(w: String) -> int: return alle(w).size()
static func info(w: String, id: String) -> Dictionary:
	for i: Dictionary in alle(w): if i.id == id: return i
	return {"id": id, "g": "", "name": id, "tipp": ""}
