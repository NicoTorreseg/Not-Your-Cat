class_name Partida
extends Node
## Conecta las piezas: controles, origen de los cuadros, escenario, camara y pantalla.
## No tiene reglas del juego.

const SEGUNDOS_ENTRE_MEDIDAS := 0.5
const FUNDIDO_AL_ATRAPAR := 0.55

var _vida: DatosVida = Catalogo.vidas.values()[0]
var _progreso := Progreso.new()
var _fuente := FuenteJugador.new()
var _simulacion := Simulacion.new()
var _escenario := Escenario.new(_vida)
var _grabacion := Grabacion.new()
var _camara := CamaraSeguimiento.new()
var _pantalla := PantallaJuego.new()
var _gato: Gato
var _foto := FotoActor.new()
var _desde_medidas := 0.0


func _ready() -> void:
	add_child(_simulacion)
	_simulacion.cargar_vida(_vida)
	_gato = _simulacion.agregar_gato(_fuente)
	add_child(_escenario)
	add_child(_camara)
	_foto = _gato.foto()
	_camara.ubicar(_foto.posicion, _foto.rumbo)
	_armar_pantalla()
	CalidadGrafica.cambio.connect(_simulacion.zona.aplicar_calidad)
	_simulacion.zona.aplicar_calidad(CalidadGrafica.actual())


func _physics_process(delta: float) -> void:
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
	if vista != null:
		var lugar := vista.get_global_transform_interpolated().origin
		_camara.seguir(lugar, _foto.velocidad, delta)
	_desde_medidas += delta
	if _desde_medidas > SEGUNDOS_ENTRE_MEDIDAS:
		_desde_medidas = 0.0
		_pantalla.mostrar_medidas(_texto_medidas())


func _armar_pantalla() -> void:
	var capa := CanvasLayer.new()
	add_child(capa)
	capa.add_child(_pantalla)
	_pantalla.arrastre_camara.connect(_camara.girar)
	_pantalla.pidio_album.connect(_mostrar_album)
	_pantalla.menu.algo_anda_mal.connect(_guardar_informe)
	_pantalla.menu.otra_calidad.connect(CalidadGrafica.rotar)
	_pantalla.menu.volver_al_inicio.connect(_volver_al_inicio)
	_mostrar_fama()


func _contar(hecho: Hecho) -> void:
	if hecho.tipo == Hecho.Tipo.TRAVESURA:
		var travesura := Catalogo.travesuras[String(hecho.que)]
		var ganada := _progreso.cumplir(travesura)
		_pantalla.avisar(travesura.nombre, "+%d de fama" % ganada)
		_mostrar_fama()
	elif hecho.tipo == Hecho.Tipo.ATRAPADO and hecho.quien == _gato.numero:
		_progreso.atrapado += 1
		_pantalla.avisar("¡Te atraparon!", "Despertás en tu guarida")


func _mostrar_fama() -> void:
	_pantalla.mostrar_fama("Fama %d" % _progreso.fama)


func _mostrar_album() -> void:
	_pantalla.album.mostrar(Catalogo.travesuras_de(_vida), _progreso)


func _volver_al_inicio() -> void:
	_simulacion.llevar_al_inicio(_gato)
	# La grabacion no sabe de traslados a mano: empieza de nuevo.
	_grabacion = Grabacion.new()


func _guardar_informe() -> void:
	var datos := {
		"zona": _vida.zona,
		"paso": _foto.paso,
		"calidad": CalidadGrafica.nombre(),
		"fps_promedio": CalidadGrafica.cuadros.promedio(),
		"fps_peor": CalidadGrafica.cuadros.peor(),
		"progreso": _progreso.a_datos(),
		"grabacion": _grabacion.exportar(),
	}
	var ruta := Informe.guardar(get_viewport().get_texture().get_image(), datos)
	if ruta.is_empty():
		_pantalla.avisar("No se pudo guardar el informe")
	else:
		_pantalla.avisar("Informe guardado", "%s\nen %s" % [ruta.get_file(), ruta.get_base_dir()])


func _texto_situacion(cuadro: Cuadro) -> String:
	if _gato.entorno.escondido:
		return "Escondido"
	for foto in cuadro.actores:
		if foto.clase == Tipos.Clase.VECINO and foto.estado == Tipos.Animo.PERSIGUIENDO:
			return "¡Corré! Subite a algo o escondete"
	return ""


func _texto_medidas() -> String:
	var cuadros := CalidadGrafica.cuadros
	var version: String = ProjectSettings.get_setting("application/config/version")
	var valores := [version, cuadros.promedio(), cuadros.peor(), CalidadGrafica.nombre()]
	return "v%s  ·  %.0f fps (peor %.0f)  ·  %s" % valores
