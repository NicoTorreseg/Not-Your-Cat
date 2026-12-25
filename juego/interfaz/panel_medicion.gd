class_name PanelMedicion
extends PanelContainer
## Lo que se ve mientras se mide el celular, y la tabla del final para sacarle una captura.

signal cerrado

const COLUMNAS := 5
const TITULOS: Array[String] = [
	"medir.paso", "medir.fps", "medir.juego", "medir.dibujo", "medir.placa"
]

var _estado := Estilo.texto("", 24)
var _tabla := GridContainer.new()
var _volver := Estilo.boton("portada.volver", cerrado.emit)


func _init() -> void:
	theme = Estilo.tema()
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 10)
	add_child(columna)
	columna.add_child(_estado)
	_tabla.columns = COLUMNAS
	_tabla.add_theme_constant_override("h_separation", 28)
	columna.add_child(_tabla)
	columna.add_child(_volver)
	_volver.hide()
	_agregar(TITULOS)


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_TOP_LEFT, PRESET_MODE_MINSIZE, 20)


func avanzar(numero: int, total: int, que: String) -> void:
	_estado.text = tr("medir.avance") % [numero, total, tr(que)]


func anotar(que: String, valores: Array[float]) -> void:
	var renglon: Array[String] = [que]
	for valor in valores:
		renglon.append("%.0f" % valor if valor >= 20.0 else "%.1f" % valor)
	_agregar(renglon)


func terminar(celular: String) -> void:
	_estado.text = tr("medir.listo") % celular
	_volver.show()


func _agregar(renglon: Array[String]) -> void:
	for dato in renglon:
		_tabla.add_child(Estilo.texto(dato, 18))
