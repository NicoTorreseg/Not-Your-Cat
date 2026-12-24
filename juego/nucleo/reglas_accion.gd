class_name ReglasAccion
extends RefCounted
## Unica tabla de que gesto se puede hacer en que situacion. Sirve para empezarlo y para seguirlo.

const RAPIDEZ_QUIETO := 0.15


static func puede(
	accion: Tipos.Accion, movimiento: Tipos.Movimiento, rapidez: float, lleva_algo: bool
) -> bool:
	match accion:
		Tipos.Accion.ZARPAZO:
			return movimiento in [Tipos.Movimiento.SUELO, Tipos.Movimiento.AIRE]
		Tipos.Accion.LENGUA, Tipos.Accion.DORMIR:
			var quieto := movimiento == Tipos.Movimiento.SUELO and rapidez < RAPIDEZ_QUIETO
			return quieto and not lleva_algo
		Tipos.Accion.MAULLIDO:
			return movimiento != Tipos.Movimiento.ATRAPADO and not lleva_algo
	return true


static func pedida(intencion: Intencion) -> Tipos.Accion:
	if intencion.pide(Tipos.Boton.ZARPAZO):
		return Tipos.Accion.ZARPAZO
	if intencion.pide(Tipos.Boton.LENGUA):
		return Tipos.Accion.LENGUA
	if intencion.pide(Tipos.Boton.MAULLIDO):
		return Tipos.Accion.MAULLIDO
	return Tipos.Accion.NINGUNA
