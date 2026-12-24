class_name MenuPrueba
extends VBoxContainer
## Herramientas para quien prueba el juego. No va a estar en la version final.

signal algo_anda_mal
signal otra_calidad
signal volver_al_inicio

const ANCHO := 210.0

var _opciones := VBoxContainer.new()


func _init() -> void:
	add_theme_constant_override("separation", 8)
	add_child(Estilo.boton("Algo anda mal", algo_anda_mal.emit, ANCHO))
	add_child(Estilo.boton("Opciones", _alternar_opciones, ANCHO))
	_opciones.add_child(Estilo.boton("Calidad", otra_calidad.emit, ANCHO))
	_opciones.add_child(Estilo.boton("Volver al inicio", volver_al_inicio.emit, ANCHO))
	_opciones.hide()
	add_child(_opciones)


## Agrega una opcion propia de la partida, como salir al menu.
func agregar(texto: String, accion: Callable) -> void:
	_opciones.add_child(Estilo.boton(texto, accion, ANCHO))


func _alternar_opciones() -> void:
	_opciones.visible = not _opciones.visible
