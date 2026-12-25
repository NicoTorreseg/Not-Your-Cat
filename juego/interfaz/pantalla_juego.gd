class_name PantallaJuego
extends Control
## Todo lo que se dibuja encima del juego. Junta las piezas y avisa lo que se toca.

signal arrastre_camara(cuanto: Vector2)
signal eligio_ropa(pelaje: String, accesorio: String)

## Desde que parte de la atrapada se oscurece la pantalla.
const FUNDIDO_AL_ATRAPAR := 0.55
## Arriba al medio, lejos de los dedos; los avisos van abajo de esto.
const ALTO_SITUACION := 16.0
## Las unas van abajo al medio, entre los dos pulgares.
const ALTO_UNAS := 96.0
const POSES_DE_CAZA: Array[Tipos.Pose] = [Tipos.Pose.LADRA, Tipos.Pose.GRUNE]

var menu := MenuPrueba.new()
var _progreso: Progreso
var _vecinos: Array[DatosVecino] = []
var _album := Album.new()
var _vestidor := Vestidor.new()
var _travesuras: Array[DatosTravesura] = []
var _pelajes: Dictionary[String, Pelaje] = {}
var _accesorios: Dictionary[String, DatosAccesorio] = {}
var _controles := ControlesTactiles.new()
var _avisos := Avisos.new()
var _medidas := Estilo.texto_sobre_juego(17)
var _fama := Estilo.texto_sobre_juego(24)
var _situacion := Estilo.texto_sobre_juego(26)
var _unas := MedidorUnas.new()
var _telon := ColorRect.new()
var _album_boton: Button
var _izquierda := VBoxContainer.new()


func _init() -> void:
	theme = Estilo.tema()
	mouse_filter = MOUSE_FILTER_IGNORE
	_controles.arrastre_camara.connect(arrastre_camara.emit)
	add_child(_controles)
	_izquierda.position = Vector2(36, 18)
	_izquierda.mouse_filter = MOUSE_FILTER_IGNORE
	_izquierda.add_child(_fama)
	_izquierda.add_child(_accesos())
	_izquierda.add_child(_medidas)
	add_child(_izquierda)
	add_child(menu)
	add_child(_situacion)
	add_child(_unas)
	_telon.mouse_filter = MOUSE_FILTER_IGNORE
	fundir(0.0)
	add_child(_telon)
	add_child(_avisos)
	_album.cerrado.connect(_album.hide)
	_vestidor.cerrado.connect(_vestidor.hide)
	_vestidor.eligio.connect(_al_elegir_ropa)
	for panel: Control in [_album, _vestidor]:
		add_child(panel)
		panel.hide()


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_telon.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	menu.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)
	menu.grow_horizontal = GROW_DIRECTION_BEGIN
	menu.offset_right = -36
	menu.offset_left = -36
	menu.offset_top = 18
	_situacion.set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
	_situacion.offset_top = ALTO_SITUACION
	_situacion.grow_horizontal = GROW_DIRECTION_BOTH
	_unas.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM, PRESET_MODE_MINSIZE)
	_unas.position.y -= ALTO_UNAS


func avisar(titulo: String, detalle := "") -> void:
	_avisos.mostrar(titulo, detalle)


func avisar_informe(ruta: String) -> void:
	if ruta.is_empty():
		avisar("aviso.informe.fallo")
	else:
		var lugar := [ruta.get_file(), ruta.get_base_dir()]
		avisar("aviso.informe", tr("aviso.informe.detalle") % lugar)


func mostrar_medidas(texto: String) -> void:
	_medidas.text = texto


func mostrar_fama(texto: String) -> void:
	_fama.text = texto


func llenar(
	travesuras: Array[DatosTravesura],
	pelajes: Dictionary[String, Pelaje],
	accesorios: Dictionary[String, DatosAccesorio]
) -> void:
	_travesuras = travesuras
	_album_boton.visible = not travesuras.is_empty()
	_pelajes = pelajes
	_accesorios = accesorios


func conocer(progreso: Progreso, vecinos: Array[DatosVecino]) -> void:
	_progreso = progreso
	_vecinos = vecinos


## Lo que cambia en cada paso: que se puede usar, si hay que correr y el fundido al caer.
func mostrar_situacion(cuadro: Cuadro, propia: FotoActor, uso: Tipos.Uso) -> void:
	_controles.ofrecer_uso(uso)
	_situacion.text = _texto_situacion(cuadro, propia)
	_unas.mostrar(propia)
	var atrapado := propia.movimiento == Tipos.Movimiento.ATRAPADO
	var oscuro := smoothstep(FUNDIDO_AL_ATRAPAR, 0.95, propia.avance_movimiento)
	fundir(oscuro if atrapado else 0.0)


## Oscurece la pantalla: 0 nada, 1 todo negro.
func fundir(cuanto: float) -> void:
	_telon.color = Color(0.06, 0.05, 0.10, cuanto)
	_telon.visible = cuanto > 0.0


## Tapa todo con el texto de un sueno hasta que se termina de leer.
func contar_sueno(titulo: String, lineas: PackedStringArray) -> void:
	_mostrar_juego(false)
	var relato := TextoSueno.new(titulo, lineas)
	add_child(relato)
	await relato.termino
	relato.queue_free()
	_mostrar_juego(true)


func _accesos() -> Control:
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	_album_boton = Estilo.boton("menu.album", _abrir_album, 120)
	fila.add_child(_album_boton)
	fila.add_child(Estilo.boton("menu.vestidor", _abrir_vestidor, 130))
	return fila


func _mostrar_juego(si: bool) -> void:
	for pieza: Control in [_controles, menu, _izquierda, _situacion, _unas]:
		pieza.visible = si


## Esconde los controles mientras se cuenta algo.
func ocupar(si: bool) -> void:
	_mostrar_juego(not si)


func _abrir_album() -> void:
	_album.mostrar(_travesuras, _progreso)
	_album.contar_recuerdos(_vecinos, _progreso)


func _abrir_vestidor() -> void:
	_vestidor.mostrar(_pelajes, _accesorios, _progreso)


func _al_elegir_ropa(pelaje: String, accesorio: String) -> void:
	eligio_ropa.emit(pelaje, accesorio)
	_abrir_vestidor()


func _texto_situacion(cuadro: Cuadro, propia: FotoActor) -> String:
	if propia.estado == Tipos.Aspecto.ESCONDIDO:
		return "juego.escondido"
	for foto in cuadro.actores:
		if foto.clase == Tipos.Clase.VECINO and foto.estado == Tipos.Animo.PERSIGUIENDO:
			return "juego.corre"
		if foto.clase == Tipos.Clase.PERRO and foto.estado in POSES_DE_CAZA:
			return "juego.corre"
	return ""
