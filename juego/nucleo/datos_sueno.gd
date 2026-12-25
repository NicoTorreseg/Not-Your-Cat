class_name DatosSueno
extends RefCounted
## Un pedazo de la historia. Sale de datos/suenos.json, en el orden en que se suenan.

var titulo: String
## Fama que hace falta para que aparezca.
var fama: int
var escenario: String
var pelaje: String
var lineas: PackedStringArray
## Quien acompana al gato, si viene alguien: donde esta, para donde mira y si se va caminando.
var quien: String
var lugar := Vector3.ZERO
var rumbo := 0.0
var pasea := false


static func desde(clave: String, lector: LectorDatos) -> DatosSueno:
	var datos := DatosSueno.new()
	datos.titulo = "sueno.%s.titulo" % clave
	datos.fama = roundi(lector.numero("fama", 0, 10000))
	datos.escenario = lector.texto("escenario")
	datos.pelaje = lector.texto("pelaje")
	for i in roundi(lector.numero("lineas", 1, 12)):
		datos.lineas.append("sueno.%s.%d" % [clave, i + 1])
	datos.quien = lector.texto_opcional("quien", "")
	if not datos.quien.is_empty():
		datos.lugar.x = lector.numero("x", -5.0, 5.0)
		datos.lugar.z = lector.numero("z", -5.0, 5.0)
		datos.rumbo = deg_to_rad(lector.numero_opcional("rumbo", -360.0, 360.0, 0.0))
		datos.pasea = lector.numero_opcional("pasea", 0.0, 1.0, 0.0) > 0.0
	return datos


## El sueno que toca ahora, o null si todavia falta fama o ya se vieron todos.
static func siguiente(suenos: Array[DatosSueno], progreso: Progreso) -> DatosSueno:
	if progreso.suenos >= suenos.size():
		return null
	var proximo := suenos[progreso.suenos]
	return proximo if progreso.fama >= proximo.fama else null
