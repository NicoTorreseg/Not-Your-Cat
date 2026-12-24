class_name ReglaCalidad
extends RefCounted
## Decide la calidad segun la fluidez medida. Baja rapido, sube con cuidado y nunca vuelve
## a un nivel que ya no aguanto, para no quedar yendo y viniendo.

const FPS_MINIMO := 28.0
const FPS_SOBRADO := 57.0
const MALAS_PARA_BAJAR := 2
const BUENAS_PARA_SUBIR := 5

var _malas := 0
var _buenas := 0
var _techo := Tipos.Calidad.ALTA


## Recibe el promedio de una medicion de varios segundos y devuelve el nivel que conviene.
func revisar(actual: Tipos.Calidad, fps: float) -> Tipos.Calidad:
	_malas = _malas + 1 if fps < FPS_MINIMO else 0
	_buenas = _buenas + 1 if fps > FPS_SOBRADO else 0
	if _malas >= MALAS_PARA_BAJAR and actual > Tipos.Calidad.BAJA:
		_malas = 0
		_techo = (actual - 1) as Tipos.Calidad
		return _techo
	if _buenas >= BUENAS_PARA_SUBIR and actual < _techo:
		_buenas = 0
		return (actual + 1) as Tipos.Calidad
	return actual
