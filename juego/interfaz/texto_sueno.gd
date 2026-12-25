class_name TextoSueno
extends Control
## El texto de un sueno, letra por letra. Un toque completa la linea o pasa a la siguiente.

signal termino

const LETRAS_POR_SEGUNDO := 30.0

var _lineas: PackedStringArray
var _actual := 0
var _letras := 0.0
var _titulo := Estilo.texto("", 24, Color("ffd98a"))
var _texto := Estilo.texto_sobre_juego(32)
var _ayuda := Estilo.texto_sobre_juego(18)


func _init(titulo: String, lineas: PackedStringArray) -> void:
	_lineas = lineas
	_titulo.text = titulo
	_ayuda.text = "juego.seguir_leyendo"
	var columna := VBoxContainer.new()
	columna.mouse_filter = MOUSE_FILTER_IGNORE
	columna.add_theme_constant_override("separation", 14)
	for etiqueta: Label in [_titulo, _texto, _ayuda]:
		etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		columna.add_child(etiqueta)
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.custom_minimum_size = Vector2(980, 96)
	add_child(columna)
	columna.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
	columna.offset_top = -230
	columna.grow_horizontal = GROW_DIRECTION_BOTH


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_empezar_linea()


func _process(delta: float) -> void:
	_letras += LETRAS_POR_SEGUNDO * delta
	_texto.visible_characters = int(_letras)
	_ayuda.visible = _completa()


func _gui_input(evento: InputEvent) -> void:
	var toque := evento as InputEventScreenTouch
	if toque != null and toque.pressed:
		accept_event()
		seguir()


func seguir() -> void:
	if not _completa():
		_letras = _texto.text.length()
		return
	_actual += 1
	if _actual >= _lineas.size():
		termino.emit()
	else:
		_empezar_linea()


func _empezar_linea() -> void:
	_texto.text = tr(_lineas[_actual])
	_texto.visible_characters = 0
	_letras = 0.0


func _completa() -> bool:
	return _letras >= _texto.text.length()
