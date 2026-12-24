class_name DatosCalidad
extends RefCounted
## Que se prende y que se apaga en un nivel de calidad. Sale de datos/calidad.json.

var escala: float
var suavizado: int
var sombras: bool
var distancia_sombras: float
var detalle_modelos: float
## Que parte del pasto se dibuja, de 0 a 1.
var pasto: float


static func desde(lector: LectorDatos) -> DatosCalidad:
	var datos := DatosCalidad.new()
	datos.escala = lector.numero("escala", 0.3, 1.0)
	datos.suavizado = roundi(lector.numero("suavizado", 0, 2))
	datos.sombras = lector.si_o_no("sombras")
	datos.distancia_sombras = lector.numero("distancia_sombras", 1.0, 60.0)
	datos.detalle_modelos = lector.numero("detalle_modelos", 0.0, 16.0)
	datos.pasto = lector.numero("pasto", 0.0, 1.0)
	return datos
