class_name Idioma
extends RefCounted
## En que idioma se lee el juego: el que eligio el jugador o, si no eligio, el del celular.
## Los textos estan en datos/textos.csv, una columna por idioma. Los datos, lo guardado y lo que
## viaja por la red llevan claves: se traduce recien al mostrar.

const TEXTOS := "res://datos/textos.csv"
const AJUSTES := "user://ajustes.cfg"
const DISPONIBLES: Array[String] = ["en", "es"]
## Para quien no tiene el celular en ninguno de los disponibles.
const COMUN := "en"


## Carga los textos y elige el idioma. Devuelve los errores del archivo, si hay.
static func preparar() -> PackedStringArray:
	var errores := _cargar_textos()
	TranslationServer.set_locale(elegido())
	return errores


static func actual() -> String:
	return de_celular(TranslationServer.get_locale())


## "es_AR" y "es_MX" son espanol; "pt_BR" no lo tenemos.
static func de_celular(codigo: String) -> String:
	var corto := codigo.get_slice("_", 0)
	return corto if corto in DISPONIBLES else COMUN


static func elegido(ajustes := AJUSTES) -> String:
	var archivo := ConfigFile.new()
	archivo.load(ajustes)
	return de_celular(archivo.get_value("idioma", "codigo", OS.get_locale()))


static func elegir(codigo: String, ajustes := AJUSTES) -> void:
	TranslationServer.set_locale(codigo)
	var archivo := ConfigFile.new()
	archivo.load(ajustes)
	archivo.set_value("idioma", "codigo", codigo)
	archivo.save(ajustes)


## Pasa al siguiente. Lo que esta en pantalla cambia en el momento.
static func rotar() -> void:
	var cual := DISPONIBLES.find(actual())
	elegir(DISPONIBLES[(cual + 1) % DISPONIBLES.size()])


static func _cargar_textos() -> PackedStringArray:
	var archivo := FileAccess.open(TEXTOS, FileAccess.READ)
	if archivo == null:
		return ["datos/textos.csv: no se pudo abrir"]
	var idiomas := archivo.get_csv_line().slice(1)
	var tablas: Array[Translation] = []
	for idioma in idiomas:
		var tabla := Translation.new()
		tabla.locale = idioma
		tablas.append(tabla)
	var errores := PackedStringArray()
	while not archivo.eof_reached():
		var renglon := archivo.get_csv_line()
		if renglon.size() == idiomas.size() + 1:
			for i in tablas.size():
				tablas[i].add_message(renglon[0], renglon[i + 1].c_unescape())
		elif not renglon[0].is_empty():
			errores.append("datos/textos.csv, '%s': no tiene todos los idiomas" % renglon[0])
	for tabla in tablas:
		TranslationServer.add_translation(tabla)
	return errores
