#!/bin/bash
# Bildstreifen einzelner Animationen: tools/anim.sh <ordner> <modell> <seite|vorn|hinten> <animation...>
cd "$(dirname "$0")/.."; O=$(realpath -m "$1"); mkdir -p "$O"; shift; exec timeout ${T:-50} xvfb-run -a -s "-screen 0 256x288x24" godot --path . --rendering-method mobile --audio-driver Dummy --resolution 256x288 res://tests/anim.tscn -- "$O" "$@"
