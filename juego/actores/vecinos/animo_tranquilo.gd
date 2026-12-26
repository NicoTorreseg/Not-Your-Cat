class_name AnimoTranquilo
extends Estado
## Hace su rutina: va de un lugar a otro y se queda trabajando un rato en cada uno.

const SEGUNDOS_TRABAJANDO := 5.0

var _vecino: Vecino
var _proximo := 0
var _trabajando := 0.0
var _hacia := Vector3.BACK


func _init(vecino: Vecino) -> void:
	_vecino = vecino


func entrar() -> void:
	_vecino.caminata.olvidar()


func paso(_intencion: Intencion, delta: float) -> int:
	if _trabajando > 0.0 or _vecino.rutina.is_empty():
		_trabajando -= delta
		_vecino.caminata.quedarse(delta)
		_vecino.caminata.mirar(_hacia, delta)
		return SEGUIR
	if _vecino.rutina.size() == 1:
		# La historia lo puso ahi: no camina, solo mira para donde le dicen.
		_vecino.caminata.quedarse(delta)
		_vecino.caminata.mirar(_vecino.rutina[0].basis.z, delta)
		return SEGUIR
	var destino := _vecino.rutina[_proximo].origin
	if _vecino.caminata.avanzar(destino, _vecino.datos.velocidad, delta):
		_trabajando = SEGUNDOS_TRABAJANDO
		_hacia = _vecino.rutina[_proximo].basis.z
		_proximo = (_proximo + 1) % _vecino.rutina.size()
	return SEGUIR
