class_name MovimientoTrepar
extends Estado
## Subirse al borde que encontro el sensor. Dura poco y no se puede frenar a la mitad.

var _gato: Gato
var _inicio := Vector3.ZERO
var _fin := Vector3.ZERO
var _duracion := 1.0
var _tiempo := 0.0


func _init(gato: Gato) -> void:
	_gato = gato


func entrar() -> void:
	_inicio = _gato.global_position
	_fin = _gato.sensor.borde
	_tiempo = 0.0
	_duracion = CalculoMovimiento.duracion_trepar(_fin.y - _inicio.y, _gato.ajustes)
	var hacia := _fin - _inicio
	_gato.rumbo = atan2(hacia.x, hacia.z)
	_gato.rotation.y = _gato.rumbo


func salir() -> void:
	_gato.memoria_salto.gastar()


func paso(intencion: Intencion, delta: float) -> int:
	_tiempo += delta
	_gato.global_position = CalculoMovimiento.camino_trepar(_inicio, _fin, avance())
	if _tiempo < _duracion:
		_gato.velocity = Vector3.ZERO
		return SEGUIR
	# Sale con el envion que se esta pidiendo, para no clavarse arriba.
	_gato.velocity = CalculoMovimiento.velocidad_pedida(intencion.direccion, _gato.ajustes) * 0.6
	return Tipos.Movimiento.SUELO


func avance() -> float:
	return clampf(_tiempo / _duracion, 0.0, 1.0)
