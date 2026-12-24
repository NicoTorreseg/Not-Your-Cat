class_name Estilo
extends RefCounted
## Colores y formas de toda la interfaz, en un solo lugar.

const TINTA := Color("2b2430")
const PAPEL := Color("fbf3e4")
const ACENTO := Color("f2a65a")
const SUAVE := Color("8c7f86")
const HECHO := Color("6fa055")
const NOCHE := Color(0.10, 0.08, 0.16, 0.62)
const REDONDEO := 18


static func tema() -> Theme:
	var tema_nuevo := Theme.new()
	tema_nuevo.default_font_size = 22
	tema_nuevo.set_color("font_color", "Label", TINTA)
	for estado: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		tema_nuevo.set_color(estado, "Button", TINTA)
	tema_nuevo.set_color("font_disabled_color", "Button", SUAVE)
	tema_nuevo.set_stylebox("normal", "Button", caja(PAPEL))
	tema_nuevo.set_stylebox("hover", "Button", caja(PAPEL))
	tema_nuevo.set_stylebox("pressed", "Button", caja(ACENTO))
	tema_nuevo.set_stylebox("disabled", "Button", caja(PAPEL.darkened(0.12)))
	tema_nuevo.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	tema_nuevo.set_stylebox("panel", "PanelContainer", caja(PAPEL, 22))
	return tema_nuevo


static func caja(color: Color, aire := 12) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = color
	estilo.set_corner_radius_all(REDONDEO)
	estilo.set_content_margin_all(aire)
	estilo.shadow_color = Color(0, 0, 0, 0.18)
	estilo.shadow_size = 5
	estilo.shadow_offset = Vector2(0, 3)
	return estilo


static func texto(contenido: String, tamano := 22, color := TINTA) -> Label:
	var etiqueta := Label.new()
	etiqueta.text = contenido
	etiqueta.add_theme_font_size_override("font_size", tamano)
	etiqueta.add_theme_color_override("font_color", color)
	return etiqueta


## Letra clara con borde, para escribir encima del juego.
static func texto_sobre_juego(tamano := 22) -> Label:
	var etiqueta := texto("", tamano, Color.WHITE)
	etiqueta.add_theme_constant_override("outline_size", 8)
	etiqueta.add_theme_color_override("font_outline_color", Color(0.1, 0.08, 0.14, 0.75))
	return etiqueta


static func boton(contenido: String, accion: Callable, ancho := 220.0) -> Button:
	var nuevo := Button.new()
	nuevo.text = contenido
	nuevo.focus_mode = Control.FOCUS_NONE
	nuevo.custom_minimum_size = Vector2(ancho, 60)
	nuevo.pressed.connect(accion)
	return nuevo
