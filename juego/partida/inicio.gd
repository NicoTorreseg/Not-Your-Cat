class_name Inicio
extends Node
## Lo primero que se abre: la portada con el pueblo vivo de fondo. Arma la partida elegida y
## vuelve aca cuando se sale.

const PRIMERA_VIDA := "tokio"
## Mientras probamos se puede entrar a todas. Para la tienda: solo a las que ya desperto.
const TODAS_ABIERTAS := true
const VUELTA := 0.05
const ALTURA := 0.35
const DISTANCIA := 1.9

var _vida := PRIMERA_VIDA
var _portada: Portada
var _fondo: Node3D
var _eje: Node3D
var _simulacion: Simulacion
var _escenario: Escenario
var _partida: Partida
var _busqueda := Busqueda.new()


func _ready() -> void:
	_busqueda.encontradas.connect(
		func(cuales: Dictionary[String, String]) -> void: _portada.mostrar_encontradas(cuales)
	)
	_busqueda.listo.connect(_entrar)
	_busqueda.fallo.connect(func(motivo: String) -> void: _portada.mostrar_error(motivo))
	_mostrar_portada()


func _physics_process(delta: float) -> void:
	_busqueda.actualizar(delta)
	if _fondo != null:
		_escenario.mostrar(_simulacion.paso(delta), delta)
		_eje.rotation.y += VUELTA * delta


func _mostrar_portada() -> void:
	_armar_fondo()
	_portada = Portada.new(Guardado.existe())
	_portada.ofrecer_vidas(_vidas_abiertas())
	_portada.eligio_seguir.connect(_seguir)
	_portada.eligio_vida.connect(_vivir)
	_portada.eligio_nueva.connect(_empezar_de_cero)
	_portada.eligio_crear.connect(_crear)
	_portada.eligio_buscar.connect(_buscar)
	_portada.eligio_partida.connect(_unirse)
	_portada.cancelo.connect(_busqueda.dejar)
	_portada.cambio_idioma.connect(Idioma.rotar)
	_portada.eligio_medir.connect(_medir)
	var capa := CanvasLayer.new()
	_fondo.add_child(capa)
	capa.add_child(_portada)


func _armar_fondo() -> void:
	_vida = Guardado.ultima_vida(PRIMERA_VIDA)
	if not Catalogo.vidas.has(_vida):
		_vida = PRIMERA_VIDA
	var vida := Catalogo.vidas[_vida]
	_fondo = Node3D.new()
	add_child(_fondo)
	_simulacion = Simulacion.new()
	_fondo.add_child(_simulacion)
	_simulacion.cargar_vida(vida)
	_escenario = Escenario.new(Catalogo.reparto_de(vida), Catalogo.acciones, vida.ambiente)
	_fondo.add_child(_escenario)
	var gato := _simulacion.agregar_gato(FuenteIntencion.new())
	# De frente a la camara.
	var pose := gato.foto()
	pose.rumbo = PI
	pose.posicion = _simulacion.zona.lugar_portada()
	gato.restaurar(pose)
	var pelaje := Guardado.cargar(_vida).pelaje
	_escenario.vestir(
		gato.numero, Catalogo.pelajes.get(pelaje, Catalogo.pelajes[vida.pelaje]), null
	)
	_armar_camara(gato)


func _armar_camara(gato: Gato) -> void:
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
	Guardado.apartar()
	_abrir(Partida.new(PRIMERA_VIDA, Progreso.new()))


func _seguir() -> void:
	_vivir(_vida)


func _vivir(vida: String) -> void:
	_abrir(Partida.new(vida, Guardado.cargar(vida)))


func _crear() -> void:
	var transporte := TransporteWifi.crear_partida()
	if transporte == null:
		_portada.mostrar_error("red.no_abrio")
		return
	_abrir(Partida.new(_vida, Guardado.cargar(_vida), transporte))


func _buscar() -> void:
	_busqueda.buscar()
	_portada.mostrar_buscando()


func _unirse(direccion: String) -> void:
	_portada.mostrar_buscando()
	_busqueda.unirse(direccion, Guardado.cargar(_vida))


func _entrar(bienvenida: Dictionary, transporte: Transporte) -> void:
	var vida: String = bienvenida["vida"]
	_abrir(Partida.new(vida, Guardado.cargar(vida), transporte, bienvenida))


func _abrir(partida: Partida) -> void:
	_dejar_portada()
	_partida = partida
	_partida.salio.connect(_volver)
	_partida.desperto_en.connect(_despertar_en)
	add_child(_partida)


func _medir() -> void:
	_dejar_portada()
	var medicion := Medicion.new()
	add_child(medicion)
	await medicion.salio
	medicion.queue_free()
	_mostrar_portada()


func _dejar_portada() -> void:
	_busqueda.dejar()
	if _fondo != null:
		_fondo.queue_free()
		_fondo = null


## El ultimo sueno de una vida es el comienzo de la siguiente.
func _despertar_en(vida: String) -> void:
	_partida.queue_free()
	_vivir(vida)


func _vidas_abiertas() -> Dictionary[String, String]:
	var abiertas: Dictionary[String, String] = {}
	for clave in Catalogo.vidas:
		var empezada := Guardado.cargar(clave).fama > 0 or clave == PRIMERA_VIDA
		if TODAS_ABIERTAS or empezada:
			abiertas[clave] = Catalogo.vidas[clave].nombre
	return abiertas


func _volver(motivo: String) -> void:
	_partida.queue_free()
	_partida = null
	_mostrar_portada()
	if not motivo.is_empty():
		_portada.mostrar_error(motivo)
