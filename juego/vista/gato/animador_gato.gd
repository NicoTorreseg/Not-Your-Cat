class_name AnimadorGato
extends AnimationTree
## Mezcla las animaciones de un gato a partir de una foto. El cuerpo sigue el
## movimiento y, por encima, va el gesto: por eso puede correr y tirar un zarpazo a la vez.

const EN_BUCLE: Array[String] = ["quieto", "caminar", "correr", "caer", "sentado", "atrapado"]
const POSTURAS: Array[String] = [
	"quieto",
	"caminar",
	"correr",
	"saltar",
	"caer",
	"aterrizar",
	"trepar",
	"sentarse",
	"sentado",
	"atrapado",
]
## Las que siguen el paso del gato y las que se pueden ubicar en un momento justo.
const CON_RITMO: Array[String] = ["caminar", "correr"]
const CON_MOMENTO: Array[String] = ["saltar", "trepar", "correr", "aterrizar"]
const SENTADAS: Array[String] = ["sentarse", "sentado"]
const EN_EL_AIRE: Array[String] = ["saltar", "caer"]
## En estas las patas estan ocupadas: el gesto mueve solo la parte de adelante.
const OCUPADAS: Array[String] = ["caminar", "correr", "saltar", "caer", "trepar"]
## Un gesto que tiene otra version con este final la usa cuando el gato esta sentado.
const VARIANTE_SENTADO := "_sentado"
## Huesos que mueve un gesto cuando las patas estan ocupadas.
const DELANTEROS: Array[String] = [
	"pecho", "cuello", "cabeza", "escapula_D", "brazo_D", "antebrazo_D", "mano_D"
]
## Metros por segundo que avanza cada animacion a ritmo normal.
const PASO_CAMINAR := 0.258
const PASO_CORRER := 0.974
const RITMO_MAXIMO_CAMINAR := 2.2
const RITMO_MAXIMO_CORRER := 1.45
## Velocidad vertical con la que sale un salto entero. Con la contraria toca el piso.
const SUBIDA_PLENA := 5.0
## Punto del galope en el que apoyan las manos: ahi sigue corriendo el que cae corriendo.
const GALOPE_AL_CAER := 0.34
const MEZCLA := 0.12
const ENTRADA_GESTO := 0.06
const ENTRADA_GESTO_SENTADO := 0.14

var _animaciones: AnimationPlayer
var _acciones: Dictionary[Tipos.Accion, DatosAccion] = {}
var _mezclador := AnimationNodeBlendTree.new()
var _gesto := AnimationNodeAnimation.new()
var _disparo := AnimationNodeOneShot.new()
var _postura := ""
var _selector: PosturaGato
var _accion := Tipos.Accion.NINGUNA
var _avance_accion := 0.0


func _init(animaciones: AnimationPlayer, acciones: Array[DatosAccion]) -> void:
	_animaciones = animaciones
	var aterrizar := animaciones.get_animation("aterrizar").length
	_selector = PosturaGato.new(aterrizar, animaciones.get_animation("sentarse").length)
	for datos in acciones:
		_acciones[datos.accion] = datos
	for nombre in EN_BUCLE:
		animaciones.get_animation(nombre).loop_mode = Animation.LOOP_LINEAR
	# Lo que una animacion no mueve vuelve a su lugar: si se corta el gesto, la lengua se guarda.
	deterministic = true
	_armar_posturas()
	_armar_gestos()
	tree_root = _mezclador


func _ready() -> void:
	anim_player = get_path_to(_animaciones)
	root_node = get_path_to(_animaciones.get_node(_animaciones.root_node))
	active = true


func mostrar(foto: FotoActor, delta: float) -> void:
	var sentado := _postura in SENTADAS
	_pasar_a(_selector.elegir(foto, delta))
	_marcar_ritmo(foto)
	_mostrar_gesto(foto, sentado)


func postura() -> String:
	return _postura


func pupilas() -> float:
	return _acciones[_accion].pupilas if _acciones.has(_accion) else 0.0


func _pasar_a(nueva: String) -> void:
	if nueva == _postura:
		return
	if nueva == "correr" and _postura in EN_EL_AIRE:
		_ubicar("correr", GALOPE_AL_CAER)
	elif nueva == "aterrizar":
		_ubicar("aterrizar", _selector.avance_aterrizar())
	_postura = nueva
	set("parameters/postura/transition_request", nueva)


func _marcar_ritmo(foto: FotoActor) -> void:
	var rapidez := Vector2(foto.velocidad.x, foto.velocidad.z).length()
	var caminar := clampf(rapidez / PASO_CAMINAR, 0.6, RITMO_MAXIMO_CAMINAR)
	var correr := clampf(rapidez / PASO_CORRER, 0.8, RITMO_MAXIMO_CORRER)
	set("parameters/ritmo_caminar/scale", caminar)
	set("parameters/ritmo_correr/scale", correr)
	if _postura == "saltar":
		_ubicar("saltar", clampf(0.5 - 0.5 * foto.velocidad.y / SUBIDA_PLENA, 0.0, 1.0))
	elif _postura == "trepar":
		_ubicar("trepar", foto.avance_movimiento)


func _ubicar(nombre: String, parte: float) -> void:
	var momento := parte * _animaciones.get_animation(nombre).length
	set("parameters/momento_%s/seek_request" % nombre, momento)


func _mostrar_gesto(foto: FotoActor, sentado: bool) -> void:
	var empieza_otra_vez := foto.avance_accion < _avance_accion
	_avance_accion = foto.avance_accion
	if foto.accion == Tipos.Accion.NINGUNA:
		if _accion != Tipos.Accion.NINGUNA:
			set("parameters/gesto/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
	elif foto.accion != _accion or empieza_otra_vez:
		_empezar_gesto(foto, sentado)
	_accion = foto.accion


func _empezar_gesto(foto: FotoActor, sentado: bool) -> void:
	var datos := _acciones[foto.accion]
	var nombre := datos.animacion
	if sentado and _animaciones.has_animation(nombre + VARIANTE_SENTADO):
		nombre += VARIANTE_SENTADO
	_gesto.animation = nombre
	_disparo.filter_enabled = _postura in OCUPADAS
	_disparo.fadein_time = ENTRADA_GESTO_SENTADO if sentado else ENTRADA_GESTO
	var ritmo := _animaciones.get_animation(nombre).length / datos.duracion
	set("parameters/ritmo_gesto/scale", ritmo)
	set("parameters/gesto/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)


func _armar_posturas() -> void:
	var cambio := AnimationNodeTransition.new()
	cambio.xfade_time = MEZCLA
	_mezclador.add_node("postura", cambio)
	for i in POSTURAS.size():
		var nombre := POSTURAS[i]
		var nodo := AnimationNodeAnimation.new()
		nodo.animation = nombre
		_mezclador.add_node(nombre, nodo)
		cambio.add_input(nombre)
		_mezclador.connect_node("postura", i, _con_control(nombre))


## Agrega los nodos que manejan el tiempo de una postura y devuelve cual conectar.
func _con_control(nombre: String) -> String:
	var ultimo := nombre
	if nombre in CON_MOMENTO:
		ultimo = _encadenar("momento_" + nombre, AnimationNodeTimeSeek.new(), ultimo)
	if nombre in CON_RITMO:
		ultimo = _encadenar("ritmo_" + nombre, AnimationNodeTimeScale.new(), ultimo)
	return ultimo


func _encadenar(nombre: String, nodo: AnimationNode, entrada: String) -> String:
	_mezclador.add_node(nombre, nodo)
	_mezclador.connect_node(nombre, 0, entrada)
	return nombre


func _armar_gestos() -> void:
	_gesto.animation = _acciones.values()[0].animacion
	_disparo.fadein_time = ENTRADA_GESTO
	_disparo.fadeout_time = 0.14
	for hueso in _pistas_de(DELANTEROS):
		_disparo.set_filter_path(hueso, true)
	_mezclador.add_node("animacion_gesto", _gesto)
	_mezclador.add_node("ritmo_gesto", AnimationNodeTimeScale.new())
	_mezclador.add_node("gesto", _disparo)
	_mezclador.connect_node("ritmo_gesto", 0, "animacion_gesto")
	_mezclador.connect_node("gesto", 0, "postura")
	_mezclador.connect_node("gesto", 1, "ritmo_gesto")
	_mezclador.connect_node("output", 0, "gesto")


func _pistas_de(huesos: Array[String]) -> Array[NodePath]:
	var pistas: Array[NodePath] = []
	var animacion := _animaciones.get_animation("zarpazo")
	for i in animacion.get_track_count():
		var pista := animacion.track_get_path(i)
		if pista.get_concatenated_subnames() in huesos:
			pistas.append(pista)
	return pistas
