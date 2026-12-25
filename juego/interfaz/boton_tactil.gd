class_name BotonTactil
extends Control
## Boton redondo que aprieta una accion de entrada. Escucha cada dedo por separado, asi
## funciona mientras otro dedo maneja el joystick.

const FONDO := Color(0.08, 0.10, 0.16, 0.42)
const FONDO_APRETADO := Color(1.0, 0.82, 0.45, 0.75)
const BORDE := Color(1, 1, 1, 0.65)
const FONDO_DESTACADO := Color(0.95, 0.62, 0.30, 0.82)
const NINGUNO := -1

var _accion: StringName
var _texto: String
var _dedo := NINGUNO
var _fondo := FONDO


func _init(accion: StringName, texto: String, diametro: float) -> void:
	_accion = accion
	_texto = texto
	custom_minimum_size = Vector2.ONE * diametro
	size = custom_minimum_size


## Para el boton que aparece solo cuando sirve.
func destacar() -> void:
	_fondo = FONDO_DESTACADO


func escribir(nuevo: String) -> void:
	if nuevo != _texto:
		_texto = nuevo
		queue_redraw()


func texto() -> String:
	return _texto


func _gui_input(evento: InputEvent) -> void:
	var toque := evento as InputEventScreenTouch
	if toque == null:
		return
	accept_event()
	if toque.pressed and _dedo == NINGUNO:
		_dedo = toque.index
		Input.action_press(_accion)
	elif not toque.pressed and toque.index == _dedo:
		_soltar()
	queue_redraw()


## Si la pantalla se va de foco con el dedo apoyado, el boton no puede quedar trabado.
func _notification(que: int) -> void:
	var se_oculto := que == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree()
	if se_oculto or que in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_EXIT_TREE]:
		_soltar()
	if que == NOTIFICATION_TRANSLATION_CHANGED:
		queue_redraw()


func _has_point(punto: Vector2) -> bool:
	return punto.distance_to(size * 0.5) <= size.x * 0.55


func _draw() -> void:
	var radio := size.x * 0.5
	var fondo := _fondo if _dedo == NINGUNO else FONDO_APRETADO
	draw_circle(size * 0.5, radio, fondo)
	draw_arc(size * 0.5, radio - 2.0, 0.0, TAU, 48, BORDE, 3.0, true)
	var letra := get_theme_default_font()
	var cuerpo := int(size.x * 0.19)
	var alto := size.y * 0.5 + cuerpo * 0.35
	draw_string(letra, Vector2(0, alto), tr(_texto), HORIZONTAL_ALIGNMENT_CENTER, size.x, cuerpo)


func _soltar() -> void:
	if _dedo == NINGUNO:
		return
	_dedo = NINGUNO
	Input.action_release(_accion)
	queue_redraw()
