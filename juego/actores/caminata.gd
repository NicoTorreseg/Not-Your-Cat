class_name Caminata
extends RefCounted
## Lleva un cuerpo hasta un lugar por el mapa de navegacion. El mapa ya deja aire contra las
## paredes, asi que el cuerpo lo sigue sin chocar: un escalon o un borde no lo pueden trabar.

const LLEGO := 0.3
const JUSTO_AHI := 0.08
const PASOS_ENTRE_CALCULOS := 15
## Si el destino casi no se movio, sigue el camino que ya tenia: recalcular lo hace dudar.
const DESTINO_CAMBIO := 0.35
const GIRO := 7.0
const ACELERACION := 9.0
## Metros por segundo que sube o baja al pisar un desnivel.
const SUBIDA := 1.8
const ALTO_RODILLA := 0.6
const BAJO_LOS_PIES := 1.2
## Mas lejos que esto del mapa, alguien lo puso ahi: vuelve caminando y no de un salto.
const FUERA_DEL_MAPA := 0.5
## Si en este tiempo no avanza ni una parte de lo que quiere, ya llego lo mas cerca que puede.
const SEGUNDOS_SIN_AVANZAR := 0.5
const PARTE_QUE_ES_AVANZAR := 0.2
## Frenado justo antes de una esquina, primero va hasta la esquina misma.
const SEGUNDOS_PARA_RODEAR := 0.1
const EN_LA_ESQUINA := 0.01

var esquive: Esquive
## Con que rapidez cambia de velocidad. Quien tiene poca se pasa de largo en las curvas.
var agarre := ACELERACION
var _cuerpo: CharacterBody3D
var _camino := PackedVector3Array()
var _destino := Vector3.INF
var _siguiente := 0
var _espera := 0
var _sin_avanzar := 0.0
var _rodeando := false
var _rayo := PhysicsRayQueryParameters3D.new()


func _init(cuerpo: CharacterBody3D, nuevo_esquive: Esquive) -> void:
	_cuerpo = cuerpo
	esquive = nuevo_esquive
	_rayo.collision_mask = Tipos.Capa.MUNDO


## Avanza un paso y devuelve si ya esta ahi, o lo mas cerca que se puede.
func avanzar(destino: Vector3, velocidad: float, delta: float) -> bool:
	_espera -= 1
	if _camino.is_empty() or (_espera <= 0 and destino.distance_to(_destino) > DESTINO_CAMBIO):
		_calcular(destino)
	while _siguiente < _camino.size() and _paso_por(_siguiente):
		_siguiente += 1
	if _siguiente >= _camino.size() or _sin_avanzar > SEGUNDOS_SIN_AVANZAR:
		quedarse(delta)
		return true
	var falta := _plano(_proxima_meta())
	var paso := esquive.corregir(falta.limit_length(velocidad * delta) / delta, destino, delta)
	mirar(paso.normalized(), delta)
	_mover(paso, delta)
	var avanza := _cuerpo.velocity.length() > velocidad * PARTE_QUE_ES_AVANZAR
	_sin_avanzar = 0.0 if avanza else _sin_avanzar + delta
	return false


func quedarse(delta: float) -> void:
	olvidar()
	_mover(Vector3.ZERO, delta)


func mirar(hacia: Vector3, delta: float) -> void:
	_cuerpo.rotation.y = CalculoMovimiento.girar(_cuerpo.rotation.y, hacia, GIRO * delta)


func olvidar() -> void:
	_camino.clear()
	_sin_avanzar = 0.0
	_rodeando = false


func _calcular(destino: Vector3) -> void:
	if NavigationServer3D.map_get_iteration_id(_mapa()) == 0:
		return
	_espera = PASOS_ENTRE_CALCULOS
	_destino = destino
	_camino = NavigationServer3D.map_get_path(_mapa(), _cuerpo.global_position, destino, true)
	_siguiente = 0


func _proxima_meta() -> Vector3:
	_rodeando = (_rodeando or _sin_avanzar > SEGUNDOS_PARA_RODEAR) and _siguiente > 0
	if _rodeando and _plano(_camino[_siguiente - 1]).length() > EN_LA_ESQUINA:
		return _camino[_siguiente - 1]
	_rodeando = false
	return _camino[_siguiente]


## Una esquina se puede cortar solo si de ahi en mas el paso esta libre.
func _paso_por(cual: int) -> bool:
	var falta := _plano(_camino[cual]).length()
	if falta < JUSTO_AHI or cual == _camino.size() - 1:
		return falta < LLEGO
	if falta >= LLEGO:
		return false
	var hacia := _plano(_camino[cual + 1]).limit_length(LLEGO * 2.0)
	for parte: float in [0.35, 0.7, 1.0]:
		if _fuera_del_mapa(_cuerpo.global_position + hacia * parte).length() > 0.02:
			return false
	return true


## Cuanto se sale ese lugar del mapa, visto de arriba. Se busca a lo alto: en una escalera, el
## punto mas cercano a secas queda en el escalon de atras.
func _fuera_del_mapa(lugar: Vector3) -> Vector3:
	# En el primer paso de una zona el mapa todavia no esta armado.
	if NavigationServer3D.map_get_iteration_id(_mapa()) == 0:
		return Vector3.ZERO
	var alto := Vector3.UP * BAJO_LOS_PIES
	var cerca := NavigationServer3D.map_get_closest_point_to_segment(
		_mapa(), lugar + alto, lugar - alto
	)
	return Vector3(lugar.x - cerca.x, 0.0, lugar.z - cerca.z)


func _plano(lugar: Vector3) -> Vector3:
	var falta := lugar - _cuerpo.global_position
	return Vector3(falta.x, 0.0, falta.z)


func _mover(pedida: Vector3, delta: float) -> void:
	var antes := _cuerpo.global_position
	var velocidad := CalculoMovimiento.acercar(_cuerpo.velocity, pedida, agarre * delta)
	var lugar := antes + Vector3(velocidad.x, 0.0, velocidad.z) * delta
	lugar += esquive.separar(lugar)
	if lugar.is_equal_approx(antes) and _cuerpo.velocity.is_zero_approx():
		return
	var afuera := _fuera_del_mapa(lugar)
	if afuera.length() < FUERA_DEL_MAPA:
		lugar -= afuera
	lugar.y = move_toward(antes.y, _piso(lugar), SUBIDA * delta)
	_cuerpo.global_position = lugar
	_cuerpo.velocity = (lugar - antes) / delta


func _piso(lugar: Vector3) -> float:
	_rayo.from = lugar + Vector3.UP * ALTO_RODILLA
	_rayo.to = lugar + Vector3.DOWN * BAJO_LOS_PIES
	var toque := _cuerpo.get_world_3d().direct_space_state.intersect_ray(_rayo)
	return toque["position"].y if not toque.is_empty() else lugar.y


func _mapa() -> RID:
	return _cuerpo.get_world_3d().navigation_map
