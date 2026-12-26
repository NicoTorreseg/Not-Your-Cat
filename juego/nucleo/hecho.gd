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
	PIDIO,
	LADRO,
	SUBIO,
	CAYO,
	ACERTO,
	FRENO,
	BESO,
	HALLO,
	## Algo que tiro un gato toco el piso.
	SONO,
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


static func es_lista_valida(datos: Variant) -> bool:
	if not datos is Array or datos.size() != 5:
		return false
	var tipos_bien: bool = datos[0] is int and datos[1] is int and datos[3] is Vector3
	return tipos_bien and datos[4] is int and datos[0] >= 0 and datos[0] < Tipo.size()


static func desde_lista(datos: Array) -> Hecho:
	var hecho := crear(datos[0] as Tipo, datos[1], StringName(str(datos[2])), datos[3])
	hecho.valor = datos[4]
	return hecho


func a_lista() -> Array:
	return [tipo, quien, String(que), donde, valor]


func con_valor(nuevo: int) -> Hecho:
	valor = nuevo
	return self
