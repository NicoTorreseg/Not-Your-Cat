class_name Prediccion
extends RefCounted
## El gato propio se mueve al instante en la pantalla del invitado. Esto compara donde se lo
## dibujo con donde lo puso el anfitrion y dice cuanto corregir, de a poco para que no se note.

const GUARDA := 180
const PAREJO := 0.015
const SALTO := 1.2
const PARTE := 0.2

var _lugares: Dictionary[int, Vector3] = {}


func anotar(paso: int, lugar: Vector3) -> void:
	_lugares[paso] = lugar
	_lugares.erase(paso - GUARDA)


## `paso`: el ultimo control propio que el anfitrion ya uso para calcular ese lugar.
func correccion(paso: int, lugar_anfitrion: Vector3) -> Vector3:
	if not _lugares.has(paso):
		return Vector3.ZERO
	var error := lugar_anfitrion - _lugares[paso]
	if error.length() < PAREJO:
		return Vector3.ZERO
	var ajuste := error * PARTE
	# Lo ya anotado tambien se corre: si no, el mismo error se corregiria varias veces.
	for anotado: int in _lugares:
		_lugares[anotado] += ajuste
	return ajuste


## Se separaron tanto que conviene copiar al anfitrion y listo.
func esta_perdido(paso: int, lugar_anfitrion: Vector3) -> bool:
	return _lugares.has(paso) and _lugares[paso].distance_to(lugar_anfitrion) > SALTO


func olvidar() -> void:
	_lugares.clear()
