# Nilo – Das letzte Licht: Vorgaben fürs Projekt

Diese Datei sammelt, was für jede Arbeit an diesem Projekt gilt. Das Repository ist öffentlich: keine persönlichen Daten, keine Schlüssel, kein `build/`.

## Fehlerfreiheit geht vor allem anderen
**Bugs und Logikfehler dürfen unter keinen Umständen im Spiel landen.** Sie müssen beim Bauen auffallen, nicht erst beim Spielen. Anlass waren eine Lampe, die am Ende des Stromrätsels dunkel blieb, und ein Zähler, der „0 von 0“ zeigte. Für jede Aufgabe, jedes Rätsel und jede Anzeige wird deshalb vor der Abgabe geprüft:
- **Einmal ganz durchspielen**, vom ersten Hinweis bis zum Licht, und jeden Zwischenstand ansehen, nicht nur das Ergebnis im Test.
- **Das Ziel reagiert sichtbar.** Wer Strom zur Lampe führt, sieht sie angehen; wer eine Tür löst, sieht sie aufgehen. Bilder vom ungelösten und vom gelösten Zustand anschauen.
- **Jede Zahl und jeder Satz stimmt** beim ersten, beim vorletzten und beim letzten Teil: nie „0 von 0“, nie „noch 0“, Einzahl und Mehrzahl richtig, keine Zahl, die rückwärts läuft. Gespräche nennen, was wirklich noch fehlt.
- **Geschafft, aber Licht noch nicht eingesammelt**, und danach neu geladen: Alles sieht gelöst aus, das Licht liegt bereit, niemand tut, als wäre nichts gewesen. (`Game.geloest`, `Game.erledigt`; eingesammelt ist `Game.has_light`.)
- **Mittendrin** sterben, herunterfallen, weglaufen, über die Karte reisen, beenden: Die Aufgabe lässt sich danach immer noch schaffen, nichts läuft weiter, nichts wird doppelt bezahlt.
- **Nichts Nötiges kann verloren gehen.** Gegner und Kisten, an denen eine Aufgabe hängt, kommen zurück, wenn sie in den Abgrund fallen.
- **Wo ein Fehler war, sind meistens mehr:** Danach alle Welten nach derselben Art von Fehler durchsuchen und einen Test schreiben, der ihn künftig findet.

Neue Aufgaben kommen in `Lichter.QUELLE` und in den Test `aufgaben_<welt>`, der jede Aufgabe Schritt für Schritt durchgeht und danach neu lädt. Der Wächter in `tests/bot.gd` liest in jedem Test mit und meldet unsinnige Zähler, Uhren und Texte. Eine Version geht erst raus, wenn alle Tests ohne `FEHLER` und ohne `SCRIPT ERROR` durchlaufen.

## Der Anspruch: so hochwertig wie möglich, mit extremer Mühe
Ausdrücklicher, mehrfach betonter Wunsch: **Dieses Spiel soll sich mit Astro Bot und Super Mario Odyssey messen. Gib dir bei jedem Schritt extrem viel Mühe, nimm dir die Zeit, die es braucht, und gib nichts ab, was nur „irgendwie geht“.** Vor jeder Arbeit und noch einmal vor jeder Abgabe diesen Abschnitt lesen.
- **Eigene Modelle und Texturen in Blender**, mit Rundungen, Nähten, Schrauben, Gebrauchsspuren und sauberen Übergängen. Nichts aus lieblosen Grundkörpern, nichts steckt ineinander, nichts schwebt. Jedes neue Modell von allen Seiten, von nah und im Spiel (Windows- und Handy-Darstellung) ansehen und nachbessern, bis es wirklich gut aussieht.
- **Alles steht natürlich an seinem Platz.** Kein Gegenstand schwebt in der Luft, steckt im Boden, in der Wand oder in etwas anderem, ragt über eine Kante ins Leere oder steht ohne Grund schief. Alles liegt auf, hängt sichtbar an etwas oder wird gehalten, auch an Hängen, auf unebenem Boden und in der Ferne. Schweben darf nur, was im Spiel wirklich schwebt (Lichter, Münzen, Funke, Ballons, schwebende Plattformen). Dinge stehen dort, wo man sie auch hinstellen würde. Nach jedem Bauen und Umbauen alle neuen und verschobenen Sachen aus der Nähe und von der Seite ansehen, vor allem dort, wo sie den Boden berühren. Das gilt auch für Zwischensequenzen und Trailer.
- **Figuren** werden in jeder Animation und beim Reden angesehen: Kiefer, Arme und Hüte dürfen in nichts hineinragen. Wer durch ein Fernrohr schaut, hat das Auge am Glas. Niemand steht in einer Szene vor dem, um den es geht.
- **Schrift gehört zum Ort:** Schilder, Zahlen und Aufdrucke bekommen eine Schriftart, die zu Welt und Gegenstand passt (gemalt, gestempelt, Leuchtröhre, Sieben-Segment, Kreide), nie überall dieselbe.
- **Licht:** Läden und Innenräume sind so hell, dass man Figur und Ware gut sieht. Lichtkegel sind weich, laufen aus und kommen sichtbar aus der Lampe.
- **Jede Aufgabe wird absichtlich ausgetrickst**, bevor sie fertig ist: von der Seite, von oben, von hinten, mit Wandsprung, Schweben, Dash und jedem Aufsatz ins Ziel. Was dabei klappt, wird geschlossen. Ein Bosskampf muss fordern.
- **Alles Bewegte trägt mit und bleibt fest:** Plattformen nehmen Nilo auch nach unten mit, drehende Tafeln und fahrende Kisten behalten ihre Kollision, Kisten liegen auf dem Band.
- **Schaden nur bei echter Berührung**, sichtbar und nachvollziehbar.
- **Bilder und Filme sind Pflicht**, Tests allein sehen keine hässlichen Dinge. Bilder nicht verzerren (Seitenverhältnis von Bildschirm und Bild vergleichen).
- **Nichts wirkt KI-generiert:** keine Einheitsformen, keine Einheitstexte, keine Einheitsschrift, kein wahlloses Leuchten.
- **Eine Wunschliste wird Punkt für Punkt abgehakt** und am Ende noch einmal gegen das Original gelesen. Was nicht geschafft oder nicht geprüft wurde, wird offen gesagt.

## Umgangston
- Auf Deutsch antworten, kurz und verständlich, ohne Fachwörter, die man nachschlagen muss.
- Direkt bauen, statt sich jeden Schritt bestätigen zu lassen. Gewählte Annahmen am Ende nennen.
- Wer sagt, dass etwas fertig ist, hat es vorher getestet. Was nicht geprüft werden konnte, wird dazugesagt.

## Das Spiel
- 3D-Platformer in der neuesten Godot-Version, Vorbilder sind Astro Bot und Super Mario Odyssey. Flüssiges Gameplay, schöne Animationen, filmische Zwischensequenzen, realistisches Shading, saubere Grafik.
- Nilo, die Gegner und die Bewohner sind **Spielzeuge**.
- Modelle und Animationen entstehen in Blender. Neue Welten bekommen neue Modelle statt immer derselben Bauteile.
- Geschichte: gefühlvoll und spannend, trotzdem lustig. Das Ende einer Welt darf nicht wie das Ende des Spiels wirken, es folgen weitere.
- **Nichts darf KI-generiert wirken**: keine Texte mit bedeutungsschweren Halbsätzen oder trockenen Schlusspointen. Alle reden wie normale Menschen, sagen einfach, was sie wollen, antworten aufeinander und klingen verschieden. Geräusche kommen aus Aufnahmen und echten Instrumenten (`tools/klang.py`), Melodien brauchen Wiedererkennungswert.

## Regeln für Welten
- Jede Welt hat Lichtenergien zum Sammeln, eine eigene Karte, einen Laden mit Hut und Bemalung, eigene Gegner und einen Boss.
- In jeder Welt findet sich ein neuer Aufsatz für N0L1. Ausgerüstet ist immer nur einer, und der neue wird für den Bosskampf gebraucht.
- Je später die Welt, desto schwerer darf sie sein, gemischt aus leichten und kniffligen Aufgaben. Was für die Geschichte nötig ist, bleibt gut machbar.
- Es ist immer klar, was als Nächstes zu tun ist (Zielzeile, Funke, Karte).
- Jede Welt hat **100 rote Münzen** (`python3 tools/rote.py <welt>`, danach mit `tests/knips.gd` und `ROT=1` jede Gruppe ansehen) und in ihrem Laden einmal ein **Extra-Leben** für 100 Stück (`Ladenbild.LEBEN_SAGT`, `Laden.GLAS`). Die Nummer einer Münze steht im Spielstand: Listen nie umsortieren. Wer eine Welt umbaut, lässt danach `tools/test.sh rote suess_rote zirkus_rote cyber_rote` laufen.
- Jede Welt hat einen Plan für die **Minimap** (`tools/minikarte.tscn`, dann `blender/minikarte.py`), nach Umbauten neu erzeugen. Jede neue Bemalung bekommt eine eigene Warte-Bewegung (`blender/nilo_warten.py`).
- Kosmetik gehört in den Kleiderschrank, der über die Karte aufgeht.
- Nach jedem Licht und jeder Laterne wird gespeichert. Es gibt drei Spielstände (`Game.waehle_stand`, Auswahl in `scripts/titelblatt.gd`); „Weiterspielen“ nimmt den zuletzt gespielten und führt in die Welt, in der man aufgehört hat. Neue Einstellungen kommen in `scripts/einstellungen.gd`, dann stehen sie auf dem Titelbild und in der Pause.
- Kein Gras durch Böden und Bauten, alles Feste hat Kollision, in Büsche kann man hineingehen.
- Rätsel dürfen sich nicht durch Schweben, Wandsprünge oder andere Abkürzungen aushebeln lassen.

- **Übersicht geht vor Effekt:** Wasser und Abgründe sind dunkel und ruhig, Begehbares ist heller, Plattformen heben sich vom Hintergrund ab. Keine kleinteiligen grellen Muster auf großen Flächen, nichts blinkt schneller als zweimal pro Sekunde.

- **Saubere Flächen:** Gelände mit gezeichneten Kantenbändern wird ohne automatische Vereinfachung importiert (`meshes/generate_lods=false`), sonst verrutschen die Bänder je nach Entfernung. Zwei Flächen liegen nie genau aufeinander. `aussen()` in `blender/lib.py` dreht nach innen zeigende Flächen beim Zusammenfügen um.

## Plattformen
- **Windows (Forward+) ist die Hauptfassung.** Android wird bei jeder Version auf denselben Stand mitgebaut.
- Steuerung: Touch, Tastatur und Maus, Controller von PlayStation, Xbox und Nintendo. Texte und Symbole passen sich dem Gerät an.

## Testmenü
- `scripts/testmenue.gd`: springt an jede Stelle der Geschichte (siebenmal auf die Versionsnummer tippen, F9, am Controller L1 + R1 + linker Stick). Es spielt auf einem eigenen Teststand, der richtige Spielstand darf davon nie berührt werden.
- **Neue Welt, neuer Aufsatz oder neuer Merker: immer auch in `ETAPPEN` und `_bis` eintragen.** `tools/test.sh spruenge_…` prüft jede Etappe.

## Neue Version herausgeben
1. Versionsnummer in `export_presets.cfg`, `project.godot`, `scripts/game.gd` und `README.md` erhöhen, `version/code` um eins.
2. `tools/test.sh` (alle Teile fehlerfrei), dann `tools/build.sh`.
3. Dateien nach GitLab hochladen (Links stehen im README), wieder herunterladen und die Prüfsummen vergleichen.
4. `main` direkt pushen, den Zweig `downloads` nachziehen.
5. In der Antwort **immer die direkten GitLab-Links** zu APK und ZIP mitschicken.

## Technik
- Welten werden von Skripten gebaut: `tools/build_level.gd`, `build_suess.gd`, `build_zirkus.gd`, `build_cyber.gd`; Szenen nie von Hand ändern.
- GDScript hier ist dicht geschrieben: `for x in y: a; b` führt **alles** in der Zeile in der Schleife aus, ebenso `if`. Danach eine neue Zeile beginnen.
- Zeitgeber mit `create_timer(t, false)`, damit sie in der Pause stehen bleiben.
- Karten: `tools/karten_spiel.sh`. Musik: `tools/band.py`. Texturen: `tools/textures.py`.
