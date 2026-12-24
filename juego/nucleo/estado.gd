class_name Estado
extends RefCounted
## Contrato de un estado. `paso` devuelve a que estado ir, o SEGUIR.

const SEGUIR := -1


func entrar() -> void:
	pass


func salir() -> void:
	pass


func paso(_intencion: Intencion, _delta: float) -> int:
	return SEGUIR


## Cuanto lleva, de 0 a 1. Solo tiene sentido en los estados que terminan solos.
func avance() -> float:
	return 0.0
