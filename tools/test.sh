#!/bin/bash
# Alle Spieltests parallel (headless, so schnell wie moeglich): tools/test.sh [teil...]
cd "$(dirname "$0")/.."; mkdir -p build/log; P=("$@"); [ $# = 0 ] && P=(werte weg1 weg2 weg3 gegner boss boden finale tasten gamepad wand tore suess_weg1 suess_weg2 suess_liste suess_auf1 suess_auf2 suess_auf3 suess_boss suess_alle suess_karte suess_laden insel_karte reise kamera kamera2 haenger stampfen aufsatz); tools/check.sh || exit 1; rc=0; ids=()
for t in "${P[@]}"; do X=(godot --headless); A=""; [[ $t =~ tasten|gamepad|karte|laden ]] && X=(xvfb-run -a -s "-screen 0 640x360x24" godot --rendering-driver dummy --resolution 320x180 --disable-vsync) && A=--pc      # echte Maus braucht ein Fenster
 timeout ${T:-75} "${X[@]}" --path . --fixed-fps 60 --audio-driver Dummy res://tests/bot.tscn -- "$t" --fast $A > "build/log/t_$t.log" 2>&1 & ids+=($!); done
for i in "${ids[@]}"; do wait "$i" || rc=1; done
for t in "${P[@]}"; do echo "== $t"; grep -E '^  (ok|FEHLER)|ERGEBNIS|SCRIPT ERROR|bot.gd:|nilo.gd:' "build/log/t_$t.log" | head -${N:-45}; done; exit $rc
