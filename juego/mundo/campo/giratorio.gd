class_name Giratorio
extends Node3D
## Da vueltas despacio sobre su eje, como las aspas del molino.

@export var vueltas_por_minuto := 3.0


func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _process(delta: float) -> void:
	rotate_object_local(Vector3.BACK, vueltas_por_minuto / 60.0 * TAU * delta)
