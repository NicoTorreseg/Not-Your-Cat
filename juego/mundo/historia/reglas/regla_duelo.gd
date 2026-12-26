class_name ReglaDuelo
extends ReglaPaso
## Cada trampa sirve una sola vez, y solo si el rival esta justo ahi cuando se la activa.

const ABAJO := 2.5
const MAREADO := 4.0

var _respiro := 0.0


func cumplio(momento: Momento) -> bool:
	_respiro -= Momento.PASO
	if momento.gato.accion != Tipos.Accion.ZARPAZO or _respiro > 0.0:
		return false
	var rival := momento.foto_de(paso.quienes[0]).posicion
	for nombre in _sirven():
		if not cerca(nombre, momento.gato.posicion):
			continue
		var falta := (rival - lugar("Bajo" + nombre)) * Vector3(1, 0, 1)
		if falta.length() < ABAJO:
			_respiro = MAREADO
			estado.marcar(nombre)
			pedir("abre " + nombre)
			pedir("%s choca" % paso.quienes[0])
	return estado.marcados.size() >= paso.veces


func reiniciar() -> void:
	_respiro = 0.0


func metas(_gato: FotoActor) -> Array[Vector3]:
	var puntos: Array[Vector3] = []
	for nombre in _sirven():
		puntos.append(lugar(nombre))
	return puntos


func cuenta() -> Vector2i:
	return Vector2i(estado.marcados.size(), paso.veces)


func _sirven() -> PackedStringArray:
	var quedan := PackedStringArray()
	for nombre in paso.lugares:
		if not nombre in estado.marcados:
			quedan.append(nombre)
	return quedan
