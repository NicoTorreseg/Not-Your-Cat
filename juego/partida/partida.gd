class_name Partida
extends Node
## Una partida en marcha: conecta controles, simulacion, escenario, camara y pantalla, y anota
## el progreso. No tiene reglas del juego.

signal salio

const SEGUNDOS_ENTRE_MEDIDAS := 0.5
const FUNDIDO_AL_ATRAPAR := 0.55
const CAMA_GUARIDA := &"guarida"
const SUENO_LEJOS := Vector3(0, -300, 0)

var _clave_vida: String
var _vida: DatosVida
var _progreso: Progreso
var _fuente := FuenteJugador.new()
var _simulacion := Simulacion.new()
var _escenario: Escenario
var _grabacion := Grabacion.new()
var _camara := CamaraSeguimiento.new()
var _pantalla := PantallaJuego.new()
var _gato: Gato
var _foto := FotoActor.new()
var _desde_medidas := 0.0
var _sonando := false


func _init(clave_vida: String, progreso: Progreso) -> void:
	_clave_vida = clave_vida
	_vida = Catalogo.vidas[clave_vida]
	_progreso = progreso
	if _progreso.pelaje.is_empty():
		_progreso.pelaje = _vida.pelaje
	_escenario = Escenario.new(Catalogo.vecinos_de(_vida), Catalogo.acciones)


func _ready() -> void:
	add_child(_simulacion)
	_simulacion.cargar_vida(_vida)
	_gato = _simulacion.agregar_gato(_fuente)
	add_child(_escenario)
	_vestir()
	add_child(_camara)
	_armar_pantalla()
	CalidadGrafica.cambio.connect(_simulacion.zona.aplicar_calidad)
	_simulacion.zona.aplicar_calidad(CalidadGrafica.actual())
	if _progreso.fama == 0 and _progreso.atrapado == 0:
		_simulacion.empezar_escapando(_gato, "pescador", &"pescado")
		_pantalla.avisar("¡Corré!", "El pescado ya es tuyo. Falta convencer al pescador")
	else:
		_gato.ir_a_la_guarida()
	_foto = _gato.foto()
	_camara.ubicar(_foto.posicion, _foto.rumbo)


func _physics_process(delta: float) -> void:
	if _sonando:
		return
	_fuente.rumbo_camara = _camara.rumbo()
	var cuadro := _simulacion.paso(delta)
	_foto = cuadro.actor(_gato.numero)
	_grabacion.anotar(_gato.intencion, _foto)
	_escenario.mostrar(cuadro, delta)
	for hecho in cuadro.hechos:
		_contar(hecho)
	_pantalla.mostrar_situacion(_texto_situacion(cuadro), _gato.uso_posible())
	var atrapado := _foto.movimiento == Tipos.Movimiento.ATRAPADO
	var oscuro := smoothstep(FUNDIDO_AL_ATRAPAR, 0.95, _foto.avance_movimiento)
	_pantalla.fundir(oscuro if atrapado else 0.0)


func _process(delta: float) -> void:
	var vista := _escenario.vista(_gato.numero)
	if vista != null and not _sonando:
		var lugar := vista.get_global_transform_interpolated().origin
		_camara.seguir(lugar, _foto.velocidad, delta)
	_desde_medidas += delta
	if _desde_medidas > SEGUNDOS_ENTRE_MEDIDAS:
		_desde_medidas = 0.0
		_pantalla.mostrar_medidas(CalidadGrafica.resumen())


## Al pasar la app a segundo plano se guarda: en un celular puede no volver.
func _notification(que: int) -> void:
	if que == NOTIFICATION_APPLICATION_PAUSED or que == NOTIFICATION_WM_CLOSE_REQUEST:
		Guardado.guardar(_clave_vida, _progreso)


func _armar_pantalla() -> void:
	var capa := CanvasLayer.new()
	add_child(capa)
	capa.add_child(_pantalla)
	_pantalla.arrastre_camara.connect(_camara.girar)
	_pantalla.pidio_album.connect(_mostrar_album)
	_pantalla.pidio_vestidor.connect(_mostrar_vestidor)
	_pantalla.vestidor.eligio.connect(_elegir_ropa)
	_pantalla.menu.algo_anda_mal.connect(_guardar_informe)
	_pantalla.menu.otra_calidad.connect(CalidadGrafica.rotar)
	_pantalla.menu.volver_al_inicio.connect(_volver_al_inicio)
	_pantalla.menu.agregar("Salir al menú", _salir)
	_pantalla.mostrar_fama(_texto_fama())


func _contar(hecho: Hecho) -> void:
	match hecho.tipo:
		Hecho.Tipo.TRAVESURA:
			var travesura := Catalogo.travesuras[String(hecho.que)]
			_pantalla.avisar(travesura.nombre, "+%d de fama" % _progreso.cumplir(travesura))
			_pantalla.mostrar_fama(_texto_fama())
			Guardado.guardar(_clave_vida, _progreso)
		Hecho.Tipo.ATRAPADO:
			if hecho.quien == _gato.numero:
				_progreso.atrapado += 1
				_pantalla.avisar("¡Te atraparon!", "Despertás en tu guarida")
		Hecho.Tipo.DURMIO:
			if hecho.quien == _gato.numero and hecho.que == CAMA_GUARIDA:
				_dormir()


## Dormir en la guarida guarda y, si hay fama suficiente, trae un pedazo de la historia.
func _dormir() -> void:
	var sueno := DatosSueno.siguiente(Catalogo.suenos, _progreso)
	if sueno == null:
		_pantalla.avisar("Dormiste bien", "Partida guardada")
		Guardado.guardar(_clave_vida, _progreso)
		return
	_sonando = true
	var escena := EscenaSueno.new(sueno, Catalogo.pelajes[sueno.pelaje], Catalogo.acciones)
	escena.position = SUENO_LEJOS
	add_child(escena)
	await _pantalla.contar_sueno(sueno.titulo, sueno.lineas)
	escena.queue_free()
	_camara.activar()
	_sonando = false
	_progreso.suenos += 1
	Guardado.guardar(_clave_vida, _progreso)


func _vestir() -> void:
	var accesorio: DatosAccesorio = Catalogo.accesorios.get(_progreso.accesorio)
	_escenario.vestir(_gato.numero, Catalogo.pelajes[_progreso.pelaje], accesorio)


func _elegir_ropa(pelaje: String, accesorio: String) -> void:
	_progreso.pelaje = pelaje
	_progreso.accesorio = accesorio
	_vestir()
	_mostrar_vestidor()
	Guardado.guardar(_clave_vida, _progreso)


func _mostrar_album() -> void:
	_pantalla.album.mostrar(Catalogo.travesuras_de(_vida), _progreso)


func _mostrar_vestidor() -> void:
	_pantalla.vestidor.mostrar(Catalogo.pelajes, Catalogo.accesorios, _progreso)


func _volver_al_inicio() -> void:
	_simulacion.llevar_al_inicio(_gato)
	# La grabacion no sabe de traslados a mano: empieza de nuevo.
	_grabacion = Grabacion.new()


func _salir() -> void:
	Guardado.guardar(_clave_vida, _progreso)
	salio.emit()


func _guardar_informe() -> void:
	var datos := CalidadGrafica.medidas()
	datos["zona"] = _vida.zona
	datos["paso"] = _foto.paso
	datos["progreso"] = _progreso.a_datos()
	datos["grabacion"] = _grabacion.exportar()
	var ruta := Informe.guardar(get_viewport().get_texture().get_image(), datos)
	if ruta.is_empty():
		_pantalla.avisar("No se pudo guardar el informe")
	else:
		_pantalla.avisar("Informe guardado", "%s\nen %s" % [ruta.get_file(), ruta.get_base_dir()])


func _texto_fama() -> String:
	var total := Catalogo.travesuras_de(_vida).size()
	return "Fama %d   ·   %d de %d" % [_progreso.fama, _progreso.distintas(), total]


func _texto_situacion(cuadro: Cuadro) -> String:
	if _gato.entorno.escondido:
		return "Escondido"
	for foto in cuadro.actores:
		if foto.clase == Tipos.Clase.VECINO and foto.estado == Tipos.Animo.PERSIGUIENDO:
			return "¡Corré! Subite a algo o escondete"
	return ""
