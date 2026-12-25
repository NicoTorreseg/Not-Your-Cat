class_name DatosMision
extends RefCounted
## Una parte de la historia: una lista de pasos. Una mision nueva son datos, no codigo.

var nombre: String
var vida: String
var pasos: Array[DatosPaso] = []


static func desde(clave: String, lector: LectorDatos) -> DatosMision:
	var mision := DatosMision.new()
	mision.nombre = "mision.%s" % clave
	mision.vida = lector.texto("vida")
	for bloque in lector.bloques("pasos"):
		mision.pasos.append(DatosPaso.crear(clave, bloque))
		lector.errores.append_array(bloque.errores)
	return mision
