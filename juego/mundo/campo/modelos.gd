class_name Modelos
extends RefCounted
## Saca de un modelo importado las mallas sueltas, para repetirlas o para chocarlas. Los
## modelos del campo se exportan sin mover: sus partes ya estan en su lugar.


static func mallas(modelo: PackedScene) -> Array[Mesh]:
	var lista: Array[Mesh] = []
	var copia := modelo.instantiate()
	for parte: MeshInstance3D in copia.find_children("*", "MeshInstance3D", true, false):
		lista.append(parte.mesh)
	copia.free()
	return lista
