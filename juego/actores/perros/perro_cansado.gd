class_name PerroCansado
extends Estado
## Se quedo sin aire, o ya atrapo al gato: jadea un rato y vuelve a lo suyo.

const DESCANSO := 4.0

var _perro: Perro
var _tiempo := 0.0


func _init(perro: Perro) -> void:
	_perro = perro


func entrar() -> void:
	_tiempo = 0.0
	_perro.pose = Tipos.Pose.JADEA


func paso(_intencion: Intencion, delta: float) -> int:
	_tiempo += delta
	_perro.caminata.quedarse(delta)
	return Tipos.Conducta.PATRULLA if _tiempo > DESCANSO else SEGUIR
