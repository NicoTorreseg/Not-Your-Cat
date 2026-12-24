extends Prueba
## "Algo anda mal": lo que se graba se guarda, se lee y se vuelve a jugar igual.

const CORRIDA_LARGA := 2400


func prueba_informe_se_repite_igual() -> void:
	var grabacion := await _jugar_y_grabar(700)
	var datos := {"vida": "japon", "grabacion": grabacion.exportar()}
	var ruta := Informe.guardar(Image.create(8, 8, false, Image.FORMAT_RGB8), datos)
	verificar(FileAccess.file_exists(ruta), "se guardo en " + ruta)
	var leido := Informe.leer(ruta)
	DirAccess.remove_absolute(ruta)
	verificar(leido.has("celular") and leido.has("version"), "trae el celular y la version")
	var repetidor := Repetidor.new()
	add_child(repetidor)
	await repetidor.repetir(leido["vida"], leido["grabacion"])
	verificar(repetidor.pasos > 600, "repitio %d pasos" % repetidor.pasos)
	cerca(repetidor.separacion_maxima, 0.0, 0.02, "separacion")


## Lo que mas importa reproducir: que te corran, te atrapen, y pedir volver a la guarida.
func prueba_repite_una_persecucion() -> void:
	var simulacion := Simulacion.new()
	add_child(simulacion)
	simulacion.cargar_vida(Catalogo.vidas["japon"])
	var guion := FuenteGuion.new().tramo(150, Vector3(0, 0, 0.5)).tramo(200, Vector3(0.6, 0, 0.3))
	guion.tramo(60, Vector3.ZERO, Tipos.Boton.GUARIDA).tramo(120, Vector3(0, 0, -1))
	var gato := simulacion.agregar_gato(guion)
	simulacion.empezar_escapando(gato, "pescador", &"pescado")
	var grabacion := Grabacion.new()
	var atrapado := false
	while not guion.termino():
		await get_tree().physics_frame
		var cuadro := simulacion.paso(get_physics_process_delta_time())
		_grabar(grabacion, gato, simulacion, cuadro)
		for hecho in cuadro.hechos:
			atrapado = atrapado or hecho.tipo == Hecho.Tipo.ATRAPADO
	verificar(atrapado, "lo atraparon")
	simulacion.queue_free()
	var repetidor := Repetidor.new()
	add_child(repetidor)
	await repetidor.repetir("japon", grabacion.exportar())
	cerca(repetidor.separacion_maxima, 0.0, 0.3, "separacion")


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
	simulacion.cargar_vida(Catalogo.vidas["japon"])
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
		_grabar(grabacion, gato, simulacion, simulacion.paso(get_physics_process_delta_time()))
	simulacion.queue_free()
	return grabacion


func _grabar(grabacion: Grabacion, gato: Gato, simulacion: Simulacion, cuadro: Cuadro) -> void:
	grabacion.anotar(gato.intencion, cuadro.actores[0])
	if Grabacion.toca_foto(cuadro.paso):
		grabacion.anotar_mundo(cuadro.completo(simulacion.zona.todos_los_objetos()))
