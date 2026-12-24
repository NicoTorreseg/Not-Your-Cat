class_name MaquinaEstados
extends RefCounted
## Un estado activo por vez. La usan el movimiento, los gestos y mas adelante los vecinos.

var actual := Estado.SEGUIR
var _estados: Dictionary[int, Estado] = {}


func agregar(clave: int, estado: Estado) -> void:
	_estados[clave] = estado


func ir_a(clave: int) -> void:
	assert(_estados.has(clave), "No existe el estado %d" % clave)
	if _estados.has(actual):
		_estados[actual].salir()
	actual = clave
	_estados[actual].entrar()


func paso(intencion: Intencion, delta: float) -> void:
	var siguiente := _estados[actual].paso(intencion, delta)
	if siguiente != Estado.SEGUIR:
		ir_a(siguiente)


func avance() -> float:
	return _estados[actual].avance()
