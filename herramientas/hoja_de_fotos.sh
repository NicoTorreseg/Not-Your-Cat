#!/usr/bin/env bash
# Arma una sola imagen con un modelo desde cuatro lados y sus animaciones cuadro por cuadro.
# Uso: GODOT=/ruta/a/godot bash herramientas/hoja_de_fotos.sh gato/gato salida.jpg [caminar,correr]
set -euo pipefail
cd "$(dirname "$0")/.."
carpeta="$(mktemp -d)"
trap 'rm -rf "$carpeta"' EXIT
xvfb-run -a "${GODOT:-godot}" --path juego --rendering-driver vulkan --resolution 480x360 \
	res://herramientas/fotos.tscn -- "$1" "$carpeta" ${3:-} > /dev/null 2>&1
python3 - "$carpeta" "$2" <<'PY'
import sys
from pathlib import Path
from PIL import Image, ImageDraw
fotos = {}
for ruta in sorted(Path(sys.argv[1]).glob("*.png")):
    fotos.setdefault(ruta.stem.rsplit("_", 1)[0], []).append(ruta)
ancho, alto = 240, 180
hoja = Image.new("RGB", (ancho * 6, (alto + 18) * len(fotos)), "white")
for fila, (nombre, rutas) in enumerate(fotos.items()):
    ImageDraw.Draw(hoja).text((6, fila * (alto + 18) + 3), nombre, fill="black")
    for i, ruta in enumerate(rutas[:6]):
        hoja.paste(Image.open(ruta).convert("RGB").resize((ancho, alto)), (i * ancho, fila * (alto + 18) + 18))
hoja.save(sys.argv[2])
PY
