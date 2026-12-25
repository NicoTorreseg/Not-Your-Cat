class_name Rastro
extends RefCounted
## Por donde paso un gato y hace cuanto. Lo siguen los perros con la nariz.

const DURA := 6.0
## Metros entre huella y huella.
const CADA := 0.35

var _lugares := PackedVector3Array()
var _edades := PackedFloat32Array()


func pasar_tiempo(delta: float) -> void:
	for i in _edades.size():
		_edades[i] += delta
	while not _edades.is_empty() and _edades[0] > DURA:
		_edades.remove_at(0)
		_lugares.remove_at(0)


func pisar(lugar: Vector3) -> void:
	if not _lugares.is_empty() and _lugares[-1].distance_to(lugar) < CADA:
		# Quieto en un lugar, el olor de ahi se mantiene fresco.
		_edades[-1] = 0.0
		return
	_lugares.append(lugar)
	_edades.append(0.0)


## Paso por el agua: lo de antes ya no sirve para encontrarlo.
func cortar() -> void:
	_lugares.clear()
	_edades.clear()


func hay() -> bool:
	return not _lugares.is_empty()


## La huella mas fresca que se huele desde ahi, o INF si no hay ninguna.
func oler(desde: Vector3, alcance: float) -> Vector3:
	for i in range(_lugares.size() - 1, -1, -1):
		if _lugares[i].distance_to(desde) < alcance:
			return _lugares[i]
	return Vector3.INF


## Adonde sigue el rastro despues de esa huella; la misma si es la ultima.
func sigue(huella: Vector3) -> Vector3:
	var cual := _lugares.find(huella)
	return _lugares[mini(cual + 1, _lugares.size() - 1)] if cual >= 0 else Vector3.INF
