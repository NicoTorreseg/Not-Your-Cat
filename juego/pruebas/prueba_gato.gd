extends SceneTree
## Uso: godot --path juego --script res://pruebas/prueba_gato.gd -- CARPETA_DE_CAPTURAS

func _initialize() -> void:
	var visor: Node = load("res://escenas/visor_gato.tscn").instantiate()
	root.add_child(visor)
	await process_frame
	var gato: GatoVisual = visor.gato
	var fallas := 0
	for nombre: String in ["quieto", "caminar", "correr", "saltar", "zarpazo"]:
		if not gato.animador.has_animation(nombre):
			fallas += 1
			printerr("falta la animacion ", nombre)
	var esqueleto: Skeleton3D = gato.find_children("*", "Skeleton3D", true, false)[0]
	if esqueleto.get_bone_count() != 30:
		fallas += 1
		printerr("huesos: ", esqueleto.get_bone_count())
	var argumentos := OS.get_cmdline_user_args()
	if argumentos.size() > 0:
		var gatos := GatoVisual.leer_gatos()
		var tomas := [["blanco_y_negro", "quieto", 0.0], ["naranja", "caminar", 0.2], ["tricolor", "correr", 0.1], ["gris", "zarpazo", 0.4]]
		for toma: Array in tomas:
			gato.vestir(gatos[toma[0]])
			gato.animador.play(toma[1])
			gato.animador.seek(toma[2], true)
			gato.animador.pause()
			for i in 3:
				await process_frame
			root.get_texture().get_image().save_png("%s/godot_%s.png" % [argumentos[0], toma[0]])
	print("prueba del gato: ", "OK" if fallas == 0 else "%d fallas" % fallas)
	quit(fallas)
