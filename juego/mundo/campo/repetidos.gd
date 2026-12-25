@tool
class_name Repetidos
extends StaticBody3D
## El mismo modelo muchas veces, apoyado en el terreno: arboles, cercas, piedras. Se agrupan
## por cercania para que el celular los dibuje de una sola vez.

const SECTOR := 24.0

@export var terreno: Terreno
@export var modelo: PackedScene
## Donde va cada uno: x, z, giro en radianes y tamano.
@export var lugares := PackedVector4Array()
## Con que se choca cada uno. Vacio y sin ser macizo: se atraviesa.
@export var choque: Shape3D
## Se choca con el contorno del modelo, en vez de con una forma aparte.
@export var macizo := false
## A que altura del suelo queda el centro del choque.
@export var altura_choque := 0.5
@export var alcance := 0.0
@export var con_sombra := true
@export var tapa_la_vista := false


func _ready() -> void:
	collision_layer = Tipos.Capa.MUNDO | (Tipos.Capa.CAMARA if tapa_la_vista else 0)
	var grupos: Dictionary[Vector2i, Array] = {}
	for lugar in lugares:
		var suelo := Vector3(lugar.x, terreno.altura(lugar.x, lugar.y), lugar.y)
		var giro := Basis(Vector3.UP, lugar.z)
		if choque != null:
			_agregar_choque(choque, Transform3D(giro, suelo + Vector3.UP * altura_choque))
		elif macizo:
			for malla in Modelos.mallas(modelo):
				_agregar_choque(Modelos.contorno(malla, lugar.w), Transform3D(giro, suelo))
		var sector := Vector2i((Vector2(lugar.x, lugar.y) / SECTOR).floor())
		grupos.get_or_add(sector, []).append(Transform3D(giro.scaled(Vector3.ONE * lugar.w), suelo))
	for sector in grupos:
		var centro := Vector3(sector.x + 0.5, 0.0, sector.y + 0.5) * SECTOR
		for malla in Modelos.mallas(modelo):
			_dibujar(malla, grupos[sector], centro)


func _agregar_choque(cual: Shape3D, donde: Transform3D) -> void:
	var forma := CollisionShape3D.new()
	forma.shape = cual
	forma.transform = donde
	add_child(forma, false, INTERNAL_MODE_FRONT)


func _dibujar(malla: Mesh, puestos: Array, centro: Vector3) -> void:
	var copias := MultiMesh.new()
	copias.transform_format = MultiMesh.TRANSFORM_3D
	copias.mesh = malla
	copias.instance_count = puestos.size()
	for i in puestos.size():
		var puesto: Transform3D = puestos[i]
		copias.set_instance_transform(i, puesto.translated(-centro))
	var grupo := MultiMeshInstance3D.new()
	grupo.multimesh = copias
	grupo.position = centro
	grupo.visibility_range_end = alcance
	if not con_sombra:
		grupo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(grupo, false, INTERNAL_MODE_FRONT)
