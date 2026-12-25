@tool
class_name Adorno
extends StaticBody3D
## Una cosa grande que no se mueve: una casa, un puente, una mesa. Se choca con la misma
## forma que se ve.

@export var modelo: PackedScene
@export var se_choca := true
## Sin huecos: un barril, un fardo, una piedra. Se choca con su contorno.
@export var macizo := false
## Las cosas finas no frenan la camara.
@export var tapa_la_vista := true
## Si es mayor que cero, mas lejos que esto no se dibuja.
@export var alcance := 0.0


func _ready() -> void:
	var copia := modelo.instantiate()
	add_child(copia, false, INTERNAL_MODE_FRONT)
	for parte: GeometryInstance3D in copia.find_children("*", "GeometryInstance3D", true, false):
		parte.visibility_range_end = alcance
	collision_layer = 0
	if not se_choca:
		return
	collision_layer = Tipos.Capa.MUNDO | (Tipos.Capa.CAMARA if tapa_la_vista else 0)
	for malla in Modelos.mallas(modelo):
		var choque := CollisionShape3D.new()
		choque.shape = Modelos.contorno(malla) if macizo else Modelos.superficie(malla)
		add_child(choque, false, INTERNAL_MODE_FRONT)
