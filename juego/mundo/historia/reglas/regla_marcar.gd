class_name ReglaMarcar
extends ReglaPaso
## Varios lugares con las unas, en el orden que quiera.


func cumplio(momento: Momento) -> bool:
	if momento.gato.accion == Tipos.Accion.ZARPAZO:
		for nombre in _faltan():
			if cerca(nombre, momento.gato.posicion):
				estado.marcar(nombre)
	return _faltan().is_empty()


func metas(_gato: FotoActor) -> Array[Vector3]:
	var puntos: Array[Vector3] = []
	for nombre in _faltan():
		puntos.append(lugar(nombre))
	return puntos


func cuenta() -> Vector2i:
	return Vector2i(estado.marcados.size(), paso.lugares.size())


func _faltan() -> PackedStringArray:
	var faltan := PackedStringArray()
	for nombre in paso.lugares:
		if not nombre in estado.marcados:
			faltan.append(nombre)
	return faltan
