class_name PerroActua
extends Estado
## Quieto y mirando a alguien, mientras la historia no diga otra cosa.

const GRUNE_CERCA := 7.0

var _perro: Perro


func _init(perro: Perro) -> void:
	_perro = perro


func entrar() -> void:
	_perro.caminata.olvidar()
	_perro.pose = Tipos.Pose.NADA


func paso(_intencion: Intencion, delta: float) -> int:
	var gato := _perro.presa
	_perro.caminata.quedarse(delta)
	if gato != null:
		_perro.mirar(gato.global_position, delta)
		var cerca := _perro.distancia(gato.global_position) < GRUNE_CERCA
		_perro.pose = Tipos.Pose.GRUNE if cerca else Tipos.Pose.NADA
	return SEGUIR


func salir() -> void:
	_perro.pose = Tipos.Pose.NADA
