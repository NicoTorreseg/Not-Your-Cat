class_name Portada
extends Control
## La primera pantalla: seguir, empezar o jugar con alguien.

signal eligio_seguir
signal eligio_nueva
signal eligio_crear
signal eligio_buscar
signal eligio_partida(direccion: String)
signal cancelo

const ANCHO := 340.0

var _columna := VBoxContainer.new()
var _estado := Estilo.texto_sobre_juego(22)
var _hay_guardada: bool


func _init(hay_guardada: bool) -> void:
	_hay_guardada = hay_guardada
	theme = Estilo.tema()
	mouse_filter = MOUSE_FILTER_IGNORE
	var titulo := Estilo.texto_sobre_juego(84)
	titulo.text = "Not Your Cat"
	titulo.add_theme_constant_override("outline_size", 18)
	titulo.position = Vector2(70, 60)
	add_child(titulo)
	_columna.position = Vector2(76, 210)
	_columna.add_theme_constant_override("separation", 14)
	add_child(_columna)
	_estado.position = Vector2(80, 170)
	add_child(_estado)
	mostrar_inicio()


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)


func mostrar_inicio() -> void:
	_vaciar("")
	if _hay_guardada:
		_agregar("Seguir jugando", eligio_seguir.emit)
	_agregar("Partida nueva", _confirmar_nueva if _hay_guardada else eligio_nueva.emit)
	_agregar("Jugar con alguien", _mostrar_compania)


func mostrar_buscando() -> void:
	_vaciar("Buscando partidas en este wifi…")
	_agregar("Volver", _cancelar)


func mostrar_encontradas(partidas: Dictionary[String, String]) -> void:
	_vaciar("Partidas en este wifi")
	for direccion in partidas:
		_agregar(partidas[direccion], eligio_partida.emit.bind(direccion))
	_agregar("Volver", _cancelar)


func mostrar_error(texto: String) -> void:
	_vaciar(texto)
	_agregar("Buscar de nuevo", eligio_buscar.emit)
	_agregar("Volver", _cancelar)


func _mostrar_compania() -> void:
	_vaciar("Los dos celulares tienen que estar en el mismo wifi")
	_agregar("Crear partida", eligio_crear.emit)
	_agregar("Buscar partida", eligio_buscar.emit)
	_agregar("Volver", mostrar_inicio)


func _confirmar_nueva() -> void:
	_vaciar("Se borra lo que llevás hecho")
	_agregar("Empezar de cero", eligio_nueva.emit)
	_agregar("Volver", mostrar_inicio)


func _cancelar() -> void:
	cancelo.emit()
	mostrar_inicio()


func _agregar(texto: String, accion: Callable) -> void:
	_columna.add_child(Estilo.boton(texto, accion, ANCHO))


func _vaciar(estado: String) -> void:
	_estado.text = estado
	for viejo in _columna.get_children():
		viejo.queue_free()
