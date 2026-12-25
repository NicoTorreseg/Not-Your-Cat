class_name ArbolGato
extends AnimationNodeBlendTree
## Como se combinan las animaciones de un gato: una postura del cuerpo, un gesto por encima y,
## sumado a todo, lo que cambia al llevar algo en la boca. Solo arma las conexiones; quien
## decide que se ve es AnimadorGato.

const POSTURAS: Array[String] = [
	"quieto",
	"caminar",
	"correr",
	"saltar",
	"caer",
	"aterrizar",
	"trepar",
	"escalar",
	"colgado",
	"brinco",
	"resbalar",
	"agazapado",
	"sentarse",
	"sentado",
	"atrapado",
]
## Las que siguen el paso del gato y las que se pueden ubicar en un momento justo.
const CON_RITMO: Array[String] = ["caminar", "correr", "escalar"]
const CON_MOMENTO: Array[String] = ["saltar", "trepar", "correr", "aterrizar", "brinco"]
## Huesos que mueve un gesto cuando las patas estan ocupadas.
const DELANTEROS: Array[String] = [
	"pecho", "cuello", "cabeza", "mandibula", "escapula_D", "brazo_D", "antebrazo_D", "mano_D"
]
const MEZCLA := 0.12
const SALIDA_GESTO := 0.14

var gesto := AnimationNodeAnimation.new()
var disparo := AnimationNodeOneShot.new()


func _init(animaciones: AnimationPlayer) -> void:
	_armar_posturas()
	_armar_gestos(animaciones.get_animation("zarpazo"))
	_sumar_llevar()


func _armar_posturas() -> void:
	var cambio := AnimationNodeTransition.new()
	cambio.xfade_time = MEZCLA
	add_node("postura", cambio)
	for i in POSTURAS.size():
		var nombre := POSTURAS[i]
		var nodo := AnimationNodeAnimation.new()
		nodo.animation = nombre
		add_node(nombre, nodo)
		cambio.add_input(nombre)
		connect_node("postura", i, _con_control(nombre))


## Agrega los nodos que manejan el tiempo de una postura y devuelve cual conectar.
func _con_control(nombre: String) -> String:
	var ultimo := nombre
	if nombre in CON_MOMENTO:
		ultimo = _encadenar("momento_" + nombre, AnimationNodeTimeSeek.new(), ultimo)
	if nombre in CON_RITMO:
		ultimo = _encadenar("ritmo_" + nombre, AnimationNodeTimeScale.new(), ultimo)
	return ultimo


func _encadenar(nombre: String, nodo: AnimationNode, entrada: String) -> String:
	add_node(nombre, nodo)
	connect_node(nombre, 0, entrada)
	return nombre


func _armar_gestos(muestra: Animation) -> void:
	gesto.animation = "zarpazo"
	disparo.fadeout_time = SALIDA_GESTO
	for i in muestra.get_track_count():
		var pista := muestra.track_get_path(i)
		if pista.get_concatenated_subnames() in DELANTEROS:
			disparo.set_filter_path(pista, true)
	add_node("animacion_gesto", gesto)
	add_node("ritmo_gesto", AnimationNodeTimeScale.new())
	add_node("gesto", disparo)
	connect_node("ritmo_gesto", 0, "animacion_gesto")
	connect_node("gesto", 0, "postura")
	connect_node("gesto", 1, "ritmo_gesto")


## La boca apretada, la cabeza en alto y la cola parada se suman a caminar, correr o saltar.
func _sumar_llevar() -> void:
	var pose := AnimationNodeAnimation.new()
	pose.animation = "llevar"
	add_node("pose_llevar", pose)
	add_node("llevar", AnimationNodeAdd2.new())
	connect_node("llevar", 0, "gesto")
	connect_node("llevar", 1, "pose_llevar")
	connect_node("output", 0, "llevar")
