class_name AnimoCansado
extends Estado
## Sin aire, o resignado. Mientras tanto se lo puede volver a molestar gratis.

const DURACION := 4.5

var _vecino: Vecino
var _tiempo := 0.0


func _init(vecino: Vecino) -> void:
	_vecino = vecino


func entrar() -> void:
	_tiempo = 0.0
	_vecino.paciencia.calmar(0.75)


func paso(_intencion: Intencion, delta: float) -> int:
	_tiempo += delta
	_vecino.caminata.quedarse(delta)
	return SEGUIR if _tiempo < DURACION else Tipos.Animo.TRANQUILO
