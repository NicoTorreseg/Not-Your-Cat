extends Prueba
## "Algo anda mal": lo que se graba se guarda, se lee y se vuelve a jugar igual.

const CORRIDA_LARGA := 2400


func prueba_informe_se_repite_igual() -> void:
	var grabacion := await _jugar_y_grabar(700)
	var datos := {"zona": "plaza", "grabacion": grabacion.exportar()}
	var ruta := Informe.guardar(Image.create(8, 8, false, Image.FORMAT_RGB8), datos)
	verificar(FileAccess.file_exists(ruta), "se guardo en " + ruta)
	var leido := Informe.leer(ruta)
	DirAccess.remove_absolute(ruta)
	verificar(leido.has("celular") and leido.has("version"), "trae el celular y la version")
	var repetidor := Repetidor.new()
	add_child(repetidor)
	await repetidor.repetir(leido["zona"], leido["grabacion"])
	verificar(repetidor.pasos > 600, "repitio %d pasos" % repetidor.pasos)
	cerca(repetidor.separacion_maxima, 0.0, 0.02, "separacion")


func prueba_guarda_solo_los_ultimos_segundos() -> void:
	var grabacion := Grabacion.new()
	for i in CORRIDA_LARGA:
		var foto := FotoActor.new()
		foto.paso = i + 1
		grabacion.anotar(Intencion.crear(Vector3.ZERO), foto)
	var datos := grabacion.exportar()
	var controles := Grabacion.leer_controles(datos).size()
	var fotos := Grabacion.leer_fotos(datos)
	verificar(controles <= Grabacion.PASOS, "controles: %d" % controles)
	verificar(controles > Grabacion.PASOS - 2 * Grabacion.PASOS_POR_FOTO, "son %d" % controles)
	iguales(fotos[0].paso + controles, CORRIDA_LARGA, "la primera foto es el arranque")


func _jugar_y_grabar(pasos: int) -> Grabacion:
	var simulacion := Simulacion.new()
	add_child(simulacion)
	simulacion.cargar_zona("plaza")
	var piloto := FuentePiloto.new()
	var gato := simulacion.agregar_gato(piloto)
	var camino: Array[Vector3] = [
		Vector3(-2.6, 0, 4),
		Vector3(-2.6, 0.6, 6.4),
		Vector3(-2.55, 1.15, 7.15),
		Vector3(-2.6, 1.7, 8.2),
		Vector3(-3.6, 2.7, 8.2),
		Vector3(0, 0, 3)
	]
	piloto.conducir(gato, camino)
	var grabacion := Grabacion.new()
	for i in pasos:
		await get_tree().physics_frame
		var foto := simulacion.paso(get_physics_process_delta_time()).actores[0]
		grabacion.anotar(gato.intencion, foto)
	simulacion.queue_free()
	return grabacion
