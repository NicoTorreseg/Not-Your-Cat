class_name DatosVecino
extends RefCounted
## Como es un vecino. Sale de datos/vecinos.json: todos usan el mismo codigo.

var clave: String
var nombre: String
var modelo: String
## Travesuras que le importan: los objetos y rincones que cuida.
var cuida: PackedStringArray
var rutina: PackedStringArray
var persigue: bool
var velocidad: float
var velocidad_correr: float
## Segundos que puede correr antes de cansarse.
var aguante: float
var vista: float
var oido: float
var recuperacion: float
## Objeto que lo calma si se lo devuelven; vacio si no hay.
var regalo: String
## Segundos de gato quieto a su lado para encarinarse.
var compania: float
var tono_voz: float
## Lo que cuenta la primera vez que se encarina: un pedazo de la historia.
var recuerdo: String

## No esta hasta que la historia lo llama.
var ausente := false


static func desde(clave: String, lector: LectorDatos) -> DatosVecino:
	var datos := DatosVecino.new()
	datos.clave = clave
	datos.nombre = "vecino.%s.nombre" % clave
	datos.modelo = lector.texto("modelo")
	datos.cuida = lector.textos("cuida")
	datos.rutina = lector.textos("rutina")
	datos.persigue = lector.si_o_no("persigue")
	datos.velocidad = lector.numero("velocidad", 0.1, 3.0)
	datos.velocidad_correr = lector.numero("velocidad_correr", 0.1, 6.0)
	datos.aguante = lector.numero("aguante", 0.0, 60.0)
	datos.vista = lector.numero("vista", 0.5, 20.0)
	datos.oido = lector.numero("oido", 0.0, 20.0)
	datos.recuperacion = lector.numero("recuperacion", 0.0, 1.0)
	datos.regalo = lector.texto_opcional("regalo", "")
	datos.compania = lector.numero("compania", 0.5, 20.0)
	datos.recuerdo = "vecino.%s.recuerdo" % clave
	datos.tono_voz = lector.numero("tono_voz", 0.4, 2.0)
	datos.ausente = lector.texto_opcional("aparece", "") == "en la historia"
	return datos
