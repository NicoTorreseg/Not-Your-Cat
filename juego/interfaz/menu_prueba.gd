class_name MenuPrueba
extends VBoxContainer
## Herramientas para quien prueba el juego. No va a estar en la version final.

signal algo_anda_mal
signal otra_calidad

const ANCHO := 210.0
const AIRE := 8

## Se abren hacia el costado: para abajo taparian los botones del gato.
var _opciones := HBoxContainer.new()


func _init() -> void:
	add_theme_constant_override("separation", AIRE)
	var informe := Estilo.boton("Algo anda mal", algo_anda_mal.emit, ANCHO)
	informe.size_flags_horizontal = SIZE_SHRINK_END
	add_child(informe)
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_END
	for caja: HBoxContainer in [fila, _opciones]:
		caja.add_theme_constant_override("separation", AIRE)
		caja.mouse_filter = MOUSE_FILTER_IGNORE
	mouse_filter = MOUSE_FILTER_IGNORE
	_opciones.add_child(Estilo.boton("Calidad", otra_calidad.emit, ANCHO))
	_opciones.hide()
	fila.add_child(_opciones)
	fila.add_child(Estilo.boton("Opciones", _alternar_opciones, ANCHO))
	add_child(fila)


## Agrega una opcion propia de la partida, como salir al menu. Al elegirla se cierran.
func agregar(texto: String, accion: Callable) -> void:
	var elegir := func() -> void:
		_opciones.hide()
		accion.call()
	_opciones.add_child(Estilo.boton(texto, elegir, ANCHO))


func _alternar_opciones() -> void:
	_opciones.visible = not _opciones.visible
