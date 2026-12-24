class_name Informe
extends RefCounted
## Arma el archivo de "Algo anda mal": captura, celular, rendimiento y los ultimos controles.

const CARPETA_PROPIA := "user://informes/"
const DATOS := "informe.json"
const CAPTURA := "captura.jpg"


## Devuelve la ruta completa donde quedo guardado, o vacio si no se pudo.
static func guardar(captura: Image, datos: Dictionary) -> String:
	datos.merge(_equipo())
	DirAccess.make_dir_recursive_absolute(CARPETA_PROPIA)
	var hora := Time.get_datetime_string_from_system().replace(":", "-")
	var nombre := "NotYourCat_%s.zip" % hora
	if not _comprimir(CARPETA_PROPIA + nombre, captura, datos):
		return ""
	return _copiar_a_descargas(nombre)


static func leer(ruta: String) -> Dictionary:
	var zip := ZIPReader.new()
	if zip.open(ruta) != OK:
		return {}
	var datos: Variant = JSON.parse_string(zip.read_file(DATOS).get_string_from_utf8())
	zip.close()
	return datos if datos is Dictionary else {}


static func _equipo() -> Dictionary:
	return {
		"version": ProjectSettings.get_setting("application/config/version"),
		"celular": OS.get_model_name(),
		"sistema": "%s %s" % [OS.get_name(), OS.get_version()],
		"procesador": OS.get_processor_name(),
		"placa": RenderingServer.get_video_adapter_name(),
		"grafica": RenderingServer.get_current_rendering_method(),
		"memoria_mb": roundi(OS.get_static_memory_usage() / 1048576.0),
		"fecha": Time.get_datetime_string_from_system(),
	}


static func _comprimir(ruta: String, captura: Image, datos: Dictionary) -> bool:
	var zip := ZIPPacker.new()
	if zip.open(ruta) != OK:
		return false
	zip.start_file(DATOS)
	zip.write_file(JSON.stringify(datos, "  ").to_utf8_buffer())
	zip.close_file()
	if captura != null:
		zip.start_file(CAPTURA)
		zip.write_file(captura.save_jpg_to_buffer(0.85))
		zip.close_file()
	return zip.close() == OK


## En Descargas se encuentra facil para mandarlo. Si el celular no deja, queda la copia propia.
static func _copiar_a_descargas(nombre: String) -> String:
	var propia := ProjectSettings.globalize_path(CARPETA_PROPIA + nombre)
	var descargas := OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	if descargas.is_empty():
		return propia
	var destino := descargas.path_join(nombre)
	var archivo := FileAccess.open(destino, FileAccess.WRITE)
	if archivo == null:
		return propia
	archivo.store_buffer(FileAccess.get_file_as_bytes(CARPETA_PROPIA + nombre))
	archivo.close()
	return destino if FileAccess.file_exists(destino) else propia
