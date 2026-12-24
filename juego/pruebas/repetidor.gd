class_name Repetidor
extends Node
## Vuelve a jugar la grabacion de un informe y mide cuanto se separa de lo que paso.

const SEPARACION_NOTABLE := 0.05

var pasos := 0
var separacion_maxima := 0.0
## Paso de la primera foto que ya no coincide; 0 si coinciden todas.
var paso_de_separacion := 0


func repetir(vida: String, grabacion: Dictionary) -> void:
	var fotos := Grabacion.leer_fotos(grabacion)
	var guion := FuenteGuion.new().agregar(Grabacion.leer_controles(grabacion))
	var simulacion := Simulacion.new()
	add_child(simulacion)
	simulacion.cargar_vida(Catalogo.vidas[vida])
	var gato := simulacion.agregar_gato(guion)
	var inicio: FotoActor = fotos.pop_front()
	gato.restaurar(inicio)
	var mundo := Grabacion.leer_mundo(grabacion)
	if mundo != null:
		simulacion.restaurar_mundo(mundo, gato)
	simulacion.paso_actual = inicio.paso
	while not guion.termino():
		await get_tree().physics_frame
		var foto := simulacion.paso(get_physics_process_delta_time()).actores[0]
		pasos += 1
		if fotos.size() > 0 and fotos[0].paso == foto.paso:
			_comparar(foto, fotos.pop_front())


func _comparar(foto: FotoActor, original: FotoActor) -> void:
	var separacion := foto.posicion.distance_to(original.posicion)
	separacion_maxima = maxf(separacion_maxima, separacion)
	if separacion > SEPARACION_NOTABLE and paso_de_separacion == 0:
		paso_de_separacion = foto.paso
