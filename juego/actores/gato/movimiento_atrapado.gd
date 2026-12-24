class_name MovimientoAtrapado
extends Estado
## Lo agarraron. No se puede hacer nada por un momento y despues despierta en su guarida.

const DURACION := 1.6

var _gato: Gato
var _tiempo := 0.0


func _init(gato: Gato) -> void:
	_gato = gato


func entrar() -> void:
	_tiempo = 0.0
	_gato.velocity = Vector3.ZERO
	_gato.manos.soltar()


func paso(_intencion: Intencion, delta: float) -> int:
	_tiempo += delta
	if _tiempo < DURACION:
		return SEGUIR
	_gato.ir_a_la_guarida()
	return Tipos.Movimiento.AIRE


func avance() -> float:
	return clampf(_tiempo / DURACION, 0.0, 1.0)
