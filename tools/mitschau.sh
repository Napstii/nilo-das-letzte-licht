#!/bin/bash
# mitschau.sh ziel teil schritt [ab [bis]]   dem Testspieler zuschauen: alle <schritt> Bilder ein Foto nach ziel_NNNNN.png
cd "$(dirname "$0")/.."; z=$1; t=$2; s=$3; rm -f ${z}_*.png
FOTO="$z,$s${4:+,$4}${5:+,$5}" timeout ${T:-115} xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-method ${R:-forward_plus} --audio-driver Dummy --fixed-fps 60 --disable-vsync --resolution ${S:-640x360} res://tests/bot.tscn -- $t --pc 2>&1 | grep -E "^  (ok|FEHLER)|SCRIPT|ERGEB|res://.*\.gd:" | grep -v "push_warning\|sfx.gd\|cleanup" | sort | uniq -c | sort -rn | head -${Z:-14}
