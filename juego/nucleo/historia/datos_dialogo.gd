class_name DatosDialogo
extends RefCounted
## Una conversacion: quien habla en cada frase. Lo que dice esta en datos/textos.csv, con la clave
## `dialogo.NOMBRE.1`, `dialogo.NOMBRE.2`...

var quienes: PackedStringArray
var frases: PackedStringArray
## Lo que pasa mientras se dice cada frase, separado por comas: "hana hace beso, gato hace beso".
## Una lista mas corta que las frases vale: al resto no le pasa nada.
var actos: PackedStringArray
## Cuanto se aleja la camara respecto de lo normal: en un balcon hay poco lugar.
var aire := 1.0


## La clave del nombre de quien habla.
static func nombre_de(quien: String) -> String:
	return "quien." + quien


static func desde(clave: String, lector: LectorDatos) -> DatosDialogo:
	var datos := DatosDialogo.new()
	datos.quienes = lector.textos("quienes")
	datos.actos = lector.textos_opcional("actos")
	datos.aire = lector.numero_opcional("aire", 0.3, 2.0, 1.0)
	for i in datos.quienes.size():
		datos.frases.append("dialogo.%s.%d" % [clave, i + 1])
	return datos


## Las ordenes para el Director que tocan con esa frase.
func ordenes(cual: int) -> Array[PackedStringArray]:
	var lista: Array[PackedStringArray] = []
	if cual < actos.size() and not actos[cual].is_empty():
		for orden in actos[cual].split(","):
			lista.append(orden.strip_edges().split(" "))
	return lista


## Si en esa frase los dos hacen algo juntos, se los muestra a los dos.
func es_de_los_dos(cual: int) -> bool:
	return ordenes(cual).size() > 1
