class_name Guardado
extends RefCounted
## Lee y escribe la partida. Escribe primero al costado y despues reemplaza: si el celular
## se apaga en el medio, queda la version anterior entera.

const RUTA := "user://partida.json"
const VERSION := 1


static func existe(ruta := RUTA) -> bool:
	return FileAccess.file_exists(ruta)


## La ultima que se jugo, para seguir por ahi.
static func ultima_vida(si_no_hay: String, ruta := RUTA) -> String:
	if not existe(ruta):
		return si_no_hay
	var datos: Variant = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	return str(datos.get("vida", si_no_hay)) if datos is Dictionary else si_no_hay


## Empezar de cero no borra: aparta lo anterior con otro nombre.
static func apartar(ruta := RUTA) -> void:
	if existe(ruta):
		DirAccess.rename_absolute(ruta, ruta + ".anterior")


static func guardar(vida: String, progreso: Progreso, ruta := RUTA) -> bool:
	var al_costado := ruta + ".nueva"
	# Las otras vidas quedan como estaban.
	var vidas := _leer_vidas(ruta)
	vidas[vida] = progreso.a_datos()
	var datos := {"version": VERSION, "vida": vida, "vidas": vidas}
	var archivo := FileAccess.open(al_costado, FileAccess.WRITE)
	if archivo == null:
		return false
	archivo.store_string(JSON.stringify(datos, "  "))
	archivo.close()
	return DirAccess.rename_absolute(al_costado, ruta) == OK


static func cargar(vida: String, ruta := RUTA) -> Progreso:
	return Progreso.desde(_leer_vidas(ruta).get(vida, {}))


## Un archivo roto no traba el juego: se aparta para poder mirarlo y se empieza de cero.
static func _leer_vidas(ruta: String) -> Dictionary:
	if not existe(ruta):
		return {}
	var lector := JSON.new()
	var entero := lector.parse(FileAccess.get_file_as_string(ruta)) == OK
	var datos: Variant = lector.data if entero else null
	if datos is Dictionary and datos.get("vidas") is Dictionary:
		return datos["vidas"]
	DirAccess.rename_absolute(ruta, ruta + ".rota")
	return {}
