class_name MovimientoSuelo
extends Estado
## Quieto, caminando o corriendo. Los bordes bajos se suben solos, sin saltar.

const EMPUJE_PARA_SUBIR := 0.4
const APOYO := -1.0

var _gato: Gato


func _init(gato: Gato) -> void:
	_gato = gato


func salir() -> void:
	_gato.forma.agazapar(false)


func paso(intencion: Intencion, delta: float) -> int:
	var hacia := intencion.direccion
	var ajustes := _gato.ajustes
	var aferrado := _gato.unas.aferrarse(intencion.pide(Tipos.Boton.AGARRARSE), delta)
	if _gato.montura.clavar_unas(aferrado):
		hacia = Vector3.ZERO
	_gato.forma.agazapar(_gato.montura.agarrado)
	_gato.memoria_salto.anotar(intencion.pide(Tipos.Boton.SALTAR), true, delta)
	if _gato.memoria_salto.debe_saltar():
		_gato.impulsar_salto()
		_gato.desplazar(hacia, ajustes.giro * delta, ajustes.aceleracion * delta)
		return Tipos.Movimiento.AIRE
	if hacia.length() > EMPUJE_PARA_SUBIR:
		if _gato.sensor.hay_borde(hacia, ajustes.altura_escalon):
			return Tipos.Movimiento.TREPAR
		if _gato.unas.insiste(hacia, delta):
			return Tipos.Movimiento.PARED
	var cambio := ajustes.frenado if hacia.is_zero_approx() else ajustes.aceleracion
	# Un empujoncito hacia abajo mantiene las patas apoyadas en bajadas y bordes.
	_gato.velocity.y = APOYO
	_gato.desplazar(hacia, ajustes.giro * delta, cambio * delta)
	return SEGUIR if _gato.is_on_floor() else Tipos.Movimiento.AIRE
