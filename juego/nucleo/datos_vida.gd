class_name DatosVida
extends RefCounted
## Una de las nueve vidas: que gato sos, donde y con quien. Sale de datos/vidas.json.
## Cambiar de vida al dormir es cargar otra de estas.

var nombre: String
var zona: String
## Que se oye de fondo: un archivo de sonidos/.
var ambiente := "mar"
var pelaje: String
## Vacia mientras la vida no ensene nada todavia.
var habilidad: String
## Como se mueve su gato: un bloque de datos/movimiento.json.
var movimiento := "gato"
var vecinos: PackedStringArray
var travesuras: PackedStringArray
var suenos: PackedStringArray
## Como empieza: que vecino lo corre, que se robo y que dice el cartel.
var persigue: String
var robado: StringName
var comienzo: PackedStringArray
## La vida que sigue despues del ultimo sueno; vacia si todavia no hay otra.
var despierta_en: String


static func desde(lector: LectorDatos) -> DatosVida:
	var vida := DatosVida.new()
	vida.nombre = lector.texto("nombre")
	vida.zona = lector.texto("zona")
	vida.ambiente = lector.texto("ambiente")
	vida.pelaje = lector.texto("pelaje")
	vida.habilidad = lector.texto_opcional("habilidad", "")
	vida.vecinos = lector.textos("vecinos")
	vida.travesuras = lector.textos("travesuras")
	vida.movimiento = lector.texto("movimiento")
	vida.suenos = lector.textos("suenos")
	vida.persigue = lector.texto("persigue")
	vida.robado = StringName(lector.texto("robado"))
	vida.comienzo = lector.textos("comienzo")
	vida.despierta_en = lector.texto_opcional("despierta_en", "")
	return vida
