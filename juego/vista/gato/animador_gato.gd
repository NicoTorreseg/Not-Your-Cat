class_name AnimadorGato
extends AnimationTree
## Mezcla las animaciones de un gato a partir de una foto. El cuerpo sigue el
## movimiento y, por encima, va el gesto: por eso puede correr y tirar un zarpazo a la vez.

const EN_BUCLE: Array[String] = [
	"quieto",
	"caminar",
	"correr",
	"caer",
	"sentado",
	"atrapado",
	"escalar",
	"colgado",
	"resbalar",
	"agazapado"
]
const SENTADAS: Array[String] = ["sentarse", "sentado"]
const EN_EL_AIRE: Array[String] = ["saltar", "caer"]
## En estas las patas estan ocupadas: el gesto mueve solo la parte de adelante.
const OCUPADAS: Array[String] = [
	"caminar",
	"correr",
	"saltar",
	"caer",
	"trepar",
	"escalar",
	"colgado",
	"brinco",
	"resbalar",
	"agazapado"
]
## Un gesto que tiene otra version con este final la usa cuando el gato esta sentado.
const VARIANTE_SENTADO := "_sentado"
## Metros por segundo que avanza cada animacion a ritmo normal.
const PASO_CAMINAR := 0.258
const PASO_CORRER := 0.974
const PASO_ESCALAR := 0.69
const RITMO_MAXIMO_CAMINAR := 2.2
const RITMO_MAXIMO_CORRER := 1.45
## Velocidad vertical con la que sale un salto entero. Con la contraria toca el piso.
const SUBIDA_PLENA := 5.0
## Punto del galope en el que apoyan las manos: ahi sigue corriendo el que cae corriendo.
const GALOPE_AL_CAER := 0.34
const ENTRADA_GESTO := 0.06
const ENTRADA_GESTO_SENTADO := 0.14
## Agarrar y soltar no son gestos del juego: se ven, pero no frenan ni cambian nada.
const TOMAR := "tomar"
## Partes por segundo con las que aprieta la boca y levanta la cola al llevar algo.
const LLEVAR := 6.0
const PUPILAS_LLEVAR := 0.45

var _animaciones: AnimationPlayer
var _acciones: Dictionary[Tipos.Accion, DatosAccion] = {}
var _arbol: ArbolGato
var _postura := ""
var _selector: PosturaGato
var _accion := Tipos.Accion.NINGUNA
var _avance_accion := 0.0
var _carga := 0
var _llevando := 0.0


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
	_arbol = ArbolGato.new(animaciones)
	tree_root = _arbol


func _ready() -> void:
	anim_player = get_path_to(_animaciones)
	root_node = get_path_to(_animaciones.get_node(_animaciones.root_node))
	active = true


func mostrar(foto: FotoActor, delta: float) -> void:
	var sentado := _postura in SENTADAS
	_pasar_a(_selector.elegir(foto, delta))
	_marcar_ritmo(foto)
	_mostrar_gesto(foto, sentado)
	_mostrar_carga(foto, sentado, delta)


func postura() -> String:
	return _postura


func pupilas() -> float:
	var gesto := _acciones[_accion].pupilas if _acciones.has(_accion) else 0.0
	return maxf(gesto, PUPILAS_LLEVAR if _carga != 0 else 0.0)


func _pasar_a(nueva: String) -> void:
	if nueva == _postura:
		return
	if nueva == "correr" and _postura in EN_EL_AIRE:
		_ubicar("correr", GALOPE_AL_CAER)
	elif nueva == "brinco":
		_ubicar("brinco", 0.0)
	elif nueva == "aterrizar":
		_ubicar("aterrizar", _selector.avance_aterrizar())
	_postura = nueva
	set("parameters/postura/transition_request", nueva)


func _marcar_ritmo(foto: FotoActor) -> void:
	var caminar := clampf(_selector.rapidez / PASO_CAMINAR, 0.6, RITMO_MAXIMO_CAMINAR)
	var correr := clampf(_selector.rapidez / PASO_CORRER, 0.8, RITMO_MAXIMO_CORRER)
	set("parameters/ritmo_caminar/scale", caminar)
	set("parameters/ritmo_correr/scale", correr)
	if _postura == "escalar":
		set(
			"parameters/ritmo_escalar/scale",
			clampf(foto.velocidad.length() / PASO_ESCALAR, 0.5, 2.6)
		)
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
	_disparar(datos.animacion, datos.duracion, sentado)


## La cabeza baja a buscar la cosa, o a dejarla.
func _mostrar_carga(foto: FotoActor, sentado: bool, delta: float) -> void:
	if foto.carga != _carga and foto.accion == Tipos.Accion.NINGUNA:
		if foto.movimiento == Tipos.Movimiento.SUELO:
			_disparar(TOMAR, _animaciones.get_animation(TOMAR).length, sentado)
	_carga = foto.carga
	_llevando = move_toward(_llevando, 1.0 if _carga != 0 else 0.0, LLEVAR * delta)
	set("parameters/llevar/add_amount", _llevando)


func _disparar(nombre: String, duracion: float, sentado: bool) -> void:
	if sentado and _animaciones.has_animation(nombre + VARIANTE_SENTADO):
		nombre += VARIANTE_SENTADO
	_arbol.gesto.animation = nombre
	_arbol.disparo.filter_enabled = _postura in OCUPADAS
	_arbol.disparo.fadein_time = ENTRADA_GESTO_SENTADO if sentado else ENTRADA_GESTO
	var ritmo := _animaciones.get_animation(nombre).length / duracion
	set("parameters/ritmo_gesto/scale", ritmo)
	set("parameters/gesto/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
