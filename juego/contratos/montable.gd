class_name Montable
extends Node
## Componente de algo que se mueve y sobre lo que se puede viajar.

## Lo que se mueve. Lo pone su dueno.
var cuerpo: Node3D
## Hacia donde va y cuanto dobla en este paso. Lo escribe su dueno.
var velocidad := Vector3.ZERO
var giro := 0.0
## Lo que empuja a quien va arriba: la curva, la frenada, un volantazo.
var empujon := Vector3.ZERO


static func de(cosa: Object) -> Montable:
	if cosa is Node:
		for hijo in (cosa as Node).get_children(true):
			if hijo is Montable:
				return hijo
	return null


func velocidad_en(punto: Vector3) -> Vector3:
	return velocidad + (Vector3.UP * giro).cross(punto - cuerpo.global_position)
