extends Node
## Todos los datos del juego, leidos y revisados una sola vez al arrancar. Solo lectura.

const CARPETA := "res://datos/"

var movimientos: Dictionary[String, AjustesMovimiento] = {}
var acciones: Array[DatosAccion] = []
var pelajes: Dictionary[String, Pelaje] = {}
var vidas: Dictionary[String, DatosVida] = {}
var calidades: Dictionary[String, DatosCalidad] = {}
var errores := PackedStringArray()


func _init() -> void:
	_leer("movimiento.json", _agregar_movimiento)
	_leer("acciones.json", _agregar_accion)
	_leer("pelajes.json", _agregar_pelaje)
	_leer("calidad.json", _agregar_calidad)
	_leer("vidas.json", _agregar_vida)
	for error in errores:
		push_error(error)


func _agregar_movimiento(nombre: String, lector: LectorDatos) -> void:
	movimientos[nombre] = AjustesMovimiento.desde(lector)


func _agregar_accion(nombre: String, lector: LectorDatos) -> void:
	acciones.append(DatosAccion.desde(nombre, lector))


func _agregar_pelaje(nombre: String, lector: LectorDatos) -> void:
	pelajes[nombre] = Pelaje.desde(lector)


func _agregar_calidad(nombre: String, lector: LectorDatos) -> void:
	calidades[nombre] = DatosCalidad.desde(lector)


func _agregar_vida(nombre: String, lector: LectorDatos) -> void:
	var vida := DatosVida.desde(lector)
	vidas[nombre] = vida
	if not pelajes.has(vida.pelaje):
		lector.errores.append("datos/vidas.json, '%s': no existe el pelaje" % nombre)


func _leer(archivo: String, agregar: Callable) -> void:
	var bloques: Variant = JSON.parse_string(FileAccess.get_file_as_string(CARPETA + archivo))
	if not bloques is Dictionary:
		errores.append("datos/%s: no existe o esta mal escrito" % archivo)
		return
	for nombre: String in bloques:
		var lector := LectorDatos.new(bloques[nombre], "datos/%s, '%s'" % [archivo, nombre])
		agregar.call(nombre, lector)
		errores.append_array(lector.errores)
