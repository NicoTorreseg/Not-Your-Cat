class_name Caminata
extends RefCounted
## Lleva un cuerpo hasta un lugar por el mapa de navegacion, esquivando paredes.

const LLEGO := 0.3
const PASOS_ENTRE_CALCULOS := 15
const GIRO := 7.0
const ACELERACION := 9.0
const GRAVEDAD := 14.0

var _cuerpo: CharacterBody3D
var _camino := PackedVector3Array()
var _siguiente := 0
var _espera := 0


func _init(cuerpo: CharacterBody3D) -> void:
	_cuerpo = cuerpo


## Avanza un paso y devuelve si ya esta ahi, o lo mas cerca que se puede.
func avanzar(destino: Vector3, velocidad: float, delta: float) -> bool:
	_espera -= 1
	if _espera <= 0 or _camino.is_empty():
		_calcular(destino)
	while _siguiente < _camino.size() and _plano(_camino[_siguiente]).length() < LLEGO:
		_siguiente += 1
	if _siguiente >= _camino.size():
		quedarse(delta)
		_camino.clear()
		return true
	var hacia := _plano(_camino[_siguiente]).normalized()
	mirar(hacia, delta)
	_mover(hacia * velocidad, delta)
	return false


func quedarse(delta: float) -> void:
	_mover(Vector3.ZERO, delta)


func mirar(hacia: Vector3, delta: float) -> void:
	_cuerpo.rotation.y = CalculoMovimiento.girar(_cuerpo.rotation.y, hacia, GIRO * delta)


func olvidar() -> void:
	_camino.clear()


func _calcular(destino: Vector3) -> void:
	_espera = PASOS_ENTRE_CALCULOS
	var mapa := _cuerpo.get_world_3d().navigation_map
	var desde := _cuerpo.global_position
	_camino = NavigationServer3D.map_get_path(mapa, desde, destino, true)
	_siguiente = 0


func _plano(lugar: Vector3) -> Vector3:
	var falta := lugar - _cuerpo.global_position
	return Vector3(falta.x, 0.0, falta.z)


func _mover(pedida: Vector3, delta: float) -> void:
	_cuerpo.velocity = CalculoMovimiento.acercar(_cuerpo.velocity, pedida, ACELERACION * delta)
	_cuerpo.velocity.y -= GRAVEDAD * delta
	_cuerpo.move_and_slide()
