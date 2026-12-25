class_name Sentidos
extends RefCounted
## Que ve y que oye una persona o un perro. No recuerda nada ni decide.

const MEDIO_ANGULO := deg_to_rad(62.0)
## A esta distancia lo nota aunque no lo mire.
const PEGADO := 0.9
const ALTURA_GATO := 0.18
const VOLUMEN: Dictionary[Hecho.Tipo, float] = {
	Hecho.Tipo.GOLPE: 0.6,
	Hecho.Tipo.TIRADO: 1.0,
	Hecho.Tipo.AL_AGUA: 1.2,
	Hecho.Tipo.MAULLIDO: 1.0,
	Hecho.Tipo.ROBADO: 0.0,
	Hecho.Tipo.TOMADO: 0.0,
	Hecho.Tipo.RINCON: 0.3,
}

## Desde que altura mira.
var ojos := 1.35
var _cuerpo: CharacterBody3D
var _vista: float
var _oido: float
var _rayo := PhysicsRayQueryParameters3D.new()


func _init(cuerpo: CharacterBody3D, vista: float, oido: float) -> void:
	_cuerpo = cuerpo
	_vista = vista
	_oido = oido
	_rayo.collision_mask = Tipos.Capa.CAMARA


func ve(gato: Gato) -> bool:
	if gato.entorno.escondido or gato.movimiento_actual() == Tipos.Movimiento.ATRAPADO:
		return false
	return ve_lugar(gato.global_position + Vector3.UP * ALTURA_GATO)


func ve_lugar(lugar: Vector3) -> bool:
	var falta := lugar - _cuerpo.global_position
	falta.y = 0.0
	if falta.length() > _vista:
		return false
	if falta.length() > PEGADO and _cuerpo.global_basis.z.angle_to(falta) > MEDIO_ANGULO:
		return false
	_rayo.from = _cuerpo.global_position + Vector3.UP * ojos
	_rayo.to = lugar
	return _cuerpo.get_world_3d().direct_space_state.intersect_ray(_rayo).is_empty()


func oye(hecho: Hecho) -> bool:
	var alcance: float = _oido * VOLUMEN.get(hecho.tipo, 0.0)
	return _cuerpo.global_position.distance_to(hecho.donde) < alcance
