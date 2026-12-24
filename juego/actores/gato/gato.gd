class_name Gato
extends CharacterBody3D
## El cuerpo del gato en el mundo. Junta una fuente de intencion, la maquina de movimiento y
## la de gestos. No dibuja: despues de cada paso entrega una foto de como quedo.

const RADIO := 0.1
const ALTO := 0.27
const CABEZA := Vector3(0.0, 0.2, 0.12)
const RADIO_CABEZA := 0.07
const CAPA_MUNDO := 1
const CAPA_ACTORES := 2

var numero := 0
var ajustes: AjustesMovimiento
var fuente := FuenteIntencion.new()
var rumbo := 0.0
## Lo que se quiso hacer en el ultimo paso, para grabarlo.
var intencion := Intencion.new()
var memoria_salto: MemoriaSalto
var sensor: SensorTrepar
var _movimiento := MaquinaEstados.new()
var _accion := MaquinaEstados.new()


func _init(nuevos_ajustes: AjustesMovimiento, acciones: Array[DatosAccion]) -> void:
	ajustes = nuevos_ajustes
	memoria_salto = MemoriaSalto.new(ajustes)
	collision_layer = CAPA_ACTORES
	collision_mask = CAPA_MUNDO
	floor_snap_length = 0.08
	floor_max_angle = deg_to_rad(50.0)
	sensor = SensorTrepar.new(self)
	_movimiento.agregar(Tipos.Movimiento.SUELO, MovimientoSuelo.new(self))
	_movimiento.agregar(Tipos.Movimiento.AIRE, MovimientoAire.new(self))
	_movimiento.agregar(Tipos.Movimiento.TREPAR, MovimientoTrepar.new(self))
	_accion.agregar(Tipos.Accion.NINGUNA, AccionNinguna.new(self))
	for datos in acciones:
		_accion.agregar(datos.accion, AccionGesto.new(self, datos))
	_movimiento.ir_a(Tipos.Movimiento.AIRE)
	_accion.ir_a(Tipos.Accion.NINGUNA)


func _ready() -> void:
	var cuerpo := CapsuleShape3D.new()
	cuerpo.radius = RADIO
	cuerpo.height = ALTO
	_agregar_forma(cuerpo, Vector3.UP * ALTO * 0.5)
	# La cabeza sobresale del cuerpo: sin esto atravesaria las paredes.
	var cabeza := SphereShape3D.new()
	cabeza.radius = RADIO_CABEZA
	_agregar_forma(cabeza, CABEZA)


func paso(delta: float) -> void:
	intencion = fuente.leer()
	_movimiento.paso(intencion, delta)
	_accion.paso(intencion, delta)


func foto(numero_paso: int) -> FotoActor:
	var nueva := FotoActor.new()
	nueva.actor = numero
	nueva.paso = numero_paso
	nueva.posicion = global_position
	nueva.velocidad = velocity
	nueva.rumbo = rumbo
	nueva.movimiento = movimiento_actual()
	nueva.avance_movimiento = _movimiento.avance()
	nueva.accion = _accion.actual as Tipos.Accion
	nueva.avance_accion = _accion.avance()
	return nueva


## Deja al gato como estaba en una foto. Un gesto o una trepada a medias no se retoman.
func restaurar(anterior: FotoActor) -> void:
	global_position = anterior.posicion
	velocity = anterior.velocidad
	rumbo = anterior.rumbo
	rotation.y = rumbo
	memoria_salto.gastar()
	var en_suelo := anterior.movimiento == Tipos.Movimiento.SUELO
	_movimiento.ir_a(Tipos.Movimiento.SUELO if en_suelo else Tipos.Movimiento.AIRE)
	_accion.ir_a(Tipos.Accion.NINGUNA)


func movimiento_actual() -> Tipos.Movimiento:
	return _movimiento.actual as Tipos.Movimiento


func rapidez() -> float:
	return Vector2(velocity.x, velocity.z).length()


## Encara hacia donde se quiere ir, acelera y se desplaza chocando con el mundo.
func desplazar(hacia: Vector3, giro: float, cambio: float) -> void:
	rumbo = CalculoMovimiento.girar(rumbo, hacia, giro)
	rotation.y = rumbo
	var pedida := CalculoMovimiento.velocidad_pedida(hacia, ajustes)
	velocity = CalculoMovimiento.acercar(velocity, pedida, cambio)
	move_and_slide()


func impulsar_salto() -> void:
	memoria_salto.gastar()
	velocity.y = CalculoMovimiento.impulso_salto(ajustes.altura_salto, ajustes.gravedad)


func _agregar_forma(forma: Shape3D, lugar: Vector3) -> void:
	var nodo := CollisionShape3D.new()
	nodo.shape = forma
	nodo.position = lugar
	add_child(nodo)
