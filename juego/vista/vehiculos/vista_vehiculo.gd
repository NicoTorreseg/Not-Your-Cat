class_name VistaVehiculo
extends Node3D
## Lo que se ve de un vehiculo: el modelo, que giran las ruedas y se balancea en las curvas.

const RUTA := "res://vehiculos/%s.glb"
const RADIO_RUEDA := 0.27
const BALANCEO := 0.012
const CABECEO := 0.006
const ACOMODARSE := 5.0
## El motor sube de tono con la rapidez.
const TONO_QUIETO := 0.75
const TONO_POR_METRO := 0.11
const FRENADA_FUERTE := 5.0

var _modelo: Node3D
var _ruedas: Array[Node3D] = []
var _rumbo := 0.0
var _rapidez := 0.0
var _inclina := Vector2.ZERO
var _motor := AudioStreamPlayer3D.new()
var _chirrido := AudioStreamPlayer3D.new()


func _init(modelo: String) -> void:
	_modelo = load(RUTA % modelo).instantiate()
	add_child(_modelo)
	_ruedas.assign(_modelo.find_children("rueda_*", "Node3D", true, false))
	var bucle: AudioStreamWAV = load("res://sonidos/motor.wav")
	bucle.loop_mode = AudioStreamWAV.LOOP_FORWARD
	bucle.loop_end = roundi(bucle.get_length() * bucle.mix_rate)
	_motor.stream = bucle
	_motor.autoplay = true
	_motor.volume_db = -8.0
	_chirrido.stream = load("res://sonidos/frenada.wav")
	_chirrido.volume_db = -8.0
	for parlante: AudioStreamPlayer3D in [_motor, _chirrido]:
		parlante.max_distance = 24.0
		parlante.unit_size = 4.0
		add_child(parlante)


func mostrar(foto: FotoActor, delta: float) -> void:
	position = foto.posicion
	rotation.y = foto.rumbo
	var rapidez := Vector2(foto.velocidad.x, foto.velocidad.z).length()
	for rueda in _ruedas:
		rueda.rotate_x(rapidez * delta / RADIO_RUEDA)
	var dobla := angle_difference(_rumbo, foto.rumbo) / delta * rapidez
	var frena := (_rapidez - rapidez) / delta
	_motor.pitch_scale = TONO_QUIETO + TONO_POR_METRO * rapidez
	if frena > FRENADA_FUERTE and not _chirrido.playing:
		_chirrido.play()
	_rumbo = foto.rumbo
	_rapidez = rapidez
	var buscada := Vector2(frena * CABECEO, dobla * BALANCEO).limit_length(0.08)
	_inclina = _inclina.lerp(buscada, 1.0 - exp(-ACOMODARSE * delta))
	_modelo.rotation = Vector3(_inclina.x, 0.0, _inclina.y)
