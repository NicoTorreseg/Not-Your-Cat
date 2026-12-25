class_name Cuadro
extends RefCounted
## Todo lo que hay que mostrar de un paso. Lo entrega la simulacion y es lo mismo que recibe
## el celular invitado: la pantalla no distingue uno de otro.

## Los gatos usan los numeros de abajo; los vecinos, desde este, en el orden de la vida.
const PRIMER_VECINO := 10
## Los gatos que maneja la historia.
const PRIMER_AMIGO := 40
## Y los perros desde aca, tambien en su orden.
const PRIMER_PERRO := 50
const PRIMER_VEHICULO := 80

var paso := 0
var actores: Array[FotoActor] = []
## Solo los objetos que se movieron.
var objetos: Array[FotoObjeto] = []
var hechos: Array[Hecho] = []


static func desde_bytes(datos: PackedByteArray) -> Cuadro:
	var cuadro := Cuadro.new()
	cuadro.paso = datos.decode_u32(0)
	var cuantos := datos.decode_u8(4)
	var lugar := 5
	for i in cuantos:
		cuadro.actores.append(FotoActor.desde_bytes(datos, lugar))
		lugar += FotoActor.BYTES
	while lugar + FotoObjeto.BYTES <= datos.size():
		cuadro.objetos.append(FotoObjeto.desde_bytes(datos, lugar))
		lugar += FotoObjeto.BYTES
	return cuadro


## Sin los hechos: esos viajan aparte porque no se puede perder ninguno.
func a_bytes() -> PackedByteArray:
	var datos := PackedByteArray()
	datos.resize(5)
	datos.encode_u32(0, paso)
	datos.encode_u8(4, actores.size())
	for foto in actores:
		datos.append_array(foto.a_bytes())
	for foto in objetos:
		datos.append_array(foto.a_bytes())
	return datos


## El mismo momento con todos los objetos, no solo los que se movieron.
func completo(todos: Array[FotoObjeto]) -> Cuadro:
	var copia := Cuadro.new()
	copia.paso = paso
	copia.actores = actores
	copia.objetos = todos
	return copia


func actor(numero: int) -> FotoActor:
	for foto in actores:
		if foto.actor == numero:
			return foto
	return null
