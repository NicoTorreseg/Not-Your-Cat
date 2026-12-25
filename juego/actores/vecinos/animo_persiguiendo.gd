class_name AnimoPersiguiendo
extends Estado
## Corre al culpable hasta atraparlo, perderlo de vista, no poder subir o quedarse sin aire.

const PERDIDO := 2.2
const SIN_ALCANZAR := 3.0
const ALTURA_IMPOSIBLE := 1.2

var _vecino: Vecino
var _aire := 0.0
var _sin_verlo := 0.0
var _arriba := 0.0


func _init(vecino: Vecino) -> void:
	_vecino = vecino


func entrar() -> void:
	_aire = _vecino.datos.aguante
	_sin_verlo = 0.0
	_arriba = 0.0
	_vecino.caminata.olvidar()
	_vecino.caminata.esquive.menos_a = _vecino.culpable


func salir() -> void:
	_vecino.caminata.esquive.menos_a = null


func paso(_intencion: Intencion, delta: float) -> int:
	var gato := _vecino.culpable
	if _vecino.alcanza(gato) and _vecino.sentidos.ve(gato):
		_vecino.atrapar(gato)
		return Tipos.Animo.CANSADO
	_aire -= delta
	_mirar_al_gato(gato, delta)
	if _aire <= 0.0 or _arriba > SIN_ALCANZAR:
		return Tipos.Animo.CANSADO
	if _sin_verlo > PERDIDO:
		return Tipos.Animo.CURIOSO
	var velocidad := _vecino.datos.velocidad_correr
	if _vecino.caminata.avanzar(_vecino.sospecha, velocidad, delta):
		var falta := _vecino.sospecha - _vecino.global_position
		_vecino.caminata.mirar(Vector3(falta.x, 0.0, falta.z), delta)
	return SEGUIR


func _mirar_al_gato(gato: Gato, delta: float) -> void:
	if not _vecino.sentidos.ve(gato):
		_sin_verlo += delta
		return
	_sin_verlo = 0.0
	_vecino.sospecha = gato.global_position
	var inalcanzable := gato.global_position.y - _vecino.global_position.y > ALTURA_IMPOSIBLE
	_arriba = _arriba + delta if inalcanzable else 0.0
