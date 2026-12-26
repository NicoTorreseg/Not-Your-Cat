class_name Pistas
extends Node3D
## Lo que ayuda a encontrar el camino sin tapar el juego: un aro de luz en el piso, justo donde hay
## que ponerse, y una flecha que sube por donde se trepa.

const ARO := preload("res://vista/pistas/aro.gdshader")
const FLECHA := preload("res://vista/pistas/flecha.gdshader")
const RADIO := 0.42
const BUSCA_PISO := 1.2
const DESPEGADO := 0.03
const MEDIDA_FLECHA := Vector2(0.62, 1.9)
## Altura del medio de la flecha y cuanto se separa de la pared.
const LUGAR_FLECHA := Vector3(0.0, 1.35, 0.34)

var _aro := MeshInstance3D.new()
var _flecha := MeshInstance3D.new()


func _init() -> void:
	var plano := PlaneMesh.new()
	plano.size = Vector2.ONE * RADIO * 2.6
	_preparar(_aro, plano, ARO)
	var parada := QuadMesh.new()
	parada.size = MEDIDA_FLECHA
	_preparar(_flecha, parada, FLECHA)


## El aro va pegado al piso, tambien si es un techo inclinado.
func marcar(lugar: Vector3) -> void:
	if _aro.visible and _aro.get_meta(&"lugar", Vector3.INF) == lugar:
		return
	_aro.set_meta(&"lugar", lugar)
	var alto := Vector3.UP * BUSCA_PISO
	var rayo := PhysicsRayQueryParameters3D.create(lugar + alto, lugar - alto, Tipos.Capa.MUNDO)
	var piso := get_world_3d().direct_space_state.intersect_ray(rayo)
	var normal: Vector3 = piso.get("normal", Vector3.UP)
	_aro.global_position = piso.get("position", lugar) + normal * DESPEGADO
	_aro.quaternion = Quaternion(Vector3.UP, normal)
	_aro.show()


func sin_marca() -> void:
	_aro.hide()


## `lugar` es el pie de la pared, mirando hacia afuera.
func mostrar_subida(lugar: Transform3D) -> void:
	_flecha.global_transform = lugar.translated_local(LUGAR_FLECHA)
	_flecha.show()


func sin_subida() -> void:
	_flecha.hide()


func _preparar(pieza: MeshInstance3D, malla: PrimitiveMesh, sombreador: Shader) -> void:
	var material := ShaderMaterial.new()
	material.shader = sombreador
	malla.material = material
	pieza.mesh = malla
	pieza.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pieza.hide()
	add_child(pieza)
