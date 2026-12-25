class_name PerroEspera
extends Estado
## El gato esta donde no llega. Se queda abajo ladrando, se para contra la pared y al rato se va.

const PACIENCIA := 8.0
const TROTE := 1.7
const CONTRA_LA_PARED := 0.55
const RUEDA := 1.1
const ENTRE_LADRIDOS := Vector2(1.0, 2.6)
## Cuanto dura cada cosa que hace mientras espera.
const TURNO := 2.0

var _perro: Perro
var _azar := RandomNumberGenerator.new()
var _tiempo := 0.0
var _para_ladrar := 0.0
var _rayo := PhysicsRayQueryParameters3D.new()


func _init(perro: Perro) -> void:
	_perro = perro
	_rayo.collision_mask = Tipos.Capa.MUNDO


func entrar() -> void:
	_azar.seed = _perro.numero
	_tiempo = 0.0
	_para_ladrar = 0.3
	_perro.caminata.olvidar()


func paso(_intencion: Intencion, delta: float) -> int:
	_tiempo += delta
	var gato := _perro.presa
	if _perro.llega_tan_alto(gato) and _perro.sentidos.ve(gato):
		_perro.banda.lo_veo(gato)
		return Tipos.Conducta.PERSIGUE
	if _tiempo > PACIENCIA:
		_perro.banda.dejar(gato)
		return Tipos.Conducta.PATRULLA
	if _perro.distancia(gato.global_position) > RUEDA:
		_perro.pose = Tipos.Pose.LADRA
		if not _perro.caminata.avanzar(gato.global_position, TROTE, delta):
			return SEGUIR
	_perro.caminata.quedarse(delta)
	_perro.mirar(gato.global_position, delta)
	_perro.pose = _que_hace()
	_para_ladrar -= delta
	if _para_ladrar <= 0.0:
		_para_ladrar = _azar.randf_range(ENTRE_LADRIDOS.x, ENTRE_LADRIDOS.y)
		_perro.ladrar()
	return SEGUIR


func _que_hace() -> Tipos.Pose:
	var turno := int(_tiempo / TURNO + _perro.numero) % 3
	if turno == 0 and _hay_pared():
		return Tipos.Pose.PARED
	return Tipos.Pose.GRUNE if turno == 1 else Tipos.Pose.LADRA


func _hay_pared() -> bool:
	_rayo.from = _perro.global_position + Vector3.UP * _perro.datos.alto * 0.6
	var largo := _perro.datos.largo * 0.5 + CONTRA_LA_PARED
	_rayo.to = _rayo.from + _perro.global_basis.z * largo
	return not _perro.get_world_3d().direct_space_state.intersect_ray(_rayo).is_empty()
