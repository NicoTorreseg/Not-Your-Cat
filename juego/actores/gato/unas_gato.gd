class_name UnasGato
extends RefCounted
## Las unas de un gato: de donde se pueden agarrar y cuanto aguantan todavia.

## Hay que ir de verdad contra la pared: pasar caminando al lado no alcanza.
const EMPUJE := 0.7
## Corriendo contra una pared desde el piso, este rato antes de empezar a subir.
const EMPUJANDO := 0.12
## Despues de saltar para afuera, no se vuelve a prender enseguida.
const SIN_AGARRAR := 0.3

var pared: SensorPared
var fuerza: FuerzaUnas
var _cuerpo: CharacterBody3D
var _espera := 0.0
var _empujando := 0.0


func _init(cuerpo: CharacterBody3D, metros: float) -> void:
	pared = SensorPared.new(cuerpo)
	fuerza = FuerzaUnas.new(metros)
	_cuerpo = cuerpo


func pasar_tiempo(delta: float, en_suelo: bool) -> void:
	_espera = maxf(_espera - delta, 0.0)
	if en_suelo:
		fuerza.descansar(delta)


func se_puede_agarrar(hacia: Vector3) -> bool:
	if _espera > 0.0 or hacia.length() < EMPUJE or not fuerza.puede_agarrarse():
		return false
	return pared.hay_pared(_cuerpo.global_position, hacia)


## Lo mismo desde el piso, donde primero tiene que insistir un instante.
func insiste(hacia: Vector3, delta: float) -> bool:
	_empujando = _empujando + delta if se_puede_agarrar(hacia) else 0.0
	return _empujando > EMPUJANDO


## Quieto arriba de algo que se mueve. Tambien cansa.
func aferrarse(quiere: bool, delta: float) -> bool:
	if not quiere or not fuerza.quedan():
		return false
	fuerza.aguantar(delta, 1.0)
	return true


func soltar() -> void:
	_espera = SIN_AGARRAR
