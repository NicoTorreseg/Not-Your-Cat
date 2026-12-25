class_name Trayecto
extends Node3D
## Por donde va un vehiculo: una vuelta cerrada con las esquinas redondeadas.

const CADA := 0.2

@export var esquinas := PackedVector3Array()
@export var radio := 3.0

var _puntos := PackedVector3Array()
var _largos := PackedFloat32Array()


func _ready() -> void:
	_armar()


func largo() -> float:
	return _largos[-1]


## El lugar a tantos metros del comienzo, mirando hacia donde sigue.
func lugar(metros: float) -> Transform3D:
	var aca := _punto(metros)
	var hacia := _punto(metros + CADA) - _punto(metros - CADA)
	return Transform3D(Basis(Vector3.UP, atan2(hacia.x, hacia.z)), aca)


## A cuantos metros del comienzo queda el punto de la vuelta mas cercano a ese lugar.
func metros_de(donde: Vector3) -> float:
	var mejor := INF
	var metros := 0.0
	for i in range(1, _puntos.size()):
		var cerca := Geometry3D.get_closest_point_to_segment(donde, _puntos[i - 1], _puntos[i])
		var lejos := cerca.distance_squared_to(donde)
		if lejos < mejor:
			mejor = lejos
			metros = _largos[i - 1] + cerca.distance_to(_puntos[i - 1])
	return metros


## Cuantos metros hay que andar, siguiendo la vuelta, para ir de un punto al otro.
func falta(desde: float, hasta: float) -> float:
	return fposmod(hasta - desde, largo())


func _armar() -> void:
	_puntos.clear()
	var cuantas := esquinas.size()
	for i in cuantas:
		var aca := global_transform * esquinas[i]
		var antes := global_transform * esquinas[(i - 1 + cuantas) % cuantas]
		var despues := global_transform * esquinas[(i + 1) % cuantas]
		_doblar(aca, (antes - aca).normalized(), (despues - aca).normalized())
	_puntos.append(_puntos[0])
	_largos = PackedFloat32Array([0.0])
	for i in range(1, _puntos.size()):
		_largos.append(_largos[-1] + _puntos[i].distance_to(_puntos[i - 1]))


## Un arco de circulo entre las dos rectas de una esquina a noventa grados.
func _doblar(esquina: Vector3, atras: Vector3, adelante: Vector3) -> void:
	var centro := esquina + (atras + adelante) * radio
	var pasos := ceili(PI * 0.5 * radio / CADA)
	for i in pasos + 1:
		var angulo := PI * 0.5 * i / pasos
		_puntos.append(centro - adelante * radio * cos(angulo) - atras * radio * sin(angulo))


func _punto(metros: float) -> Vector3:
	var falta_llegar := fposmod(metros, largo())
	var i := clampi(_largos.bsearch(falta_llegar), 1, _puntos.size() - 1)
	var tramo := _largos[i] - _largos[i - 1]
	return _puntos[i - 1].lerp(_puntos[i], (falta_llegar - _largos[i - 1]) / maxf(tramo, 0.0001))
