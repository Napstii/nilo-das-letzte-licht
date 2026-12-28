#!/bin/bash
# Rendert Testansichten mit dem Mobile-Renderer: tools/shots.sh <zielordner> [namen...]
cd "$(dirname "$0")/.."; mkdir -p "$1"; exec timeout ${T:-90} xvfb-run -a -s "-screen 0 1280x576x24" godot --path . --rendering-method mobile --audio-driver Dummy --resolution 1280x576 res://tests/shots.tscn -- "$@" --fast
