class_name ReglasAccion
extends RefCounted
## Unica tabla de que gesto se puede hacer en que situacion. Sirve para empezarlo y para seguirlo.

const RAPIDEZ_QUIETO := 0.15
## Que gesto pide cada boton. Si aprieta varios a la vez, gana el primero.
const DE_BOTON: Dictionary[Tipos.Boton, Tipos.Accion] = {
	Tipos.Boton.ZARPAZO: Tipos.Accion.ZARPAZO,
	Tipos.Boton.LENGUA: Tipos.Accion.LENGUA,
	Tipos.Boton.MAULLIDO: Tipos.Accion.MAULLIDO,
	Tipos.Boton.PEDIR: Tipos.Accion.PEDIR,
}


static func puede(
	accion: Tipos.Accion, movimiento: Tipos.Movimiento, rapidez: float, lleva_algo: bool
) -> bool:
	match accion:
		Tipos.Accion.ZARPAZO:
			return movimiento in [Tipos.Movimiento.SUELO, Tipos.Movimiento.AIRE]
		Tipos.Accion.LENGUA, Tipos.Accion.DORMIR, Tipos.Accion.PEDIR:
			var quieto := movimiento == Tipos.Movimiento.SUELO and rapidez < RAPIDEZ_QUIETO
			return quieto and not lleva_algo
		Tipos.Accion.MAULLIDO:
			return movimiento != Tipos.Movimiento.ATRAPADO and not lleva_algo
	return true


static func pedida(intencion: Intencion) -> Tipos.Accion:
	for boton in DE_BOTON:
		if intencion.pide(boton):
			return DE_BOTON[boton]
	return Tipos.Accion.NINGUNA
