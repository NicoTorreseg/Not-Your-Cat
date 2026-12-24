extends Prueba
## Se puede llegar a los lugares altos de la plaza, y nadie aparece dentro de una pared.

const PASOS_MAXIMOS := 1500


func prueba_techo_de_la_casa() -> void:
	await _recorrer(
		[
			Vector3(-2.6, 0, 4),
			Vector3(-2.6, 0.6, 6.4),
			Vector3(-2.55, 1.15, 7.15),
			Vector3(-2.6, 1.7, 8.2),
			Vector3(-3.6, 2.7, 8.2)
		]
	)


func prueba_mirador() -> void:
	await _recorrer(
		[
			Vector3(-12.0, 0, -6.5),
			Vector3(-10.6, 1.0, -6.5),
			Vector3(-9.5, 1.95, -7.6),
			Vector3(-8.4, 2.9, -6.5),
			Vector3(-9.5, 3.85, -5.3),
			Vector3(-9.5, 4.52, -5.8)
		]
	)


func prueba_templo_por_la_escalera() -> void:
	await _recorrer([Vector3(4, 0, -1.5), Vector3(9.5, 0, -1.6), Vector3(9.5, 1.26, -5.9)])


func prueba_cerco_del_jardin() -> void:
	await _recorrer([Vector3(-9, 0, -0.4), Vector3(-9, 1.05, 1.0), Vector3(-12, 1.05, 1.0)])


func prueba_bote_del_muelle() -> void:
	await _recorrer(
		[
			Vector3(0, 0, -12),
			Vector3(0, -0.06, -16.4),
			Vector3(1.05, 0.7, -16.4),
			Vector3(2.55, -0.03, -16.6)
		]
	)


func prueba_la_camara_ignora_postes_y_no_paredes() -> void:
	var poste := Bloque.new()
	poste.medida = Vector3(0.24, 2.0, 0.24)
	var pared := Bloque.new()
	pared.medida = Vector3(3.0, 1.7, 0.16)
	add_child(poste)
	add_child(pared)
	verificar(poste.collision_layer & Tipos.Capa.CAMARA == 0, "el poste no la frena")
	verificar(pared.collision_layer & Tipos.Capa.CAMARA != 0, "la pared la frena")
	verificar(poste.collision_layer & Tipos.Capa.MUNDO != 0, "el poste se sigue chocando")


func _recorrer(camino: Array[Vector3]) -> void:
	var simulacion := Simulacion.new()
	add_child(simulacion)
	simulacion.cargar_zona("plaza")
	var piloto := FuentePiloto.new()
	piloto.conducir(simulacion.agregar_gato(piloto), camino)
	var foto: FotoActor
	for i in PASOS_MAXIMOS:
		await get_tree().physics_frame
		foto = simulacion.paso(get_physics_process_delta_time()).actores[0]
		if piloto.llego():
			break
	verificar(piloto.llego(), "quedo en %s yendo a %s" % [foto.posicion, piloto.proximo()])
