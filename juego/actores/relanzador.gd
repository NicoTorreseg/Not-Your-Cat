class_name Relanzador
extends RefCounted
## Al que se cayo en plena persecucion lo deja enseguida donde puede volver a intentarlo.

const ESPERA := 0.8

var _faltan: Dictionary[Gato, float] = {}


func cayo(gato: Gato) -> void:
	if not _faltan.has(gato):
		_faltan[gato] = ESPERA


func olvidar(gato: Gato) -> void:
	_faltan.erase(gato)


## `donde` devuelve el lugar para volver a intentar.
func paso(delta: float, donde: Callable) -> void:
	for gato: Gato in _faltan.keys():
		_faltan[gato] -= delta
		if _faltan[gato] > 0.0:
			continue
		_faltan.erase(gato)
		var lugar: Transform3D = donde.call()
		var foto := FotoActor.new()
		foto.posicion = lugar.origin
		foto.rumbo = lugar.basis.get_euler().y
		gato.restaurar(foto)
