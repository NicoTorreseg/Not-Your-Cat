class_name EntornoGato
extends RefCounted
## En que rincones esta parado un gato, y si ya anduvo lo suficiente para hacer desastre.

const ALTURA := 0.1
const MAXIMO := 4

## Rincon donde se puede dormir, o null.
var cama: Rincon
var escondido := false
## Pisa agua: los perros le pierden el rastro.
var mojado := false
var _gato: CharacterBody3D
var _andado: Dictionary[Rincon, float] = {}
var _ultimo_lugar := Vector3.INF
var _consulta := PhysicsPointQueryParameters3D.new()


func _init(gato: CharacterBody3D) -> void:
	_gato = gato
	_consulta.collide_with_areas = true
	_consulta.collide_with_bodies = false
	_consulta.collision_mask = Tipos.Capa.RINCONES


## Devuelve el rincon que se acaba de arruinar, o null.
func revisar() -> Rincon:
	var lugar := _gato.global_position
	var paso := lugar.distance_to(_ultimo_lugar) if _ultimo_lugar.is_finite() else 0.0
	_ultimo_lugar = lugar
	cama = null
	escondido = false
	mojado = false
	var actuales := _rincones(lugar)
	for viejo: Rincon in _andado.keys():
		if viejo not in actuales:
			_andado.erase(viejo)
	for rincon in actuales:
		if rincon.tipo == Rincon.Tipo.CAMA:
			cama = rincon
		elif rincon.tipo == Rincon.Tipo.ESCONDITE:
			escondido = true
		elif rincon.tipo == Rincon.Tipo.CHARCO:
			mojado = true
		elif _termino(rincon, paso):
			return rincon
	return null


func _termino(rincon: Rincon, paso: float) -> bool:
	var antes: float = _andado.get(rincon, 0.0)
	_andado[rincon] = antes + paso
	return antes < rincon.metros and antes + paso >= rincon.metros


func _rincones(lugar: Vector3) -> Array[Rincon]:
	_consulta.position = lugar + Vector3.UP * ALTURA
	var lista: Array[Rincon] = []
	for choque in _gato.get_world_3d().direct_space_state.intersect_point(_consulta, MAXIMO):
		var rincon := choque["collider"] as Rincon
		if rincon != null:
			lista.append(rincon)
	return lista
