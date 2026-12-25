class_name CuerpoVecino
extends CharacterBody3D
## Lo que ocupa una persona. El que se suma a una partida solo tiene esto de cada vecino:
## alcanza para que su gato se los choque igual que en el celular del anfitrion.

const RADIO := 0.21
const ALTO := 1.62


func _init() -> void:
	collision_layer = Tipos.Capa.VECINOS
	collision_mask = 0


func _ready() -> void:
	var forma := CapsuleShape3D.new()
	forma.radius = RADIO
	forma.height = ALTO
	var nodo := CollisionShape3D.new()
	nodo.shape = forma
	nodo.position.y = ALTO * 0.5
	add_child(nodo)
