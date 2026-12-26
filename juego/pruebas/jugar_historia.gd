extends Node
## Juega la historia con pantalla y saca una foto cada tantos segundos y en cada conversacion. Es
## para mirar: que se entienda, que la camara encuadre y que los textos entren.
## Uso: godot --path juego res://pruebas/jugar_historia.tscn -- CARPETA [mision.paso] [idioma]

const CADA := 9.0
## Solo se dibuja un ratito antes de cada foto: sin placa grafica, es lo que mas tarda.
const DIBUJA := 0.15

var _carpeta: String
var _partida: Partida
var _jugador: Protagonista
var _guia: GuiaActo1
var _desde_foto := 0.0
var _numero := 0


func _ready() -> void:
	var pedido := OS.get_cmdline_user_args()
	_carpeta = pedido[0]
	if pedido.size() > 2:
		TranslationServer.set_locale(pedido[2])
	var progreso := Progreso.new()
	if pedido.size() > 1:
		progreso.historia.mision = int(pedido[1].get_slice(".", 0))
		progreso.historia.paso = int(pedido[1].get_slice(".", 1))
	CalidadGrafica.automatica = false
	CalidadGrafica.aplicar(Tipos.Calidad.MEDIA)
	_partida = Partida.new("tokio", progreso)
	add_child(_partida)
	await get_tree().physics_frame
	var simulacion: Simulacion = _partida.find_children("*", "Simulacion", true, false)[0]
	_guia = GuiaActo1.new(simulacion, simulacion.vecindario.presentes.gatos[0])
	_jugador = _guia.jugador()
	var dialogo: CuadroDialogo = _partida.find_children("*", "CuadroDialogo", true, false)[0]
	dialogo.habla.connect(func(_quien: String, _cual: int) -> void: _desde_foto = CADA - 1.6)
	simulacion.historia.termino_mision.connect(
		func(_mision: DatosMision) -> void: _desde_foto = CADA - 1.0
	)


func _physics_process(delta: float) -> void:
	_desde_foto += delta
	RenderingServer.render_loop_enabled = _desde_foto > CADA - DIBUJA
	if _desde_foto > CADA:
		_desde_foto = 0.0
		_numero += 1
		await RenderingServer.frame_post_draw
		var ruta := "%s/%03d.jpg" % [_carpeta, _numero]
		get_viewport().get_texture().get_image().save_jpg(ruta, 0.88)
