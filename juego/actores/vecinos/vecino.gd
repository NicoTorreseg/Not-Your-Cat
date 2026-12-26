class_name Vecino
extends CuerpoVecino
## Un habitante del pueblo. Escucha los hechos, decide con su animo y sale en una foto como
## cualquier actor. El pescador, la posadera y el monje son este mismo codigo con otros datos.

signal sucedio(hecho: Hecho)

const DISTANCIA_REGALO := 2.2
const CERCA := 0.95
const ALTURA_ALCANCE := 1.15
const DISTANCIA_ATRAPAR := 0.52

var numero := 0
var datos: DatosVecino
var paciencia: Paciencia
var sentidos: Sentidos
var caminata: Caminata
## Lugares de su rutina. La flecha azul de cada marca dice para donde mira al trabajar.
var rutina: Array[Transform3D] = []
## A quien culpa y donde fue la ultima vez.
var culpable: Gato
var sospecha := Vector3.ZERO
var _animo := MaquinaEstados.new()
var _presentes: Presentes
var _companeros: Dictionary[Gato, float] = {}


func _init(nuevos_datos: DatosVecino, presentes: Presentes) -> void:
	super()
	datos = nuevos_datos
	_presentes = presentes
	paciencia = Paciencia.new(datos.recuperacion)
	sentidos = Sentidos.new(self, datos.vista, datos.oido)
	caminata = Caminata.new(self, Esquive.new(self, presentes))
	_animo.agregar(Tipos.Animo.TRANQUILO, AnimoTranquilo.new(self))
	_animo.agregar(Tipos.Animo.CURIOSO, AnimoCurioso.new(self))
	_animo.agregar(Tipos.Animo.ENOJADO, AnimoEnojado.new(self))
	_animo.agregar(Tipos.Animo.PERSIGUIENDO, AnimoPersiguiendo.new(self))
	_animo.agregar(Tipos.Animo.CANSADO, AnimoCansado.new(self))
	_animo.agregar(Tipos.Animo.ENCARINADO, AnimoEncarinado.new(self))


func _ready() -> void:
	super()
	_animo.ir_a(Tipos.Animo.TRANQUILO)


func paso(delta: float) -> void:
	paciencia.pasar_tiempo(delta)
	_contar_compania(delta)
	var antes := animo()
	_animo.paso(null, delta)
	if animo() != antes:
		_avisar_animo()


func foto() -> FotoActor:
	var nueva := FotoActor.new()
	nueva.actor = numero
	nueva.clase = Tipos.Clase.VECINO
	nueva.posicion = global_position
	nueva.velocidad = velocity
	nueva.rumbo = rotation.y
	nueva.estado = animo()
	return nueva


func animo() -> Tipos.Animo:
	return _animo.actual as Tipos.Animo


## Lo deja como estaba en una foto. La paciencia y el camino no viajan: arrancan de nuevo.
func restaurar(anterior: FotoActor, gato: Gato) -> void:
	global_position = anterior.posicion
	velocity = anterior.velocidad
	rotation.y = anterior.rumbo
	culpable = gato
	sospecha = gato.global_position
	_animo.ir_a(anterior.estado)


## Se entera de algo que paso, si lo vio o lo oyo.
func enterarse(hecho: Hecho) -> void:
	var gato := _presentes.gato_numero(hecho.quien)
	if gato == null or animo() in [Tipos.Animo.PERSIGUIENDO, Tipos.Animo.ENOJADO]:
		return
	# Lo que se le cae a un gato al atraparlo no es otra travesura.
	if gato.movimiento_actual() == Tipos.Movimiento.ATRAPADO:
		return
	var lo_vio := sentidos.ve(gato) and sentidos.ve_lugar(hecho.donde)
	if hecho.tipo == Hecho.Tipo.SOLTADO and String(hecho.que) == datos.regalo:
		_recibir_regalo(gato, hecho)
	elif Paciencia.enternece(hecho.tipo) and lo_vio and animo() != Tipos.Animo.CANSADO:
		paciencia.calmar(Paciencia.TERNURAS[hecho.tipo])
		_cambiar(Tipos.Animo.ENCARINADO, gato, gato.global_position)
	elif not (lo_vio or sentidos.oye(hecho)):
		return
	elif Paciencia.molesta(hecho.tipo) and String(hecho.que) in datos.cuida:
		paciencia.molestar(hecho.tipo)
		var furia := lo_vio and paciencia.se_enojo()
		_cambiar(Tipos.Animo.ENOJADO if furia else Tipos.Animo.CURIOSO, gato, hecho.donde)
	elif hecho.tipo == Hecho.Tipo.MAULLIDO and animo() == Tipos.Animo.TRANQUILO:
		_cambiar(Tipos.Animo.CURIOSO, gato, hecho.donde)


## Ese gato ya no esta en la partida.
func olvidar(gato: Gato) -> void:
	_companeros.erase(gato)
	if culpable == gato:
		_animo.ir_a(Tipos.Animo.TRANQUILO)
		culpable = null
		_avisar_animo()


func alcanza(gato: Gato) -> bool:
	var falta := gato.global_position - global_position
	var altura := falta.y
	falta.y = 0.0
	return falta.length() < DISTANCIA_ATRAPAR and altura < ALTURA_ALCANCE and altura > -0.5


## Aparece ahi y ahi se queda: lo usa la historia.
func ponerse(lugar: Transform3D) -> void:
	rutina = [lugar]
	global_position = lugar.origin
	rotation.y = lugar.basis.get_euler().y
	_animo.ir_a(Tipos.Animo.TRANQUILO)


## Mira al gato, o le da la espalda.
func mirar_a(gato: Gato, si: bool) -> void:
	var hacia := (gato.global_position - global_position) * Vector3(1, 0, 1)
	if rutina.size() == 1 and not hacia.is_zero_approx():
		rutina[0].basis = Basis.looking_at(hacia if not si else -hacia, Vector3.UP)
		_animo.ir_a(Tipos.Animo.TRANQUILO)


func ablandarse(gato: Gato) -> void:
	_cambiar(Tipos.Animo.ENCARINADO, gato, gato.global_position)


## Cuando no esta en la escena, tampoco se lo choca.
func mostrarse(si: bool) -> void:
	visible = si
	collision_layer = Tipos.Capa.VECINOS if si else 0


## Lo pone a correr a alguien ya mismo, como en el comienzo de la historia.
func perseguir(gato: Gato) -> void:
	_cambiar(Tipos.Animo.PERSIGUIENDO, gato, gato.global_position)


func atrapar(gato: Gato) -> void:
	gato.atrapar()
	sucedio.emit(Hecho.crear(Hecho.Tipo.ATRAPADO, gato.numero, _nombre(), gato.global_position))


## Un gato quieto a sus pies termina ablandando a cualquiera.
func _contar_compania(delta: float) -> void:
	for gato in _presentes.gatos:
		var cerca := global_position.distance_to(gato.global_position) < CERCA
		if not cerca or gato.rapidez() > ReglasAccion.RAPIDEZ_QUIETO:
			_companeros[gato] = 0.0
			continue
		_companeros[gato] = _companeros.get(gato, 0.0) + delta
		if _companeros[gato] > datos.compania and animo() != Tipos.Animo.ENCARINADO:
			_companeros[gato] = 0.0
			_cambiar(Tipos.Animo.ENCARINADO, gato, gato.global_position)


func _recibir_regalo(gato: Gato, hecho: Hecho) -> void:
	if global_position.distance_to(hecho.donde) < DISTANCIA_REGALO:
		_cambiar(Tipos.Animo.ENCARINADO, gato, hecho.donde)


func _cambiar(nuevo: Tipos.Animo, gato: Gato, donde: Vector3) -> void:
	culpable = gato
	sospecha = donde
	var antes := animo()
	_animo.ir_a(nuevo)
	if nuevo != antes:
		_avisar_animo()


func _avisar_animo() -> void:
	var hecho := Hecho.crear(Hecho.Tipo.ANIMO, numero, _nombre(), global_position)
	sucedio.emit(hecho.con_valor(animo()))


func _nombre() -> StringName:
	return StringName(datos.modelo)
