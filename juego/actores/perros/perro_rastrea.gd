class_name PerroRastrea
extends Estado
## Perdio de vista al gato, o cruzo su olor: va de huella en huella con la nariz en el piso.

const NARIZ := 1.3
const TROTE := 1.7
const LLEGO := 0.35
## Al terminarse el rastro, busca este rato antes de rendirse.
const BUSCANDO := 2.5

var _perro: Perro
var _huella := Vector3.INF
var _buscando := 0.0


func _init(perro: Perro) -> void:
	_perro = perro


func entrar() -> void:
	_buscando = 0.0
	_perro.pose = Tipos.Pose.OLFATEA
	_perro.caminata.olvidar()
	_huella = _olfatear()


func paso(_intencion: Intencion, delta: float) -> int:
	var gato := _perro.presa
	if _perro.sentidos.ve(gato) and _perro.llega_tan_alto(gato):
		_perro.banda.avisar(_perro, gato)
		return Tipos.Conducta.PERSIGUE
	if not _huella.is_finite():
		_perro.caminata.quedarse(delta)
		_buscando += delta
		_huella = _olfatear()
		if _buscando < BUSCANDO:
			return SEGUIR
		_perro.banda.dejar(gato)
		return Tipos.Conducta.PATRULLA
	_buscando = 0.0
	var llego := _perro.caminata.avanzar(_huella, TROTE, delta)
	if llego or _perro.distancia(_huella) < LLEGO:
		var siguiente := _perro.banda.rastro(gato).sigue(_huella)
		if siguiente == _huella:
			return _fin_del_rastro(gato)
		_huella = siguiente
	return SEGUIR


## Si termina en el gato mismo, esta donde no puede entrar o demasiado alto.
func _fin_del_rastro(gato: Gato) -> int:
	var arriba := _huella.distance_to(gato.global_position) < Rastro.CADA
	_huella = Vector3.INF
	return Tipos.Conducta.ESPERA if arriba else SEGUIR


func _olfatear() -> Vector3:
	return _perro.banda.rastro(_perro.presa).oler(_perro.global_position, NARIZ)
