class_name AnimoEnojado
extends Estado
## El gesto de furia antes de correr. Es el aviso para que el jugador escape.

const DURACION := 0.95
const DURACION_SIN_PERSEGUIR := 3.2

var _vecino: Vecino
var _tiempo := 0.0


func _init(vecino: Vecino) -> void:
	_vecino = vecino


func entrar() -> void:
	_tiempo = 0.0


func paso(_intencion: Intencion, delta: float) -> int:
	_tiempo += delta
	_vecino.caminata.quedarse(delta)
	var falta := _vecino.culpable.global_position - _vecino.global_position
	_vecino.caminata.mirar(Vector3(falta.x, 0.0, falta.z), delta)
	if not _vecino.datos.persigue:
		return SEGUIR if _tiempo < DURACION_SIN_PERSEGUIR else Tipos.Animo.CANSADO
	return SEGUIR if _tiempo < DURACION else Tipos.Animo.PERSIGUIENDO
