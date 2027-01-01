#!/bin/bash
# Laedt alle Skripte, Shader, Materialien. Folgefehler (eine kaputte Klasse zieht andere mit) werden ausgeblendet
cd "$(dirname "$0")/.."; L=$(mktemp); trap 'rm -f "$L"' EXIT; timeout 60 godot --headless --path . res://tests/check.tscn > "$L" 2>&1; rc=$?; grep -E 'SCRIPT ERROR|SHADER ERROR|DEFEKT|CHECK|reload \(|gdshader' "$L" | awk '/Could not (resolve|parse)|Cannot infer|inferred from a Variant/{skip=1;next} /reload \(/{if(skip){skip=0;next}} {skip=0;print}'; grep -q 'SHADER ERROR' "$L" && { echo 'CHECK Shader kaputt'; rc=1; }; python3 tools/fallen.py || rc=1; exit $rc
