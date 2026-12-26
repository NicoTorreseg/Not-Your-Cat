class_name DatosMision
extends RefCounted
## Una parte de la historia: una lista de pasos. Una mision nueva son datos, no codigo.

var clave: String
var nombre: String
var vida: String
var pasos: Array[DatosPaso] = []
## Cuales pueden venir despues. Sigue la primera que falte o, si `elige`, la que quiera el jugador.
## Vacio: es la ultima.
var sigue: PackedStringArray
var elige := false
## Donde empieza, cuando es una de las que se eligen.
var comienza := ""
## Lo que queda cambiado para siempre: "tic tregua".
var despues: Array[PackedStringArray] = []


static func desde(nueva_clave: String, lector: LectorDatos) -> DatosMision:
	var mision := DatosMision.new()
	mision.clave = nueva_clave
	mision.nombre = "mision.%s" % nueva_clave
	mision.vida = lector.texto("vida")
	mision.sigue = lector.textos_opcional("sigue")
	mision.elige = lector.texto_opcional("elige", "") == "jugador"
	mision.comienza = lector.texto_opcional("comienza", "")
	for orden in lector.textos_opcional("despues"):
		mision.despues.append(orden.split(" "))
	for bloque in lector.bloques("pasos"):
		mision.pasos.append(DatosPaso.crear(nueva_clave, bloque))
		lector.errores.append_array(bloque.errores)
	return mision
