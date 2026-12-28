#!/bin/bash
# Filmt Szenen als Einzelbilder: tools/film.sh <ordner> <szene...>   Szenen: intro spiel sache kampf ende
cd "$(dirname "$0")/.."; O=$(realpath -m "$1"); mkdir -p "$O"; shift; ids=()
for t in "$@"; do F=""; [[ $t =~ spiel|kampf|posen|schlaf|last ]] && F="--fast --touch"; timeout ${T:-75} xvfb-run -a -s "-screen 0 1280x576x24" godot --path . --rendering-method mobile --audio-driver Dummy --fixed-fps 60 --resolution 1280x576 res://tests/film.tscn -- "$t" "$O" $F > "$O/$t.log" 2>&1 & ids+=($!); done
wait; grep -hE 'FILM|SCRIPT ERROR|film.gd:' "$O"/*.log
