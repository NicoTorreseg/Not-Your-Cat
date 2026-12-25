class_name Solido
extends StaticBody3D
## Muchas cajas que se chocan en un solo cuerpo. Las escribe arte/tokio/zona.py, con las mismas
## medidas con las que se dibuja el edificio.

const POR_CAJA := 6
const POR_RAMPA := 8

## De a seis: centro y medida.
@export var cajas := PackedFloat32Array()
## De a ocho: centro, medida, y cuanto se inclina y hacia donde mira.
@export var rampas := PackedFloat32Array()
## De a nueve: las tres puntas de cada triangulo, para lo que no se parece a una caja.
@export var caras := PackedFloat32Array()


func _ready() -> void:
	for i in range(0, cajas.size(), POR_CAJA):
		_agregar(_de(cajas, i + 3), Transform3D(Basis(), _de(cajas, i)))
	for i in range(0, rampas.size(), POR_RAMPA):
		var giro := Basis.from_euler(Vector3(rampas[i + 6], rampas[i + 7], 0.0))
		_agregar(_de(rampas, i + 3), Transform3D(giro, _de(rampas, i)))
	if not caras.is_empty():
		_agregar_forma()


func _agregar_forma() -> void:
	var puntas := PackedVector3Array()
	for i in range(0, caras.size(), 3):
		puntas.append(_de(caras, i))
	var forma := ConcavePolygonShape3D.new()
	forma.set_faces(puntas)
	_poner(forma, Transform3D())


func _de(numeros: PackedFloat32Array, desde: int) -> Vector3:
	return Vector3(numeros[desde], numeros[desde + 1], numeros[desde + 2])


func _agregar(medida: Vector3, lugar: Transform3D) -> void:
	var forma := BoxShape3D.new()
	forma.size = medida
	_poner(forma, lugar)


func _poner(forma: Shape3D, lugar: Transform3D) -> void:
	var nodo := CollisionShape3D.new()
	nodo.shape = forma
	nodo.transform = lugar
	add_child(nodo)
