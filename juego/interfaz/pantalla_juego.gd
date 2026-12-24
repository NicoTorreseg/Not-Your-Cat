class_name PantallaJuego
extends Control
## Todo lo que se dibuja encima del juego. Junta las piezas y avisa lo que se toca.

signal arrastre_camara(cuanto: Vector2)
signal pidio_album

var menu := MenuPrueba.new()
var album := Album.new()
var _controles := ControlesTactiles.new()
var _avisos := Avisos.new()
var _medidas := Estilo.texto_sobre_juego(17)
var _fama := Estilo.texto_sobre_juego(24)
var _situacion := Estilo.texto_sobre_juego(26)
var _telon := ColorRect.new()


func _init() -> void:
	theme = Estilo.tema()
	mouse_filter = MOUSE_FILTER_IGNORE
	_controles.arrastre_camara.connect(arrastre_camara.emit)
	add_child(_controles)
	var arriba := VBoxContainer.new()
	arriba.position = Vector2(36, 18)
	arriba.mouse_filter = MOUSE_FILTER_IGNORE
	arriba.add_child(_fama)
	arriba.add_child(Estilo.boton("Álbum", pidio_album.emit, 120))
	arriba.add_child(_medidas)
	add_child(arriba)
	add_child(menu)
	add_child(_situacion)
	_telon.mouse_filter = MOUSE_FILTER_IGNORE
	fundir(0.0)
	add_child(_telon)
	add_child(album)
	album.cerrado.connect(album.hide)
	album.hide()
	add_child(_avisos)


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


func mostrar_controles(si: bool) -> void:
	_controles.visible = si
	menu.visible = si
