class_name AnimoEncarinado
extends Estado
## Se le paso todo. Mira al gato con carino y le vuelve la paciencia entera.

const DURACION := 4.0

var _vecino: Vecino
var _tiempo := 0.0


func _init(vecino: Vecino) -> void:
	_vecino = vecino


func entrar() -> void:
	_tiempo = 0.0
	_vecino.paciencia.calmar(1.0)


func paso(_intencion: Intencion, delta: float) -> int:
	_tiempo += delta
	_vecino.caminata.quedarse(delta)
	var falta := _vecino.culpable.global_position - _vecino.global_position
	_vecino.caminata.mirar(Vector3(falta.x, 0.0, falta.z), delta)
	return SEGUIR if _tiempo < DURACION else Tipos.Animo.TRANQUILO
