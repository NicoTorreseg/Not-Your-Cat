class_name ReglaLlegar
extends ReglaPaso


func cumplio(momento: Momento) -> bool:
	return momento.pisa() and cerca(paso.lugares[0], momento.gato.posicion)
