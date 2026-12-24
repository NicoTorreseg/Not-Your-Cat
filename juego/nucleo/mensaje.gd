class_name Mensaje
extends RefCounted
## Lo que se dicen dos celulares. El primer byte dice que es; el resto depende del tipo.
## Todo lo que llega se revisa antes de usarlo: puede venir roto o de otra version.

enum Tipo { HOLA, BIENVENIDA, RECHAZO, CONTROLES, CUADRO, HECHOS, ROPA }

## Cambia cuando dos versiones del juego dejan de entenderse.
const VERSION := 1
const LARGO_MAXIMO := 16384
## Cada paquete repite los ultimos controles: si uno se pierde, el siguiente lo trae.
const CONTROLES_REPETIDOS := 12

var tipo := Tipo.HOLA
var cuerpo := PackedByteArray()


static func leer(datos: PackedByteArray) -> Mensaje:
	if datos.is_empty() or datos.size() > LARGO_MAXIMO or datos[0] >= Tipo.size():
		return null
	var mensaje := Mensaje.new()
	mensaje.tipo = datos[0] as Tipo
	mensaje.cuerpo = datos.slice(1)
	return mensaje


## Para los mensajes con datos variados: saludo, bienvenida, hechos y ropa.
static func con_datos(nuevo_tipo: Tipo, datos: Dictionary) -> PackedByteArray:
	return _armar(nuevo_tipo, var_to_bytes(datos))


func datos_variados() -> Dictionary:
	if cuerpo.size() < 4:
		return {}
	# Sin objetos: un mensaje nunca puede traer codigo.
	var leido: Variant = bytes_to_var(cuerpo)
	return leido if leido is Dictionary else {}


static func con_controles(ultimo_paso: int, intenciones: Array[Intencion]) -> PackedByteArray:
	var datos := PackedByteArray()
	datos.resize(4)
	datos.encode_u32(0, ultimo_paso)
	for intencion in intenciones:
		datos.append_array(intencion.a_bytes())
	return _armar(Tipo.CONTROLES, datos)


## Devuelve las intenciones con el paso de cada una.
func controles() -> Dictionary[int, Intencion]:
	var lista: Dictionary[int, Intencion] = {}
	var cuantas := (cuerpo.size() - 4) / Intencion.BYTES
	if cuantas < 1 or cuantas > CONTROLES_REPETIDOS:
		return lista
	var ultimo := cuerpo.decode_u32(0)
	for i in cuantas:
		lista[ultimo - cuantas + 1 + i] = Intencion.desde_bytes(cuerpo, 4 + i * Intencion.BYTES)
	return lista


## `usado`: el ultimo control de ese invitado que ya entro en el cuadro.
static func con_cuadro(usado: int, cuadro: Cuadro) -> PackedByteArray:
	var datos := PackedByteArray()
	datos.resize(4)
	datos.encode_u32(0, usado)
	datos.append_array(cuadro.a_bytes())
	return _armar(Tipo.CUADRO, datos)


func control_usado() -> int:
	return cuerpo.decode_u32(0) if cuerpo.size() >= 4 else 0


func cuadro() -> Cuadro:
	var datos := cuerpo.slice(4)
	if datos.size() < 5 or datos.size() < 5 + datos.decode_u8(4) * FotoActor.BYTES:
		return null
	return Cuadro.desde_bytes(datos)


static func con_hechos(hechos: Array[Hecho]) -> PackedByteArray:
	var listas: Array = hechos.map(func(hecho: Hecho) -> Array: return hecho.a_lista())
	return con_datos(Tipo.HECHOS, {"hechos": listas})


func hechos() -> Array[Hecho]:
	var lista: Array[Hecho] = []
	var crudos: Variant = datos_variados().get("hechos")
	if crudos is Array:
		for crudo: Variant in crudos:
			if Hecho.es_lista_valida(crudo):
				lista.append(Hecho.desde_lista(crudo))
	return lista


static func _armar(nuevo_tipo: Tipo, contenido: PackedByteArray) -> PackedByteArray:
	var datos := PackedByteArray([nuevo_tipo])
	datos.append_array(contenido)
	return datos
