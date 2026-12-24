class_name FotoObjeto
extends RefCounted
## Donde quedo un objeto suelto despues de un paso.

const BYTES := 21

var numero := 0
var posicion := Vector3.ZERO
var giro := Quaternion.IDENTITY


static func crear(cual: int, lugar: Transform3D) -> FotoObjeto:
	var foto := FotoObjeto.new()
	foto.numero = cual
	foto.posicion = lugar.origin
	foto.giro = lugar.basis.get_rotation_quaternion()
	return foto


static func desde_bytes(datos: PackedByteArray, desde := 0) -> FotoObjeto:
	var foto := FotoObjeto.new()
	foto.numero = datos.decode_u8(desde)
	for eje in 3:
		foto.posicion[eje] = datos.decode_float(desde + 1 + eje * 4)
	var partes := Vector4.ZERO
	for eje in 4:
		partes[eje] = datos.decode_half(desde + 13 + eje * 2)
	foto.giro = Quaternion(partes.x, partes.y, partes.z, partes.w).normalized()
	return foto


func a_bytes() -> PackedByteArray:
	var datos := PackedByteArray()
	datos.resize(BYTES)
	datos.encode_u8(0, numero)
	for eje in 3:
		datos.encode_float(1 + eje * 4, posicion[eje])
	var partes := Vector4(giro.x, giro.y, giro.z, giro.w)
	for eje in 4:
		datos.encode_half(13 + eje * 2, partes[eje])
	return datos


func lugar() -> Transform3D:
	return Transform3D(Basis(giro), posicion)
