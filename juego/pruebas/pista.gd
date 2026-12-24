class_name Pista
extends Zona
## Zona vacia para las pruebas: un piso y los bloques que cada caso agregue.

const LARGO_PISO := 60.0


func _init() -> void:
	altura_agua = -5.0
	agregar(Vector3(0, -0.5, 0), Vector3(LARGO_PISO, 1.0, LARGO_PISO))


## El lugar es el centro de la base del bloque.
func agregar_sobre_piso(lugar: Vector3, medida: Vector3) -> void:
	agregar(lugar + Vector3.UP * medida.y * 0.5, medida)


func agregar(centro: Vector3, medida: Vector3) -> void:
	var bloque := Bloque.new()
	bloque.medida = medida
	bloque.position = centro
	add_child(bloque)
