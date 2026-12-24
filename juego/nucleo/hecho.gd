class_name Hecho
extends RefCounted
## Algo que ya paso en el mundo. Informa, no ordena: cada uno decide que hace con el.

enum Tipo {
	GOLPE,
	TIRADO,
	AL_AGUA,
	TOMADO,
	SOLTADO,
	ROBADO,
	RINCON,
	MAULLIDO,
	LENGUA,
	DURMIO,
	ATRAPADO,
	ANIMO,
	TRAVESURA,
}

var tipo: Tipo
## Numero del actor que lo causo; 0 si nadie.
var quien := 0
## Nombre del objeto, rincon, vecino o travesura.
var que := &""
var donde := Vector3.ZERO
var valor := 0


static func crear(nuevo_tipo: Tipo, causante: int, sobre: StringName, lugar: Vector3) -> Hecho:
	var hecho := Hecho.new()
	hecho.tipo = nuevo_tipo
	hecho.quien = causante
	hecho.que = sobre
	hecho.donde = lugar
	return hecho


static func desde_lista(datos: Array) -> Hecho:
	var hecho := crear(datos[0] as Tipo, datos[1], StringName(str(datos[2])), datos[3])
	hecho.valor = datos[4]
	return hecho


func a_lista() -> Array:
	return [tipo, quien, String(que), donde, valor]


func con_valor(nuevo: int) -> Hecho:
	valor = nuevo
	return self
