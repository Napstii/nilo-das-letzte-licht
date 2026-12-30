# Bauplan: Bin-Bin-Insel (Version 1.0.0)      ACHTUNG, verrät die ganze Welt

Interner Name der Welt: `cyber`. Bauskript `tools/build_cyber.gd`, Szene `scenes/cyber.scn`, Laufzeit `scripts/cyber.gd` (erbt von Welt), Zwischensequenzen `scripts/story_cyber.gd`, Gelände `blender/cyber_common.py` + `blender/cyber.py`, Shader `shaders/cyber.gdshader` und `shaders/glitch.gdshader`.

## Entschieden (vom Auftraggeber)
- Technik-/Cyber-Welt, innen wie eine Datenbank, futuristische Großstadt **Electri*CITY** in der Mitte. Name der Insel **Bin-Bin-Insel**.
- Form: eine **1** und eine **0**, die Stadt sitzt in der Mitte der 0, dazwischen der **Glitch-Ecksee**: sehr eckiger Verlauf, stark verglitchtes, animiertes Material. Wer hineinfällt, zerfällt in Pixel und wird zurückgesetzt (ein Herz).
- Die Insel steckt in der dicken Wolke, die Mira und Nilo am Ende des Zirkus sehen. Stimmung **Neon-Nacht**.
- Problem: Miras Glühbirnen stecken in den **Antivirus-Einheiten** und machen sie kaputt. Darum müssen sie eingesammelt werden. Weil die Einheiten ausfallen, hat sich ein **Virus** breitgemacht: der Boss, **frech und verspielt**.
- Bewohner bunt gemischt: Aufziehroboter, Taschenspiele, Kassettenrekorder, Computermäuse, Tastaturtasten. Alles Spielzeug.
- Aufsatz für N0L1: **Zeitlupen-Knopf**. Friert ein Ding ein paar Sekunden ein (Laser, Plattformen, Gegner). Wird für den Boss gebraucht: Angriffe anhalten und daran hochklettern.
- **38 Lichter, 16 nötig**, knifflig aber fair (Rücksetzpunkt vor schweren Stellen). Sprungstrecken, Rätsel, Zeitrennen, Minispiele und Kämpfe, dazu Ideen, die es im Spiel noch nicht gab: flaches Pixelspiel in Werbetafeln, Tippen durch Springen, vier Minispiele nach Spielhallen-Vorbildern (Labyrinth, fallende Blöcke, Rampen mit rollenden Festplatten, Weltraum-Ballerei) mit eigenen Figuren und Namen.
- Stadt mit vielen Ebenen: Straße, Hochbahn, Dächer, Innenräume.
- Musik: **8-Bit trifft Orchester**. Laden: **Kopfhörer und Pixel-Bemalung**. Ausgeliefert wird erst, wenn alles fertig ist.

## Lage (x Ost, z Süd, Meter). Ganze Welt auf Raster 2 m, alles eckig
- Wolkenmeer bei y = 0 statt Wasser. Feldgrenzen x -152..164, z -126..120.
- **Die Eins**: Fuß „Ladebucht“ x -134..-50, z 62..92, y 3. Stamm „Datenbank“ x -110..-74: y 4 (z 20..62), y 8 (z -30..20), y 12 (z -92..-30). Fähnchen x -134..-110, z -84..-56, y 12, davor Stufe x -146..-134, z -72..-48, y 9.
- **Die Null**: außen x -14..134, z -96..96, Loch x 18..102, z -62..62. West „Uferstraße“ y 4 (Kanal vom See bei z -8..8), Nord „Bauteilwald“ y 6 mit Stufen 9, Ost „Lüfterpark“ y 5/9/14, Süd „Tastenfeld“ y 4.
- **Electri*CITY**: Platte x 30..90, z -50..50, y 5, ringsum der See als Graben. Brücken West (z 20), Nord, Süd (x 60), Ost (z -20). Hauptstraße x 54..66. Serverturm im Norden der Stadt, Bosskampf auf dem Dach (y 60).
- **Glitch-Ecksee**: x -74..-14, z -58..52, eckiger Umriss, Oberfläche y 1,2, Insel in der Mitte, läuft als Kanal in die Null und um die Stadt. An der Nord- und Südkante fallen Würfel in die Wolken.
- Eilande: Südwesten (-142, 108), Osten (152, -4), Norden (60, -118).
- Ankunft: Miras Boot an Zirkusballons, Anlegeplatz am Südrand der Ladebucht bei (-92, 96).

## Figuren (reden verschieden)
- **Wachtmeister Blinkert**, Antivirus-Einheit, sehr korrekt, meldet alles, hat selbst eine Birne im Kopf und bleibt deshalb manchmal hängen.
- **Frau Register**, Karteikasten auf Rollen, leitet die Datenbank, streng und schnell genervt, eigentlich hilfsbereit.
- **Jojo**, Taschenspiel, Kind, quasselt, passt auf die Spielhalle auf.
- **Herr Rausch**, Kassettenrekorder, Laden, alter Musiker.
- **Tippi**, Esc-Taste, Tastenfeld, korrigiert gern Rechtschreibung.
- **Volta**, Aufziehroboter, bastelt im Bauteilwald.
- **Kabel-Klaus**, Computermaus, hat sein Kabel verloren. Dazu Passanten.
- **Kopirr**, der Virus. Hält alles für ein Spiel, schummelt, macht alles nach. Auflösung: Frau Register findet seine Karteikarte. Er war immer ein Videospiel und ist unter V nur falsch einsortiert worden, bei Virus. Er zieht in die Spielhalle.

## Ablauf
1. Zuhause: Fernrohr, eckige Lichter in der Wolke, Ballons vom Direktor ans Boot. 2. Flug und Ankunft. 3. Blinkert erklärt die Birnen. 4. Zeitlupen-Knopf finden, gleich daneben Übung an Lasern. 5. Lichter sammeln, mit jedem Licht wird eine Einheit heil und Glitches verschwinden; bei 5, 10 kurze Szenen. 6. Ab 10 Lichtern öffnen die Einheiten die Firewall am Serverturm. 7. Kopirr. 8. Mit 16 Lichtern und Kopirr besiegt: Fest in Electri*CITY, Kopirrs eigener Automat. 9. Zuhause bei Mira, Ausblick auf die nächste Welt.

## 38 Lichter
**Ladebucht (3)**: bucht1 Stecker-Stapel; bucht2 Förderbänder gegen die Laufrichtung; bucht3 Eiland im Südwesten über 1-und-0-Platten, die sich abwechseln.
**Datenbank (7)**: db1 Lasergänge mit Zeitlupen-Knopf; db2 Schubladen-Kletterei an den Regalen; db3 der Ausreißer (Paketroboter jagen); db4 Zahlenschloss, vier Hinweise in den Gängen; db5 fünf Datenkäfer; db6 falsch einsortiert (drei Kisten, drei Farben); db7 Schacht mit Pressen hinauf aufs Fähnchen.
**Glitch-Ecksee (5)**: see1 flackernde Blöcke; see2 Pixelfloß, das dahin fährt, wo man steht; see3 Virenkinder auf der Seeinsel; see4 der Würfelfall; see5 der unsichtbare Weg, nur im Suchstrahl zu sehen.
**Bauteilwald (5)**: wald1 Leitungen drehen, bis Strom fließt; wald2 Kondensatoren, die aufladen und schleudern; wald3 Logikschalter UND/ODER/NICHT; wald4 vier durchgedrehte Einheiten neu starten; wald5 Kabeltanz mit Funken.
**Lüfterpark (4)**: wind1 von Aufwind zu Aufwind; wind2 auf den großen Rotorblättern; wind3 das Eiland im Osten; wind4 Ringe im Wind auf Zeit.
**Tastenfeld (3)**: taste1 LICHT schreiben; taste2 Tippis Rätsel, drei Wörter; taste3 Tastensturm, gedrückte Tasten fallen.
**Electri*CITY (9)**: spiel1 Punktejagd (Labyrinth); spiel2 Klötzchenregen; spiel3 Plattenwerfer; spiel4 Pixelalarm; tafel1 und tafel2 flaches Pixelspiel um die Häuser; bahn1 auf dem Dach der Hochbahn; dach1 über die Dächer; lift1 Fahrstuhlschacht.
**Serverturm (2)**: turm1 Kopirr; turm2 die Antennenspitze.

## Gegner
Virling (hüpft, teilt sich einmal), Wischer (durchgedrehte Antivirus-Einheit, nimmt Anlauf; Stampfen startet sie neu und sie wird freundlich), Popup (Werbefenster auf Beinen, klappt nach vorn zu, von hinten treffen), Laserauge (Suchstrahl).

## Boss Kopirr, drei Leben, Arena auf dem Turmdach
1. Er lässt Klötze regnen: einen in der Luft anhalten, hinaufspringen, auf seine Krone stampfen. 2. Er wird eine Schlange aus Würfeln und frisst das Dach: Kopf anhalten, über den Rücken laufen. 3. Vier Kopien schießen, nur der Echte bleibt beim Anhalten ganz, die anderen flackern.

## Bekannte Regeln
Nichts darf sich mit Schweben oder Wandsprung aushebeln lassen. Jede Station hat einen Test in `tests/bot.gd` (`cyber_…`).

## Nachtrag: Aufsätze aus früheren Welten (Wunsch des Auftraggebers)
Einige Lichter gehen nur mit älteren Aufsätzen. In `lichter.gd` steht das als `mit`, die Karte zeigt das passende Bild.
- **Klatschhand**: bucht1 (Ringe am Kran), db6 (Kisten ziehen).
- **Kugelspucker**: wind3 (Scheiben an den Windtürmen fahren die Platten aus), spiel4 (Pixelalarm).
- **Alle drei im Wechsel**: turm2 (Antennenspitze).
