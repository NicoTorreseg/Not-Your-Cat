#!/usr/bin/env bash
# Todo lo que tiene que pasar antes de subir un cambio. GitHub corre exactamente esto.
# Uso: GODOT=/ruta/a/godot bash herramientas/revisar.sh
set -uo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
mal=0
paso() {
	echo "== $1"
	shift
	"$@" || { mal=1; echo "   ^ FALLA"; }
}

# Godot puede avisar de un error de codigo y salir igual con 0: se busca en el texto.
sin_errores() {
	local salida
	salida="$(timeout 600 "$GODOT" --headless --path juego "$@" 2>&1)"
	local codigo=$?
	echo "$salida" | grep -E "ERROR|FALLA|^  |RESULTADO" | head -200
	[ $codigo -eq 0 ] && ! grep -qE "SCRIPT ERROR|^ERROR" <<<"$salida"
}

CODIGO="$(find juego -name '*.gd' -not -path '*/.godot/*')"
paso "formato" gdformat --check $CODIGO
paso "estilo" gdlint $CODIGO
paso "arquitectura" python3 herramientas/revisar_arquitectura.py
paso "textos" python3 herramientas/revisar_textos.py
paso "modelos" python3 herramientas/revisar_modelos.py
paso "prueba de las pruebas" python3 herramientas/pruebas/probar_textos.py
paso "prueba de las pruebas" python3 herramientas/pruebas/probar_modelos.py
paso "importar y tipos" sin_errores --import
paso "pruebas" sin_errores --fixed-fps 60 res://pruebas/corredor.tscn

[ $mal -eq 0 ] && echo "TODO BIEN" || echo "HAY FALLAS"
exit $mal
