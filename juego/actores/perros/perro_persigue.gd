class_name PerroPersigue
extends Estado
## Corre a su presa hasta atraparla, perderla de vista, no llegar o quedarse sin aire.

## Lo que tarda en arrancar: el momento para salir corriendo.
const SORPRESA := 0.45
const PERDIDO := 1.0
const NO_LLEGA := 0.5
const CERCA := 2.6
const ENTRE_LADRIDOS := Vector2(0.8, 1.9)
## Nadie frena en seco para esperar al que se perdio de vista en una esquina.
const VISTO_POR_OTRO := 0.6

var _perro: Perro
var _azar := RandomNumberGenerator.new()
var _aire := 0.0
var _sorpresa := 0.0
var _sin_llegar := 0.0
var _para_ladrar := 0.0


func _init(perro: Perro) -> void:
	_perro = perro


func entrar() -> void:
	_azar.seed = _perro.numero
	_aire = _perro.datos.aguante
	_sorpresa = SORPRESA
	_sin_llegar = 0.0
	_para_ladrar = _azar.randf_range(0.0, ENTRE_LADRIDOS.x)
	_perro.caminata.olvidar()
	_perro.caminata.esquive.menos_a = _perro.presa


func salir() -> void:
	_perro.caminata.esquive.menos_a = null


func paso(_intencion: Intencion, delta: float) -> int:
	var gato := _perro.presa
	var lo_ve := _perro.sentidos.ve(gato)
	if lo_ve:
		_perro.banda.lo_veo(gato)
		if _perro.alcanza(gato):
			_perro.atrapar(gato)
			return SEGUIR
	_ladrar(delta)
	if _sorpresa > 0.0:
		_sorpresa -= delta
		_perro.pose = Tipos.Pose.GRUNE
		_perro.caminata.quedarse(delta)
		_perro.mirar(_perro.banda.visto(gato), delta)
		return SEGUIR
	_perro.pose = Tipos.Pose.LADRA
	_correr(gato, delta)
	return _que_sigue(gato, lo_ve, delta)


func _correr(gato: Gato, delta: float) -> void:
	var meta := _perro.banda.meta(_perro, gato)
	if _perro.caminata.avanzar(meta, _perro.datos.velocidad_correr * _perro.banda.brio, delta):
		_perro.mirar(_perro.banda.visto(gato), delta)


func _que_sigue(gato: Gato, lo_ve: bool, delta: float) -> int:
	_aire -= delta
	if _aire <= 0.0:
		_perro.banda.dejar(gato)
		return Tipos.Conducta.CANSADO
	var cerca := _perro.distancia(gato.global_position) < CERCA
	var arriba := cerca and not _perro.llega_tan_alto(gato)
	_sin_llegar = _sin_llegar + delta if arriba else 0.0
	if _sin_llegar > NO_LLEGA:
		return Tipos.Conducta.ESPERA
	var hace := _perro.banda.segundos_sin_ver(gato)
	if not lo_ve and hace > PERDIDO and _perro.distancia(_perro.banda.visto(gato)) < CERCA:
		return Tipos.Conducta.RASTREA
	return Tipos.Conducta.RASTREA if hace > Rastro.DURA else SEGUIR


func _ladrar(delta: float) -> void:
	_para_ladrar -= delta
	if _para_ladrar <= 0.0:
		_para_ladrar = _azar.randf_range(ENTRE_LADRIDOS.x, ENTRE_LADRIDOS.y)
		_perro.ladrar()
