class_name SombraGato
extends Node3D
## Mancha redonda debajo del gato. Marca donde va a caer aunque las sombras esten apagadas.

const ALCANCE := 6.0
const LADO := 0.42
const SOMBREADOR := preload("res://vista/gato/sombra_gato.gdshader")

## Inclinacion del piso que hay debajo.
var normal := Vector3.UP
var _rayo := RayCast3D.new()
var _mancha := MeshInstance3D.new()
var _material := ShaderMaterial.new()


func _init() -> void:
	_rayo.position.y = 0.12
	_rayo.target_position = Vector3.DOWN * ALCANCE
	_rayo.enabled = false
	add_child(_rayo)
	var plano := PlaneMesh.new()
	plano.size = Vector2.ONE * LADO
	_material.shader = SOMBREADOR
	_mancha.mesh = plano
	_mancha.material_override = _material
	_mancha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mancha)


func apoyar() -> void:
	_rayo.force_raycast_update()
	_mancha.visible = _rayo.is_colliding()
	if not _mancha.visible:
		normal = Vector3.UP
		return
	normal = _rayo.get_collision_normal()
	var altura := global_position.y - _rayo.get_collision_point().y
	_mancha.global_position = _rayo.get_collision_point() + normal * 0.006
	_mancha.quaternion = Quaternion(Vector3.UP, normal)
	_material.set_shader_parameter("fuerza", 0.5 * clampf(1.0 - altura / ALCANCE, 0.25, 1.0))
