#!/usr/bin/env bash
# Pesa una vida entera desde cada lugar marcado, en calidad baja y media, y revisa que el gato se vea.
# Necesita dibujar de verdad, asi que no corre en GitHub: correrlo al tocar un escenario.
# Uso: GODOT=/ruta/a/godot bash herramientas/pesar_zona.sh tokio [carpeta_para_las_fotos]
set -euo pipefail
cd "$(dirname "$0")/.."
xvfb-run -a "${GODOT:-godot}" --path juego --rendering-driver vulkan --resolution 480x216 --fixed-fps 60 \
	res://herramientas/pesar_zona.tscn -- "$@" 2>&1 | grep -E "PESAR|SCRIPT ERROR" | sed 's/^PESAR: //'
