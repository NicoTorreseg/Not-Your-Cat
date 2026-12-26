class_name Protagonista
extends FuenteIntencion
## Juega la historia: para cada paso sabe por donde ir. El habil no se equivoca; el torpe va
## torcido, salta tarde y se olvida de saltos, igual que los otros bots.

const TOQUE := 24
const TOQUES_MAXIMOS := 8
const ABAJO := 1.6
## Antes de bajar a la calle mira que no haya un perro a menos de esto de donde va a caer.
const CALLE_LIBRE := 11.0
## Trabado, prueba este rato para cualquier otro lado antes de insistir.
const ZAFAR := 70
const MAS_CAUTELA := 1.5
const EN_LA_CALLE := 1.0
const SE_MOVIO := 0.5
const SUBIO := 1.2
const PACIENCIA_QUIETO := 60 * 5
const MUY_ALTO := 3.1
const PASOS_ATRAS := 75
const PACIENCIA := 60 * 25

## Donde estan los perros ahora. La prueba lo completa en cada paso.
var perros: Array[Vector3] = []
## Devuelve por donde volver a subir si se cayo de un techo.
var desde_la_calle: Callable
var _gato: Gato
var _historia: Historia
var _caminos: Dictionary[String, Array] = {}
var _torpe := false
var _paso: DatosPaso
var _bot: Bot
var _restan: Array = []
var _reloj := 0
var _espera := 0
var _empezo_a := 0.0
var _tramo: Array[Vector3] = []
var _estaba := Vector3.ZERO
var _quieto := 0
var _toques := 0
var _zafando := 0
## Cada vez que lo atrapan se fija mejor antes de bajar.
var _cautela := 0.0


## Cada camino es una lista de lugares; una cadena es un boton: "zarpazo", "usar" o "soltar".
func _init(gato: Gato, historia: Historia, caminos: Dictionary[String, Array], torpe: bool) -> void:
	_gato = gato
	_historia = historia
	_caminos = caminos
	_torpe = torpe
	gato.fuente = self


func leer() -> Intencion:
	_reloj += 1
	var ahora := _historia.paso_actual()
	if ahora == null:
		return Intencion.new()
	if ahora != _paso:
		_paso = ahora
		volver_a_empezar()
		_cautela = 0.0
	if _bot != null and _se_cayo():
		volver_a_empezar(desde_la_calle.call())
	var colgado := _gato.movimiento_actual() == Tipos.Movimiento.PARED
	if colgado and _quieto >= PACIENCIA_QUIETO:
		# Quedo colgado al costado de la enredadera: se suelta de un salto.
		_quieto = 0
		return Intencion.crear(Vector3.ZERO, Tipos.Boton.SALTAR)
	if _zafando > 0:
		_zafando -= 1
		return _probar_para_otro_lado()
	if _bot != null and _se_trabo():
		_destrabarse()
	if _bot != null:
		var intencion := _bot.leer()
		if _bot.llego():
			_bot = null
		return intencion
	return _seguir()


## Despues de que lo atrapan el camino empieza otra vez, o el que
## le digan si desde el refugio conviene otro.
func volver_a_empezar(antes: Array = []) -> void:
	_cautela = minf(_cautela + MAS_CAUTELA, CALLE_LIBRE)
	_restan = _caminos.get(_paso.cartel, []).duplicate()
	if not antes.is_empty():
		_restan = antes.duplicate()
	_bot = null


func _destrabarse() -> void:
	_zafando = ZAFAR
	if _empezo_a - _gato.global_position.y > ABAJO:
		# Quedo en una cornisa, y el principio del tramo esta mas arriba.
		volver_a_empezar(desde_la_calle.call())
	else:
		_intentar()


func _probar_para_otro_lado() -> Intencion:
	var hacia := Vector3.FORWARD.rotated(Vector3.UP, 2.4 * int(_reloj / float(ZAFAR)))
	return Intencion.crear(hacia, Tipos.Boton.SALTAR if _zafando == ZAFAR / 2 else 0)


func donde() -> String:
	return "%s, faltan %d, en %s" % [_paso.cartel, _restan.size(), _gato.global_position]


func _seguir() -> Intencion:
	if _restan.is_empty():
		# Llego y no alcanzo: se le cayo el pescado, o se salteo un poste.
		if _se_trabo():
			_quieto = 0
			_restan = desde_la_calle.call().duplicate()
		return Intencion.new()
	if _restan[0] is String:
		return _apretar()
	if _es_bajada(_gato.global_position.y) and _hay_perros(_restan[0]) and _espera < PACIENCIA:
		_espera += 1
		return _esconderse()
	_espera = 0
	var tramo: Array[Vector3] = [_restan.pop_front()]
	while not _restan.is_empty() and _restan[0] is Vector3 and not _es_bajada(tramo[-1].y):
		tramo.append(_restan.pop_front())
	_tramo = tramo
	_intentar()
	return Intencion.new()


## Mientras espera se aleja del borde: si lo ven asomado, se quedan ladrando abajo.
func _esconderse() -> Intencion:
	var hacia: Vector3 = _gato.global_position - _restan[0]
	hacia.y = 0.0
	return Intencion.crear(hacia.normalized() if _espera < PASOS_ATRAS else Vector3.ZERO, 0)


func _intentar() -> void:
	_empezo_a = _tramo[0].y
	_quieto = 0
	_bot = Bot.torpe(_gato, _tramo, _reloj) if _torpe else Bot.habil(_gato, _tramo)
	_gato.fuente = self


## Hace rato que no se mueve del lugar: vuelve al principio del tramo y prueba otra vez.
func _se_trabo() -> bool:
	# Saltar en el lugar, debajo de una escalera, no es moverse.
	var falta := _gato.global_position - _estaba
	if Vector2(falta.x, falta.z).length() > SE_MOVIO or absf(falta.y) > SUBIO:
		_estaba = _gato.global_position
		_quieto = 0
	_quieto += 1
	return _quieto > PACIENCIA_QUIETO


## El tramo empezaba en un techo y esta parado en la calle.
func _se_cayo() -> bool:
	var pisa := _gato.movimiento_actual() == Tipos.Movimiento.SUELO
	return pisa and _empezo_a > MUY_ALTO and _gato.global_position.y < EN_LA_CALLE


func _es_bajada(desde: float) -> bool:
	var sigue: Vector3 = _restan[0]
	return desde > EN_LA_CALLE * 2.0 and sigue.y < EN_LA_CALLE


func _hay_perros(donde: Vector3) -> bool:
	return perros.any(
		func(perro: Vector3) -> bool: return perro.distance_to(donde) < CALLE_LIBRE + _cautela
	)


func _apretar() -> Intencion:
	var boton: String = _restan[0]
	var usar := boton == "usar"
	if _reloj % TOQUE != 0:
		return Intencion.new()
	# Insiste hasta tener algo en la boca, como cualquiera que ve el boton.
	_toques += 1
	if not usar or _gato.foto().carga != 0 or _toques > TOQUES_MAXIMOS:
		_toques = 0
		_restan.pop_front()
	return Intencion.crear(Vector3.ZERO, _boton(boton))


## Con la boca ocupada, usar otra vez lo soltaria.
func _boton(cual: String) -> int:
	var lleva := _gato.foto().carga != 0
	if cual == "usar":
		return 0 if lleva else Tipos.Boton.USAR
	if cual == "soltar":
		return Tipos.Boton.USAR if lleva else 0
	return Tipos.Boton.ZARPAZO
