class_name AccionGesto
extends Estado
## Cualquier gesto con principio y fin. Un gesto nuevo es un bloque en datos/acciones.json.

var _gato: Gato
var _datos: DatosAccion
var _tiempo := 0.0


func _init(gato: Gato, datos: DatosAccion) -> void:
	_gato = gato
	_datos = datos


func entrar() -> void:
	_tiempo = 0.0


func paso(_intencion: Intencion, delta: float) -> int:
	if not _gato.puede(_datos.accion):
		return Tipos.Accion.NINGUNA
	var instante := _datos.instante_efecto * _datos.duracion
	var antes := _tiempo
	_tiempo += delta
	if antes < instante and _tiempo >= instante:
		_gato.hacer_efecto(_datos.accion)
	return SEGUIR if _tiempo < _datos.duracion else Tipos.Accion.NINGUNA


func avance() -> float:
	return clampf(_tiempo / _datos.duracion, 0.0, 1.0)
