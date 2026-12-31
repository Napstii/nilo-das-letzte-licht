# Bauplan: Schlummerland (Version 2.0.0)      ACHTUNG, verrät die ganze Welt

Interner Name der Welt: `traum`. Bauskript `tools/build_traum.gd`, Szene `scenes/traum.scn`, Laufzeit `scripts/traum.gd` (erbt von Welt), Zwischensequenzen `scripts/story_traum.gd`, Gelände `blender/traum_common.py` + `blender/traum.py`, Shader `shaders/traum.gdshader`, Himmel `shaders/himmel_traum.gdshader`.

## Entschieden (vom Auftraggeber)
- Himmel-, Wolken- und Traumwelt. Beginnt **schön und kuschelig** (Wolken, Mond, Kissen) und **kippt ins Seltsame**: Treppen auf dem Kopf, riesige Möbel, Zimmer, die sich verändern. Am Rand eine **Albtraum-Ecke**.
- Geschichte: **Keiner kann mehr schlafen.** Miras Glühbirnen leuchten überall, es wird nie dunkel. Alle sind seit Tagen wach, hundemüde und schlecht gelaunt, die Träume geraten durcheinander.
- Boss: **Kissen-Königin mit Wutanfall**, übermüdete Riesen-Stoffpuppe im Himmelbett. Wirft Kissen, schlägt mit der Bettdecke Wellen, gibt nicht zu, dass sie müde ist. Am Ende schläft sie ein.
- 33 Lichter, davon 20 nötig: **20 schwer, aber mit Übung zu schaffen, 13 richtig hart** (hier mit ★). Harte Sprungstrecken, verrückte Einmal-Ideen, Minispiele, Rennen, Zwischenbosse. Vor jeder harten Strecke eine Laterne, in langen auch zwischendrin.
- Musik: **Spieluhr trifft Schwung** (Wiegenlied auf Spieluhr und Celesta, gezupfte Streicher, lockerer Besen-Jazz; je seltsamer der Traum, desto schiefer). Kein Chor.
- Laden: **lange Schlafmütze mit Bommel**, **Steppdecken-Bemalung** mit eigener Warte-Bewegung.

## Aufsatz: der Nachtschirm (id `schirm`)
Ein dunkelblauer Regenschirm, innen mit Sternen bestickt. N0L1 lässt ihn aufspringen, und **im Umkreis von 9 m um Nilo ist sechs Sekunden lang Nacht**. Die Nacht wandert mit ihm mit. Noch ein Druck klappt ihn zu. Danach 1,5 s Pause.
- **Sternplatten** (Gruppe `nachtfest`) sind nur in der Nacht fest, **Tagplatten** (`tagfest`) nur bei Licht.
- **Grelle Vorhänge** (`grell`), gemacht von Miras Birnen, gehen in der Nacht aus.
- **Wachwolken** haben die Augen auf und schütteln alles ab. In der Nacht schlafen sie ein und halten still.
- **Wecker** (Gegner) schlafen in der Nacht ein, dann darf man draufspringen.
- **Albträumchen** (kleine Schatten) gibt es nur in der Nacht: Wer den Schirm zu lange offen hält, bekommt Besuch.
- In anderen Welten wird es unter dem Schirm nur hübsch dunkel, sonst ändert er nichts.
Globaler Shaderwert `nacht` (xyz Mitte, w Radius). Alle Traum-Materialien rechnen damit.

## Lage (x Ost, z Süd, Meter). Wolkenmeer bei y = 0, wer hineinfällt, verliert ein Herz
- **Anlegewolke** (0, 118), y 4. Mira-Boot an Ballons.
- **Kissenufer** (0, 70), r 38, y 5: Wiese aus Steppdecken, Betten als Häuser, Laden, Marktplatz.
- **Schafweide** (92, 34), r 32, y 9: Wollgras, Zaun, Zählbude.
- **Kinderzimmer** (-94, 26), 68 x 56, y 9: Dielen und Teppich im Freien, zwei Wände mit Tapete, Riesenmöbel.
- **Treppenhaus** (0, -26), r 26, y 14: Treppen in alle Richtungen, Türen zu den Zimmern (liegen weit unten bei y -300).
- **Mondwerft** (92, -62), r 30, y 18: Holzgerüste, der Mond an Seilen (y 48), Sternbildtafeln.
- **Albtraum-Ecke** (-92, -66), r 30, y 12: dunkle Dielen, zu langer Flur, Riesenbett mit Augen darunter.
- **Himmelbett** (0, -112), r 32, y 26: Palast aus einem Himmelbett, Kampf auf der Matratze (y 40).
- **Rodelbahn** aus Bettlaken: vom Himmelbett (24, -104, y 27) in weiten Bögen zum Kissenufer (34, 60, y 6).
- Wege dazwischen: Deckenbrücken, Wolkentritte, Wäscheleinen.

## Figuren (reden verschieden)
- **Nummer 48**, ein Schaf mit Startnummer. Todmüde, schläft mitten im Satz ein und macht danach weiter. „Normal schlafen alle spätestens bei dreißig.“
- **Herr Körnchen**, Sanduhr mit Beinen, das Sandmännchen. Genau, hat einen Zeitplan, kommt mit nichts mehr hinterher. Gibt Nilo den Nachtschirm.
- **Oma Plumeau**, dickes Federbett mit Haube, Laden. Herzlich, sagt „Schätzchen“, will alle zudecken.
- **Kuno Wecker**, Wecker, schuldbewusst: Er hat seit Tagen niemanden geweckt und weiß nicht, wozu er da ist.
- **Bodo**, das Monster unterm Bett. Groß, haarig, hat selbst Angst im Dunkeln. Redet sehr leise.
- **Lotte und Lina**, zwei Kissen, die sich beim Reden ständig ins Wort fallen.
- **Der Sternenflicker Anton**, Teddybär mit Leiter auf der Mondwerft, brummig, kurz angebunden.
- **Königin Daunela**, die Kissen-Königin. Majestätisch und bockig. „Ich bin NICHT müde!“

## Ablauf
1. Flug mit Ballons durch grelle Wolken, Nummer 48 fährt mit und schläft im Boot ein. 2. Ankunft, Herr Körnchen, die Leute sind gereizt. 3. Nachtschirm in der Kiste des Sandmanns, erste Nacht. 4. Mit jedem Licht wird es ein Stück abendlicher, erste Bewohner schlafen ein. Szenen bei 6 und 12 Lichtern. 5. Ab 14 Lichtern lässt die Wache (zwei Bettpfosten) zum Himmelbett hinauf. 6. Königin Daunela. 7. Mit 20 Lichtern und Königin: Es wird zum ersten Mal wieder Nacht, alle schlafen, Nilo schleicht zum Boot.

## 33 Lichter
**Kissenufer (5)**: `ufer1` Kissenberg, wackelnder Stapel, der unter den Füßen nachgibt; `ufer2` Die erste Nacht, Sternbrücke mit dem Schirm; `ufer3` Kissenschlacht gegen Lotte, Lina und die Bande; `ufer4` ★ Kissenschlacht gegen alle; `ufer5` Nadelritt auf einer Riesennadel, die durch die Luft näht.
**Schafweide (4)**: `schaf1` Schafe zählen (aufpassen, welche Mützen tragen); `schaf2` Schäfchenritt über die Schlucht; `schaf3` ★ Wachwolken; `schaf4` ★ Schafe zählen, alle 48 auf einmal.
**Kinderzimmer (6)**: `kind1` ★ das Mobile, Balancieren auf kippenden Figuren; `kind2` Dominolauf, die Steine fallen hinter einem um; `kind3` ★ Murmelritt auf einer rollenden Riesenmurmel; `kind4` drei Wecker auf der Flucht; `kind5` Brummbert, der Brummkreisel (Zwischenboss); `kind6` das Aufklappbuch, vier Seiten zum Umblättern.
**Treppenhaus (5)**: `haus1` das Drehzimmer; `haus2` ★ Drehzimmer, hinterste Kammer; `haus3` die Treppe ohne Ende; `haus4` ★ Klapptreppen im Takt; `haus5` Kopfüber, das Zimmer auf dem Kopf.
**Mondwerft (5)**: `mond1` hinauf zum Mond (Klatschhand); `mond2` das Haus vom Nikolaus, ein Sternbild in einem Zug laufen; `mond3` ★ der große Wal, das schwere Sternbild; `mond4` Sternschnuppen fangen; `mond5` ★ Mondlauf auf dem rollenden Mond.
**Albtraum-Ecke (4)**: `alb1` unter dem Bett, von Lichtfleck zu Lichtfleck; `alb2` ★ der lange Flur, der immer länger wird; `alb3` ★ Tag und Nacht, Platten im Wechsel des Schirms; `alb4` der Prüfungstraum, Fragen über die eigene Reise.
**Himmelbett (4)**: `bett1` Königin Daunela (nötig); `bett2` ★ auf dem Baldachin (alle Aufsätze im Wechsel); `rodel1` Kissenrodeln; `rodel2` ★ Kissenrodeln, Meisterzeit.

## Gegner
**Wecker** (rennt klingelnd herum, rammt; schläft in der Nacht), **Bettwanze** (Aufziehkäfer aus Knöpfen, krabbelt auf Decken, dreht sich um und wirft Flusen), **Wutkissen** (Kissen mit Gesicht, springt und platzt auf, beim Stampfen Federn), **Albträumchen** (nur nachts, schwebt durch Wände auf Nilo zu, Licht und Funke vertreiben es).

## Boss Königin Daunela, drei Leben, Arena auf der Matratze (30 x 34 m)
In ihrer Krone steckt eine von Miras Birnen. Nur wenn es Nacht ist, nickt sie ein, und nur dann stehen die Sternstufen zu ihrem Kopf.
1. Kissen im Bogen, Wellen mit der Bettdecke. Wenn sie gähnt (und es vertuscht), Schirm auf, Sternstufen hinauf, auf die Birne stampfen.
2. An den vier Pfosten gehen Lampen an, solange sie brennen, wird es nicht dunkel. Nacht dicht an der Lampe löscht sie für 16 s. Alle vier aus, dann Schirm. Dazu Federsturm und flache Hände.
3. Wutanfall: Sie hüpft auf dem Bett, alles springt mit. In der Nacht kommen Albträumchen. Die Sternstufen wandern.
