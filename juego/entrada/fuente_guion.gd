class_name FuenteGuion
extends FuenteIntencion
## Intenciones ya escritas: para las pruebas y para repetir una grabacion.

var _guion: Array[Intencion] = []
var _proxima := 0


func agregar(lista: Array[Intencion]) -> FuenteGuion:
	_guion.append_array(lista)
	return self


## Repite lo mismo durante varios pasos. Un toque de boton va solo en el primero.
func tramo(pasos: int, hacia: Vector3, toque := 0, sostenido := 0) -> FuenteGuion:
	for i in pasos:
		_guion.append(Intencion.crear(hacia, sostenido | (toque if i == 0 else 0)))
	return self


func termino() -> bool:
	return _proxima >= _guion.size()


func leer() -> Intencion:
	if termino():
		return super()
	_proxima += 1
	return _guion[_proxima - 1]
