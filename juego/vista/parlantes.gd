class_name Parlantes
extends Node3D
## Hace sonar cosas en un lugar del mundo. Reusa siempre los mismos parlantes.

const CARPETA := "res://sonidos/%s.wav"
const CANTIDAD := 12
const ALCANCE := 16.0

var _parlantes: Array[AudioStreamPlayer3D] = []
var _proximo := 0
var _azar := RandomNumberGenerator.new()
## Cuantas versiones hay de cada sonido.
var _versiones: Dictionary[String, int] = {}


func _init() -> void:
	for i in CANTIDAD:
		var parlante := AudioStreamPlayer3D.new()
		parlante.max_distance = ALCANCE
		parlante.unit_size = 3.0
		add_child(parlante)
		_parlantes.append(parlante)


## Si hay varios archivos con ese nombre y un numero (paso_1, paso_2), elige uno.
func sonar(nombre: String, lugar: Vector3, tono := 1.0, volumen := 0.0) -> void:
	var parlante := _parlantes[_proximo]
	_proximo = (_proximo + 1) % CANTIDAD
	parlante.stream = load(CARPETA % _una_version(nombre))
	parlante.global_position = lugar
	# Una pizca de variacion evita que suene a maquina.
	parlante.pitch_scale = tono * _azar.randf_range(0.94, 1.06)
	parlante.volume_db = volumen
	parlante.play()


func versiones(nombre: String) -> int:
	if not _versiones.has(nombre):
		var cuantas := 0
		while ResourceLoader.exists(CARPETA % ("%s_%d" % [nombre, cuantas + 1])):
			cuantas += 1
		_versiones[nombre] = cuantas
	return _versiones[nombre]


func _una_version(nombre: String) -> String:
	var cuantas := versiones(nombre)
	return "%s_%d" % [nombre, _azar.randi_range(1, cuantas)] if cuantas > 0 else nombre
