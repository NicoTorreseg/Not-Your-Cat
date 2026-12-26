class_name Gato
extends CharacterBody3D
## El cuerpo del gato en el mundo. Junta una fuente de intencion, la maquina de movimiento y
## la de gestos. No dibuja: despues de cada paso entrega una foto de como quedo.

signal sucedio(hecho: Hecho)

const HECHO_DE_ACCION: Dictionary[Tipos.Accion, Hecho.Tipo] = {
	Tipos.Accion.LENGUA: Hecho.Tipo.LENGUA,
	Tipos.Accion.MAULLIDO: Hecho.Tipo.MAULLIDO,
	Tipos.Accion.DORMIR: Hecho.Tipo.DURMIO,
	Tipos.Accion.PEDIR: Hecho.Tipo.PIDIO,
	Tipos.Accion.BESO: Hecho.Tipo.BESO,
}

var numero := 0
var ajustes: AjustesMovimiento
var fuente := FuenteIntencion.new()
var rumbo := 0.0
## En una conversacion nadie lo atrapa.
var a_salvo := false
## Donde despierta si lo atrapan.
var guarida := Transform3D.IDENTITY
## Lo que se quiso hacer en el ultimo paso, para grabarlo.
var intencion := Intencion.new()
var memoria_salto: MemoriaSalto
var sensor: SensorTrepar
var manos: ManosGato
var entorno: EntornoGato
var suelo: SueloGato
var unas: UnasGato
var montura: MonturaGato
var forma: FormaGato
var _movimiento := MaquinaEstados.new()
var _accion := MaquinaEstados.new()


func _init(nuevos_ajustes: AjustesMovimiento, acciones: Array[DatosAccion]) -> void:
	ajustes = nuevos_ajustes
	memoria_salto = MemoriaSalto.new(ajustes)
	collision_layer = Tipos.Capa.ACTORES
	collision_mask = Tipos.Capa.MUNDO | Tipos.Capa.OBJETOS
	collision_mask |= Tipos.Capa.VECINOS | Tipos.Capa.VEHICULOS
	platform_floor_layers = Tipos.Capa.MUNDO
	floor_snap_length = 0.08
	floor_max_angle = deg_to_rad(50.0)
	sensor = SensorTrepar.new(self)
	suelo = SueloGato.new(self)
	unas = UnasGato.new(self, ajustes.metros_unas)
	montura = MonturaGato.new(self)
	forma = FormaGato.new(self)
	manos = ManosGato.new(self)
	entorno = EntornoGato.new(self)
	_movimiento.agregar(Tipos.Movimiento.SUELO, MovimientoSuelo.new(self))
	_movimiento.agregar(Tipos.Movimiento.AIRE, MovimientoAire.new(self))
	_movimiento.agregar(Tipos.Movimiento.TREPAR, MovimientoTrepar.new(self))
	_movimiento.agregar(Tipos.Movimiento.ATRAPADO, MovimientoAtrapado.new(self))
	_movimiento.agregar(Tipos.Movimiento.PARED, MovimientoPared.new(self))
	_accion.agregar(Tipos.Accion.NINGUNA, AccionNinguna.new(self))
	for datos in acciones:
		_accion.agregar(datos.accion, AccionGesto.new(self, datos))
	_movimiento.ir_a(Tipos.Movimiento.AIRE)
	_accion.ir_a(Tipos.Accion.NINGUNA)


func paso(delta: float) -> void:
	intencion = fuente.leer()
	if intencion.pide(Tipos.Boton.GUARIDA):
		ir_a_la_guarida()
	rumbo += montura.acompanar(delta)
	unas.pasar_tiempo(delta, _pisa() and not montura.agarrado)
	_movimiento.paso(intencion, delta)
	var viaje := montura.revisar(_pisa())
	if viaje != MonturaGato.SIN_CAMBIO:
		_avisar(viaje as Hecho.Tipo, &"")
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
	if montura.agarrado:
		nueva.estado = Tipos.Aspecto.AGAZAPADO
		nueva.avance_movimiento = unas.fuerza.parte()
	elif entorno.escondido:
		nueva.estado = Tipos.Aspecto.ESCONDIDO
	return nueva


## Deja al gato como estaba en una foto. Un gesto o una trepada a medias no se retoman.
func restaurar(anterior: FotoActor) -> void:
	global_position = anterior.posicion
	velocity = anterior.velocidad
	rumbo = anterior.rumbo
	rotation.y = rumbo
	memoria_salto.gastar()
	montura.olvidar()
	var en_suelo := anterior.movimiento == Tipos.Movimiento.SUELO
	_movimiento.ir_a(Tipos.Movimiento.SUELO if en_suelo else Tipos.Movimiento.AIRE)
	_accion.ir_a(Tipos.Accion.NINGUNA)


## Un gesto que pide la historia, sin boton.
func gesticular(accion: Tipos.Accion) -> void:
	_accion.ir_a(accion)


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
	montura.olvidar()
	_movimiento.ir_a(Tipos.Movimiento.ATRAPADO)


func movimiento_actual() -> Tipos.Movimiento:
	return _movimiento.actual as Tipos.Movimiento


func rapidez() -> float:
	return Vector2(velocity.x, velocity.z).length()


func puede(accion: Tipos.Accion) -> bool:
	return ReglasAccion.puede(accion, movimiento_actual(), rapidez(), manos.carga() != 0)


func uso_posible() -> Tipos.Uso:
	if montura.montado() and not (manos.carga() == 0 and manos.hay_que_tomar()):
		return Tipos.Uso.AGARRARSE
	if manos.carga() != 0:
		return Tipos.Uso.SOLTAR
	if manos.hay_que_tomar():
		return Tipos.Uso.TOMAR
	return Tipos.Uso.DORMIR if entorno.cama != null else Tipos.Uso.NADA


## Lo que un gesto provoca, en el instante que marcan sus datos.
func hacer_efecto(accion: Tipos.Accion) -> void:
	if accion == Tipos.Accion.ZARPAZO:
		if manos.carga() == 0:
			manos.pegar(numero)
		else:
			manos.tirar(montura.velocidad())
		return
	var donde_duerme := entorno.cama.nombre if entorno.cama != null else &""
	_avisar(HECHO_DE_ACCION[accion], donde_duerme if accion == Tipos.Accion.DORMIR else &"")


## Encara hacia donde se quiere ir, acelera y se desplaza chocando con el mundo.
func desplazar(hacia: Vector3, giro: float, cambio: float) -> void:
	rumbo = CalculoMovimiento.girar(rumbo, hacia, giro)
	rotation.y = rumbo
	var pedida := CalculoMovimiento.velocidad_pedida(hacia, ajustes) + suelo.resbalon()
	pedida += montura.patina() + montura.arrastre
	velocity = CalculoMovimiento.acercar(velocity, pedida, cambio)
	move_and_slide()


func impulsar_salto() -> void:
	memoria_salto.gastar()
	velocity.y = CalculoMovimiento.impulso_salto(ajustes.altura_salto, ajustes.gravedad)


func _pisa() -> bool:
	return movimiento_actual() == Tipos.Movimiento.SUELO


func _avisar(tipo: Hecho.Tipo, que: StringName) -> void:
	sucedio.emit(Hecho.crear(tipo, numero, que, global_position))
