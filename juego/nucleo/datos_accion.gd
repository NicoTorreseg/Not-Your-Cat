class_name DatosAccion
extends RefCounted
## Un gesto: que animacion usa, cuanto dura y cuando hace efecto. Sale de datos/acciones.json.

var accion: Tipos.Accion
var animacion: String
var duracion: float
## Parte del gesto (0 a 1) en la que golpea. Lo define la regla, no la animacion.
var instante_efecto: float
## Cuanto agranda las pupilas mientras dura: 0 nada, 1 ojos de pedir.
var pupilas := 0.0


static func desde(nombre: String, lector: LectorDatos) -> DatosAccion:
	var datos := DatosAccion.new()
	datos.accion = Tipos.ACCIONES.get(nombre, Tipos.Accion.NINGUNA)
	datos.animacion = lector.texto("animacion")
	datos.duracion = lector.numero("duracion", 0.05, 10.0)
	datos.instante_efecto = lector.numero("instante_efecto", 0.0, 1.0)
	datos.pupilas = lector.numero_opcional("pupilas", 0.0, 1.0, 0.0)
	if datos.accion == Tipos.Accion.NINGUNA:
		lector.errores.append("datos/acciones.json: '%s' no esta en Tipos.ACCIONES" % nombre)
	return datos
