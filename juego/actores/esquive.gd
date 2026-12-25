class_name Esquive
extends RefCounted
## Corrige el paso de una persona o un perro para que no se lleve puesto a nadie. Los dos que
## se cruzan se corren a su derecha, como en cualquier vereda.

## Desde cuanto antes se empieza a correr, en metros.
const MIRA := 0.8
const OTRO_PISO := 1.2
## En un lugar angosto no hay para donde correrse: pasado este rato, pasan apretados.
const SEGUNDOS_ESPERANDO := 0.35
const PARTE_QUE_ES_AVANZAR := 0.3

## Con esto se corre si igual quedo encima de alguien.
var se_aparta := false
## Al que esta persiguiendo no lo esquiva.
var menos_a: Node3D
var _cuerpo: CharacterBody3D
var _presentes: Presentes
var _esperando := 0.0


func _init(cuerpo: CharacterBody3D, presentes: Presentes) -> void:
	_cuerpo = cuerpo
	_presentes = presentes


func corregir(pedida: Vector3, destino: Vector3, delta: float) -> Vector3:
	if pedida.is_zero_approx():
		return pedida
	var paso := pedida
	for otro in _presentes.cuerpos():
		paso = _al_costado(paso, otro, destino)
	# Lo que cuenta es lo que avanzo de verdad: una pared tambien le saca lugar.
	var avanza := _cuerpo.velocity.length() > pedida.length() * PARTE_QUE_ES_AVANZAR
	_esperando = maxf(_esperando - delta, 0.0) if avanza else _esperando + delta
	return paso if _esperando < SEGUNDOS_ESPERANDO else pedida


## Cuanto hay que correr ese lugar para no quedar metido adentro de otro.
func separar(lugar: Vector3) -> Vector3:
	var correr := Vector3.ZERO
	if not se_aparta:
		return correr
	for otro in _presentes.cuerpos():
		var falta := lugar + correr - otro.global_position
		if otro == _cuerpo or otro == menos_a or absf(falta.y) > OTRO_PISO:
			continue
		falta.y = 0.0
		var hueco := _presentes.radio(_cuerpo) + _presentes.radio(otro)
		if falta.length() < hueco:
			correr += falta.normalized() * (hueco - falta.length())
	return correr


func _al_costado(pedida: Vector3, otro: CharacterBody3D, destino: Vector3) -> Vector3:
	var falta := otro.global_position - _cuerpo.global_position
	if otro == _cuerpo or otro == menos_a or absf(falta.y) > OTRO_PISO:
		return pedida
	falta.y = 0.0
	var hueco := _presentes.radio(_cuerpo) + _presentes.radio(otro)
	var hacia := falta.normalized()
	var acerca := pedida.dot(hacia)
	if acerca <= 0.0 or falta.length() > hueco + MIRA:
		return pedida
	var cuanto := 1.0 - clampf((falta.length() - hueco) / MIRA, 0.0, 1.0)
	var derecha := hacia.cross(Vector3.UP)
	var lado := -1.0 if pedida.dot(derecha) < -0.05 * acerca else 1.0
	if _ocupado(destino, otro, hueco):
		lado = 0.0
	return pedida + (derecha * lado - hacia) * acerca * cuanto


## Si el otro esta parado justo donde va, no tiene sentido dar vueltas alrededor.
func _ocupado(destino: Vector3, otro: Node3D, hueco: float) -> bool:
	var falta := destino - otro.global_position
	return Vector2(falta.x, falta.z).length() < hueco
