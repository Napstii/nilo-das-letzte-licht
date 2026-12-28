#!/bin/bash
# Baut die signierte Test-APK nach build/. Schluessel: build/test.keystore (liegt nicht im Repo) oder KEYSTORE/KEYPASS/KEYALIAS.
cd "$(dirname "$0")/.."; mkdir -p build
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="${KEYSTORE:-$PWD/build/test.keystore}" GODOT_ANDROID_KEYSTORE_RELEASE_USER="${KEYALIAS:-nilo}" GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="${KEYPASS:-nilotest}"
timeout ${T:-240} godot --headless --path . --export-release Android build/nilo-prototyp.apk 2>&1 | grep -vE '^\s*$|savepack|leaked' ; ls -la build/nilo-prototyp.apk
