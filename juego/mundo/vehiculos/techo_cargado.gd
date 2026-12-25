class_name TechoCargado
extends Node
## Las cosas que viajan arriba de un vehiculo. Se mueven con el hasta que alguien se las lleva;
## al rato aparecen otra vez, para que siempre haya que tirar.

const VUELVE := 6.0

@export var vehiculo: Vehiculo
@export var cosas: Array[Objeto] = []

var _lugares: Array[Transform3D] = []
var _arriba: Array[bool] = []
var _afuera: Array[float] = []


## Los lugares se toman de como esta armada la escena: cada cosa sobre el vehiculo en su inicio.
func preparar() -> void:
	for cosa in cosas:
		_lugares.append(vehiculo.global_transform.affine_inverse() * cosa.global_transform)
		_arriba.append(true)
		_afuera.append(0.0)
		cosa.viajar_en(cosa.global_transform)


func quedan() -> Array[Objeto]:
	return cosas.filter(func(cosa: Objeto) -> bool: return Agarrable.de(cosa).libre())


func paso(delta: float) -> void:
	for i in cosas.size():
		var suelta := Agarrable.de(cosas[i]).libre()
		if _arriba[i] and suelta:
			cosas[i].viajar_en(vehiculo.global_transform * _lugares[i])
			continue
		_arriba[i] = false
		_afuera[i] = _afuera[i] + delta if suelta else 0.0
		if _afuera[i] > VUELVE:
			_arriba[i] = true
			_afuera[i] = 0.0
			cosas[i].reset_physics_interpolation()
