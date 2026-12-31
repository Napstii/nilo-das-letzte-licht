# Bauplan: Aquarialand (Version 2.0.0)      ACHTUNG, verrät die ganze Welt

Interner Name der Welt: `aqua`. Bauskript `tools/build_aqua.gd`, Szene `scenes/aqua.scn`, Laufzeit `scripts/aqua.gd` (erbt von Welt), Zwischensequenzen `scripts/story_aqua.gd`, Gelände `blender/aqua_common.py` + `blender/aqua.py`, Shader `shaders/aqua.gdshader`, `shaders/aqua_wasser.gdshader`.

## Entschieden (vom Auftraggeber)
- **Ein riesiges Aquarium** steht mitten im Meer. Innen ist alles übergroße Aquarium-Deko: Plastikschloss, Taucherfigur, Schatztruhe, bunter Kies, Filter, Blubbersteine. Gespielt wird vor allem unter Wasser.
- **Schwimmen: frei und flink**, in alle Richtungen wie ein Delfin, mit Schwimmstoß, Drehung als Angriff und Sprüngen aus dem Wasser. **Keine Atemanzeige**, Nilo ist aus Blech. Gibt es nur in dieser Welt.
- Geschichte: **Das Wasser wird trüb.** Miras Birnen haben die große Filteranlage verstopft, Pumpen und Lampen fallen aus. Mit jedem Licht wird das Wasser klarer und bunter.
- Boss: **Oktavia, Krake mit Orgel**, aus Gummi, spielt mit acht Armen eine Wasserorgel aus Pumpenrohren. Ihre Musik lenkt Strömungen und Strudel, jeder Angriff kommt im Takt. Kampf unter Wasser.
- 33 Lichter, davon 20 nötig: **20 schwer, 13 richtig hart** (★).
- Musik: **Steeldrums und Surfgitarre**, dazu Marimba; in der Tiefe ruhiger und geheimnisvoll. Kein Chor.
- Laden: **alter Taucherhelm mit Bullauge**, **Fischschuppen-Bemalung** mit eigener Warte-Bewegung.

## Schwimmen
Zustand `S.SWIM` in `scripts/nilo.gd`, nur wo `Game.level.im_wasser(p)` gilt.
- **Stick**: schwimmt dorthin, wohin die Kamera schaut, auch nach oben und unten. **{jump}** gehalten: hinauf. **{pound}** gehalten: hinunter.
- **{dash}/{pound} kurz mit Richtung**: Schwimmstoß (15 m/s). Mit Schwung durch die Oberfläche springt er bis 5 m hoch.
- **{throw}**: Drehung, trifft rundherum. Funke steckt unter Wasser in einer Luftblase.
- Keine Anzeige für Luft. An der Oberfläche treibt er mit dem Kopf über Wasser, {jump} springt heraus.
- Unter Wasser klingt alles gedämpft, es blubbert, Lichtflecken tanzen über Boden und Figuren.

## Aufsatz: die Blubberhupe (id `hupe`)
Eine alte Ballhupe. N0L1 drückt zu, und ein **runder Schallring** läuft 12 m weit nach allen Seiten. Abklingzeit 0,8 s.
- **Muscheln** klappen auf und bleiben 5 s offen. **Quallenlampen** leuchten 8 s. **Anemonen** ziehen sich 3 s ein. **Schwärme** flüchten vor dem Hupen (so treibt man sie). **Verstecktes** zeigt für 2 s seinen Umriss (Echo). **Kugelfische** plustern sich auf.
- **Schallringe der Orgel** prallen zurück, wenn man genau im richtigen Moment hupt. Das braucht man für Oktavia.
- Über Wasser und in anderen Welten hupt es nur, und die Möwen fliegen auf.

## Lage (x Ost, z Süd, Meter). Becken innen x -84..84, z -62..62. Boden y 0..9, Wasserspiegel y 46, Rand y 54, Lampenbalken y 66. Das Meer draußen liegt bei y -1
- **Futterinsel** (0, 46, 44): schwimmende Korkinsel mit Boot, erste Laterne, Leiter ins Wasser.
- **Kiesgarten** x -50..50, z 14..58: bunter Kies, Dünen, Tonkrug-Häuser, Laden im Spielzeug-U-Boot.
- **Plastikschloss** um (-46, -8), Türme bis y 42.
- **Plastikwald** x 24..80, z -18..46: Plastikpflanzen, Tunnel, Quallen.
- **Taucher und Schatztruhe** um (46, -42).
- **Filterwerk** hinter der Nordwand, x -64..24, z -112..-62, dunkel, viele Rohre.
- **Orgelsaal** (-20, 14, -146), Kuppel mit 26 m Radius, nur durch das Filterwerk.
- **Rennstrecken und Rutsche** laufen durch das ganze Becken.

## Figuren (reden verschieden)
- **Herr Gluck**, Aufziehtaucher, hat immer Wasser im Helm. Redet zu schnell, muss zwischendrin den Helm auskippen.
- **Frau Tonkrug-Schmidt**, Einsiedlerkrebs in einem Blumentopf, Bürgermeisterin, ordentlich, zählt jedes Kieselsteinchen.
- **Turbo**, Aufzieh-Schildkröte, Rennfahrer, lässig, gibt an, verliert ungern.
- **Käpt'n Hering**, Bademeister-Ente auf der Futterinsel? Nein: **Bademeister Quack**, Gummiente mit Trillerpfeife. Regeln über Regeln.
- **Perla**, Laden, Muschel mit Lippenstift, vornehm.
- **Die Ölsardinen**, reden alle gleichzeitig, wollen zurück in ihre Dose.
- **Pips, Paps, Pups, Pops und Peps**, fünf kleine Kraken, Oktavias Kinder.
- **Oktavia**, stolz, laut, Künstlerin. In Wahrheit spielt sie seit Tagen ohne Pause, weil sonst das Wasser stehen bliebe: Seit die Pumpen aus sind, hält nur noch ihre Orgel die Strömung in Gang.

## Ablauf
1. Überfahrt, ein Riesenauge hinter Glas, ein Angelhaken hebt das Boot über den Rand. 2. Bademeister Quack und Herr Gluck, erster Sprung ins Wasser (Schwimmen lernen). 3. Frau Tonkrug-Schmidt, Blubberhupe in der alten Truhe. 4. Lichter, das Wasser wird klarer. Szenen bei 6 und 12. 5. Ab 14 Lichtern dreht sich das große Rad wieder, der Weg ins Filterwerk ist frei. 6. Oktavia. 7. Mit 20 Lichtern und Oktavia: Pumpen an, alle Lampen gehen an, Konzert.

## 33 Lichter
**Oberfläche (4)**: `ober1` Delfinsprünge durch hängende Reifen; `ober2` am Haken, mit Angelhaken hinauf zum Lampenbalken; `ober3` Wasserball gegen die Krabben; `ober4` ★ auf der Lampe, heiße Röhren im Takt.
**Kiesgarten (6)**: `kies1` Muschelgasse; `kies2` Ölsardinen zurück in die Dose hupen; `kies3` Rennen gegen Turbo; `kies4` ★ Turbo macht Ernst; `kies5` unter dem Kies, enge Gänge mit Seeigeln; `kies6` fünf kleine Kraken, gut getarnt.
**Plastikschloss (6)**: `burg1` Flutkammern, Wasser steigen und sinken lassen; `burg2` Wasserkugeln im trockenen Turm, von Kugel zu Kugel springen; `burg3` ★ Wasserkugeln ganz oben; `burg4` Hauklotz, der Hummer (Zwischenboss); `burg5` Glockenspiel (Kugelspucker); `burg6` ★ Zahnradschacht (Zeitlupen-Knopf).
**Plastikwald (5)**: `wald1` Quallenlichter im dunklen Tang; `wald2` Strömungsrutsche; `wald3` ★ Strömungsrutsche mit allen Perlen; `wald4` ★ Anemonengang; `wald5` ★ Kugelfisch-Billard.
**Taucher und Truhe (5)**: `truhe1` in der Schatztruhe, die auf- und zuklappt; `taucher1` durch den Taucheranzug; `taucher2` ★ Perlenspur auf Zeit; `putz1` Schrubb, der Scheibenputzer (Zwischenboss); `wels1` ★ Ritt auf dem Wels.
**Filterwerk (5)**: `filter1` das große Rad; `filter2` ★ Schwammlabyrinth; `filter3` ★ gegen den Strom; `filter4` Rohrpost; `filter5` ★ Wartungsschacht (alle Aufsätze).
**Orgelsaal (2)**: `orgel1` Oktavia (nötig); `orgel2` ★ Oktavias Meisterstück, im Takt mitspielen.

## Gegner
**Kugelfisch** (Aufziehfisch, plustert sich auf), **Muräne** (steckt in Röhren, schnellt heraus), **Seeigel** (sitzt, rollt oder pendelt an der Kette), **Zwickkrabbe** (am Boden, seitwärts, schnappt nach oben), **Laternenfisch** (Trübes Wasser, lockt mit falschem Licht).

## Boss Oktavia, drei Leben, Orgelsaal
Alles läuft im Takt der Musik (120 Schläge/min). Sie schlägt Tasten an, die Rohre leuchten einen Takt vorher.
1. **Vorspiel**: Schallringe aus zwei Rohren. Im richtigen Moment hupen wirft den Ring zurück ins Rohr. Drei verstopfte Rohre, dann fehlt ihr die Luft, der Kopf ist frei: Schwimmstoß auf die Birne im Notenständer.
2. **Hauptsatz**: Strudel in der Mitte, Strömungen wechseln jede vierte Zählzeit, Arme schlagen im Takt.
3. **Finale**: alle acht Arme, Noten als Sperrfeuer, Ringe in schneller Folge (lang, kurz-kurz).
