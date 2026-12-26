class_name GuiaAmiga
extends GuiaGato
## Lleva a un gato de la historia. Es una guia que ademas espera al jugador si se queda atras, y
## que nunca se traba: si no avanza, da un salto largo, dibujado, hasta el lugar que sigue.

const PACIENCIA := 90
const AVANZA := 0.25
## Si quedo asi de abajo del proximo lugar, no va a llegar saltando.
const MUY_ABAJO := 1.45
const ESPERA_A := 7.0
const SIGUE_A := 4.5
const SEGUNDOS_POR_METRO := 0.17
const ARCO := 0.55

## A quien guia; si no hay nadie, no espera.
var _sigue: Node3D
var _esperando := false
var _mejor := INF
var _quieta := 0
var _salto_desde := Vector3.ZERO
var _salto_hasta := Vector3.ZERO
var _salto := -1.0


func guiar_a(quien: Node3D) -> void:
	_sigue = quien


func conducir(gato: Gato, camino: Array[Vector3]) -> void:
	super(gato, camino)
	_salto = -1.0
	_esperando = false
	_olvidar_avance()


func leer() -> Intencion:
	if llego() or _hay_que_esperar():
		return Intencion.crear(Vector3.ZERO)
	var cuantos := _camino.size()
	var intencion := super()
	if _camino.size() != cuantos:
		_olvidar_avance()
	elif _se_trabo():
		_salto_desde = _gato.global_position
		_salto_hasta = _camino[0]
		_salto = 0.0
	return intencion


## Mientras da el salto largo, el cuerpo lo mueve esto. Devuelve si lo movio.
func saltar_largo(delta: float) -> bool:
	if _salto < 0.0:
		return false
	var lejos := _salto_desde.distance_to(_salto_hasta)
	var dura := maxf(0.4, lejos * SEGUNDOS_POR_METRO)
	_salto = minf(_salto + delta / dura, 1.0)
	var antes := _gato.global_position
	var foto := FotoActor.new()
	foto.posicion = _salto_desde.lerp(_salto_hasta, _salto)
	foto.posicion.y += ARCO * 4.0 * _salto * (1.0 - _salto)
	foto.velocidad = (foto.posicion - antes) / delta
	var plano := _salto_hasta - _salto_desde
	foto.rumbo = atan2(plano.x, plano.z)
	var termina := _salto >= 1.0
	foto.movimiento = Tipos.Movimiento.SUELO if termina else Tipos.Movimiento.AIRE
	if termina:
		foto.velocidad = Vector3.ZERO
		_salto = -1.0
		_olvidar_avance()
	_gato.restaurar(foto)
	return true


## Solo se detiene en un lugar firme, nunca en el medio de un salto.
func _hay_que_esperar() -> bool:
	if _sigue == null or _gato.movimiento_actual() != Tipos.Movimiento.SUELO:
		return false
	var lejos := _sigue.global_position.distance_to(_gato.global_position)
	var va_atras := _sigue.global_position.distance_to(_camino[0]) > lejos * 0.8
	_esperando = va_atras and lejos > (SIGUE_A if _esperando else ESPERA_A)
	return _esperando


func _se_trabo() -> bool:
	var falta := _camino[0] - _gato.global_position
	if falta.length() < _mejor - AVANZA:
		_mejor = falta.length()
		_quieta = 0
	_quieta += 1
	var firme := _gato.movimiento_actual() == Tipos.Movimiento.SUELO
	return firme and (_quieta > PACIENCIA or falta.y > MUY_ABAJO)


func _olvidar_avance() -> void:
	_mejor = INF
	_quieta = 0
