class_name RegistroTravesuras
extends RefCounted
## Cuenta los hechos y avisa que travesuras se completaron.

var _reglas: Array[DatosTravesura] = []
var _cuentas: Dictionary[String, int] = {}


func _init(reglas: Array[DatosTravesura]) -> void:
	_reglas = reglas


func anotar(hecho: Hecho) -> Array[DatosTravesura]:
	var cumplidas: Array[DatosTravesura] = []
	if hecho.quien == 0:
		return cumplidas
	for regla in _reglas:
		if regla.hecho != hecho.tipo or regla.sobre != hecho.que:
			continue
		_cuentas[regla.clave] = _cuentas.get(regla.clave, 0) + 1
		if _cuentas[regla.clave] >= regla.veces:
			_cuentas[regla.clave] = 0
			cumplidas.append(regla)
	return cumplidas
