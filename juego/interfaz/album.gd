class_name Album
extends PanelContainer
## La lista de travesuras, con pistas de las que faltan, y lo que los vecinos le contaron.

signal cerrado

const MEDIDA := Vector2(880, 600)

var _lista := VBoxContainer.new()
var _resumen := Estilo.texto("", 20, Estilo.SUAVE)


func _init() -> void:
	custom_minimum_size = MEDIDA
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 12)
	add_child(columna)
	var titulo := HBoxContainer.new()
	var nombre := Estilo.texto("Álbum de travesuras", 32)
	nombre.size_flags_horizontal = SIZE_EXPAND_FILL
	titulo.add_child(nombre)
	titulo.add_child(Estilo.boton("Cerrar", cerrado.emit, 130))
	columna.add_child(titulo)
	columna.add_child(_resumen)
	var rollo := ScrollContainer.new()
	rollo.size_flags_vertical = SIZE_EXPAND_FILL
	rollo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_lista.size_flags_horizontal = SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 8)
	rollo.add_child(_lista)
	columna.add_child(rollo)


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_CENTER)


func mostrar(travesuras: Array[DatosTravesura], progreso: Progreso) -> void:
	for viejo in _lista.get_children():
		viejo.queue_free()
	var valores := [progreso.distintas(), travesuras.size(), progreso.fama]
	_resumen.text = "%d de %d   ·   Fama %d" % valores
	for travesura in travesuras:
		_lista.add_child(_renglon(travesura, progreso.travesuras.get(travesura.clave, 0)))
	show()


func contar_recuerdos(vecinos: Array[DatosVecino], progreso: Progreso) -> void:
	_lista.add_child(Estilo.texto("Lo que recuerdan de ella", 26))
	for vecino in vecinos:
		var lo_conto := vecino.modelo in progreso.recuerdos
		var titulo := vecino.nombre if lo_conto else "¿?"
		var pista := "%s sabe algo. Hacé que se encariñe con vos." % vecino.nombre
		_lista.add_child(_fila(titulo, vecino.recuerdo if lo_conto else pista, lo_conto))


func _renglon(travesura: DatosTravesura, veces: int) -> Control:
	var titulo := travesura.nombre if veces > 0 else "¿?"
	var fila := _fila(titulo, travesura.pista, veces > 0)
	if veces > 1:
		fila.add_child(Estilo.texto("×%d" % veces, 22, Estilo.SUAVE))
	return fila


func _fila(titulo: String, detalle: String, hecho: bool) -> Control:
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 16)
	var marca := Panel.new()
	marca.custom_minimum_size = Vector2(26, 26)
	marca.size_flags_vertical = SIZE_SHRINK_CENTER
	var color := Estilo.HECHO if hecho else Estilo.PAPEL.darkened(0.14)
	marca.add_theme_stylebox_override("panel", Estilo.caja(color, 0))
	fila.add_child(marca)
	var textos := VBoxContainer.new()
	textos.size_flags_horizontal = SIZE_EXPAND_FILL
	textos.add_child(Estilo.texto(titulo, 23))
	var texto := Estilo.texto(detalle, 18, Estilo.SUAVE)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	textos.add_child(texto)
	fila.add_child(textos)
	return fila
