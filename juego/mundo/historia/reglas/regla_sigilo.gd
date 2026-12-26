class_name ReglaSigilo
extends ReglaPaso
## Pasar al lado de alguien que duerme. Correr cerca lo despierta; y el olor que se tapo con agua
## vuelve de a poco, asi que tampoco sirve quedarse esperando.

const OYE_A := 4.5
const SIN_RUIDO := 0.95
const POR_CORRER := 0.75
const POR_CAER := 0.35
const SE_CALMA := 0.16
const SECO := 55.0
const POR_OLOR := 0.11
const SE_ESCAPO := 9.0

var _alerta := 0.0
var _desde_que_se_mojo := 0.0
var _despierto := false
var _aire := false


func cumplio(momento: Momento) -> bool:
	var duerme := momento.foto_de(paso.quienes[0]).posicion
	var lejos := momento.gato.posicion.distance_to(duerme)
	if _despierto:
		if lejos > SE_ESCAPO:
			reiniciar()
			pedidos.append_array(paso.ordenes)
		return false
	_escuchar(momento, lejos)
	if _alerta >= 1.0:
		_despierto = true
		pedidos.append_array(paso.si_falla)
		return false
	return momento.pisa() and cerca(paso.lugares[0], momento.gato.posicion)


func reiniciar() -> void:
	_alerta = 0.0
	_desde_que_se_mojo = 0.0
	_despierto = false


func alerta() -> float:
	return 1.0 if _despierto else _alerta


func _escuchar(momento: Momento, lejos: float) -> void:
	_desde_que_se_mojo += Momento.PASO
	var ruido := -SE_CALMA
	if lejos < OYE_A:
		var cercania := 1.0 - 0.6 * lejos / OYE_A
		var rapidez := Vector2(momento.gato.velocidad.x, momento.gato.velocidad.z).length()
		if rapidez > SIN_RUIDO:
			ruido = POR_CORRER * (rapidez - SIN_RUIDO) * cercania
		if _desde_que_se_mojo > SECO:
			ruido = maxf(ruido, 0.0) + POR_OLOR
		if _aire and momento.pisa():
			_alerta += POR_CAER * cercania
	_aire = momento.gato.movimiento == Tipos.Movimiento.AIRE
	_alerta = clampf(_alerta + ruido * Momento.PASO, 0.0, 1.0)
