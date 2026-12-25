class_name PasosGato
extends RefCounted
## Las pisadas de un gato, o de un perro con otro tono: cada cuanto suenan, segun camine o
## galope, y contra que pisa. Lo que no es piedra lo dice el piso con su grupo.

const SUELOS: Array[StringName] = [&"madera", &"blando"]
const COMUN := &"piedra"
const RAPIDEZ_GALOPE := 1.6
## Metros entre pisada y pisada. Al galope caen de a pares: ta-tum, ta-tum.
const CAMINANDO: Array[float] = [0.17]
const GALOPE: Array[float] = [0.27, 0.6]
const VOLUMEN_CAMINANDO := -15.0
const VOLUMEN_GALOPE := -9.0
const ALTO := 0.12
const HONDO := 0.2

var _parlantes: Parlantes
var _tono: float
var _andado := 0.0
var _cual := 0
var _rayo := PhysicsRayQueryParameters3D.new()


func _init(parlantes: Parlantes, tono := 1.0) -> void:
	_parlantes = parlantes
	_tono = tono
	_rayo.collision_mask = Tipos.Capa.MUNDO


## Devuelve si sono una pisada.
func seguir(foto: FotoActor, antes: FotoActor) -> bool:
	if foto.movimiento != Tipos.Movimiento.SUELO:
		return false
	var galopa := Vector2(foto.velocidad.x, foto.velocidad.z).length() > RAPIDEZ_GALOPE
	var distancias := GALOPE if galopa else CAMINANDO
	_andado += foto.posicion.distance_to(antes.posicion)
	if _andado < distancias[_cual % distancias.size()]:
		return false
	_andado = 0.0
	_cual += 1
	var volumen := VOLUMEN_GALOPE if galopa else VOLUMEN_CAMINANDO
	_parlantes.sonar("paso_%s" % suelo(foto.posicion), foto.posicion, _tono, volumen)
	return true


func suelo(lugar: Vector3) -> StringName:
	_rayo.from = lugar + Vector3.UP * ALTO
	_rayo.to = lugar + Vector3.DOWN * HONDO
	var toque := _parlantes.get_world_3d().direct_space_state.intersect_ray(_rayo)
	if not toque.is_empty():
		for grupo in SUELOS:
			if (toque["collider"] as Node).is_in_group(grupo):
				return grupo
	return COMUN
