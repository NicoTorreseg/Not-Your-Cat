class_name AnimadorGato
extends AnimationTree
## Elige y mezcla las animaciones de un gato a partir de una foto. El cuerpo sigue el
## movimiento y, por encima, va el gesto: por eso puede correr y tirar un zarpazo a la vez.

const EN_BUCLE: Array[String] = ["quieto", "caminar", "correr", "caer", "sentado", "atrapado"]
const POSTURAS: Array[String] = [
	"quieto", "caminar", "correr", "saltar", "caer", "aterrizar", "trepar", "sentado", "atrapado"
]
## Las que no corren solas: su momento lo marca la foto.
const GUIADAS: Array[String] = ["saltar", "trepar"]
## Huesos que mueve un gesto cuando las patas estan ocupadas.
const DELANTEROS: Array[String] = [
	"pecho", "cuello", "cabeza", "escapula_D", "brazo_D", "antebrazo_D", "mano_D"
]
## Metros por segundo que avanza cada animacion a ritmo normal.
const PASO_CAMINAR := 0.258
const PASO_CORRER := 0.974
const RITMO_MAXIMO_CAMINAR := 2.2
const RITMO_MAXIMO_CORRER := 1.45
const RAPIDEZ_QUIETO := 0.06
const RAPIDEZ_CORRER := 1.1
const CAIDA_FUERTE := -2.5
const SUBIDA_PLENA := 5.0
const TRAMO_SUBIDA := Vector2(0.30, 0.58)
const MEZCLA := 0.12
const SEGUNDOS_PARA_SENTARSE := 5.0

var _animaciones: AnimationPlayer
var _acciones: Dictionary[Tipos.Accion, DatosAccion] = {}
var _mezclador := AnimationNodeBlendTree.new()
var _gesto := AnimationNodeAnimation.new()
var _disparo := AnimationNodeOneShot.new()
var _postura := ""
var _accion := Tipos.Accion.NINGUNA
var _avance_accion := 0.0
var _caida := 0.0
var _aterrizando := 0.0
var _quieto := 0.0


func _init(animaciones: AnimationPlayer, acciones: Array[DatosAccion]) -> void:
	_animaciones = animaciones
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
	_anotar_aterrizaje(foto, delta)
	_anotar_quietud(foto, delta)
	_pasar_a(_postura_para(foto))
	_marcar_ritmo(foto)
	_mostrar_gesto(foto)


func postura() -> String:
	return _postura


func _postura_para(foto: FotoActor) -> String:
	match foto.movimiento:
		Tipos.Movimiento.TREPAR:
			return "trepar"
		Tipos.Movimiento.AIRE:
			return "saltar" if foto.velocidad.y > 0.0 else "caer"
		Tipos.Movimiento.ATRAPADO:
			return "atrapado"
	return _postura_en_suelo(Vector2(foto.velocidad.x, foto.velocidad.z).length())


func _postura_en_suelo(rapidez: float) -> String:
	if rapidez > RAPIDEZ_CORRER:
		return "correr"
	if _aterrizando > 0.0:
		return "aterrizar"
	if rapidez > RAPIDEZ_QUIETO:
		return "caminar"
	return "sentado" if _quieto > SEGUNDOS_PARA_SENTARSE else "quieto"


func _anotar_aterrizaje(foto: FotoActor, delta: float) -> void:
	_aterrizando = maxf(_aterrizando - delta, 0.0)
	if foto.movimiento == Tipos.Movimiento.SUELO and _caida < CAIDA_FUERTE:
		_aterrizando = _animaciones.get_animation("aterrizar").length
	_caida = foto.velocidad.y if foto.movimiento == Tipos.Movimiento.AIRE else 0.0


## Si lo dejan tranquilo un rato, se sienta. Es solo para mirar: el juego no se entera.
func _anotar_quietud(foto: FotoActor, delta: float) -> void:
	var hace_algo := foto.accion != Tipos.Accion.NINGUNA
	var en_suelo := foto.movimiento == Tipos.Movimiento.SUELO
	if hace_algo or not en_suelo or foto.velocidad.length() > RAPIDEZ_QUIETO:
		_quieto = 0.0
	else:
		_quieto += delta


func _pasar_a(nueva: String) -> void:
	if nueva == _postura:
		return
	_postura = nueva
	set("parameters/postura/transition_request", nueva)


func _marcar_ritmo(foto: FotoActor) -> void:
	var rapidez := Vector2(foto.velocidad.x, foto.velocidad.z).length()
	var caminar := clampf(rapidez / PASO_CAMINAR, 0.6, RITMO_MAXIMO_CAMINAR)
	var correr := clampf(rapidez / PASO_CORRER, 0.8, RITMO_MAXIMO_CORRER)
	set("parameters/ritmo_caminar/scale", caminar)
	set("parameters/ritmo_correr/scale", correr)
	if _postura == "saltar":
		var subida := clampf(1.0 - foto.velocidad.y / SUBIDA_PLENA, 0.0, 1.0)
		_ubicar("saltar", lerpf(TRAMO_SUBIDA.x, TRAMO_SUBIDA.y, subida))
	elif _postura == "trepar":
		_ubicar("trepar", foto.avance_movimiento)


func _ubicar(nombre: String, parte: float) -> void:
	var momento := parte * _animaciones.get_animation(nombre).length
	set("parameters/momento_%s/seek_request" % nombre, momento)


func _mostrar_gesto(foto: FotoActor) -> void:
	var empieza_otra_vez := foto.avance_accion < _avance_accion
	_avance_accion = foto.avance_accion
	if foto.accion == Tipos.Accion.NINGUNA:
		if _accion != Tipos.Accion.NINGUNA:
			set("parameters/gesto/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
	elif foto.accion != _accion or empieza_otra_vez:
		_empezar_gesto(foto)
	_accion = foto.accion


func _empezar_gesto(foto: FotoActor) -> void:
	var datos := _acciones[foto.accion]
	_gesto.animation = datos.animacion
	_disparo.filter_enabled = _postura not in ["quieto", "sentado"]
	var ritmo := _animaciones.get_animation(datos.animacion).length / datos.duracion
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


## Agrega el nodo que maneja el tiempo de una postura y devuelve que conectar.
func _con_control(nombre: String) -> String:
	if nombre in GUIADAS:
		_mezclador.add_node("momento_" + nombre, AnimationNodeTimeSeek.new())
		_mezclador.connect_node("momento_" + nombre, 0, nombre)
		return "momento_" + nombre
	if nombre in ["caminar", "correr"]:
		_mezclador.add_node("ritmo_" + nombre, AnimationNodeTimeScale.new())
		_mezclador.connect_node("ritmo_" + nombre, 0, nombre)
		return "ritmo_" + nombre
	return nombre


func _armar_gestos() -> void:
	_gesto.animation = _acciones.values()[0].animacion
	_disparo.fadein_time = 0.06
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
