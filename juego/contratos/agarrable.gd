class_name Agarrable
extends Node
## Componente de lo que un gato se puede llevar en la boca.

signal tomado(quien: int)
signal movido(lugar: Transform3D)
signal soltado(envion: Vector3)

## Identifica al objeto en la foto del gato que lo lleva.
var numero := 0
var nombre := &""
## 0 si nadie lo tiene.
var portador := 0
## Quien lo tuvo por ultima vez, y si va por el aire porque lo tiro.
var ultimo := 0
var en_vuelo := false


static func de(cosa: Node) -> Agarrable:
	for hijo in cosa.get_children():
		if hijo is Agarrable:
			return hijo
	return null


func libre() -> bool:
	return portador == 0


func tomar(quien: int) -> void:
	portador = quien
	ultimo = quien
	en_vuelo = false
	tomado.emit(quien)


func llevar(lugar: Transform3D) -> void:
	movido.emit(lugar)


func soltar(envion: Vector3) -> void:
	soltado.emit(envion)
	portador = 0


func tirar(envion: Vector3) -> void:
	soltar(envion)
	en_vuelo = true
