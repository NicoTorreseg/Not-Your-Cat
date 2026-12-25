class_name PunteriaGato
extends RefCounted
## Con que envion sale lo que tira un gato. Si hay un blanco mas o menos adelante, le apunta solo.

const ALCANCE := 7.0
const MEDIO_ANGULO := 0.75
const ADELANTE := 4.6
const ARRIBA := 2.2
const GRAVEDAD := 9.8
## Parte de la velocidad que la fisica le saca por segundo a todo lo que vuela.
const FRENO_DEL_AIRE := 0.1
## Segundos que vuela: un poco mas cuanto mas lejos.
const VUELO := Vector2(0.5, 0.16)

var _gato: CharacterBody3D


func _init(gato: CharacterBody3D) -> void:
	_gato = gato


## `propia`: la velocidad de lo que lleva al gato. Lo que tira sale con ella.
func envion(boca: Vector3, propia: Vector3) -> Vector3:
	var blanco := _mejor(boca)
	if blanco == null:
		return propia + _gato.global_basis.z * ADELANTE + Vector3.UP * ARRIBA
	var falta := blanco.global_position - boca
	var segundos := VUELO.x + VUELO.y * Vector2(falta.x, falta.z).length()
	var justa := blanco.velocidad + falta / segundos + Vector3.UP * GRAVEDAD * segundos * 0.5
	return justa / (1.0 - FRENO_DEL_AIRE * segundos * 0.5)


func _mejor(boca: Vector3) -> Blanco:
	var elegido: Blanco = null
	var menor := MEDIO_ANGULO
	for candidato: Blanco in _gato.get_tree().get_nodes_in_group(&"blancos"):
		var falta := candidato.global_position - boca
		falta.y = 0.0
		if not candidato.activo or falta.length() > ALCANCE:
			continue
		# Muy cerca no importa hacia donde mira: lo tiene debajo del hocico.
		var angulo := _gato.global_basis.z.angle_to(falta) if falta.length() > 0.5 else 0.0
		if angulo < menor:
			menor = angulo
			elegido = candidato
	return elegido
