class_name CamaraSeguimiento
extends Node3D
## Sigue a alguien desde atras. Se gira con el dedo y, si no la tocan, se acomoda sola.

const DISTANCIA := 1.75
const ALTURA_MIRADA := 0.42
const SENSIBILIDAD := 0.005
const INCLINACION := Vector2(-1.25, 0.35)
const SEGUIR_PLANO := 14.0
const SEGUIR_ALTURA := 6.0
const ESPERA := 1.4
const ACOMODARSE := 0.9
## Mirando normal, y cuando trepa: desde mas abajo y un poco de costado, para ver adonde va.
const CAIDA_NORMAL := -0.26
const CAIDA_TREPANDO := 0.1
const COSTADO_TREPANDO := 0.5
const GIRAR_TREPANDO := 2.2

var _brazo := SpringArm3D.new()
var _camara := Camera3D.new()
var _sin_tocar := 0.0
var _trepaba := false


func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_brazo.spring_length = DISTANCIA
	_brazo.margin = 0.05
	_brazo.collision_mask = Tipos.Capa.CAMARA
	var bola := SphereShape3D.new()
	bola.radius = 0.12
	_brazo.shape = bola
	_brazo.rotation.x = CAIDA_NORMAL
	_camara.fov = 64.0
	_camara.near = 0.05
	_camara.far = 400.0
	_brazo.add_child(_camara)
	add_child(_brazo)


func rumbo() -> float:
	return rotation.y


## Vuelve a ser la que se ve, despues de un sueno.
func activar() -> void:
	_camara.current = true


func girar(arrastre: Vector2) -> void:
	_sin_tocar = 0.0
	rotation.y = wrapf(rotation.y - arrastre.x * SENSIBILIDAD, -PI, PI)
	var inclinacion := _brazo.rotation.x - arrastre.y * SENSIBILIDAD
	_brazo.rotation.x = clampf(inclinacion, INCLINACION.x, INCLINACION.y)


func ubicar(lugar: Vector3, rumbo_actor: float) -> void:
	position = lugar + Vector3.UP * ALTURA_MIRADA
	rotation.y = rumbo_actor + PI


## Se llama en cada cuadro con el lugar ya suavizado de a quien sigue.
func seguir(lugar: Vector3, foto: FotoActor, delta: float) -> void:
	# El pasto se abre alrededor de a quien se sigue.
	RenderingServer.global_shader_parameter_set(&"lugar_gato", lugar)
	var buscado := lugar + Vector3.UP * ALTURA_MIRADA
	var plano := 1.0 - exp(-SEGUIR_PLANO * delta)
	position.x = lerpf(position.x, buscado.x, plano)
	position.z = lerpf(position.z, buscado.z, plano)
	position.y = lerpf(position.y, buscado.y, 1.0 - exp(-SEGUIR_ALTURA * delta))
	_sin_tocar += delta
	if foto.movimiento == Tipos.Movimiento.PARED:
		_mirar_la_pared(foto.rumbo, delta)
	else:
		_acomodar(foto.velocidad, delta)


## Gira despacio hacia donde va. Si viene de frente no hace nada, asi no marea.
func _acomodar(velocidad: Vector3, delta: float) -> void:
	if _trepaba:
		_inclinar(CAIDA_NORMAL, delta)
		_trepaba = absf(_brazo.rotation.x - CAIDA_NORMAL) > 0.01
	if _sin_tocar < ESPERA:
		return
	var de_costado := velocidad.dot(global_basis.x)
	rotation.y -= de_costado * ACOMODARSE * delta * 0.5


## Se corre para el costado que ya tenia mas cerca.
func _mirar_la_pared(rumbo_gato: float, delta: float) -> void:
	if _sin_tocar < ESPERA * 0.5:
		return
	_trepaba = true
	var atras := rumbo_gato + PI
	var lado := 1.0 if angle_difference(atras, rotation.y) >= 0.0 else -1.0
	var buscado := atras + lado * COSTADO_TREPANDO
	rotation.y = lerp_angle(rotation.y, buscado, 1.0 - exp(-GIRAR_TREPANDO * delta))
	_inclinar(CAIDA_TREPANDO, delta)


func _inclinar(caida: float, delta: float) -> void:
	_brazo.rotation.x = lerpf(_brazo.rotation.x, caida, 1.0 - exp(-GIRAR_TREPANDO * delta))
