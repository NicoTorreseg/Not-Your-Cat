class_name ManosGato
extends RefCounted
## Lo que un gato hace con las cosas: empujarlas, pegarles y llevarlas en la boca.
## Solo conoce contratos, nunca que cosa es.

const ALCANCE := 0.2
const RADIO := 0.24
const ALTURA := 0.16
const BOCA := Vector3(0.0, 0.24, 0.19)
const FUERZA_ZARPAZO := 2.6
const ELEVACION := 0.35
const FUERZA_EMPUJON := 0.5
const MAXIMO_COSAS := 8

var _gato: CharacterBody3D
var _carga: Agarrable
var _punteria: PunteriaGato
var _consulta := PhysicsShapeQueryParameters3D.new()


func _init(gato: CharacterBody3D) -> void:
	_gato = gato
	_punteria = PunteriaGato.new(gato)
	var esfera := SphereShape3D.new()
	esfera.radius = RADIO
	_consulta.shape = esfera
	_consulta.collision_mask = Tipos.Capa.OBJETOS


func carga() -> int:
	return _carga.numero if _carga != null else 0


func nombre_carga() -> StringName:
	return _carga.nombre if _carga != null else &""


func pegar(quien: int) -> void:
	var frente := _gato.global_basis.z
	for cosa in _cerca():
		var golpeable := Golpeable.de(cosa)
		if golpeable != null:
			golpeable.golpear((frente + Vector3.UP * ELEVACION) * FUERZA_ZARPAZO, quien)


## Lo que choca al caminar se corre un poco, con menos fuerza que un zarpazo.
func empujar(quien: int) -> void:
	for i in _gato.get_slide_collision_count():
		var choque := _gato.get_slide_collision(i)
		var cuerpo := choque.get_collider() as RigidBody3D
		if cuerpo == null or choque.get_normal().y > 0.6:
			continue
		var golpeable := Golpeable.de(cuerpo)
		if golpeable != null:
			golpeable.golpear(-choque.get_normal() * FUERZA_EMPUJON, quien)


func hay_que_tomar() -> bool:
	return _carga == null and _agarrable_cercano() != null


func tomar(quien: int) -> void:
	_carga = _agarrable_cercano()
	if _carga != null:
		_carga.tomar(quien)
		llevar()


## Aparece con algo ya en la boca.
func recibir(cosa: Agarrable, quien: int) -> void:
	soltar()
	_carga = cosa
	_carga.tomar(quien)
	llevar()


func soltar(envion := Vector3.ZERO) -> void:
	if _carga == null:
		return
	var soltada := _carga
	_carga = null
	soltada.soltar(envion)


## La lanza: si hay algo a lo que apuntarle, sale para ahi.
func tirar(propia: Vector3) -> void:
	if _carga == null:
		return
	var soltada := _carga
	_carga = null
	var boca := _gato.global_position + _gato.global_basis * BOCA
	soltada.tirar(_punteria.envion(boca, propia))


## La carga acompana la boca en cada paso.
func llevar() -> void:
	if _carga != null:
		var base := _gato.global_basis
		_carga.llevar(Transform3D(base, _gato.global_position + base * BOCA))


func _agarrable_cercano() -> Agarrable:
	var mejor: Agarrable = null
	var distancia := INF
	for cosa in _cerca():
		var candidato := Agarrable.de(cosa)
		var lejos := _gato.global_position.distance_to(cosa.global_position)
		if candidato != null and candidato.libre() and lejos < distancia:
			mejor = candidato
			distancia = lejos
	return mejor


func _cerca() -> Array[Node3D]:
	var frente := _gato.global_basis.z * ALCANCE + Vector3.UP * ALTURA
	_consulta.transform.origin = _gato.global_position + frente
	var espacio := _gato.get_world_3d().direct_space_state
	var cosas: Array[Node3D] = []
	for choque in espacio.intersect_shape(_consulta, MAXIMO_COSAS):
		cosas.append(choque["collider"])
	return cosas
