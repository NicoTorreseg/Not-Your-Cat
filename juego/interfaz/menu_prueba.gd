class_name MenuPrueba
extends VBoxContainer
## Herramientas para quien prueba el juego. No va a estar en la version final.

signal algo_anda_mal
signal otra_calidad

const ANCHO := 210.0
const AIRE := 8

## Se abren hacia el costado y de a dos: en fila taparian la fama; para abajo, los botones.
var _opciones := GridContainer.new()


func _init() -> void:
	add_theme_constant_override("separation", AIRE)
	var informe := Estilo.boton("menu.informe", algo_anda_mal.emit, ANCHO)
	informe.size_flags_horizontal = SIZE_SHRINK_END
	add_child(informe)
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_END
	fila.add_theme_constant_override("separation", AIRE)
	fila.mouse_filter = MOUSE_FILTER_IGNORE
	_opciones.columns = 2
	_opciones.add_theme_constant_override("h_separation", AIRE)
	_opciones.add_theme_constant_override("v_separation", AIRE)
	_opciones.mouse_filter = MOUSE_FILTER_IGNORE
	mouse_filter = MOUSE_FILTER_IGNORE
	_opciones.add_child(Estilo.boton("menu.calidad", otra_calidad.emit, ANCHO))
	_opciones.hide()
	fila.add_child(_opciones)
	var abrir := Estilo.boton("menu.opciones", _alternar_opciones, ANCHO)
	abrir.size_flags_vertical = SIZE_SHRINK_BEGIN
	fila.add_child(abrir)
	add_child(fila)


## Agrega una opcion propia de la partida, como salir al menu. Al elegirla se cierran.
func agregar(texto: String, accion: Callable) -> void:
	var elegir := func() -> void:
		_opciones.hide()
		accion.call()
	_opciones.add_child(Estilo.boton(texto, elegir, ANCHO))


func _alternar_opciones() -> void:
	_opciones.visible = not _opciones.visible
