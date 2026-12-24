class_name Transporte
extends RefCounted
## Contrato: como viajan los mensajes. Hoy por wifi; por internet sera otra clase con esto
## mismo, sin tocar el juego.

signal entro(quien: int)
signal salio(quien: int)
signal llego(quien: int, datos: PackedByteArray)

const ANFITRION := 1
const TODOS := 0


func es_anfitrion() -> bool:
	return true


## Recibe lo pendiente. Se llama una vez por paso.
func actualizar() -> void:
	pass


## Seguro: llega siempre y en orden. Si no, es mas rapido pero se puede perder.
func enviar(_a_quien: int, _datos: PackedByteArray, _seguro: bool) -> void:
	pass


func cerrar() -> void:
	pass
