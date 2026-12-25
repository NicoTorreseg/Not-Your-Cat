extends Node
## Corre todas las pruebas y sale con la cantidad de fallas.
## Uso: godot --headless --fixed-fps 60 --path juego res://pruebas/corredor.tscn
## Con `-- choques` al final corre solo los casos con ese nombre.

const CARPETA := "res://pruebas/casos/"


func _ready() -> void:
	var fallas := 0
	var pedido := " ".join(OS.get_cmdline_user_args())
	for archivo in DirAccess.get_files_at(CARPETA):
		if archivo.ends_with(".gd") and (pedido.is_empty() or pedido in archivo):
			fallas += await _correr_caso(archivo)
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d fallas" % fallas)
	get_tree().quit(mini(fallas, 100))


func _correr_caso(archivo: String) -> int:
	var guion: GDScript = load(CARPETA + archivo)
	if guion == null or not guion.can_instantiate():
		print("FALLA  ", archivo, " no carga")
		return 1
	var fallas := 0
	for metodo in guion.get_script_method_list():
		var nombre: String = metodo["name"]
		if not nombre.begins_with("prueba_"):
			continue
		var caso: Prueba = guion.new()
		add_child(caso)
		await caso.call(nombre)
		if caso.revisiones == 0:
			caso.fallas.append("no reviso nada")
		fallas += caso.fallas.size()
		var titulo := "%s / %s" % [archivo.get_basename(), nombre.trim_prefix("prueba_")]
		print("bien   " if caso.fallas.is_empty() else "FALLA  ", titulo)
		for falla in caso.fallas:
			print("         ", falla)
		caso.queue_free()
		await get_tree().process_frame
	return fallas
