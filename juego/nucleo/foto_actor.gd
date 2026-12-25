class_name FotoActor
extends RefCounted
## Como quedo un actor despues de un paso. Es lo unico que recibe la vista, y lo que se
## graba y se manda por la red: da igual si el actor se decidio aca o en otro celular.

const BYTES := 33

var actor := 0
var clase := Tipos.Clase.GATO
var paso := 0
var posicion := Vector3.ZERO
var velocidad := Vector3.ZERO
var rumbo := 0.0
var movimiento := Tipos.Movimiento.SUELO
var avance_movimiento := 0.0
var accion := Tipos.Accion.NINGUNA
var avance_accion := 0.0
## Animo de un vecino, pose de un perro, o 1 si un gato esta escondido.
var estado := 0
## Numero del objeto que lleva encima; 0 es nada.
var carga := 0


static func desde_bytes(datos: PackedByteArray, desde := 0) -> FotoActor:
	var foto := FotoActor.new()
	foto.actor = datos.decode_u8(desde)
	foto.paso = datos.decode_u32(desde + 1)
	for eje in 3:
		foto.posicion[eje] = datos.decode_float(desde + 5 + eje * 4)
		foto.velocidad[eje] = datos.decode_half(desde + 17 + eje * 2)
	foto.rumbo = datos.decode_half(desde + 23)
	# Un numero que no existe (otra version, un dato roto) se toma como el primero.
	foto.movimiento = _valido(datos.decode_u8(desde + 25), Tipos.Movimiento.size())
	foto.accion = _valido(datos.decode_u8(desde + 26), Tipos.Accion.size())
	foto.avance_movimiento = datos.decode_u8(desde + 27) / 255.0
	foto.avance_accion = datos.decode_u8(desde + 28) / 255.0
	foto.carga = datos.decode_u16(desde + 29)
	foto.clase = _valido(datos.decode_u8(desde + 31), Tipos.Clase.size())
	foto.estado = datos.decode_u8(desde + 32)
	return foto


func a_bytes() -> PackedByteArray:
	var datos := PackedByteArray()
	datos.resize(BYTES)
	datos.encode_u8(0, actor)
	datos.encode_u32(1, paso)
	for eje in 3:
		datos.encode_float(5 + eje * 4, posicion[eje])
		datos.encode_half(17 + eje * 2, velocidad[eje])
	datos.encode_half(23, wrapf(rumbo, -PI, PI))
	datos.encode_u8(25, movimiento)
	datos.encode_u8(26, accion)
	datos.encode_u8(27, roundi(clampf(avance_movimiento, 0.0, 1.0) * 255.0))
	datos.encode_u8(28, roundi(clampf(avance_accion, 0.0, 1.0) * 255.0))
	datos.encode_u16(29, carga)
	datos.encode_u8(31, clase)
	datos.encode_u8(32, estado)
	return datos


static func _valido(numero: int, cantidad: int) -> int:
	return numero if numero < cantidad else 0


## Punto intermedio entre esta foto y la siguiente, para mostrar fluido lo que llega espaciado.
func mezclar(siguiente: FotoActor, cuanto: float) -> FotoActor:
	var cercana := self if cuanto < 0.5 else siguiente
	var foto := FotoActor.desde_bytes(cercana.a_bytes())
	foto.posicion = posicion.lerp(siguiente.posicion, cuanto)
	foto.velocidad = velocidad.lerp(siguiente.velocidad, cuanto)
	foto.rumbo = lerp_angle(rumbo, siguiente.rumbo, cuanto)
	return foto
