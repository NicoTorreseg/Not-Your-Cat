class_name Reparto
extends RefCounted
## Quien es cada actor de una zona segun su numero. La vista y el celular invitado lo usan para
## saber que modelo ponerle a cada foto.

## Hana habla un poco mas agudo.
const AMIGA := 1.2

var vecinos: Array[DatosVecino] = []
var perros: Array[DatosPerro] = []


func vecino(numero: int) -> DatosVecino:
	return vecinos[numero - Cuadro.PRIMER_VECINO]


func perro(numero: int) -> DatosPerro:
	return perros[numero - Cuadro.PRIMER_PERRO]


## La altura de su voz. La de los gatos no cambia.
func tono(numero: int) -> float:
	if numero >= Cuadro.PRIMER_VEHICULO:
		return 1.0
	if numero >= Cuadro.PRIMER_PERRO:
		return perro(numero).tono_voz
	if numero >= Cuadro.PRIMER_AMIGO:
		return AMIGA
	return vecino(numero).tono_voz if numero >= Cuadro.PRIMER_VECINO else 1.0
