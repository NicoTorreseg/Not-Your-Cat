class_name DatosSueno
extends RefCounted
## Un pedazo de la historia. Sale de datos/suenos.json, en el orden en que se suenan.

var titulo: String
## Fama que hace falta para que aparezca.
var fama: int
var escenario: String
var pelaje: String
var lineas: PackedStringArray


static func desde(lector: LectorDatos) -> DatosSueno:
	var datos := DatosSueno.new()
	datos.titulo = lector.texto("titulo")
	datos.fama = roundi(lector.numero("fama", 0, 10000))
	datos.escenario = lector.texto("escenario")
	datos.pelaje = lector.texto("pelaje")
	datos.lineas = lector.textos("lineas")
	return datos


## El sueno que toca ahora, o null si todavia falta fama o ya se vieron todos.
static func siguiente(suenos: Array[DatosSueno], progreso: Progreso) -> DatosSueno:
	if progreso.suenos >= suenos.size():
		return null
	var proximo := suenos[progreso.suenos]
	return proximo if progreso.fama >= proximo.fama else null
