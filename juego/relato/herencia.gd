class_name Herencia
extends RefCounted
## Lo que pasa de una vida a la otra: el regalo que eligio para Hana aparece puesto, y las prendas
## encontradas siguen en el vestidor.

const PRENDA_DE: Dictionary[String, String] = {
	"flor": "corona", "sonajero": "cascabel", "pescado": "pescadito"
}


static func dejar(vivida: Progreso, sigue: String, ruta := Guardado.RUTA) -> void:
	var nueva := Guardado.cargar(sigue, ruta)
	for prenda in vivida.hallazgos:
		nueva.hallar(prenda)
	var regalo: String = PRENDA_DE.get(vivida.historia.elecciones.get("regalo", ""), "")
	if not regalo.is_empty():
		nueva.hallar(regalo)
		nueva.accesorio = regalo
	Guardado.guardar(sigue, nueva, ruta)
