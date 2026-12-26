class_name LectorDatos
extends RefCounted
## Lee los campos de un bloque de datos con su tipo y junta todos los errores, para
## mostrarlos juntos al arrancar con el archivo y el campo que falla.

var errores := PackedStringArray()
var _datos: Dictionary
var _origen: String


func _init(datos: Dictionary, origen: String) -> void:
	_datos = datos
	_origen = origen


## Un error que encontro otro, con el archivo y el bloque de este.
func anotar(motivo: String) -> void:
	errores.append("%s: %s" % [_origen, motivo])


func numero(clave: String, minimo: float, maximo: float) -> float:
	var valor: Variant = _datos.get(clave)
	if not (valor is float or valor is int):
		return _falla(clave, "falta o no es un numero", minimo)
	if valor < minimo or valor > maximo:
		return _falla(clave, "tiene que estar entre %s y %s" % [minimo, maximo], minimo)
	return valor


func numero_opcional(clave: String, minimo: float, maximo: float, si_falta: float) -> float:
	return numero(clave, minimo, maximo) if _datos.has(clave) else si_falta


func texto(clave: String) -> String:
	var valor: Variant = _datos.get(clave)
	return valor if valor is String else _falla(clave, "falta o no es un texto", "")


func texto_opcional(clave: String, si_falta: String) -> String:
	return texto(clave) if _datos.has(clave) else si_falta


func si_o_no(clave: String) -> bool:
	var valor: Variant = _datos.get(clave)
	return valor if valor is bool else _falla(clave, "falta o no es true/false", false)


func color(clave: String) -> Color:
	var valor := texto(clave)
	return Color(valor) if Color.html_is_valid(valor) else _falla(clave, "no es un color", Color())


func textos(clave: String) -> PackedStringArray:
	var valor: Variant = _datos.get(clave)
	return PackedStringArray(valor) if valor is Array else _falla(clave, "no es una lista", [])


func textos_opcional(clave: String) -> PackedStringArray:
	return textos(clave) if _datos.has(clave) else PackedStringArray()


## Una lista de bloques, cada uno con su propio lector.
func bloques(clave: String) -> Array[LectorDatos]:
	var lista: Array[LectorDatos] = []
	var valor: Variant = _datos.get(clave)
	if not valor is Array or valor.is_empty():
		return _falla(clave, "falta o no es una lista de bloques", lista)
	var crudos: Array = valor
	for i in crudos.size():
		if not crudos[i] is Dictionary:
			return _falla(clave, "el %d no es un bloque" % i, lista)
		lista.append(LectorDatos.new(crudos[i], "%s, %s %d" % [_origen, clave, i]))
	return lista


## Varias listas con nombre. Si el campo no esta, ninguna.
func grupos_opcional(clave: String) -> Dictionary[String, PackedStringArray]:
	var grupos: Dictionary[String, PackedStringArray] = {}
	var valor: Variant = _datos.get(clave, {})
	if not valor is Dictionary:
		return _falla(clave, "no es un grupo de listas", grupos)
	for nombre: String in valor:
		if not valor[nombre] is Array:
			return _falla(clave, "'%s' no es una lista" % nombre, grupos)
		grupos[nombre] = PackedStringArray(valor[nombre])
	return grupos


func _falla(clave: String, motivo: String, reemplazo: Variant) -> Variant:
	errores.append("%s, campo '%s': %s" % [_origen, clave, motivo])
	return reemplazo
