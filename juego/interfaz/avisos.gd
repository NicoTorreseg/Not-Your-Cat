class_name Avisos
extends VBoxContainer
## Carteles que aparecen arriba y se van solos. Si hay muchos juntos, hacen fila: taparian al
## gato justo cuando esta corriendo.

const SEGUNDOS := 3.6
## Un texto largo se queda mas tiempo y se parte en renglones.
const LETRAS_POR_SEGUNDO := 17.0
const LETRAS_RENGLON := 62
const ANCHO := 640.0
const MAXIMO := 2

var _a_la_vista := 0
var _en_fila: Array[PackedStringArray] = []


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	alignment = BoxContainer.ALIGNMENT_BEGIN
	add_theme_constant_override("separation", 10)


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
	grow_horizontal = GROW_DIRECTION_BOTH
	offset_top = 64


func mostrar(titulo: String, detalle := "") -> void:
	if _a_la_vista >= MAXIMO:
		_en_fila.append(PackedStringArray([titulo, detalle]))
		return
	_a_la_vista += 1
	detalle = tr(detalle)
	var cartel := PanelContainer.new()
	cartel.mouse_filter = MOUSE_FILTER_IGNORE
	cartel.size_flags_horizontal = SIZE_SHRINK_CENTER
	var texto := VBoxContainer.new()
	texto.mouse_filter = MOUSE_FILTER_IGNORE
	cartel.add_child(texto)
	_agregar(texto, Estilo.texto(titulo, 26))
	if not detalle.is_empty():
		var chico := Estilo.texto(detalle, 19, Estilo.SUAVE)
		if detalle.length() > LETRAS_RENGLON and not detalle.contains("\n"):
			chico.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			chico.custom_minimum_size.x = ANCHO
		_agregar(texto, chico)
	add_child(cartel)
	_animar(cartel, maxf(SEGUNDOS, detalle.length() / LETRAS_POR_SEGUNDO))


func _agregar(donde: Container, etiqueta: Label) -> void:
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	donde.add_child(etiqueta)


func _animar(cartel: Control, segundos: float) -> void:
	cartel.modulate.a = 0.0
	var animacion := cartel.create_tween()
	animacion.tween_property(cartel, "modulate:a", 1.0, 0.18)
	animacion.tween_interval(segundos)
	animacion.tween_property(cartel, "modulate:a", 0.0, 0.4)
	animacion.tween_callback(_quitar.bind(cartel))


func _quitar(cartel: Control) -> void:
	cartel.queue_free()
	_a_la_vista -= 1
	if not _en_fila.is_empty():
		var proximo: PackedStringArray = _en_fila.pop_front()
		mostrar(proximo[0], proximo[1])
