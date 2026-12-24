class_name MenuPrueba
extends Control
## Herramientas para quien prueba el juego. No va a estar en la version final.

signal algo_anda_mal
signal otro_pelaje
signal otra_calidad
signal volver_al_inicio

const ANCHO := 236.0
const SEGUNDOS_AVISO := 6.0

var _medidas := Label.new()
var _aviso := Label.new()
var _lista := VBoxContainer.new()
var _opciones := VBoxContainer.new()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_lista.add_child(_boton("Algo anda mal", algo_anda_mal.emit))
	_lista.add_child(_boton("Opciones", _alternar_opciones))
	_opciones.add_child(_boton("Cambiar gato", otro_pelaje.emit))
	_opciones.add_child(_boton("Calidad", otra_calidad.emit))
	_opciones.add_child(_boton("Volver al inicio", volver_al_inicio.emit))
	_opciones.hide()
	_lista.add_child(_opciones)
	for texto: Label in [_medidas, _aviso]:
		texto.add_theme_constant_override("outline_size", 8)
		texto.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
		add_child(texto)
	add_child(_lista)


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_medidas.position = Vector2(48, 20)
	_aviso.set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
	_aviso.position.y = 96
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.grow_horizontal = GROW_DIRECTION_BOTH
	_lista.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)
	_lista.offset_left = -ANCHO - 40
	_lista.offset_right = -40
	_lista.offset_top = 20


func mostrar_medidas(texto: String) -> void:
	_medidas.text = texto


func avisar(texto: String) -> void:
	_aviso.text = texto
	var espera := create_tween()
	espera.tween_interval(SEGUNDOS_AVISO)
	espera.tween_callback(_aviso.set_text.bind(""))


func _alternar_opciones() -> void:
	_opciones.visible = not _opciones.visible


func _boton(texto: String, accion: Callable) -> Button:
	var boton := Button.new()
	boton.text = texto
	boton.focus_mode = FOCUS_NONE
	boton.custom_minimum_size = Vector2(ANCHO, 56)
	boton.pressed.connect(accion)
	return boton
