class_name Vestidor
extends PanelContainer
## Elegir pelaje y accesorio. Lo que todavia no se gano muestra cuanta fama falta.

signal cerrado
signal eligio(pelaje: String, accesorio: String)

const MEDIDA := Vector2(880, 520)

var _pelajes := HFlowContainer.new()
var _accesorios := HFlowContainer.new()
var _pelaje := ""
var _accesorio := ""


func _init() -> void:
	custom_minimum_size = MEDIDA
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 14)
	add_child(columna)
	var titulo := HBoxContainer.new()
	var nombre := Estilo.texto("menu.vestidor", 32)
	nombre.size_flags_horizontal = SIZE_EXPAND_FILL
	titulo.add_child(nombre)
	titulo.add_child(Estilo.boton("menu.cerrar", cerrado.emit, 130))
	columna.add_child(titulo)
	columna.add_child(Estilo.texto("vestidor.pelaje", 22, Estilo.SUAVE))
	columna.add_child(_pelajes)
	columna.add_child(Estilo.texto("vestidor.accesorio", 22, Estilo.SUAVE))
	columna.add_child(_accesorios)


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_CENTER)


func mostrar(
	pelajes: Dictionary[String, Pelaje],
	accesorios: Dictionary[String, DatosAccesorio],
	progreso: Progreso
) -> void:
	_pelaje = progreso.pelaje
	_accesorio = progreso.accesorio
	_vaciar()
	for clave in pelajes:
		_pelajes.add_child(_opcion(pelajes[clave].nombre, clave == _pelaje, _elegir_pelaje, clave))
	_accesorios.add_child(_opcion("vestidor.nada", _accesorio.is_empty(), _elegir_accesorio, ""))
	for clave in accesorios:
		var datos := accesorios[clave]
		var tiene := progreso.tiene_prenda(clave, datos)
		var texto := datos.nombre if tiene else _que_falta(datos)
		var boton := _opcion(texto, clave == _accesorio, _elegir_accesorio, clave)
		boton.disabled = not tiene
		_accesorios.add_child(boton)
	show()


func _que_falta(datos: DatosAccesorio) -> String:
	return "vestidor.escondido" if datos.escondido else tr("vestidor.falta_fama") % datos.fama


func _elegir_pelaje(clave: String) -> void:
	_pelaje = clave
	eligio.emit(_pelaje, _accesorio)


func _elegir_accesorio(clave: String) -> void:
	_accesorio = clave
	eligio.emit(_pelaje, _accesorio)


func _opcion(texto: String, elegida: bool, accion: Callable, clave: String) -> Button:
	var boton := Estilo.boton(texto, accion.bind(clave), 190)
	if elegida:
		boton.add_theme_stylebox_override("normal", Estilo.caja(Estilo.ACENTO))
	return boton


func _vaciar() -> void:
	for fila: Container in [_pelajes, _accesorios]:
		for viejo in fila.get_children():
			viejo.queue_free()
