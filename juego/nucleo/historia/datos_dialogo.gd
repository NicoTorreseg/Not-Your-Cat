class_name DatosDialogo
extends RefCounted
## Una conversacion: quien habla en cada frase. Lo que dice esta en datos/textos.csv, con la clave
## `dialogo.NOMBRE.1`, `dialogo.NOMBRE.2`...

var quienes: PackedStringArray
var frases: PackedStringArray


## La clave del nombre de quien habla.
static func nombre_de(quien: String) -> String:
	return "quien." + quien


static func desde(clave: String, lector: LectorDatos) -> DatosDialogo:
	var datos := DatosDialogo.new()
	datos.quienes = lector.textos("quienes")
	for i in datos.quienes.size():
		datos.frases.append("dialogo.%s.%d" % [clave, i + 1])
	return datos
