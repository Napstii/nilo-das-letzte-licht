# Nilo – Das letzte Licht

3D-Platformer, gebaut mit Godot 4.8. Prototyp 0.3: ein Level, ein Zwischenboss.

Hauptfassung ist **Windows** (Forward+-Renderer). Die **Android**-Fassung entsteht aus demselben Projekt und wird bei jedem Build mitgebaut, beide haben also immer denselben Stand.

Nilo ist ein Blechspielzeug aus einer Schiffslaterne und zwei Keksdosen. Gebaut hat ihn Mira, die auf der Insel Spielzeug repariert und abends das Leuchtfeuer anmacht. Vorgestern ist sie mit dem Boot los und nicht zurückgekommen, und heute Nacht ist die Lampe ausgegangen.

## Herunterladen

Aktueller Stand: Prototyp 0.3.0

- **[Nilo-Windows.zip](https://github.com/Napstii/nilo-das-letzte-licht/raw/downloads/Nilo-Windows.zip)** (55 MB): entpacken und `Nilo.exe` starten. Die Datei ist nicht signiert, Windows warnt deshalb beim ersten Start („Weitere Informationen“, dann „Trotzdem ausführen“).
- **[Nilo-Android.apk](https://github.com/Napstii/nilo-das-letzte-licht/raw/downloads/Nilo-Android.apk)** (71 MB): auf dem Handy öffnen und die Installation aus dieser Quelle erlauben. Braucht ein 64-Bit-Gerät (arm64).

## Steuerung

| | Tastatur und Maus | PlayStation | Xbox | Nintendo | Touch |
|---|---|---|---|---|---|
| Laufen | WASD | linker Stick | linker Stick | linker Stick | linker Daumen |
| Kamera | Maus | rechter Stick | rechter Stick | rechter Stick | rechts wischen |
| Springen, in der Luft nochmal halten: schweben | Leertaste | ✕ | A | B | großer gelber Knopf |
| Flamme werfen, halten: länger stehen lassen | linke Maustaste oder E | □ oder △ | X oder Y | Y oder X | orange |
| Stampfen (Luft) / Rutschen (Boden) | rechte Maustaste, Umschalt oder Q | ○ oder R1 | B oder RB | A oder R | blau |
| Pause | Esc | Options | Menü | + | oben rechts |
| Menü: auswählen / zurück | Maus oder Pfeile und Enter / Esc | ✕ / ○ | A / B | A / B | tippen |
| Zwischensequenz überspringen | zweimal Leertaste | zweimal ✕ | zweimal A | zweimal A | zweimal tippen |
| Vollbild an/aus | F11 | | | | |

Der Controller wird erkannt, Texte und Symbole wechseln beim ersten Tastendruck. Meldet er sich falsch (Steam Input, Adapter), lassen sich die Symbole im Pausenmenü unter „Tastensymbole“ fest einstellen.

- Drei Sprünge direkt hintereinander im Laufen werden immer höher.
- Die geworfene Flamme ist auch ein Trittstein.
- An engen Wänden kann man sich hochspringen.

## Bauen

| Befehl | Zweck |
|---|---|
| `blender/build_all.sh` | alle Modelle und Animationen (Blender 5.3) |
| `python3 tools/textures.py`, `python3 tools/synth.py` | Texturen und Himmel, Musik und Geräusche |
| `python3 tools/pads.py` | Controller-Symbole nach `assets/ui/pads/` |
| `godot --headless --path . --import` | nach Änderungen an Dateien in `assets/` |
| `godot --headless --path . res://tools/build_level.tscn` | Level aus `level/layout.json` zusammensetzen |
| `tools/test.sh` | Spieltests: ein Bot spielt das Level mit echten Eingaben |
| `tools/film.sh <ordner> <szene>` | Einzelbilder aus Spiel und Zwischensequenzen, mit `R=forward_plus` in der PC-Fassung |
| `tools/pixel.py <bilder>` | sucht ungültige Bildpunkte in diesen Einzelbildern |
| `tools/build.sh` | beide Fassungen: `build/Nilo-Windows.zip` und `build/Nilo-Android.apk` |

Der Signaturschlüssel liegt bewusst nicht im Repository. Einen eigenen Testschlüssel erzeugt:

    keytool -genkeypair -keystore build/test.keystore -alias nilo -keyalg RSA -keysize 2048 -validity 10000 -storepass nilotest -keypass nilotest -dname "CN=Nilo Prototyp"

Eine APK mit anderem Schlüssel lässt sich erst installieren, nachdem die alte entfernt wurde.

## Schriften

Londrina Solid und Patrick Hand, beide SIL Open Font License (Texte in `assets/fonts/`).
