extends Node
## Todos los datos del juego, leidos y revisados una sola vez al arrancar. Solo lectura.

const CARPETA := "res://datos/"

var movimientos: Dictionary[String, AjustesMovimiento] = {}
var acciones: Array[DatosAccion] = []
var pelajes: Dictionary[String, Pelaje] = {}
var vecinos: Dictionary[String, DatosVecino] = {}
var perros: Dictionary[String, DatosPerro] = {}
var travesuras: Dictionary[String, DatosTravesura] = {}
var accesorios: Dictionary[String, DatosAccesorio] = {}
var suenos: Dictionary[String, DatosSueno] = {}
var dialogos: Dictionary[String, DatosDialogo] = {}
var misiones: Dictionary[String, DatosMision] = {}
var vidas: Dictionary[String, DatosVida] = {}
var calidades: Dictionary[String, DatosCalidad] = {}
var errores := PackedStringArray()


func _init() -> void:
	errores.append_array(Idioma.preparar())
	_leer("movimiento.json", _agregar_movimiento)
	_leer("acciones.json", _agregar_accion)
	_leer("pelajes.json", _agregar_pelaje)
	_leer("calidad.json", _agregar_calidad)
	_leer("vecinos.json", _agregar_vecino)
	_leer("perros.json", _agregar_perro)
	_leer("travesuras.json", _agregar_travesura)
	_leer("accesorios.json", _agregar_accesorio)
	_leer("suenos.json", _agregar_sueno)
	_leer("vidas.json", _agregar_vida)
	_leer("dialogos.json", _agregar_dialogo)
	_leer("misiones.json", _agregar_mision)
	for error in errores:
		push_error(error)


func _agregar_movimiento(nombre: String, lector: LectorDatos) -> void:
	movimientos[nombre] = AjustesMovimiento.desde(lector)


func _agregar_accion(nombre: String, lector: LectorDatos) -> void:
	acciones.append(DatosAccion.desde(nombre, lector))


func _agregar_pelaje(nombre: String, lector: LectorDatos) -> void:
	pelajes[nombre] = Pelaje.desde(nombre, lector)


func _agregar_calidad(nombre: String, lector: LectorDatos) -> void:
	calidades[nombre] = DatosCalidad.desde(lector)


func _agregar_vecino(nombre: String, lector: LectorDatos) -> void:
	vecinos[nombre] = DatosVecino.desde(nombre, lector)


func _agregar_perro(nombre: String, lector: LectorDatos) -> void:
	perros[nombre] = DatosPerro.desde(lector)


func _agregar_accesorio(nombre: String, lector: LectorDatos) -> void:
	accesorios[nombre] = DatosAccesorio.desde(nombre, lector)


func _agregar_travesura(nombre: String, lector: LectorDatos) -> void:
	travesuras[nombre] = DatosTravesura.desde(nombre, lector)


func _agregar_sueno(nombre: String, lector: LectorDatos) -> void:
	var sueno := DatosSueno.desde(nombre, lector)
	suenos[nombre] = sueno
	if not pelajes.has(sueno.pelaje):
		lector.errores.append("datos/suenos.json: no existe el pelaje '%s'" % sueno.pelaje)


func vecinos_de(vida: DatosVida) -> Array[DatosVecino]:
	var lista: Array[DatosVecino] = []
	for clave in vida.vecinos:
		lista.append(vecinos[clave])
	return lista


func reparto_de(vida: DatosVida) -> Reparto:
	var reparto := Reparto.new()
	reparto.vecinos = vecinos_de(vida)
	for clave in vida.rondas:
		reparto.perros.append(perros[clave])
	return reparto


func travesuras_de(vida: DatosVida) -> Array[DatosTravesura]:
	var lista: Array[DatosTravesura] = []
	for clave in vida.travesuras:
		lista.append(travesuras[clave])
	return lista


func suenos_de(vida: DatosVida) -> Array[DatosSueno]:
	var lista: Array[DatosSueno] = []
	for clave in vida.suenos:
		lista.append(suenos[clave])
	return lista


## En el orden del archivo, que es el de la historia.
func misiones_de(clave_vida: String) -> Array[DatosMision]:
	var lista: Array[DatosMision] = []
	for mision: DatosMision in misiones.values():
		if mision.vida == clave_vida:
			lista.append(mision)
	return lista


func _agregar_dialogo(nombre: String, lector: LectorDatos) -> void:
	dialogos[nombre] = DatosDialogo.desde(nombre, lector)


func _agregar_mision(nombre: String, lector: LectorDatos) -> void:
	var mision := DatosMision.desde(nombre, lector)
	misiones[nombre] = mision
	_revisar_nombres(lector, vidas, [mision.vida])
	for paso in mision.pasos:
		# El que termina en "{algo}" tiene una version por cada eleccion.
		var comun := paso.dialogo.get_slice("{", 0)
		if not dialogos.keys().any(func(clave: String) -> bool: return clave.begins_with(comun)):
			lector.anotar("'%s' no existe" % paso.dialogo)


func _agregar_vida(nombre: String, lector: LectorDatos) -> void:
	var vida := DatosVida.desde(nombre, lector)
	vidas[nombre] = vida
	if not pelajes.has(vida.pelaje):
		lector.errores.append("datos/vidas.json, '%s': no existe el pelaje" % nombre)
	_revisar_nombres(lector, vecinos, vida.vecinos)
	_revisar_nombres(lector, perros, vida.rondas.keys())
	_revisar_nombres(lector, travesuras, vida.travesuras)
	_revisar_nombres(lector, suenos, vida.suenos)
	_revisar_nombres(lector, movimientos, [vida.movimiento])


func _revisar_nombres(lector: LectorDatos, hay: Dictionary, usa: PackedStringArray) -> void:
	for clave in usa:
		if not hay.has(clave):
			lector.anotar("'%s' no existe" % clave)


func _leer(archivo: String, agregar: Callable) -> void:
	var bloques: Variant = JSON.parse_string(FileAccess.get_file_as_string(CARPETA + archivo))
	if not bloques is Dictionary:
		errores.append("datos/%s: no existe o esta mal escrito" % archivo)
		return
	for nombre: String in bloques:
		var lector := LectorDatos.new(bloques[nombre], "datos/%s, '%s'" % [archivo, nombre])
		agregar.call(nombre, lector)
		errores.append_array(lector.errores)
