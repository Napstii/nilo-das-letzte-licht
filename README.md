# Nilo – Das letzte Licht

3D-Platformer, gebaut mit Godot 4.8. Prototyp 0.2: ein Level, ein Zwischenboss.

Hauptfassung ist **Windows** (Forward+-Renderer). Die **Android**-Fassung entsteht aus demselben Projekt und wird bei jedem Build mitgebaut, beide haben also immer denselben Stand.

Nilo ist ein Blechspielzeug aus einer Schiffslaterne und zwei Keksdosen. Gebaut hat ihn Mira, die auf der Insel Spielzeug repariert und abends das Leuchtfeuer anmacht. Vorgestern ist sie mit dem Boot los und nicht zurückgekommen, und heute Nacht ist die Lampe ausgegangen.

## Steuerung

| | Tastatur und Maus | Gamepad | Touch |
|---|---|---|---|
| Laufen | WASD | linker Stick | linker Daumen |
| Kamera | Maus | rechter Stick | rechts wischen |
| Springen, in der Luft nochmal halten: schweben | Leertaste | A | großer gelber Knopf |
| Flamme werfen, halten: länger stehen lassen | linke Maustaste oder E | X oder Y | orange |
| Stampfen (Luft) / Rutschen (Boden) | rechte Maustaste, Umschalt oder Q | B oder RB | blau |
| Pause | Esc | Start | oben rechts |
| Vollbild an/aus | F11 | | |
| Zwischensequenz überspringen | zweimal Leertaste | zweimal A | zweimal tippen |

- Drei Sprünge direkt hintereinander im Laufen werden immer höher.
- Die geworfene Flamme ist auch ein Trittstein.
- An engen Wänden kann man sich hochspringen.

## Bauen

| Befehl | Zweck |
|---|---|
| `blender/build_all.sh` | alle Modelle und Animationen (Blender 5.3) |
| `python3 tools/textures.py`, `python3 tools/synth.py` | Texturen und Himmel, Musik und Geräusche |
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
