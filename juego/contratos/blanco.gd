class_name Blanco
extends Node3D
## Un lugar al que se le puede acertar tirando algo con la boca. Su dueno lo revisa en cada paso.

signal acertado(que: StringName, quien: int)

@export var radio := 0.4
## Con esto en falso, tirarle no apunta solo ni hace nada.
var activo := true
## Se mueve con el dueno: el que tira tiene que anticiparse.
var velocidad := Vector3.ZERO
var _consulta := PhysicsShapeQueryParameters3D.new()


func _init() -> void:
	add_to_group(&"blancos")
	_consulta.shape = SphereShape3D.new()
	_consulta.collision_mask = Tipos.Capa.OBJETOS


func revisar() -> void:
	if not activo:
		return
	(_consulta.shape as SphereShape3D).radius = radio
	_consulta.transform.origin = global_position
	for choque in get_world_3d().direct_space_state.intersect_shape(_consulta, 6):
		var cosa := Agarrable.de(choque["collider"])
		if cosa != null and cosa.en_vuelo:
			cosa.en_vuelo = false
			acertado.emit(cosa.nombre, cosa.ultimo)
