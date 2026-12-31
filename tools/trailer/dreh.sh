#!/bin/bash
# dreh.sh <ordner> <einstellung[,einstellung...]> ...   Einstellungen einer Welt mit Komma verbinden: ein Programmstart fuer alle.
# G=Groesse FPS Q=Qualitaet P=wie viele zugleich, VOR=k: zur Vorschau nur jedes k-te Bild
cd "$(dirname "$0")/../.."; export O=$(realpath -m "$1"); mkdir -p "$O"; shift; export G=${G:-1920x816} FPS=${FPS:-30} Q=${Q:-2} T=${T:-590} VOR=${VOR:-1}
eins(){ L="$O/${1//,/_}.log"; timeout $T xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-method forward_plus --audio-driver Dummy --fixed-fps $FPS --resolution $G res://tools/trailer/dreh.tscn -- "$1" "$O" > "$L" 2>&1
  grep -E "SCRIPT ERROR|Parse Error|dreh.gd:|DREH|^  [A-Z]" "$L"; for s in ${1//,/ }; do [[ -s $O/$s.rgb ]] && ffmpeg -y -loglevel error -f rawvideo -pix_fmt rgb24 -s $(grep -oP "DREH $s bilder=\d+ mass=\K.*" "$L") -r $(( FPS / VOR )) -i "$O/$s.rgb" -c:v libx264 -preset fast -crf 8 -pix_fmt yuv444p "$O/$s.mp4" && rm "$O/$s.rgb"; done; }
export -f eins; printf '%s\n' "$@" | xargs -P ${P:-1} -I{} bash -c 'eins {}'
