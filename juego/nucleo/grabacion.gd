class_name Grabacion
extends RefCounted
## Los ultimos segundos de una partida: cada intencion y una foto cada medio segundo.
## Con eso se puede volver a jugar lo mismo y ver donde se separa de lo que paso.

const PASOS := 1800
const PASOS_POR_FOTO := 30

var _intenciones: Array[PackedByteArray] = []
var _fotos: Array[FotoActor] = []
var _ultimo_paso := 0


func anotar(intencion: Intencion, foto: FotoActor) -> void:
	_ultimo_paso = foto.paso
	_intenciones.append(intencion.a_bytes())
	if foto.paso % PASOS_POR_FOTO == 0:
		_fotos.append(foto)
	if _intenciones.size() > PASOS:
		_intenciones.pop_front()
	while _fotos.size() > 0 and _fotos[0].paso < _primer_paso() - 1:
		_fotos.pop_front()


## Empieza en la primera foto con el actor en el suelo, que es un punto limpio para repetir.
func exportar() -> Dictionary:
	var inicio := _foto_inicial()
	if inicio == null:
		return {}
	var controles := PackedByteArray()
	for i in range(inicio.paso + 1 - _primer_paso(), _intenciones.size()):
		controles.append_array(_intenciones[i])
	var fotos := PackedByteArray()
	for foto in _fotos:
		if foto.paso >= inicio.paso:
			fotos.append_array(foto.a_bytes())
	return {
		"controles": Marshalls.raw_to_base64(controles),
		"fotos": Marshalls.raw_to_base64(fotos),
	}


static func leer_controles(datos: Dictionary) -> Array[Intencion]:
	var bytes := Marshalls.base64_to_raw(datos["controles"])
	var lista: Array[Intencion] = []
	for desde in range(0, bytes.size(), Intencion.BYTES):
		lista.append(Intencion.desde_bytes(bytes, desde))
	return lista


static func leer_fotos(datos: Dictionary) -> Array[FotoActor]:
	var bytes := Marshalls.base64_to_raw(datos["fotos"])
	var lista: Array[FotoActor] = []
	for desde in range(0, bytes.size(), FotoActor.BYTES):
		lista.append(FotoActor.desde_bytes(bytes, desde))
	return lista


func _primer_paso() -> int:
	return _ultimo_paso - _intenciones.size() + 1


func _foto_inicial() -> FotoActor:
	for foto in _fotos:
		if foto.movimiento == Tipos.Movimiento.SUELO:
			return foto
	return null
