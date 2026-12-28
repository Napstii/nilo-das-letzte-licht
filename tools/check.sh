#!/bin/bash
cd "$(dirname "$0")/.."; timeout 40 godot --headless --path . res://tests/check.tscn 2>&1 | grep -E 'SCRIPT ERROR|SHADER ERROR|DEFEKT|CHECK|reload \(' ; exit ${PIPESTATUS[0]}
