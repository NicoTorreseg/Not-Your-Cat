class_name PerroActua
extends Estado
## Hace lo que pide la historia: quedarse mirando a alguien, dormir, correr hasta un lugar o
## sacudirse despues de un golpe. Lo que tiene un final sigue solo con lo que venia haciendo.

const GRUNE_CERCA := 7.0

## Lo que muestra quieto. Con NADA y alguien enfrente, le grune si esta cerca.
var pose := Tipos.Pose.NADA
## Adonde va primero, corriendo. Vector3.INF: a ningun lado.
var destino := Vector3.INF
## Segundos que se queda despues de llegar. INF: hasta que le digan otra cosa.
var dura := INF
var _despues := Tipos.Conducta.PATRULLA
var _perro: Perro


func _init(perro: Perro) -> void:
	_perro = perro


## Lo que va a hacer desde ahora. Se llama antes de pasar a este estado.
func preparar(nueva: Tipos.Pose, hasta := Vector3.INF, segundos := INF) -> void:
	pose = nueva
	destino = hasta
	dura = segundos
	var venia := _perro.conducta()
	_despues = venia if venia == Tipos.Conducta.PERSIGUE else Tipos.Conducta.PATRULLA


func entrar() -> void:
	_perro.caminata.olvidar()
	_perro.pose = Tipos.Pose.NADA


func paso(_intencion: Intencion, delta: float) -> int:
	if destino.is_finite():
		if _perro.caminata.avanzar(destino, _perro.datos.velocidad_correr, delta):
			destino = Vector3.INF
		return SEGUIR
	dura -= delta
	if dura <= 0.0:
		return _despues
	_perro.caminata.quedarse(delta)
	_perro.pose = pose
	var gato := _perro.presa
	if gato != null and pose != Tipos.Pose.DORMIDO:
		_perro.mirar(gato.global_position, delta)
		if pose == Tipos.Pose.NADA and not _perro.tregua:
			var cerca := _perro.distancia(gato.global_position) < GRUNE_CERCA
			_perro.pose = Tipos.Pose.GRUNE if cerca else Tipos.Pose.NADA
	return SEGUIR


func salir() -> void:
	_perro.pose = Tipos.Pose.NADA
