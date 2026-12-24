@tool
class_name Bloque
extends StaticBody3D
## Pieza para armar lugares: se ve y se choca. Las medidas y el color se tocan en el editor.

enum Forma { CAJA, TECHO }

const SOMBREADOR := preload("res://mundo/bloque.gdshader")

## Un bloque mas fino que esto en dos de sus lados no frena la camara.
const ANCHO_QUE_TAPA := 0.6

static var _materiales: Dictionary[Color, ShaderMaterial] = {}

@export var forma := Forma.CAJA:
	set(valor):
		forma = valor
		_rehacer()
@export var medida := Vector3.ONE:
	set(valor):
		medida = valor
		_rehacer()
@export var color := Color("b8a78c"):
	set(valor):
		color = valor
		_rehacer()

var _malla := MeshInstance3D.new()
var _choque := CollisionShape3D.new()


func _init() -> void:
	add_child(_malla, false, INTERNAL_MODE_FRONT)
	add_child(_choque, false, INTERNAL_MODE_FRONT)


func _ready() -> void:
	_rehacer()


## Queda solo el choque, para quien trae su propio modelo.
func ocultar_caja() -> void:
	_malla.hide()


func _rehacer() -> void:
	if not is_node_ready():
		return
	if forma == Forma.TECHO:
		_hacer_techo()
	else:
		_hacer_caja()
	_malla.material_override = _material()
	collision_layer = Tipos.Capa.MUNDO
	if _tapa_la_vista():
		collision_layer |= Tipos.Capa.CAMARA


func _tapa_la_vista() -> bool:
	var lados: Array[float] = [medida.x, medida.y, medida.z]
	lados.sort()
	return lados[1] > ANCHO_QUE_TAPA


func _hacer_caja() -> void:
	var caja := BoxMesh.new()
	caja.size = medida
	_malla.mesh = caja
	var choque := BoxShape3D.new()
	choque.size = medida
	_choque.shape = choque


func _hacer_techo() -> void:
	var prisma := PrismMesh.new()
	prisma.size = medida
	_malla.mesh = prisma
	_choque.shape = prisma.create_convex_shape()


## Los bloques del mismo color comparten material: el celular dibuja menos tandas.
func _material() -> ShaderMaterial:
	if not _materiales.has(color):
		var nuevo := ShaderMaterial.new()
		nuevo.shader = SOMBREADOR
		nuevo.set_shader_parameter("color", color)
		_materiales[color] = nuevo
	return _materiales[color]
