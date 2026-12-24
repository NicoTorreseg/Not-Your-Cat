class_name AnimoCurioso
extends Estado
## Noto algo raro: se da vuelta, va a mirar y, si encuentra al gato y ya no aguanta, se enoja.

const SORPRESA := 0.6
const MIRANDO := 2.6
const DISTANCIA := 1.1
const TOPE := 12.0

var _vecino: Vecino
var _tiempo := 0.0
var _mirando := 0.0


func _init(vecino: Vecino) -> void:
	_vecino = vecino


func entrar() -> void:
	_tiempo = 0.0
	_mirando = 0.0
	_vecino.caminata.olvidar()


func paso(_intencion: Intencion, delta: float) -> int:
	_tiempo += delta
	if _vecino.paciencia.se_enojo() and _vecino.sentidos.ve(_vecino.culpable):
		return Tipos.Animo.ENOJADO
	var falta := _vecino.sospecha - _vecino.global_position
	falta.y = 0.0
	if _tiempo < SORPRESA:
		_vecino.caminata.mirar(falta, delta)
		_vecino.caminata.quedarse(delta)
		return SEGUIR
	var llego := falta.length() < DISTANCIA
	if not llego and _tiempo < TOPE:
		var paso_vivo := _vecino.datos.velocidad * 1.35
		llego = _vecino.caminata.avanzar(_vecino.sospecha, paso_vivo, delta)
	if not llego and _tiempo < TOPE:
		return SEGUIR
	_vecino.caminata.quedarse(delta)
	_mirando += delta
	# Mira para los costados.
	_vecino.caminata.mirar(falta.rotated(Vector3.UP, sin(_mirando * 2.4) * 1.1), delta * 0.5)
	return SEGUIR if _mirando < MIRANDO else Tipos.Animo.TRANQUILO
