class_name FotoRota
extends Control
## La foto de la mujer del farol, con los pedazos que ya se encontraron. La imagen la saca otro.

const SOMBREADOR := preload("res://interfaz/foto_rota.gdshader")
const MEDIDA := Vector2(620, 430)
const ENTRA := 0.45
const INCLINADA := -0.035

var _papel := TextureRect.new()
var _material := ShaderMaterial.new()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_material.shader = SOMBREADOR
	_papel.material = _material
	_papel.mouse_filter = MOUSE_FILTER_IGNORE
	_papel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_papel.size = MEDIDA
	_papel.pivot_offset = MEDIDA * 0.5
	_papel.rotation = INCLINADA
	add_child(_papel)
	hide()


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)


## `pedazos`: de 0, solo lo que estaba en la pared, a 4, entera.
func mostrar(imagen: Texture2D, pedazos: int) -> void:
	_papel.texture = imagen
	_papel.position = Vector2((size.x - MEDIDA.x) * 0.5, 24.0)
	_material.set_shader_parameter("pedazos", pedazos)
	show()
	modulate.a = 0.0
	_papel.scale = Vector2.ONE * 1.12
	var entra := create_tween().set_parallel()
	entra.tween_property(self, "modulate:a", 1.0, ENTRA)
	entra.tween_property(_papel, "scale", Vector2.ONE, ENTRA).set_trans(Tween.TRANS_BACK)


func guardar() -> void:
	var sale := create_tween()
	sale.tween_property(self, "modulate:a", 0.0, ENTRA)
	sale.tween_callback(hide)
