class_name SensorPared
extends RefCounted
## Busca una superficie trepable delante de un cuerpo. Solo mira; no mueve nada.

## Mira con el pecho y con la cabeza, al centro y a los costados: un tubo es angosto.
const ALTURAS: Array[float] = [0.2, 0.08, 0.32]
const COSTADOS: Array[float] = [0.0, 0.07, -0.07]
const ALCANCE := 0.36
const DE_FRENTE := 0.6

var normal := Vector3.ZERO
var punto := Vector3.ZERO
var superficie: Trepable
var _cuerpo: CharacterBody3D
var _consulta := PhysicsRayQueryParameters3D.new()


func _init(cuerpo: CharacterBody3D) -> void:
	_cuerpo = cuerpo
	_consulta.collision_mask = Tipos.Capa.MUNDO


## Desde ese lugar y hacia ese lado. Si encuentra, deja donde y hacia donde mira la pared.
func hay_pared(desde: Vector3, hacia: Vector3) -> bool:
	var frente := Vector3(hacia.x, 0.0, hacia.z).normalized()
	if frente.is_zero_approx():
		return false
	var derecha := frente.cross(Vector3.UP)
	for altura in ALTURAS:
		for costado in COSTADOS:
			if _mirar(desde + Vector3.UP * altura + derecha * costado, frente):
				return true
	return false


func _mirar(ojo: Vector3, frente: Vector3) -> bool:
	_consulta.from = ojo
	_consulta.to = ojo + frente * ALCANCE
	var choque := _cuerpo.get_world_3d().direct_space_state.intersect_ray(_consulta)
	if choque.is_empty():
		return false
	var hallada := Trepable.de(choque["collider"])
	var mira: Vector3 = choque["normal"]
	if hallada == null or absf(mira.y) > 0.3 or -mira.dot(frente) < DE_FRENTE:
		return false
	superficie = hallada
	normal = Vector3(mira.x, 0.0, mira.z).normalized()
	punto = choque["position"]
	return true
