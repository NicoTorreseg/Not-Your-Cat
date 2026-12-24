class_name FuenteRed
extends FuenteIntencion
## Los controles de un jugador que esta en otro celular, en orden y sin repetir.

const ESPERA_MAXIMA := 8

## El ultimo control propio de ese jugador que ya se uso.
var ultimo_usado := 0
var _pendientes: Dictionary[int, Intencion] = {}
var _anterior := Intencion.new()


func recibir(controles: Dictionary[int, Intencion]) -> void:
	for paso in controles:
		if paso > ultimo_usado:
			_pendientes[paso] = controles[paso]


## Si un control no llego a tiempo se sigue en la misma direccion, sin repetir los toques.
func leer() -> Intencion:
	if _pendientes.is_empty():
		return Intencion.crear(_anterior.direccion)
	var pasos := _pendientes.keys()
	pasos.sort()
	var elegido: int = pasos[0]
	# Con mucho atraso se saltean los que no traen ningun toque.
	while _pendientes.size() > ESPERA_MAXIMA and not _pendientes[elegido].tiene_toques():
		_pendientes.erase(elegido)
		pasos.pop_front()
		elegido = pasos[0]
	_anterior = _pendientes[elegido]
	_pendientes.erase(elegido)
	ultimo_usado = elegido
	return _anterior
