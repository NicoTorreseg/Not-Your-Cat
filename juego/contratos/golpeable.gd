class_name Golpeable
extends Node
## Componente de lo que reacciona a un zarpazo o a un empujon.

signal golpeado(empuje: Vector3, quien: int)


static func de(cosa: Node) -> Golpeable:
	for hijo in cosa.get_children():
		if hijo is Golpeable:
			return hijo
	return null


func golpear(empuje: Vector3, quien: int) -> void:
	golpeado.emit(empuje, quien)
