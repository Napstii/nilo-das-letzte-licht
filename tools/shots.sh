#!/bin/bash
# Rendert Testansichten: tools/shots.sh <zielordner> [namen...]   (R=forward_plus, WELT=suess, S=960x432)
cd "$(dirname "$0")/.."; mkdir -p "$1"; exec timeout ${T:-90} xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-method ${R:-mobile} --audio-driver Dummy --fixed-fps 60 --resolution ${S:-1280x576} res://tests/shots.tscn -- "$@" --fast
