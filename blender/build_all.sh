#!/bin/bash
# Baut alle GLB-Modelle parallel. Voraussetzung: blender 5.x im PATH.
cd "$(dirname "$0")"; mkdir -p ../build/log; run(){ blender -b -noaudio --python-exit-code 1 --python "$1" -- "${@:2}" > "../build/log/$2$1.log" 2>&1 && grep EXPORT "../build/log/$2$1.log" || { echo "FEHLER $*"; grep -B8 -A3 Error "../build/log/$2$1.log" | tail -25; }; }
run env.py isl0 rocks plants & run env.py isl1 trees & run env.py props & run env.py tower ruins & run env.py grummel & run nilo.py - & run mira.py - & wait
run suess.py terrain & run suess.py torte gebaeck licht & run suess.py pflanzen volk & run suess.py dorf beisser & wait
run n0l1.py n0l1 kugeln krater scheibe kaugummi & run zuhause.py buecher kran eimer druckknopf kleiderschrank & run fern.py wal ente papierboot ballon boje fisch drachen ferninseln & wait
true
