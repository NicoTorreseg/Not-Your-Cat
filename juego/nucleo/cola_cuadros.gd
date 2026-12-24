class_name ColaCuadros
extends RefCounted
## Convierte los cuadros que llegan espaciados y a destiempo en un movimiento parejo.
## Muestra un poquito en el pasado para tener siempre dos cuadros entre los que mezclar.

const PASOS_POR_SEGUNDO := 60.0
const RETRASO := 7.0
## Si el reloj propio se corre mas que esto, salta en vez de acomodarse de a poco.
const DESFASE_MAXIMO := 30.0
const GUARDA := 40

var _cuadros: Array[Cuadro] = []
var _reloj := -1.0


func agregar(cuadro: Cuadro) -> void:
	if not _cuadros.is_empty() and cuadro.paso <= _cuadros[-1].paso:
		_insertar_atrasado(cuadro)
	else:
		_cuadros.append(cuadro)
	if _cuadros.size() > GUARDA:
		_cuadros.pop_front()


## El cuadro para mostrar ahora, o null si todavia no llego ninguno.
func avanzar(delta: float) -> Cuadro:
	if _cuadros.is_empty():
		return null
	var ideal := _cuadros[-1].paso - RETRASO
	_reloj += delta * PASOS_POR_SEGUNDO
	if absf(ideal - _reloj) > DESFASE_MAXIMO:
		_reloj = ideal
	else:
		_reloj = lerpf(_reloj, ideal, 0.04)
	while _cuadros.size() > 2 and _cuadros[1].paso <= _reloj:
		_cuadros.pop_front()
	if _cuadros.size() == 1:
		return _cuadros[0]
	var tramo := float(_cuadros[1].paso - _cuadros[0].paso)
	var cuanto := clampf((_reloj - _cuadros[0].paso) / tramo, 0.0, 1.0)
	return _mezclar(_cuadros[0], _cuadros[1], cuanto)


func _insertar_atrasado(cuadro: Cuadro) -> void:
	for i in _cuadros.size():
		if _cuadros[i].paso == cuadro.paso:
			return
		if _cuadros[i].paso > cuadro.paso:
			if i > 0:
				_cuadros.insert(i, cuadro)
			return


func _mezclar(antes: Cuadro, despues: Cuadro, cuanto: float) -> Cuadro:
	var medio := Cuadro.new()
	medio.paso = antes.paso
	for foto in antes.actores:
		var siguiente := despues.actor(foto.actor)
		medio.actores.append(foto.mezclar(siguiente, cuanto) if siguiente != null else foto)
	medio.objetos = antes.objetos
	return medio
