extends Node
## Ajusta la calidad al celular: mide la fluidez y sube o baja de nivel solo.
## Si el jugador elige un nivel a mano, deja de tocarlo.

signal cambio(datos: DatosCalidad)

const SEGUNDOS_POR_MEDICION := 3.0
const CUADROS_MAXIMOS := 60
const NOMBRES: Array[String] = ["baja", "media", "alta"]

var nivel := Tipos.Calidad.MEDIA
var automatica := true
var cuadros := EstadisticaCuadros.new()
var _regla := ReglaCalidad.new()
var _escala := ReglaEscala.new()
## Lo que tardo la logica del ultimo cuadro, sin contar la espera a la placa.
var _logica := 0.0
var _empezo := 0
var _desde_medicion := 0.0


func _ready() -> void:
	Engine.max_fps = CUADROS_MAXIMOS
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	RenderingServer.frame_pre_draw.connect(_al_terminar_la_logica)
	aplicar(nivel)


func _process(delta: float) -> void:
	_empezo = Time.get_ticks_usec()
	cuadros.anotar(delta)
	_desde_medicion += delta
	if _desde_medicion < SEGUNDOS_POR_MEDICION:
		return
	_desde_medicion = 0.0
	if not automatica:
		return
	var conviene := _regla.revisar(nivel, cuadros.promedio())
	if conviene != nivel:
		aplicar(conviene)
	elif nivel == Tipos.Calidad.BAJA:
		var pantalla := get_viewport()
		pantalla.scaling_3d_scale = _escala.revisar(
			pantalla.scaling_3d_scale, actual().escala, cuadros.promedio()
		)


## Pasa al nivel siguiente y, despues del ultimo, vuelve a automatica.
func rotar() -> void:
	if automatica:
		automatica = false
		aplicar(Tipos.Calidad.BAJA)
	elif nivel == Tipos.Calidad.ALTA:
		automatica = true
		_regla = ReglaCalidad.new()
		aplicar(Tipos.Calidad.MEDIA)
	else:
		aplicar((nivel + 1) as Tipos.Calidad)


func aplicar(nuevo: Tipos.Calidad) -> void:
	nivel = nuevo
	var datos := actual()
	var pantalla := get_viewport()
	pantalla.scaling_3d_scale = datos.escala
	pantalla.msaa_3d = datos.suavizado as Viewport.MSAA
	pantalla.mesh_lod_threshold = datos.detalle_modelos
	cuadros.vaciar()
	cambio.emit(datos)


func actual() -> DatosCalidad:
	return Catalogo.calidades[NOMBRES[nivel]]


## Renglon para mirar en pantalla mientras se prueba.
func resumen() -> String:
	var version: String = ProjectSettings.get_setting("application/config/version")
	var calidad := tr("calidad." + NOMBRES[nivel])
	if automatica:
		calidad = tr("calidad.automatica") % calidad
	var valores := [version, cuadros.promedio(), cuadros.peor(), calidad, _ms_juego(), _ms_placa()]
	return tr("juego.medidas") % valores


func medidas() -> Dictionary:
	return {
		"calidad": nombre(),
		"fps_promedio": cuadros.promedio(),
		"fps_peor": cuadros.peor(),
		"ms_juego": _ms_juego(),
		"ms_placa": _ms_placa(),
	}


## Los cuadros por segundo van de a saltos (90, 45, 30): esto dice cuanto falta de verdad para
## el escalon siguiente, y si el que se atrasa es el procesador o la placa grafica.
func _ms_juego() -> float:
	return _logica + Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0


## El contador de Godot suma lo que se espera a la placa y parecia que el lento era el juego.
func _al_terminar_la_logica() -> void:
	_logica = (Time.get_ticks_usec() - _empezo) / 1000.0


## Lo que tarda el juego, lo que tarda en preparar el dibujo y lo que tarda la placa.
func milisegundos() -> Array[float]:
	var pantalla := get_viewport().get_viewport_rid()
	var preparar := RenderingServer.viewport_get_measured_render_time_cpu(pantalla)
	return [_ms_juego(), preparar + RenderingServer.get_frame_setup_time_cpu(), _ms_placa()]


func _ms_placa() -> float:
	return RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid())


func nombre() -> String:
	return NOMBRES[nivel] + (" (auto)" if automatica else "")
