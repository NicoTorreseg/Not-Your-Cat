class_name EstadisticaCuadros
extends RefCounted
## Cuadros por segundo de los ultimos segundos: el promedio y los peores momentos.

const CUADROS := 180

var _duraciones := PackedFloat32Array()
var _proximo := 0


func anotar(delta: float) -> void:
	if _duraciones.size() < CUADROS:
		_duraciones.append(delta)
		return
	_duraciones[_proximo] = delta
	_proximo = (_proximo + 1) % CUADROS


func promedio() -> float:
	var total := 0.0
	for duracion in _duraciones:
		total += duracion
	return _duraciones.size() / total if total > 0.0 else 0.0


## Fluidez en el 5 % de los cuadros mas lentos: son los tirones que se notan.
func peor() -> float:
	if _duraciones.is_empty():
		return 0.0
	var orden := _duraciones.duplicate()
	orden.sort()
	var lento := orden[int((orden.size() - 1) * 0.95)]
	return 1.0 / lento if lento > 0.0 else 0.0


func vaciar() -> void:
	_duraciones.clear()
	_proximo = 0
