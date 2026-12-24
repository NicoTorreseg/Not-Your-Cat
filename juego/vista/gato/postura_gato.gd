class_name PosturaGato
extends RefCounted
## Decide que postura corresponde a cada foto. Recuerda solo dos cosas que una foto suelta
## no dice: si acaba de caer fuerte y hace cuanto que esta quieto.

const RAPIDEZ_QUIETO := 0.06
const RAPIDEZ_CORRER := 1.1
const CAIDA_FUERTE := -2.5
const SEGUNDOS_PARA_SENTARSE := 5.0

var _segundos_aterrizar: float
var _caida := 0.0
var _aterrizando := 0.0
var _quieto := 0.0


func _init(segundos_aterrizar: float) -> void:
	_segundos_aterrizar = segundos_aterrizar


func elegir(foto: FotoActor, delta: float) -> String:
	_anotar_aterrizaje(foto, delta)
	_anotar_quietud(foto, delta)
	match foto.movimiento:
		Tipos.Movimiento.TREPAR:
			return "trepar"
		Tipos.Movimiento.AIRE:
			return "saltar" if foto.velocidad.y > 0.0 else "caer"
		Tipos.Movimiento.ATRAPADO:
			return "atrapado"
	return _en_suelo(Vector2(foto.velocidad.x, foto.velocidad.z).length())


func _en_suelo(rapidez: float) -> String:
	if rapidez > RAPIDEZ_CORRER:
		return "correr"
	if _aterrizando > 0.0:
		return "aterrizar"
	if rapidez > RAPIDEZ_QUIETO:
		return "caminar"
	return "sentado" if _quieto > SEGUNDOS_PARA_SENTARSE else "quieto"


func _anotar_aterrizaje(foto: FotoActor, delta: float) -> void:
	_aterrizando = maxf(_aterrizando - delta, 0.0)
	if foto.movimiento == Tipos.Movimiento.SUELO and _caida < CAIDA_FUERTE:
		_aterrizando = _segundos_aterrizar
	_caida = foto.velocidad.y if foto.movimiento == Tipos.Movimiento.AIRE else 0.0


## Si lo dejan tranquilo un rato, se sienta. Es solo para mirar: el juego no se entera.
func _anotar_quietud(foto: FotoActor, delta: float) -> void:
	var hace_algo := foto.accion != Tipos.Accion.NINGUNA
	var en_suelo := foto.movimiento == Tipos.Movimiento.SUELO
	if hace_algo or not en_suelo or foto.velocidad.length() > RAPIDEZ_QUIETO:
		_quieto = 0.0
	else:
		_quieto += delta
