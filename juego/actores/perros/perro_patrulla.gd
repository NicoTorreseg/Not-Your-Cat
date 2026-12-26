class_name PerroPatrulla
extends Estado
## Pasea por su ronda. En cada lugar huele un rato y despues se sienta a mirar.

const OLIENDO := 2.4
const SENTADO := 4.5
## Hasta donde le llega el olor de un rastro.
const NARIZ := 0.9
## Aunque este desinteresado, si se le ponen adelante reacciona.
const PEGADO := 1.0

var _perro: Perro
var _proximo := 0
var _parado := 0.0
var _hacia := Vector3.BACK


func _init(perro: Perro) -> void:
	_perro = perro


func entrar() -> void:
	_perro.presa = null
	_perro.pose = Tipos.Pose.NADA
	_perro.caminata.olvidar()


func paso(_intencion: Intencion, delta: float) -> int:
	var siguiente := _mirar_y_oler()
	if siguiente != SEGUIR:
		return siguiente
	if _parado > 0.0 or _perro.ronda.is_empty():
		_parado -= delta
		_perro.pose = Tipos.Pose.OLFATEA if _parado > SENTADO else Tipos.Pose.SENTADO
		_perro.caminata.quedarse(delta)
		_perro.caminata.mirar(_hacia, delta)
		return SEGUIR
	_perro.pose = Tipos.Pose.NADA
	var lugar := _perro.ronda[_proximo % _perro.ronda.size()]
	if _perro.caminata.avanzar(lugar.origin, _perro.datos.velocidad, delta):
		_parado = OLIENDO + SENTADO
		_hacia = lugar.basis.z
		_proximo += 1
	return SEGUIR


func _mirar_y_oler() -> int:
	if _perro.tregua:
		return SEGUIR
	for gato in _perro.banda.presentes.gatos:
		var pegado := _perro.distancia(gato.global_position) < PEGADO
		if not _perro.banda.le_interesa(gato) and not pegado:
			continue
		# A uno que ya esta trepado no lo corre: se queda mirandolo pasar.
		if _perro.llega_tan_alto(gato) and _perro.sentidos.ve(gato):
			_perro.presa = gato
			_perro.banda.avisar(_perro, gato)
			return Tipos.Conducta.PERSIGUE
		if _perro.banda.rastro(gato).oler(_perro.global_position, NARIZ).is_finite():
			_perro.presa = gato
			return Tipos.Conducta.RASTREA
	return SEGUIR
