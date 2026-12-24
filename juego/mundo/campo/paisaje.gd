@tool
class_name Paisaje
extends Node3D
## Un modelo que solo se mira: no se choca ni hace sombra.

@export var modelo: PackedScene
## Reemplaza la pintura del modelo, por ejemplo por agua.
@export var material: Material


func _ready() -> void:
	for malla in Modelos.mallas(modelo):
		var parte := MeshInstance3D.new()
		parte.mesh = malla
		parte.material_override = material
		parte.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(parte, false, INTERNAL_MODE_FRONT)
