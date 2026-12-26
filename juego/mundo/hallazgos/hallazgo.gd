class_name Hallazgo
extends Node3D
## Una prenda escondida. Gira despacio en su lugar con una columna de luz para que se la vea de
## lejos, y se la lleva el primer gato que la toca.

signal sucedio(hecho: Hecho)

const ALCANCE := 0.55
const ALTURA := 0.32
const VAIVEN := 0.05
const GIRO := 1.1
const LUZ := preload("res://mundo/hallazgos/brillo.gdshader")
const MEDIDA_LUZ := Vector2(0.5, 2.6)

## La clave de datos/accesorios.json.
@export var prenda := &""
@export var modelo: PackedScene

var _pieza := Node3D.new()
var _tiempo := 0.0


func _ready() -> void:
	add_child(_pieza)
	if modelo != null:
		_pieza.add_child(modelo.instantiate())
	var columna := MeshInstance3D.new()
	var plano := QuadMesh.new()
	plano.size = MEDIDA_LUZ
	var material := ShaderMaterial.new()
	material.shader = LUZ
	plano.material = material
	columna.mesh = plano
	columna.position.y = MEDIDA_LUZ.y * 0.5
	columna.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(columna)


func _process(delta: float) -> void:
	_tiempo += delta
	_pieza.rotation.y = _tiempo * GIRO
	_pieza.position.y = ALTURA + VAIVEN * sin(_tiempo * 2.0)


## Se fija si ese gato la esta tocando.
func revisar(quien: int, lugar: Vector3) -> void:
	if visible and lugar.distance_to(global_position) < ALCANCE:
		guardar()
		sucedio.emit(Hecho.crear(Hecho.Tipo.HALLO, quien, prenda, global_position))


## Ya la tiene: no se muestra mas.
func guardar() -> void:
	hide()
	set_process(false)
