#!/bin/bash
# Baut immer beide Fassungen aus demselben Stand: Windows (Hauptfassung) und Android.
#   build/Nilo-Windows.zip   build/Nilo-Android.apk
# Schluessel fuer die APK: build/test.keystore (liegt nicht im Repo) oder KEYSTORE/KEYPASS/KEYALIAS.
cd "$(dirname "$0")/.." || exit 1; mkdir -p build/windows
tools/check.sh || exit 1
rm -f build/windows/Nilo.exe build/Nilo-Windows.zip build/Nilo-Android.apk
timeout ${T:-240} godot --headless --path . --export-release Windows build/windows/Nilo.exe 2>&1 | grep -E 'ERROR|WARNING|at:' | grep -v leaked
[[ -s build/windows/Nilo.exe ]] || { echo "BUILD Windows fehlgeschlagen"; exit 1; }
timeout 30 godot --headless --path . -s tools/licenses.gd -- "$PWD/build/windows/Lizenzen.txt" > /dev/null 2>&1; [[ -s build/windows/Lizenzen.txt ]] || { echo "BUILD Lizenzen fehlen"; exit 1; }
(cd build/windows && python3 -m zipfile -c ../Nilo-Windows.zip Nilo.exe Lizenzen.txt)
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="${KEYSTORE:-$PWD/build/test.keystore}" GODOT_ANDROID_KEYSTORE_RELEASE_USER="${KEYALIAS:-nilo}" GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="${KEYPASS:-nilotest}"
timeout ${T:-240} godot --headless --path . --export-release Android build/Nilo-Android.apk 2>&1 | grep -E 'ERROR|WARNING|at:' | grep -v leaked
[[ -s build/Nilo-Android.apk ]] || { echo "BUILD Android fehlgeschlagen"; exit 1; }
ls -la build/Nilo-Windows.zip build/Nilo-Android.apk
