class_name Grabacion
extends RefCounted
## Los ultimos segundos de una partida: cada intencion y una foto cada medio segundo.
## Con eso se puede volver a jugar lo mismo y ver donde se separa de lo que paso.

const PASOS := 1800
const PASOS_POR_FOTO := 30

var _intenciones: Array[PackedByteArray] = []
var _fotos: Array[FotoActor] = []
## Como estaba todo lo demas en el momento de cada foto.
var _mundos: Dictionary[int, PackedByteArray] = {}
var _ultimo_paso := 0


static func toca_foto(paso: int) -> bool:
	return paso % PASOS_POR_FOTO == 0


## Vecinos y objetos, completo. Se llama junto con cada foto.
func anotar_mundo(mundo: Cuadro) -> void:
	_mundos[mundo.paso] = mundo.a_bytes()


func anotar(intencion: Intencion, foto: FotoActor) -> void:
	_ultimo_paso = foto.paso
	_intenciones.append(intencion.a_bytes())
	if toca_foto(foto.paso):
		_fotos.append(foto)
	if _intenciones.size() > PASOS:
		_intenciones.pop_front()
	while _fotos.size() > 0 and _fotos[0].paso < _primer_paso() - 1:
		_mundos.erase(_fotos.pop_front().paso)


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
	var mundo: PackedByteArray = _mundos.get(inicio.paso, PackedByteArray())
	return {
		"controles": Marshalls.raw_to_base64(controles),
		"fotos": Marshalls.raw_to_base64(fotos),
		"mundo": "" if mundo.is_empty() else Marshalls.raw_to_base64(mundo),
	}


static func leer_controles(datos: Dictionary) -> Array[Intencion]:
	var bytes := Marshalls.base64_to_raw(datos["controles"])
	var lista: Array[Intencion] = []
	for desde in range(0, bytes.size(), Intencion.BYTES):
		lista.append(Intencion.desde_bytes(bytes, desde))
	return lista


## Vecinos y objetos al empezar la grabacion, o null si es de una version vieja.
static func leer_mundo(datos: Dictionary) -> Cuadro:
	var texto: String = datos.get("mundo", "")
	return null if texto.is_empty() else Cuadro.desde_bytes(Marshalls.base64_to_raw(texto))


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
