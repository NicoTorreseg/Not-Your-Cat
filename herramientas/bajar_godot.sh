#!/usr/bin/env bash
# Baja Godot de su pagina oficial de GitHub.
# Uso: bash herramientas/bajar_godot.sh 4.8 CARPETA [con-plantilla]
set -euo pipefail
version="$1" carpeta="$2" plantilla="${3:-}"
base="https://github.com/godotengine/godot/releases/download/$version-stable/Godot_v$version-stable"
trabajo="$(mktemp -d)"

curl -fsSL --retry 3 -o "$trabajo/godot.zip" "${base}_linux.x86_64.zip"
unzip -q "$trabajo/godot.zip" -d "$trabajo"
mkdir -p "$carpeta"
mv "$trabajo/Godot_v$version-stable_linux.x86_64" "$carpeta/godot"
chmod +x "$carpeta/godot"

if [ "$plantilla" = "con-plantilla" ]; then
	destino="$HOME/.local/share/godot/export_templates/$version.stable"
	mkdir -p "$destino"
	curl -fsSL --retry 3 -o "$trabajo/plantillas.tpz" "${base}_export_templates.tpz"
	unzip -qjo "$trabajo/plantillas.tpz" templates/android_debug.apk templates/version.txt -d "$destino"
fi
