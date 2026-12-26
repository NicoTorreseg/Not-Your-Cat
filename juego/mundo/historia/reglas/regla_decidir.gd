class_name ReglaDecidir
extends ReglaPaso
## Se elige haciendo: si se acuesta ahi es una cosa, si se va es la otra.

const QUEDARSE := "amigo"
const IRSE := "corrio"


func cumplio(momento: Momento) -> bool:
	for sueno in momento.hizo(Hecho.Tipo.DURMIO):
		if cerca(paso.lugares[0], sueno.donde):
			estado.elecciones[paso.elige] = QUEDARSE
			return true
	if momento.gato.posicion.distance_to(lugar(paso.lugares[0])) > paso.radio * 3.0:
		estado.elecciones[paso.elige] = IRSE
		return true
	return false
