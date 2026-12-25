class_name CuerpoPerro
extends CharacterBody3D
## Lo que ocupa un perro. El que se suma a una partida solo tiene esto de cada uno: alcanza
## para que su gato se lo choque igual que en el celular del anfitrion.

## Parte del largo que ocupa de verdad, visto de arriba y para cualquier lado.
const PARTE_DEL_LARGO := 0.36

var datos: DatosPerro


func _init(nuevos_datos: DatosPerro) -> void:
	datos = nuevos_datos
	collision_layer = Tipos.Capa.VECINOS
	collision_mask = 0


func _ready() -> void:
	var forma := BoxShape3D.new()
	forma.size = Vector3(datos.ancho, datos.alto, datos.largo)
	var nodo := CollisionShape3D.new()
	nodo.shape = forma
	nodo.position.y = datos.alto * 0.5
	add_child(nodo)


func radio() -> float:
	return maxf(datos.largo * PARTE_DEL_LARGO, datos.ancho * 0.5)
