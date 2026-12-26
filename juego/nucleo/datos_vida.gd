class_name DatosVida
extends RefCounted
## Una de las nueve vidas: que gato sos, donde y con quien. Sale de datos/vidas.json.
## Cambiar de vida al dormir es cargar otra de estas.

var nombre: String
var zona: String
## Que se oye de fondo: un archivo de sonidos/.
var ambiente := "mar"
var pelaje: String
## Como se mueve su gato: un bloque de datos/movimiento.json.
var movimiento := "gato"
var vecinos: PackedStringArray
## Que perros hay y por donde pasea cada uno.
var rondas: Dictionary[String, PackedStringArray] = {}
## Los gatos de su historia y de que color son: "hana:tricolor".
var elenco: Dictionary[String, String] = {}
var travesuras: PackedStringArray
var suenos: PackedStringArray
## Como empieza: que vecino lo corre (vacio si ninguno), que se robo y que dice el cartel.
var persigue: String
var robado: StringName
var comienzo: String
## La vida que sigue despues del ultimo sueno; vacia si todavia no hay otra.
var despierta_en: String


static func desde(clave: String, lector: LectorDatos) -> DatosVida:
	var vida := DatosVida.new()
	vida.nombre = "vida.%s.nombre" % clave
	vida.zona = lector.texto("zona")
	vida.ambiente = lector.texto("ambiente")
	vida.pelaje = lector.texto("pelaje")
	vida.vecinos = lector.textos("vecinos")
	vida.rondas = lector.grupos_opcional("perros")
	for escrito in lector.textos_opcional("elenco"):
		vida.elenco[escrito.get_slice(":", 0)] = escrito.get_slice(":", 1)
	vida.travesuras = lector.textos("travesuras")
	vida.movimiento = lector.texto("movimiento")
	vida.suenos = lector.textos("suenos")
	vida.persigue = lector.texto_opcional("persigue", "")
	vida.robado = StringName(lector.texto_opcional("robado", ""))
	vida.comienzo = "vida.%s.comienzo" % clave
	vida.despierta_en = lector.texto_opcional("despierta_en", "")
	return vida
