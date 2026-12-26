class_name ReglaPedir
extends ReglaPaso
## Hacerle ojitos a alguien que a ratos mira y a ratos no. Solo vale si justo esta mirando.

const MIRA := 5.0
const NO_MIRA := 3.2

var _reloj := 0.0
var _mirando := true


func cumplio(momento: Momento) -> bool:
	_reloj += Momento.PASO
	if _reloj > (MIRA if _mirando else NO_MIRA):
		_reloj = 0.0
		_mirando = not _mirando
		pedir("%s %s" % [paso.quienes[0], "mira" if _mirando else "aparta"])
	if _mirando and cerca(paso.lugares[0], momento.gato.posicion):
		for ojitos in momento.hizo(Hecho.Tipo.PIDIO):
			estado.marcar(String(paso.quienes[0]))
			pedir("%s ablanda" % paso.quienes[0])
	return estado.marcados.size() >= paso.veces


func cuenta() -> Vector2i:
	return Vector2i(estado.marcados.size(), paso.veces)
