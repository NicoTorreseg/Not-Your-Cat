@tool
class_name Rincon
extends Area3D
## Un lugar donde estar tiene efecto: una cama, un escondite, un charco o algo que el vecino cuida.

enum Tipo { CAMA, ESCONDITE, TRAVESURA, CHARCO }

@export var tipo := Tipo.TRAVESURA
@export var nombre := &""
## Cuanto hay que andar adentro para que cuente como travesura.
@export var metros := 1.5
@export var medida := Vector3.ONE:
	set(valor):
		medida = valor
		_forma.size = valor

var _forma := BoxShape3D.new()


func _init() -> void:
	collision_layer = Tipos.Capa.RINCONES
	collision_mask = 0
	monitoring = false
	var choque := CollisionShape3D.new()
	choque.shape = _forma
	add_child(choque, false, INTERNAL_MODE_FRONT)
