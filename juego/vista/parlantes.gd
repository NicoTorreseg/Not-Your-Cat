class_name Parlantes
extends Node3D
## Hace sonar cosas en un lugar del mundo. Reusa siempre los mismos parlantes.

const CARPETA := "res://sonidos/%s.wav"
const CANTIDAD := 12
const ALCANCE := 16.0

var _parlantes: Array[AudioStreamPlayer3D] = []
var _proximo := 0
var _azar := RandomNumberGenerator.new()


func _init() -> void:
	for i in CANTIDAD:
		var parlante := AudioStreamPlayer3D.new()
		parlante.max_distance = ALCANCE
		parlante.unit_size = 3.0
		add_child(parlante)
		_parlantes.append(parlante)


func sonar(nombre: String, lugar: Vector3, tono := 1.0, volumen := 0.0) -> void:
	var parlante := _parlantes[_proximo]
	_proximo = (_proximo + 1) % CANTIDAD
	parlante.stream = load(CARPETA % nombre)
	parlante.global_position = lugar
	# Una pizca de variacion evita que suene a maquina.
	parlante.pitch_scale = tono * _azar.randf_range(0.94, 1.06)
	parlante.volume_db = volumen
	parlante.play()


## Elige una de varias versiones del mismo sonido.
func sonar_variante(nombre: String, versiones: int, lugar: Vector3, volumen := 0.0) -> void:
	sonar("%s_%d" % [nombre, _azar.randi_range(1, versiones)], lugar, 1.0, volumen)
