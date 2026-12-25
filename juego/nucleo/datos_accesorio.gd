class_name DatosAccesorio
extends RefCounted
## Algo para ponerse. Sale de datos/accesorios.json.

var nombre: String
var modelo: String
var hueso: String
## Fama que hace falta para usarlo.
var fama: int
var altura: float
var adelante: float
## Inclinacion hacia adelante, en grados.
var inclinacion: float


static func desde(clave: String, lector: LectorDatos) -> DatosAccesorio:
	var datos := DatosAccesorio.new()
	datos.nombre = "accesorio." + clave
	datos.modelo = lector.texto("modelo")
	datos.hueso = lector.texto("hueso")
	datos.fama = roundi(lector.numero("fama", 0, 1000))
	datos.altura = lector.numero("altura", 0.0, 1.0)
	datos.adelante = lector.numero("adelante", -1.0, 1.0)
	datos.inclinacion = lector.numero("inclinacion", -90.0, 90.0)
	return datos


func lugar() -> Transform3D:
	var giro := Basis(Vector3.RIGHT, deg_to_rad(inclinacion))
	return Transform3D(giro, Vector3(0.0, altura, adelante))
