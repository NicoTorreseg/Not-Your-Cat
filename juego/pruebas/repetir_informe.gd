extends Node
## Muestra que trae un informe de "Algo anda mal" y lo vuelve a jugar.
## Uso: godot --headless --fixed-fps 60 --path juego res://pruebas/repetir_informe.tscn -- RUTA


func _ready() -> void:
	var datos := Informe.leer(OS.get_cmdline_user_args()[0])
	if datos.is_empty() or datos["grabacion"].is_empty():
		push_error("El informe no se puede leer o no trae grabacion")
		get_tree().quit(1)
		return
	for clave: String in datos:
		if clave != "grabacion":
			print(clave, ": ", datos[clave])
	var repetidor := Repetidor.new()
	add_child(repetidor)
	await repetidor.repetir(datos.get("vida", "japon"), datos["grabacion"])
	print("pasos repetidos: ", repetidor.pasos)
	print("separacion maxima: %.3f m" % repetidor.separacion_maxima)
	print("se separa en el paso: ", repetidor.paso_de_separacion)
	get_tree().quit()
