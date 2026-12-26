class_name ReglaDar
extends ReglaTraer
## Lo solto, y quedo cerca de quien lo esperaba.


func cumplio(momento: Momento) -> bool:
	if not que_lleva(momento.gato).is_empty():
		return false
	var aca := lugar(paso.lugares[0])
	for nombre in paso.objetos:
		var cosa := zona.objeto_cerca(StringName(estado.completar(nombre)), aca)
		if cosa != null and cosa.global_position.distance_to(aca) < paso.radio:
			return true
	return false


func puede_dar(gato: FotoActor) -> bool:
	return not que_lleva(gato).is_empty() and cerca(paso.lugares[0], gato.posicion)
