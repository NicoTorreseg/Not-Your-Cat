class_name SensorTrepar
extends RefCounted
## Busca un borde al que subirse delante de un cuerpo. Solo mira; no mueve nada.

const ALTURAS_MIRADA: Array[float] = [0.05, 0.14, 0.24, 0.36, 0.48]
const ALCANCE := 0.33
const DE_FRENTE := 0.65
const PISO_PAREJO := 0.7
const ENTRADAS: Array[float] = [0.14, 0.05]
const RADIO_LIBRE := 0.09
const MINIMO := 0.04

## Ultimo borde encontrado, donde quedarian apoyadas las patas.
var borde := Vector3.ZERO
var _cuerpo: CharacterBody3D
var _consulta := PhysicsRayQueryParameters3D.new()
var _hueco := PhysicsShapeQueryParameters3D.new()


func _init(cuerpo: CharacterBody3D) -> void:
	_cuerpo = cuerpo
	_consulta.collision_mask = Tipos.Capa.MUNDO
	_consulta.exclude = [cuerpo.get_rid()]
	var esfera := SphereShape3D.new()
	esfera.radius = RADIO_LIBRE
	_hueco.shape = esfera
	_hueco.collision_mask = Tipos.Capa.MUNDO
	_hueco.exclude = [cuerpo.get_rid()]


func hay_borde(direccion: Vector3, altura_maxima: float) -> bool:
	if direccion.is_zero_approx():
		return false
	var pared := _pared(direccion.normalized(), altura_maxima)
	if pared.is_empty():
		return false
	for entrada in ENTRADAS:
		if _hay_apoyo(pared, entrada, altura_maxima):
			return true
	return false


## Mira a varias alturas porque una tabla fina solo se ve justo de frente.
func _pared(hacia: Vector3, altura_maxima: float) -> Dictionary:
	for altura in ALTURAS_MIRADA:
		if altura > altura_maxima:
			break
		var ojo := _cuerpo.global_position + Vector3.UP * altura
		var choque := _mirar(ojo, ojo + hacia * ALCANCE)
		if choque.is_empty():
			continue
		var normal: Vector3 = choque["normal"]
		if absf(normal.y) < 0.3 and -normal.dot(hacia) > DE_FRENTE:
			return choque
	return {}


func _hay_apoyo(pared: Dictionary, entrada: float, altura_maxima: float) -> bool:
	var normal: Vector3 = pared["normal"]
	var punto: Vector3 = pared["position"]
	punto -= Vector3(normal.x, 0.0, normal.z).normalized() * entrada
	var pies := _cuerpo.global_position.y
	var arriba := Vector3(punto.x, pies + altura_maxima, punto.z)
	var piso := _mirar(arriba, Vector3(punto.x, pies + MINIMO, punto.z))
	if piso.is_empty() or piso["normal"].y < PISO_PAREJO:
		return false
	borde = piso["position"]
	return _entra(borde)


## Tiene que haber lugar arriba del borde y paso libre hasta ahi: el piso de adentro de un
## barril cerrado no es un borde.
func _entra(apoyo: Vector3) -> bool:
	var por_arriba := apoyo + Vector3.UP * (RADIO_LIBRE + 0.05)
	var gato := _cuerpo.global_position
	if not _mirar(Vector3(gato.x, por_arriba.y, gato.z), por_arriba).is_empty():
		return false
	_hueco.transform.origin = por_arriba
	return _espacio().intersect_shape(_hueco, 1).is_empty()


func _mirar(desde: Vector3, hasta: Vector3) -> Dictionary:
	_consulta.from = desde
	_consulta.to = hasta
	return _espacio().intersect_ray(_consulta)


func _espacio() -> PhysicsDirectSpaceState3D:
	return _cuerpo.get_world_3d().direct_space_state
