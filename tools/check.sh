#!/bin/bash
# Laedt alle Skripte, Shader, Materialien. Folgefehler (eine kaputte Klasse zieht andere mit) werden ausgeblendet
cd "$(dirname "$0")/.."; timeout 60 godot --headless --path . res://tests/check.tscn 2>&1 | grep -E 'SCRIPT ERROR|SHADER ERROR|DEFEKT|CHECK|reload \(|gdshader' | awk '/Could not (resolve|parse)|Cannot infer|inferred from a Variant/{skip=1;next} /reload \(/{if(skip){skip=0;next}} {skip=0;print}'; exit ${PIPESTATUS[0]}
