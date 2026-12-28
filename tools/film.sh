#!/bin/bash
# Filmt Szenen als Einzelbilder: tools/film.sh <ordner> <szene...>   Szenen: intro spiel sache kampf ende
cd "$(dirname "$0")/.."; O=$(realpath -m "$1"); mkdir -p "$O"; shift; ids=(); tools/check.sh || exit 1
for t in "$@"; do F=""; [[ $t =~ ^(spiel|kampf|posen|schlaf|last|blick|pads)$ ]] && F="--fast"; [[ $R != forward_plus ]] && F="$F --touch"; timeout ${T:-75} xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-method ${R:-mobile} --audio-driver Dummy --fixed-fps 60 --resolution ${S:-960x432} res://tests/film.tscn -- "$t" "$O" $F > "$O/$t.log" 2>&1 & ids+=($!); done
wait; grep -hE 'FILM|SCRIPT ERROR|film.gd:' "$O"/*.log
