class_name ReglaRecorrer
extends ReglaPaso
## Una carrera por varios lugares en orden. Si hay un rival, se anota quien llego primero; se
## termina igual.

const LLEGO := 1.4

var _rival_llego := false


func cumplio(momento: Momento) -> bool:
	if not paso.quienes.is_empty():
		var rival := momento.foto_de(paso.quienes[0])
		if rival.posicion.distance_to(lugar(paso.lugares[-1])) < LLEGO:
			_rival_llego = true
	if momento.pisa() and cerca(paso.lugares[estado.marcados.size()], momento.gato.posicion):
		estado.marcar(paso.lugares[estado.marcados.size()])
	if estado.marcados.size() < paso.lugares.size():
		return false
	if not paso.elige.is_empty():
		estado.elecciones[paso.elige] = "perdio" if _rival_llego else "gano"
	return true


func metas(_gato: FotoActor) -> Array[Vector3]:
	var puntos: Array[Vector3] = [lugar(paso.lugares[estado.marcados.size()])]
	return puntos


func cuenta() -> Vector2i:
	return Vector2i(estado.marcados.size(), paso.lugares.size())
