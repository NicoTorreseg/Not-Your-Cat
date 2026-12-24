class_name Partida
extends Node
## Una partida en marcha: conecta controles, origen de los cuadros, escenario, camara y
## pantalla. Funciona igual jugando solo, siendo anfitrion o como invitado.

signal salio(motivo: String)

const SEGUNDOS_ENTRE_MEDIDAS := 0.5
const CAMA_GUARIDA := &"guarida"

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
var _sonando := false


## Sin transporte se juega solo. Con bienvenida se entra a la partida de otro.
func _init(
	clave_vida: String, progreso: Progreso, transporte: Transporte = null, bienvenida := {}
) -> void:
	_vida = Catalogo.vidas[clave_vida]
	_transporte = transporte
	_bienvenida = bienvenida
	if progreso.pelaje.is_empty():
		progreso.pelaje = _vida.pelaje
	_cuaderno = Cuaderno.new(clave_vida, progreso, Catalogo.travesuras_de(_vida))
	_cuaderno.premios(Catalogo.accesorios.values(), Catalogo.suenos)
	_cuaderno.aviso.connect(_pantalla.avisar)
	_escenario = Escenario.new(Catalogo.vecinos_de(_vida), Catalogo.acciones)


func _ready() -> void:
	if _bienvenida.is_empty():
		_empezar_aca()
	else:
		_entrar_de_invitado()
	add_child(_escenario)
	add_child(_camara)
	_armar_pantalla()
	_vestir(_gato.numero, _cuaderno.progreso.pelaje, _cuaderno.progreso.accesorio)
	CalidadGrafica.cambio.connect(_zona.aplicar_calidad)
	_zona.aplicar_calidad(CalidadGrafica.actual())
	_foto = _gato.foto()
	_camara.ubicar(_foto.posicion, _foto.rumbo)


func _physics_process(delta: float) -> void:
	# Con invitados no se puede frenar el mundo mientras uno suena.
	if _sonando and _transporte == null:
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
			_dormir(hecho.que)
	_pantalla.mostrar_situacion(cuadro, _foto, _gato.uso_posible())


func _process(delta: float) -> void:
	var vista := _escenario.vista(_gato.numero)
	if vista != null and not _sonando:
		var lugar := vista.get_global_transform_interpolated().origin
		_camara.seguir(lugar, _foto.velocidad, delta)
	_desde_medidas += delta
	if _desde_medidas > SEGUNDOS_ENTRE_MEDIDAS:
		_desde_medidas = 0.0
		_pantalla.mostrar_medidas(CalidadGrafica.resumen())
		_pantalla.mostrar_fama(_cuaderno.resumen())
		_escenario.senalar(_zona.lugar_guarida().origin, _cuaderno.tiene_sueno())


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
	_pantalla.menu.agregar("Volver a la guarida", _fuente.pedir_guarida)
	if _transporte != null:
		_cartel = CartelPartida.new(OS.get_model_name())
		_anfitrion = Anfitrion.new(_transporte, simulacion, _cuaderno.clave_vida())
		_anfitrion.llego_invitado.connect(_al_llegar_invitado)
		_pantalla.avisar("Partida abierta", "Ya pueden buscarla desde el otro celular")
	elif _cuaderno.es_nuevo():
		simulacion.empezar_escapando(_gato, "pescador", &"pescado")
		_pantalla.avisar("¡Corré!", "El pescado ya es tuyo. Falta convencer al pescador")
	else:
		_gato.ir_a_la_guarida()


func _entrar_de_invitado() -> void:
	var invitado := Invitado.new(_transporte)
	_origen = invitado
	add_child(invitado)
	invitado.cargar(_vida, _bienvenida["numero"], _fuente)
	invitado.ropa_de.connect(_al_vestirse_otro)
	invitado.se_corto.connect(salio.emit.bind("Se cortó la conexión con la otra partida"))
	_zona = invitado.zona
	_gato = invitado.gato
	var ropa: Dictionary = _bienvenida.get("ropa", {})
	for numero: int in ropa:
		_vestir(numero, ropa[numero][0], ropa[numero][1])


func _armar_pantalla() -> void:
	var capa := CanvasLayer.new()
	add_child(capa)
	capa.add_child(_pantalla)
	_pantalla.arrastre_camara.connect(_camara.girar)
	_pantalla.llenar(Catalogo.travesuras_de(_vida), Catalogo.pelajes, Catalogo.accesorios)
	_pantalla.progreso = _cuaderno.progreso
	_pantalla.eligio_ropa.connect(_elegir_ropa)
	_pantalla.menu.algo_anda_mal.connect(_guardar_informe)
	_pantalla.menu.otra_calidad.connect(CalidadGrafica.rotar)
	_pantalla.menu.agregar("Salir al menú", salio.emit.bind(""))


## Dormir en la guarida guarda y, si hay fama suficiente, trae un pedazo de la historia.
func _dormir(donde: StringName) -> void:
	if donde != CAMA_GUARIDA or _sonando:
		return
	_cuaderno.guardar()
	var sueno := DatosSueno.siguiente(Catalogo.suenos, _cuaderno.progreso)
	if sueno == null:
		_pantalla.avisar("Dormiste bien", "Partida guardada")
		return
	_sonando = true
	var escena := EscenaSueno.new(sueno, Catalogo.pelajes[sueno.pelaje], Catalogo.acciones)
	add_child(escena)
	await _pantalla.contar_sueno(sueno.titulo, sueno.lineas)
	escena.queue_free()
	_camara.activar()
	_sonando = false
	_cuaderno.sueno_visto()


func _vestir(numero: int, pelaje: String, accesorio: String) -> void:
	var datos: Pelaje = Catalogo.pelajes.get(pelaje, Catalogo.pelajes[_vida.pelaje])
	_escenario.vestir(numero, datos, Catalogo.accesorios.get(accesorio))
	if _anfitrion != null and numero == _gato.numero:
		_anfitrion.anunciar_ropa(numero, pelaje, accesorio)


func _elegir_ropa(pelaje: String, accesorio: String) -> void:
	_cuaderno.vestir(pelaje, accesorio)
	_vestir(_gato.numero, pelaje, accesorio)
	if _origen is Invitado:
		(_origen as Invitado).anunciar_ropa(pelaje, accesorio)


func _al_llegar_invitado(numero: int, pelaje: String, accesorio: String) -> void:
	_vestir(numero, pelaje, accesorio)
	_pantalla.avisar("Llegó otro gato", "Ahora son dos problemas")


func _al_vestirse_otro(numero: int, pelaje: String, accesorio: String) -> void:
	if numero != _gato.numero:
		_vestir(numero, pelaje, accesorio)


func _guardar_informe() -> void:
	var datos := CalidadGrafica.medidas()
	datos["vida"] = _cuaderno.clave_vida()
	datos["paso"] = _foto.paso
	datos["progreso"] = _cuaderno.progreso.a_datos()
	datos["grabacion"] = _grabacion.exportar()
	_pantalla.avisar_informe(Informe.guardar(get_viewport().get_texture().get_image(), datos))
