class_name Partida
extends Node
## Una partida en marcha: conecta controles, origen de los cuadros, escenario, camara y
## pantalla. Funciona igual jugando solo, siendo anfitrion o como invitado.

signal salio(motivo: String)
## Termino esta vida y se despierta en otra.
signal desperto_en(clave_vida: String)

var _vida: DatosVida
var _cuaderno: Cuaderno
var _transporte: Transporte
var _bienvenida: Dictionary
var _anfitrion: Anfitrion
var _cartel: CartelPartida
var _fuente := FuenteJugador.new()
var _origen: OrigenCuadros
var _zona: Zona
var _gato: Gato
var _escenario: Escenario
var _grabacion := Grabacion.new()
var _camara := CamaraSeguimiento.new()
var _pantalla := PantallaJuego.new()
var _foto := FotoActor.new()
var _desde_medidas := 0.0
## Adonde manda la historia, lo mas cerca primero.
var _metas: Array[Vector3] = []
var _vestuario: Vestuario
var _relator: Relator


## Sin transporte se juega solo. Con bienvenida se entra a la partida de otro.
func _init(
	clave_vida: String, progreso: Progreso, transporte: Transporte = null, bienvenida := {}
) -> void:
	_vida = Catalogo.vidas[clave_vida]
	_transporte = transporte
	_bienvenida = bienvenida
	_cuaderno = Cuaderno.de_vida(clave_vida, progreso)
	_cuaderno.aviso.connect(_pantalla.avisar)
	_escenario = Escenario.new(Catalogo.reparto_de(_vida), Catalogo.acciones, _vida.ambiente)


func _ready() -> void:
	if _bienvenida.is_empty():
		_empezar_aca()
	else:
		_entrar_de_invitado()
	_escenario.buscar_cosa = _zona.para_la_boca
	add_child(_escenario)
	add_child(_camara)
	_armar_pantalla()
	_vestirse()
	_relator = Relator.new(_cuaderno, _pantalla)
	_relator.desperto.connect(_camara.activar)
	_relator.desperto_en_otra.connect(desperto_en.emit)
	add_child(_relator)
	CalidadGrafica.cambio.connect(_zona.aplicar_calidad)
	_zona.aplicar_calidad(CalidadGrafica.actual())
	_zona.guardar_hallazgos(_cuaderno.progreso.hallazgos)
	_foto = _gato.foto()
	_camara.ubicar(_foto.posicion, _foto.rumbo)
	_empezar_historia()


func _physics_process(delta: float) -> void:
	# Con invitados no se puede frenar el mundo mientras uno suena.
	if _relator.sonando() and _transporte == null:
		return
	_fuente.rumbo_camara = _camara.rumbo()
	if _anfitrion != null:
		_cartel.actualizar()
		_anfitrion.antes_del_paso()
	var cuadro := _origen.paso(delta)
	if _anfitrion != null:
		_anfitrion.despues_del_paso(cuadro)
	_foto = cuadro.actor(_gato.numero)
	_grabacion.anotar(_gato.intencion, _foto)
	if Grabacion.toca_foto(cuadro.paso):
		_grabacion.anotar_mundo(cuadro.completo(_zona.todos_los_objetos()))
	_escenario.mostrar(cuadro, delta)
	for hecho in cuadro.hechos:
		_cuaderno.anotar(hecho, _gato.numero)
		if hecho.tipo == Hecho.Tipo.DURMIO and hecho.quien == _gato.numero:
			_relator.dormir(hecho.que)
	_pantalla.mostrar_situacion(cuadro, _foto, _relator.uso(_gato.uso_posible()))
	_metas = _relator.paso(cuadro, _foto)


func _process(delta: float) -> void:
	var vista := _escenario.vista(_gato.numero)
	if vista != null and not _relator.sonando():
		var lugar := vista.get_global_transform_interpolated().origin
		_camara.seguir(lugar, _foto, delta)
	_desde_medidas += delta
	if _desde_medidas > 0.5:
		_desde_medidas = 0.0
		_pantalla.mostrar_medidas(CalidadGrafica.resumen())
		_pantalla.mostrar_fama(_cuaderno.resumen())
		_escenario.senalar(_zona.lugar_guarida().origin, _cuaderno.tiene_sueno())
		if not _metas.is_empty():
			_escenario.senalar(_metas[0], true, true)


## Al pasar la app a segundo plano se guarda: en un celular puede no volver.
func _notification(que: int) -> void:
	if que == NOTIFICATION_APPLICATION_PAUSED or que == NOTIFICATION_WM_CLOSE_REQUEST:
		_cuaderno.guardar()
	elif que == NOTIFICATION_PREDELETE and _transporte != null:
		_transporte.cerrar()


func _empezar_aca() -> void:
	var simulacion := Simulacion.new()
	_origen = simulacion
	add_child(simulacion)
	simulacion.cargar_vida(_vida)
	_zona = simulacion.zona
	_gato = simulacion.agregar_gato(_fuente)
	_pantalla.menu.agregar("menu.guarida", _fuente.pedir_guarida)
	if _transporte != null:
		_cartel = CartelPartida.new(OS.get_model_name())
		_anfitrion = Anfitrion.new(_transporte, simulacion, _cuaderno.clave_vida())
		_anfitrion.llego_invitado.connect(
			_pantalla.avisar.bind("aviso.llego", "aviso.llego.detalle")
		)
		_pantalla.avisar("aviso.abierta", "aviso.abierta.detalle")
	elif not Catalogo.misiones_de(_cuaderno.clave_vida()).is_empty():
		# La historia pone al gato donde corresponde.
		pass
	elif _cuaderno.es_nuevo():
		if not _vida.persigue.is_empty():
			simulacion.empezar_escapando(_gato, _vida.persigue, _vida.robado)
		_pantalla.avisar(_vida.comienzo, _vida.comienzo + ".detalle")
	else:
		_gato.ir_a_la_guarida()


## La historia es para uno solo: en el online se juega en el mismo barrio, sin ella.
func _empezar_historia() -> void:
	var misiones := Catalogo.misiones_de(_cuaderno.clave_vida())
	if misiones.is_empty() or _transporte != null:
		return
	var simulacion := _origen as Simulacion
	simulacion.contar(_cuaderno.progreso.historia, misiones, _gato)
	_relator.contar(simulacion.historia, simulacion.director, _zona, _gato)
	_escenario.vestir(Cuadro.PRIMER_AMIGO, Catalogo.pelajes["tricolor"], null)


func _entrar_de_invitado() -> void:
	var invitado := Invitado.new(_transporte)
	_origen = invitado
	add_child(invitado)
	invitado.cargar(_vida, _bienvenida["numero"], _fuente)
	invitado.se_corto.connect(salio.emit.bind("red.se_corto"))
	_zona = invitado.zona
	_gato = invitado.gato


func _armar_pantalla() -> void:
	var capa := CanvasLayer.new()
	add_child(capa)
	capa.add_child(_pantalla)
	_pantalla.arrastre_camara.connect(_camara.girar)
	_pantalla.llenar(Catalogo.travesuras_de(_vida), Catalogo.pelajes, Catalogo.accesorios)
	_pantalla.conocer(_cuaderno.progreso, Catalogo.vecinos_de(_vida))
	_pantalla.menu.algo_anda_mal.connect(_guardar_informe)
	_pantalla.menu.otra_calidad.connect(CalidadGrafica.rotar)
	_pantalla.menu.agregar("menu.salir", salio.emit.bind(""))
	_pantalla.menu.agregar("idioma.boton", Idioma.rotar)


## Los que ya estaban, el propio, y desde ahi cada cambio.
func _vestirse() -> void:
	_vestuario = Vestuario.new(_escenario, _cuaderno, _gato.numero)
	_vestuario.vestir_a_los_que_estan(_bienvenida.get("ropa", {}))
	if _anfitrion != null:
		_vestuario.anunciar_por(_anfitrion.ropa_de, _anfitrion.anunciar_ropa.bind(_gato.numero))
	_vestuario.vestir_propio()
	_pantalla.eligio_ropa.connect(_vestuario.cambiar)
	_cuaderno.hallo.connect(_vestuario.estrenar)
	if _origen is Invitado:
		# Al saludar ya dijo que tenia puesto: solo hace falta avisar los cambios.
		var invitado := _origen as Invitado
		_vestuario.anunciar_por(invitado.ropa_de, invitado.anunciar_ropa)


func _guardar_informe() -> void:
	var datos := CalidadGrafica.medidas()
	datos.merge(_cuaderno.para_informe())
	datos.merge({"paso": _foto.paso, "grabacion": _grabacion.exportar()})
	_pantalla.avisar_informe(Informe.guardar(get_viewport().get_texture().get_image(), datos))
