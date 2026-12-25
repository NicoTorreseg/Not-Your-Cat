class_name Trepable
extends Node
## Componente de una superficie donde las unas agarran. Lo que no lo tiene no se trepa: el
## cemento y el vidrio no llevan nada.

## Cuanto cansa: 1 es lo normal. Con enredadera menos, con chapa mas.
@export var costo := 1.0


static func de(cosa: Object) -> Trepable:
	if cosa is Node:
		for hijo in (cosa as Node).get_children(true):
			if hijo is Trepable:
				return hijo
	return null
