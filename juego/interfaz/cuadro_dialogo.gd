class_name CuadroDialogo
extends Control
## Una conversacion abajo de la pantalla: quien habla y que dice, letra por letra. Pasa sola
## despues de dar tiempo a leer; un toque la apura y el boton la saltea entera.

signal habla(quien: String, cual: int)
signal termino

const LETRAS_POR_SEGUNDO := 42.0
## Lo que se tarda en leer: esto mas una pausa. Las pruebas usan los mismos numeros.
const LECTURA := 15.0
const PAUSA := 1.1
const ANCHO := 980.0
## Lo que dura un momento sin palabras.
const SILENCIO := 3.6
const COLORES: Dictionary[String, Color] = {
	"hana": Color("ffc27a"), "capitan": Color("e8d7b0"), "luna": Color("bcd4ff")
}

var _dialogo: DatosDialogo
var _actual := 0
var _segundos := 0.0
var _dura := 0.0
var _fondo := PanelContainer.new()
var _quien := Estilo.texto_sobre_juego(24)
var _frase := Estilo.texto_sobre_juego(31)


func _init() -> void:
	_fondo.mouse_filter = MOUSE_FILTER_IGNORE
	_fondo.add_theme_stylebox_override("panel", Estilo.caja(Estilo.NOCHE, 20))
	var columna := VBoxContainer.new()
	columna.mouse_filter = MOUSE_FILTER_IGNORE
	columna.add_child(_quien)
	_frase.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_frase.custom_minimum_size = Vector2(ANCHO, 88)
	columna.add_child(_frase)
	_fondo.add_child(columna)
	add_child(_fondo)
	_fondo.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
	_fondo.grow_horizontal = GROW_DIRECTION_BOTH
	_fondo.grow_vertical = GROW_DIRECTION_BEGIN
	_fondo.offset_bottom = -34
	var saltear := Estilo.boton("historia.saltear", _terminar, 150)
	add_child(saltear)
	saltear.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)
	saltear.position += Vector2(-36, 18)


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	hide()


func _process(delta: float) -> void:
	if not visible:
		return
	_segundos += delta
	_frase.visible_characters = int(_segundos * LETRAS_POR_SEGUNDO)
	if _segundos > _dura:
		_seguir()


static func segundos_de_lectura(texto: String) -> float:
	return PAUSA + texto.length() / LECTURA


func _gui_input(evento: InputEvent) -> void:
	var toque := evento as InputEventScreenTouch
	if toque == null or not toque.pressed:
		return
	accept_event()
	if _frase.visible_characters < _frase.text.length():
		_segundos = _frase.text.length() / LETRAS_POR_SEGUNDO
	else:
		_seguir()


func empezar(dialogo: DatosDialogo) -> void:
	_dialogo = dialogo
	_actual = -1
	show()
	_seguir()


func _seguir() -> void:
	_actual += 1
	if _actual >= _dialogo.frases.size():
		_terminar()
		return
	var quien := _dialogo.quienes[_actual]
	_quien.text = DatosDialogo.nombre_de(quien)
	_quien.add_theme_color_override("font_color", COLORES.get(quien, Color.WHITE))
	_frase.text = tr(_dialogo.frases[_actual])
	_frase.visible_characters = 0
	_segundos = 0.0
	var callados := _dialogo.es_de_los_dos(_actual)
	_fondo.visible = not callados
	_dura = SILENCIO if callados else segundos_de_lectura(_frase.text)
	habla.emit(quien, _actual)


func _terminar() -> void:
	if visible:
		hide()
		termino.emit()
