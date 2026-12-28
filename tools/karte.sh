#!/usr/bin/env bash
# Zeichnet Miras Karte aus dem aktuellen Level -> build/karte.png   (tools/karte.sh [breite] [samples])
set -euo pipefail; cd "$(dirname "$0")/.."; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; mkdir -p build
python3 blender/karte_papier.py "$T/papier.png" & A=$!
blender -b -noaudio --python-exit-code 1 --python blender/karte_symbole.py -- "$T" >/dev/null & B=$!
godot --headless --path . -s tools/karte_liste.gd 2>/dev/null | sed -n 's/^JSON//p' > "$T/level.json"; test -s "$T/level.json"; wait $A; wait $B
blender -b -noaudio --python-exit-code 1 --python blender/karte.py -- "$T/papier.png" "$T/level.json" "$T/bild.png" "${1:-2560}" "${2:-48}" >/dev/null
python3 blender/karte_rahmen.py "$T/bild.png" "$T" build/karte.png
