class_name MovimientoAire
extends Estado
## Saltando o cayendo. Los gatos siempre caen parados: no hay dano por altura.

## Mientras sube mas rapido que esto no se agarra: el salto se ve entero.
const SUBIDA_PARA_AGARRARSE := 2.6

var _gato: Gato


func _init(gato: Gato) -> void:
	_gato = gato


func paso(intencion: Intencion, delta: float) -> int:
	var hacia := intencion.direccion
	var ajustes := _gato.ajustes
	_gato.memoria_salto.anotar(intencion.pide(Tipos.Boton.SALTAR), false, delta)
	if _gato.memoria_salto.debe_saltar():
		_gato.impulsar_salto()
	elif _solto_el_salto(intencion):
		_gato.velocity.y *= ajustes.corte_salto
	_gato.velocity.y = CalculoMovimiento.caer(_gato.velocity.y, ajustes, delta)
	if _gato.velocity.y < SUBIDA_PARA_AGARRARSE:
		if _gato.sensor.hay_borde(hacia, ajustes.alcance_trepar):
			return Tipos.Movimiento.TREPAR
		if _gato.unas.se_puede_agarrar(hacia):
			return Tipos.Movimiento.PARED
	_gato.desplazar(hacia, ajustes.giro_aire * delta, ajustes.aceleracion_aire * delta)
	return Tipos.Movimiento.SUELO if _gato.is_on_floor() else SEGUIR


## Toque corto, salto corto. Se corta una sola vez, cuando todavia sube fuerte.
func _solto_el_salto(intencion: Intencion) -> bool:
	var sostiene := intencion.pide(Tipos.Boton.SALTO_SOSTENIDO)
	return not sostiene and _gato.velocity.y > SUBIDA_PARA_AGARRARSE
