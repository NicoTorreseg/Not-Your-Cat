class_name FuerzaUnas
extends RefCounted
## Cuanto aguantan las unas en una pared. Se mide en metros de subida; en el piso se recupera.

## Estar colgado sin moverse tambien cansa: metros por segundo.
const COLGADO := 0.45
const SEGUNDOS_PARA_RECUPERAR := 1.5
## Con menos que esto no llega a agarrarse.
const MINIMO := 0.4

var _metros: float
var _quedan: float


func _init(metros: float) -> void:
	_metros = metros
	_quedan = metros


func subir(metros: float, costo: float) -> void:
	_quedan = maxf(_quedan - metros * costo, 0.0)


func aguantar(delta: float, costo: float) -> void:
	subir(COLGADO * delta, costo)


func descansar(delta: float) -> void:
	_quedan = minf(_quedan + _metros / SEGUNDOS_PARA_RECUPERAR * delta, _metros)


func puede_agarrarse() -> bool:
	return _quedan > MINIMO


func quedan() -> bool:
	return _quedan > 0.0


## De 0 a 1.
func parte() -> float:
	return _quedan / _metros
