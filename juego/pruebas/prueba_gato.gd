extends SceneTree
## Uso: godot --path juego --script res://pruebas/prueba_gato.gd -- CARPETA_DE_CAPTURAS

func _initialize() -> void:
	var visor: Node = load("res://escenas/visor_gato.tscn").instantiate()
	root.add_child(visor)
	await process_frame
	var gato: GatoVisual = visor.gato
	var fallas := 0
	for nombre: String in ["quieto", "caminar", "correr", "saltar", "zarpazo", "lengua"]:
		if not gato.animador.has_animation(nombre):
			fallas += 1
			printerr("falta la animacion ", nombre)
	var esqueleto: Skeleton3D = gato.find_children("*", "Skeleton3D", true, false)[0]
	if esqueleto.get_bone_count() != 33:
		fallas += 1
		printerr("huesos: ", esqueleto.get_bone_count())
	# Cortar el gesto a la mitad tiene que guardar la lengua.
	var hueso := esqueleto.find_bone("lengua")
	gato.animador.play("lengua")
	gato.animador.seek(1.2, true)
	var afuera := esqueleto.get_bone_pose_position(hueso)
	gato.animar("caminar", 0.0)
	for i in 5:
		await process_frame
	var guardada := esqueleto.get_bone_pose_position(hueso)
	var reposo := esqueleto.get_bone_rest(hueso).origin
	if afuera.distance_to(reposo) < 0.01 or guardada.distance_to(reposo) > 0.001:
		fallas += 1
		printerr("lengua: afuera ", afuera, " guardada ", guardada, " reposo ", reposo)
	for datos: Dictionary in GatoVisual.leer_gatos().values():
		if datos.has("mascaras") and not ResourceLoader.exists(GatoVisual.CARPETA + datos["mascaras"]):
			fallas += 1
			printerr("falta la textura ", datos["mascaras"])
	var argumentos := OS.get_cmdline_user_args()
	if argumentos.size() > 0:
		var gatos := GatoVisual.leer_gatos()
		var tomas := [["blanco_y_negro", "caminar", 0.2], ["luna", "lengua", 1.0], ["naranja", "lengua", 1.42], ["tricolor", "correr", 0.1]]
		for toma: Array in tomas:
			visor._eje.rotation_degrees = Vector3(-6, 12, 0)
			gato.vestir(gatos[toma[0]])
			gato.animador.play(toma[1])
			gato.animador.seek(toma[2], true)
			gato.animador.pause()
			for i in 3:
				await process_frame
			root.get_texture().get_image().save_png("%s/godot_%s.png" % [argumentos[0], toma[0]])
	print("prueba del gato: ", "OK" if fallas == 0 else "%d fallas" % fallas)
	quit(fallas)
