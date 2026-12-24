class_name Guardado
extends RefCounted
## Lee y escribe la partida. Escribe primero al costado y despues reemplaza: si el celular
## se apaga en el medio, queda la version anterior entera.

const RUTA := "user://partida.json"
const VERSION := 1


static func existe(ruta := RUTA) -> bool:
	return FileAccess.file_exists(ruta)


static func guardar(vida: String, progreso: Progreso, ruta := RUTA) -> bool:
	var al_costado := ruta + ".nueva"
	var archivo := FileAccess.open(al_costado, FileAccess.WRITE)
	if archivo == null:
		return false
	var datos := {"version": VERSION, "vida": vida, "vidas": {vida: progreso.a_datos()}}
	archivo.store_string(JSON.stringify(datos, "  "))
	archivo.close()
	return DirAccess.rename_absolute(al_costado, ruta) == OK


## Un archivo roto no traba el juego: se aparta para poder mirarlo y se empieza de cero.
static func cargar(vida: String, ruta := RUTA) -> Progreso:
	if not existe(ruta):
		return Progreso.new()
	var lector := JSON.new()
	var entero := lector.parse(FileAccess.get_file_as_string(ruta)) == OK
	var datos: Variant = lector.data if entero else null
	if not datos is Dictionary or not datos.has("vidas"):
		DirAccess.rename_absolute(ruta, ruta + ".rota")
		return Progreso.new()
	var vidas: Dictionary = datos["vidas"]
	return Progreso.desde(vidas.get(vida, {}))
