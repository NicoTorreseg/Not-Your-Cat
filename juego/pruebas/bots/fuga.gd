class_name Fuga
extends FuenteIntencion
## Como se escapa un jugador habil en el pueblo pesquero: elige el lugar alto que le queda mejor
## segun por donde vienen los perros, corre a toda velocidad hasta la subida y salta.

## Lugares donde lo encuentran.
const SALIDAS: Array[Vector3] = [
	Vector3(0, 0.1, -1.5),
	Vector3(-6, 0.1, 3),
	Vector3(5, 0.1, 2),
	Vector3(1, 0.1, 5),
	Vector3(8, 0.1, -2),
]
## Subidas del pueblo: el primer lugar esta en el piso y los demas son saltos.
const SUBIDAS: Array[Array] = [
	[Vector3(-2.6, 0, 5.5), Vector3(-2.6, 0.6, 6.4), Vector3(-2.55, 1.15, 7.15)],
	[Vector3(3.2, 0, 6.1), Vector3(3.2, 0.7, 7.0), Vector3(3.5, 1.23, 8.3)],
]
const PASO_POR := 0.4

var _gato: Gato
var _camino: Array[Vector3] = []
var _saltos: Array[Vector3] = []
var _bot: Bot


func _init(gato: Gato) -> void:
	_gato = gato
	gato.fuente = self


## Elige por donde trepar. Un camino que pasa cerca de un perro cuesta mas.
func elegir_subida(perros: Array[Perro]) -> void:
	var mejor := INF
	for subida in SUBIDAS:
		var camino := _camino_a(subida[0])
		var costo := _gato.global_position.distance_to(subida[0])
		for perro in perros:
			costo += maxf(3.0 - _cerca(camino, perro.global_position), 0.0) * 4.0
		if costo < mejor:
			mejor = costo
			_camino = camino
			_saltos.assign(subida.slice(1))


## Corre por el piso hasta ahi, rodeando lo que haya.
func ir_a(lugar: Vector3) -> void:
	_camino = _camino_a(lugar)


func llego() -> bool:
	return _camino.is_empty() and _saltos.is_empty()


func leer() -> Intencion:
	if _bot != null:
		return _bot.leer()
	while not _camino.is_empty() and _falta(_camino[0]).length() < PASO_POR:
		_camino.pop_front()
	if not _camino.is_empty():
		return Intencion.crear(_falta(_camino[0]).normalized(), 0)
	if _saltos.is_empty():
		return Intencion.new()
	_bot = Bot.habil(_gato, _saltos)
	_gato.fuente = self
	return _bot.leer()


func _falta(lugar: Vector3) -> Vector3:
	var falta := lugar - _gato.global_position
	return Vector3(falta.x, 0.0, falta.z)


func _camino_a(lugar: Vector3) -> Array[Vector3]:
	var lista: Array[Vector3] = []
	var mapa := _gato.get_world_3d().navigation_map
	lista.assign(NavigationServer3D.map_get_path(mapa, _gato.global_position, lugar, true))
	return lista


func _cerca(camino: Array[Vector3], lugar: Vector3) -> float:
	var menor := INF
	for punto in camino:
		menor = minf(menor, punto.distance_to(lugar))
	return menor
