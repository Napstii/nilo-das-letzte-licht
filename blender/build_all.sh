#!/bin/bash
# Baut alle GLB-Modelle, bis zu vier nebeneinander. Voraussetzung: blender 5.x im PATH.
cd "$(dirname "$0")"; mkdir -p ../build/log
eins(){ f=${1%%:*}; g=${1#*:}; l="../build/log/bl_${1//[: ]/_}.log"; blender -b -noaudio --python-exit-code 1 --python "$f" -- $g > "$l" 2>&1 && grep EXPORT "$l" || { echo "FEHLER $1"; grep -B8 -A3 Error "$l" | tail -25; }; }; export -f eins
{ printf '%s\n' "env.py:isl0 rocks plants" "env.py:isl1 trees" "env.py:props" "env.py:tower ruins" "env.py:grummel" "nilo.py:-" "mira.py:-" "n0l1.py:n0l1 kugeln krater scheibe" "zirkus_figuren.py:kiste" "fernrohr.py:fernrohr"
  python3 gruppen.py; } | xargs -d '\n' -P4 -I{} bash -c 'eins "$1"' _ {}
blender -b -noaudio --python minirahmen.py > ../build/log/minirahmen.log 2>&1 || echo "FEHLER minirahmen"      # Messingring der Minimap
true
