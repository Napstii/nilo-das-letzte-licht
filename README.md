# Nilo – Das letzte Licht

3D-Platformer für Android, gebaut mit Godot 4.8. Prototyp 0.1: ein Level, ein Zwischenboss.

Nilo ist ein Blechspielzeug aus einer Schiffslaterne und zwei Keksdosen. Gebaut hat ihn Mira, die auf der Insel Spielzeug repariert und abends das Leuchtfeuer anmacht. Am Dienstag ging das Licht nicht an.

## Steuerung

| | Touch | Gamepad | Tastatur |
|---|---|---|---|
| Laufen | linker Daumen | linker Stick | WASD |
| Kamera | rechts wischen | rechter Stick | I J K L |
| Springen, in der Luft nochmal halten: schweben | großer gelber Knopf | A | Leertaste |
| Flamme werfen, halten: länger stehen lassen | orange | X oder Y | E |
| Stampfen (Luft) / Rutschen (Boden) | blau | B oder RB | Umschalt oder Q |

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
| `tools/film.sh <ordner> <szene>` | Einzelbilder aus Spiel und Zwischensequenzen |
| `tools/apk.sh` | signierte Test-APK nach `build/` |

Der Signaturschlüssel liegt bewusst nicht im Repository. Einen eigenen Testschlüssel erzeugt:

    keytool -genkeypair -keystore build/test.keystore -alias nilo -keyalg RSA -keysize 2048 -validity 10000 -storepass nilotest -keypass nilotest -dname "CN=Nilo Prototyp"

Eine APK mit anderem Schlüssel lässt sich erst installieren, nachdem die alte entfernt wurde.

## Schriften

Londrina Solid und Patrick Hand, beide SIL Open Font License (Texte in `assets/fonts/`).
