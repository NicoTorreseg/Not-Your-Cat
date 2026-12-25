class_name ReflejoObjeto
extends RefCounted
## Solo en el celular invitado: el objeto no decide nada, va donde dice el anfitrion. Llegan 20
## lugares por segundo y se ven 60 cuadros, asi que se acerca de a poco para no ir a saltos.

const LEJOS := 1.5
const POR_PASO := 0.3

var _objeto: RigidBody3D
var _destino: FotoObjeto


func _init(objeto: RigidBody3D) -> void:
	_objeto = objeto


func ir_a(foto: FotoObjeto) -> void:
	_objeto.freeze = true
	_destino = foto


func acercarse() -> void:
	if _destino == null:
		return
	var lugar := _destino.lugar()
	if _objeto.global_position.distance_to(lugar.origin) > LEJOS:
		_objeto.global_transform = lugar
		_objeto.reset_physics_interpolation()
	else:
		_objeto.global_transform = _objeto.global_transform.interpolate_with(lugar, POR_PASO)
