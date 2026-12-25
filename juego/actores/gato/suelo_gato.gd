class_name SueloGato
extends RefCounted
## Que tiene el gato debajo de las patas y hacia donde lo lleva.

## Rapidez con la que se baja de la cabeza de un vecino.
const BAJARSE := 1.5

var _gato: CharacterBody3D
## Lo ultimo que piso. En algunos pasos la fisica no avisa que lo esta tocando.
var _pisa: CollisionObject3D


func _init(gato: CharacterBody3D) -> void:
	_gato = gato


## Hacia donde lo lleva la pendiente. En madera, tejas y piedra tallada las unas agarran; en
## tierra y rocas, que declaran cuanta friccion tienen, no tanto.
func resbalon() -> Vector3:
	if not _gato.is_on_floor():
		return Vector3.ZERO
	_mirar_abajo()
	if _pisa is CuerpoVecino:
		# Nadie se queda parado en la cabeza de otro.
		var afuera: Vector3 = _gato.global_position - _pisa.global_position
		return Vector3(afuera.x, 0.0, afuera.z + 0.01).normalized() * BAJARSE
	if _pisa is StaticBody3D and _pisa.physics_material_override != null:
		var agarre: float = _pisa.physics_material_override.friction
		return CalculoMovimiento.resbalon(_gato.get_floor_normal(), agarre)
	return Vector3.ZERO


func _mirar_abajo() -> void:
	for i in _gato.get_slide_collision_count():
		var choque := _gato.get_slide_collision(i)
		if choque.get_normal().y > cos(_gato.floor_max_angle):
			_pisa = choque.get_collider()
