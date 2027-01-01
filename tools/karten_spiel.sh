#!/usr/bin/env bash
# Rendert die Karten fuers Spiel neu -> assets/welt/karte_*.webp und karte.json   (tools/karten_spiel.sh [breite] [samples])
set -euo pipefail; cd "$(dirname "$0")/.."; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; B=${1:-1900}; Q=${2:-36}
python3 blender/karte_papier.py "$T/pi.png"; python3 blender/karte_suess_papier.py "$T/ps.png"; python3 blender/karte_zirkus_papier.py "$T/pz.png"; python3 blender/karte_cyber_papier.py "$T/pc.png"; python3 blender/karte_traum_papier.py "$T/pt.png"; python3 blender/karte_aqua_papier.py "$T/pa.png"
liste() { SZENE=$1 godot --headless --path . -s tools/karte_liste.gd 2>/dev/null | sed -n 's/^JSON//p' > "$2"; test -s "$2"; }
liste res://scenes/level_01.tscn "$T/li.json"; liste res://scenes/suess.scn "$T/ls.json"; liste res://scenes/zirkus.scn "$T/lz.json"; liste res://scenes/cyber.scn "$T/lc.json"; liste res://scenes/traum.scn "$T/lt.json"; liste res://scenes/aqua.scn "$T/la.json"
blender -b -noaudio --python-exit-code 1 --python blender/karte.py -- "$T/pi.png" "$T/li.json" "$T/i.png" "$B" "$Q" insel >/dev/null
blender -b -noaudio --python-exit-code 1 --python blender/karte_suess.py -- "$T/ps.png" "$T/ls.json" "$T/s.png" "$B" "$Q" >/dev/null
blender -b -noaudio --python-exit-code 1 --python blender/karte_zirkus.py -- "$T/pz.png" "$T/lz.json" "$T/z.png" "$B" "$Q" >/dev/null
blender -b -noaudio --python-exit-code 1 --python blender/karte_cyber.py -- "$T/pc.png" "$T/lc.json" "$T/c.png" "$B" "$Q" >/dev/null
blender -b -noaudio --python-exit-code 1 --python blender/karte_traum.py -- "$T/pt.png" "$T/lt.json" "$T/t.png" "$B" "$Q" >/dev/null
blender -b -noaudio --python-exit-code 1 --python blender/karte_aqua.py -- "$T/pa.png" "$T/la.json" "$T/a.png" "$B" "$Q" >/dev/null
python3 blender/karte_ablage.py insel="$T/i.png" suess="$T/s.png" zirkus="$T/z.png" cyber="$T/c.png" traum="$T/t.png" aqua="$T/a.png"
