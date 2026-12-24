class_name Inicio
extends Node
## Lo primero que se abre: la portada con el pueblo vivo de fondo. Arma la partida elegida y
## vuelve aca cuando se sale.

const VIDA := "japon"
const VUELTA := 0.05
const ALTURA := 0.35
const DISTANCIA := 1.9

var _portada: Portada
var _fondo: Node3D
var _eje: Node3D
var _simulacion: Simulacion
var _escenario: Escenario
var _partida: Partida


func _ready() -> void:
	_mostrar_portada()


func _physics_process(delta: float) -> void:
	if _fondo != null:
		_escenario.mostrar(_simulacion.paso(delta), delta)
		_eje.rotation.y += VUELTA * delta


func _mostrar_portada() -> void:
	_armar_fondo()
	_portada = Portada.new(Guardado.existe())
	_portada.eligio_seguir.connect(_seguir)
	_portada.eligio_nueva.connect(_empezar_de_cero)
	var capa := CanvasLayer.new()
	_fondo.add_child(capa)
	capa.add_child(_portada)


func _armar_fondo() -> void:
	var vida := Catalogo.vidas[VIDA]
	_fondo = Node3D.new()
	add_child(_fondo)
	_simulacion = Simulacion.new()
	_fondo.add_child(_simulacion)
	_simulacion.cargar_vida(vida)
	_escenario = Escenario.new(Catalogo.vecinos_de(vida), Catalogo.acciones)
	_fondo.add_child(_escenario)
	var gato := _simulacion.agregar_gato(FuenteIntencion.new())
	# De frente a la camara.
	var pose := gato.foto()
	pose.rumbo = PI
	gato.restaurar(pose)
	var pelaje := Guardado.cargar(VIDA).pelaje
	_escenario.vestir(
		gato.numero, Catalogo.pelajes.get(pelaje, Catalogo.pelajes[vida.pelaje]), null
	)
	_eje = Node3D.new()
	_eje.position = gato.global_position + Vector3.UP * 0.35
	_eje.rotation.y = 2.6
	_eje.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	var camara := Camera3D.new()
	camara.position = Vector3(-0.42, ALTURA, DISTANCIA)
	camara.rotation.x = -0.1
	camara.fov = 50.0
	_eje.add_child(camara)
	_fondo.add_child(_eje)
	camara.current = true


func _empezar_de_cero() -> void:
	_abrir(Progreso.new())


func _seguir() -> void:
	_abrir(Guardado.cargar(VIDA))


func _abrir(progreso: Progreso) -> void:
	_fondo.queue_free()
	_fondo = null
	_partida = Partida.new(VIDA, progreso)
	_partida.salio.connect(_volver)
	add_child(_partida)


func _volver() -> void:
	_partida.queue_free()
	_partida = null
	_mostrar_portada()
