class_name Gato
extends CharacterBody3D
## El cuerpo del gato en el mundo. Junta una fuente de intencion, la maquina de movimiento y
## la de gestos. No dibuja: despues de cada paso entrega una foto de como quedo.

signal sucedio(hecho: Hecho)

const RADIO := 0.1
const ALTO := 0.27
const CABEZA := Vector3(0.0, 0.2, 0.12)
const RADIO_CABEZA := 0.07
## Rapidez con la que se baja de la cabeza de un vecino.
const BAJARSE := 1.5
const HECHO_DE_ACCION: Dictionary[Tipos.Accion, Hecho.Tipo] = {
	Tipos.Accion.LENGUA: Hecho.Tipo.LENGUA,
	Tipos.Accion.MAULLIDO: Hecho.Tipo.MAULLIDO,
	Tipos.Accion.DORMIR: Hecho.Tipo.DURMIO,
	Tipos.Accion.PEDIR: Hecho.Tipo.PIDIO,
}

var numero := 0
var ajustes: AjustesMovimiento
var fuente := FuenteIntencion.new()
var rumbo := 0.0
## Donde despierta si lo atrapan.
var guarida := Transform3D.IDENTITY
## Lo que se quiso hacer en el ultimo paso, para grabarlo.
var intencion := Intencion.new()
var memoria_salto: MemoriaSalto
var sensor: SensorTrepar
var manos: ManosGato
var entorno: EntornoGato
## Lo ultimo que piso. En algunos pasos la fisica no avisa que lo esta tocando.
var _suelo: CollisionObject3D
var _movimiento := MaquinaEstados.new()
var _accion := MaquinaEstados.new()


func _init(nuevos_ajustes: AjustesMovimiento, acciones: Array[DatosAccion]) -> void:
	ajustes = nuevos_ajustes
	memoria_salto = MemoriaSalto.new(ajustes)
	collision_layer = Tipos.Capa.ACTORES
	collision_mask = Tipos.Capa.MUNDO | Tipos.Capa.OBJETOS | Tipos.Capa.VECINOS
	platform_floor_layers = Tipos.Capa.MUNDO
	floor_snap_length = 0.08
	floor_max_angle = deg_to_rad(50.0)
	sensor = SensorTrepar.new(self)
	manos = ManosGato.new(self)
	entorno = EntornoGato.new(self)
	_movimiento.agregar(Tipos.Movimiento.SUELO, MovimientoSuelo.new(self))
	_movimiento.agregar(Tipos.Movimiento.AIRE, MovimientoAire.new(self))
	_movimiento.agregar(Tipos.Movimiento.TREPAR, MovimientoTrepar.new(self))
	_movimiento.agregar(Tipos.Movimiento.ATRAPADO, MovimientoAtrapado.new(self))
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
	if intencion.pide(Tipos.Boton.GUARIDA):
		ir_a_la_guarida()
	_movimiento.paso(intencion, delta)
	_accion.paso(intencion, delta)
	manos.empujar(numero)
	manos.llevar()
	var arruinado := entorno.revisar()
	if arruinado != null:
		_avisar(Hecho.Tipo.RINCON, arruinado.nombre)


func foto() -> FotoActor:
	var nueva := FotoActor.new()
	nueva.actor = numero
	nueva.posicion = global_position
	nueva.velocidad = velocity
	nueva.rumbo = rumbo
	nueva.movimiento = movimiento_actual()
	nueva.avance_movimiento = _movimiento.avance()
	nueva.accion = _accion.actual as Tipos.Accion
	nueva.avance_accion = _accion.avance()
	nueva.carga = manos.carga()
	nueva.estado = int(entorno.escondido)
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


func ir_a_la_guarida() -> void:
	manos.soltar()
	var foto_guarida := FotoActor.new()
	foto_guarida.posicion = guarida.origin
	foto_guarida.rumbo = guarida.basis.get_euler().y
	restaurar(foto_guarida)


func atrapar() -> void:
	if movimiento_actual() == Tipos.Movimiento.ATRAPADO:
		return
	_accion.ir_a(Tipos.Accion.NINGUNA)
	_movimiento.ir_a(Tipos.Movimiento.ATRAPADO)


func movimiento_actual() -> Tipos.Movimiento:
	return _movimiento.actual as Tipos.Movimiento


func rapidez() -> float:
	return Vector2(velocity.x, velocity.z).length()


func puede(accion: Tipos.Accion) -> bool:
	return ReglasAccion.puede(accion, movimiento_actual(), rapidez(), manos.carga() != 0)


func uso_posible() -> Tipos.Uso:
	if manos.carga() != 0:
		return Tipos.Uso.SOLTAR
	if manos.hay_que_tomar():
		return Tipos.Uso.TOMAR
	return Tipos.Uso.DORMIR if entorno.cama != null else Tipos.Uso.NADA


## Lo que un gesto provoca, en el instante que marcan sus datos.
func hacer_efecto(accion: Tipos.Accion) -> void:
	if accion == Tipos.Accion.ZARPAZO:
		manos.pegar(numero)
		return
	var donde_duerme := entorno.cama.nombre if entorno.cama != null else &""
	_avisar(HECHO_DE_ACCION[accion], donde_duerme if accion == Tipos.Accion.DORMIR else &"")


## Encara hacia donde se quiere ir, acelera y se desplaza chocando con el mundo.
func desplazar(hacia: Vector3, giro: float, cambio: float) -> void:
	rumbo = CalculoMovimiento.girar(rumbo, hacia, giro)
	rotation.y = rumbo
	var pedida := CalculoMovimiento.velocidad_pedida(hacia, ajustes) + resbalon()
	velocity = CalculoMovimiento.acercar(velocity, pedida, cambio)
	move_and_slide()


## Hacia donde lo lleva la pendiente. En madera, tejas y piedra tallada las unas agarran; en
## tierra y rocas, que declaran cuanta friccion tienen, no tanto.
func resbalon() -> Vector3:
	if not is_on_floor():
		return Vector3.ZERO
	for i in get_slide_collision_count():
		var choque := get_slide_collision(i)
		if choque.get_normal().y > cos(floor_max_angle):
			_suelo = choque.get_collider()
	if _suelo is CuerpoVecino:
		# Nadie se queda parado en la cabeza de otro.
		var afuera: Vector3 = global_position - _suelo.global_position
		return Vector3(afuera.x, 0.0, afuera.z + 0.01).normalized() * BAJARSE
	if _suelo is StaticBody3D and _suelo.physics_material_override != null:
		var agarre: float = _suelo.physics_material_override.friction
		return CalculoMovimiento.resbalon(get_floor_normal(), agarre)
	return Vector3.ZERO


func impulsar_salto() -> void:
	memoria_salto.gastar()
	velocity.y = CalculoMovimiento.impulso_salto(ajustes.altura_salto, ajustes.gravedad)


func _avisar(tipo: Hecho.Tipo, que: StringName) -> void:
	sucedio.emit(Hecho.crear(tipo, numero, que, global_position))


func _agregar_forma(forma: Shape3D, lugar: Vector3) -> void:
	var nodo := CollisionShape3D.new()
	nodo.shape = forma
	nodo.position = lugar
	add_child(nodo)
