#!/usr/bin/env bash
# Arma el APK de pruebas. Lo usa GitHub y sirve igual en cualquier Linux.
# Necesita: godot 4.8 con sus plantillas, ANDROID_HOME y JAVA_HOME.
# Uso: GODOT=/ruta/a/godot bash herramientas/armar_apk.sh VERSION NUMERO SALIDA.apk
set -euo pipefail
version="$1" numero="$2" salida="$(realpath -m "$3")"
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"

# La version se escribe solo en la copia que se arma; al terminar vuelve a como estaba.
cp juego/project.godot /tmp/project.godot.antes
cp juego/export_presets.cfg /tmp/export_presets.cfg.antes
trap 'cp /tmp/project.godot.antes juego/project.godot; cp /tmp/export_presets.cfg.antes juego/export_presets.cfg' EXIT
sed -i "s/^config\/version=.*/config\/version=\"$version\"/" juego/project.godot
sed -i "s/^version\/code=.*/version\/code=$numero/; s/^version\/name=.*/version\/name=\"$version\"/" juego/export_presets.cfg

ajustes="${XDG_CONFIG_HOME:-$HOME/.config}/godot"
mkdir -p "$ajustes" "$(dirname "$salida")"
cat > "$ajustes/editor_settings-4.8.tres" <<FIN
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/android_sdk_path = "$ANDROID_HOME"
export/android/java_sdk_path = "$JAVA_HOME"
FIN

export GODOT_ANDROID_KEYSTORE_DEBUG_PATH="$PWD/herramientas/firma_pruebas.keystore"
export GODOT_ANDROID_KEYSTORE_DEBUG_USER="androiddebugkey"
export GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD="android"
"$GODOT" --headless --path juego --import
"$GODOT" --headless --path juego --export-debug Android "$salida"
test -s "$salida"
ls -lh "$salida"
