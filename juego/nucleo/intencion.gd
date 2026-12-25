class_name Intencion
extends RefCounted
## Que quiere hacer un actor en un instante, sin decir de donde salio el pedido.
##
## Se guarda ya redondeada a 5 bytes: lo que se juega, lo que se graba y lo que viaja
## por la red es exactamente lo mismo.

const BYTES := 5
const VUELTA := 65536.0
const TOPE_FUERZA := 255.0

## Hacia donde, en el mundo (no segun la camara). Largo entre 0 y 1.
var direccion: Vector3:
	get:
		var fuerza := _fuerza / TOPE_FUERZA
		return Vector3(sin(_rumbo()), 0.0, cos(_rumbo())) * fuerza

var _angulo := 0
var _fuerza := 0
var _botones := 0


static func crear(hacia: Vector3, botones := 0) -> Intencion:
	var nueva := Intencion.new()
	var plano := Vector2(hacia.x, hacia.z)
	nueva._fuerza = roundi(minf(plano.length(), 1.0) * TOPE_FUERZA)
	if nueva._fuerza > 0:
		nueva._angulo = roundi(fposmod(atan2(plano.x, plano.y), TAU) / TAU * VUELTA) % int(VUELTA)
	nueva._botones = botones
	return nueva


static func desde_bytes(datos: PackedByteArray, desde := 0) -> Intencion:
	var nueva := Intencion.new()
	nueva._angulo = datos.decode_u16(desde)
	nueva._fuerza = datos.decode_u8(desde + 2)
	nueva._botones = datos.decode_u16(desde + 3)
	return nueva


func a_bytes() -> PackedByteArray:
	var datos := PackedByteArray()
	datos.resize(BYTES)
	datos.encode_u16(0, _angulo)
	datos.encode_u8(2, _fuerza)
	datos.encode_u16(3, _botones)
	return datos


func pide(boton: Tipos.Boton) -> bool:
	return _botones & boton != 0


## Si aprieta algo que no conviene perder. Lo que se sostiene no cuenta.
func tiene_toques() -> bool:
	return _botones & ~(Tipos.Boton.SALTO_SOSTENIDO | Tipos.Boton.AGARRARSE) != 0


func _rumbo() -> float:
	return _angulo / VUELTA * TAU
