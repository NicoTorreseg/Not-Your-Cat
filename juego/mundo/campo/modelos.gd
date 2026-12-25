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


## La forma que se ve, con sus huecos.
static func superficie(malla: Mesh) -> ConcavePolygonShape3D:
	var forma := malla.create_trimesh_shape()
	# Un toldo o un techo se pisan de arriba y se chocan de abajo.
	forma.backface_collision = true
	return forma


## Como si la envolvieran con papel: sin huecos y sin rincones donde quedar atrapado.
static func contorno(malla: Mesh, tamano := 1.0) -> ConvexPolygonShape3D:
	var forma := malla.create_convex_shape(true, true)
	var puntos := forma.points
	for i in puntos.size():
		puntos[i] *= tamano
	forma.points = puntos
	return forma
