class_name Comediante
extends FuenteIntencion
## Juega los actos 2 y 3. Para cada tipo de paso sabe que hacer: tirar latas, abrir trabas a tiempo,
## caminar despacio, hacer ojitos cuando lo miran. Por donde ir se lo dice CAMINOS.

const CAMINOS: Dictionary[String, Array] = {
	"mision.bombo.agua": [Vector3(-24.8, 0.02, 7.6)],
	"mision.bombo.puerta": [Vector3(-25.6, 0.02, 9.5), Vector3(-24.6, 0.02, 12.3)],
	"mision.bombo.trabas": [Vector3(-24.6, 0.02, 12.35)],
	"mision.bombo.foto": [Vector3(-24.9, 0.02, 12.9), Vector3(-23.3, 0.02, 13.3)],
	"mision.aiko.fideos":
	[
		Vector3(-6.1, 0.04, -3.3),
		"usar",
		Vector3(-7.4, 0.04, -3.0),
		Vector3(-11.9, 0.04, -3.2),
		Vector3(-12.15, 5.64, -3.75),
		Vector3(-13.6, 5.64, -4.0),
		Vector3(-16.6, 5.64, -4.0),
	],
	"mision.noche_1.carrera":
	[
		Vector3(28.3, 13.02, -11.6),
		Vector3(26.4, 9.62, -11.6),
		Vector3(24.08, 9.97, -10.4),
		Vector3(19.0, 6.24, -10.2),
		Vector3(15.6, 6.22, -14.3),
		Vector3(12.5, 7.82, -14.3),
		Vector3(9.4, 9.42, -14.3),
		Vector3(7.0, 9.42, -9.5),
		Vector3(0.08, 9.77, -9.5),
		Vector3(-4.4, 8.42, -9.5),
	],
}
## Por la maquina, al toldo de los fideos.
const AL_TOLDO: Array[Vector3] = [
	Vector3(-10.45, 0.04, -3.2),
	Vector3(-10.45, 0.72, -4.15),
	Vector3(-9.25, 1.9, -4.1),
	Vector3(-7.4, 2.74, -3.9)
]
const DESPACIO := 0.32
## Toque de boton cada tantos pasos, para que se note que lo suelta.
const TOQUE := 20
const ARRIBA := 1.0

var _simulacion: Simulacion
var _gato: Gato
var _torpe := false
var _paso: DatosPaso
var _restan: Array = []
var _bot: Bot
var _polizon: Polizon
var _reloj := 0
var _frenado := 0


func _init(simulacion: Simulacion, gato: Gato, torpe := false) -> void:
	_simulacion = simulacion
	_gato = gato
	_torpe = torpe
	gato.fuente = self


func leer() -> Intencion:
	_reloj += 1
	var historia := _simulacion.historia
	var ahora := historia.paso_actual()
	if ahora == null or historia.regla() == null:
		return Intencion.new()
	if ahora != _paso:
		_paso = ahora
		volver_a_empezar()
	return _actuar(ahora.tipo, historia.regla())


func _actuar(tipo: DatosPaso.Tipo, regla: ReglaPaso) -> Intencion:
	var hace := {
		DatosPaso.Tipo.DISTRAER: _tirar_latas,
		DatosPaso.Tipo.ABRIR: _abrir.bind(regla.pestillo()),
		DatosPaso.Tipo.PEDIR: _apretar.bind(Tipos.Boton.PEDIR, 60 * 5),
		DatosPaso.Tipo.DUELO: _duelo,
		DatosPaso.Tipo.LOGRAR: _frenar_la_camioneta,
		DatosPaso.Tipo.DECIDIR: _dormir_al_lado,
		DatosPaso.Tipo.DAR: _apretar.bind(Tipos.Boton.USAR, TOQUE * 4),
	}
	var accion: Callable = hace.get(tipo, _caminar)
	return accion.call()


func volver_a_empezar() -> void:
	_restan = CAMINOS.get(_paso.cartel, []).duplicate()
	_bot = null
	_polizon = null


func donde() -> String:
	return "%s, en %s" % [_paso.cartel if _paso != null else "", _gato.global_position]


func _apretar(boton: Tipos.Boton, cada: int) -> Intencion:
	return Intencion.crear(Vector3.ZERO, boton if _reloj % cada == 0 else 0)


func _caminar() -> Intencion:
	if _bot != null and not _bot.llego():
		_bot.ganas = DESPACIO if _paso.tipo == DatosPaso.Tipo.SIGILO else 1.0
		return _bot.leer()
	if _restan.is_empty():
		var metas := _simulacion.historia.metas(_gato.foto())
		if _paso.tipo == DatosPaso.Tipo.TRAER and _gato.manos.hay_que_tomar():
			return _apretar(Tipos.Boton.USAR, TOQUE)
		return _ir_a(metas[0]) if not metas.is_empty() else Intencion.new()
	if _restan[0] is String:
		if _gato.manos.carga() != 0:
			_restan.pop_front()
		return _apretar(Tipos.Boton.USAR, TOQUE)
	var tramo: Array[Vector3] = []
	while not _restan.is_empty() and _restan[0] is Vector3:
		tramo.append(_restan.pop_front())
	_bot = Bot.torpe(_gato, tramo, _reloj) if _torpe else Bot.habil(_gato, tramo)
	_gato.fuente = self
	return Intencion.new()


func _ir_a(lugar: Vector3, fuerza := 0.6) -> Intencion:
	var falta := (lugar - _gato.global_position) * Vector3(1, 0, 1)
	if falta.length() < 0.08:
		return Intencion.new()
	var cerca := minf(fuerza, 0.25 + falta.length())
	return Intencion.crear(falta.normalized() * cerca)


## Agarra una lata, se asoma y la tira a la calle.
func _tirar_latas() -> Intencion:
	if _bot != null and not _bot.llego():
		return _bot.leer()
	if _gato.global_position.y < ARRIBA and _gato.movimiento_actual() == Tipos.Movimiento.SUELO:
		_bot = Bot.habil(_gato, AL_TOLDO.duplicate())
		_gato.fuente = self
		return Intencion.new()
	if _gato.manos.carga() == 0:
		if _gato.manos.hay_que_tomar():
			return _apretar(Tipos.Boton.USAR, TOQUE)
		return _ir_a(_simulacion.historia.metas(_gato.foto())[0])
	var a_la_calle := Vector3.BACK
	if _gato.global_basis.z.dot(a_la_calle) < 0.95:
		return Intencion.crear(a_la_calle * 0.25)
	return _apretar(Tipos.Boton.ZARPAZO, 90)


func _abrir(pestillo: Pestillo) -> Intencion:
	if pestillo == null and _gato.global_position.y > ARRIBA:
		# Se baja por atras; con saltitos, por si hay algo en el medio del techo.
		var atras := _simulacion.zona.lugar(_paso.lugares[0]).origin + Vector3.FORWARD * 2.0
		var salta := Tipos.Boton.SALTAR if _reloj % TOQUE == 0 else 0
		return Intencion.crear(_ir_a(atras).direccion, salta)
	if pestillo == null:
		return _ir_a(_simulacion.zona.lugar(_paso.lugares[0]).origin, 0.4)
	var ya := pestillo.en_la_muesca()
	if _torpe:
		# Le pega un poco antes o un poco despues.
		ya = absf(pestillo.aguja() - pestillo.centro()) < pestillo.muesca() * 1.8
	return Intencion.crear(Vector3.ZERO, Tipos.Boton.ZARPAZO if ya and _reloj % 9 == 0 else 0)


func _dormir_al_lado() -> Intencion:
	if _gato.uso_posible() == Tipos.Uso.DORMIR:
		return _apretar(Tipos.Boton.USAR, TOQUE)
	return _ir_a(_simulacion.zona.lugar(_paso.lugares[0]).origin + Vector3(-0.8, 0, 0))


## Corre a la soga que tenga a Capitan mas lejos y espera a que venga.
func _duelo() -> Intencion:
	var capitan := _simulacion.vecindario.perro("capitan").global_position
	var metas := _simulacion.historia.metas(_gato.foto())
	var aca := _gato.global_position
	var mejor := metas[0]
	for meta in metas:
		if (
			meta.distance_to(aca) - meta.distance_to(capitan)
			< (mejor.distance_to(aca) - mejor.distance_to(capitan))
		):
			mejor = meta
	if ((mejor - aca) * Vector3(1, 0, 1)).length() > 0.7:
		var hacia := _ir_a(mejor, 1.0)
		# Choca con la tina o con los cajones: los rodea.
		_frenado = _frenado + 1 if _gato.rapidez() < 0.4 else maxi(_frenado - 1, 0)
		if _frenado > 8:
			return Intencion.crear(hacia.direccion.rotated(Vector3.UP, 1.3))
		return hacia
	return _apretar(Tipos.Boton.ZARPAZO, 10)


func _frenar_la_camioneta() -> Intencion:
	if _polizon == null:
		_polizon = Polizon.new(_gato, _simulacion.zona.transito, 3, _torpe)
		_polizon.paciente = _torpe and _paso.hecho == "SUBIO"
		_gato.fuente = self
	return _polizon.leer()
