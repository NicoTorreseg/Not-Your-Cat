class_name OrigenCuadros
extends Node3D
## De donde sale lo que se ve: la simulacion de este celular o la que llega del anfitrion.


func paso(_delta: float) -> Cuadro:
	return Cuadro.new()


## El gato que maneja el jugador de este celular.
func numero_propio() -> int:
	return 0
