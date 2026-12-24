class_name BusHechos
extends RefCounted
## El cartero de una zona: quien avisa no sabe quien escucha. Uno por zona, no global.

signal publicado(hecho: Hecho)

const RECUERDA := 60

## Los ultimos hechos, para ver que paso y en que orden.
var recientes: Array[Hecho] = []


func publicar(hecho: Hecho) -> void:
	recientes.append(hecho)
	if recientes.size() > RECUERDA:
		recientes.pop_front()
	publicado.emit(hecho)
