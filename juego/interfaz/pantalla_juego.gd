class_name PantallaJuego
extends Control
## Todo lo que se dibuja encima del juego. Junta las piezas y avisa lo que se toca.

signal arrastre_camara(cuanto: Vector2)
signal pidio_album
signal pidio_vestidor
signal termino_sueno

var menu := MenuPrueba.new()
var album := Album.new()
var vestidor := Vestidor.new()
var _controles := ControlesTactiles.new()
var _avisos := Avisos.new()
var _medidas := Estilo.texto_sobre_juego(17)
var _fama := Estilo.texto_sobre_juego(24)
var _situacion := Estilo.texto_sobre_juego(26)
var _telon := ColorRect.new()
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
	_telon.mouse_filter = MOUSE_FILTER_IGNORE
	fundir(0.0)
	add_child(_telon)
	add_child(_avisos)
	album.cerrado.connect(album.hide)
	vestidor.cerrado.connect(vestidor.hide)
	for panel: Control in [album, vestidor]:
		add_child(panel)
		panel.hide()


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_telon.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	menu.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)
	menu.offset_left = -MenuPrueba.ANCHO - 36
	menu.offset_right = -36
	menu.offset_top = 18
	_situacion.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
	_situacion.offset_top = -76
	_situacion.grow_horizontal = GROW_DIRECTION_BOTH


func avisar(titulo: String, detalle := "") -> void:
	_avisos.mostrar(titulo, detalle)


func mostrar_medidas(texto: String) -> void:
	_medidas.text = texto


func mostrar_fama(texto: String) -> void:
	_fama.text = texto


func mostrar_situacion(texto: String, uso: Tipos.Uso) -> void:
	_situacion.text = texto
	_controles.ofrecer_uso(uso)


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
	termino_sueno.emit()


func _accesos() -> Control:
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	fila.add_child(Estilo.boton("Álbum", pidio_album.emit, 120))
	fila.add_child(Estilo.boton("Vestidor", pidio_vestidor.emit, 130))
	return fila


func _mostrar_juego(si: bool) -> void:
	for pieza: Control in [_controles, menu, _izquierda, _situacion]:
		pieza.visible = si
