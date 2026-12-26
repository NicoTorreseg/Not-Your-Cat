class_name Momento
extends RefCounted
## Lo que una regla puede mirar para saber si el paso se cumplio: como estan todos y que acaba de
## pasar.

const PASO := 1.0 / 60.0

var gato: FotoActor
var cuadro: Cuadro
## Convierte "tic" en su numero de actor.
var numero_de: Callable


static func crear(propia: FotoActor, todo: Cuadro, numeros: Callable) -> Momento:
	var momento := Momento.new()
	momento.gato = propia
	momento.cuadro = todo
	momento.numero_de = numeros
	return momento


func foto_de(nombre: String) -> FotoActor:
	return cuadro.actor(numero_de.call(nombre))


## Los hechos de ese tipo que hizo el gato en este paso.
func hizo(tipo: Hecho.Tipo) -> Array[Hecho]:
	return cuadro.hechos.filter(
		func(hecho: Hecho) -> bool: return hecho.tipo == tipo and hecho.quien == gato.actor
	)


func pisa() -> bool:
	return gato.movimiento == Tipos.Movimiento.SUELO
