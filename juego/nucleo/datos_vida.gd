class_name DatosVida
extends RefCounted
## Una de las nueve vidas: que gato sos, donde y con quien. Sale de datos/vidas.json.
## Cambiar de vida al dormir es cargar otra de estas.

var nombre: String
var zona: String
var pelaje: String
## Vacia mientras la vida no ensene nada todavia.
var habilidad: String
var vecinos: PackedStringArray
var travesuras: PackedStringArray


static func desde(lector: LectorDatos) -> DatosVida:
	var vida := DatosVida.new()
	vida.nombre = lector.texto("nombre")
	vida.zona = lector.texto("zona")
	vida.pelaje = lector.texto("pelaje")
	vida.habilidad = lector.texto_opcional("habilidad", "")
	vida.vecinos = lector.textos("vecinos")
	vida.travesuras = lector.textos("travesuras")
	return vida
