class_name EscenaSueno
extends Node3D
## Lo que se ve en un sueno: el decorado, el gato y, si vino alguien, esa persona. Usa las mismas
## vistas que el juego, con fotos inventadas.

const PASEO := 0.42
const VUELTA_CAMARA := 0.035
const NOCHE := Color("151a33")
## Lejos del pueblo, para que no se vean uno al otro.
const LUGAR := Vector3(0, -300, 0)
const VOLUMEN_MUSICA := -7.0

var _sueno: DatosSueno
var _gato: VistaGato
var _quien: VistaVecino
var _foto_gato := FotoActor.new()
var _foto_quien := FotoActor.new()
var _eje := Node3D.new()
var _musica := AudioStreamPlayer.new()


func _init(sueno: DatosSueno, pelaje: Pelaje, acciones: Array[DatosAccion]) -> void:
	_sueno = sueno
	position = LUGAR
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(DecoradoSueno.new(sueno.escenario))
	_gato = VistaGato.new(acciones)
	_gato.vestir(pelaje)
	add_child(_gato)
	if not sueno.quien.is_empty():
		_quien = VistaVecino.new(sueno.quien)
		_quien.con_icono = false
		_foto_quien.clase = Tipos.Clase.VECINO
		_foto_quien.posicion = sueno.lugar
		_foto_quien.estado = Tipos.Animo.CURIOSO
		_foto_quien.rumbo = sueno.rumbo
		add_child(_quien)
	_poner_camara()
	_poner_luz()
	_musica.stream = load("res://sonidos/sueno.wav")
	_musica.volume_db = VOLUMEN_MUSICA
	add_child(_musica)


func _ready() -> void:
	_musica.play()


func _process(delta: float) -> void:
	_eje.rotation.y += VUELTA_CAMARA * delta
	if _sueno.pasea:
		# Se va alejando y el gato va atras.
		_foto_quien.velocidad = Vector3(0, 0, PASEO)
		_foto_gato.velocidad = Vector3(0, 0, PASEO)
		_foto_quien.posicion.z = minf(_foto_quien.posicion.z + PASEO * delta, 9.0)
		_foto_gato.posicion.z = minf(_foto_gato.posicion.z + PASEO * delta, 6.8)
		_eje.position.z = _foto_gato.posicion.z
	_gato.mostrar(_foto_gato, delta)
	if _quien != null:
		_quien.mostrar(_foto_quien, delta)


func _poner_camara() -> void:
	_eje.position.y = 0.2
	_eje.rotation = Vector3(-0.03, PI + 0.5, 0)
	add_child(_eje)
	var camara := Camera3D.new()
	camara.position.z = 2.9
	camara.fov = 56.0
	camara.environment = Environment.new()
	camara.environment.background_mode = Environment.BG_COLOR
	camara.environment.background_color = NOCHE
	camara.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camara.environment.ambient_light_color = Color("7f8fd0")
	camara.environment.ambient_light_energy = 0.75
	_eje.add_child(camara)
	camara.current = true


func _poner_luz() -> void:
	var luna := OmniLight3D.new()
	luna.position = Vector3(-3.0, 4.0, -2.0)
	luna.light_color = Color("b9c8ff")
	luna.light_energy = 2.2
	luna.omni_range = 14.0
	add_child(luna)
