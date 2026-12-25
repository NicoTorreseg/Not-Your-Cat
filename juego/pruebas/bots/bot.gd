class_name Bot
extends GuiaGato
## Un jugador automatico. Los cuatro estilos se diferencian en como fallan, no en lo que saben:
## directo, habil, torpe y curioso. Con la misma semilla juega siempre igual.

## Si lo que sigue quedo tan arriba, es que se cayo y hay que empezar de nuevo.
const SE_CAYO := 1.25
const PERDIO_ALTURA := 0.5
## Aprieta medio segundo tarde y tuerce el rumbo hasta unos veinte grados.
const PASOS_DE_TORPE := 30
const TUERCE_EL_TORPE := 0.35
const FALLA_DE_TORPE := 0.33
const BOTONES_DE_CURIOSO: Array[Tipos.Boton] = [
	Tipos.Boton.SALTAR,
	Tipos.Boton.ZARPAZO,
	Tipos.Boton.LENGUA,
	Tipos.Boton.MAULLIDO,
	Tipos.Boton.USAR,
	Tipos.Boton.PEDIR,
]

var _azar := RandomNumberGenerator.new()
var _retardo := 0
var _falla := 0.0
## La altura del ultimo lugar al que llego.
var _ultimo := -INF
var _curioso := false
var _entero: Array[Vector3] = []
var _botones_tarde: Array[int] = []
var _torcido := 0.0
var _hacia := Vector3.ZERO
var _faltan := 0
var _sostiene := false


## Corre derecho a la meta, sin mirar que hay en el medio.
static func directo(gato: Gato, meta: Vector3) -> Bot:
	return _nuevo(gato, [meta], 0)


## Sigue un camino sin equivocarse.
static func habil(gato: Gato, camino: Array[Vector3], semilla := 1) -> Bot:
	return _nuevo(gato, camino, semilla)


## El mismo camino, pero va torcido, salta tarde y se olvida de un salto de cada tres.
static func torpe(gato: Gato, camino: Array[Vector3], semilla := 1) -> Bot:
	var nuevo := _nuevo(gato, camino, semilla)
	nuevo._retardo = PASOS_DE_TORPE
	nuevo._falla = FALLA_DE_TORPE
	return nuevo


## Va para cualquier lado y aprieta todo.
static func curioso(gato: Gato, semilla: int) -> Bot:
	var nuevo := _nuevo(gato, [], semilla)
	nuevo._curioso = true
	return nuevo


static func _nuevo(gato: Gato, camino: Array[Vector3], semilla: int) -> Bot:
	var nuevo := Bot.new()
	nuevo._azar.seed = semilla
	nuevo._entero = camino
	nuevo.conducir(gato, camino)
	return nuevo


func leer() -> Intencion:
	if _curioso:
		return _curiosear()
	var en_suelo := _gato.movimiento_actual() == Tipos.Movimiento.SUELO
	var antes := proximo()
	if not llego() and en_suelo and _se_cayo(antes):
		_ultimo = -INF
		_camino = _entero.duplicate()
	var ahora := super()
	if proximo() != antes:
		_ultimo = antes.y
	return _con_torpeza(ahora) if _retardo > 0 else ahora


## Lo que sigue quedo lejos hacia arriba y ademas esta mas abajo que lo ultimo que piso: si no,
## solo tiene que trepar.
func _se_cayo(sigue: Vector3) -> bool:
	var alto := _gato.global_position.y
	return sigue.y - alto > SE_CAYO and alto < _ultimo - PERDIO_ALTURA


func _con_torpeza(ahora: Intencion) -> Intencion:
	var botones := int(ahora.pide(Tipos.Boton.SALTO_SOSTENIDO)) * Tipos.Boton.SALTO_SOSTENIDO
	if ahora.pide(Tipos.Boton.SALTAR) and _azar.randf() > _falla:
		botones |= Tipos.Boton.SALTAR
	_botones_tarde.append(botones)
	var tarde: int = _botones_tarde.pop_front() if _botones_tarde.size() > _retardo else 0
	_torcido = clampf(_torcido + _azar.randfn(0.0, 0.05), -TUERCE_EL_TORPE, TUERCE_EL_TORPE)
	return Intencion.crear(ahora.direccion.rotated(Vector3.UP, _torcido), tarde)


func _curiosear() -> Intencion:
	_faltan -= 1
	var botones := 0
	if _faltan <= 0:
		_faltan = _azar.randi_range(15, 110)
		var quieto := _azar.randf() < 0.08
		_hacia = Vector3.ZERO if quieto else Vector3.BACK.rotated(Vector3.UP, _azar.randf() * TAU)
		_hacia *= 1.0 if _azar.randf() < 0.8 else 0.4
		_sostiene = _azar.randf() < 0.7
	if _azar.randf() < 0.03:
		botones = BOTONES_DE_CURIOSO[_azar.randi() % BOTONES_DE_CURIOSO.size()]
	if _sostiene:
		botones |= Tipos.Boton.SALTO_SOSTENIDO
	return Intencion.crear(_hacia, botones)
