class_name ReglaTraer
extends ReglaPaso
## Llevar algo en la boca hasta un lugar. Si vale mas de una cosa, queda anotado cual fue.


func cumplio(momento: Momento) -> bool:
	var cual := que_lleva(momento.gato)
	if cual.is_empty() or not cerca(paso.lugares[0], momento.gato.posicion):
		return false
	if not paso.elige.is_empty():
		estado.elecciones[paso.elige] = cual
	return true


## Primero donde esta la cosa, y con ella en la boca, adonde llevarla.
func metas(gato: FotoActor) -> Array[Vector3]:
	if not que_lleva(gato).is_empty():
		return super(gato)
	var puntos: Array[Vector3] = []
	for nombre in paso.objetos:
		var cosa := zona.objeto_cerca(StringName(estado.completar(nombre)), gato.posicion)
		if cosa != null:
			puntos.append(cosa.global_position)
	return puntos


func que_lleva(gato: FotoActor) -> String:
	var cosa := zona.objeto_numero(gato.carga)
	if cosa == null:
		return ""
	for nombre in paso.objetos:
		if estado.completar(nombre) == String(cosa.nombre):
			return String(cosa.nombre)
	return ""
