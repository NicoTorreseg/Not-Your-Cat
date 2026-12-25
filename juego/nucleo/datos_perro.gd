class_name DatosPerro
extends RefCounted
## Como es un perro. Sale de datos/perros.json: los cuatro usan el mismo codigo.

var modelo: String
var velocidad: float
var velocidad_correr: float
## Con que rapidez cambia de velocidad: el que tiene poco se pasa de largo en las curvas.
var agarre: float
## Segundos que puede correr antes de cansarse.
var aguante: float
var vista: float
var oido: float
## Medidas del cuerpo, en metros.
var alto: float
var largo: float
var ancho: float
## Hasta donde llega con la boca, desde el piso.
var alcance_alto: float
var tono_voz: float
var ladrido: String
## Metros por segundo que avanza cada animacion a ritmo normal: con otros, las patas patinan.
var paso_caminar: float
var paso_correr: float


static func desde(lector: LectorDatos) -> DatosPerro:
	var datos := DatosPerro.new()
	datos.modelo = lector.texto("modelo")
	datos.velocidad = lector.numero("velocidad", 0.1, 3.0)
	datos.velocidad_correr = lector.numero("velocidad_correr", 0.1, 6.0)
	datos.agarre = lector.numero("agarre", 2.0, 30.0)
	datos.aguante = lector.numero("aguante", 0.0, 120.0)
	datos.vista = lector.numero("vista", 0.5, 30.0)
	datos.oido = lector.numero("oido", 0.0, 30.0)
	datos.alto = lector.numero("alto", 0.1, 1.5)
	datos.largo = lector.numero("largo", 0.1, 2.0)
	datos.ancho = lector.numero("ancho", 0.05, 1.0)
	datos.alcance_alto = lector.numero("alcance_alto", 0.1, 1.45)
	datos.tono_voz = lector.numero("tono_voz", 0.4, 2.0)
	datos.ladrido = lector.texto("ladrido")
	datos.paso_caminar = lector.numero("paso_caminar", 0.1, 3.0)
	datos.paso_correr = lector.numero("paso_correr", 0.1, 6.0)
	return datos
